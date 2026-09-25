import 'dart:io';

import 'package:flutter/gestures.dart' show DeviceGestureSettings;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;
import 'package:pdfrx/pdfrx.dart';

import '../../core/database/database.dart';
import '../../core/design_system/design_system.dart';
import '../../core/files/document_repository.dart';
import '../../core/pdf/pdf_ops.dart';
import '../../core/pdf/sf_ops.dart';
import '../../core/utilities/l10n_x.dart';
import '../pdf_editor/editor_workspace.dart' show EditorPageBar;
import '../tools/tool_document.dart';
import '../tools/tool_scaffold.dart';
import 'pdf_tools_screens.dart' show ToolInfoCard;

/// A box drawn on a page: [rect] in page points as displayed (top-left origin).
typedef PageBox = ({int page, Rect rect, String label, Color color});

/// Opens [doc] once for the page views of a box-placing tool.
mixin _PageDoc<T extends StatefulWidget> on State<T> {
  PdfDocument? pdf;
  bool _opening = false;

  void ensureOpen(Document doc, String? password) {
    if (pdf != null || _opening) return;
    _opening = true;
    openForProcessing(doc.path, password: password).then((d) {
      if (mounted) {
        setState(() => pdf = d);
      } else {
        d.dispose();
      }
    });
  }

  @override
  void dispose() {
    pdf?.dispose();
    super.dispose();
  }
}

/// The page, with its boxes; drag to draw a new one, tap a box to remove it.
class PageBoxCanvas extends StatefulWidget {
  const PageBoxCanvas({super.key, required this.doc, required this.pageIndex, required this.boxes, required this.onAdd, required this.onRemove});
  final PdfDocument doc;
  final int pageIndex;
  final List<PageBox> boxes; // this page's boxes
  final ValueChanged<Rect> onAdd;
  final ValueChanged<PageBox> onRemove;
  @override
  State<PageBoxCanvas> createState() => _PageBoxCanvasState();
}

class _PageBoxCanvasState extends State<PageBoxCanvas> {
  Offset? _a, _b;

  @override
  Widget build(BuildContext context) {
    final c = context.pc;
    final page = widget.doc.pages[widget.pageIndex];
    return AspectRatio(
      aspectRatio: page.width / page.height,
      child: LayoutBuilder(
        builder: (context, box) {
          final k = box.maxWidth / page.width;
          Rect s(Rect r) => Rect.fromLTRB(r.left * k, r.top * k, r.right * k, r.bottom * k);
          // A smaller slop than the list around it: a short or mostly vertical drag draws a box instead of scrolling.
          final mq = MediaQuery.of(context);
          return MediaQuery(
            data: mq.copyWith(gestureSettings: const DeviceGestureSettings(touchSlop: 4)),
            child: GestureDetector(
              onTapUp: (d) {
                final pt = d.localPosition / k;
                final hit = widget.boxes.where((b) => b.rect.inflate(4).contains(pt)).lastOrNull;
                if (hit != null) widget.onRemove(hit);
              },
              onPanStart: (d) => setState(() => _a = _b = d.localPosition / k),
              onPanUpdate: (d) => setState(() => _b = d.localPosition / k),
              onPanEnd: (_) {
                final a = _a, b = _b;
                setState(() => _a = _b = null);
                if (a != null && b != null && (a - b).distance > 6) widget.onAdd(Rect.fromPoints(a, b).intersect(Offset.zero & Size(page.width, page.height)));
              },
              child: Stack(
                children: [
                  Positioned.fill(
                    child: DecoratedBox(
                      decoration: BoxDecoration(color: Colors.white, boxShadow: PShadow.modal(c)),
                      child: PdfPageView(document: widget.doc, pageNumber: widget.pageIndex + 1, maximumDpi: 200),
                    ),
                  ),
                  for (final b in widget.boxes)
                    Positioned.fromRect(
                      rect: s(b.rect),
                      child: Semantics(
                        label: b.label,
                        child: Container(
                          decoration: BoxDecoration(
                            color: b.color.withValues(alpha: .15),
                            border: Border.all(color: b.color, width: 1.5),
                          ),
                          alignment: Alignment.topLeft,
                          child: Text(
                            b.label,
                            maxLines: 1,
                            overflow: TextOverflow.clip,
                            style: PType.micro.copyWith(color: b.color),
                          ),
                        ),
                      ),
                    ),
                  if (_a != null && _b != null)
                    Positioned.fromRect(
                      rect: s(Rect.fromPoints(_a!, _b!)),
                      child: Container(
                        decoration: BoxDecoration(
                          color: c.brand.withValues(alpha: .12),
                          border: Border.all(color: c.brand, width: 2),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

// ---------------------------------------------------------------------------------------------------------------
// Create fillable forms

class CreateFormScreen extends ConsumerStatefulWidget {
  const CreateFormScreen({super.key, required this.docId});
  final String docId;
  @override
  ConsumerState<CreateFormScreen> createState() => _CreateFormScreenState();
}

class _CreateFormScreenState extends ConsumerState<CreateFormScreen> with _PageDoc {
  NewFieldKind _kind = NewFieldKind.text;
  final _fields = <NewField>[];
  int _page = 0;

  String _kindLabel(NewFieldKind k) {
    final l = context.l10n;
    return switch (k) {
      NewFieldKind.text => l.formFieldText,
      NewFieldKind.multiline => l.formFieldMultiline,
      NewFieldKind.checkbox => l.formFieldCheckbox,
      NewFieldKind.signature => l.formFieldSignature,
    };
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final c = context.pc;
    return ToolDocument(
      docId: widget.docId,
      builder: (context, doc, password) {
        ensureOpen(doc, password);
        final count = pdf?.pages.length ?? doc.pageCount ?? 1;
        return ToolScaffold(
          toolId: 'create_form',
          title: l.toolCreateForm,
          subtitle: Text(
            doc.displayName,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: PType.bodySm.copyWith(color: c.textSecondary),
          ),
          actionLabel: l.formAction(_fields.length),
          actionIcon: Icons.dynamic_form_outlined,
          canRun: _fields.isNotEmpty,
          unsavedChanges: _fields.isNotEmpty,
          run: (progress) async {
            progress.indeterminate(null);
            final bytes = await addFormFields(await File(doc.path).readAsBytes(), _fields, password: password);
            return ToolOutput([ToolResultFile(name: '${p.basenameWithoutExtension(doc.displayName)} form.pdf', sourceType: SourceType.edited, bytes: bytes)]);
          },
          body: ListView(
            padding: const EdgeInsets.all(PSpace.md),
            children: [
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [for (final k in NewFieldKind.values) PaperlyFilterChip(label: _kindLabel(k), selected: _kind == k, onTap: () => setState(() => _kind = k))],
              ),
              const SizedBox(height: PSpace.sm),
              Text(l.formDrawHint, style: PType.labelMd.copyWith(color: c.textTertiary)),
              const SizedBox(height: PSpace.sm),
              if (count > 1) EditorPageBar(page: _page.clamp(0, count - 1), count: count, onPage: (v) => setState(() => _page = v)),
              const SizedBox(height: PSpace.sm),
              if (pdf == null)
                const Center(child: CircularProgressIndicator())
              else
                PageBoxCanvas(
                  doc: pdf!,
                  pageIndex: _page.clamp(0, count - 1),
                  boxes: [
                    for (final f in _fields)
                      if (f.page == _page) (page: f.page, rect: f.rect, label: f.name, color: c.brand),
                  ],
                  onAdd: (r) => setState(() {
                    // Checkboxes are square; a quick drag still gives a usable box.
                    final rect = _kind == NewFieldKind.checkbox ? Rect.fromLTWH(r.left, r.top, r.shortestSide.clamp(12, 24).toDouble(), r.shortestSide.clamp(12, 24).toDouble()) : r;
                    final n = _fields.where((f) => f.kind == _kind).length + 1;
                    _fields.add(NewField(_page, rect, _kind, '${_kindLabel(_kind)} $n'));
                  }),
                  onRemove: (b) => setState(() => _fields.removeWhere((f) => f.page == b.page && f.rect == b.rect)),
                ),
              if (_fields.isNotEmpty) ...[const SizedBox(height: PSpace.sm), Text(l.formFieldsCount(_fields.length), style: PType.labelLg.copyWith(color: c.textSecondary))],
            ],
          ),
        );
      },
    );
  }
}

// ---------------------------------------------------------------------------------------------------------------
// Add links

enum _LinkKind { web, email, phone, page }

class AddLinksScreen extends ConsumerStatefulWidget {
  const AddLinksScreen({super.key, required this.docId});
  final String docId;
  @override
  ConsumerState<AddLinksScreen> createState() => _AddLinksScreenState();
}

class _AddLinksScreenState extends ConsumerState<AddLinksScreen> with _PageDoc {
  final _links = <NewLink>[];
  int _page = 0;

  String _label(NewLink l) => l.uri ?? context.l10n.linkToPage(l.toPage! + 1);

  /// Asks where the drawn box should lead.
  Future<NewLink?> _target(Rect rect, int pages) => showDialog<NewLink>(
    context: context,
    builder: (_) => _LinkTargetDialog(page: _page, rect: rect, pages: pages),
  );

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final c = context.pc;
    return ToolDocument(
      docId: widget.docId,
      builder: (context, doc, password) {
        ensureOpen(doc, password);
        final count = pdf?.pages.length ?? doc.pageCount ?? 1;
        return ToolScaffold(
          toolId: 'add_links',
          title: l.toolAddLinks,
          subtitle: Text(
            doc.displayName,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: PType.bodySm.copyWith(color: c.textSecondary),
          ),
          actionLabel: l.linksAction(_links.length),
          actionIcon: Icons.link_rounded,
          canRun: _links.isNotEmpty,
          unsavedChanges: _links.isNotEmpty,
          run: (progress) async {
            progress.indeterminate(null);
            final bytes = await addLinks(await File(doc.path).readAsBytes(), _links, password: password);
            return ToolOutput([ToolResultFile(name: '${p.basenameWithoutExtension(doc.displayName)} links.pdf', sourceType: SourceType.edited, bytes: bytes)]);
          },
          body: ListView(
            padding: const EdgeInsets.all(PSpace.md),
            children: [
              ToolInfoCard(Icons.link_rounded, l.linkDrawHint),
              const SizedBox(height: PSpace.sm),
              if (count > 1) EditorPageBar(page: _page.clamp(0, count - 1), count: count, onPage: (v) => setState(() => _page = v)),
              const SizedBox(height: PSpace.sm),
              if (pdf == null)
                const Center(child: CircularProgressIndicator())
              else
                PageBoxCanvas(
                  doc: pdf!,
                  pageIndex: _page.clamp(0, count - 1),
                  boxes: [
                    for (final k in _links)
                      if (k.page == _page) (page: k.page, rect: k.rect, label: _label(k), color: c.brand),
                  ],
                  onAdd: (r) async {
                    final link = await _target(r, count);
                    if (link != null && mounted) setState(() => _links.add(link));
                  },
                  onRemove: (b) => setState(() => _links.removeWhere((k) => k.page == b.page && k.rect == b.rect)),
                ),
            ],
          ),
        );
      },
    );
  }
}

/// Where a link box leads: a website, an email address, a phone number or a page of this PDF. Owns its text
/// controller, so it's disposed only after the dialog's closing animation.
class _LinkTargetDialog extends StatefulWidget {
  const _LinkTargetDialog({required this.page, required this.rect, required this.pages});
  final int page, pages;
  final Rect rect;
  @override
  State<_LinkTargetDialog> createState() => _LinkTargetDialogState();
}

class _LinkTargetDialogState extends State<_LinkTargetDialog> {
  var _kind = _LinkKind.web;
  var _toPage = 0;
  final _text = TextEditingController();

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  String? get _uri {
    final t = _text.text.trim();
    if (t.isEmpty) return null;
    return switch (_kind) {
      _LinkKind.web => t.contains('://') ? t : 'https://$t',
      _LinkKind.email => 'mailto:$t',
      _LinkKind.phone => 'tel:${t.replaceAll(' ', '')}',
      _LinkKind.page => null,
    };
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final page = _kind == _LinkKind.page;
    return AlertDialog(
      title: Text(l.linkTargetTitle),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              for (final (k, label) in [(_LinkKind.web, l.linkWebsite), (_LinkKind.email, l.linkEmail), (_LinkKind.phone, l.linkPhone), (_LinkKind.page, l.linkPage)])
                PaperlyFilterChip(label: label, selected: _kind == k, onTap: () => setState(() => _kind = k)),
            ],
          ),
          const SizedBox(height: PSpace.md),
          if (page)
            DropdownButtonFormField<int>(
              initialValue: _toPage,
              items: [for (var i = 0; i < widget.pages; i++) DropdownMenuItem(value: i, child: Text(l.linkToPage(i + 1)))],
              onChanged: (v) => setState(() => _toPage = v ?? 0),
            )
          else
            TextField(
              controller: _text,
              autofocus: true,
              keyboardType: switch (_kind) {
                _LinkKind.email => TextInputType.emailAddress,
                _LinkKind.phone => TextInputType.phone,
                _ => TextInputType.url,
              },
              decoration: InputDecoration(
                hintText: switch (_kind) {
                  _LinkKind.email => 'name@example.com',
                  _LinkKind.phone => '+1 555 0100',
                  _ => 'https://example.com',
                },
              ),
              onChanged: (_) => setState(() {}),
            ),
        ],
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: Text(MaterialLocalizations.of(context).cancelButtonLabel)),
        FilledButton(
          onPressed: page || _uri != null
              ? () => Navigator.pop(context, page ? NewLink(widget.page, widget.rect, toPage: _toPage) : NewLink(widget.page, widget.rect, uri: _uri))
              : null,
          child: Text(l.commonAdd),
        ),
      ],
    );
  }
}

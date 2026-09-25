import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;
import 'package:pdfrx/pdfrx.dart';

import '../../core/database/database.dart';
import '../../core/design_system/design_system.dart';
import '../../core/files/document_repository.dart';
import '../../core/pdf/pdf_ops.dart';
import '../../core/pdf/pdfium_edit.dart';
import '../../core/pdf/sf_ops.dart';
import '../../core/pdf/table_extract.dart';
import '../../core/utilities/l10n_x.dart';
import '../pdf_editor/editor_workspace.dart' show EditorPageBar;
import '../tools/tool_document.dart';
import '../tools/tool_scaffold.dart';
import 'box_editor.dart';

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

var _ids = 0;
String _newId() => 'b${_ids++}';

// ---------------------------------------------------------------------------------------------------------------
// Create fillable forms

class _Field {
  _Field(this.page, this.rect, this.kind, this.name) : id = _newId();
  final String id;
  final int page;
  Rect rect;
  final NewFieldKind kind;
  final String name;
}

class CreateFormScreen extends ConsumerStatefulWidget {
  const CreateFormScreen({super.key, required this.docId});
  final String docId;
  @override
  ConsumerState<CreateFormScreen> createState() => _CreateFormScreenState();
}

class _CreateFormScreenState extends ConsumerState<CreateFormScreen> with _PageDoc {
  NewFieldKind _kind = NewFieldKind.text;
  final _fields = <_Field>[];
  int _page = 0;
  String? _selected;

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
        final page = _page.clamp(0, count - 1);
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
            final fields = [for (final f in _fields) NewField(f.page, f.rect, f.kind, f.name)];
            final bytes = await addFormFields(await File(doc.path).readAsBytes(), fields, password: password);
            return ToolOutput([ToolResultFile(name: '${p.basenameWithoutExtension(doc.displayName)} form.pdf', sourceType: SourceType.edited, bytes: bytes)]);
          },
          body: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(PSpace.md, PSpace.md, PSpace.md, 0),
                child: Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [for (final k in NewFieldKind.values) PaperlyFilterChip(label: _kindLabel(k), selected: _kind == k, onTap: () => setState(() => _kind = k))],
                ),
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.all(PSpace.md),
                  child: pdf == null
                      ? const Center(child: CircularProgressIndicator())
                      : PageBoxEditor(
                          pageSize: Size(pdf!.pages[page].width, pdf!.pages[page].height),
                          pageKey: page,
                          page: PdfPageView(document: pdf!, pageNumber: page + 1, maximumDpi: 220),
                          boxes: [
                            for (final f in _fields)
                              if (f.page == page) EditableBox(f.id, f.rect, label: f.name),
                          ],
                          selectedId: _selected,
                          onSelect: (id) => setState(() => _selected = id),
                          onCreate: (r) => setState(() {
                            // Checkboxes are square; a quick drag still gives a usable box.
                            final side = r.shortestSide.clamp(12, 24).toDouble();
                            final rect = _kind == NewFieldKind.checkbox ? Rect.fromLTWH(r.left, r.top, side, side) : r;
                            final n = _fields.where((f) => f.kind == _kind).length + 1;
                            final f = _Field(page, rect, _kind, '${_kindLabel(_kind)} $n');
                            _fields.add(f);
                            _selected = f.id;
                          }),
                          onUpdate: (id, r) => setState(() => _fields.firstWhere((f) => f.id == id).rect = r),
                          actionsFor: (b) => [
                            (
                              icon: Icons.delete_outline_rounded,
                              label: l.commonDelete,
                              destructive: true,
                              onTap: () => setState(() {
                                _fields.removeWhere((f) => f.id == b.id);
                                _selected = null;
                              }),
                            ),
                          ],
                        ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: PSpace.md),
                child: Text(
                  _fields.isEmpty ? l.formDrawHint : '${l.formFieldsCount(_fields.length)} • ${l.formDrawHint}',
                  textAlign: TextAlign.center,
                  style: PType.labelMd.copyWith(color: c.textTertiary),
                ),
              ),
              if (count > 1)
                EditorPageBar(
                  page: page,
                  count: count,
                  onPage: (v) => setState(() {
                    _page = v;
                    _selected = null;
                  }),
                ),
            ],
          ),
        );
      },
    );
  }
}

// ---------------------------------------------------------------------------------------------------------------
// Add Link

typedef LinkTarget = ({String? uri, int? toPage});
typedef _PageData = ({List<PositionedWord> words, List<Rect> images, List<({Rect rect, LinkTarget target})> links});

/// Words, picture areas and existing links of one page (all rects in view points). Top-level so the PDFium closure
/// doesn't capture a State (isolate send).
Future<_PageData> _loadPage(PdfDocument pdf, String path, String? password, int index) async {
  final page = pdf.pages[index];
  final size = Size(page.width, page.height);
  final text = await page.loadStructuredText();
  final words = wordsFromChars(text.fullText, [for (final r in text.charRects) r.isEmpty ? Rect.zero : r.toRect(page: page, scaledPageSize: size)]);
  final links = await page.loadLinks(enableAutoLinkDetection: false);
  List<Rect> images;
  try {
    images = await pdfiumRead(path, password: password, (e) => e.withPage(index, (p) => p.imageBounds()));
  } catch (_) {
    images = const [];
  }
  return (
    words: words,
    images: images,
    links: [
      for (final k in links)
        if (k.rects.isNotEmpty && (k.url != null || k.dest != null))
          (
            rect: k.rects.map((r) => r.toRect(page: page, scaledPageSize: size)).reduce((a, b) => a.expandToInclude(b)),
            target: (uri: k.url?.toString(), toPage: k.dest == null ? null : k.dest!.pageNumber - 1),
          ),
    ],
  );
}

/// A new link, or one already in the PDF ([original]) that may be moved, edited or deleted.
class _Link {
  _Link(this.page, this.rect, this.target, {this.original}) : id = _newId();
  final String id;
  final int page;
  Rect rect;
  LinkTarget target;
  final ({Rect rect, LinkTarget target})? original;
  bool deleted = false;

  bool get changed => original == null || deleted || rect != original!.rect || target != original!.target;
}

class _Highlight {
  _Highlight(this.page, this.rect) : id = _newId();
  final String id;
  final int page;
  Rect rect;
}

/// A likely link target in selected text: a web address, an email or a phone number.
LinkTarget? guessTarget(String text) {
  final t = text.trim().replaceAll(RegExp(r'[.,;:)]+$'), '');
  if (RegExp(r'^[\w.+-]+@[\w-]+(\.[\w-]+)+$').hasMatch(t)) return (uri: 'mailto:$t', toPage: null);
  if (RegExp(r'^(https?://|www\.)\S+$', caseSensitive: false).hasMatch(t) || RegExp(r'^[\w-]+(\.[\w-]+)*\.(com|org|net|io|app|dev|fr|de|es|it|tn|uk|eu)(/\S*)?$', caseSensitive: false).hasMatch(t)) {
    return (uri: t.contains('://') ? t : 'https://$t', toPage: null);
  }
  final digits = t.replaceAll(RegExp(r'[\s().-]'), '');
  if (RegExp(r'^\+?\d{6,15}$').hasMatch(digits)) return (uri: 'tel:$digits', toPage: null);
  return null;
}

class AddLinksScreen extends ConsumerStatefulWidget {
  const AddLinksScreen({super.key, required this.docId});
  final String docId;
  @override
  ConsumerState<AddLinksScreen> createState() => _AddLinksScreenState();
}

class _AddLinksScreenState extends ConsumerState<AddLinksScreen> with _PageDoc {
  final _links = <_Link>[];
  final _highlights = <_Highlight>[];
  final _data = <int, _PageData>{};
  final _loading = <int>{};
  int _page = 0;
  String? _selected;

  static const _existingColor = Color(0xFF0891B2);
  static const _highlightColor = Color(0xFFE0A800);

  int get _changes => _links.where((k) => k.changed && !(k.original == null && k.deleted)).length + _highlights.length;

  void _ensurePage(Document doc, String? password, int i) {
    if (pdf == null || _data.containsKey(i) || _loading.contains(i)) return;
    _loading.add(i);
    _loadPage(pdf!, doc.path, password, i).then((d) {
      if (!mounted) return;
      setState(() {
        _data[i] = d;
        for (final k in d.links) {
          _links.add(_Link(i, k.rect, k.target, original: k));
        }
      });
    }, onError: (_) {
      // No text or links readable (e.g. a damaged page): areas can still be drawn by hand.
      if (mounted) setState(() => _data[i] = (words: const [], images: const [], links: const []));
    });
  }

  String _label(LinkTarget t) => t.toPage != null ? '→ ${context.l10n.linkToPage(t.toPage! + 1)}' : (t.uri ?? '').replaceFirst(RegExp(r'^(https?://|mailto:|tel:)'), '');

  Future<LinkTarget?> _askTarget(int pages, {LinkTarget? initial}) => showDialog<LinkTarget>(
    context: context,
    builder: (_) => _LinkTargetDialog(pages: pages, initial: initial),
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
        final page = _page.clamp(0, count - 1);
        _ensurePage(doc, password, page);
        final data = _data[page];
        return ToolScaffold(
          toolId: 'add_links',
          title: l.toolAddLinks,
          subtitle: Text(
            doc.displayName,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: PType.bodySm.copyWith(color: c.textSecondary),
          ),
          actionLabel: l.linksSaveChanges(_changes),
          actionIcon: Icons.link_rounded,
          canRun: _changes > 0,
          unsavedChanges: _changes > 0,
          run: (progress) async {
            progress.indeterminate(null);
            final bytes = await editLinks(
              await File(doc.path).readAsBytes(),
              password: password,
              remove: [
                for (final k in _links)
                  if (k.original != null && k.changed) (k.page, k.original!.rect),
              ],
              add: [
                for (final k in _links)
                  if (!k.deleted && k.changed) NewLink(k.page, k.rect, uri: k.target.uri, toPage: k.target.toPage),
              ],
              highlights: [for (final h in _highlights) (h.page, h.rect)],
            );
            return ToolOutput([ToolResultFile(name: '${p.basenameWithoutExtension(doc.displayName)} links.pdf', sourceType: SourceType.edited, bytes: bytes)]);
          },
          body: Column(
            children: [
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.all(PSpace.md),
                  child: pdf == null || data == null
                      ? const Center(child: CircularProgressIndicator())
                      : PageBoxEditor(
                          pageSize: Size(pdf!.pages[page].width, pdf!.pages[page].height),
                          pageKey: page,
                          page: PdfPageView(document: pdf!, pageNumber: page + 1, maximumDpi: 220),
                          words: data.words,
                          images: data.images,
                          boxes: [
                            for (final h in _highlights)
                              if (h.page == page) EditableBox(h.id, h.rect, color: _highlightColor),
                            for (final k in _links)
                              if (k.page == page && !k.deleted) EditableBox(k.id, k.rect, label: _label(k.target), color: k.original != null && !k.changed ? _existingColor : null),
                          ],
                          selectedId: _selected,
                          onSelect: (id) => setState(() => _selected = id),
                          onCreate: (r) async {
                            final t = await _askTarget(count);
                            if (t == null || !mounted) return;
                            setState(() {
                              final k = _Link(page, r, t);
                              _links.add(k);
                              _selected = k.id;
                            });
                          },
                          onUpdate: (id, r) => setState(() {
                            final link = _links.where((k) => k.id == id).firstOrNull;
                            if (link != null) {
                              link.rect = r;
                            } else {
                              _highlights.firstWhere((h) => h.id == id).rect = r;
                            }
                          }),
                          actionsFor: (b) {
                            final link = _links.where((k) => k.id == b.id).firstOrNull;
                            return [
                              if (link != null)
                                (
                                  icon: Icons.edit_outlined,
                                  label: l.commonEdit,
                                  destructive: false,
                                  onTap: () async {
                                    final t = await _askTarget(count, initial: link.target);
                                    if (t != null && mounted) setState(() => link.target = t);
                                  },
                                ),
                              (
                                icon: Icons.delete_outline_rounded,
                                label: l.commonDelete,
                                destructive: true,
                                onTap: () => setState(() {
                                  if (link == null) {
                                    _highlights.removeWhere((h) => h.id == b.id);
                                  } else if (link.original != null) {
                                    link.deleted = true;
                                  } else {
                                    _links.remove(link);
                                  }
                                  _selected = null;
                                }),
                              ),
                            ];
                          },
                          textActions: (areas, text, clear) => [
                            if (text.isNotEmpty)
                              (
                                icon: Icons.copy_rounded,
                                label: l.commonCopy,
                                destructive: false,
                                onTap: () {
                                  Clipboard.setData(ClipboardData(text: text));
                                  showPaperlySnack(context, l.commonCopied);
                                  clear();
                                },
                              ),
                            if (text.isNotEmpty)
                              (
                                icon: Icons.border_color_outlined,
                                label: l.linkHighlight,
                                destructive: false,
                                onTap: () {
                                  setState(() => _highlights.addAll([for (final r in areas) _Highlight(page, r)]));
                                  clear();
                                },
                              ),
                            (
                              icon: Icons.add_link_rounded,
                              label: l.linkAddLink,
                              destructive: false,
                              onTap: () async {
                                final t = await _askTarget(count, initial: guessTarget(text));
                                if (t == null || !mounted) return;
                                setState(() {
                                  // One link area per line of the selection.
                                  final added = [for (final r in areas) _Link(page, r.inflate(1), t)];
                                  _links.addAll(added);
                                  _selected = added.last.id;
                                });
                                clear();
                              },
                            ),
                          ],
                        ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: PSpace.md),
                child: Text(l.linkDrawHint, textAlign: TextAlign.center, style: PType.labelMd.copyWith(color: c.textTertiary)),
              ),
              if (count > 1)
                EditorPageBar(
                  page: page,
                  count: count,
                  onPage: (v) => setState(() {
                    _page = v;
                    _selected = null;
                  }),
                ),
            ],
          ),
        );
      },
    );
  }
}

enum _LinkKind { web, email, phone, page }

/// Where a link leads: a website, an email address, a phone number or a page of this PDF. Owns its text
/// controller, so it's disposed only after the dialog's closing animation.
class _LinkTargetDialog extends StatefulWidget {
  const _LinkTargetDialog({required this.pages, this.initial});
  final int pages;
  final LinkTarget? initial;
  @override
  State<_LinkTargetDialog> createState() => _LinkTargetDialogState();
}

class _LinkTargetDialogState extends State<_LinkTargetDialog> {
  late var _kind = switch (widget.initial) {
    (toPage: int _, uri: _) => _LinkKind.page,
    (uri: final String u, toPage: _) when u.startsWith('mailto:') => _LinkKind.email,
    (uri: final String u, toPage: _) when u.startsWith('tel:') => _LinkKind.phone,
    _ => _LinkKind.web,
  };
  late var _toPage = widget.initial?.toPage ?? 0;
  late final _text = TextEditingController(text: (widget.initial?.uri ?? '').replaceFirst(RegExp(r'^(mailto:|tel:)'), ''));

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
              initialValue: _toPage.clamp(0, widget.pages - 1),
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
          onPressed: page || _uri != null ? () => Navigator.pop<LinkTarget>(context, page ? (uri: null, toPage: _toPage) : (uri: _uri, toPage: null)) : null,
          child: Text(widget.initial == null ? l.commonAdd : l.commonDone),
        ),
      ],
    );
  }
}

import 'dart:io';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;
import 'package:pdfrx/pdfrx.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/database/database.dart';
import '../../core/design_system/design_system.dart';
import '../../core/files/document_repository.dart';
import '../../core/pdf/pdf_ops.dart';
import '../../core/pdf/pdfium_edit.dart';
import '../../core/pdf/sf_ops.dart';
import '../../core/pdf/table_extract.dart';
import '../../core/utilities/l10n_x.dart';
import '../forms/forms_screen.dart' show formTabs;
import '../page_organizer/page_grid.dart' show pickPageSheet;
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
  _Field(this.page, this.rect, this.kind, this.name, {this.options = const []}) : id = _newId();
  final String id;
  final int page;
  Rect rect;
  final NewFieldKind kind;
  String name;
  final List<String> options;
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
      NewFieldKind.dropdown => l.formFieldDropdown,
      NewFieldKind.signature => l.formFieldSignature,
    };
  }

  IconData _kindIcon(NewFieldKind k) => switch (k) {
    NewFieldKind.text => Icons.short_text_rounded,
    NewFieldKind.multiline => Icons.notes_rounded,
    NewFieldKind.checkbox => Icons.check_box_outlined,
    NewFieldKind.dropdown => Icons.arrow_drop_down_circle_outlined,
    NewFieldKind.signature => Icons.draw_outlined,
  };

  /// One line of text from the user ([initial] prefilled); null when cancelled.
  Future<String?> _ask(String title, {String initial = '', String? hint}) async {
    final l = context.l10n;
    final ctrl = TextEditingController(text: initial);
    final v = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(title),
        content: TextField(
          controller: ctrl,
          autofocus: true,
          decoration: InputDecoration(hintText: hint),
          onSubmitted: (v) => Navigator.pop(ctx, v),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: Text(l.commonCancel)),
          FilledButton(onPressed: () => Navigator.pop(ctx, ctrl.text), child: Text(l.commonSave)),
        ],
      ),
    );
    ctrl.dispose();
    return v;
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
            final fields = [for (final f in _fields) NewField(f.page, f.rect, f.kind, f.name, options: f.options)];
            final bytes = await addFormFields(await File(doc.path).readAsBytes(), fields, password: password);
            return ToolOutput([ToolResultFile(name: '${p.basenameWithoutExtension(doc.displayName)} form.pdf', sourceType: SourceType.edited, bytes: bytes)]);
          },
          body: Column(
            children: [
              Padding(padding: const EdgeInsets.fromLTRB(PSpace.md, PSpace.md, PSpace.md, 0), child: formTabs(context, doc.id, builder: true)),
              PdfNovaHScroll(
                padding: const EdgeInsets.fromLTRB(PSpace.md, PSpace.sm, PSpace.md, 0),
                children: [for (final k in NewFieldKind.values) PdfNovaFilterChip(label: _kindLabel(k), icon: _kindIcon(k), selected: _kind == k, onTap: () => setState(() => _kind = k))],
              ),
              Expanded(
                child: Stack(children: [Positioned.fill(child: Padding(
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
                          onCreate: (r) async {
                            // Checkboxes are square; a quick drag still gives a usable box.
                            final side = r.shortestSide.clamp(12, 24).toDouble();
                            final kind = _kind;
                            final rect = kind == NewFieldKind.checkbox ? Rect.fromLTWH(r.left, r.top, side, side) : r;
                            var options = const <String>[];
                            if (kind == NewFieldKind.dropdown) {
                              final raw = await _ask(l.formDropdownOptions, hint: l.formDropdownOptionsHint);
                              options = [
                                for (final o in (raw ?? '').split(','))
                                  if (o.trim().isNotEmpty) o.trim(),
                              ];
                              if (options.isEmpty || !mounted) return;
                            }
                            final n = _fields.where((f) => f.kind == kind).length + 1;
                            final f = _Field(page, rect, kind, '${_kindLabel(kind)} $n', options: options);
                            setState(() {
                              _fields.add(f);
                              _selected = f.id;
                            });
                          },
                          onUpdate: (id, r) => setState(() => _fields.firstWhere((f) => f.id == id).rect = r),
                          actionsFor: (b) => [
                            (
                              icon: Icons.edit_outlined,
                              label: l.formRename,
                              destructive: false,
                              onTap: () async {
                                final f = _fields.firstWhere((f) => f.id == b.id);
                                final v = await _ask(l.formRename, initial: f.name);
                                if (v != null && v.trim().isNotEmpty && mounted) setState(() => f.name = v.trim());
                              },
                            ),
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
                )),
                  // The page navigator floats over the page (owner, round 8 #3).
                  if (count > 1) Positioned(left: 0, right: 0, bottom: 4, child: EditorPageBar(page: page, count: count, onPage: (v) => setState(() { _page = v; _selected = null; }))),
                ]),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: PSpace.md),
                child: Text(
                  _fields.isEmpty ? l.formDrawHint : '${l.formFieldsCount(_fields.length)} • ${l.formDrawHint}',
                  textAlign: TextAlign.center,
                  style: PType.labelMd.copyWith(color: c.textTertiary),
                ),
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
  final _field = TextEditingController(); // the selected link's address (Link configuration)
  LinkLook _look = LinkLook.invisible; // how new / edited links look in the saved PDF
  bool _pulse = true; // "push" highlight when a link is tapped in a PDF reader
  bool _external = false; // Test opens web links in the browser app instead of in-app
  bool _reorder = false;
  final _reordered = <int>{}; // pages whose link order changed: their links are rewritten in the new order
  bool _canvasTouch = false;

  static const _existingColor = Color(0xFF0891B2);
  static const _highlightColor = Color(0xFFE0A800);

  int get _changes => _links.where((k) => k.changed && !(k.original == null && k.deleted)).length + _highlights.length;

  void _ensurePage(Document doc, String? password, int i) {
    if (pdf == null || _data.containsKey(i) || _loading.contains(i)) return;
    _loading.add(i);
    _loadPage(pdf!, doc.path, password, i).then(
      (d) {
        if (!mounted) return;
        setState(() {
          _data[i] = d;
          for (final k in d.links) {
            _links.add(_Link(i, k.rect, k.target, original: k));
          }
        });
      },
      onError: (_) {
        // No text or links readable (e.g. a damaged page): areas can still be drawn by hand.
        if (mounted) setState(() => _data[i] = (words: const [], images: const [], links: const []));
      },
    );
  }

  String _label(LinkTarget t) => t.toPage != null ? '→ ${context.l10n.linkToPage(t.toPage! + 1)}' : (t.uri ?? '').replaceFirst(RegExp(r'^(https?://|mailto:|tel:)'), '');

  IconData _icon(LinkTarget t) => t.toPage != null
      ? Icons.find_in_page_outlined
      : ((t.uri ?? '').startsWith('mailto:') ? Icons.alternate_email_rounded : ((t.uri ?? '').startsWith('tel:') ? Icons.call_outlined : Icons.public_rounded));

  /// Tries a link: web, email and phone links open in their app; page links show that page here.
  Future<void> _test(LinkTarget t) async {
    if (t.toPage != null) {
      setState(() {
        _page = t.toPage!;
        _selected = null;
      });
      return;
    }
    final uri = Uri.tryParse(t.uri ?? '');
    final web = uri != null && (uri.scheme == 'http' || uri.scheme == 'https');
    if (uri == null || !await launchUrl(uri, mode: web && !_external ? LaunchMode.inAppBrowserView : LaunchMode.externalApplication)) {
      if (mounted) showPdfNovaSnack(context, context.l10n.linkCantOpen);
    }
  }

  Future<LinkTarget?> _askTarget(int pages, {LinkTarget? initial}) => showDialog<LinkTarget>(
    context: context,
    builder: (_) => _LinkTargetDialog(pages: pages, initial: initial),
  );

  static bool _validTarget(LinkTarget t) {
    if (t.toPage != null) return true;
    final u = t.uri ?? '';
    if (u.startsWith('mailto:')) return RegExp(r'^mailto:[\w.+-]+@[\w-]+(\.[\w-]+)+$').hasMatch(u);
    if (u.startsWith('tel:')) return RegExp(r'^tel:\+?\d{6,15}$').hasMatch(u);
    final uri = Uri.tryParse(u);
    return uri != null && (uri.scheme == 'http' || uri.scheme == 'https') && uri.host.contains('.');
  }

  _LinkKind _kindOf(LinkTarget t) => t.toPage != null ? _LinkKind.page : ((t.uri ?? '').startsWith('mailto:') ? _LinkKind.email : ((t.uri ?? '').startsWith('tel:') ? _LinkKind.phone : _LinkKind.web));

  /// The selected link's destination typed in the Link configuration card.
  void _typed(_Link k, _LinkKind kind, String text) {
    final t = text.trim();
    setState(
      () => k.target = switch (kind) {
        _LinkKind.web => (uri: t.isEmpty ? '' : (t.contains('://') ? t : 'https://$t'), toPage: null),
        _LinkKind.email => (uri: 'mailto:$t', toPage: null),
        _LinkKind.phone => (uri: 'tel:${t.replaceAll(RegExp(r'[\s().-]'), '')}', toPage: null),
        _LinkKind.page => (uri: null, toPage: k.target.toPage ?? 0),
      },
    );
  }

  void _select(String? id) {
    final k = _links.where((k) => k.id == id).firstOrNull;
    _field.text = k == null || k.target.toPage != null ? '' : (k.target.uri ?? '').replaceFirst(RegExp(r'^(mailto:|tel:)'), '');
    setState(() => _selected = id);
  }

  @override
  void dispose() {
    _field.dispose();
    super.dispose();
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
        _ensurePage(doc, password, page);
        final data = _data[page];
        final onPage = [
          for (final k in _links)
            if (k.page == page && !k.deleted) k,
        ];
        final sel = _links.where((k) => k.id == _selected && !k.deleted).firstOrNull;
        final kind = sel == null ? null : _kindOf(sel.target);

        Widget card(List<Widget> children) => Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(color: c.card, borderRadius: BorderRadius.circular(PRadius.card), boxShadow: PShadow.card(c)),
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: children),
        );

        Widget tile({required IconData icon, required String title, required String sub, required bool on, VoidCallback? onTap}) => Semantics(
          button: true,
          selected: on,
          child: Material(
            color: on ? c.brandTint.withValues(alpha: .6) : c.surfaceContainer.withValues(alpha: .6),
            borderRadius: BorderRadius.circular(PRadius.card),
            child: InkWell(
              onTap: onTap,
              borderRadius: BorderRadius.circular(PRadius.card),
              child: Padding(
                padding: const EdgeInsets.all(8),
                child: Row(
                  children: [
                    Container(
                      width: 28,
                      height: 28,
                      decoration: BoxDecoration(color: on ? c.brandStrong : Colors.transparent, borderRadius: BorderRadius.circular(PRadius.sm)),
                      child: Icon(icon, size: 18, color: on ? Colors.white : (onTap == null ? c.textTertiary : c.textSecondary)),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            title,
                            style: PType.labelMd.copyWith(color: on ? c.brandStrong : (onTap == null ? c.textTertiary : c.textPrimary), fontWeight: FontWeight.w600),
                          ),
                          Text(
                            sub,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: PType.labelSm.copyWith(color: c.textSecondary),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );

        Widget head(IconData icon, String title, Widget? trailing) => Row(
          children: [
            Icon(icon, size: 18, color: c.brandStrong),
            const SizedBox(width: 6),
            Expanded(
              child: Text(title, style: PType.titleSm.copyWith(color: c.textPrimary)),
            ),
            ?trailing,
          ],
        );

        Widget toggle(IconData icon, String title, String sub, bool value, ValueChanged<bool> onChanged) => Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(color: c.surfaceContainer.withValues(alpha: .5), borderRadius: BorderRadius.circular(PRadius.card)),
          child: Row(
            children: [
              Icon(icon, size: 20, color: c.brandStrong),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: PType.labelMd.copyWith(color: c.textPrimary, fontWeight: FontWeight.w600),
                    ),
                    Text(sub, style: PType.labelSm.copyWith(color: c.textSecondary)),
                  ],
                ),
              ),
              StitchToggle(value: value, onChanged: onChanged, semanticLabel: title),
            ],
          ),
        );

        final canvas = pdf == null || data == null
            ? const SizedBox(height: 240, child: Center(child: CircularProgressIndicator()))
            : Listener(
                onPointerDown: (_) => setState(() => _canvasTouch = true),
                onPointerUp: (_) => setState(() => _canvasTouch = false),
                onPointerCancel: (_) => setState(() => _canvasTouch = false),
                child: ConstrainedBox(
                  constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(context).height * .62),
                  child: AspectRatio(
                    aspectRatio: pdf!.pages[page].width / pdf!.pages[page].height,
                    child: PageBoxEditor(
                      pageSize: Size(pdf!.pages[page].width, pdf!.pages[page].height),
                      pageKey: page,
                      page: PdfPageView(document: pdf!, pageNumber: page + 1, maximumDpi: 220),
                      words: data.words,
                      images: data.images,
                      boxes: [
                        for (final h in _highlights)
                          if (h.page == page) EditableBox(h.id, h.rect, color: _highlightColor),
                        for (final k in onPage) EditableBox(k.id, k.rect, label: _label(k.target), color: k.original != null && !k.changed ? _existingColor : null),
                      ],
                      selectedId: _selected,
                      onSelect: _select,
                      onCreate: (r) async {
                        final t = await _askTarget(count);
                        if (t == null || !mounted) return;
                        final k = _Link(page, r, t);
                        _links.add(k);
                        _select(k.id);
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
                                if (t != null && mounted) {
                                  link.target = t;
                                  _select(link.id);
                                }
                              },
                            ),
                          (icon: Icons.delete_outline_rounded, label: l.commonDelete, destructive: true, onTap: () => _delete(b.id)),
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
                              showPdfNovaSnack(context, l.commonCopied);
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
                            // One link area per line of the selection.
                            final added = [for (final r in areas) _Link(page, r.inflate(1), t)];
                            _links.addAll(added);
                            _select(added.last.id);
                            clear();
                          },
                        ),
                      ],
                    ),
                  ),
                ),
              );

        return ToolScaffold(
          toolId: 'add_links',
          title: l.toolAddLinks,
          actionLabel: l.linksSaveEmbed(_changes),
          actionIcon: Icons.save_outlined,
          canRun: _changes > 0 && _links.where((k) => !k.deleted && k.changed).every((k) => _validTarget(k.target)),
          unsavedChanges: _changes > 0,
          secondaryAction: (
            label: l.imgDiscard,
            icon: Icons.close_rounded,
            onPressed: _changes == 0
                ? null
                : () async {
                    final ok = await showPdfNovaConfirm(context, title: l.linkDiscardTitle, message: l.linkDiscardBody, confirmLabel: l.imgDiscard, icon: Icons.link_off_rounded);
                    if (!ok || !mounted) return;
                    setState(() {
                      _links.removeWhere((k) => k.original == null);
                      for (final k in _links) {
                        k
                          ..deleted = false
                          ..rect = k.original!.rect
                          ..target = k.original!.target;
                      }
                      _highlights.clear();
                      _reordered.clear();
                      _selected = null;
                    });
                  },
          ),
          run: (progress) async {
            progress.indeterminate(null);
            bool redo(_Link k) => k.changed || (k.original != null && _reordered.contains(k.page));
            final bytes = await editLinks(
              await File(doc.path).readAsBytes(),
              password: password,
              remove: [
                for (final k in _links)
                  if (k.original != null && redo(k)) (k.page, k.original!.rect),
              ],
              add: [
                for (final k in _links)
                  if (!k.deleted && (redo(k) || _reordered.contains(k.page))) NewLink(k.page, k.rect, uri: k.target.uri, toPage: k.target.toPage),
              ],
              highlights: [for (final h in _highlights) (h.page, h.rect)],
              look: _look,
              pushOnTouch: _pulse,
            );
            return ToolOutput([ToolResultFile(name: '${p.basenameWithoutExtension(doc.displayName)} links.pdf', sourceType: SourceType.edited, bytes: bytes)]);
          },
          body: ListView(
            physics: _canvasTouch ? const NeverScrollableScrollPhysics() : null,
            padding: const EdgeInsets.fromLTRB(PSpace.margin, 12, PSpace.margin, 24),
            children: [
              // Document bar
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(color: c.card, borderRadius: BorderRadius.circular(PRadius.card), boxShadow: PShadow.card(c)),
                child: Row(
                  children: [
                    Container(
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(color: c.surfaceContainer.withValues(alpha: .6), borderRadius: BorderRadius.circular(PRadius.sm)),
                      child: Icon(Icons.picture_as_pdf_outlined, size: 20, color: c.brandStrong),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            doc.displayName,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: PType.titleSm.copyWith(color: c.textPrimary),
                          ),
                          Text.rich(
                            TextSpan(
                              children: [
                                TextSpan(text: l.commonPageOf(page + 1, count)),
                                const TextSpan(text: '  •  '),
                                TextSpan(
                                  text: l.linkActiveCount(_links.where((k) => !k.deleted).length),
                                  style: TextStyle(color: c.brandStrong),
                                ),
                              ],
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: PType.labelSm.copyWith(color: c.textSecondary),
                          ),
                        ],
                      ),
                    ),
                    if (count > 1)
                      Material(
                        color: c.surfaceContainer,
                        borderRadius: BorderRadius.circular(PRadius.sm),
                        child: InkWell(
                          borderRadius: BorderRadius.circular(PRadius.sm),
                          onTap: pdf == null
                              ? null
                              : () async {
                                  final v = await pickPageSheet(context, pdf!, page);
                                  if (v != null && mounted) {
                                    setState(() {
                                      _page = v;
                                      _selected = null;
                                    });
                                  }
                                },
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(Icons.swap_vert_rounded, size: 16, color: c.brandStrong),
                                const SizedBox(width: 4),
                                Text(
                                  l.viewerPages,
                                  style: PType.labelSm.copyWith(color: c.brandStrong, fontWeight: FontWeight.w600),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              head(Icons.touch_app_outlined, l.linkCanvas, StitchBadge(l.linkInteractive, tone: StitchBadgeTone.brand, pill: true)),
              const SizedBox(height: 8),
              Container(
                decoration: BoxDecoration(color: c.card, borderRadius: BorderRadius.circular(PRadius.card), boxShadow: PShadow.card(c)),
                clipBehavior: Clip.antiAlias,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Container(
                      color: c.surfaceContainer.withValues(alpha: .5),
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                      child: Row(
                        children: [
                          Icon(Icons.verified_outlined, size: 14, color: c.tertiary),
                          const SizedBox(width: 4),
                          Expanded(
                            child: Text(
                              l.linkTapToResize,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: PType.labelSm.copyWith(color: c.textSecondary),
                            ),
                          ),
                          if (count > 1) ...[
                            IconButton(
                              tooltip: l.editPrevPage,
                              visualDensity: VisualDensity.compact,
                              icon: const Icon(Icons.chevron_left_rounded, size: 20),
                              onPressed: page > 0
                                  ? () => setState(() {
                                      _page = page - 1;
                                      _selected = null;
                                    })
                                  : null,
                            ),
                            IconButton(
                              tooltip: l.editNextPage,
                              visualDensity: VisualDensity.compact,
                              icon: const Icon(Icons.chevron_right_rounded, size: 20),
                              onPressed: page < count - 1
                                  ? () => setState(() {
                                      _page = page + 1;
                                      _selected = null;
                                    })
                                  : null,
                            ),
                          ],
                        ],
                      ),
                    ),
                    Padding(padding: const EdgeInsets.all(12), child: canvas),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
                      child: Text(l.linkDrawHint, style: PType.labelSm.copyWith(color: c.textSecondary)),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              card([
                Row(
                  children: [
                    Container(
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(color: c.brandTint, borderRadius: BorderRadius.circular(PRadius.sm)),
                      child: Icon(Icons.link_rounded, size: 20, color: c.brandStrong),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(l.linkConfig, style: PType.titleMd.copyWith(color: c.textPrimary)),
                          Text(sel == null ? l.linkSelectHint : l.linkConfigSub, style: PType.bodySm.copyWith(color: c.textSecondary)),
                        ],
                      ),
                    ),
                    if (sel != null)
                      IconButton(
                        tooltip: l.linkDeselect,
                        style: IconButton.styleFrom(backgroundColor: c.surfaceContainer.withValues(alpha: .6)),
                        icon: Icon(Icons.refresh_rounded, size: 18, color: c.textSecondary),
                        onPressed: () => _select(null),
                      ),
                  ],
                ),
                const SizedBox(height: 12),
                Text(
                  l.linkDestType,
                  style: PType.labelMd.copyWith(color: c.textPrimary, fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 8),
                GridView.count(
                  crossAxisCount: 2,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  mainAxisSpacing: 8,
                  crossAxisSpacing: 8,
                  childAspectRatio: 3 / MediaQuery.textScalerOf(context).scale(1).clamp(1, 1.6),
                  children: [
                    for (final (k, icon, title, sub) in [
                      (_LinkKind.web, Icons.public_rounded, l.linkWebsite, l.linkWebSub),
                      (_LinkKind.page, Icons.auto_stories_outlined, l.linkInternalPage, l.linkPageSub),
                      (_LinkKind.email, Icons.mail_outline_rounded, l.linkEmail, 'mailto:'),
                      (_LinkKind.phone, Icons.call_outlined, l.linkPhone, 'tel:'),
                    ])
                      tile(
                        icon: icon,
                        title: title,
                        sub: sub,
                        on: kind == k,
                        onTap: sel == null
                            ? null
                            : () {
                                _field.clear();
                                _typed(sel, k, '');
                              },
                      ),
                  ],
                ),
                if (sel != null) ...[
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: Text(switch (kind!) {
                          _LinkKind.web => l.linkTargetUrl,
                          _LinkKind.page => l.linkTargetPage,
                          _LinkKind.email => l.linkTargetEmail,
                          _LinkKind.phone => l.linkTargetPhone,
                        }, style: PType.labelMd.copyWith(color: c.textPrimary, fontWeight: FontWeight.w600)),
                      ),
                      if (kind == _LinkKind.web && (sel.target.uri ?? '').startsWith('https://')) Text(l.linkHttps, style: PType.labelSm.copyWith(color: c.textSecondary)),
                    ],
                  ),
                  const SizedBox(height: 6),
                  if (kind == _LinkKind.page)
                    DropdownButtonFormField<int>(
                      key: ValueKey('page-${sel.id}'),
                      initialValue: (sel.target.toPage ?? 0).clamp(0, count - 1),
                      items: [for (var i = 0; i < count; i++) DropdownMenuItem(value: i, child: Text(l.linkToPage(i + 1)))],
                      onChanged: (v) => setState(() => sel.target = (uri: null, toPage: v ?? 0)),
                    )
                  else
                    TextField(
                      controller: _field,
                      keyboardType: switch (kind) {
                        _LinkKind.email => TextInputType.emailAddress,
                        _LinkKind.phone => TextInputType.phone,
                        _ => TextInputType.url,
                      },
                      decoration: InputDecoration(
                        prefixIcon: Icon(Icons.link_rounded, size: 18, color: c.brandStrong),
                        hintText: switch (kind) {
                          _LinkKind.email => 'name@example.com',
                          _LinkKind.phone => '+1 555 0100',
                          _ => 'https://example.com',
                        },
                        suffixIcon: _field.text.isEmpty
                            ? null
                            : IconButton(
                                tooltip: MaterialLocalizations.of(context).deleteButtonTooltip,
                                icon: const Icon(Icons.cancel_outlined, size: 18),
                                onPressed: () {
                                  _field.clear();
                                  _typed(sel, kind, '');
                                },
                              ),
                      ),
                      onChanged: (v) => _typed(sel, kind, v),
                    ),
                  const SizedBox(height: 8),
                  Wrap(
                    alignment: WrapAlignment.spaceBetween,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    runSpacing: 6,
                    children: [
                      _validTarget(sel.target)
                          ? StitchBadge(l.linkValid, icon: Icons.check_circle_outline_rounded, pill: true)
                          : StitchBadge(l.linkInvalid, icon: Icons.error_outline_rounded, tone: StitchBadgeTone.error, pill: true),
                      TextButton.icon(
                        onPressed: _validTarget(sel.target) ? () => _test(sel.target) : null,
                        icon: const Icon(Icons.open_in_new_rounded, size: 16),
                        label: Text(l.linkTest),
                        iconAlignment: IconAlignment.end,
                      ),
                    ],
                  ),
                ],
                const SizedBox(height: 16),
                Text(l.linkAppearance, style: PType.titleSm.copyWith(color: c.textPrimary)),
                const SizedBox(height: 4),
                Text(l.linkPresentation, style: PType.labelSm.copyWith(color: c.textSecondary)),
                const SizedBox(height: 8),
                Row(
                  children: [
                    for (final (i, (look, icon, label)) in [
                      (LinkLook.invisible, Icons.layers_clear_outlined, l.linkLookInvisible),
                      (LinkLook.underline, Icons.format_underlined_rounded, l.linkLookLine),
                      (LinkLook.box, Icons.crop_square_rounded, l.linkLookBox),
                    ].indexed) ...[
                      if (i > 0) const SizedBox(width: 8),
                      Expanded(
                        child: Semantics(
                          button: true,
                          selected: _look == look,
                          child: Material(
                            color: _look == look ? c.brandTint.withValues(alpha: .6) : c.surfaceContainer.withValues(alpha: .6),
                            borderRadius: BorderRadius.circular(PRadius.card),
                            child: InkWell(
                              borderRadius: BorderRadius.circular(PRadius.card),
                              onTap: () => setState(() => _look = look),
                              child: Padding(
                                padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
                                child: Column(
                                  children: [
                                    Icon(icon, size: 18, color: _look == look ? c.brandStrong : c.textPrimary),
                                    const SizedBox(height: 4),
                                    Text(
                                      label,
                                      textAlign: TextAlign.center,
                                      style: PType.labelSm.copyWith(color: _look == look ? c.brandStrong : c.textPrimary, fontWeight: _look == look ? FontWeight.w600 : FontWeight.w500),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 12),
                toggle(Icons.animation_rounded, l.linkPulse, l.linkPulseSub, _pulse, (v) => setState(() => _pulse = v)),
                const SizedBox(height: 8),
                toggle(Icons.tab_outlined, l.linkExternal, l.linkExternalSub, _external, (v) => setState(() => _external = v)),
              ]),
              const SizedBox(height: 16),
              head(
                Icons.format_list_bulleted_rounded,
                l.linkPageList(page + 1, onPage.length),
                onPage.length > 1 ? TextButton(onPressed: () => setState(() => _reorder = !_reorder), child: Text(_reorder ? l.commonDone : l.linkReorder)) : null,
              ),
              const SizedBox(height: 8),
              for (final (n, k) in onPage.indexed) ...[
                Material(
                  color: c.card,
                  borderRadius: BorderRadius.circular(PRadius.card),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(PRadius.card),
                    onTap: () => _select(k.id),
                    child: Container(
                      padding: const EdgeInsets.fromLTRB(8, 8, 4, 8),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(PRadius.card),
                        border: Border.all(color: _selected == k.id ? c.brandStrong.withValues(alpha: .4) : c.border),
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 36,
                            height: 36,
                            decoration: BoxDecoration(
                              color: switch (_kindOf(k.target)) {
                                _LinkKind.web => c.brandTint,
                                _LinkKind.page => c.surfaceContainer,
                                _ => c.tertiary.withValues(alpha: .12),
                              },
                              borderRadius: BorderRadius.circular(PRadius.sm),
                            ),
                            child: Icon(_icon(k.target), size: 20, color: _kindOf(k.target) == _LinkKind.email || _kindOf(k.target) == _LinkKind.phone ? c.tertiary : c.brandStrong),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Wrap(
                                  spacing: 6,
                                  crossAxisAlignment: WrapCrossAlignment.center,
                                  children: [
                                    Text(k.original == null ? l.linkNew : (k.changed ? l.linkEdited : l.linkExisting), style: PType.titleSm.copyWith(color: c.textPrimary)),
                                    if (_selected == k.id) StitchBadge(l.linkActive, tone: StitchBadgeTone.brand),
                                  ],
                                ),
                                Text(
                                  k.target.toPage != null ? l.linkJumpTo(k.target.toPage! + 1) : (k.target.uri ?? ''),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: PType.bodySm.copyWith(color: c.textSecondary),
                                ),
                              ],
                            ),
                          ),
                          if (_reorder) ...[
                            IconButton(tooltip: l.linkMoveUp, icon: const Icon(Icons.arrow_upward_rounded, size: 18), onPressed: n > 0 ? () => _move(k, onPage[n - 1]) : null),
                            IconButton(tooltip: l.linkMoveDown, icon: const Icon(Icons.arrow_downward_rounded, size: 18), onPressed: n < onPage.length - 1 ? () => _move(k, onPage[n + 1]) : null),
                          ] else ...[
                            IconButton(
                              tooltip: l.linkTest,
                              icon: Icon(Icons.open_in_new_rounded, size: 18, color: c.textSecondary),
                              onPressed: _validTarget(k.target) ? () => _test(k.target) : null,
                            ),
                            IconButton(
                              tooltip: l.commonEdit,
                              icon: Icon(Icons.edit_outlined, size: 18, color: c.textSecondary),
                              onPressed: () async {
                                final t = await _askTarget(count, initial: k.target);
                                if (t != null && mounted) {
                                  k.target = t;
                                  _select(k.id);
                                }
                              },
                            ),
                            IconButton(
                              tooltip: l.commonDelete,
                              icon: Icon(Icons.delete_outline_rounded, size: 18, color: c.textSecondary),
                              onPressed: () => _delete(k.id),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 8),
              ],
              Material(
                color: c.surfaceContainer.withValues(alpha: .6),
                borderRadius: BorderRadius.circular(PRadius.card),
                child: InkWell(
                  borderRadius: BorderRadius.circular(PRadius.card),
                  onTap: pdf == null
                      ? null
                      : () async {
                          final pg = pdf!.pages[page];
                          final t = await _askTarget(count);
                          if (t == null || !mounted) return;
                          final k = _Link(page, Rect.fromCenter(center: Offset(pg.width / 2, pg.height / 2), width: math.min(180, pg.width * .5), height: 36), t);
                          _links.add(k);
                          _select(k.id);
                        },
                  child: SizedBox(
                    height: 48,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.add_circle_outline_rounded, size: 20, color: c.brandStrong),
                        const SizedBox(width: 8),
                        Text(
                          l.linkDrawNew,
                          style: PType.labelMd.copyWith(color: c.brandStrong, fontWeight: FontWeight.w600),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  void _delete(String id) => setState(() {
    final link = _links.where((k) => k.id == id).firstOrNull;
    if (link == null) {
      _highlights.removeWhere((h) => h.id == id);
    } else if (link.original != null) {
      link.deleted = true;
    } else {
      _links.remove(link);
    }
    if (_selected == id) _selected = null;
  });

  /// Swaps two links in the page's order (screen-reader / tab order in the saved PDF).
  void _move(_Link a, _Link b) => setState(() {
    final i = _links.indexOf(a), j = _links.indexOf(b);
    _links[i] = b;
    _links[j] = a;
    _reordered.add(a.page);
  });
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
                PdfNovaFilterChip(label: label, selected: _kind == k, onTap: () => setState(() => _kind = k)),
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

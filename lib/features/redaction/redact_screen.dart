import 'package:flutter/material.dart';
import 'package:path/path.dart' as p;
import 'package:pdfrx/pdfrx.dart';

import '../../core/design_system/design_system.dart';
import '../../core/files/document_repository.dart';
import '../../core/pdf/redaction.dart';
import '../../core/utilities/l10n_x.dart';
import '../page_organizer/page_grid.dart';
import '../pdf_editor/editor_workspace.dart';
import '../pdf_tools/box_editor.dart';
import '../tools/tool_document.dart';
import '../tools/tool_scaffold.dart';

/// A redaction box while preparing: movable, resizable and deletable. [term] and [found] remember a search
/// match, so "the term is gone" is only verified for terms whose matches were all kept as found.
class _Mark {
  _Mark(this.page, this.rect, {this.term}) : id = '${_next++}', found = rect;
  static var _next = 0;
  final String id;
  final int page;
  Rect rect;
  final String? term;
  final Rect found;
}

/// True redaction in two clear steps. Preview: marks are boxes you can move, resize or delete; nothing is
/// removed. Apply redactions: pages with marks are rebuilt as images with the areas burned in, then the output
/// is verified (searched terms must be gone) before saving. Applied redactions can't be undone.
class RedactScreen extends StatefulWidget {
  const RedactScreen({super.key, required this.docId});
  final String docId;
  @override
  State<RedactScreen> createState() => _RedactScreenState();
}

class _RedactScreenState extends State<RedactScreen> {
  final _marks = <_Mark>[];
  final _terms = <String>[];
  final _termCounts = <String, int>{};
  final _search = TextEditingController();
  int _page = 0;
  String? _selected;
  bool _searching = false;

  RedactionMap get _map {
    final m = <int, List<Rect>>{};
    for (final k in _marks) {
      m.putIfAbsent(k.page, () => []).add(k.rect);
    }
    return m;
  }

  /// Terms whose every match is still marked where it was found. A moved or deleted match means the user chose to
  /// keep that occurrence, so the term may legitimately remain in the output.
  List<String> get _verifiableTerms => [
    for (final t in _terms)
      if (_marks.where((k) => k.term == t).length == _termCounts[t] && _marks.where((k) => k.term == t).every((k) => k.rect == k.found)) t,
  ];

  Future<void> _markTerm(PdfDocument pdf) async {
    final term = _search.text.trim();
    if (term.isEmpty || _terms.contains(term)) return;
    setState(() => _searching = true);
    try {
      final found = await findTermRects(pdf, term);
      if (!mounted) return;
      if (found.isEmpty) {
        showPaperlySnack(context, context.l10n.redactNoMatches(term));
        return;
      }
      final n = found.values.fold(0, (a, b) => a + b.length);
      setState(() {
        _terms.add(term);
        _termCounts[term] = n;
        for (final e in found.entries) {
          for (final r in e.value) {
            _marks.add(_Mark(e.key, r, term: term));
          }
        }
        _page = found.keys.reduce((a, b) => a < b ? a : b);
        _selected = null;
        _search.clear();
      });
      showPaperlySnack(context, context.l10n.redactMatches(n, term));
    } finally {
      if (mounted) setState(() => _searching = false);
    }
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final c = context.pc;
    return ToolDocument(
      docId: widget.docId,
      builder: (context, doc, password) => PdfDocLoader(
        path: doc.path,
        password: password,
        builder: (context, pdf) => ToolScaffold(
          toolId: 'redact',
          title: l.toolRedact,
          subtitle: Text(
            doc.displayName,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: PType.bodySm.copyWith(color: c.textSecondary),
          ),
          unsavedChanges: _marks.isNotEmpty,
          successTitle: l.redactDone,
          actions: [
            PaperlyIconButton(
              icon: Icons.layers_clear_outlined,
              tooltip: l.redactClearAll,
              onPressed: _marks.isEmpty
                  ? null
                  : () => setState(() {
                      _marks.clear();
                      _terms.clear();
                      _selected = null;
                    }),
            ),
          ],
          actionLabel: l.redactApply(_marks.length),
          actionIcon: Icons.format_strikethrough_rounded,
          canRun: _marks.isNotEmpty,
          bottomExtra: Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Text(l.redactInfo, textAlign: TextAlign.center, style: PType.labelSm.copyWith(color: c.textTertiary)),
          ),
          run: (progress) async {
            final bytes = await redactPdf(
              doc.path,
              _map,
              password: password,
              mustNotContain: _verifiableTerms,
              onProgress: (d, t) {
                progress.report(d, t, label: l.redactProcessing);
                if (d == t) progress.indeterminate(l.redactVerifying);
              },
            );
            return ToolOutput([ToolResultFile(name: '${p.basenameWithoutExtension(doc.displayName)} redacted.pdf', sourceType: SourceType.redacted, bytes: bytes)]);
          },
          body: Column(
            children: [
              EditorInfoBar(icon: Icons.visibility_outlined, text: l.redactPreviewBanner),
              Padding(
                padding: const EdgeInsets.fromLTRB(PSpace.md, PSpace.sm, PSpace.md, 0),
                child: Row(
                  children: [
                    Expanded(
                      child: PaperlySearchField(hint: l.redactSearchHint, controller: _search, onSubmitted: (_) => _markTerm(pdf)),
                    ),
                    const SizedBox(width: PSpace.sm),
                    _searching
                        ? const SizedBox.square(
                            dimension: 44,
                            child: Padding(padding: EdgeInsets.all(12), child: CircularProgressIndicator(strokeWidth: 2)),
                          )
                        : PaperlyIconButton(icon: Icons.playlist_add_check_rounded, tooltip: l.redactMarkAll, tinted: true, color: c.brand, onPressed: () => _markTerm(pdf)),
                  ],
                ),
              ),
              if (_terms.isNotEmpty)
                SizedBox(
                  height: 44,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.fromLTRB(PSpace.md, 8, PSpace.md, 0),
                    children: [
                      for (final t in _terms)
                        Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: PaperlyTag(t, icon: Icons.search_rounded),
                        ),
                    ],
                  ),
                ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.all(PSpace.md),
                  child: PageBoxEditor(
                    pageSize: Size(pdf.pages[_page].width, pdf.pages[_page].height),
                    pageKey: _page,
                    page: PdfPageView(document: pdf, pageNumber: _page + 1, maximumDpi: 220),
                    previewDraw: true,
                    drawColor: c.error,
                    minSize: 4,
                    boxes: [
                      for (final k in _marks)
                        if (k.page == _page) EditableBox(k.id, k.rect, preview: true, label: l.redactPreviewLabel),
                    ],
                    selectedId: _selected,
                    onSelect: (id) => setState(() => _selected = id),
                    onCreate: (r) => setState(() {
                      final m = _Mark(_page, r);
                      _marks.add(m);
                      _selected = m.id;
                    }),
                    onUpdate: (id, r) => setState(() => _marks.firstWhere((k) => k.id == id).rect = r),
                    actionsFor: (b) => [
                      (
                        icon: Icons.delete_outline_rounded,
                        label: l.commonDelete,
                        destructive: true,
                        onTap: () => setState(() {
                          _marks.removeWhere((k) => k.id == b.id);
                          _selected = null;
                        }),
                      ),
                    ],
                  ),
                ),
              ),
              Text(
                l.redactHint,
                textAlign: TextAlign.center,
                style: PType.labelMd.copyWith(color: c.textTertiary),
              ),
              EditorPageBar(
                page: _page,
                count: pdf.pages.length,
                onPage: (v) => setState(() {
                  _page = v;
                  _selected = null;
                }),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

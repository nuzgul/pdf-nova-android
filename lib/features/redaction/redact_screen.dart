import 'package:flutter/material.dart';
import 'package:path/path.dart' as p;
import 'package:pdfrx/pdfrx.dart';

import '../../core/design_system/design_system.dart';
import '../../core/files/document_repository.dart';
import '../../core/pdf/redaction.dart';
import '../../core/utilities/l10n_x.dart';
import '../page_organizer/page_grid.dart';
import '../pdf_editor/editor_workspace.dart';
import '../tools/tool_document.dart';
import '../tools/tool_scaffold.dart';

/// True redaction: mark areas (drag) or search terms; pages with marks are rebuilt as images with the
/// areas burned in, then the output is verified before saving.
class RedactScreen extends StatefulWidget {
  const RedactScreen({super.key, required this.docId});
  final String docId;
  @override
  State<RedactScreen> createState() => _RedactScreenState();
}

class _RedactScreenState extends State<RedactScreen> {
  final RedactionMap _boxes = {};
  final _terms = <String>[];
  final _search = TextEditingController();
  int _page = 0;
  bool _searching = false;

  int get _count => _boxes.values.fold(0, (a, b) => a + b.length);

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
      setState(() {
        _terms.add(term);
        for (final e in found.entries) {
          _boxes.putIfAbsent(e.key, () => []).addAll(e.value);
        }
        _page = found.keys.reduce((a, b) => a < b ? a : b);
        _search.clear();
      });
      showPaperlySnack(context, context.l10n.redactMatches(found.values.fold(0, (a, b) => a + b.length), term));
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
          unsavedChanges: _count > 0,
          actions: [
            PaperlyIconButton(
              icon: Icons.layers_clear_outlined,
              tooltip: l.redactClearAll,
              onPressed: _count == 0
                  ? null
                  : () => setState(() {
                      _boxes.clear();
                      _terms.clear();
                    }),
            ),
          ],
          actionLabel: l.redactApply(_count),
          actionIcon: Icons.format_strikethrough_rounded,
          canRun: _count > 0,
          run: (progress) async {
            final bytes = await redactPdf(
              doc.path,
              _boxes,
              password: password,
              mustNotContain: _terms,
              onProgress: (d, t) {
                progress.report(d, t, label: l.redactProcessing);
                if (d == t) progress.indeterminate(l.redactVerifying);
              },
            );
            return ToolOutput([ToolResultFile(name: '${p.basenameWithoutExtension(doc.displayName)} redacted.pdf', sourceType: SourceType.redacted, bytes: bytes)]);
          },
          body: Column(
            children: [
              EditorInfoBar(icon: Icons.verified_user_outlined, text: l.redactInfo),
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
                  child: Center(
                    child: _RedactCanvas(
                      doc: pdf,
                      pageIndex: _page,
                      boxes: _boxes[_page] ?? const [],
                      onAdd: (r) => setState(() => _boxes.putIfAbsent(_page, () => []).add(r)),
                      onRemove: (r) => setState(() => _boxes[_page]!.remove(r)),
                    ),
                  ),
                ),
              ),
              Text(
                l.redactHint,
                textAlign: TextAlign.center,
                style: PType.labelMd.copyWith(color: c.textTertiary),
              ),
              EditorPageBar(page: _page, count: pdf.pages.length, onPage: (v) => setState(() => _page = v)),
            ],
          ),
        ),
      ),
    );
  }
}

class _RedactCanvas extends StatefulWidget {
  const _RedactCanvas({required this.doc, required this.pageIndex, required this.boxes, required this.onAdd, required this.onRemove});
  final PdfDocument doc;
  final int pageIndex;
  final List<Rect> boxes; // view points
  final ValueChanged<Rect> onAdd;
  final ValueChanged<Rect> onRemove;
  @override
  State<_RedactCanvas> createState() => _RedactCanvasState();
}

class _RedactCanvasState extends State<_RedactCanvas> {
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
          return GestureDetector(
            onTapUp: (d) {
              final pt = d.localPosition / k;
              final hit = widget.boxes.where((r) => r.contains(pt)).lastOrNull;
              if (hit != null) widget.onRemove(hit);
            },
            onPanStart: (d) => setState(() => _a = _b = d.localPosition / k),
            onPanUpdate: (d) => setState(() => _b = d.localPosition / k),
            onPanEnd: (_) {
              final a = _a, b = _b;
              setState(() => _a = _b = null);
              if (a != null && b != null && (a - b).distance > 4) {
                widget.onAdd(Rect.fromPoints(a, b).intersect(Offset.zero & Size(page.width, page.height)));
              }
            },
            child: Stack(
              children: [
                Positioned.fill(
                  child: DecoratedBox(
                    decoration: BoxDecoration(color: Colors.white, boxShadow: PShadow.modal(c)),
                    child: PdfPageView(document: widget.doc, pageNumber: widget.pageIndex + 1, maximumDpi: 220),
                  ),
                ),
                for (final r in widget.boxes)
                  Positioned.fromRect(
                    rect: s(r),
                    child: Semantics(
                      label: context.l10n.redactArea,
                      child: Container(
                        color: Colors.black,
                        alignment: Alignment.topRight,
                        child: const Icon(Icons.close_rounded, size: 12, color: Colors.white70),
                      ),
                    ),
                  ),
                if (_a != null && _b != null)
                  Positioned.fromRect(
                    rect: s(Rect.fromPoints(_a!, _b!)),
                    child: Container(
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: .55),
                        border: Border.all(color: c.error, width: 2),
                      ),
                    ),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }
}

import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:path/path.dart' as p;
import 'package:pdfrx/pdfrx.dart';

import '../../core/design_system/design_system.dart';
import '../../core/files/document_repository.dart';
import '../../core/ocr/receipt_parser.dart' show csvEscape;
import '../../core/pdf/table_extract.dart';
import '../../core/utilities/l10n_x.dart';
import '../page_organizer/page_grid.dart';
import '../tools/tool_document.dart';
import '../tools/tool_scaffold.dart';

typedef _FoundTable = ({int page, List<List<String>> rows});

String tableToCsv(List<List<String>> rows) => '${rows.map((r) => r.map(csvEscape).join(',')).join('\r\n')}\r\n';

/// Detects tables in the PDF's text layer (column alignment) and exports them as CSV.
/// Heuristic and honest about it: results are previewed before anything is saved.
class TablesScreen extends StatelessWidget {
  const TablesScreen({super.key, required this.docId});
  final String docId;
  @override
  Widget build(BuildContext context) => ToolDocument(
    docId: docId,
    builder: (context, doc, password) => PdfDocLoader(
      path: doc.path,
      password: password,
      builder: (context, pdf) => _TablesBody(pdf: pdf, docId: doc.id, name: doc.displayName),
    ),
  );
}

class _TablesBody extends StatefulWidget {
  const _TablesBody({required this.pdf, required this.docId, required this.name});
  final PdfDocument pdf;
  final String docId;
  final String name;
  @override
  State<_TablesBody> createState() => _TablesBodyState();
}

class _TablesBodyState extends State<_TablesBody> {
  final _tables = <_FoundTable>[];
  final _selected = <int>{};
  int _scanned = 0;
  bool _hasText = false;
  bool _cancelled = false;

  @override
  void initState() {
    super.initState();
    _scan();
  }

  @override
  void dispose() {
    _cancelled = true;
    super.dispose();
  }

  Future<void> _scan() async {
    for (final (i, page) in widget.pdf.pages.indexed) {
      if (_cancelled) return;
      final text = await page.loadStructuredText();
      final size = Size(page.width, page.height);
      final words = wordsFromChars(text.fullText, [for (final r in text.charRects) r.isEmpty ? Rect.zero : r.toRect(page: page, scaledPageSize: size)]);
      final found = extractTables(words);
      if (!mounted) return;
      setState(() {
        _scanned = i + 1;
        _hasText |= words.isNotEmpty;
        for (final t in found) {
          _selected.add(_tables.length);
          _tables.add((page: i, rows: t));
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final c = context.pc;
    final total = widget.pdf.pages.length;
    final done = _scanned == total;
    return ToolScaffold(
      toolId: 'extract_tables',
      title: l.toolExtractTables,
      subtitle: Text(
        widget.name,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: PType.bodySm.copyWith(color: c.textSecondary),
      ),
      actionLabel: l.tablesExport(_selected.length),
      actionIcon: Icons.table_view_rounded,
      canRun: done && _selected.isNotEmpty,
      run: (progress) async {
        final base = p.basenameWithoutExtension(widget.name);
        final picked = [
          for (final (i, t) in _tables.indexed)
            if (_selected.contains(i)) t,
        ];
        return ToolOutput([
          for (final (n, t) in picked.indexed)
            ToolResultFile(
              name: '$base p${t.page + 1} table${picked.length > 1 ? ' ${n + 1}' : ''}.csv',
              sourceType: SourceType.converted,
              bytes: [0xEF, 0xBB, 0xBF, ...utf8.encode(tableToCsv(t.rows))], // BOM so spreadsheet apps read UTF-8 (Arabic, accents)
            ),
        ]);
      },
      body: ListView(
        padding: const EdgeInsets.all(PSpace.md),
        children: [
          if (!done) ...[
            Text(l.tablesScanning(_scanned, total), style: PType.labelLg.copyWith(color: c.textSecondary)),
            const SizedBox(height: 8),
            LinearProgressIndicator(value: total == 0 ? null : _scanned / total),
            const SizedBox(height: PSpace.md),
          ],
          if (done && !_hasText)
            PaperlyEmptyState(
              icon: Icons.document_scanner_outlined,
              title: l.tablesNoTextTitle,
              message: l.tablesNoTextBody,
              actions: [PaperlySecondaryButton(label: l.toolOcr, onPressed: () => context.push('/ocr?doc=${widget.docId}&searchable=1'))],
            )
          else if (done && _tables.isEmpty)
            PaperlyEmptyState(icon: Icons.table_rows_outlined, title: l.tablesNoneTitle, message: l.tablesNoneBody)
          else ...[
            if (_tables.isNotEmpty) Text(l.tablesHint, style: PType.labelMd.copyWith(color: c.textTertiary)),
            for (final (i, t) in _tables.indexed) ...[
              const SizedBox(height: PSpace.md),
              PaperlyCard(
                selected: _selected.contains(i),
                onTap: () => setState(() => _selected.contains(i) ? _selected.remove(i) : _selected.add(i)),
                semanticLabel: l.tablesTableLabel(t.page + 1, t.rows.length, t.rows.first.length),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(_selected.contains(i) ? Icons.check_circle_rounded : Icons.radio_button_unchecked_rounded, color: _selected.contains(i) ? c.brand : c.textTertiary),
                        const SizedBox(width: 8),
                        Expanded(child: Text(l.tablesTableLabel(t.page + 1, t.rows.length, t.rows.first.length), style: PType.titleMd)),
                      ],
                    ),
                    const SizedBox(height: PSpace.sm),
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Table(
                        defaultColumnWidth: const IntrinsicColumnWidth(),
                        border: TableBorder.all(color: c.divider),
                        children: [
                          for (final (r, row) in t.rows.take(8).indexed)
                            TableRow(
                              decoration: BoxDecoration(color: r == 0 ? c.container : null),
                              children: [
                                for (final cell in row)
                                  Padding(
                                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                                    child: ConstrainedBox(
                                      constraints: const BoxConstraints(maxWidth: 180),
                                      child: Text(cell, style: r == 0 ? PType.labelMd.copyWith(fontWeight: FontWeight.w600) : PType.bodySm),
                                    ),
                                  ),
                              ],
                            ),
                        ],
                      ),
                    ),
                    if (t.rows.length > 8)
                      Padding(
                        padding: const EdgeInsets.only(top: 6),
                        child: Text(l.tablesMoreRows(t.rows.length - 8), style: PType.labelMd.copyWith(color: c.textTertiary)),
                      ),
                  ],
                ),
              ),
            ],
          ],
        ],
      ),
    );
  }
}

import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:path/path.dart' as p;
import 'package:pdfrx/pdfrx.dart';

import '../../core/conversion/ooxml.dart' show Sheet, cellNumber, writeXlsx;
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

/// UTF-8 with a BOM so spreadsheet apps read accents and Arabic correctly.
List<int> csvBytes(List<List<String>> rows) => [0xEF, 0xBB, 0xBF, ...utf8.encode(tableToCsv(rows))];

/// Receipts & invoices ↔ data tables: the two extraction tools share these tabs (Stitch "Extract Tables & Receipts").
Widget extractionTabs(BuildContext context, String docId, {required bool tables}) {
  final l = context.l10n;
  return PdfNovaSegmented<bool>(
    value: tables,
    onChanged: (v) {
      if (v != tables) context.pushReplacement(v ? '/tables?doc=$docId' : '/receipt?doc=$docId');
    },
    segments: [(value: false, label: l.extractTabReceipts, icon: Icons.receipt_long_outlined), (value: true, label: l.extractTabTables, icon: Icons.table_chart_outlined)],
  );
}

/// Stitch top card of the extraction tools: the document and the page being read, the parser status strip and the
/// receipts / tables tabs.
class ExtractionHeader extends StatelessWidget {
  const ExtractionHeader({super.key, required this.docId, required this.name, required this.meta, required this.status, required this.tables, this.statusTrailing, this.onPickPage, this.busy = false});
  final String docId;
  final String name;
  final String meta;
  final String status;
  final String? statusTrailing;
  final bool tables;
  final bool busy;
  final VoidCallback? onPickPage;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final c = context.pc;
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(color: c.card, borderRadius: BorderRadius.circular(PRadius.sheet), boxShadow: PShadow.card(c)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(color: c.brandTint, borderRadius: BorderRadius.circular(PRadius.input)),
                child: Icon(Icons.picture_as_pdf_outlined, size: 22, color: c.brandStrong),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: PType.titleSm.copyWith(color: c.textPrimary),
                    ),
                    Text(
                      meta,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: PType.bodySm.copyWith(color: c.textSecondary),
                    ),
                  ],
                ),
              ),
              if (onPickPage != null)
                IconButton(
                  tooltip: l.receiptChangePage,
                  onPressed: onPickPage,
                  style: IconButton.styleFrom(backgroundColor: c.container),
                  icon: Icon(Icons.find_in_page_outlined, size: 18, color: c.textSecondary),
                ),
            ],
          ),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            decoration: BoxDecoration(color: c.container, borderRadius: BorderRadius.circular(PRadius.sm)),
            child: Row(
              children: [
                if (busy)
                  SizedBox(width: 14, height: 14, child: CircularProgressIndicator(strokeWidth: 2, color: c.brandStrong))
                else
                  Icon(Icons.auto_awesome_outlined, size: 16, color: c.brandStrong),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    status,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: PType.labelMd.copyWith(color: c.brandStrong, fontWeight: FontWeight.w600),
                  ),
                ),
                if (statusTrailing != null) Text(statusTrailing!, style: PType.labelSm.copyWith(color: c.textSecondary)),
              ],
            ),
          ),
          const SizedBox(height: 10),
          extractionTabs(context, docId, tables: tables),
        ],
      ),
    );
  }
}

/// Stitch section header with a coloured dot: "● EXTRACTED FIELDS          [chip]".
class DotHeader extends StatelessWidget {
  const DotHeader(this.text, {super.key, this.trailing, this.color});
  final String text;
  final Widget? trailing;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final c = context.pc;
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        children: [
          Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(color: color ?? c.brandStrong, shape: BoxShape.circle),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Semantics(
              header: true,
              child: Text(text.toUpperCase(), style: PType.sectionHeader.copyWith(color: c.textSecondary)),
            ),
          ),
          ?trailing,
        ],
      ),
    );
  }
}

/// White rounded-2xl Stitch card.
class ExtractionCard extends StatelessWidget {
  const ExtractionCard({super.key, required this.children});
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final c = context.pc;
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(color: c.card, borderRadius: BorderRadius.circular(PRadius.sheet), boxShadow: PShadow.card(c)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: children),
    );
  }
}

/// Stitch output option: a format badge ("XLSX", "CSV"), title + subtitle and a round check. [onTap] null = not
/// available (e.g. a cloud destination without a linked account).
class ExportFormatTile extends StatelessWidget {
  const ExportFormatTile({super.key, required this.badge, required this.title, required this.subtitle, required this.selected, required this.onTap, this.badgeColor, this.badgeText});
  final String badge;
  final String title;
  final String subtitle;
  final bool selected;
  final VoidCallback? onTap;
  final Color? badgeColor;
  final Color? badgeText;

  @override
  Widget build(BuildContext context) {
    final c = context.pc;
    final enabled = onTap != null;
    return Semantics(
      selected: selected,
      enabled: enabled,
      button: true,
      child: Padding(
        padding: const EdgeInsets.only(bottom: 6),
        child: Material(
          color: selected ? c.brandTint.withValues(alpha: .45) : Colors.transparent,
          borderRadius: BorderRadius.circular(PRadius.card),
          child: InkWell(
            borderRadius: BorderRadius.circular(PRadius.card),
            onTap: onTap,
            child: Opacity(
              opacity: enabled ? 1 : .55,
              child: Padding(
                padding: const EdgeInsets.all(10),
                child: Row(
                  children: [
                    Container(
                      width: 52,
                      height: 40,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(color: badgeColor ?? c.surfaceContainer, borderRadius: BorderRadius.circular(PRadius.sm)),
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 4),
                          child: Text(
                            badge,
                            style: PType.labelMd.copyWith(color: badgeText ?? c.brandStrong, fontWeight: FontWeight.w800, letterSpacing: .5),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(title, style: PType.titleSm.copyWith(color: c.textPrimary)),
                          Text(subtitle, style: PType.bodySm.copyWith(color: c.textSecondary)),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      width: 24,
                      height: 24,
                      decoration: BoxDecoration(color: selected ? c.brandStrong : c.surfaceContainer, shape: BoxShape.circle),
                      child: selected ? const Icon(Icons.check_rounded, size: 16, color: Colors.white) : null,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Icon + title + Stitch switch, flat (the toggles under the output formats).
class ExtractionToggle extends StatelessWidget {
  const ExtractionToggle({super.key, required this.icon, required this.title, required this.value, required this.onChanged, this.subtitle});
  final IconData icon;
  final String title;
  final String? subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final c = context.pc;
    return InkWell(
      borderRadius: BorderRadius.circular(PRadius.sm),
      onTap: () => onChanged(!value),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
        child: Row(
          children: [
            Icon(icon, size: 20, color: c.textSecondary),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: PType.bodyMd.copyWith(color: c.textPrimary)),
                  if (subtitle != null) Text(subtitle!, style: PType.bodySm.copyWith(color: c.textSecondary)),
                ],
              ),
            ),
            const SizedBox(width: 8),
            ExcludeSemantics(
              child: StitchToggle(value: value, onChanged: onChanged, semanticLabel: title),
            ),
          ],
        ),
      ),
    );
  }
}

/// Edit one cell (or delete its row when [canDelete]); null = cancelled.
Future<({String value, bool delete})?> editCellDialog(BuildContext context, String initial, {bool canDelete = false}) async {
  final l = context.l10n;
  final ctrl = TextEditingController(text: initial);
  final v = await showDialog<({String value, bool delete})>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text(l.tablesEditCell),
      content: TextField(controller: ctrl, autofocus: true, onSubmitted: (v) => Navigator.pop(ctx, (value: v, delete: false))),
      actions: [
        if (canDelete) TextButton(onPressed: () => Navigator.pop(ctx, (value: '', delete: true)), child: Text(l.tablesDeleteRow)),
        TextButton(onPressed: () => Navigator.pop(ctx), child: Text(l.commonCancel)),
        FilledButton(onPressed: () => Navigator.pop(ctx, (value: ctrl.text, delete: false)), child: Text(l.commonSave)),
      ],
    ),
  );
  ctrl.dispose();
  return v;
}

/// Stitch grid: tinted header row, hairline-separated rows, every cell tappable. [numeric] columns align right in
/// tabular figures. Wider than the screen → scrolls sideways.
class StitchGrid extends StatelessWidget {
  const StitchGrid({super.key, required this.rows, required this.onCell, this.numeric = const {}, this.flexColumn = 0, this.maxRows});
  final List<List<String>> rows; // rows[0] = header
  final void Function(int row, int col) onCell;
  final Set<int> numeric;
  final int? flexColumn; // grows to fill the width (null: every column sized to content)
  final int? maxRows;

  @override
  Widget build(BuildContext context) {
    final c = context.pc;
    final cols = rows.isEmpty ? 0 : rows.first.length;
    final shown = maxRows == null ? rows : rows.take(maxRows!).toList();
    Widget table(double minWidth) => ConstrainedBox(
      constraints: BoxConstraints(minWidth: minWidth),
      child: Table(
        defaultColumnWidth: const IntrinsicColumnWidth(),
        columnWidths: flexColumn == null || flexColumn! >= cols ? null : {flexColumn!: const IntrinsicColumnWidth(flex: 1)},
        defaultVerticalAlignment: TableCellVerticalAlignment.middle,
        children: [
          for (final (r, row) in shown.indexed)
            TableRow(
              decoration: r == 0
                  ? BoxDecoration(color: c.brandTint.withValues(alpha: .6))
                  : BoxDecoration(
                      border: Border(bottom: BorderSide(color: c.outlineVariant.withValues(alpha: .3))),
                    ),
              children: [
                for (var col = 0; col < cols; col++)
                  InkWell(
                    onTap: () => onCell(r, col),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 220, minWidth: 24),
                        child: Text(
                          col < row.length ? row[col] : '',
                          textAlign: numeric.contains(col) ? TextAlign.end : TextAlign.start,
                          style: r == 0
                              ? PType.labelMd.copyWith(color: c.textPrimary, fontWeight: FontWeight.w600)
                              : (numeric.contains(col) ? PType.bodySm.copyWith(color: c.textSecondary) : PType.bodyMd.copyWith(color: c.textPrimary)),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
        ],
      ),
    );
    return LayoutBuilder(
      builder: (context, box) => ClipRRect(
        borderRadius: BorderRadius.circular(PRadius.sm),
        child: PdfNovaScrollCue(
          child: SingleChildScrollView(scrollDirection: Axis.horizontal, child: table(box.maxWidth)),
        ),
      ),
    );
  }
}

/// Detects tables in the PDF's text layer (column alignment) and exports them as CSV or Excel.
/// Heuristic and honest about it: results are previewed, and every cell can be corrected, before anything is saved.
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
  bool _xlsx = true;
  bool _edited = false;
  final _expanded = <int>{}; // tables showing every row, not just the first 8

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
          _tables.add((
            page: i,
            rows: [
              for (final r in t) [...r],
            ],
          ));
        }
      });
    }
  }

  Future<void> _editCell(List<List<String>> rows, int r, int col) async {
    final v = await editCellDialog(context, rows[r][col], canDelete: r > 0);
    if (v == null || !mounted) return;
    setState(() {
      if (v.delete) {
        rows.removeAt(r);
      } else {
        rows[r][col] = v.value;
      }
      _edited = true;
    });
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
      unsavedChanges: _edited,
      actionLabel: _xlsx ? l.tablesExportXlsx(_selected.length) : l.tablesExport(_selected.length),
      actionIcon: Icons.file_download_outlined,
      canRun: done && _selected.isNotEmpty,
      run: (progress) async {
        final base = p.basenameWithoutExtension(widget.name);
        final picked = [
          for (final (i, t) in _tables.indexed)
            if (_selected.contains(i)) t,
        ];
        if (_xlsx) {
          final sheets = [
            for (final (n, t) in picked.indexed) Sheet('p${t.page + 1} table ${n + 1}', t.rows, bold: const {0}),
          ];
          return ToolOutput([ToolResultFile(name: '$base tables.xlsx', sourceType: SourceType.converted, bytes: writeXlsx(sheets))]);
        }
        return ToolOutput([
          for (final (n, t) in picked.indexed) ToolResultFile(name: '$base p${t.page + 1} table${picked.length > 1 ? ' ${n + 1}' : ''}.csv', sourceType: SourceType.converted, bytes: csvBytes(t.rows)),
        ]);
      },
      body: ListView(
        padding: const EdgeInsets.all(PSpace.margin),
        children: [
          ExtractionHeader(
            docId: widget.docId,
            name: widget.name,
            meta: '${l.commonPages(total)} • ${l.extractTabTables}',
            status: done ? l.tablesFound(_tables.length) : l.tablesScanning(_scanned, total),
            statusTrailing: done ? l.receiptSourceText : null,
            busy: !done,
            tables: true,
          ),
          const SizedBox(height: PSpace.md),
          if (!done) ...[LinearProgressIndicator(value: total == 0 ? null : _scanned / total), const SizedBox(height: PSpace.md)],
          if (done && !_hasText)
            PdfNovaEmptyState(
              icon: Icons.document_scanner_outlined,
              title: l.tablesNoTextTitle,
              message: l.tablesNoTextBody,
              actions: [PdfNovaSecondaryButton(label: l.toolOcr, onPressed: () => context.push('/ocr?doc=${widget.docId}&searchable=1'))],
            )
          else if (done && _tables.isEmpty)
            PdfNovaEmptyState(icon: Icons.table_rows_outlined, title: l.tablesNoneTitle, message: l.tablesNoneBody)
          else ...[
            for (final (i, t) in _tables.indexed) ...[
              ExtractionCard(
                children: [
                  Semantics(
                    button: true,
                    selected: _selected.contains(i),
                    label: l.tablesTableLabel(t.page + 1, t.rows.length, t.rows.first.length),
                    excludeSemantics: true,
                    onTap: () => setState(() => _selected.contains(i) ? _selected.remove(i) : _selected.add(i)),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(PRadius.sm),
                      onTap: () => setState(() => _selected.contains(i) ? _selected.remove(i) : _selected.add(i)),
                      child: Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: Row(
                          children: [
                            Icon(_selected.contains(i) ? Icons.check_circle_rounded : Icons.radio_button_unchecked_rounded, size: 20, color: _selected.contains(i) ? c.brandStrong : c.textTertiary),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(l.tablesTableLabel(t.page + 1, t.rows.length, t.rows.first.length).toUpperCase(), style: PType.sectionHeader.copyWith(color: c.textSecondary)),
                            ),
                            TextButton.icon(
                              onPressed: () => setState(() {
                                t.rows.add(List.filled(t.rows.first.length, '', growable: true));
                                _expanded.add(i);
                                _edited = true;
                              }),
                              icon: const Icon(Icons.add_circle_outline_rounded, size: 16),
                              label: Text(l.tablesAddRow),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  if (i == 0) ...[Text(l.tablesHintEdit, style: PType.bodySm.copyWith(color: c.textSecondary)), const SizedBox(height: 10)],
                  StitchGrid(
                    rows: t.rows,
                    maxRows: _expanded.contains(i) ? null : 9,
                    numeric: {
                      for (var col = 0; col < t.rows.first.length; col++)
                        if (t.rows.skip(1).where((r) => col < r.length && r[col].isNotEmpty).every((r) => cellNumber(r[col]) != null)) col,
                    },
                    flexColumn: 0,
                    onCell: (r, col) => _editCell(t.rows, r, col),
                  ),
                  if (t.rows.length > 9 && !_expanded.contains(i))
                    Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: TextButton(onPressed: () => setState(() => _expanded.add(i)), child: Text(l.tablesMoreRows(t.rows.length - 9))),
                    ),
                ],
              ),
              const SizedBox(height: PSpace.md),
            ],
            ExtractionCard(
              children: [
                DotHeader(l.tablesOutput),
                ExportFormatTile(
                  badge: 'XLSX',
                  badgeColor: const Color(0xFF107C41),
                  badgeText: Colors.white,
                  title: l.tablesXlsx,
                  subtitle: l.tablesXlsxSub,
                  selected: _xlsx,
                  onTap: () => setState(() => _xlsx = true),
                ),
                ExportFormatTile(badge: 'CSV', title: l.tablesCsv, subtitle: l.tablesCsvSub, selected: !_xlsx, onTap: () => setState(() => _xlsx = false)),
                ExportFormatTile(badge: 'CLOUD', title: l.receiptSheets, subtitle: l.receiptSheetsSub, selected: false, onTap: null),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

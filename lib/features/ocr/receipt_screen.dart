import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;
import 'package:pdfrx/pdfrx.dart';
import 'package:share_plus/share_plus.dart';

import '../../core/conversion/ooxml.dart' show Sheet, writeXlsx;
import '../../core/design_system/design_system.dart';
import '../../core/files/document_repository.dart';
import '../../core/ocr/ocr_service.dart';
import '../../core/ocr/receipt_parser.dart';
import '../../core/ocr/searchable_pdf.dart';
import '../../core/pdf/pdf_ops.dart';
import '../../core/providers.dart';
import '../../core/utilities/l10n_x.dart';
import '../page_organizer/page_grid.dart';
import '../scan_review/scan_export_screen.dart' show ocrServiceProvider;
import '../tables/tables_screen.dart';
import '../tools/tool_document.dart';
import '../tools/tool_scaffold.dart';

/// Stitch "Extract Tables & Receipts" (design_reference/v2/tables.png), receipts tab: fields and item lines extracted
/// on-device for the user to review and correct, then exported as Excel or CSV (optionally with the receipt image).
class ReceiptScreen extends ConsumerWidget {
  const ReceiptScreen({super.key, required this.docId});
  final String docId;

  @override
  Widget build(BuildContext context, WidgetRef ref) => ToolDocument(
    docId: docId,
    builder: (context, doc, password) => PdfDocLoader(
      path: doc.path,
      password: password,
      builder: (context, pdf) => _ReceiptBody(pdf: pdf, docId: doc.id, name: doc.displayName, path: doc.path, password: password),
    ),
  );
}

class _ReceiptBody extends ConsumerStatefulWidget {
  const _ReceiptBody({required this.pdf, required this.docId, required this.name, required this.path, this.password});
  final PdfDocument pdf;
  final String docId, name, path;
  final String? password;
  @override
  ConsumerState<_ReceiptBody> createState() => _ReceiptBodyState();
}

class _ReceiptBodyState extends ConsumerState<_ReceiptBody> {
  static const _itemHeaders = ['description', 'qty', 'unit_price', 'amount'];
  late Future<void> _future = _extract();
  final _ctrls = {for (final k in ReceiptFields.headers) k: TextEditingController()};
  final _category = TextEditingController();
  final _vendorFocus = FocusNode();
  List<List<String>> _items = [];
  int? _page; // null: the first pages
  bool _ocr = false;
  bool _empty = false;
  bool _xlsx = true;
  bool _attachImage = true;
  bool _normalize = true;
  bool _edited = false;

  @override
  void dispose() {
    for (final c in _ctrls.values) {
      c.dispose();
    }
    _category.dispose();
    _vendorFocus.dispose();
    super.dispose();
  }

  List<int> get _pages => _page == null ? [for (var i = 0; i < widget.pdf.pages.length && i < 3; i++) i] : [_page!];

  Future<void> _extract() async {
    // Prefer an existing text layer (instant); otherwise OCR the pages on-device.
    final b = StringBuffer();
    for (final i in _pages) {
      b.writeln(await pageText(widget.pdf.pages[i]));
    }
    var text = b.toString();
    var ocr = false;
    if (text.trim().length < 20) {
      await ref.read(monetizationCoordinatorProvider).beforeOcr('receipt_ocr');
      final r = await ocrPdf(
        widget.path,
        service: ref.read(ocrServiceProvider),
        language: ocrLanguageFromSetting(ref.read(settingsProvider).ocrLanguage),
        workDir: await ref.read(documentRepositoryProvider).workDir(),
        password: widget.password,
        onlyPages: _pages,
        skipPagesWithText: false,
      );
      text = r.pages.map((p) => p.ocr.text).join('\n');
      ocr = true;
    }
    if (!mounted) return;
    final f = parseReceipt(text);
    final vals = f.values;
    final category = guessReceiptCategory(text);
    setState(() {
      for (var i = 0; i < vals.length; i++) {
        _ctrls[ReceiptFields.headers[i]]!.text = vals[i];
      }
      _category.text = category == null ? '' : _categoryLabel(category);
      _items = parseLineItems(text);
      _ocr = ocr;
      _empty = f.isEmpty;
    });
  }

  String _categoryLabel(String key) {
    final l = context.l10n;
    return switch (key) {
      'travel' => l.receiptCatTravel,
      'meals' => l.receiptCatMeals,
      'fuel' => l.receiptCatFuel,
      'office' => l.receiptCatOffice,
      _ => l.receiptCatUtilities,
    };
  }

  String _label(String k) {
    final l = context.l10n;
    return switch (k) {
      'vendor' => l.receiptVendor,
      'date' => l.receiptDate,
      'total' => l.receiptTotal,
      'tax' => l.receiptTax,
      'currency' => l.receiptCurrency,
      _ => l.receiptInvoiceNo,
    };
  }

  static String _num(String s) {
    final a = parseAmount(s);
    return a == null ? s : a.toStringAsFixed(2);
  }

  double get _subtotal => _items.fold(0, (n, r) => n + (parseAmount(r[3]) ?? 0));

  List<String> get _headers => [...ReceiptFields.headers, 'category'];

  /// The fields as exported: with auto-format, the date as YYYY-MM-DD and amounts as plain numbers.
  List<String> get _values {
    final v = [for (final k in ReceiptFields.headers) _ctrls[k]!.text.trim(), _category.text.trim()];
    if (_normalize) {
      v[1] = isoReceiptDate(v[1]) ?? v[1];
      v[2] = _num(v[2]);
      v[3] = _num(v[3]);
    }
    return v;
  }

  List<List<String>> get _exportItems => [
    for (final r in _items) _normalize ? [r[0], r[1], _num(r[2]), _num(r[3])] : r,
  ];

  String get _shareText => [
    tableToCsv([_headers, _values]),
    if (_items.isNotEmpty) tableToCsv([_itemHeaders, ..._exportItems]),
  ].join('\r\n');

  Future<void> _pickPage() async {
    final page = await pickPageSheet(context, widget.pdf, _page ?? 0);
    if (page == null || !mounted) return;
    setState(() {
      _page = page;
      _future = _extract();
    });
  }

  Future<void> _editItem(int r, int col) async {
    if (r == 0) return; // the header row is fixed
    final v = await editCellDialog(context, _items[r - 1][col], canDelete: true);
    if (v == null || !mounted) return;
    setState(() {
      if (v.delete) {
        _items.removeAt(r - 1);
      } else {
        _items[r - 1][col] = v.value;
      }
      _edited = true;
    });
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final c = context.pc;
    final total = widget.pdf.pages.length;
    final pageLabel = _page != null ? l.commonPageOf(_page! + 1, total) : (total <= 1 ? l.commonPageOf(1, total) : l.receiptFirstPages(_pages.length, total));
    return ToolScaffold(
      toolId: 'receipt_extract',
      title: l.toolReceiptExtract,
      unsavedChanges: _edited,
      actionLabel: _xlsx ? l.receiptExportXlsx : l.receiptExportCsv,
      actionIcon: Icons.file_download_outlined,
      bottomLeading: Semantics(
        button: true,
        label: l.commonShare,
        child: Material(
          color: c.card,
          elevation: 2,
          shadowColor: Colors.black26,
          borderRadius: BorderRadius.circular(PRadius.card),
          child: InkWell(
            borderRadius: BorderRadius.circular(PRadius.card),
            onTap: () => SharePlus.instance.share(ShareParams(text: _shareText)),
            child: SizedBox(width: 48, height: 48, child: Icon(Icons.ios_share_rounded, size: 22, color: c.textSecondary)),
          ),
        ),
      ),
      run: (progress) async {
        final base = p.basenameWithoutExtension(widget.name);
        final items = _exportItems;
        final files = <ToolResultFile>[];
        if (_xlsx) {
          files.add(
            ToolResultFile(
              name: '$base receipt.xlsx',
              sourceType: SourceType.converted,
              bytes: writeXlsx([
                Sheet(l.receiptExtracted, [_headers, _values], bold: const {0}),
                if (items.isNotEmpty) Sheet(l.receiptItems, [_itemHeaders, ...items], bold: const {0}),
              ]),
            ),
          );
        } else {
          files.add(ToolResultFile(name: '$base fields.csv', sourceType: SourceType.converted, bytes: csvBytes([_headers, _values])));
          if (items.isNotEmpty) files.add(ToolResultFile(name: '$base items.csv', sourceType: SourceType.converted, bytes: csvBytes([_itemHeaders, ...items])));
        }
        if (_attachImage) {
          progress.indeterminate(null);
          final r = await renderPageBgra(widget.pdf.pages[_page ?? 0], 110);
          files.add(ToolResultFile(name: '$base receipt.jpg', sourceType: SourceType.converted, bytes: await encodeBgra(r.bgra, r.width, r.height, quality: 82)));
        }
        return ToolOutput(files);
      },
      body: FutureBuilder<void>(
        future: _future,
        builder: (context, snap) {
          final reading = snap.connectionState != ConnectionState.done;
          final found = ReceiptFields.headers.where((k) => _ctrls[k]!.text.isNotEmpty).length;
          return ListView(
            padding: const EdgeInsets.all(PSpace.margin),
            children: [
              ExtractionHeader(
                docId: widget.docId,
                name: widget.name,
                meta: '$pageLabel • ${l.receiptKind}',
                status: reading ? l.receiptReading : l.receiptParserReady,
                statusTrailing: reading ? null : (_ocr ? l.receiptSourceOcr : l.receiptSourceText),
                busy: reading,
                tables: false,
                onPickPage: total > 1 ? _pickPage : null,
              ),
              const SizedBox(height: PSpace.md),
              if (reading)
                const Padding(
                  padding: EdgeInsets.all(PSpace.xl),
                  child: Center(child: CircularProgressIndicator()),
                )
              else if (snap.hasError)
                PdfNovaErrorState(title: l.errTitle, message: failureMessage(l, snap.error!))
              else ...[
                _fieldsCard(context, found),
                const SizedBox(height: PSpace.md),
                _itemsCard(context),
                const SizedBox(height: PSpace.md),
                ExtractionCard(
                  children: [
                    DotHeader(l.receiptOutput),
                    ExportFormatTile(
                      badge: 'XLSX',
                      badgeColor: const Color(0xFF107C41),
                      badgeText: Colors.white,
                      title: l.tablesXlsx,
                      subtitle: l.receiptXlsxSub,
                      selected: _xlsx,
                      onTap: () => setState(() => _xlsx = true),
                    ),
                    ExportFormatTile(badge: 'CSV', title: l.tablesCsv, subtitle: l.receiptCsvSub, selected: !_xlsx, onTap: () => setState(() => _xlsx = false)),
                    ExportFormatTile(badge: 'CLOUD', title: l.receiptSheets, subtitle: l.receiptSheetsSub, selected: false, onTap: null),
                    const SizedBox(height: 6),
                    ExtractionToggle(
                      icon: Icons.photo_library_outlined,
                      title: l.receiptAttachImage,
                      subtitle: l.receiptAttachImageSub,
                      value: _attachImage,
                      onChanged: (v) => setState(() => _attachImage = v),
                    ),
                    const SizedBox(height: 6),
                    ExtractionToggle(
                      icon: Icons.attach_money_rounded,
                      title: l.receiptAutoFormat,
                      subtitle: l.receiptAutoFormatSub,
                      value: _normalize,
                      onChanged: (v) => setState(() => _normalize = v),
                    ),
                  ],
                ),
                const SizedBox(height: PSpace.md),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(Icons.phonelink_lock_outlined, size: 18, color: c.success),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(l.ocrOnDevice, style: PType.bodySm.copyWith(color: c.textSecondary)),
                    ),
                  ],
                ),
              ],
            ],
          );
        },
      ),
    );
  }

  Widget _fieldsCard(BuildContext context, int found) {
    final l = context.l10n;
    final c = context.pc;
    final ratio = found / ReceiptFields.headers.length;
    Widget tile(String label, TextEditingController ctrl, {bool accent = false, FocusNode? focus, Widget? trailing, TextInputType? keyboard}) => Container(
      padding: const EdgeInsetsDirectional.fromSTEB(12, 10, 8, 10),
      decoration: BoxDecoration(color: c.container, borderRadius: BorderRadius.circular(PRadius.input)),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: PType.bodySm.copyWith(color: accent ? c.brandStrong : c.textSecondary)),
                TextField(
                  controller: ctrl,
                  focusNode: focus,
                  keyboardType: keyboard,
                  onChanged: (_) => setState(() => _edited = true),
                  style: accent ? PType.headlineSm.copyWith(color: c.brandStrong, fontWeight: FontWeight.w700) : PType.titleMd.copyWith(color: c.textPrimary),
                  decoration: InputDecoration.collapsed(
                    hintText: '—',
                    hintStyle: PType.titleMd.copyWith(color: c.textTertiary),
                  ).copyWith(semanticCounterText: label),
                ),
              ],
            ),
          ),
          ?trailing,
        ],
      ),
    );
    final amount = const TextInputType.numberWithOptions(decimal: true);
    return ExtractionCard(
      children: [
        DotHeader(
          l.receiptExtracted,
          color: c.tertiary,
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              StitchPill(l.receiptFieldsFound(found, ReceiptFields.headers.length), icon: Icons.verified_outlined, color: c.successOn, background: c.successTint.withValues(alpha: .5)),
              IconButton(
                tooltip: l.commonCopy,
                visualDensity: VisualDensity.compact,
                icon: Icon(Icons.content_copy_rounded, size: 18, color: c.textSecondary),
                onPressed: () {
                  Clipboard.setData(ClipboardData(text: [for (final (i, k) in _headers.indexed) '${k == 'category' ? l.receiptCategory : _label(k)}: ${_values[i]}'].join('\n')));
                  showPdfNovaSnack(context, l.commonCopied);
                },
              ),
            ],
          ),
        ),
        if (_empty) ...[Text(l.receiptNothingFound, style: PType.bodySm.copyWith(color: c.textSecondary)), const SizedBox(height: 10)],
        tile(
          l.receiptVendor,
          _ctrls['vendor']!,
          focus: _vendorFocus,
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (_ctrls['vendor']!.text.isNotEmpty) Icon(Icons.check_circle_outline_rounded, size: 18, color: c.brandStrong),
              IconButton(
                tooltip: l.receiptEditVendor,
                onPressed: () => _vendorFocus.requestFocus(),
                style: IconButton.styleFrom(backgroundColor: c.card),
                icon: Icon(Icons.edit_outlined, size: 16, color: c.textSecondary),
              ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        LayoutBuilder(
          builder: (context, box) {
            // Two tiles per row when there is room, one otherwise.
            final half = box.maxWidth >= 300 ? (box.maxWidth - 8) / 2 : box.maxWidth;
            return Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                SizedBox(width: half, child: tile(l.receiptDate, _ctrls['date']!)),
                SizedBox(width: half, child: tile(l.receiptCategory, _category)),
                SizedBox(
                  width: half,
                  child: tile(l.receiptTax, _ctrls['tax']!, keyboard: amount),
                ),
                SizedBox(
                  width: half,
                  child: tile(l.receiptTotal, _ctrls['total']!, accent: true, keyboard: amount),
                ),
                SizedBox(width: half, child: tile(l.receiptCurrency, _ctrls['currency']!)),
                SizedBox(width: half, child: tile(l.receiptInvoiceNo, _ctrls['invoice_number']!)),
              ],
            );
          },
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: Text(l.receiptCompleteness, style: PType.bodySm.copyWith(color: c.textSecondary)),
            ),
            Text(
              ratio >= 1
                  ? l.receiptLevelComplete
                  : ratio >= .5
                  ? l.receiptLevelPartial
                  : l.receiptLevelLow,
              style: PType.labelSm.copyWith(color: c.textPrimary, fontWeight: FontWeight.w600),
            ),
          ],
        ),
        const SizedBox(height: 6),
        ClipRRect(
          borderRadius: BorderRadius.circular(3),
          child: LinearProgressIndicator(value: ratio, minHeight: 6, color: c.brandStrong, backgroundColor: c.surfaceContainer),
        ),
      ],
    );
  }

  Widget _itemsCard(BuildContext context) {
    final l = context.l10n;
    final c = context.pc;
    final cur = _ctrls['currency']!.text.trim();
    return ExtractionCard(
      children: [
        DotHeader(
          l.receiptItems,
          trailing: TextButton.icon(
            onPressed: () => setState(() {
              _items.add(['', '1', '', '']);
              _edited = true;
            }),
            icon: const Icon(Icons.add_circle_outline_rounded, size: 16),
            label: Text(l.tablesAddRow),
          ),
        ),
        Text(_items.isEmpty ? l.receiptNoItems : l.receiptItemsHint(_items.length), style: PType.bodySm.copyWith(color: c.textSecondary)),
        if (_items.isNotEmpty) ...[
          const SizedBox(height: 10),
          StitchGrid(
            rows: [
              [l.receiptColDesc, l.receiptColQty, l.receiptColPrice, l.receiptColAmount],
              ..._items,
            ],
            numeric: const {1, 2, 3},
            flexColumn: 0,
            onCell: _editItem,
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: Text(l.receiptSubtotal, style: PType.bodySm.copyWith(color: c.textSecondary)),
              ),
              Text(
                '${_subtotal.toStringAsFixed(2)}${cur.isEmpty ? '' : ' $cur'}',
                style: PType.titleMd.copyWith(color: c.textPrimary, fontWeight: FontWeight.w700),
              ),
            ],
          ),
        ],
      ],
    );
  }
}

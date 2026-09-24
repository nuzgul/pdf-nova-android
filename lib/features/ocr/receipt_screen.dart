import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;
import 'package:share_plus/share_plus.dart';

import '../../core/design_system/design_system.dart';
import '../../core/files/document_repository.dart';
import '../../core/ocr/ocr_service.dart';
import '../../core/ocr/receipt_parser.dart';
import '../../core/ocr/searchable_pdf.dart';
import '../../core/pdf/pdf_ops.dart';
import '../../core/providers.dart';
import '../../core/utilities/l10n_x.dart';
import '../scan_review/scan_export_screen.dart' show ocrServiceProvider;
import '../tools/tool_document.dart';
import '../tools/tool_scaffold.dart';

/// Receipt / invoice fields extracted on-device for the user to review, copy, share or export as CSV.
class ReceiptScreen extends ConsumerStatefulWidget {
  const ReceiptScreen({super.key, required this.docId});
  final String docId;
  @override
  ConsumerState<ReceiptScreen> createState() => _ReceiptScreenState();
}

class _ReceiptScreenState extends ConsumerState<ReceiptScreen> {
  Future<ReceiptFields>? _future;
  final _ctrls = {for (final k in ReceiptFields.headers) k: TextEditingController()};

  @override
  void dispose() {
    for (final c in _ctrls.values) {
      c.dispose();
    }
    super.dispose();
  }

  Future<ReceiptFields> _extract(String path, String? password) async {
    // Prefer an existing text layer (instant); otherwise OCR the first pages on-device.
    final doc = await openForProcessing(path, password: password);
    final b = StringBuffer();
    try {
      for (final page in doc.pages.take(3)) {
        b.writeln(await pageText(page));
      }
    } finally {
      await doc.dispose();
    }
    var text = b.toString();
    if (text.trim().length < 20) {
      final r = await ocrPdf(
        path,
        service: ref.read(ocrServiceProvider),
        language: ocrLanguageFromSetting(ref.read(settingsProvider).ocrLanguage),
        workDir: await ref.read(documentRepositoryProvider).workDir(),
        password: password,
        onlyPages: const [0, 1, 2].where((i) => i < 3).toList(),
        skipPagesWithText: false,
      );
      text = r.pages.map((p) => p.ocr.text).join('\n');
    }
    final f = parseReceipt(text);
    final vals = f.values;
    for (var i = 0; i < vals.length; i++) {
      _ctrls[ReceiptFields.headers[i]]!.text = vals[i];
    }
    return f;
  }

  ReceiptFields get _current => ReceiptFields(
    vendor: _ctrls['vendor']!.text,
    date: _ctrls['date']!.text,
    total: _ctrls['total']!.text,
    tax: _ctrls['tax']!.text,
    currency: _ctrls['currency']!.text,
    invoiceNumber: _ctrls['invoice_number']!.text,
  );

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

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final c = context.pc;
    return ToolDocument(
      docId: widget.docId,
      builder: (context, doc, password) {
        _future ??= _extract(doc.path, password);
        return ToolScaffold(
          toolId: 'receipt_extract',
          title: l.toolReceiptExtract,
          subtitle: Text(
            doc.displayName,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: PType.bodySm.copyWith(color: c.textSecondary),
          ),
          actionLabel: l.receiptExportCsv,
          actionIcon: Icons.table_view_outlined,
          run: (progress) async =>
              ToolOutput([ToolResultFile(name: '${p.basenameWithoutExtension(doc.displayName)} fields.csv', sourceType: SourceType.converted, bytes: utf8.encode(_current.toCsv()))]),
          actions: [
            PaperlyIconButton(
              icon: Icons.content_copy_rounded,
              tooltip: l.commonCopy,
              onPressed: () {
                final f = _current;
                Clipboard.setData(ClipboardData(text: [for (var i = 0; i < 6; i++) '${_label(ReceiptFields.headers[i])}: ${f.values[i]}'].join('\n')));
                showPaperlySnack(context, l.commonCopied);
              },
            ),
            PaperlyIconButton(
              icon: Icons.ios_share_rounded,
              tooltip: l.commonShare,
              onPressed: () => SharePlus.instance.share(ShareParams(text: _current.toCsv())),
            ),
          ],
          body: FutureBuilder<ReceiptFields>(
            future: _future,
            builder: (context, snap) {
              if (snap.connectionState != ConnectionState.done) return PaperlyProgressView(title: l.receiptReading);
              if (snap.hasError) return PaperlyErrorState(title: l.errTitle, message: failureMessage(l, snap.error!));
              return ListView(
                padding: const EdgeInsets.all(PSpace.margin),
                children: [
                  PaperlyCard(
                    color: c.aiTint,
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(Icons.fact_check_outlined, color: c.brand),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(snap.data!.isEmpty ? l.receiptNothingFound : l.receiptReview, style: PType.bodyMd.copyWith(color: c.textSecondary)),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: PSpace.lg),
                  for (final k in ReceiptFields.headers)
                    Padding(
                      padding: const EdgeInsets.only(bottom: PSpace.md),
                      child: TextField(
                        controller: _ctrls[k],
                        keyboardType: k == 'total' || k == 'tax' ? const TextInputType.numberWithOptions(decimal: true) : TextInputType.text,
                        decoration: InputDecoration(
                          labelText: _label(k),
                          suffixIcon: _ctrls[k]!.text.isEmpty ? Icon(Icons.help_outline_rounded, color: c.disabled) : Icon(Icons.check_rounded, color: c.success),
                        ),
                      ),
                    ),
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
              );
            },
          ),
        );
      },
    );
  }
}

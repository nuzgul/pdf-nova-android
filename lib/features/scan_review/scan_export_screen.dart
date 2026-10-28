import 'dart:io';
import 'dart:isolate';

import 'package:flutter/foundation.dart' show kDebugMode, visibleForTesting;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:path/path.dart' as p;
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:uuid/uuid.dart';

import '../../core/analytics/analytics.dart';
import '../../core/design_system/design_system.dart';
import '../../core/errors/pdf_nova_failure.dart';
import '../../core/files/document_repository.dart';
import '../../core/ocr/ocr_service.dart';
import '../../core/ocr/searchable_pdf.dart';
import '../../core/pdf/pdf_tools.dart' show InsertPdf, insertPages, isBlankImage;
import '../../core/providers.dart';
import '../../core/scanner/business_card.dart';
import '../../core/scanner/scan_processing.dart';
import '../../core/services/platform_bridge.dart';
import '../../core/settings/app_settings.dart' show ScanQuality;
import '../../core/utilities/l10n_x.dart';
import '../files/document_actions.dart' show launchTool;
import '../ocr/ocr_language.dart';
import '../scanner/scan_session.dart';
import '../tools/tool_registry.dart' show toolById;
import '../tools/tool_scaffold.dart';
import '../viewer/password_sheet.dart';

final ocrServiceProvider = Provider((ref) => OcrService());

/// OCR of scanned pages in the user's OCR language, for translate, AI and PDF → Word/Excel/TXT.
final scanOcrProvider = Provider<ScanOcr>(
  (ref) =>
      (path, pages, {password, onProgress, isCancelled}) async => (await ocrPdf(
        path,
        service: ref.read(ocrServiceProvider),
        language: ocrLanguageFromSetting(ref.read(settingsProvider).ocrLanguage),
        workDir: await ref.read(documentRepositoryProvider).workDir(),
        password: password,
        onlyPages: pages,
        skipPagesWithText: false,
        onProgress: onProgress,
        isCancelled: isCancelled,
      )).pages,
);

/// Builds the final PDF from the scan session: process each page, optional OCR text layer, save.
class ScanExportScreen extends ConsumerStatefulWidget {
  const ScanExportScreen({super.key});
  @override
  ConsumerState<ScanExportScreen> createState() => _ScanExportScreenState();
}

class _ScanExportScreenState extends ConsumerState<ScanExportScreen> {
  late final _name = TextEditingController(text: 'Scan ${DateFormat('yyyy-MM-dd HH.mm').format(DateTime.now())}');
  bool _ocr = false; // OCR is opt-in after a scan (owner, round 8 #32)
  late OcrLanguage _lang = ocrLanguageFromSetting(ref.read(settingsProvider).ocrLanguage);
  // Chosen on the scanner (ID layout, blank pages); still adjustable here.
  late bool _idOnePage = ref.read(scanSessionProvider).idOnePage;
  // Double-sided and batch scans often include the empty back of a one-sided sheet.
  late bool _removeBlank = ref.read(scanSessionProvider).skipBlank;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<ToolOutput> _run(ToolProgress progress) async {
    final recognizing = context.l10n.ocrRecognizing;
    final session = ref.read(scanSessionProvider);
    // Batch → High compression archive: the smaller "fast" size whatever the scan-quality setting.
    final quality = session.assembly == ScanAssembly.compact ? ScanQuality.fast : ref.read(settingsProvider).scanQuality;
    final longEdge = longEdgeFor(quality), dpi = dpiFor(quality);
    final pages = session.pages;
    final total = pages.length + (_ocr ? pages.length : 0) + 1;
    var step = 0;

    // 1. Process every page (rectify, filter, resize) in background isolates.
    final processed = <({Uint8List jpeg, int width, int height})>[];
    for (final pg in pages) {
      progress.report(step++, total);
      final sw = Stopwatch()..start();
      // Empty pages are judged on the processed page before it is encoded (no second decode, round 8 #33). The photo
      // is decoded natively when Android can (round 15), bounded at 4096 px (camera photos are ≤ 4096 × 3072).
      final r = _removeBlank && pages.length > 1
          ? await processScanFileUnlessBlank(pg.photoPath, pg.edit, isBlankImage, maxLongEdge: longEdge, decodeEdge: 4096)
          : await processScanFile(pg.photoPath, pg.edit, maxLongEdge: longEdge, decodeEdge: 4096);
      if (kDebugMode || appFlavor == 'qa') print('[scan] export page ${sw.elapsedMilliseconds} ms'); // ignore: avoid_print
      if (r == null) continue;
      processed.add(r);
    }
    if (processed.isEmpty) throw const PdfNovaFailure(FailureKind.noTextFound, detail: 'all blank');

    // Batch → Raw image stack: the processed page pictures themselves, no PDF.
    if (session.assembly == ScanAssembly.images) {
      final base = _name.text.trim().isEmpty ? 'Scan' : _name.text.trim();
      return ToolOutput([for (final (i, pg) in processed.indexed) ToolResultFile(name: '$base ${(i + 1).toString().padLeft(2, '0')}.jpg', sourceType: SourceType.scan, bytes: pg.jpeg)]);
    }

    // 2. Assemble the PDF (page size = image size at the chosen DPI; ID cards at true ID-1 size).
    final idCompose = session.mode == ScanMode.id && _idOnePage && processed.length >= 2;
    progress.report(step++, total);
    final pdfBytes = await _buildPdfInIsolate(processed, dpi, idCompose: idCompose);

    // 3. Optional OCR → invisible text layer on the same pages, verified before saving.
    var out = pdfBytes;
    var sourceType = SourceType.scan;
    final ocrText = StringBuffer();
    var ocr = _ocr && !idCompose ? _OcrOutcome.noText : _OcrOutcome.off;
    var unsearchable = <int>[]; // 1-based pages whose text could not be added (partly searchable scan)
    if (_ocr && !idCompose) {
      await ref.read(monetizationCoordinatorProvider).beforeOcr('scan_ocr');
      final work = await ref.read(documentRepositoryProvider).workDir();
      final service = ref.read(ocrServiceProvider);
      final results = <PageOcr>[];
      for (final (i, pg) in processed.indexed) {
        progress.report(step++, total, label: recognizing);
        final f = File(p.join(work.path, 'scanocr_${const Uuid().v4()}.jpg'));
        await f.writeAsBytes(pg.jpeg);
        try {
          final r = await service.recognize(f.path, _lang);
          if (kDebugMode) {
            debugPrint(
              '[scan] OCR page ${i + 1}: ${r.engine}/${r.language}, ${r.lines.length} lines, ${r.charCount} chars, confidence ${[for (final l in r.lines) '${l.rtl ? 'ar' : 'la'}${l.confidence?.toStringAsFixed(2)}'].join(' ')}',
            );
          }
          results.add(PageOcr(i, r, 72 / dpi));
          ocrText.writeln(r.text);
        } finally {
          await f.delete();
        }
      }
      if (results.any((r) => !r.ocr.isEmpty)) {
        final tmp = File(p.join(work.path, 'scan_${const Uuid().v4()}.pdf'));
        await tmp.writeAsBytes(pdfBytes);
        try {
          // Page by page: one page read badly (handwriting) no longer costs the other pages their text layer.
          final layer = await searchableLayer(tmp.path, results);
          out = layer.pdf;
          unsearchable = [
            for (final r in results)
              if (!r.ocr.isEmpty && !layer.pages.any((p) => p.pageIndex == r.pageIndex)) r.pageIndex + 1,
          ];
          // Still a scan with a text layer: Scans folder and Files' Scans filter, not "Converted" (QA-011).
          ocr = unsearchable.isEmpty ? _OcrOutcome.searchable : _OcrOutcome.partial;
          Analytics.log(AnalyticsEvent.ocrCompleted);
        } catch (e) {
          if (asFailure(e).kind == FailureKind.cancelled) rethrow;
          if (kDebugMode) debugPrint('[scan] text layer not added: $e');
          // The scan itself is fine: keep it, without a text layer, and say so on the result screen.
          out = pdfBytes;
          ocr = _OcrOutcome.failed;
        } finally {
          await tmp.delete();
        }
      }
    }
    // Insert pages → Scan: the new pages go into the chosen document at the chosen position.
    if (session.insertInto != null) {
      final target = await ref.read(documentRepositoryProvider).byId(session.insertInto!);
      if (target == null) throw const PdfNovaFailure(FailureKind.fileNotFound);
      String? password;
      if (target.encrypted) {
        if (!mounted) throw const PdfNovaFailure(FailureKind.cancelled);
        password = await askPdfPassword(context, target.path);
        if (password == null) throw const PdfNovaFailure(FailureKind.cancelled);
      }
      final work = await ref.read(documentRepositoryProvider).workDir();
      final tmp = File(p.join(work.path, 'scan_insert_${const Uuid().v4()}.pdf'));
      await tmp.writeAsBytes(out);
      try {
        final merged = await insertPages(target.path, session.insertAt, [InsertPdf(tmp.path)], password: password);
        return ToolOutput([ToolResultFile(name: '${p.basenameWithoutExtension(target.displayName)} edited.pdf', sourceType: SourceType.edited, bytes: merged)]);
      } finally {
        await tmp.delete();
      }
    }
    final name = _name.text.trim().isEmpty ? 'Scan' : _name.text.trim();
    return ToolOutput(
      [
        ToolResultFile(
          name: '$name.pdf',
          sourceType: sourceType,
          bytes: out,
          category: switch (session.mode) {
            ScanMode.receipt => 'receipts',
            ScanMode.id => 'id_documents',
            ScanMode.book => 'books',
            _ => null,
          },
        ),
      ],
      details: (context, saved) => _AfterScan(
        docId: saved.first.id,
        mode: session.mode,
        hasText: ocrText.toString().trim().isNotEmpty,
        ocr: ocr,
        unsearchable: unsearchable,
        contact: session.mode == ScanMode.businessCard && _ocr ? parseBusinessCard(ocrText.toString()) : null,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final c = context.pc;
    final session = ref.watch(scanSessionProvider);
    final isId = session.mode == ScanMode.id;
    return ToolScaffold(
      toolId: 'scan',
      title: l.scanExportTitle,
      subtitle: Text(l.commonPages(session.pages.length), style: PType.bodySm.copyWith(color: c.textSecondary)),
      actionLabel: session.insertInto != null ? l.insertAction : l.scanExportPdf,
      actionIcon: Icons.picture_as_pdf_outlined,
      analyticsEvent: AnalyticsEvent.scanCompleted,
      canRun: session.pages.isNotEmpty,
      run: _run,
      onDone: () async {
        final mode = session.mode, into = session.insertInto;
        await ref.read(scanSessionProvider.notifier).clear();
        if (!context.mounted) return;
        // Done starts the same scanner again, fresh, like every tool (owner rule 2026-10-08; this predated it, QA-010).
        // Pages scanned into an existing document still end in Files.
        final id = switch (mode) {
          ScanMode.id => 'id_scan',
          ScanMode.book => 'book_scan',
          ScanMode.receipt => 'receipt_scan',
          ScanMode.duplex => 'duplex_scan',
          ScanMode.batch => 'high_speed_scan',
          _ => 'scan',
        };
        if (into == null && await launchTool(context, ref, toolById(id), replace: true)) return;
        if (context.mounted) context.go('/files');
      },
      body: ListView(
        padding: const EdgeInsets.all(PSpace.margin),
        children: [
          TextField(
            controller: _name,
            decoration: InputDecoration(labelText: l.outputName, suffixText: '.pdf'),
          ),
          const SizedBox(height: PSpace.lg),
          if (isId) ...[
            Text(l.scanIdLayout, style: PType.labelLg.copyWith(color: c.textSecondary)),
            const SizedBox(height: 8),
            PdfNovaSegmented<bool>(
              value: _idOnePage,
              onChanged: (v) => setState(() => _idOnePage = v),
              segments: [(value: true, label: l.scanIdOnePage, icon: Icons.article_outlined), (value: false, label: l.scanIdTwoPages, icon: Icons.library_books_outlined)],
            ),
            const SizedBox(height: PSpace.md),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.shield_outlined, size: 18, color: c.success),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(l.scanIdPrivacy, style: PType.bodySm.copyWith(color: c.textSecondary)),
                ),
              ],
            ),
            const SizedBox(height: PSpace.lg),
          ],
          if (session.pages.length > 1) ...[
            PdfNovaCard(
              padding: EdgeInsets.zero,
              child: SwitchListTile(
                secondary: PdfNovaIconTile(icon: Icons.delete_sweep_outlined, color: c.brand, size: 40),
                title: Text(l.scanRemoveBlank, style: PType.titleMd),
                subtitle: Text(l.scanRemoveBlankBody),
                value: _removeBlank,
                onChanged: (v) => setState(() => _removeBlank = v),
              ),
            ),
            const SizedBox(height: PSpace.md),
          ],
          PdfNovaCard(
            padding: EdgeInsets.zero,
            child: Column(
              children: [
                SwitchListTile(
                  secondary: PdfNovaIconTile(icon: Icons.manage_search_rounded, color: c.brand, size: 40),
                  title: Text(l.scanMakeSearchable, style: PType.titleMd),
                  subtitle: Text(isId && _idOnePage ? l.scanOcrNotForIdCompose : l.scanMakeSearchableBody),
                  value: _ocr && !(isId && _idOnePage),
                  onChanged: isId && _idOnePage ? null : (v) => setState(() => _ocr = v),
                ),
                if (_ocr && !(isId && _idOnePage))
                  Padding(
                    padding: const EdgeInsets.fromLTRB(PSpace.md, 0, PSpace.md, PSpace.md),
                    child: OcrLanguagePicker(value: _lang, onChanged: (lg) => setState(() => _lang = lg)),
                  ),
              ],
            ),
          ),
          const SizedBox(height: PSpace.md),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(Icons.phonelink_lock_outlined, size: 18, color: c.success),
              const SizedBox(width: 8),
              Expanded(
                child: Text(l.scanOnDeviceNote, style: PType.bodySm.copyWith(color: c.textSecondary)),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// PDF assembly (runs in an isolate): one image per page at [dpi], or ID front+back on one A4 page at 85.6×54 mm.
/// Top-level so the isolate closure captures only its arguments, never the screen's State (unsendable).
Future<Uint8List> _buildPdfInIsolate(List<({Uint8List jpeg, int width, int height})> pages, int dpi, {required bool idCompose}) => Isolate.run(() => buildScanPdf(pages, dpi, idCompose: idCompose));

@visibleForTesting
Future<Uint8List> buildScanPdf(List<({Uint8List jpeg, int width, int height})> pages, int dpi, {required bool idCompose}) async {
  final doc = pw.Document(compress: true);
  if (idCompose) {
    const card = PdfPoint(85.6 * PdfPageFormat.mm, 54 * PdfPageFormat.mm);
    doc.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        build: (_) => pw.Column(
          mainAxisAlignment: pw.MainAxisAlignment.spaceEvenly,
          children: [
            for (final pg in pages.take(2))
              pw.SizedBox(
                width: card.x,
                height: card.y,
                child: pw.Image(pw.MemoryImage(pg.jpeg), fit: pw.BoxFit.contain),
              ),
          ],
        ),
      ),
    );
    for (final pg in pages.skip(2)) {
      doc.addPage(
        pw.Page(
          pageFormat: PdfPageFormat(pg.width * 72 / dpi, pg.height * 72 / dpi),
          margin: pw.EdgeInsets.zero,
          build: (_) => pw.Image(pw.MemoryImage(pg.jpeg), fit: pw.BoxFit.fill),
        ),
      );
    }
  } else {
    for (final pg in pages) {
      doc.addPage(
        pw.Page(
          pageFormat: PdfPageFormat(pg.width * 72 / dpi, pg.height * 72 / dpi),
          margin: pw.EdgeInsets.zero,
          build: (_) => pw.Image(pw.MemoryImage(pg.jpeg), fit: pw.BoxFit.fill),
        ),
      );
    }
  }
  return doc.save();
}

/// Optional next steps after a scan. Nothing here runs by itself: each action waits for a tap.
/// What "Make searchable" achieved for a scan.
enum _OcrOutcome { off, searchable, partial, noText, failed }

class _AfterScan extends StatelessWidget {
  const _AfterScan({required this.docId, required this.mode, required this.hasText, required this.ocr, this.unsearchable = const [], this.contact});
  final String docId;
  final ScanMode mode;
  final bool hasText;
  final _OcrOutcome ocr;
  final List<int> unsearchable;
  final ContactCard? contact;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final c = context.pc;
    Widget action(IconData icon, String label, String route, Color color) => Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: PdfNovaCard(
        onTap: () => context.push(route),
        child: Row(
          children: [
            PdfNovaIconTile(icon: icon, color: color),
            const SizedBox(width: 14),
            Expanded(child: Text(label, style: PType.titleMd)),
            Icon(Icons.chevron_right_rounded, color: c.disabled),
          ],
        ),
      ),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (ocr == _OcrOutcome.noText || ocr == _OcrOutcome.failed || ocr == _OcrOutcome.partial)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: PdfNovaCard(
              color: c.warningTint,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.search_off_rounded, color: c.warningOn),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(ocr == _OcrOutcome.partial ? l.scanPartlySearchableTitle : l.scanNotSearchableTitle, style: PType.titleMd.copyWith(color: c.warningOn)),
                        const SizedBox(height: 4),
                        Text(switch (ocr) {
                          _OcrOutcome.noText => l.scanOcrNoText,
                          _OcrOutcome.partial => l.scanOcrPartly(unsearchable.join(', ')),
                          _ => l.scanOcrFailed,
                        }, style: PType.bodySm.copyWith(color: c.warningOn)),
                        TextButton(onPressed: () => context.push('/ocr?doc=$docId&searchable=1'), child: Text(l.toolSearchable)),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        if (contact != null) _ContactCardView(contact: contact!),
        if (mode == ScanMode.receipt) action(Icons.receipt_long_outlined, l.scanExtractReceipt, '/receipt?doc=$docId', c.success),
        if (hasText) ...[
          Padding(
            padding: const EdgeInsets.only(top: 4, bottom: 8),
            child: Text(l.scanNextSteps, style: PType.labelMd.copyWith(color: c.textTertiary)),
          ),
          action(Icons.summarize_outlined, l.toolSummarize, '/ai/summary?doc=$docId', c.iris),
          action(Icons.checklist_rounded, l.toolTasks, '/ai/tasks?doc=$docId', c.success),
          action(Icons.chat_bubble_outline_rounded, l.toolAskPdf, '/ai/ask?doc=$docId', c.brand),
        ],
      ],
    );
  }
}

/// Business card fields read on-device. "Add to contacts" opens the contacts app's own form, filled in (the user saves
/// it there); "Copy contact" puts a vCard on the clipboard. No contacts permission is requested.
class _ContactCardView extends StatelessWidget {
  const _ContactCardView({required this.contact});
  final ContactCard contact;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final c = context.pc;
    final k = contact;
    final rows = <(IconData, String)>[
      if (k.name != null) (Icons.person_outline_rounded, k.name!),
      if (k.title != null) (Icons.work_outline_rounded, k.title!),
      if (k.company != null) (Icons.business_outlined, k.company!),
      for (final p in k.phones) (Icons.phone_outlined, p),
      for (final e in k.emails) (Icons.alternate_email_rounded, e),
      for (final w in k.websites) (Icons.public_rounded, w),
      if (k.address != null) (Icons.place_outlined, k.address!),
    ];
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: PdfNovaCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(l.scanContactTitle, style: PType.titleMd),
            const SizedBox(height: 8),
            if (rows.isEmpty) Text(l.scanNoContactFields, style: PType.bodySm.copyWith(color: c.textSecondary)),
            for (final (icon, text) in rows)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 3),
                child: Row(
                  children: [
                    Icon(icon, size: 18, color: c.textSecondary),
                    const SizedBox(width: 10),
                    Expanded(child: SelectableText(text, style: PType.bodyMd)),
                  ],
                ),
              ),
            if (rows.isNotEmpty) ...[
              const SizedBox(height: 8),
              PdfNovaPrimaryButton(
                key: const Key('scan-add-contact'),
                label: l.scanAddContact,
                icon: Icons.person_add_alt_1_outlined,
                onPressed: () async {
                  final ok = await PlatformBridge.instance.addContact(k.toContactFields());
                  if (!ok && context.mounted) showPdfNovaSnack(context, l.scanNoContactsApp);
                },
              ),
              const SizedBox(height: 8),
              PdfNovaSecondaryButton(
                label: l.scanCopyContact,
                icon: Icons.contact_page_outlined,
                onPressed: () async {
                  await Clipboard.setData(ClipboardData(text: k.toVCard()));
                  if (context.mounted) showPdfNovaSnack(context, l.scanContactCopied);
                },
              ),
            ],
          ],
        ),
      ),
    );
  }
}

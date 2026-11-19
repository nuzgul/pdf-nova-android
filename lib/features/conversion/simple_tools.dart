import 'dart:convert';
import 'dart:io';
import 'dart:isolate';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart' show Bidi;
import 'package:path/path.dart' as p;
import 'package:pdf/pdf.dart' show PdfColor, PdfPageFormat;
import 'package:pdf/widgets.dart' as pw;
import 'package:pdfrx/pdfrx.dart' show PdfDocument, PdfPageView;

import '../page_organizer/page_grid.dart' show PdfDocLoader;
import '../../core/design_system/design_system.dart';
import '../../core/conversion/office_render.dart' show ltrLineWithRtlRuns;
import '../../core/errors/pdf_nova_failure.dart';
import '../../core/files/document_repository.dart';
import '../../core/pdf/pdf_ops.dart';
import '../../core/pdf/pdf_tools.dart';
import '../../core/pdf/sf_ops.dart';
import '../../core/providers.dart';
import '../../core/settings/app_settings.dart' show DefaultPageFormat;
import '../../core/ocr/searchable_pdf.dart' show pageTextsWithOcr;
import '../../core/utilities/l10n_x.dart';
import '../scan_review/scan_export_screen.dart' show scanOcrProvider;
import '../tools/tool_document.dart';
import '../tools/tool_scaffold.dart';

Widget _docSubtitle(BuildContext context, String name) => Text(
  name,
  maxLines: 1,
  overflow: TextOverflow.ellipsis,
  style: PType.bodySm.copyWith(color: context.pc.textSecondary),
);

Widget _infoCard(BuildContext context, IconData icon, String text, {Color? color}) {
  final c = context.pc;
  return PdfNovaCard(
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        PdfNovaIconTile(icon: icon, color: color ?? c.brand),
        const SizedBox(width: 14),
        Expanded(
          child: Text(text, style: PType.bodyMd.copyWith(color: c.textSecondary)),
        ),
      ],
    ),
  );
}

class FlattenScreen extends ConsumerWidget {
  const FlattenScreen({super.key, required this.docId});
  final String docId;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    return ToolDocument(
      docId: docId,
      builder: (context, doc, password) => ToolScaffold(
        toolId: 'flatten',
        title: l.toolFlatten,
        subtitle: _docSubtitle(context, doc.displayName),
        actionLabel: l.flattenAction,
        actionIcon: Icons.layers_clear_outlined,
        run: (progress) async {
          progress.indeterminate(null);
          final bytes = await flattenPdf(await File(doc.path).readAsBytes(), password: password);
          return ToolOutput([ToolResultFile(name: '${p.basenameWithoutExtension(doc.displayName)} flattened.pdf', sourceType: SourceType.edited, bytes: bytes)]);
        },
        body: ListView(
          padding: const EdgeInsets.all(PSpace.margin),
          children: [
            _infoCard(context, Icons.layers_outlined, l.flattenInfo),
            const SizedBox(height: PSpace.md),
            _infoCard(context, Icons.warning_amber_rounded, l.flattenWarning, color: context.pc.warning),
          ],
        ),
      ),
    );
  }
}

enum RepairMode { rebuild, raster, text }

typedef PdfDiagnosis = ({bool header, String? version, bool eof, int? pages, bool sfReadable, Object? openError});

/// What the file looks like before repairing: PDF header and end marker, whether PDFium (the engine that
/// repairs) can open it and how many pages it sees, and whether the stricter Syncfusion parser can read it.
Future<PdfDiagnosis> diagnosePdf(String path, String? password) async {
  final f = await File(path).open();
  late final Uint8List head, tail;
  try {
    final len = await f.length();
    head = await f.read(1024);
    await f.setPosition(len > 2048 ? len - 2048 : 0);
    tail = await f.read(2048);
  } finally {
    await f.close();
  }
  final headText = latin1.decode(head, allowInvalid: true);
  final version = RegExp(r'%PDF-(\d\.\d)').firstMatch(headText)?.group(1);
  int? pages;
  Object? openError;
  try {
    final d = await openForProcessing(path, password: password);
    pages = d.pages.length;
    await d.dispose();
  } catch (e) {
    openError = e;
  }
  var sf = false;
  try {
    await readMetadata(await File(path).readAsBytes(), password: password);
    sf = true;
  } catch (_) {}
  return (header: version != null, version: version, eof: latin1.decode(tail, allowInvalid: true).contains('%%EOF'), pages: pages, sfReadable: sf, openError: openError);
}

/// The repaired copy is reopened by PDFium and must have pages; otherwise nothing is saved.
Future<void> _verifyRepaired(Uint8List bytes) async {
  final d = await PdfDocument.openData(bytes);
  try {
    if (d.pages.isEmpty) throw const PdfNovaFailure(FailureKind.processingFailed, detail: 'repaired file has no pages');
  } finally {
    await d.dispose();
  }
}

/// Repair: [RepairMode.rebuild] re-saves the pages into a fresh file through PDFium (falls back to page images when
/// [fallback] and the rebuild fails), [RepairMode.raster] rebuilds every page as a picture, [RepairMode.text] keeps
/// only the text. Optional: metadata removed, bookmarks made from the headings of the original.
Future<Uint8List> repairPdf(
  String path,
  RepairMode mode, {
  String? password,
  bool fallback = true,
  bool stripMeta = false,
  bool bookmarks = false,
  PageProgress? onProgress,
  void Function()? onVerifying,
}) async {
  Uint8List bytes;
  switch (mode) {
    case RepairMode.rebuild:
      try {
        bytes = await resavePdf(path, password: password);
        await _verifyRepaired(bytes);
      } catch (e) {
        if (!fallback) rethrow;
        bytes = (await rasterRebuild(path, password: password, onProgress: onProgress)).pdf;
      }
    case RepairMode.raster:
      bytes = (await rasterRebuild(path, password: password, onProgress: onProgress)).pdf;
    case RepairMode.text:
      final src = await openForProcessing(path, password: password);
      final texts = <String>[];
      try {
        for (final page in src.pages) {
          try {
            texts.add(await pageText(page));
          } catch (_) {
            texts.add('');
          }
        }
      } finally {
        await src.dispose();
      }
      if (texts.every((t) => t.trim().isEmpty)) throw const PdfNovaFailure(FailureKind.noTextFound);
      bytes = await textToPdf(texts.join('\n\n'), await Fonts.load());
  }
  if (stripMeta) bytes = await removeMetadata(bytes);
  if (bookmarks && mode != RepairMode.text) {
    // Headings come from the original's text (page images have none).
    final headings = await detectHeadings(path, password: password).catchError((_) => <({String title, int page, int level})>[]);
    if (headings.isNotEmpty) bytes = await writeToc(bytes, [for (final h in headings) TocEntry(h.title, h.page, h.level)]);
  }
  onVerifying?.call();
  await _verifyRepaired(bytes);
  return bytes;
}

/// Stitch "Repair & reconstruct" (design_reference/v2/repair.png): real diagnostics, then one of three real rebuilds
/// (structure, page images, text only) with optional salvage rules. The result is reopened and must have pages
/// before anything is saved; otherwise the tool shows the failure.
class RepairScreen extends ConsumerStatefulWidget {
  const RepairScreen({super.key, required this.docId});
  final String docId;
  @override
  ConsumerState<RepairScreen> createState() => _RepairScreenState();
}

class _RepairScreenState extends ConsumerState<RepairScreen> {
  Future<PdfDiagnosis>? _diag;
  RepairMode _mode = RepairMode.rebuild;
  bool _fallback = true; // structure rebuild failing → page images
  bool _stripMeta = false;
  bool _bookmarks = false;

  Widget _row(IconData icon, String title, bool ok, String value, {bool warn = false}) {
    final c = context.pc;
    final (bg, fg) = ok ? (c.successTint.withValues(alpha: .5), c.successOn) : (warn ? (c.warningTint, c.warningOn) : (c.errorTint, c.error));
    return Padding(
      padding: const EdgeInsets.only(bottom: PSpace.sm),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(color: c.container, borderRadius: BorderRadius.circular(PRadius.input)),
        child: Row(
          children: [
            Icon(icon, size: 18, color: ok ? c.tertiary : fg),
            const SizedBox(width: 10),
            Expanded(
              child: Text(title, style: PType.bodyMd.copyWith(color: c.textPrimary)),
            ),
            const SizedBox(width: 8),
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 170),
              child: StitchPill(value, color: fg, background: bg),
            ),
          ],
        ),
      ),
    );
  }

  Widget _mode3(RepairMode m, String title, String sub, List<(IconData, String)> facts, {String? badge, required bool enabled}) {
    final c = context.pc;
    final on = _mode == m;
    return Padding(
      padding: const EdgeInsets.only(bottom: PSpace.sm),
      child: Opacity(
        opacity: enabled ? 1 : .5,
        child: Material(
          color: on ? c.brandTint.withValues(alpha: .45) : c.card,
          borderRadius: BorderRadius.circular(PRadius.card),
          child: InkWell(
            borderRadius: BorderRadius.circular(PRadius.card),
            onTap: enabled ? () => setState(() => _mode = m) : null,
            child: Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(PRadius.card),
                border: Border.all(color: on ? c.brandStrong : c.border, width: on ? 2 : 1),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.only(top: 2),
                    child: Icon(on ? Icons.radio_button_checked_rounded : Icons.radio_button_unchecked_rounded, size: 22, color: on ? c.brandInk : c.outlineVariant),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Wrap(
                          spacing: 6,
                          runSpacing: 4,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            Text(title, style: PType.titleSm.copyWith(color: c.textPrimary)),
                            if (badge != null) StitchPill(badge.toUpperCase(), color: Colors.white, background: c.brandStrong),
                          ],
                        ),
                        const SizedBox(height: 2),
                        Text(sub, style: PType.bodySm.copyWith(color: c.textSecondary)),
                        const SizedBox(height: 6),
                        Wrap(
                          spacing: 12,
                          runSpacing: 4,
                          children: [
                            for (final (icon, t) in facts)
                              Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(icon, size: 14, color: on ? c.brandInk : c.textSecondary),
                                  const SizedBox(width: 4),
                                  Text(t, style: PType.labelSm.copyWith(color: on ? c.brandInk : c.textSecondary)),
                                ],
                              ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final c = context.pc;
    return ToolDocument(
      docId: widget.docId,
      builder: (context, doc, password) {
        _diag ??= diagnosePdf(doc.path, password);
        return FutureBuilder<PdfDiagnosis>(
          future: _diag,
          builder: (context, snap) {
            final d = snap.data;
            final canOpen = d?.pages != null;
            final checks = d == null ? const <bool>[] : [d.header, d.eof, canOpen, d.sfReadable];
            final passed = checks.where((x) => x).length;
            final healthy = d != null && passed == 4;
            final severity = d == null ? null : (!canOpen ? l.repairCritical : (healthy ? l.repairHealthy : l.repairIssues));
            return ToolScaffold(
              toolId: 'repair',
              title: l.toolRepair,
              actionLabel: l.repairAction,
              actionIcon: Icons.auto_fix_high_rounded,
              canRun: canOpen,
              secondaryAction: (label: l.commonCancel, icon: Icons.close_rounded, onPressed: () => Navigator.of(context).maybePop()),
              bottomFooter: Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.lock_outline_rounded, size: 14, color: c.textSecondary),
                    const SizedBox(width: 6),
                    Flexible(
                      child: Text(l.repairLocalShort, style: PType.bodySm.copyWith(color: c.textSecondary)),
                    ),
                  ],
                ),
              ),
              run: (progress) async {
                final base = p.basenameWithoutExtension(doc.displayName);
                if (_mode != RepairMode.raster) progress.indeterminate(null);
                final bytes = await repairPdf(
                  doc.path,
                  _mode,
                  password: password,
                  fallback: _fallback,
                  stripMeta: _stripMeta,
                  bookmarks: _bookmarks,
                  onProgress: (a, b) => progress.report(a, b),
                  onVerifying: () => progress.indeterminate(l.repairVerifying),
                );
                return ToolOutput([ToolResultFile(name: '$base repaired.pdf', sourceType: SourceType.edited, bytes: bytes)]);
              },
              body: ListView(
                padding: const EdgeInsets.all(PSpace.margin),
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(color: c.card, borderRadius: BorderRadius.circular(PRadius.sheet), boxShadow: PShadow.card(c)),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          width: 52,
                          height: 52,
                          decoration: BoxDecoration(color: healthy ? c.successTint.withValues(alpha: .5) : c.errorTint, borderRadius: BorderRadius.circular(PRadius.card)),
                          child: Icon(healthy ? Icons.verified_outlined : Icons.healing_rounded, size: 26, color: healthy ? c.successOn : c.error),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      doc.displayName,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: PType.titleSm.copyWith(color: c.textPrimary),
                                    ),
                                  ),
                                  if (severity != null) ...[
                                    const SizedBox(width: 6),
                                    StitchPill(
                                      severity.toUpperCase(),
                                      color: healthy ? c.successOn : (!canOpen ? c.error : c.warningOn),
                                      background: healthy ? c.successTint.withValues(alpha: .5) : (!canOpen ? c.errorTint : c.warningTint),
                                    ),
                                  ],
                                ],
                              ),
                              Text(docMeta(context, doc), style: PType.bodySm.copyWith(color: c.textSecondary)),
                              if (d != null && !healthy) ...[
                                const SizedBox(height: 6),
                                Wrap(
                                  spacing: 6,
                                  runSpacing: 6,
                                  children: [
                                    if (!d.header) StitchPill(l.repairIssueHeader, icon: Icons.warning_amber_rounded, color: c.error, background: c.errorTint),
                                    if (!d.eof) StitchPill(l.repairIssueEof, icon: Icons.content_cut_rounded, color: c.warningOn, background: c.warningTint),
                                    if (!canOpen) StitchPill(l.repairIssueOpen, icon: Icons.broken_image_outlined, color: c.error, background: c.errorTint),
                                    if (!d.sfReadable) StitchPill(l.repairIssueXref, icon: Icons.table_rows_outlined, color: c.warningOn, background: c.warningTint),
                                  ],
                                ),
                              ],
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: PSpace.md),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(color: c.card, borderRadius: BorderRadius.circular(PRadius.sheet), boxShadow: PShadow.card(c)),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(
                          children: [
                            Icon(Icons.biotech_outlined, size: 20, color: c.brandInk),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(l.repairDiagnostics, style: PType.titleSm.copyWith(color: c.textPrimary)),
                                  Text(l.repairDiagnosticsSub, style: PType.bodySm.copyWith(color: c.textSecondary)),
                                ],
                              ),
                            ),
                            if (d != null) StitchPill(l.repairChecksPassed(passed, 4), color: c.successOn, background: c.successTint.withValues(alpha: .5)),
                          ],
                        ),
                        const SizedBox(height: 12),
                        if (d == null)
                          const LinearProgressIndicator()
                        else ...[
                          Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(color: c.container, borderRadius: BorderRadius.circular(PRadius.input)),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                Row(
                                  children: [
                                    Expanded(
                                      child: Text(l.repairViability, style: PType.bodySm.copyWith(color: c.textSecondary)),
                                    ),
                                    Text(
                                      canOpen ? l.repairViabilityPages(d.pages!) : l.repairViabilityNone,
                                      style: PType.labelMd.copyWith(color: canOpen ? c.successOn : c.error, fontWeight: FontWeight.w700),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 6),
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(3),
                                  child: LinearProgressIndicator(value: passed / 4, minHeight: 6, color: canOpen ? c.successOn : c.error, backgroundColor: c.surfaceContainer),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 8),
                          _row(Icons.title_rounded, l.repairHeader, d.header, d.header ? 'PDF ${d.version}' : l.repairMissing),
                          _row(Icons.vertical_align_bottom_rounded, l.repairEof, d.eof, d.eof ? l.repairFound : l.repairMissing, warn: true),
                          _row(Icons.account_tree_outlined, l.repairEngine, canOpen, canOpen ? l.commonPages(d.pages!) : l.repairFailed),
                          _row(Icons.table_rows_outlined, l.repairStrict, d.sfReadable, d.sfReadable ? l.repairOk : l.repairFailed, warn: true),
                        ],
                      ],
                    ),
                  ),
                  if (d != null && !canOpen) ...[
                    const SizedBox(height: PSpace.md),
                    PdfNovaNoteCard(title: l.repairCantTitle, body: l.repairCantBody, icon: Icons.report_gmailerrorred_rounded, tone: TagTone.error),
                  ],
                  if (d != null && healthy) ...[
                    const SizedBox(height: PSpace.md),
                    PdfNovaNoteCard(title: l.repairHealthyTitle, body: l.repairHealthyBody, icon: Icons.verified_outlined, tone: TagTone.success),
                  ],
                  const SizedBox(height: PSpace.md),
                  Text(l.repairMode, style: PType.titleMd.copyWith(color: c.textPrimary)),
                  const SizedBox(height: 8),
                  _mode3(
                    RepairMode.rebuild,
                    l.repairRebuild,
                    l.repairRebuildSub,
                    [(Icons.verified_outlined, l.repairFactVectors), (Icons.text_fields_rounded, l.repairFactText)],
                    badge: l.protectRecommended,
                    enabled: canOpen,
                  ),
                  _mode3(RepairMode.raster, l.repairRaster, l.repairRasterSub, [(Icons.image_outlined, l.repairFactImages)], enabled: canOpen),
                  _mode3(RepairMode.text, l.repairText, l.repairTextSub, [(Icons.text_fields_rounded, l.repairFactTextOnly)], enabled: canOpen),
                  const SizedBox(height: PSpace.sm),
                  PdfNovaSection(
                    icon: Icons.tune_rounded,
                    title: l.repairSalvage,
                    children: [
                      PdfNovaSwitchRow(
                        title: l.repairFallback,
                        subtitle: l.repairFallbackSub,
                        value: _fallback,
                        onChanged: _mode == RepairMode.rebuild ? (v) => setState(() => _fallback = v) : null,
                        tinted: false,
                      ),
                      PdfNovaSwitchRow(title: l.repairStripMeta, subtitle: l.repairStripMetaSub, value: _stripMeta, onChanged: (v) => setState(() => _stripMeta = v), tinted: false),
                      PdfNovaSwitchRow(
                        title: l.repairBookmarks,
                        subtitle: l.repairBookmarksSub,
                        value: _bookmarks,
                        onChanged: _mode == RepairMode.text ? null : (v) => setState(() => _bookmarks = v),
                        tinted: false,
                      ),
                    ],
                  ),
                  if (canOpen && d!.pages! > 0) ...[
                    const SizedBox(height: PSpace.md),
                    Row(
                      children: [
                        Icon(Icons.visibility_outlined, size: 18, color: c.tertiary),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(l.repairPreview, style: PType.titleSm.copyWith(color: c.textPrimary)),
                        ),
                        StitchPill(l.repairPagesRender, color: c.successOn, background: c.successTint.withValues(alpha: .5)),
                      ],
                    ),
                    const SizedBox(height: 8),
                    SizedBox(
                      height: 190,
                      child: PdfDocLoader(
                        path: doc.path,
                        password: password,
                        builder: (context, pdf) => PdfNovaScrollCue(
                          child: ListView.separated(
                            scrollDirection: Axis.horizontal,
                            itemCount: pdf.pages.length.clamp(0, 12),
                            separatorBuilder: (_, _) => const SizedBox(width: 10),
                            itemBuilder: (_, i) => SizedBox(
                              width: 130,
                              child: Column(
                                children: [
                                  Expanded(
                                    child: Stack(
                                      children: [
                                        Positioned.fill(
                                          child: Container(
                                            decoration: BoxDecoration(
                                              color: Colors.white,
                                              borderRadius: BorderRadius.circular(PRadius.sm),
                                              border: Border.all(color: c.border),
                                            ),
                                            clipBehavior: Clip.antiAlias,
                                            child: PdfPageView(document: pdf, pageNumber: i + 1, maximumDpi: 50),
                                          ),
                                        ),
                                        Positioned(
                                          left: 6,
                                          bottom: 6,
                                          child: StitchPill(l.repairPageRenders(i + 1), color: Colors.white, background: c.successOn),
                                        ),
                                      ],
                                    ),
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
            );
          },
        );
      },
    );
  }
}

// Exports the text layer; scanned pages without one are read with on-device OCR first.
class PdfToTextScreen extends ConsumerWidget {
  const PdfToTextScreen({super.key, required this.docId});
  final String docId;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    return ToolDocument(
      docId: docId,
      builder: (context, doc, password) => ToolScaffold(
        toolId: 'pdf_to_text',
        title: l.toolPdfToText,
        subtitle: _docSubtitle(context, doc.displayName),
        actionLabel: l.pdfToTextAction,
        actionIcon: Icons.text_snippet_outlined,
        run: (progress) async {
          final texts = await pageTextsWithOcr(
            doc.path,
            password: password,
            ocr: ref.read(scanOcrProvider),
            onText: (d, t) => progress.report(d, t),
            onOcr: (d, t) => progress.report(d, t, label: l.ocrRecognizing),
            isCancelled: () => progress.cancelled,
          );
          if (texts.every((t) => t.trim().isEmpty)) throw const PdfNovaFailure(FailureKind.noTextFound);
          final b = StringBuffer();
          for (final (i, t) in texts.indexed) {
            b
              ..writeln('--- ${l.commonPageOf(i + 1, texts.length)} ---')
              ..writeln(t.trim())
              ..writeln();
          }
          return ToolOutput([ToolResultFile(name: '${p.basenameWithoutExtension(doc.displayName)}.txt', sourceType: SourceType.converted, bytes: utf8.encode(b.toString()))]);
        },
        body: ListView(padding: const EdgeInsets.all(PSpace.margin), children: [_infoCard(context, Icons.text_snippet_outlined, l.pdfToTextInfo)]),
      ),
    );
  }
}

enum _Align { left, center, right, justify }

class TextToPdfScreen extends ConsumerStatefulWidget {
  const TextToPdfScreen({super.key});
  @override
  ConsumerState<TextToPdfScreen> createState() => _TextToPdfScreenState();
}

class _TextToPdfScreenState extends ConsumerState<TextToPdfScreen> {
  final _text = TextEditingController();
  final _name = TextEditingController(text: 'Notes');
  late bool _letter = ref.read(settingsProvider).defaultPageFormat == DefaultPageFormat.letter;
  double _fontSize = 12;
  double _margin = 56;
  _Align _align = _Align.left;

  @override
  void dispose() {
    _text.dispose();
    _name.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final c = context.pc;
    return ToolScaffold(
      toolId: 'text_to_pdf',
      title: l.toolTextToPdf,
      actionLabel: l.imgCreate,
      actionIcon: Icons.picture_as_pdf_outlined,
      canRun: _text.text.trim().isNotEmpty,
      run: (progress) async {
        progress.indeterminate(null);
        final fonts = await Fonts.load();
        final bytes = await textToPdf(_text.text, fonts, letter: _letter, fontSize: _fontSize, margin: _margin, align: _align.index);
        final name = _name.text.trim().isEmpty ? 'Notes' : _name.text.trim();
        return ToolOutput([ToolResultFile(name: '$name.pdf', sourceType: SourceType.converted, bytes: bytes)]);
      },
      body: ListView(
        padding: const EdgeInsets.all(PSpace.margin),
        children: [
          TextField(
            controller: _name,
            decoration: InputDecoration(labelText: l.outputName, suffixText: '.pdf'),
          ),
          const SizedBox(height: PSpace.md),
          TextField(
            controller: _text,
            onChanged: (_) => setState(() {}),
            minLines: 10,
            maxLines: 20,
            keyboardType: TextInputType.multiline,
            decoration: InputDecoration(hintText: l.textToPdfHint, alignLabelWithHint: true),
          ),
          Align(
            alignment: AlignmentDirectional.centerEnd,
            child: TextButton.icon(
              icon: const Icon(Icons.content_paste_rounded),
              label: Text(l.textToPdfPaste),
              onPressed: () async {
                final d = await Clipboard.getData(Clipboard.kTextPlain);
                if (d?.text != null) setState(() => _text.text = '${_text.text}${d!.text}');
              },
            ),
          ),
          const SizedBox(height: PSpace.sm),
          Text(l.imgPaper, style: PType.labelLg.copyWith(color: c.textSecondary)),
          const SizedBox(height: 8),
          PdfNovaSegmented<bool>(value: _letter, onChanged: (v) => setState(() => _letter = v), segments: [(value: false, label: 'A4', icon: null), (value: true, label: 'Letter', icon: null)]),
          const SizedBox(height: PSpace.md),
          Text('${l.designFontSize}: ${_fontSize.round()} pt', style: PType.labelLg.copyWith(color: c.textSecondary)),
          Slider(value: _fontSize, min: 8, max: 24, divisions: 16, onChanged: (v) => setState(() => _fontSize = v)),
          Text('${l.imgMargin}: ${(_margin / 72 * 25.4).round()} mm', style: PType.labelLg.copyWith(color: c.textSecondary)),
          Slider(value: _margin, min: 18, max: 108, onChanged: (v) => setState(() => _margin = v)),
          Text(l.designAlignment, style: PType.labelLg.copyWith(color: c.textSecondary)),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            children: [
              for (final (a, t) in [(_Align.left, l.alignLeft), (_Align.center, l.alignCenter), (_Align.right, l.alignRight), (_Align.justify, l.alignJustify)])
                PdfNovaFilterChip(label: t, selected: _align == a, onTap: () => setState(() => _align = a)),
            ],
          ),
        ],
      ),
    );
  }
}

final _arabicRe = RegExp('[؀-ۿ]');

/// [t] and its direction for a pdf paragraph: the first strong letter decides (Unicode rule), so "Total: 12 ريال"
/// stays left-to-right with its Arabic shaped in place instead of the whole line flipping to right-to-left.
(String, pw.TextDirection) bidiPara(String t) => !_arabicRe.hasMatch(t)
    ? (t, pw.TextDirection.ltr)
    : Bidi.startsWithRtl(t)
    ? (t, pw.TextDirection.rtl)
    : (t.split('\n').map((l) => ltrLineWithRtlRuns(l, _arabicRe)).join('\n'), pw.TextDirection.ltr);

/// Paginated text → PDF with Inter + Noto Naskh Arabic fallback and RTL paragraphs. Isolate-backed.
/// Two-column bilingual PDF: each source paragraph faces its translation (landscape A4, column titles on top).
Future<Uint8List> bilingualPdf(List<(String, String)> pairs, Fonts fonts, {required String leftTitle, required String rightTitle}) {
  return Isolate.run(() {
    final latin = pw.Font.ttf(fonts.latin.buffer.asByteData());
    final arabic = pw.Font.ttf(fonts.arabic.buffer.asByteData());
    final doc = pw.Document(compress: true);
    pw.Widget cell(String t, {bool head = false}) => pw.Padding(
      padding: const pw.EdgeInsets.all(6),
      child: pw.Text(
        bidiPara(t).$1,
        textDirection: bidiPara(t).$2,
        style: pw.TextStyle(fontSize: head ? 9 : 10.5, lineSpacing: 3, color: head ? const PdfColor.fromInt(0xFF3525CD) : null),
      ),
    );
    doc.addPage(
      pw.MultiPage(
        maxPages: 5000, // the package default (20) made long texts, text-only repairs and translations fail
        pageFormat: PdfPageFormat.a4.landscape,
        margin: const pw.EdgeInsets.all(36),
        theme: pw.ThemeData.withFont(base: latin, fontFallback: [arabic]),
        build: (_) => [
          pw.Table(
            columnWidths: const {0: pw.FlexColumnWidth(), 1: pw.FlexColumnWidth()},
            border: const pw.TableBorder(
              horizontalInside: pw.BorderSide(color: PdfColor.fromInt(0xFFE0E0EC), width: .5),
              verticalInside: pw.BorderSide(color: PdfColor.fromInt(0xFFE0E0EC), width: .5),
            ),
            children: [
              pw.TableRow(children: [cell(leftTitle.toUpperCase(), head: true), cell(rightTitle.toUpperCase(), head: true)]),
              for (final (a, b) in pairs)
                // Long paragraphs are split into lines so a row can break across pages.
                for (final (x, y) in _rows(a, b)) pw.TableRow(children: [cell(x), cell(y)]),
            ],
          ),
        ],
      ),
    );
    return doc.save();
  });
}

/// One table row per line of the longer side, so no single row is taller than a page.
List<(String, String)> _rows(String a, String b) {
  final la = a.split('\n'), lb = b.split('\n');
  if (la.length <= 12 && lb.length <= 12 && a.length < 1600 && b.length < 1600) return [(a, b)];
  final n = la.length > lb.length ? la.length : lb.length;
  return [for (var i = 0; i < n; i++) (i < la.length ? la[i] : '', i < lb.length ? lb[i] : '')];
}

/// Estimated text lines laid out per isolate run of [textToPdf] (~70 A4 pages; a paragraph counts one line per 90
/// characters plus its gap): the pdf package keeps every laid-out page in memory until it saves (~0.4 MB a page), so a
/// long text is written in parts and the parts are joined by PDFium — peak memory stays flat whatever the length
/// (round 23: a 10 MB text took > 1 GB, an 800 KB file of short lines 800 MB).
const textPdfChunkLines = 2500;

/// [text] as a PDF: one paragraph per line, Arabic shaped right to left. Long texts are laid out in parts (see
/// [textPdfChunkChars]); a paragraph longer than a page continues on the next one.
Future<Uint8List> textToPdf(String text, Fonts fonts, {bool letter = false, double fontSize = 12, double margin = 56, int align = 0}) async {
  final chunks = textPdfChunks(text.replaceAll('\r\n', '\n').split('\n'));
  Future<Uint8List> part(List<String> paragraphs) => Isolate.run(() => _textPdfPart(paragraphs, fonts, letter, fontSize, margin, align));
  if (chunks.length == 1) return part(chunks.single);
  final parts = <PdfDocument>[];
  try {
    for (final c in chunks) {
      parts.add(await PdfDocument.openData(await part(c)));
    }
    return await assemblePdf(parts, [
      for (final (i, d) in parts.indexed)
        for (var k = 0; k < d.pages.length; k++) (source: i, page: k, turns: 0),
    ]);
  } finally {
    for (final d in parts) {
      await d.dispose();
    }
  }
}

/// [paragraphs] grouped into parts of at most [maxLines] estimated lines; a paragraph longer than a part is cut at a
/// space (else anywhere).
List<List<String>> textPdfChunks(List<String> paragraphs, {int maxLines = textPdfChunkLines}) {
  const perLine = 90;
  final max = maxLines * perLine;
  final out = <List<String>>[[]];
  var lines = 0;
  void add(String p) {
    final cost = 2 + p.length ~/ perLine;
    if (lines + cost > maxLines && out.last.isNotEmpty) {
      out.add([]);
      lines = 0;
    }
    out.last.add(p);
    lines += cost;
  }

  for (var p in paragraphs) {
    while (p.length > max) {
      final cut = p.lastIndexOf(' ', max);
      final at = cut > max ~/ 2 ? cut : _safeCut(p, max);
      add(p.substring(0, at));
      p = p.substring(at).trimLeft();
    }
    add(p);
  }
  return out;
}

/// [para] cut into pieces of at most [max] characters, at a space when there is one in the second half; runs of more
/// than 60 characters without a space get a line break every 60 (the pdf package splits such a "word" a character at a
/// time, ~30 µs a character: a 2 MB run took over a minute). A cut never splits a surrogate pair.
List<String> textPieces(String para, {int max = 3000}) {
  final out = <String>[];
  while (para.length > max) {
    final cut = para.lastIndexOf(' ', max);
    final at = cut > max ~/ 2 ? cut : _safeCut(para, max);
    out.add(_hardWrap(para.substring(0, at)));
    para = para.substring(at).trimLeft();
  }
  return out..add(_hardWrap(para));
}

final _longRun = RegExp(r'\S{61,}');

String _hardWrap(String s) => s.replaceAllMapped(_longRun, (m) {
  final run = m[0]!;
  final lines = <String>[];
  for (var i = 0; i < run.length;) {
    final end = i + 60 >= run.length ? run.length : _safeCut(run, i + 60);
    lines.add(run.substring(i, end));
    i = end;
  }
  return lines.join('\n');
});

/// [at], or one before it when [at] falls between the two halves of a surrogate pair.
int _safeCut(String s, int at) => at > 0 && at < s.length && (s.codeUnitAt(at) & 0xFC00) == 0xDC00 ? at - 1 : at;

Future<Uint8List> _textPdfPart(List<String> paragraphs, Fonts fonts, bool letter, double fontSize, double margin, int align) {
  final latin = pw.Font.ttf(fonts.latin.buffer.asByteData());
  final arabic = pw.Font.ttf(fonts.arabic.buffer.asByteData());
  final doc = pw.Document(compress: true);
  final textAlign = [pw.TextAlign.left, pw.TextAlign.center, pw.TextAlign.right, pw.TextAlign.justify][align];
  doc.addPage(
    pw.MultiPage(
      maxPages: 5000, // the package default (20) made long texts, text-only repairs and translations fail
      pageFormat: letter ? PdfPageFormat.letter : PdfPageFormat.a4,
      margin: pw.EdgeInsets.all(margin),
      theme: pw.ThemeData.withFont(base: latin, fontFallback: [arabic]),
      build: (_) => [
        for (final para in paragraphs) ...[
          // Spanning direct children of the MultiPage, so a paragraph longer than a page continues on the next one
          // (before: "Widget won't fit into the page" for any paragraph over a page, round 23), in pieces of about a
          // page: the package lays a spanning text out again from its start on every page (a 200 KB paragraph took
          // 17 s); a piece starts a new line.
          for (final piece in textPieces(para))
            pw.Text(
              piece.isEmpty ? ' ' : bidiPara(piece).$1,
              textDirection: bidiPara(piece).$2,
              textAlign: textAlign,
              style: pw.TextStyle(fontSize: fontSize, lineSpacing: fontSize * .35),
              overflow: pw.TextOverflow.span,
            ),
          pw.SizedBox(height: fontSize * .5),
        ],
      ],
    ),
  );
  return doc.save();
}

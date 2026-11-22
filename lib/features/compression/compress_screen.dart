import 'dart:io';
import 'dart:isolate';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;

import '../../core/analytics/analytics.dart';
import '../../core/database/database.dart';
import '../../core/design_system/design_system.dart';
import '../../core/errors/pdf_nova_failure.dart';
import '../../core/files/document_repository.dart';
import '../../core/pdf/pdf_ops.dart';
import '../../core/pdf/pdfium_edit.dart' show PdfiumEditor, pdfiumRead;
import '../../core/pdf/sf_ops.dart';
import '../../core/providers.dart';
import '../../core/settings/app_settings.dart';
import '../../core/utilities/l10n_x.dart';
import '../files/document_thumbnail.dart';
import '../tools/tool_document.dart';
import '../tools/tool_scaffold.dart';

/// What Compress writes: Light = lossless (text, pictures and links kept); Balanced / Maximum = every page
/// re-rendered as a JPEG (150 dpi q70 / 100 dpi q50; text no longer selectable, said in the UI). Throws
/// [FailureKind.notSmaller] when the result is not smaller than the original (the original is then kept).
/// [onProgress] may throw to cancel between pages.
Future<Uint8List> compressPdf(String path, CompressionLevel level, {String? password, bool stripMetadata = true, PageProgress? onProgress}) async {
  final original = await File(path).length();
  late final Uint8List out;
  if (level == CompressionLevel.light) {
    out = await _lossless(path, password: password, stripMetadata: stripMetadata);
  } else {
    final (dpi, q) = level == CompressionLevel.balanced ? (150.0, 70) : (100.0, 50);
    final src = await openForProcessing(path, password: password);
    try {
      final n = src.pages.length;
      var jpegBytes = 0;
      out = await jpegPagesToPdf(n, (i) async {
        onProgress?.call(i, n);
        final page = src.pages[i];
        final r = await renderPageBgra(page, dpi);
        final jpeg = await encodeBgra(r.bgra, r.width, r.height, quality: q);
        // The file holds every JPEG, so once they outweigh the original it can't end up smaller: stop now instead of
        // rasterising the rest (a 101-page text PDF took ~80 s on the phone to learn that).
        if ((jpegBytes += jpeg.length) >= original) throw const PdfNovaFailure(FailureKind.notSmaller);
        return (jpeg: jpeg, widthPt: page.width, heightPt: page.height);
      }, onProgress: onProgress);
    } finally {
      await src.dispose();
    }
  }
  if (out.length >= original) throw const PdfNovaFailure(FailureKind.notSmaller);
  return out;
}

/// Light: the smaller of two lossless re-saves. Syncfusion keeps everything but never recompresses streams it
/// loaded (alone it made every test file a little bigger); the PDFium rebuild Flate-compresses uncompressed streams
/// and drops unused objects (5–12 % smaller on real files), but starts a new file, so it is used only for files
/// without form fields or encryption, and the outline and document properties are copied back.
Future<Uint8List> _lossless(String path, {String? password, required bool stripMetadata}) async {
  final bytes = await File(path).readAsBytes();
  var best = await recompressPdf(bytes, password: password, stripMetadata: stripMetadata);
  // The rebuild keeps only pages, outline and properties: never for a file whose catalog holds more (audit 2026-11-21:
  // a Factur-X invoice lost its XML attachment and was smaller *because* of it, so the rebuild was chosen).
  if (password == null && !await keepsCatalog(path, bytes)) {
    var rebuilt = await resavePdf(path);
    final toc = await readToc(bytes);
    if (toc.entries.isNotEmpty) rebuilt = await writeToc(rebuilt, toc.entries);
    final meta = (await readMetadata(bytes)).fields;
    final keep = {
      for (final k in stripMetadata ? const ['title'] : const ['title', 'author', 'subject', 'keywords', 'creator', 'producer']) k: ?meta[k],
    };
    if (keep.isNotEmpty) rebuilt = await removeMetadata(rebuilt, fields: const {}, replace: keep);
    if (rebuilt.length < best.length) best = rebuilt;
  }
  return best;
}

/// Whether [path] holds document-level data a page-only rebuild would lose: what PDFium reports
/// ([PdfiumEditor.hasCatalogData]), plus layers (/OCProperties: hidden layers would show) and PDF/A identification
/// (its XMP is never compressed), found in the raw bytes.
// ponytail: the raw markers miss a catalog stored in a compressed object stream; parse the catalog if that matters.
Future<bool> keepsCatalog(String path, Uint8List bytes) async {
  if (await pdfiumRead(path, (e) => e.hasCatalogData)) return true;
  // An outline entry that opens a web page (or runs an action) can't be written back as a page bookmark.
  if (await outlineHasActions(bytes)) return true;
  return Isolate.run(() => _hasAscii(bytes, '/OCProperties') || _hasAscii(bytes, 'pdfaid:part'));
}

bool _hasAscii(Uint8List b, String needle) {
  final n = needle.codeUnits;
  outer:
  for (var i = b.indexOf(n[0]); i >= 0 && i <= b.length - n.length; i = b.indexOf(n[0], i + 1)) {
    for (var k = 1; k < n.length; k++) {
      if (b[i + k] != n[k]) continue outer;
    }
    return true;
  }
  return false;
}

/// Stitch "Compress PDF". No estimates are shown up front — only real sizes after the file is written.
class CompressScreen extends ConsumerStatefulWidget {
  const CompressScreen({super.key, required this.docId});
  final String docId;
  @override
  ConsumerState<CompressScreen> createState() => _CompressScreenState();
}

class _CompressScreenState extends ConsumerState<CompressScreen> {
  late CompressionLevel _level = ref.read(settingsProvider).compression;
  bool _stripMetadata = true;
  bool _advanced = true;

  Future<ToolOutput> _run(Document doc, String? password, ToolProgress progress) async {
    final original = await File(doc.path).length();
    if (_level == CompressionLevel.light) progress.indeterminate(null);
    final out = await compressPdf(doc.path, _level, password: password, stripMetadata: _stripMetadata, onProgress: (d, t) => progress.report(d, t));
    final base = p.basenameWithoutExtension(doc.displayName);
    return ToolOutput([
      ToolResultFile(name: '$base compressed.pdf', sourceType: SourceType.compressed, bytes: out),
    ], details: (context, saved) => CompressionResult(original: original, compressed: out.length));
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final c = context.pc;
    return ToolDocument(
      docId: widget.docId,
      builder: (context, doc, password) {
        final rasterizes = _level != CompressionLevel.light;
        return ToolScaffold(
          toolId: 'compress',
          title: l.toolCompress,
          analyticsEvent: AnalyticsEvent.compressionCompleted,
          actions: [
            PdfNovaIconButton(
              icon: Icons.info_outline_rounded,
              tooltip: l.compressAbout,
              onPressed: () => showPdfNovaSheet<void>(
                context,
                builder: (ctx) => PdfNovaSheetBody(icon: Icons.info_outline_rounded, title: l.compressAbout, message: l.compressAboutBody),
              ),
            ),
          ],
          actionLabel: l.compressAction,
          actionIcon: Icons.bolt_rounded,
          successTitle: l.compressSuccess,
          run: (progress) => _run(doc, password, progress),
          body: ListView(
            padding: const EdgeInsets.all(PSpace.margin),
            children: [
              PdfNovaCard(
                padding: const EdgeInsets.all(PSpace.md + 2),
                child: Row(
                  children: [
                    SizedBox(
                      width: 56,
                      height: 64,
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(PRadius.badge),
                        child: DocumentThumbnail(doc: doc),
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            doc.displayName,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: PType.titleMd.copyWith(color: c.textPrimary, fontSize: 17),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            '${doc.pageCount == null ? '' : '${l.commonPages(doc.pageCount!)} • '}${l.compressOriginal(formatBytes(doc.sizeBytes))}',
                            style: PType.bodyMd.copyWith(color: c.textSecondary),
                          ),
                          if (doc.encrypted) ...[const SizedBox(height: 4), PdfNovaTag(l.tagEncrypted, icon: Icons.lock_outline_rounded, tone: TagTone.brand)],
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: PSpace.lg),
              PdfNovaSectionHeader(title: l.compressMode, caps: true),
              for (final lv in CompressionLevel.values)
                Padding(
                  padding: const EdgeInsets.only(bottom: PSpace.gutterSm),
                  child: _ModeCard(
                    selected: _level == lv,
                    onTap: () => setState(() => _level = lv),
                    title: switch (lv) {
                      CompressionLevel.light => l.compressLight,
                      CompressionLevel.balanced => l.compressRecommended,
                      CompressionLevel.maximum => l.compressMaximum,
                    },
                    body: switch (lv) {
                      CompressionLevel.light => l.compressLightBody,
                      CompressionLevel.balanced => l.compressBalancedBody,
                      CompressionLevel.maximum => l.compressMaximumBody,
                    },
                    tag: lv == CompressionLevel.light ? l.compressKeepsText : l.compressRasterTag,
                    tagTone: lv == CompressionLevel.light ? TagTone.success : TagTone.warning,
                    detail: switch (lv) {
                      CompressionLevel.light => l.compressLightDetail,
                      CompressionLevel.balanced => l.compressBalancedDetail,
                      CompressionLevel.maximum => l.compressMaximumDetail,
                    },
                  ),
                ),
              if (rasterizes)
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(color: c.warningTint, borderRadius: BorderRadius.circular(PRadius.input)),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(Icons.warning_amber_rounded, color: c.warningOn, size: 20),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(l.compressRasterWarning, style: PType.bodySm.copyWith(color: c.warningOn)),
                      ),
                    ],
                  ),
                ),
              const SizedBox(height: PSpace.md),
              PdfNovaCard(
                padding: EdgeInsets.zero,
                child: Column(
                  children: [
                    ListTile(
                      leading: const Icon(Icons.tune_rounded),
                      title: Text(l.compressAdvanced, style: PType.titleMd),
                      trailing: Icon(_advanced ? Icons.expand_less_rounded : Icons.expand_more_rounded),
                      onTap: () => setState(() => _advanced = !_advanced),
                    ),
                    if (_advanced)
                      SwitchListTile(
                        title: Text(l.compressStripMetadata),
                        subtitle: Text(l.compressStripMetadataBody),
                        value: _stripMetadata || rasterizes,
                        onChanged: rasterizes ? null : (v) => setState(() => _stripMetadata = v),
                      ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _ModeCard extends StatelessWidget {
  const _ModeCard({required this.selected, required this.onTap, required this.title, required this.body, required this.tag, required this.tagTone, required this.detail});
  final bool selected;
  final VoidCallback onTap;
  final String title;
  final String body;
  final String tag;
  final TagTone tagTone;
  final String detail;

  @override
  Widget build(BuildContext context) {
    final c = context.pc;
    return Semantics(
      selected: selected,
      inMutuallyExclusiveGroup: true,
      child: PdfNovaCard(
        onTap: onTap,
        selected: selected,
        color: selected ? c.aiTint : c.card,
        padding: const EdgeInsets.all(PSpace.md + 2),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AnimatedContainer(
              duration: PMotion.base,
              width: 26,
              height: 26,
              margin: const EdgeInsets.only(top: 2),
              decoration: BoxDecoration(shape: BoxShape.circle, color: selected ? c.brandStrong : c.containerHigh),
              child: selected ? const Icon(Icons.check_rounded, size: 16, color: Colors.white) : null,
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Wrap(
                    spacing: 8,
                    runSpacing: 4,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Text(title, style: PType.headlineSm.copyWith(color: c.textPrimary)),
                      PdfNovaTag(tag, tone: tagTone),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(body, style: PType.bodyMd.copyWith(color: c.textSecondary)),
                  if (selected) ...[
                    const SizedBox(height: 10),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                      decoration: BoxDecoration(color: c.card, borderRadius: BorderRadius.circular(PRadius.sm)),
                      child: Row(
                        children: [
                          Icon(Icons.auto_fix_high_rounded, size: 16, color: c.brand),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(detail, style: PType.labelMd.copyWith(color: c.textPrimary)),
                          ),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Real before/after numbers from the files on disk.
class CompressionResult extends StatelessWidget {
  const CompressionResult({super.key, required this.original, required this.compressed});
  final int original;
  final int compressed;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final c = context.pc;
    final saved = original - compressed;
    final pct = original == 0 ? 0 : (saved * 100 / original);
    return PdfNovaCard(
      color: c.container,
      padding: const EdgeInsets.all(PSpace.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                formatBytes(original),
                style: PType.headlineSm.copyWith(color: c.textTertiary, decoration: TextDecoration.lineThrough),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 10),
                child: Icon(Icons.arrow_forward_rounded, color: c.textTertiary),
              ),
              Text(formatBytes(compressed), style: PType.metric.copyWith(fontSize: 28, color: c.brand)),
              const Spacer(),
              PdfNovaTag(l.compressSavedPct(pct.round()), icon: Icons.eco_outlined, tone: TagTone.success, solid: true),
            ],
          ),
          const SizedBox(height: PSpace.md),
          Text(
            l.compressFreed(formatBytes(saved), pct.toStringAsFixed(1)),
            style: PType.labelLg.copyWith(color: c.textPrimary, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(PRadius.pill),
            child: Row(
              children: [
                Expanded(
                  flex: compressed.clamp(1, 1 << 31),
                  child: Container(height: 10, color: c.brandStrong),
                ),
                Expanded(
                  flex: saved.clamp(1, 1 << 31),
                  child: Container(height: 10, color: c.success),
                ),
              ],
            ),
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              Text(l.compressNewDoc, style: PType.labelSm.copyWith(color: c.brand)),
              const Spacer(),
              Text(l.compressReclaimed, style: PType.labelSm.copyWith(color: c.successOn)),
            ],
          ),
        ],
      ),
    );
  }
}

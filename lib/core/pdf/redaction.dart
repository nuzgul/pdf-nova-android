import 'dart:typed_data';
import 'dart:ui';

import 'package:pdfrx/pdfrx.dart';

import '../errors/paperly_failure.dart';
import 'pdf_ops.dart';

/// Rects are in *view points* (displayed page, top-left origin).
typedef RedactionMap = Map<int, List<Rect>>;

/// Every occurrence of [term] (case-insensitive) as view-point rects, one per text line fragment.
Future<RedactionMap> findTermRects(PdfDocument doc, String term) async {
  final out = <int, List<Rect>>{};
  if (term.trim().isEmpty) return out;
  for (final (i, page) in doc.pages.indexed) {
    final text = await page.loadStructuredText();
    final size = Size(page.width, page.height);
    await for (final m in text.allMatches(term.trim())) {
      for (final f in m.enumerateFragmentBoundingRects()) {
        out.putIfAbsent(i, () => []).add(f.bounds.toRect(page: page, scaledPageSize: size).inflate(1.5));
      }
    }
  }
  return out;
}

/// True redaction: every page with a box is re-rendered to an image with the boxes burned in, and that
/// image replaces the page. The original page's text, vectors, images and annotations are not copied,
/// nor are document metadata, bookmarks or attachments. Other pages are copied unchanged.
/// The result is re-opened and verified before it is returned; failure throws
/// [FailureKind.redactionVerificationFailed] and nothing is saved.
Future<Uint8List> redactPdf(String path, RedactionMap boxes, {String? password, double dpi = 200, List<String> mustNotContain = const [], PageProgress? onProgress}) async {
  final pages = boxes.keys.where((k) => boxes[k]!.isNotEmpty).toList()..sort();
  if (pages.isEmpty) throw const PaperlyFailure(FailureKind.processingFailed, detail: 'no boxes');
  final src = await openForProcessing(path, password: password);
  PdfDocument? raster;
  final out = await PdfDocument.createNew(sourceName: 'redacted');
  try {
    final k = dpi / 72;
    final rasterPdf = await jpegPagesToPdf(pages.length, (n) async {
      final page = src.pages[pages[n]];
      final r = await renderPageBgra(page, dpi);
      final black = [
        for (final b in boxes[pages[n]]!)
          (x: (b.left * k).floor(), y: (b.top * k).floor(), w: (b.width * k).ceil() + 1, h: (b.height * k).ceil() + 1),
      ];
      return (jpeg: await encodeBgra(r.bgra, r.width, r.height, quality: 90, blackBoxes: black), widthPt: page.width, heightPt: page.height);
    }, onProgress: onProgress);
    raster = await PdfDocument.openData(rasterPdf);
    out.pages = [for (final (i, p) in src.pages.indexed) pages.contains(i) ? raster.pages[pages.indexOf(i)] : p];
    final bytes = await out.encodePdf(removeSecurity: true);
    await verifyRedaction(bytes, pages, mustNotContain);
    return bytes;
  } finally {
    await out.dispose();
    await raster?.dispose();
    await src.dispose();
  }
}

/// Redacted pages must carry no extractable text, and no [mustNotContain] term may survive anywhere.
Future<void> verifyRedaction(Uint8List pdf, List<int> redactedPages, List<String> mustNotContain) async {
  final d = await PdfDocument.openData(pdf);
  try {
    for (final (i, page) in d.pages.indexed) {
      final text = (await pageText(page)).toLowerCase();
      if (redactedPages.contains(i) && text.trim().isNotEmpty) {
        throw PaperlyFailure(FailureKind.redactionVerificationFailed, detail: 'text on page ${i + 1}');
      }
      for (final t in mustNotContain) {
        if (t.trim().isNotEmpty && text.contains(t.trim().toLowerCase())) {
          throw PaperlyFailure(FailureKind.redactionVerificationFailed, detail: 'term on page ${i + 1}');
        }
      }
    }
  } finally {
    await d.dispose();
  }
}

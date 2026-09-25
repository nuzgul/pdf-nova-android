import 'dart:io';
import 'dart:ui' show Rect;
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:flutter/services.dart' show rootBundle;
import 'package:path/path.dart' as p;
import 'package:pdfrx/pdfrx.dart';
import 'package:uuid/uuid.dart';

import '../errors/paperly_failure.dart';
import '../pdf/pdf_ops.dart';
import '../pdf/pdfium_edit.dart';
import '../pdf/table_extract.dart' show PositionedWord;
import 'ocr_service.dart';

/// OCR result for one page, in *view* points (rotated page, top-left origin).
class PageOcr {
  const PageOcr(this.pageIndex, this.ocr, this.pxToPt);
  final int pageIndex; // 0-based
  final OcrPage ocr;
  final double pxToPt; // multiply OCR pixel coordinates by this to get view points

  /// Recognised words with their boxes in view points.
  List<PositionedWord> get words => [
    for (final l in ocr.lines)
      for (final w in l.words) (text: w.text, box: Rect.fromLTRB(w.box.left * pxToPt, w.box.top * pxToPt, w.box.right * pxToPt, w.box.bottom * pxToPt)),
  ];
}

const ocrDpi = 300.0;

/// A page with this little text is treated as a scan without a text layer.
bool lacksText(String pageText) => pageText.trim().length <= 20;

/// On-device OCR of [pages] (0-based) of a PDF, for tools that need text from scanned pages. Nothing is uploaded.
typedef ScanOcr = Future<List<PageOcr>> Function(String path, List<int> pages, {String? password, void Function(int done, int total)? onProgress, bool Function()? isCancelled});

/// Text of every page of a PDF. Pages without a text layer (scans) are read with [ocr] first, so tools that need
/// text (translate, AI, PDF → Word/TXT) also work on scans.
Future<List<String>> pageTextsWithOcr(
  String path, {
  String? password,
  ScanOcr? ocr,
  void Function(int done, int total)? onText,
  void Function(int done, int total)? onOcr,
  bool Function()? isCancelled,
}) async {
  final doc = await openForProcessing(path, password: password);
  final texts = <String>[];
  try {
    for (final page in doc.pages) {
      texts.add(await pageText(page));
      onText?.call(texts.length, doc.pages.length);
    }
  } finally {
    await doc.dispose();
  }
  final scans = [
    for (final (i, t) in texts.indexed)
      if (lacksText(t)) i,
  ];
  if (ocr != null && scans.isNotEmpty) {
    for (final po in await ocr(path, scans, password: password, onProgress: onOcr, isCancelled: isCancelled)) {
      if (!po.ocr.isEmpty) texts[po.pageIndex] = po.ocr.text;
    }
  }
  return texts;
}

/// Renders and recognises pages. Pages that already carry a text layer are skipped when [skipPagesWithText].
Future<({List<PageOcr> pages, int skipped})> ocrPdf(
  String path, {
  required OcrService service,
  required OcrLanguage language,
  required Directory workDir,
  String? password,
  List<int>? onlyPages, // 0-based
  bool skipPagesWithText = true,
  void Function(int done, int total)? onProgress,
  bool Function()? isCancelled,
}) async {
  final doc = await openForProcessing(path, password: password);
  final results = <PageOcr>[];
  var skipped = 0;
  try {
    final indices = onlyPages ?? [for (var i = 0; i < doc.pages.length; i++) i];
    for (final (n, i) in indices.indexed) {
      if (isCancelled?.call() ?? false) throw const PaperlyFailure(FailureKind.cancelled);
      onProgress?.call(n, indices.length);
      final page = doc.pages[i];
      if (skipPagesWithText && !lacksText(await pageText(page))) {
        skipped++;
        continue;
      }
      // 300 DPI, but cap the long edge so huge pages don't exhaust memory.
      final dpi = math.min(ocrDpi, 4000 / math.max(page.width, page.height) * 72);
      final r = await renderPageBgra(page, dpi);
      final jpg = await encodeBgra(r.bgra, r.width, r.height, quality: 92);
      final file = File(p.join(workDir.path, 'ocr_${const Uuid().v4()}.jpg'));
      await file.writeAsBytes(jpg);
      try {
        final ocr = await service.recognize(file.path, language);
        results.add(PageOcr(i, ocr, page.width / r.width));
      } finally {
        await file.delete();
      }
    }
    onProgress?.call(indices.length, indices.length);
    return (pages: results, skipped: skipped);
  } finally {
    await doc.dispose();
  }
}

/// Adds invisible, selectable OCR text on top of the original page content (nothing is rasterised).
Future<Uint8List> applyTextLayer(String path, List<PageOcr> pages, {String? password}) async {
  final arabicFont = (await rootBundle.load('assets/fonts/NotoNaskhArabic-Regular.ttf')).buffer.asUint8List();
  return pdfiumEdit(path, password: password, (e) {
    e.arabicFontBytes = arabicFont;
    for (final po in pages) {
      if (po.ocr.isEmpty) continue;
      e.withPage(po.pageIndex, (page) {
        for (final w in po.words) {
          page.addInvisibleText(w.text, page.rectFromView(w.box), arabic: isArabicText(w.text));
        }
      });
    }
  });
}

/// Confirms the output is really searchable: every OCR'd page must now expose a text layer that contains
/// a good share of the recognised words. Throws if not (the export is then discarded).
Future<void> verifySearchable(Uint8List pdf, List<PageOcr> pages, {String? password}) async {
  final doc = await PdfDocument.openData(pdf, passwordProvider: password == null ? null : () => password, firstAttemptByEmptyPassword: password == null);
  try {
    for (final po in pages.where((p) => !p.ocr.isEmpty)) {
      final text = (await pageText(doc.pages[po.pageIndex])).replaceAll(RegExp(r'\s+'), ' ');
      final words = [for (final l in po.ocr.lines) ...l.words.map((w) => w.text)].where((w) => w.length >= 3).take(30).toList();
      if (words.isEmpty) continue;
      final found = words.where(text.contains).length;
      if (found < words.length * .6) throw PaperlyFailure(FailureKind.ocrFailed, detail: 'verify p${po.pageIndex + 1}: $found/${words.length}');
    }
  } finally {
    await doc.dispose();
  }
}

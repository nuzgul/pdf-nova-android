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

/// A page with at least this much text is a real text page: OCR is skipped when [ocrPdf]'s skipPagesWithText.
/// Pages with less (a scanner app's stamp, a page number over a scan) are recognised, and only the words not
/// already in the text layer are added.
const realTextChars = 200;

/// Renders and recognises pages. With [skipPagesWithText], pages that already carry a real text layer are skipped
/// ([skipped]), and on pages with a little text only new words are kept.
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
      final existing = skipPagesWithText ? await page.loadText() : null;
      final chars = existing?.fullText.replaceAll(RegExp(r'\s'), '').length ?? 0;
      if (chars >= realTextChars) {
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
        var ocr = await service.recognize(file.path, language);
        final pxToPt = page.width / r.width;
        if (chars > 0) {
          ocr = withoutWordsOn(ocr, [for (final c in existing!.charRects) c.toRect(page: page)], pxToPt);
          if (ocr.isEmpty) {
            skipped++; // everything readable is already in the text layer
            continue;
          }
        }
        results.add(PageOcr(i, ocr, pxToPt));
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

/// [ocr] without the words whose centre lies on text the page already has ([taken], view points), so a page is
/// never searchable twice for the same word.
OcrPage withoutWordsOn(OcrPage ocr, List<Rect> taken, double pxToPt) {
  bool covered(OcrWord w) {
    final c = w.box.center * pxToPt;
    return taken.any((t) => t.inflate(1).contains(c));
  }

  final lines = <OcrLine>[
    for (final l in ocr.lines)
      if (l.words.where((w) => !covered(w)).toList() case final ws when ws.isNotEmpty) OcrLine(ws.map((w) => w.text).join(' '), l.box, ws, rtl: l.rtl, confidence: l.confidence),
  ];
  return OcrPage(lines, engine: ocr.engine, language: ocr.language);
}

/// Adds invisible, selectable OCR text on top of the original page content (nothing is rasterised).
Future<Uint8List> applyTextLayer(String path, List<PageOcr> pages, {String? password}) async {
  // A cut of Noto Naskh where every glyph belongs to exactly one character: PDFium's text extraction loses letters
  // whose glyph the full font shares with a presentation form (م, و), so Arabic words wouldn't be found by search.
  final arabicFont = (await rootBundle.load('assets/fonts/ArabicTextLayer.ttf')).buffer.asUint8List();
  return pdfiumEdit(path, password: password, (e) {
    e.arabicFontBytes = arabicFont;
    for (final po in pages) {
      if (po.ocr.isEmpty) continue;
      e.withPage(po.pageIndex, (page) {
        for (final w in po.words) {
          page.addInvisibleText(searchableForm(w.text), page.rectFromView(w.box), arabic: isArabicText(w.text));
        }
      });
    }
  });
}

const _ligatures = {'ﬀ': 'ff', 'ﬁ': 'fi', 'ﬂ': 'fl', 'ﬃ': 'ffi', 'ﬄ': 'ffl', 'ﬅ': 'st', 'ﬆ': 'st'};

/// The text as people type it when they search: typographic ligatures split into letters.
String searchableForm(String text) => text.replaceAllMapped(RegExp('[ﬀ-ﬆ]'), (m) => _ligatures[m[0]] ?? m[0]!);

/// Confirms the output is really searchable: on every OCR'd page, the text layer read back from the new PDF (what
/// search, selection and copy use) must contain the recognised words, Arabic and Latin checked separately so one
/// script can't hide the other failing. Throws [FailureKind.ocrFailed] if not; nothing is saved then.
Future<void> verifySearchable(Uint8List pdf, List<PageOcr> pages, {String? password}) async {
  final doc = await PdfDocument.openData(pdf, passwordProvider: password == null ? null : () => password, firstAttemptByEmptyPassword: password == null);
  try {
    for (final po in pages.where((p) => !p.ocr.isEmpty)) {
      final text = (await pageText(doc.pages[po.pageIndex])).replaceAll(RegExp(r'\s+'), ' ');
      final words = [for (final l in po.ocr.lines) ...l.words.map((w) => searchableForm(w.text))];
      for (final arabic in [true, false]) {
        final checked = words.where((w) => isArabicText(w) == arabic && w.runes.length >= (arabic ? 2 : 3) && (arabic || _winAnsi(w))).toList();
        if (checked.isEmpty) continue;
        final sample = [for (var i = 0; i < checked.length; i += (checked.length / 40).ceil()) checked[i]];
        final found = sample.where(text.contains).length;
        if (found < sample.length * .9) throw PaperlyFailure(FailureKind.ocrFailed, detail: 'verify p${po.pageIndex + 1} ${arabic ? 'ar' : 'latin'}: $found/${sample.length}');
      }
    }
  } finally {
    await doc.dispose();
  }
}

/// Characters the standard Helvetica of the text layer can carry (Latin-1 and the WinAnsi extras).
bool _winAnsi(String s) => s.runes.every((r) => r < 0x80 || (r >= 0xA0 && r <= 0xFF) || '€‚ƒ„…†‡ˆ‰Š‹ŒŽ‘’“”•–—˜™š›œžŸ'.runes.contains(r));

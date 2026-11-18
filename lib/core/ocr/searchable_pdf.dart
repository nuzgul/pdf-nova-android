import 'dart:io';
import 'dart:ui' show Rect;
import 'dart:math' as math;
import 'dart:isolate';
import 'dart:typed_data';

import 'package:flutter/services.dart' show rootBundle;
import 'package:path/path.dart' as p;
import 'package:pdfrx/pdfrx.dart';
import 'package:uuid/uuid.dart';

import '../errors/pdf_nova_failure.dart';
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
  Set<int>? only, // 0-based pages to read; the others come back empty (nothing extracted or recognised)
}) async {
  final doc = await openForProcessing(path, password: password);
  final texts = <String>[];
  try {
    for (final (i, page) in doc.pages.indexed) {
      texts.add(only == null || only.contains(i) ? await pageText(page) : '');
      onText?.call(texts.length, doc.pages.length);
    }
  } finally {
    await doc.dispose();
  }
  final scans = [
    for (final (i, t) in texts.indexed)
      if ((only == null || only.contains(i)) && lacksText(t)) i,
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
/// ([skipped]), and on pages with a little text only new words are kept. A page [service] has already read (same
/// file content, language, at least [dpi]; with the contrast clean-up when [enhance] is true, without when false,
/// either when null) is not read again ([OcrPageCache]).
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
  double dpi = ocrDpi,
  bool? enhance,
}) async {
  final hash = await service.cache.docHash(path);
  final doc = await openForProcessing(path, password: password);
  final results = <PageOcr>[];
  var skipped = 0;
  try {
    final indices = onlyPages ?? [for (var i = 0; i < doc.pages.length; i++) i];
    for (final (n, i) in indices.indexed) {
      if (isCancelled?.call() ?? false) throw const PdfNovaFailure(FailureKind.cancelled);
      onProgress?.call(n, indices.length);
      final page = doc.pages[i];
      final existing = skipPagesWithText ? await page.loadText() : null;
      final chars = existing?.fullText.replaceAll(RegExp(r'\s'), '').length ?? 0;
      if (chars >= realTextChars) {
        skipped++;
        continue;
      }
      var reading = service.cache.get(hash, i, language, dpi: dpi, enhance: enhance);
      if (reading == null) {
        // [dpi] (300 by default), but cap the long edge so huge pages don't exhaust memory.
        final at = math.min(dpi, 4000 / math.max(page.width, page.height) * 72);
        final r = await renderPageBgra(page, at);
        final jpg = enhance ?? false ? await enhancedForOcr(r.bgra, r.width, r.height) : await encodeBgra(r.bgra, r.width, r.height, quality: 92);
        final file = File(p.join(workDir.path, 'ocr_${const Uuid().v4()}.jpg'));
        await file.writeAsBytes(jpg);
        try {
          reading = (ocr: await service.recognize(file.path, language), pxToPt: page.width / r.width, dpi: dpi, enhance: enhance ?? false);
          service.cache.put(hash, i, language, reading);
        } finally {
          await file.delete();
        }
      }
      var ocr = reading.ocr;
      if (chars > 0) {
        ocr = withoutWordsOn(ocr, [for (final c in existing!.charRects) c.toRect(page: page)], reading.pxToPt);
        if (ocr.isEmpty) {
          skipped++; // everything readable is already in the text layer
          continue;
        }
      }
      results.add(PageOcr(i, ocr, reading.pxToPt));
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
        Rect pt(Rect r) => Rect.fromLTRB(r.left * po.pxToPt, r.top * po.pxToPt, r.right * po.pxToPt, r.bottom * po.pxToPt);
        for (final l in po.ocr.lines) {
          for (final (i, w) in l.words.indexed) {
            // Every word but a right-to-left line's last carries its space: readers that infer spaces from gaps
            // (PDFium: Chrome, Android viewers) ran tightly boxed OCR words together on copy ("dellariunione",
            // "presentidiciotto"), and OCR may cut one printed line into pieces whose ends touch ("withinthirty", build 6
            // on a phone). In a right-to-left run the space falls before the word, where it split the line's last word.
            // The box is still the word's own: a text object's bounds end at its last glyph, so the letters fill
            // the word's box and the space falls just after it (before it, in a right-to-left run).
            final text = searchableForm(w.text) + (i + 1 < l.words.length || !l.rtl ? ' ' : '');
            // Along the line: sideways, and tilted at its own angle too.
            page.addInvisibleTextTurned(text, pt(w.upright ?? w.box), arabic: isArabicText(w.text), turns: l.turns, angle: w.upright == null ? null : l.angle);
          }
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
  final failed = await _unverified(pdf, pages, password: password);
  if (failed.isNotEmpty) throw PdfNovaFailure(FailureKind.ocrFailed, detail: failed.values.first);
}

/// The pages of [pages] (by index) whose recognised words the text layer of [pdf] does not give back, with why.
Future<Map<int, String>> _unverified(Uint8List pdf, List<PageOcr> pages, {String? password}) async {
  final doc = await PdfDocument.openData(pdf, passwordProvider: passwordOnce(password), firstAttemptByEmptyPassword: password == null);
  final failed = <int, String>{};
  try {
    for (final po in pages.where((p) => !p.ocr.isEmpty)) {
      final text = (await pageText(doc.pages[po.pageIndex])).replaceAll(RegExp(r'\s+'), ' ');
      final words = [for (final l in po.ocr.lines) ...l.words.map((w) => searchableForm(w.text))];
      for (final arabic in [true, false]) {
        final checked = words.where((w) => isArabicText(w) == arabic && w.runes.length >= (arabic ? 2 : 3) && (arabic || _winAnsi(w))).toList();
        if (checked.isEmpty) continue;
        final sample = [for (var i = 0; i < checked.length; i += (checked.length / 40).ceil()) checked[i]];
        final found = sample.where(text.contains).length;
        if (found < sample.length * .9) failed[po.pageIndex] ??= 'verify p${po.pageIndex + 1} ${arabic ? 'ar' : 'latin'}: $found/${sample.length}';
      }
    }
    return failed;
  } finally {
    await doc.dispose();
  }
}

/// Adds the text layer to [path] and checks it page by page. A page whose words cannot be read back from its layer
/// (an engine's guess at handwriting, characters the layer can't carry) is left without a layer instead of costing
/// every other page its own. Returns the PDF and the pages that are searchable; [FailureKind.ocrFailed] when none is.
Future<({Uint8List pdf, List<PageOcr> pages})> searchableLayer(String path, List<PageOcr> pages, {String? password}) async {
  final recognised = pages.where((p) => !p.ocr.isEmpty).toList();
  var out = await applyTextLayer(path, recognised, password: password);
  final bad = await _unverified(out, recognised, password: password);
  if (bad.isEmpty) return (pdf: out, pages: recognised);
  // On a failing page, keep the words its layer does give back (the page's real text) and drop the rest (the
  // guesses: a stamp, a photo or handwriting read as words).
  final doc = await PdfDocument.openData(out, passwordProvider: passwordOnce(password), firstAttemptByEmptyPassword: password == null);
  final ok = <PageOcr>[];
  try {
    for (final po in recognised) {
      if (!bad.containsKey(po.pageIndex)) {
        ok.add(po);
        continue;
      }
      final text = (await pageText(doc.pages[po.pageIndex])).replaceAll(RegExp(r'\s+'), ' ');
      final lines = [
        for (final l in po.ocr.lines)
          if (l.words.where((w) => text.contains(searchableForm(w.text).trim())).toList() case final ws when ws.isNotEmpty)
            OcrLine(ws.map((w) => w.text).join(' '), l.box, ws, rtl: l.rtl, confidence: l.confidence),
      ];
      final kept = PageOcr(po.pageIndex, OcrPage(lines, engine: po.ocr.engine, language: po.ocr.language), po.pxToPt);
      if (kept.ocr.charCount >= 20) ok.add(kept);
    }
  } finally {
    await doc.dispose();
  }
  if (ok.isEmpty) throw PdfNovaFailure(FailureKind.ocrFailed, detail: bad.values.first);
  out = await applyTextLayer(path, ok, password: password);
  await verifySearchable(out, ok, password: password);
  return (pdf: out, pages: ok);
}

/// Characters the standard Helvetica of the text layer can carry (Latin-1 and the WinAnsi extras).
bool _winAnsi(String s) => s.runes.every((r) => r < 0x80 || (r >= 0xA0 && r <= 0xFF) || '€‚ƒ„…†‡ˆ‰Š‹ŒŽ‘’“”•–—˜™š›œžŸ'.runes.contains(r));

/// Grey, contrast-stretched JPEG for OCR ("contrast clean-up"): faint scans and coloured paper read better.
Future<Uint8List> enhancedForOcr(Uint8List bgra, int width, int height) async {
  // Grey, stretched to the full range, contrast 1.25 around the middle — in one pass over the bytes (the image
  // package's grayscale / normalize / adjustColor + Dart JPEG took 4.2 s a 300 dpi page on the host), then encoded by
  // Android when it can ([encodeBgra]).
  final grey = await Isolate.run(() {
    final n = width * height;
    final lum = Uint8List(n);
    var lo = 255, hi = 0;
    for (var i = 0, o = 0; o < n; i += 4, o++) {
      final v = (bgra[i + 2] * 299 + bgra[i + 1] * 587 + bgra[i] * 114) ~/ 1000;
      lum[o] = v;
      if (v < lo) lo = v;
      if (v > hi) hi = v;
    }
    final span = hi > lo ? hi - lo : 1;
    final map = Uint8List(256);
    for (var v = 0; v < 256; v++) {
      final stretched = (v - lo) * 255 / span;
      map[v] = ((stretched - 127.5) * 1.25 + 127.5).round().clamp(0, 255);
    }
    final out = Uint8List(n * 4);
    for (var o = 0, i = 0; o < n; o++, i += 4) {
      final g = map[lum[o]];
      out[i] = g;
      out[i + 1] = g;
      out[i + 2] = g;
      out[i + 3] = 255;
    }
    return out;
  });
  return encodeBgra(grey, width, height, quality: 92);
}

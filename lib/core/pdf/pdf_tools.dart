import 'dart:io';
import 'dart:isolate';
import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' show Rect, Size;

import 'package:crypto/crypto.dart' show sha1;
import 'package:flutter/services.dart' show rootBundle;
import 'package:image/image.dart' as img;
import 'package:path/path.dart' as p;
import 'package:pdfrx/pdfrx.dart';
import 'package:uuid/uuid.dart';

import '../errors/pdf_nova_failure.dart';
import '../ocr/ocr_service.dart';
import '../ocr/searchable_pdf.dart';
import '../scanner/scan_processing.dart' show shrinkAverage;
import 'pdf_ops.dart';
import 'pdfium_edit.dart';
import 'sf_ops.dart';
import 'table_extract.dart';
import 'image_pdf.dart' show decodeImageChecked;

// ---------------------------------------------------------------------------------------------------------------
// Insert pages

/// What to insert: blank pages the size of their neighbour, or pages of another PDF.
sealed class InsertItem {
  const InsertItem();
}

class InsertBlank extends InsertItem {
  const InsertBlank(this.count, {this.style = BlankStyle.plain});
  final int count;
  final BlankStyle style;
}

class InsertPdf extends InsertItem {
  const InsertPdf(this.path, {this.password, this.pages});
  final String path;
  final String? password;
  final List<int>? pages; // 1-based; null = all
}

/// A copy of [path] with [items] inserted after page [after] (0 = before the first page). Originals are only read.
Future<Uint8List> insertPages(String path, int after, List<InsertItem> items, {String? password}) async {
  final target = await openForProcessing(path, password: password);
  final sources = <PdfDocument>[target];
  try {
    final at = after.clamp(0, target.pages.length);
    final inserted = <AssembledPage>[];
    for (final item in items) {
      switch (item) {
        case InsertBlank(:final count, :final style):
          if (count <= 0) continue;
          final like = target.pages[(at - 1).clamp(0, target.pages.length - 1)];
          sources.add(await PdfDocument.openData(await blankPdf(like.width, like.height, count, style: style), sourceName: 'blank'));
          inserted.addAll([for (var k = 0; k < count; k++) (source: sources.length - 1, page: k, turns: 0)]);
        case InsertPdf(:final path, :final password, :final pages):
          final src = await openForProcessing(path, password: password);
          sources.add(src);
          inserted.addAll([
            for (final n in pages ?? [for (var k = 1; k <= src.pages.length; k++) k]) (source: sources.length - 1, page: n - 1, turns: 0),
          ]);
      }
    }
    final own = [for (var k = 0; k < target.pages.length; k++) (source: 0, page: k, turns: 0)];
    return await assemblePdf(sources, [...own.take(at), ...inserted, ...own.skip(at)]);
  } finally {
    for (final s in sources) {
      await s.dispose();
    }
  }
}

// ---------------------------------------------------------------------------------------------------------------
// Table of contents

/// Likely headings, from the text itself (no AI): text runs clearly larger than the document's body size — or
/// bold runs that start like "1.", "2.3" or "Chapter" — of a sensible length. [level] 0 for the largest sizes.
/// Returns at most 200 entries in reading order (page 0-based); empty for scans without a text layer.
Future<List<({String title, int page, int level})>> detectHeadings(String path, {String? password}) async {
  // In batches of 8 pages: one read holds pdfrx's single PDFium worker, so a whole-document scan made every page
  // render / text request of the viewer wait for it (150 pages: a page turn waited ~850 ms, now ~50 ms). The file is
  // opened once for all batches (round 8 #68: it was reopened per batch, 11 opens: scan 1.7 s -> 1.0 s on the host).
  final doc = await openForProcessing(path, password: password);
  final runs = <({int page, String text, double size, bool bold, double top})>[];
  try {
    final count = doc.pages.length;
    for (var start = 0; start < count && runs.length < 20000; start += 8) {
      runs.addAll(await pdfiumReadOpen(doc, _headingRunsOf(start, math.min(count, start + 8), 20000 - runs.length)));
    }
  } finally {
    await doc.dispose();
  }
  return Isolate.run(() => headingsFromRuns(runs));
}

/// Top level, so the closure sent to the PDFium worker captures only the page range.
List<({int page, String text, double size, bool bold, double top})> Function(PdfiumEditor e) _headingRunsOf(int from, int to, int budget) => (e) {
  final out = <({int page, String text, double size, bool bold, double top})>[];
  for (var i = from; i < to && out.length < budget; i++) {
    e.withPage(i, (p) {
      for (final o in p.textObjects()) {
        final t = o.text.trim();
        if (t.isNotEmpty) out.add((page: i, text: t, size: o.effectiveSize, bold: o.traits.bold, top: p.rectToView(o.bounds).top));
      }
    });
  }
  return out;
};

/// Pure part of [detectHeadings] (unit tested).
List<({String title, int page, int level})> headingsFromRuns(List<({int page, String text, double size, bool bold, double top})> runs) {
  if (runs.isEmpty) return const [];
  // Body size = the size carrying the most characters.
  final weight = <int, int>{};
  for (final r in runs) {
    weight[(r.size * 2).round()] = (weight[(r.size * 2).round()] ?? 0) + r.text.length;
  }
  final body = (weight.entries.reduce((a, b) => a.value >= b.value ? a : b).key) / 2;
  final numbered = RegExp(r'^(\d+(\.\d+)*\.?\s+\S|chapter\s|chapitre\s|section\s|الفصل\s|capítulo\s|kapitel\s|capitolo\s)', caseSensitive: false);
  final out = <({String title, int page, int level})>[];
  final seen = <String>{};
  // Reading order; runs on one line with the same size and weight (a title written word by word) become one line.
  final indexed = [...runs.indexed]
    ..sort((a, b) {
      if (a.$2.page != b.$2.page) return a.$2.page - b.$2.page;
      final dt = a.$2.top - b.$2.top;
      return dt.abs() > (a.$2.size < b.$2.size ? a.$2.size : b.$2.size) * .5 ? dt.sign.toInt() : a.$1 - b.$1;
    });
  final ordered = <({int page, String text, double size, bool bold, double top})>[];
  for (final (_, r) in indexed) {
    final last = ordered.isEmpty ? null : ordered.last;
    if (last != null && last.page == r.page && (last.top - r.top).abs() <= r.size * .5 && (last.size - r.size).abs() < .6 && last.bold == r.bold) {
      ordered[ordered.length - 1] = (page: last.page, text: '${last.text} ${r.text}', size: last.size, bold: last.bold, top: last.top);
    } else {
      ordered.add(r);
    }
  }
  for (final r in ordered) {
    final t = r.text.replaceAll(RegExp(r'\s+'), ' ');
    if (t.length < 3 || t.length > 90 || !RegExp(r'\p{L}', unicode: true).hasMatch(t)) continue;
    final big = r.size >= body * 1.18;
    if (!big && !(r.bold && numbered.hasMatch(t))) continue;
    if (!seen.add('${r.page}:$t')) continue;
    out.add((title: t, page: r.page, level: r.size >= body * 1.5 ? 0 : 1));
    if (out.length >= 200) break;
  }
  // No top-level entry at all → promote everything one level.
  if (out.isNotEmpty && out.every((h) => h.level > 0)) return [for (final h in out) (title: h.title, page: h.page, level: 0)];
  return out;
}

// ---------------------------------------------------------------------------------------------------------------
// Blank pages

/// Pages (0-based) that are blank: no text, a light page, and almost no ink. Rendered small (40 DPI); a pixel is
/// ink when it is clearly darker than the paper, so scanner noise, specks and faint show-through don't count.
Future<List<int>> findBlankPages(String path, {String? password, PageProgress? onProgress}) async => [
  for (final st in await pageInkStats(path, password: password, onProgress: onProgress))
    if (BlankSensitivity.smart.isBlank(st)) st.page,
];

/// How much of a page is "ink" (darker than its paper; 1 = a dark or coloured page) and how many text characters
/// it has. Rendered at 40 DPI; the text layer comes from the PDF itself.
typedef PageInk = ({int page, double ink, int textChars});

/// Remove Blank Pages' three detection levels.
enum BlankSensitivity {
  /// Only pages with no ink at all and no text.
  strict(.0002, 0),

  /// The default: scanner dust, staple holes and faint bleed-through still count as blank.
  smart(.0015, 2),

  /// Also pages with a lone header/footer line or page number.
  aggressive(.006, 40);

  const BlankSensitivity(this.maxInk, this.maxText);
  final double maxInk;
  final int maxText;

  bool isBlank(PageInk p) => p.ink < maxInk && p.textChars <= maxText;
}

Future<List<PageInk>> pageInkStats(String path, {String? password, PageProgress? onProgress}) async {
  final doc = await openForProcessing(path, password: password);
  try {
    final out = <PageInk>[];
    for (final (i, page) in doc.pages.indexed) {
      onProgress?.call(i, doc.pages.length);
      final chars = (await pageText(page)).trim().length;
      final r = await renderPageBgra(page, 40);
      out.add((page: i, ink: await _inkInIsolate(r.bgra, r.width, r.height), textChars: chars));
    }
    onProgress?.call(doc.pages.length, doc.pages.length);
    return out;
  } finally {
    await doc.dispose();
  }
}

// Isolate entry points are top-level on purpose: a closure written inside a function that holds an open
// PdfDocument would capture it, and it can't be sent to an isolate.
Future<double> _inkInIsolate(Uint8List bgra, int w, int h) => Isolate.run(() => inkFraction(bgra, w, h));

Future<Uint8List> _recolorInIsolate(Uint8List bgra, int w, int h, RecolorSpec spec) => Isolate.run(() => recolorBgra(bgra, w, h, spec));

/// A processed scan page that is blank ([isBlankBgra] on a 200-px copy): the back of a one-sided sheet. Judged on
/// the page in memory by the scan export (processScanUnlessBlank; the JPEG used to be decoded again for it).
bool isBlankImage(img.Image page) {
  final small = shrinkAverage(page, width: 200).convert(numChannels: 4);
  return isBlankBgra(Uint8List.fromList(small.getBytes(order: img.ChannelOrder.bgra)), small.width, small.height);
}

/// Blank-page test on a small rendering (pure; unit tested): the paper (90th percentile) must be light and fewer
/// than 0.15 % of pixels may be ink (60 levels darker than the paper).
bool isBlankBgra(Uint8List bgra, int w, int h) => inkFraction(bgra, w, h) < BlankSensitivity.smart.maxInk;

/// Share of pixels clearly darker than the paper (the 90th-percentile luminance); 1 for a dark or coloured page.
double inkFraction(Uint8List bgra, int w, int h) {
  final n = w * h;
  if (n == 0) return 0;
  final lum = Uint8List(n);
  final hist = List<int>.filled(256, 0);
  for (var i = 0; i < n; i++) {
    final v = (bgra[i * 4 + 2] * 299 + bgra[i * 4 + 1] * 587 + bgra[i * 4] * 114) ~/ 1000;
    lum[i] = v;
    hist[v]++;
  }
  var acc = 0, paper = 255;
  for (var v = 0; v < 256; v++) {
    acc += hist[v];
    if (acc >= n * .9) {
      paper = v;
      break;
    }
  }
  if (paper < 150) return 1; // a dark or coloured page is content
  var ink = 0;
  for (final v in lum) {
    if (v < paper - 60) ink++;
  }
  return ink / n;
}

// ---------------------------------------------------------------------------------------------------------------
// Grayscale / black & white

/// Every page re-drawn in gray (or black & white for the smallest files) at [dpi]; the text layer is kept
/// invisible on top, so the result stays searchable and selectable.
/// Grayscale & B&W optimizer settings (sendable to an isolate). [mode]: gray, black & white (adaptive threshold,
/// so faint text and signatures survive), or auto document (levels stretched so the paper turns white and the ink
/// dark, still in gray). [contrast] and [brightness] go from -0.5 to 0.5; [threshold] is the B&W cut (0.80 keeps
/// only strong ink, 0.96 keeps faint marks).
/// [colorBlind]: luminance weights that keep red and green apart; [dither]: 1-bit Floyd–Steinberg halftone
/// (thermal printers, fax).
enum RecolorMode { gray, bw, auto, colorBlind, dither }

/// Grayscale & B&W settings (sendable to an isolate). [bleed] 0–1 whitens light show-through from the back of the
/// sheet; [preserveStamps] keeps coloured ink (stamps, seals, signatures) dark; [invert] gives white on black.
class RecolorSpec {
  const RecolorSpec({this.mode = RecolorMode.gray, this.contrast = 0, this.brightness = 0, this.threshold = .88, this.bleed = 0, this.preserveStamps = false, this.invert = false});
  final RecolorMode mode;
  final double contrast, brightness, threshold, bleed;
  final bool preserveStamps, invert;

  RecolorSpec copyWith({RecolorMode? mode, double? contrast, double? brightness, double? threshold, double? bleed, bool? preserveStamps, bool? invert}) => RecolorSpec(
    mode: mode ?? this.mode,
    contrast: contrast ?? this.contrast,
    brightness: brightness ?? this.brightness,
    threshold: threshold ?? this.threshold,
    bleed: bleed ?? this.bleed,
    preserveStamps: preserveStamps ?? this.preserveStamps,
    invert: invert ?? this.invert,
  );
}

const defaultRecolor = RecolorSpec();

/// Page [index] of [path] recoloured at preview resolution: the JPEG and the ink coverage of the result (0–1).
Future<({Uint8List jpeg, double ink})> recolorPreview(String path, int index, RecolorSpec spec, {String? password, double dpi = 60}) async {
  final doc = await openForProcessing(path, password: password);
  try {
    final r = await renderPageBgra(doc.pages[index.clamp(0, doc.pages.length - 1)], dpi);
    return await Isolate.run(() => recolorBgraStats(r.bgra, r.width, r.height, spec));
  } finally {
    await doc.dispose();
  }
}

/// [pages] (0-based): only these are converted, the others are kept as they are (null = every page).
Future<Uint8List> recolorPdf(
  String path, {
  bool blackAndWhite = false,
  RecolorSpec? spec,
  Set<int>? pages,
  required Directory workDir,
  String? password,
  int dpi = 200,
  PageProgress? onProgress,
}) async {
  final settings = spec ?? (blackAndWhite ? const RecolorSpec(mode: RecolorMode.bw) : defaultRecolor);
  final doc = await openForProcessing(path, password: password);
  final layers = <PageOcr>[];
  Uint8List images;
  final List<int> chosen;
  final int total;
  try {
    total = doc.pages.length;
    chosen = [
      for (var i = 0; i < total; i++)
        if (pages == null || pages.contains(i)) i,
    ];
    if (chosen.isEmpty) throw const PdfNovaFailure(FailureKind.processingFailed, detail: 'no pages');
    images = await jpegPagesToPdf(chosen.length, (k) async {
      onProgress?.call(k, chosen.length);
      final page = doc.pages[chosen[k]];
      final r = await renderPageBgra(page, dpi.toDouble());
      final jpeg = await _recolorInIsolate(r.bgra, r.width, r.height, settings);
      final words = await _pageWords(page);
      if (words.isNotEmpty) layers.add(_layerOf(k, words));
      return (jpeg: jpeg, widthPt: page.width, heightPt: page.height);
    });
  } finally {
    await doc.dispose();
  }
  var out = images;
  if (layers.isNotEmpty) {
    // Put the words back as an invisible layer (the same one searchable-PDF export uses).
    final tmp = File(p.join(workDir.path, 'recolor_${const Uuid().v4()}.pdf'));
    await tmp.writeAsBytes(images);
    try {
      out = await applyTextLayer(tmp.path, layers);
    } finally {
      await tmp.delete();
    }
  }
  if (chosen.length == total) return out;
  // Some pages only: the converted ones replace their originals, the rest stay untouched (vector, colour).
  final tmp = File(p.join(workDir.path, 'recolor_part_${const Uuid().v4()}.pdf'));
  await tmp.writeAsBytes(out);
  try {
    return await reorganizePdf(
      path,
      [for (var i = 0; i < total; i++) chosen.contains(i) ? PageSpec(chosen.indexOf(i) + 1, source: 1) : PageSpec(i + 1)],
      password: password,
      extra: [(path: tmp.path, password: null)],
    );
  } finally {
    await tmp.delete();
  }
}

/// One page recoloured per [spec], as a JPEG (pure; unit tested).
Uint8List recolorBgra(Uint8List bgra, int w, int h, RecolorSpec spec) => recolorBgraStats(bgra, w, h, spec).jpeg;

/// [recolorBgra] plus the share of the page covered by ink (mean darkness, 0–1).
({Uint8List jpeg, double ink}) recolorBgraStats(Uint8List bgra, int w, int h, RecolorSpec spec) {
  final g = img.Image(width: w, height: h, numChannels: 1);
  final bytes = g.getBytes(order: img.ChannelOrder.red);
  final n = w * h;
  // Luminance (per mille weights); colour-blind: red and green stay apart instead of collapsing to one gray.
  final (wr, wg, wb) = spec.mode == RecolorMode.colorBlind ? (500, 200, 300) : (299, 587, 114);
  for (var i = 0; i < n; i++) {
    final b = bgra[i * 4], gr = bgra[i * 4 + 1], r = bgra[i * 4 + 2];
    var v = (r * wr + gr * wg + b * wb) ~/ 1000;
    if (spec.preserveStamps) {
      // Saturated ink (red / blue stamps, seals, coloured signatures) is darkened so it doesn't wash out.
      final hi = math.max(r, math.max(gr, b)), lo = math.min(r, math.min(gr, b));
      if (hi - lo > 60) v = v * 55 ~/ 100;
    }
    bytes[i] = v;
  }
  if (spec.mode == RecolorMode.auto && n > 0) {
    // Levels: the 1st percentile becomes black, the paper (90th percentile) white.
    final hist = List<int>.filled(256, 0);
    for (var i = 0; i < n; i++) {
      hist[bytes[i]]++;
    }
    var acc = 0, lo = 0, hi = 255;
    for (var v = 0; v < 256; v++) {
      acc += hist[v];
      if (acc <= n * .01) lo = v;
      if (acc >= n * .9) {
        hi = v;
        break;
      }
    }
    if (hi - lo > 16) {
      for (var i = 0; i < n; i++) {
        bytes[i] = ((bytes[i] - lo) * 255 / (hi - lo)).round().clamp(0, 255);
      }
    }
  }
  if (spec.contrast != 0 || spec.brightness != 0) {
    final k = 1 + spec.contrast * 2, b = spec.brightness * 255;
    for (var i = 0; i < n; i++) {
      bytes[i] = ((bytes[i] - 128) * k + 128 + b).round().clamp(0, 255);
    }
  }
  if (spec.bleed > 0) {
    // Show-through removal: everything lighter than the cut becomes paper white (cut 255 → 175 as bleed 0 → 1).
    final cut = 255 - spec.bleed * 80;
    for (var i = 0; i < n; i++) {
      if (bytes[i] >= cut) bytes[i] = 255;
    }
  }
  if (spec.mode == RecolorMode.dither) {
    // Floyd–Steinberg error diffusion to pure black / white.
    final err = Int16List(n);
    for (var y = 0; y < h; y++) {
      for (var x = 0; x < w; x++) {
        final i = y * w + x;
        final old = (bytes[i] + err[i]).clamp(0, 255);
        final nv = old < 128 ? 0 : 255;
        bytes[i] = nv;
        final e = old - nv;
        if (x + 1 < w) err[i + 1] += e * 7 ~/ 16;
        if (y + 1 < h) {
          if (x > 0) err[i + w - 1] += e * 3 ~/ 16;
          err[i + w] += e * 5 ~/ 16;
          if (x + 1 < w) err[i + w + 1] += e ~/ 16;
        }
      }
    }
  }
  final bw = spec.mode == RecolorMode.bw;
  if (bw) {
    // Mean-based adaptive threshold (window ≈ 1/24 of the width): faint text survives, backgrounds go white.
    final integral = Uint32List((w + 1) * (h + 1));
    for (var y = 0; y < h; y++) {
      var row = 0;
      for (var x = 0; x < w; x++) {
        row += bytes[y * w + x];
        integral[(y + 1) * (w + 1) + x + 1] = integral[y * (w + 1) + x + 1] + row;
      }
    }
    final r = math.max(4, w ~/ 48);
    final out = Uint8List(n);
    for (var y = 0; y < h; y++) {
      final y0 = math.max(0, y - r), y1 = math.min(h - 1, y + r);
      for (var x = 0; x < w; x++) {
        final x0 = math.max(0, x - r), x1 = math.min(w - 1, x + r);
        final count = (x1 - x0 + 1) * (y1 - y0 + 1);
        final sum = integral[(y1 + 1) * (w + 1) + x1 + 1] - integral[y0 * (w + 1) + x1 + 1] - integral[(y1 + 1) * (w + 1) + x0] + integral[y0 * (w + 1) + x0];
        out[y * w + x] = bytes[y * w + x] * count < sum * spec.threshold && bytes[y * w + x] < 200 ? 0 : 255;
      }
    }
    bytes.setAll(0, out);
  }
  if (spec.invert) {
    for (var i = 0; i < n; i++) {
      bytes[i] = 255 - bytes[i];
    }
  }
  var dark = 0;
  for (var i = 0; i < n; i++) {
    dark += 255 - bytes[i];
  }
  // An ordinary RGB JPEG with equal channels (a one-channel JPEG from the image package isn't embedded reliably
  // by the PDF writer); the colour channels compress to almost nothing.
  final crisp = bw || spec.mode == RecolorMode.dither;
  return (jpeg: img.encodeJpg(g.convert(numChannels: 3), quality: crisp ? 90 : 82), ink: n == 0 ? 0.0 : dark / (n * 255));
}

Future<List<PositionedWord>> _pageWords(PdfPage page) async {
  final text = await page.loadStructuredText();
  final size = Size(page.width, page.height);
  return wordsFromChars(text.fullText, [for (final r in text.charRects) r.isEmpty ? Rect.zero : r.toRect(page: page, scaledPageSize: size)]);
}

/// Words (view points) as a text layer for [applyTextLayer].
PageOcr _layerOf(int page, List<PositionedWord> words) => PageOcr(
  page,
  OcrPage(
    [
      for (final w in words) OcrLine(w.text, w.box, [OcrWord(w.text, w.box)], rtl: isArabicText(w.text)),
    ],
    engine: 'text',
    language: '',
  ),
  1,
);

// ---------------------------------------------------------------------------------------------------------------
// Resize pages

enum PaperFormat {
  a4(595.28, 841.89),
  letter(612, 792),
  legal(612, 1008),
  a5(419.53, 595.28),
  a3(841.89, 1190.55),
  b5(515.91, 728.5),
  tabloid(792, 1224),
  executive(522, 756),
  halfLetter(396, 612),
  archA(648, 864),
  archB(864, 1296),
  archC(1296, 1728),
  archD(1728, 2592);

  const PaperFormat(this.width, this.height);
  final double width, height;
}

/// Every page becomes [format] — or [custom] (width, height in points), or keeps its own size when both are null —
/// with the content fitted inside [marginPt] and centred ([scale] 0), stretched to fill (1) or kept at 100 % (2).
/// [orientation]: 0 follows each page, 1 portrait, 2 landscape.
/// [zoom] multiplies the scale (0.5–2); [anchor] (x, y from 0 = left / top to 1) places the content in the free
/// space; [mirror] flips the horizontal anchor on even pages (binding gutter); [pages] (0-based) limits the pages
/// that change (null = all).
Future<Uint8List> resizePages(
  String path,
  PaperFormat? format, {
  (double, double)? custom,
  double marginPt = 0,
  int orientation = 0,
  int scale = 0,
  double zoom = 1,
  (double, double) anchor = (.5, .5),
  bool mirror = false,
  Set<int>? pages,
  String? password,
}) {
  final size = format == null ? custom : (format.width, format.height);
  final m = marginPt, o = orientation, sc = scale;
  return pdfiumEdit(path, (e) {
    for (var i = 0; i < e.pageCount; i++) {
      if (pages != null && !pages.contains(i)) continue;
      e.withPage(i, (page) {
        final (w, h) = size ?? (page.rotation.isOdd ? (page.height, page.width) : (page.width, page.height));
        page.fitInto(w, h, m, orientation: o, scale: sc, zoom: zoom, ax: mirror && i.isOdd ? 1 - anchor.$1 : anchor.$1, ay: anchor.$2);
      });
    }
  }, password: password);
}

// ---------------------------------------------------------------------------------------------------------------
// Extract images

/// Every picture in the PDF at its own resolution: PNG when it has transparency, else JPEG. Identical pictures
/// (a logo on every page) are returned once.
/// Each picture is encoded on the PDFium worker as soon as it is read and its raw pixels dropped: only the compressed
/// files are kept (raw BGRA of every picture at once — ~35 MB each for a 300 dpi scan page — ran a 100-page scan out of
/// memory). Duplicates are found by a hash of the whole encoded file, not a sample of the pixels.
Future<List<({Uint8List bytes, bool png, int page, int w, int h})>> extractImages(String path, {String? password}) =>
    pdfiumRead(path, (e) {
      final seen = <String>{};
      final out = <({Uint8List bytes, bool png, int page, int w, int h})>[];
      for (var i = 0; i < e.pageCount; i++) {
        for (final im in e.withPage(i, (page) => page.images())) {
          final enc = _encodeExtracted(im.bgra, im.w, im.h);
          if (!seen.add(sha1.convert(enc.bytes).toString())) continue;
          out.add((bytes: enc.bytes, png: enc.png, page: i, w: im.w, h: im.h));
        }
      }
      return out;
    }, password: password);

/// PNG when [bgra] has transparency, else JPEG.
({Uint8List bytes, bool png}) _encodeExtracted(Uint8List bgra, int w, int h) {
  var alpha = false;
  for (var i = 3; i < bgra.length; i += 4) {
    if (bgra[i] < 255) {
      alpha = true;
      break;
    }
  }
  final im = img.Image.fromBytes(width: w, height: h, bytes: bgra.buffer, numChannels: 4, order: img.ChannelOrder.bgra);
  return (bytes: alpha ? img.encodePng(im) : img.encodeJpg(im, quality: 92), png: alpha);
}

/// Repair fallback: every page that PDFium can still render is redrawn as an image into a brand-new PDF (text is
/// no longer selectable). Pages that fail to render are skipped and counted; nothing renders → [FailureKind.corruptPdf].
Future<({Uint8List pdf, int skipped})> rasterRebuild(String path, {String? password, double dpi = 150, PageProgress? onProgress}) async {
  final src = await openForProcessing(path, password: password);
  final pages = <({Uint8List jpeg, double widthPt, double heightPt})>[];
  var skipped = 0;
  try {
    for (final (i, page) in src.pages.indexed) {
      try {
        final r = await renderPageBgra(page, dpi);
        pages.add((jpeg: await encodeBgra(r.bgra, r.width, r.height, quality: 88), widthPt: page.width, heightPt: page.height));
      } catch (_) {
        skipped++;
      }
      onProgress?.call(i + 1, src.pages.length);
    }
  } finally {
    await src.dispose();
  }
  if (pages.isEmpty) throw const PdfNovaFailure(FailureKind.corruptPdf, detail: 'no page renders');
  return (pdf: await jpegPagesToPdf(pages.length, (i) async => pages[i]), skipped: skipped);
}

/// How many embedded JPEG photos carry EXIF data (camera, GPS, capture time).
Future<int> countExifImages(String path, {String? password}) => pdfiumRead(path, (e) {
  var n = 0;
  for (var i = 0; i < e.pageCount; i++) {
    n += e.withPage(i, (page) => page.exifImages());
  }
  return n;
}, password: password);

/// A copy where every embedded photo with EXIF data is re-embedded without it.
Future<Uint8List> stripExifImages(String path, {String? password}) => pdfiumEdit(path, (e) {
  for (var i = 0; i < e.pageCount; i++) {
    e.withPage(i, (page) => page.exifImages(strip: true));
  }
}, password: password);

/// [bytes] (PNG or JPEG) as PNG, or as JPEG on white (transparent areas would turn black otherwise).
Future<Uint8List> reencodeImage(Uint8List bytes, {required bool png}) => Isolate.run(() {
  final im = decodeImageChecked(bytes);
  if (im == null) throw const PdfNovaFailure(FailureKind.processingFailed, detail: 'image decode');
  if (png) return img.encodePng(im);
  final flat = img.Image(width: im.width, height: im.height)..clear(img.ColorRgb8(255, 255, 255));
  img.compositeImage(flat, im);
  return img.encodeJpg(flat, quality: 92);
});

// ---------------------------------------------------------------------------------------------------------------
// Letterhead / background

/// Puts a letterhead *behind* the content: the first page of [letterheadPdf], or a picture ([imageBytes], PNG/JPEG),
/// on every page or only the first.
Future<Uint8List> addLetterhead(String path, {Uint8List? letterheadPdf, String? letterheadPassword, Uint8List? imageBytes, bool firstPageOnly = false, String? password}) async {
  ({Uint8List bgra, int w, int h})? picture;
  if (imageBytes != null) {
    picture = await Isolate.run(() {
      final im = decodeImageChecked(imageBytes);
      if (im == null) throw const PdfNovaFailure(FailureKind.unsupportedFile);
      final rgba = im.convert(numChannels: 4, format: img.Format.uint8);
      return (bgra: Uint8List.fromList(rgba.getBytes(order: img.ChannelOrder.bgra)), w: rgba.width, h: rgba.height);
    });
  }
  final pdf = letterheadPdf, pw0 = letterheadPassword, pic = picture, first = firstPageOnly;
  return pdfiumEdit(path, (e) {
    final template = pdf == null ? null : e.pageTemplate(pdf, password: pw0);
    if (pdf != null && template == null) throw const PdfNovaFailure(FailureKind.corruptPdf, detail: 'letterhead');
    for (var i = 0; i < (first ? 1 : e.pageCount); i++) {
      e.withPage(i, (page) => template != null ? page.insertTemplateBehind(template) : page.insertImageBehind(pic!.bgra, pic.w, pic.h));
    }
  }, password: password);
}

// ---------------------------------------------------------------------------------------------------------------
// Find and replace

/// Where [find] occurs: in the page text (what a reader sees) and inside single text runs (what can be rewritten).
/// A match split across runs (styling or spacing changes mid-word) is found but can't be replaced safely.
/// Letters that make up a word (Latin with accents, Greek, Cyrillic, Arabic): "whole word" means no such letter
/// right before or after the match.
const _wordChar = r'[\w\u00C0-\u024F\u0370-\u03FF\u0400-\u04FF\u0600-\u06FF]';

/// The search pattern shared by Find & Replace's count, highlights and replacement.
/// [regex]: [find] is a regular expression (Find & Replace → Regex pattern); throws FormatException when invalid.
RegExp findPattern(String find, {bool matchCase = true, bool wholeWord = false, bool regex = false}) {
  final e = regex ? find : RegExp.escape(find);
  return RegExp(wholeWord ? '(?<!$_wordChar)$e(?!$_wordChar)' : e, caseSensitive: matchCase);
}

/// How a replacement is capitalised: as typed, like the text it replaces, all caps or Title Case.
enum ReplaceCase { asTyped, matchOriginal, upper, title }

/// [replacement] written the [mode] way for the [matched] text (pure; unit tested).
String adaptCase(String matched, String replacement, ReplaceCase mode) {
  String title(String s) => s.replaceAllMapped(RegExp(r'(^|\s)(\S)'), (m) => '${m[1]}${m[2]!.toUpperCase()}');
  switch (mode) {
    case ReplaceCase.asTyped:
      return replacement;
    case ReplaceCase.upper:
      return replacement.toUpperCase();
    case ReplaceCase.title:
      return title(replacement.toLowerCase());
    case ReplaceCase.matchOriginal:
      final hasLetters = matched.toUpperCase() != matched.toLowerCase();
      if (!hasLetters) return replacement;
      if (matched == matched.toUpperCase() && matched.length > 1) return replacement.toUpperCase();
      if (matched == matched.toLowerCase()) return replacement.toLowerCase();
      if (matched[0] == matched[0].toUpperCase() && replacement.isNotEmpty) return replacement[0].toUpperCase() + replacement.substring(1);
      return replacement;
  }
}

Future<({int found, int replaceable, List<int> pages})> findMatches(String path, String find, {bool matchCase = true, bool wholeWord = false, bool regex = false, String? password}) async {
  if (find.isEmpty) return (found: 0, replaceable: 0, pages: const <int>[]);
  final re = findPattern(find, matchCase: matchCase, wholeWord: wholeWord, regex: regex);
  final doc = await openForProcessing(path, password: password);
  var found = 0;
  final pages = <int>[];
  try {
    for (final (i, page) in doc.pages.indexed) {
      final n = re.allMatches(await pageText(page)).length;
      found += n;
      if (n > 0) pages.add(i);
    }
  } finally {
    await doc.dispose();
  }
  final pattern = re.pattern, cs = matchCase;
  final replaceable = await pdfiumRead(path, (e) {
    final r = RegExp(pattern, caseSensitive: cs);
    var count = 0;
    for (var i = 0; i < e.pageCount; i++) {
      count += e.withPage(i, (page) => page.textObjects().fold(0, (s, o) => s + r.allMatches(o.text).length));
    }
    return count;
  }, password: password);
  return (found: found, replaceable: replaceable, pages: pages);
}

/// Replaces [find] with [replace] in every text run that contains it, keeping each run's font, size and colour
/// (the editor's text replacement, including its font fallback). [pages] (0-based) limits it to those pages;
/// [only] replaces just the match shown at that place (view points of that page): the run under it, and within the
/// run the occurrence nearest to it horizontally.
Future<Uint8List> replaceText(
  String path,
  String find,
  String replace, {
  bool matchCase = true,
  bool wholeWord = false,
  bool regex = false,
  ReplaceCase caseMode = ReplaceCase.asTyped,
  Set<int>? pages,
  ({int page, Rect rect})? only,
  String? password,
}) async => (await replaceTextCounted(path, find, replace, matchCase: matchCase, wholeWord: wholeWord, regex: regex, caseMode: caseMode, pages: pages, only: only, password: password)).pdf;

/// [replaceText] plus the number of replacements actually made (a match split across two text runs is not replaced).
Future<({Uint8List pdf, int count})> replaceTextCounted(
  String path,
  String find,
  String replace, {
  bool matchCase = true,
  bool wholeWord = false,
  bool regex = false,
  ReplaceCase caseMode = ReplaceCase.asTyped,
  Set<int>? pages,
  ({int page, Rect rect})? only,
  String? password,
}) async {
  final pattern = findPattern(find, matchCase: matchCase, wholeWord: wholeWord, regex: regex).pattern, cs = matchCase, with0 = replace, mode = caseMode, onPages = pages, target = only;
  // Fallback fonts for runs whose own (subset) font lacks the new characters, as in the editor.
  final latin = (await rootBundle.load('assets/fonts/Inter-Regular.ttf')).buffer.asUint8List();
  final latinBold = (await rootBundle.load('assets/fonts/Inter-Bold.ttf')).buffer.asUint8List();
  final arabic = (await rootBundle.load('assets/fonts/NotoNaskhArabic-Regular.ttf')).buffer.asUint8List();
  final r0 = await pdfiumEditResult<int>(path, (e) {
    var n = 0;
    e
      ..latinFontBytes = latin
      ..latinBoldFontBytes = latinBold
      ..arabicFontBytes = arabic;
    final r = RegExp(pattern, caseSensitive: cs);
    for (var i = 0; i < e.pageCount; i++) {
      if (onPages != null && !onPages.contains(i)) continue;
      if (target != null && target.page != i) continue;
      e.withPage(i, (page) {
        // A run whose font can't draw the new text is re-created (appended) in a fallback font; the old one is
        // removed afterwards, highest index first, so the indices stay valid (as in the editor).
        final old = <int>[];
        final objs = page.textObjects();
        var done = false;
        for (final o in objs) {
          if (done || !r.hasMatch(o.text)) continue;
          final String text;
          if (target != null) {
            final view = page.rectToView(o.bounds);
            if (!view.inflate(2).overlaps(target.rect)) continue;
            final fx = view.width <= 0 ? 0.0 : ((target.rect.center.dx - view.left) / view.width).clamp(0.0, 1.0);
            final ms = r.allMatches(o.text).toList();
            final m = ms.reduce((a, b) => ((a.start + a.end) / 2 / o.text.length - fx).abs() <= ((b.start + b.end) / 2 / o.text.length - fx).abs() ? a : b);
            text = o.text.replaceRange(m.start, m.end, adaptCase(m[0]!, with0, mode));
            done = true;
          } else {
            text = o.text.replaceAllMapped(r, (m) => adaptCase(m[0]!, with0, mode));
          }
          // Counted only once written (audit 2026-11-21: a run replaced by nothing, or by text no face can write, was
          // reported as replaced, with a credit taken, while the file stayed as it was). Nothing left = the run goes.
          final matches = target != null ? 1 : r.allMatches(o.text).length;
          if (text.trim().isEmpty) {
            old.add(o.index);
            n += matches;
            continue;
          }
          final was = page.objectBounds(o.index);
          final edit = page.editText(o.index, text);
          if (!edit.ok) continue;
          n += matches;
          final appended = edit.appended;
          if (appended) old.add(o.index);
          if (!_rtl.hasMatch(text)) {
            final now = page.objectBounds(appended ? page.objectCount - 1 : o.index);
            _closeUp(page, objs, was, now.right - was.right, o.effectiveSize, {o.index, ...old});
          }
        }
        for (final index in old.reversed) {
          page.removeObject(index);
        }
      });
    }
    return n;
  }, password: password);
  return (pdf: r0.pdf, count: r0.result);
}

final _rtl = RegExp(r'[֐-ࣿיִ-﷿ﹰ-﻿]');

/// Text is placed at fixed positions, so a shorter or longer word would leave a gap or overlap the rest of the line:
/// the runs that follow the rewritten one on the same line move by its change in width ("Quarterly Report" →
/// "Annual Report"). It stops at a gap wider than a few spaces, so the next table column stays where it is.
// ponytail: assumes unrotated left-to-right lines; rotated text only gets the replacement, no close-up.
void _closeUp(PdfiumPage page, List<PdfTextObject> objs, Rect was, double dx, double size, Set<int> skip) {
  if (dx.abs() < .5) return;
  final line = [
    for (final o in objs)
      if (!skip.contains(o.index)) (o.index, page.objectBounds(o.index)),
  ].where((x) => (x.$2.center.dy - was.center.dy).abs() < was.height.abs() / 2 && x.$2.left >= was.right - 1).toList()..sort((a, b) => a.$2.left.compareTo(b.$2.left));
  var edge = was.right;
  for (final (index, b) in line) {
    if (b.left - edge > size * 1.5) break;
    page.moveObject(index, dx, 0);
    edge = b.right;
  }
}

// ---------------------------------------------------------------------------------------------------------------
// PDF/A archive copy

/// PDF/A-2b copy of [path] (see [buildPdfA]): each page rendered at [dpi] with its words invisibly on top.
Future<Uint8List> archiveCopy(String path, {String? password, String title = '', int dpi = 200, PageProgress? onProgress}) async {
  final doc = await openForProcessing(path, password: password);
  final pages = <ArchivePage>[];
  try {
    for (final (i, page) in doc.pages.indexed) {
      onProgress?.call(i, doc.pages.length);
      final r = await renderPageBgra(page, dpi.toDouble());
      final jpeg = await encodeBgra(r.bgra, r.width, r.height, quality: 88);
      final words = await _pageWords(page);
      pages.add(ArchivePage(page.width, page.height, jpeg, [for (final w in words) (text: w.text, box: w.box)]));
    }
  } finally {
    await doc.dispose();
  }
  return buildPdfA(pages, await Fonts.load(), title: title);
}

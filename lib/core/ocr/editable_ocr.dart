import 'dart:io';
import 'dart:isolate';
import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' show Offset, Rect;

import 'package:path/path.dart' as p;
import 'package:uuid/uuid.dart';

import '../errors/pdf_nova_failure.dart';
import '../pdf/pdf_ops.dart';
import '../pdf/pdfium_edit.dart';
import '../pdf/scan_patch.dart' show markNested, warpPixels;
import 'ocr_service.dart';
import 'searchable_pdf.dart' show ocrDpi;

/// Editable OCR (Edit PDF → Edit Text → "Make text editable with OCR"): a scanned page's text recognised into
/// [RecognizedLine]s the editor shows like existing text. Unlike the Searchable PDF tool (an invisible text layer added
/// to every recognised page), nothing is written until a line is edited and saved; then only that line's letters are
/// taken out of the scan and its new words drawn in the scan's own style (see [PdfiumPage.applyRecognized]).

/// The recognised lines of one page, and what read them.
class RecognizedPage {
  const RecognizedPage(this.pageIndex, this.lines, {required this.language, required this.engine});
  final int pageIndex; // 0-based
  final List<RecognizedLine> lines;
  final String language; // as the engine reported it (en, fr, … | ar)
  final String engine;
}

/// Recognition results for this app session, per document page, image DPI and language, so Edit Text never reads the
/// same page twice (reopening the document, switching pages, or running OCR again on a wider scope).
class EditableOcrCache {
  // ponytail: unbounded for the session; a page is a few KB of text and boxes.
  final _pages = <String, RecognizedPage>{};
  final _languages = <String, OcrLanguage>{};
  int hits = 0;

  static String _key(String path, int page, double dpi, OcrLanguage lang) {
    final st = File(path).statSync();
    return '$path|${st.size}|${st.modified.microsecondsSinceEpoch}|$page|$dpi|${lang.name}';
  }

  RecognizedPage? get(String path, int page, double dpi, OcrLanguage lang) => _pages[_key(path, page, dpi, lang)];

  void put(String path, double dpi, OcrLanguage lang, RecognizedPage page) {
    _pages[_key(path, page.pageIndex, dpi, lang)] = page;
    _languages[path] = lang;
  }

  /// The language last used to recognise [path] in this session (the editor's preselection), if any.
  OcrLanguage? languageOf(String path) => _languages[path];
}

/// Recognises [pages] (0-based) of the PDF at [path] for editing: each page is rendered at [dpi] (long edge ≤ 4000 px),
/// read by [service] in [language], and its lines turned into [RecognizedLine]s with their style estimated from the
/// pixels ([recognizedLines]). Pages that already carry visible text are skipped (their text is edited directly), and
/// pages in [cache] are not read again. [onProgress] gets (pages done, pages to read, page being read). Throws
/// [FailureKind.cancelled] when [isCancelled] says so between pages; nothing else changes then. [force]: read again
/// even when a reading is kept ("Run OCR again", round 18 — e.g. a layer written before sideways lines were known).
Future<Map<int, RecognizedPage>> recognizeForEdit(
  String path,
  List<int> pages, {
  required OcrService service,
  required OcrLanguage language,
  required Directory workDir,
  required EditableOcrCache cache,
  String? password,
  double dpi = ocrDpi,
  void Function(int done, int total, int page)? onProgress,
  bool Function()? isCancelled,
  bool force = false,
}) async {
  final withText = await pdfiumRead(
    path,
    password: password,
    (e) => <int>{
      for (final i in pages)
        if (e.withPage(i, (p) => p.textObjects().any((o) => o.style.renderMode != 3 && o.text.trim().isNotEmpty))) i,
    },
  );
  final todo = [
    for (final i in pages)
      if (!withText.contains(i)) i,
  ];
  final out = <int, RecognizedPage>{};
  final hash = await service.cache.docHash(path);
  final doc = await openForProcessing(path, password: password);
  try {
    for (final (n, i) in todo.indexed) {
      if (isCancelled?.call() ?? false) throw const PdfNovaFailure(FailureKind.cancelled);
      onProgress?.call(n, todo.length, i);
      final hit = force ? null : cache.get(path, i, dpi, language);
      if (hit != null) {
        cache.hits++;
        out[i] = hit;
        continue;
      }
      final page = doc.pages[i];
      final at = math.min(dpi, 4000 / math.max(page.width, page.height) * 72);
      final r = await renderPageBgra(page, at); // the style is estimated from these pixels, even for a cached reading
      final k = page.width / r.width;
      // A reading made by another tool (Searchable PDF, OCR Text, AI…) is reused, its boxes moved to this rendering.
      final cached = force ? null : service.cache.get(hash, i, language, dpi: dpi);
      final OcrPage ocr;
      if (cached != null) {
        ocr = cached.ocr.scaled(cached.pxToPt / k);
      } else {
        final file = File(p.join(workDir.path, 'ocr_edit_${const Uuid().v4()}.jpg'));
        await file.writeAsBytes(await encodeBgra(r.bgra, r.width, r.height, quality: 92));
        try {
          ocr = await service.recognize(file.path, language);
        } finally {
          if (await file.exists()) await file.delete();
        }
        service.cache.put(hash, i, language, (ocr: ocr, pxToPt: k, dpi: dpi, enhance: false));
      }
      if (isCancelled?.call() ?? false) throw const PdfNovaFailure(FailureKind.cancelled);
      final bgra = r.bgra, w = r.width, h = r.height;
      final lines = await Isolate.run(() => recognizedLines(ocr, k, bgra, w, h));
      cache.put(path, dpi, language, out[i] = RecognizedPage(i, lines, language: ocr.language, engine: ocr.engine));
    }
    onProgress?.call(todo.length, todo.length, todo.isEmpty ? -1 : todo.last);
    return out;
  } finally {
    await doc.dispose();
  }
}

/// A page read before, restored without recognition (round 18, owner: "OCR once"): from an earlier reading of this
/// same file ([OcrPageCache] keeps them on disk, by content hash, in whatever language it was read), else from the
/// invisible OCR layer the scanner, a Searchable PDF or a saved Edit Text wrote into the file ([ocrFromTextLayer],
/// filed under [fallback]). Only the style is read again, from the page's pixels ([recognizeForEdit] finds the reading
/// in the cache and does not call the engine). Null when the page was never read.
Future<RecognizedPage?> restoreRecognized(
  String path,
  int page, {
  required OcrService service,
  required EditableOcrCache cache,
  required Directory workDir,
  required OcrLanguage fallback,
  String? password,
}) async {
  final hash = await service.cache.docHash(path);
  var lang = service.cache.languageOf(hash, page);
  if (lang == null) {
    final read = await pdfiumRead(
      path,
      password: password,
      (e) => e.withPage(page, (p) => (
        words: [
          for (final o in p.textObjects())
            if (o.style.renderMode == 3) (text: o.text, box: p.rectToView(o.bounds), turns: p.turnsOfText(o.style), angle: p.angleOfText(o.style), quad: p.viewQuad(o.index)),
        ],
        w: p.viewWidth,
        h: p.viewHeight,
      )),
    );
    final layer = ocrFromTextLayer(read.words, viewW: read.w, viewH: read.h);
    if (layer == null) return null;
    lang = fallback;
    // Exact positions from the file: good at any rendering resolution.
    service.cache.put(hash, page, lang, (ocr: layer, pxToPt: 1, dpi: 1e6, enhance: false));
  }
  final r = (await recognizeForEdit(path, [page], service: service, language: lang, workDir: workDir, cache: cache, password: password))[page];
  return r == null || r.lines.isEmpty ? null : r;
}

/// The OCR a file already carries (round 18, owner: "OCR once"): the invisible text layer a Searchable PDF, the scanner
/// or a saved Edit Text writes (one object per word; view points) grouped back into lines — words about as tall, whose
/// heights overlap by half and that follow at most two heights apart — as a reading of the page in points (`pxToPt` 1). Null when the
/// page has none. Words are grouped in the frame they read left to right in: turned for sideways layers, upright along
/// their [angle] for tilted ones ([quad]: the word's corners; a tilted line's words are all written at its angle).
OcrPage? ocrFromTextLayer(List<({String text, Rect box, int turns, double angle, List<Offset>? quad})> words, {String language = 'auto', double viewW = 0, double viewH = 0}) {
  double? tilt(double a, List<Offset>? quad) => quad == null || ((a / 90).round() * 90 - a).abs() < minTilt ? null : (a * 10).round() / 10;
  final ws = [
    for (final w in words)
      if (w.text.trim().isNotEmpty && w.box.height > 0 && w.box.width > 0)
        () {
          final a = tilt(w.angle, w.quad);
          return (text: w.text, box: a == null ? turnRect(w.turns, w.box, viewW, viewH) : uprightBox(w.quad!, a), turns: w.turns % 4, angle: a, view: w.box);
        }(),
  ]..sort((a, b) => a.box.top.compareTo(b.box.top));
  if (ws.isEmpty) return null;
  final lines = <List<({String text, Rect box, int turns, double? angle, Rect view})>>[];
  for (final w in ws) {
    final line = lines.where((l) {
      if (l.first.turns != w.turns || l.first.angle != w.angle) return false;
      final u = l.map((x) => x.box).reduce((a, b) => a.expandToInclude(b));
      final overlap = math.min(u.bottom, w.box.bottom) - math.max(u.top, w.box.top);
      final gap = math.max(w.box.left - u.right, u.left - w.box.right);
      // Words of one line are about as tall: a small line printed inside a big one's box stays its own.
      final alike = math.min(u.height, w.box.height) >= .5 * math.max(u.height, w.box.height);
      return alike && overlap >= .5 * math.min(u.height, w.box.height) && gap <= 2 * math.max(u.height, w.box.height);
    }).firstOrNull;
    line == null ? lines.add([w]) : line.add(w);
  }
  final out = <OcrLine>[];
  for (final l in lines) {
    final rtl = l.any((w) => isArabicText(w.text)), q = l.first.turns, a = l.first.angle;
    l.sort((a, b) => rtl ? b.box.right.compareTo(a.box.right) : a.box.left.compareTo(b.box.left));
    Rect union(Iterable<Rect> r) => r.reduce((a, b) => a.expandToInclude(b));
    final text = l.map((w) => w.text.trim()).join(' ');
    if (a != null) {
      out.add(OcrLine(text, union(l.map((w) => w.view)), [for (final w in l) OcrWord(w.text.trim(), w.view, upright: w.box)], rtl: rtl, turns: q, angle: a, upright: union(l.map((w) => w.box))));
      continue;
    }
    Rect v(Rect r) => unturnRect(q, r, viewW, viewH);
    out.add(OcrLine(text, v(union(l.map((w) => w.box))), [for (final w in l) OcrWord(w.text.trim(), v(w.box))], rtl: rtl, turns: q));
  }
  out.sort((a, b) => (a.box.top - b.box.top).abs() < math.min(a.box.height, b.box.height) * .5 ? a.box.left.compareTo(b.box.left) : a.box.top.compareTo(b.box.top));
  return OcrPage(out, engine: 'pdf-text-layer', language: language);
}

// x-height and cap height of the faces lines are written in (Adobe AFM / Noto metrics, per em).
const _xHeight = {(false, false): .523, (false, true): .532, (true, false): .450, (true, true): .461};
const _capHeight = {(false, false): .718, (false, true): .718, (true, false): .662, (true, true): .676};

/// Ink extent of an Arabic line (OCR box height) per em of Noto Naskh: the box runs from the tallest letters (alif,
/// lam) to the deepest descenders.
const arabicBoxPerEm = 1.0;

/// [ocr]'s lines as editable lines (SPEC 16), their style estimated from the page image [bgra] ([w]×[h] px, the
/// image [ocr] read; [pxToPt] converts its pixels to view points):
/// - baseline and size: the densest band of ink rows is the x-height of Latin text (the cap height of a line in
///   capitals), its bottom the baseline; the size is the one at which the face the line is written in has that
///   x-height (cap height). Arabic, which has no x-height, is sized from the box height ([arabicBoxPerEm]).
/// - weight: the median thickness of vertical strokes per em (≥ 0.12 em is bold). Latin only; Arabic lines stay regular.
/// - serif: stroke contrast. Serif text faces draw thin horizontals against thick stems (Times about 2.5 : 1), sans
///   faces are close to monoline: measured with anti-aliasing at 150–300 DPI, Times reads 1.85–2.0 : 1, Helvetica
///   1.25–1.35 : 1 (bold too), so a ratio ≥ 1.6 means serif.
/// - colour: the median of the core ink pixels in the box; paper: the median of the brightest half of a ring around
///   it (so a neighbouring line's ink does not tint it).
/// - alignment: lines are grouped into paragraphs (same size, close line pitch, overlapping); the paragraph's aligned
///   edge (left, right, centre) is each line's anchor. A paragraph is never one object: re-wrapped in a substitute
///   face, it would reflow differently from the scan, so the line stays the editable unit.
/// - order: the engine's reading order.
/// Pure (no Flutter), so it runs on a background isolate.
/// - words (round 17): each of the engine's words gets the same reading from its own pixels, so an edit can redraw only
///   the words it changes, each in its own look (a line can mix sizes and faces).
/// - italic (round 17): the slant at which the strokes stand most upright ([_inkStats]).
/// - sideways lines (round 18, [OcrLine.turns]): read in the page image turned so they read left to right; their rects
///   come back as view rects, their baseline and size stay the line's own ([RecognizedLine.turns]).
/// - tilted lines (round 18, [OcrLine.angle]): read in their upright frame, the image around them resampled upright
///   ([RecognizedLine.angle] / [RecognizedLine.upright]).
List<RecognizedLine> recognizedLines(OcrPage ocr, double pxToPt, Uint8List bgra, int w, int h) {
  final pageW = w * pxToPt;
  final out = <RecognizedLine>[];
  final turnedImages = <int, Uint8List>{};
  for (final line in ocr.lines) {
    final text = line.text.trim();
    if (text.isEmpty || line.box.width < 2 || line.box.height < 2) continue;
    final rtl = line.rtl || isArabicText(text);
    if (!rtl && line.angle != null && line.upright != null) {
      out.add(_tilted(line, text, pxToPt, bgra, w, h, ocr.lines, out.length));
      continue;
    }
    final q = rtl ? 0 : line.turns % 4;
    // The frame the line reads left to right in: the image turned q quarter turns (px rects turned with it).
    final img = q == 0 ? bgra : (turnedImages[q] ??= turnPixels(bgra, w, h, q));
    final fw = q.isOdd ? h : w, fh = q.isOdd ? w : h;
    Rect f(Rect r) => turnRect(q, r, w.toDouble(), h.toDouble());
    final others = [
      for (final o in ocr.lines)
        if (!identical(o, line) && o.box.overlaps(line.box)) f(o.box),
    ];
    final words = [
      if (!rtl)
        for (final wd in line.words)
          if (wd.text.trim().isNotEmpty && wd.box.width >= 2 && wd.box.height >= 2) _styled(wd.text.trim(), f(wd.box), pxToPt, img, fw, fh, rtl: false, others: others, order: 0),
    ];
    final l = _styled(text, f(line.box), pxToPt, img, fw, fh, rtl: rtl, others: others, order: out.length, words: words);
    out.add(q == 0 ? l : _unturned(l, q, pageW, h * pxToPt));
  }
  return _aligned(out, pageW);
}

/// [l], read in a frame turned [q] quarter turns from a view [vw] × [vh] (points), with view rects again.
RecognizedLine _unturned(RecognizedLine l, int q, double vw, double vh) => RecognizedLine(
  text: l.text,
  box: unturnRect(q, l.box, vw, vh),
  baseline: l.baseline,
  size: l.size,
  argb: l.argb,
  paper: l.paper,
  bold: l.bold,
  serif: l.serif,
  italic: l.italic,
  inverted: l.inverted,
  rtl: l.rtl,
  order: l.order,
  words: [for (final w in l.words) _unturned(w, q, vw, vh)],
  turns: q,
);

/// [line], tilted off its quarter turn: read in its upright frame — the image around it resampled upright (style only:
/// the scan itself is never resampled here) — and given back with its upright boxes in view points and the view
/// boxes around them.
RecognizedLine _tilted(OcrLine line, String text, double pxToPt, Uint8List bgra, int w, int h, List<OcrLine> all, int order) {
  final a = line.angle!, up = line.upright!;
  // Room for the ring of paper [_inkStats] reads around the box.
  final crop = up.inflate(math.max(8, up.height * .6));
  final o = Offset(crop.left.floorToDouble(), crop.top.floorToDouble());
  final cw = (crop.right - o.dx).ceil(), ch = (crop.bottom - o.dy).ceil();
  final img = warpPixels(bgra, w, h, cw, ch, (x, y) => unuprightPoint(Offset(o.dx + x, o.dy + y), a));
  Rect corners(Rect r) => uprightBox([r.topLeft, r.topRight, r.bottomRight, r.bottomLeft], a);
  final others = [
    for (final l in all)
      if (!identical(l, line) && l.box.overlaps(line.box)) (l.upright != null && (l.angle! - a).abs() < 1 ? l.upright! : corners(l.box)).shift(-o),
  ];
  final words = [
    for (final wd in line.words)
      if (wd.text.trim().isNotEmpty && wd.box.width >= 2 && wd.box.height >= 2) _styled(wd.text.trim(), (wd.upright ?? corners(wd.box)).shift(-o), pxToPt, img, cw, ch, rtl: false, others: others, order: 0),
  ];
  final l = _styled(text, up.shift(-o), pxToPt, img, cw, ch, rtl: false, others: others, order: order, words: words);
  final d = o * pxToPt;
  RecognizedLine back(RecognizedLine r) {
    final u = r.box.shift(d);
    return RecognizedLine(
      text: r.text,
      box: unuprightBox(u, a),
      baseline: r.baseline + d.dy,
      size: r.size,
      argb: r.argb,
      paper: r.paper,
      bold: r.bold,
      serif: r.serif,
      italic: r.italic,
      inverted: r.inverted,
      rtl: r.rtl,
      order: r.order,
      words: [for (final x in r.words) back(x)],
      turns: line.turns,
      angle: a,
      upright: u,
    );
  }

  return back(l);
}

/// One line (or word) [text] in [px] (image pixels) read as described at [recognizedLines].
RecognizedLine _styled(String text, Rect px, double pxToPt, Uint8List bgra, int w, int h, {required bool rtl, required List<Rect> others, required int order, List<RecognizedLine> words = const []}) {
  // Digits stand as tall as capitals (round 19: "610" was sized from an x-height it doesn't have: 69 pt for 52 pt).
  bool cased(String c) => c.toLowerCase() != c.toUpperCase();
  final letters = text.runes.map(String.fromCharCode).where((c) => cased(c) || RegExp(r'\p{Nd}', unicode: true).hasMatch(c)).toList();
  final lower = letters.where((c) => cased(c) && c == c.toLowerCase()).length;
  final s = _inkStats(bgra, w, h, px, caps: !rtl && letters.isNotEmpty && lower * 2 < letters.length, others: others);
  final box = Rect.fromLTRB(px.left * pxToPt, px.top * pxToPt, px.right * pxToPt, px.bottom * pxToPt);
  var size = rtl ? box.height / arabicBoxPerEm : box.height;
  var serif = false, bold = false;
  if (s != null) {
    if (!rtl && s.band >= 4) {
      serif = s.hStroke > 0 && s.stem / s.hStroke >= 1.6;
      final small = letters.isEmpty || lower * 2 >= letters.length;
      // Bold is decided at the regular size first; the size then uses the bold face's metrics.
      final est = s.band * pxToPt / (small ? _xHeight : _capHeight)[(serif, false)]!;
      bold = s.stem * pxToPt / est >= .12;
      size = s.band * pxToPt / (small ? _xHeight : _capHeight)[(serif, bold)]!;
      // Never below the band itself: an engine's box can be twice as tall as its letters (round 16), so the box is no
      // floor — the owner's "AMEN BANK" read as 17 pt for a 14 pt line, clamped to half its box.
      size = size.clamp(s.band * pxToPt, box.height * 2.2).toDouble();
    }
  }
  size = math.max(4, size);
  final baseline = s == null || s.band < 2 ? box.bottom - (rtl ? box.height * .25 : 0) : s.baseline * pxToPt;
  return RecognizedLine(
    text: text,
    box: box,
    baseline: baseline.clamp(box.top, box.bottom).toDouble(),
    size: size,
    argb: s?.ink ?? 0xFF000000,
    paper: s?.paper ?? 0xFFFFFFFF,
    bold: bold,
    serif: serif,
    italic: !rtl && (s?.italic ?? false),
    inverted: s?.inverted ?? false,
    rtl: rtl,
    align: rtl ? LineAlign.right : LineAlign.left,
    order: order,
    words: words,
  );
}

/// Each line's alignment from its paragraph (see [recognizedLines]), and the boxes of the other lines its box (with the
/// band around it where its letters may stick out) touches or that share its rows ([RecognizedLine.neighbours]; round
/// 21: a line an edit makes longer must stop short of the block beside it — the owner's "XX5TECH" ran over "XBL-LW02").
List<RecognizedLine> _aligned(List<RecognizedLine> lines, double pageW) {
  final paras = <List<RecognizedLine>>[];
  for (final l in lines) {
    final prev = paras.isEmpty ? null : paras.last.last;
    final same = prev != null && prev.rtl == l.rtl && prev.turns == 0 && l.turns == 0 && prev.angle == null && l.angle == null && continuesParagraph(prev.box, prev.size, l.box, l.size);
    same ? paras.last.add(l) : paras.add([l]);
  }
  LineAlign alignOf(List<RecognizedLine> para) => paragraphAlign([for (final l in para) l.box], para.first.size, pageW, rtl: para.first.rtl);
  List<Rect> near(RecognizedLine l) {
    // A tilted line's, in its upright frame: the view box around a slanted line holds lines that are nowhere near it.
    final a = l.angle, b = a == null ? l.box : l.upright!;
    Rect of(RecognizedLine o) => a == null ? o.box : (o.angle != null && (o.angle! - a).abs() < 1 ? o.upright! : uprightBox([o.box.topLeft, o.box.topRight, o.box.bottomRight, o.box.bottomLeft], a));
    final band = Rect.fromLTRB(b.left - l.size * .15, b.top - l.size * .3, b.right + l.size * .15, b.bottom + l.size * .3);
    bool sameRows(Rect r) => math.min(r.bottom, b.bottom) - math.max(r.top, b.top) > .3 * math.min(r.height, b.height);
    return [
      for (final o in lines)
        if (!identical(o, l) && (of(o).overlaps(band) || sameRows(of(o)))) of(o),
    ];
  }

  return [
    for (final para in paras)
      for (final l in para)
        l.placed(l.turns == 0 && l.angle == null ? alignOf(para) : LineAlign.left, near(l)),
  ];
}

/// What the pixels of one line box say: [paper] and [ink] colours, the densest band of ink rows ([band] px tall,
/// bottom row [baseline] + 1 in image px), the median [stem] (horizontal run) and [hStroke] (vertical run) thickness.
/// [caps]: a line in capitals, whose band is the letters' whole height (round 13: the bars of E / F / T made the
/// densest rows the top or bottom bars only — "RECETTE DES FINANCES" read as 7.5 pt bold instead of 12 pt regular).
/// [others]: the boxes of the other lines overlapping [r] (image px). On a tight scan an engine's line box reaches into
/// the letters above or below (round 16: the owner's "AMEN BANK" box held the bottom of the title and the top of the
/// agency, and read as 43 pt regular): ink inside another box that is connected to that box's ink outside this one is
/// the other line's and counts as paper here. Null when the box holds no contrast.
({int paper, int ink, double band, double baseline, double stem, double hStroke, bool italic, bool inverted})? _inkStats(Uint8List bgra, int w, int h, Rect r, {bool caps = false, List<Rect> others = const []}) {
  final l = r.left.floor().clamp(0, w - 1), t = r.top.floor().clamp(0, h - 1);
  final rr = r.right.ceil().clamp(l + 1, w), b = r.bottom.ceil().clamp(t + 1, h);
  int raw(int o) => (bgra[o + 2] * 299 + bgra[o + 1] * 587 + bgra[o] * 114) ~/ 1000;
  final bw = rr - l, bh = b - t;
  final m = 2, ring = math.max(3, (bh * .3).round());
  final ringPx = <int>[];
  for (var y = math.max(0, t - m - ring); y < math.min(h, b + m + ring); y++) {
    for (var x = math.max(0, l - m - ring); x < math.min(w, rr + m + ring); x++) {
      if (x >= l - m && x < rr + m && y >= t - m && y < b + m) continue;
      ringPx.add((y * w + x) * 4);
    }
  }
  // Polarity (round 18, the owner's Lumia 610 box: white letters on blue): when the letters stand out lighter than the
  // ground around them, everything below reads inverted luminance — dark ink on light paper again.
  final inverted = () {
    if (ringPx.isEmpty) return false;
    final ground = ([for (final o in ringPx) raw(o)]..sort())[ringPx.length ~/ 2];
    final inBox = [
      for (var y = t; y < b; y++)
        for (var x = l; x < rr; x++) raw((y * w + x) * 4),
    ]..sort();
    final lo = inBox[(inBox.length * .05).floor()], hi = inBox[math.min(inBox.length - 1, (inBox.length * .95).floor())];
    return hi - ground >= 40 && hi - ground > (ground - lo) * 1.2;
  }();
  int lum(int o) => inverted ? 255 - raw(o) : raw(o);
  final lums = Uint8List(bw * bh);
  for (var y = 0; y < bh; y++) {
    for (var x = 0; x < bw; x++) {
      lums[y * bw + x] = lum(((t + y) * w + l + x) * 4);
    }
  }
  final sorted = Uint8List.fromList(lums)..sort();
  // Paper: the brightest half of a ring around the box (a neighbour's ink stays in the darker half).
  final paperPx = ringPx.isEmpty
      ? [
          for (var y = t; y < b; y++)
            for (var x = l; x < rr; x++) (y * w + x) * 4,
        ]
      : ringPx;
  paperPx.sort((a, c) => lum(c).compareTo(lum(a)));
  final paper = _median(bgra, paperPx.sublist(0, math.max(1, paperPx.length ~/ 2)));
  final paperL = inverted ? 255 - _lum(paper) : _lum(paper);
  final inkL = sorted[(sorted.length * .05).floor()];
  final contrast = paperL - inkL;
  if (contrast < 30) return null;
  final thr = inkL + contrast * .5, core = inkL + contrast * .25;
  // A neighbour's letters inside this box: dark pixels of another box connected to its dark pixels outside this one.
  for (final o in others) {
    final ol = o.left.floor().clamp(0, w), ot = o.top.floor().clamp(0, h), or = o.right.ceil().clamp(ol, w), ob = o.bottom.ceil().clamp(ot, h);
    final ow = or - ol, oh = ob - ot;
    final seen = Uint8List(ow * oh);
    final queue = <int>[];
    for (var y = ot; y < ob; y++) {
      for (var x = ol; x < or; x++) {
        if (x >= l && x < rr && y >= t && y < b) continue;
        if (lum((y * w + x) * 4) >= thr) continue;
        seen[(y - ot) * ow + x - ol] = 1;
        queue.add(y * w + x);
      }
    }
    while (queue.isNotEmpty) {
      final i = queue.removeLast(), x = i % w, y = i ~/ w;
      if (x >= l && x < rr && y >= t && y < b) lums[(y - t) * bw + x - l] = 255;
      for (var dy = -1; dy <= 1; dy++) {
        for (var dx = -1; dx <= 1; dx++) {
          final xx = x + dx, yy = y + dy;
          if (xx < ol || xx >= or || yy < ot || yy >= ob) continue;
          final j = (yy - ot) * ow + xx - ol;
          if (seen[j] == 1 || lum((yy * w + xx) * 4) >= thr) continue;
          seen[j] = 1;
          queue.add(yy * w + xx);
        }
      }
    }
  }
  // A smaller line lying wholly inside this box (round 17: the owner's small "Aciclovir" under "Aciclovir opalia").
  markNested(bw, bh, Rect.fromLTRB(r.left - l, r.top - t, r.right - l, r.bottom - t), [for (final o in others) o.shift(Offset(-l.toDouble(), -t.toDouble()))], (i) => lums[i] < thr, (i) => lums[i] = 255, faint: (i) => lums[i] < paperL - contrast * .15);
  final coreIdx = <int>[];
  final rows = List<int>.filled(bh, 0);
  for (var y = 0; y < bh; y++) {
    for (var x = 0; x < bw; x++) {
      final v = lums[y * bw + x];
      if (v < thr) rows[y]++;
      if (v <= core) coreIdx.add(((t + y) * w + l + x) * 4);
    }
  }
  final ink = coreIdx.isEmpty ? 0xFF000000 : _median(bgra, coreIdx);
  // Densest band: the longest run of rows at ≥ 40 % of the fullest row (one-row gaps bridged).
  final maxRow = rows.reduce(math.max);
  var bestStart = 0, bestLen = 0, start = -1, gap = 0;
  for (var y = 0; y <= bh; y++) {
    final dense = y < bh && rows[y] >= maxRow * .4;
    if (dense) {
      if (start < 0) start = y;
      gap = 0;
    } else if (start >= 0) {
      if (y < bh && ++gap <= 1) continue;
      final end = y - gap; // exclusive
      if (end - start > bestLen) {
        bestLen = end - start;
        bestStart = start;
      }
      start = -1;
      gap = 0;
    }
  }
  if (caps) {
    // Capitals stand on the baseline and reach the cap height: the band runs from the median top to the median bottom
    // of the inked columns, so a Q's tail or an accent (a few columns) does not stretch it.
    final tops = <int>[], bottoms = <int>[];
    for (var x = 0; x < bw; x++) {
      var top = -1, bottom = -1;
      for (var y = 0; y < bh; y++) {
        if (lums[y * bw + x] < thr) {
          if (top < 0) top = y;
          bottom = y;
        }
      }
      if (top >= 0) {
        tops.add(top);
        bottoms.add(bottom);
      }
    }
    if (tops.length >= 4) {
      tops.sort();
      bottoms.sort();
      final first = tops[tops.length ~/ 2], last = bottoms[bottoms.length ~/ 2];
      if (last > first) {
        bestStart = first;
        bestLen = last - first + 1;
      }
    }
  }
  // Stroke thickness: horizontal runs through the middle of the band (stems) and vertical runs across it (bars,
  // bowls, serifs), the long runs (a bar read lengthwise, a stem read along its height) left out. A run's thickness is
  // the ink coverage summed across it, anti-aliased edge pixels counting in part, so 1–2 px hairlines are told from
  // 4–5 px stems at 300 DPI.
  final runsH = <double>[], runsV = <double>[];
  final edge = paperL - contrast * .1;
  double cover(int v) => ((paperL - v) / contrast).clamp(0.0, 1.0);
  void scan(int n, int Function(int) at, List<double> out, double maxLen) {
    var len = 0;
    var sum = 0.0;
    for (var i = 0; i <= n; i++) {
      final v = i < n ? at(i) : 255;
      if (i < n && v < edge) {
        len++;
        sum += cover(v);
      } else if (len > 0) {
        if (sum >= .5 && sum <= maxLen) out.add(sum);
        len = 0;
        sum = 0;
      }
    }
  }

  final y0 = bestStart + bestLen ~/ 4, y1 = bestStart + (bestLen * 3) ~/ 4;
  for (var y = y0; y <= y1 && y < bh; y++) {
    scan(bw, (x) => lums[y * bw + x], runsH, bestLen * .6);
  }
  for (var x = 0; x < bw; x++) {
    scan(math.min(bestLen, bh - bestStart), (i) => lums[(bestStart + i) * bw + x], runsV, bestLen * .45);
  }
  double med(List<double> v) => v.isEmpty ? 0 : (v..sort())[v.length ~/ 2];
  // Slant: the shear that stands the strokes most upright — ink most concentrated in few columns (sum of squared column
  // counts) once each row is pushed back by its height above the baseline. Italic faces lean 9–15°.
  final base = bestStart + bestLen;
  var slant = 0.0, upright = 0.0, best = -1.0;
  for (var k = 0; k <= 8 && bestLen >= 4; k++) {
    final tn = k * .045, off = (bh * tn).ceil() + 1;
    final cols = List<int>.filled(bw + 2 * off + 1, 0);
    for (var y = 0; y < bh; y++) {
      final sh = ((y - base) * tn).round() + off;
      for (var x = 0; x < bw; x++) {
        if (lums[y * bw + x] < thr) cols[x + sh]++;
      }
    }
    var score = 0.0;
    for (final c in cols) {
      score += c * c;
    }
    if (k == 0) upright = score;
    if (score > best) {
      best = score;
      slant = tn;
    }
  }
  return (paper: paper, ink: ink, band: bestLen.toDouble(), baseline: (t + bestStart + bestLen).toDouble(), stem: med(runsH), hStroke: med(runsV), italic: slant >= .12 && best > upright * 1.06, inverted: inverted);
}

int _lum(int argb) => (((argb >> 16) & 0xFF) * 299 + ((argb >> 8) & 0xFF) * 587 + (argb & 0xFF) * 114) ~/ 1000;

/// Per-channel median of the BGRA pixels at byte offsets [px], as opaque ARGB.
int _median(Uint8List bgra, List<int> px) {
  int ch(int c) => ([for (final o in px) bgra[o + c]]..sort())[px.length ~/ 2];
  return 0xFF000000 | (ch(2) << 16) | (ch(1) << 8) | ch(0);
}

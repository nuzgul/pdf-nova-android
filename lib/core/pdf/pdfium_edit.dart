import 'dart:ffi' as ffi;
import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' show Rect, Offset;

import 'package:ffi/ffi.dart';
import 'package:pdfium_dart/pdfium_dart.dart' as pd;
import 'package:pdfrx/pdfrx.dart';

import '../errors/pdf_nova_failure.dart';
import '../fonts/bundled_fonts.dart';
import '../fonts/font_resolver.dart';
import 'arabic_shape.dart';
import 'exact_text_edit.dart' show SpliceKind, SpliceObject, SplicePage, spliceSignature;
import 'pdf_fonts.dart';
import 'pdf_ops.dart';
import 'scan_patch.dart';

export '../fonts/font_resolver.dart' show standardFontFor;

/// Direct PDFium edits on a copy of [path], saved as a new PDF (the source file is never written).
///
/// PDFium is single-threaded and pdfrx registers its font-mapper / file callbacks on its own worker
/// isolate, so [edits] is executed *on that worker* via [PdfrxEntryFunctions.compute] — calling PDFium
/// from any other isolate can hit those callbacks and abort the process. [edits] must therefore be a
/// sendable closure that only captures plain data (strings, numbers, typed data, simple objects).
/// [fonts]: bundled faces for re-setting existing text in a matching font (default: [PdfFontPack.ready], the shared pack).
/// [data]: the file's bytes to work on in place of [path] (round 22: the exact engine's output, never written to disk).
Future<Uint8List> pdfiumEdit(String path, void Function(PdfiumEditor e) edits, {String? password, bool removeSecurity = false, PdfFontPack? fonts, Uint8List? data}) async =>
    (await pdfiumEditResult(path, edits, password: password, removeSecurity: removeSecurity, fonts: fonts, data: data)).pdf;

/// [pdfiumEdit] that also hands back what [edits] returns (sendable data only: the worker runs on another isolate,
/// so nothing it captures is updated here), e.g. the [TextEdit] outcomes of [PdfiumPage.editText].
Future<({Uint8List pdf, T result})> pdfiumEditResult<T>(String path, T Function(PdfiumEditor e) edits, {String? password, bool removeSecurity = false, PdfFontPack? fonts, Uint8List? data}) async {
  fonts ??= await PdfFontPack.ready();
  final doc = data == null ? await openForProcessing(path, password: password) : await PdfDocument.openData(data);
  try {
    final handle = await doc.useNativeDocumentHandle((h) => h);
    final result = await PdfrxEntryFunctions.instance.compute(_runOnWorker<T>, (handle: handle, module: Pdfrx.pdfiumModulePath, edits: edits, fonts: fonts));
    await doc.reloadPages();
    return (pdf: await doc.encodePdf(removeSecurity: removeSecurity), result: result);
  } finally {
    await doc.dispose();
  }
}

/// Read-only PDFium access on the worker (e.g. list existing text objects). [read] must return sendable data.
Future<T> pdfiumRead<T>(String path, T Function(PdfiumEditor e) read, {String? password, PdfFontPack? fonts, Uint8List? data}) async {
  final doc = data == null ? await openForProcessing(path, password: password) : await PdfDocument.openData(data);
  try {
    return await pdfiumReadOpen(doc, read, fonts: fonts);
  } finally {
    await doc.dispose();
  }
}

/// [pdfiumRead] on a document the caller already has open: a read in batches opens the file once, not once per
/// batch (opening a 150-page PDF costs ~70 ms on the host, more than reading 8 of its pages; round 8 #68).
Future<T> pdfiumReadOpen<T>(PdfDocument doc, T Function(PdfiumEditor e) read, {PdfFontPack? fonts}) async {
  final handle = await doc.useNativeDocumentHandle((h) => h);
  return PdfrxEntryFunctions.instance.compute(_readOnWorker<T>, (handle: handle, module: Pdfrx.pdfiumModulePath, read: read, fonts: fonts ?? PdfFontPack.cached));
}

T _runOnWorker<T>(({int handle, String? module, T Function(PdfiumEditor) edits, PdfFontPack? fonts}) m) {
  final arena = Arena();
  final editor = PdfiumEditor._(pd.getPdfium(modulePath: m.module), pd.FPDF_DOCUMENT.fromAddress(m.handle), arena)..fonts = m.fonts;
  try {
    return m.edits(editor);
  } finally {
    editor._closeFonts();
    arena.releaseAll();
  }
}

T _readOnWorker<T>(({int handle, String? module, T Function(PdfiumEditor) read, PdfFontPack? fonts}) m) {
  final arena = Arena();
  final editor = PdfiumEditor._(pd.getPdfium(modulePath: m.module), pd.FPDF_DOCUMENT.fromAddress(m.handle), arena)..fonts = m.fonts;
  try {
    return m.read(editor);
  } finally {
    editor._closeFonts();
    arena.releaseAll();
  }
}

/// Another document's page, importable into this one (a PDFium XObject handle, valid while the editor runs).
class PdfTemplate {
  const PdfTemplate(this.handle, this.width, this.height);
  final int handle;
  final double width, height;
}

/// Geometry and font of a replacement for text object #[index] on [page] before it is applied (the editor's live
/// preview / inspector): see [PdfiumPage.measureText]. Top-level so the worker closure captures only plain values.
Future<TextMeasure> measureText(String path, int page, int index, String newText, {List<int> members = const [], TextOverrides? overrides, String? password, PdfFontPack? fonts}) async {
  fonts ??= await PdfFontPack.ready();
  final ov = overrides;
  return pdfiumRead(
    path,
    password: password,
    fonts: fonts,
    (e) => e.withPage(page, (p) => p.measureText(index, newText, members: members, overrides: ov)),
  );
}

/// How a replacement wider than the original box is handled (SPEC §28): [expand] writes it at its natural width (it
/// may run into free space to the right), [fit] scales the text matrix down to the box width (floor 85 %), [wrap]
/// breaks it into lines one pitch apart. Other objects never move.
enum TextFit { expand, fit, wrap }

/// Inspector overrides for a replacement. [size] is the effective size wanted (points as displayed), [argb] the fill
/// colour; [bold] / [italic] ask for another face of the family (which rules out reusing the original font program).
class TextOverrides {
  const TextOverrides({this.size, this.argb, this.bold, this.italic, this.serif});
  final double? size;
  final int? argb;
  final bool? bold, italic;

  /// The typeface class of a recognised (OCR) line, set by hand (round 18: a blurred photo of serif print can read as
  /// sans): it changes only the class of the letters drawn, the minimal edit stays.
  final bool? serif;
  bool get isEmpty => size == null && argb == null && bold == null && italic == null && serif == null;
}

/// Outcome of [PdfiumPage.editText]: [appended] when the replacement was written as new object(s) at the end of the
/// page (the caller removes the original once all index-based edits are done), [lines] how many were written,
/// [bounds] their page-space bounds, [resolution] which face they are in.
class TextEdit {
  const TextEdit(this.appended, this.resolution, this.bounds, {this.lines = 1});
  final bool appended;
  final FontResolution resolution;
  final Rect bounds;
  final int lines;
  bool get ok => resolution.match != FontMatch.failed;
  static const failed = TextEdit(false, FontResolution.failed, Rect.zero, lines: 0);
}

/// What [PdfiumPage.measureText] found out (view points of the displayed page): the natural [width] / line [height]
/// of the new text in the resolved face, the [box] of the original, free room to the [spaceRight] of it on the same
/// line and [spaceBelow] it, and the [linePitch] of the neighbouring line (null when the object has no neighbour)
/// for wrapping. [resolution] tells the inspector which face the replacement will use.
class TextMeasure {
  const TextMeasure({required this.width, required this.height, required this.box, required this.resolution, required this.spaceRight, required this.spaceBelow, this.linePitch});
  final double width, height;
  final Rect box;
  final FontResolution resolution;
  final double spaceRight, spaceBelow;
  final double? linePitch;
  bool get fits => width <= box.width + .5;
}

/// [measureText] for a line recognised by OCR on a scanned page (Edit Text → Make text editable with OCR): the face and
/// natural width [newText] would be written with by [PdfiumPage.applyRecognized]. The page is left as it was.
Future<TextMeasure> measureRecognized(String path, int page, RecognizedLine line, String newText, {TextOverrides? overrides, String? password, PdfFontPack? fonts}) async {
  fonts ??= await PdfFontPack.ready();
  final ov = overrides;
  return pdfiumRead(
    path,
    password: password,
    fonts: fonts,
    (e) => e.withPage(page, (p) => p.measureRecognized(line, newText, overrides: ov)),
  );
}

enum LineAlign { left, center, right }

/// Whether the line in [box] (view points, [size] points) continues the paragraph whose last line is [prev]: about
/// the same size, at most a line below it and overlapping it horizontally. Recognised lines and existing text share it.
bool continuesParagraph(Rect prev, double prevSize, Rect box, double size) =>
    (size - prevSize).abs() <= .25 * math.max(size, prevSize) &&
    box.top - prev.bottom <= prevSize * 1.0 &&
    box.top >= prev.top + prev.height * .5 &&
    math.min(box.right, prev.right) - math.max(box.left, prev.left) > .3 * math.min(box.width, prev.width);

/// Alignment of a paragraph from its lines' [boxes] (view points, reading order) on a page [pageW] wide: the edge the
/// lines share (justified text: the start edge), or for a lone line, centred on the page / pushed to the right margin.
LineAlign paragraphAlign(List<Rect> boxes, double size, double pageW, {bool rtl = false}) {
  final start = rtl ? LineAlign.right : LineAlign.left;
  if (boxes.length == 1) {
    final b = boxes.first;
    if ((b.center.dx - pageW / 2).abs() <= pageW * .03 && b.width < pageW * .75) return LineAlign.center;
    if (!rtl && b.left > pageW * .5 && pageW - b.right < pageW * .15) return LineAlign.right;
    return start;
  }
  final tol = math.max(2.0, size * .6);
  double spread(double Function(Rect) f) {
    final v = boxes.map(f);
    return v.reduce(math.max) - v.reduce(math.min);
  }

  final left = spread((b) => b.left) <= tol, right = spread((b) => b.right) <= tol;
  if (left && right) return start;
  if (left) return LineAlign.left;
  if (right) return LineAlign.right;
  if (spread((b) => b.center.dx) <= tol) return LineAlign.center;
  return start;
}

/// One text line read by OCR from a page image, made editable (SPEC 15/16): where it is ([box], [baseline]; view
/// points of the displayed page), how it looks as estimated from the scan ([size] in points, [bold], [serif], ink
/// [argb]), the [paper] colour around it (the patch that covers it when edited), its [align]ment within its paragraph,
/// its reading [order] and the boxes of the [neighbours] whose OCR boxes touch its own (their letters are never taken
/// for this line's, round 16). [words]: the engine's words, each with the style read from its own pixels (round 17: a
/// line can mix sizes and faces — the owner's packaging "Aciclovir opalia", big upright then small italic — and an edit
/// redraws only the words it changes, in their own style). Plain data, so it can travel to the PDFium worker.
class RecognizedLine {
  const RecognizedLine({
    required this.text,
    required this.box,
    required this.baseline,
    required this.size,
    this.argb = 0xFF000000,
    this.paper = 0xFFFFFFFF,
    this.bold = false,
    this.serif = false,
    this.italic = false,
    this.inverted = false,
    this.rtl = false,
    this.align = LineAlign.left,
    this.order = 0,
    this.neighbours = const [],
    this.words = const [],
    this.turns = 0,
    this.angle,
    this.upright,
  });
  final String text;
  final Rect box;
  final double baseline, size;
  final int argb, paper;
  final bool bold, serif, italic, rtl;

  /// Light letters on a darker ground (round 18: the owner's white "Lumia 610" on blue packaging): [argb] is the light
  /// ink, [paper] the dark ground; the patch is worked out on inverted pixels.
  final bool inverted;

  /// A line printed sideways or upside down (round 18): quarter turns the view must turn counter-clockwise for it to
  /// read left to right. [box], [words] and [neighbours] stay view rects; [baseline] and [size] are the line's own, in
  /// that turned frame ([framed]).
  final int turns;

  /// A line tilted off its quarter turn (round 18: packaging photographed at a slant, [OcrLine.angle]): the direction
  /// it reads in (degrees, clockwise, view y down) and its box in its upright frame — the view turned by -[angle] about
  /// its origin ([uprightPoint]); [box] is then the view box around it, each word has its [upright] box too, and
  /// [baseline], [size] and [neighbours] are upright-frame values. Null for a line on its quarter turn ([turns]).
  final double? angle;
  final Rect? upright;
  final LineAlign align;
  final int order;
  final List<Rect> neighbours;
  final List<RecognizedLine> words;

  /// The face the line is written in when its words allow it (the standard face of its class, or Noto Naskh).
  String get family => rtl ? 'Noto Naskh Arabic' : (serif ? 'Times' : 'Helvetica');

  RecognizedLine shifted(Offset d) => d == Offset.zero
      ? this
      : RecognizedLine(
          text: text,
          box: box.shift(d),
          baseline: baseline + (angle != null ? uprightPoint(d, angle!) : turnVector(turns, d)).dy, // a frame coordinate: the view move turned
          size: size,
          argb: argb,
          paper: paper,
          bold: bold,
          serif: serif,
          italic: italic,
          inverted: inverted,
          rtl: rtl,
          align: align,
          order: order,
          neighbours: neighbours,
          words: [for (final w in words) w.shifted(d)],
          turns: turns,
          angle: angle,
          upright: upright?.shift(uprightPoint(d, angle ?? 0)),
        );

  /// This line as seen on inverted pixels (each channel 255 - c): its ink and paper swapped into dark-on-light.
  RecognizedLine get negative {
    int inv(int c) => (c & 0xFF000000) | (~c & 0x00FFFFFF);
    return RecognizedLine(
      text: text,
      box: box,
      baseline: baseline,
      size: size,
      argb: inv(argb),
      paper: inv(paper),
      bold: bold,
      serif: serif,
      italic: italic,
      rtl: rtl,
      align: align,
      order: order,
      neighbours: neighbours,
      words: [for (final w in words) w.negative],
      turns: turns,
      angle: angle,
      upright: upright,
    );
  }

  /// This line (and its words) in the typeface class [serif].
  RecognizedLine withSerif(bool serif) => RecognizedLine(
    text: text,
    box: box,
    baseline: baseline,
    size: size,
    argb: argb,
    paper: paper,
    bold: bold,
    serif: serif,
    italic: italic,
    inverted: inverted,
    rtl: rtl,
    align: align,
    order: order,
    neighbours: neighbours,
    words: [for (final w in words) w.withSerif(serif)],
    turns: turns,
    angle: angle,
    upright: upright,
  );

  /// This line in its own frame (the view [vw] × [vh] turned [turns] quarter turns, where it reads left to right): its
  /// rects turned there, nothing turned any more.
  RecognizedLine framed(double vw, double vh) => turns % 4 == 0
      ? this
      : RecognizedLine(
          text: text,
          box: turnRect(turns, box, vw, vh),
          baseline: baseline,
          size: size,
          argb: argb,
          paper: paper,
          bold: bold,
          serif: serif,
          italic: italic,
          inverted: inverted,
          rtl: rtl,
          order: order,
          neighbours: [for (final n in neighbours) turnRect(turns, n, vw, vh)],
          words: [for (final w in words) w.framed(vw, vh)],
        );

  /// This line with its paragraph [align]ment and [neighbours] (the last pass of recognition).
  RecognizedLine placed(LineAlign align, List<Rect> neighbours) =>
      RecognizedLine(text: text, box: box, baseline: baseline, size: size, argb: argb, paper: paper, bold: bold, serif: serif, italic: italic, inverted: inverted, rtl: rtl, align: align, order: order, neighbours: neighbours, words: words, turns: turns, angle: angle, upright: upright);

  /// The [neighbours] whose boxes touch this line's, with the band its letters may stick out into: the lines whose
  /// letters may reach into its box (the others only share its rows, round 21).
  List<Rect> get touching {
    final band = Rect.fromLTRB(box.left - size * .15, box.top - size * .3, box.right + size * .15, box.bottom + size * .3);
    return [
      for (final n in neighbours)
        if (n.overlaps(band)) n,
    ];
  }

  /// Whether the view point [p] lies on this line (within [slack]): in its box, or for a tilted line in its upright box.
  bool covers(Offset p, {double slack = 0}) => angle == null || upright == null ? box.inflate(slack).contains(p) : upright!.inflate(slack).contains(uprightPoint(p, angle!));
}

/// What an edit of a recognised line changes, in whole words (round 17: "Aciclovir opalia" → "Aciclovir opaliaa"
/// retyped the whole line in one style, the big upright "Aciclovir" and the small italic "opalia" alike). [l]'s
/// [RecognizedLine.words] [from] (inclusive) to [to] (exclusive) are redrawn as [text]; the words before stay as
/// scanned, the words from [to] on stay as scanned too, shifted along the line by the change in width. An empty range
/// is a pure insertion: [text] goes after word [from] - 1 (an added ending: that word keeps its scanned letters) or
/// before word [from]. [x]: where [text] starts (view points) — the ink edge of word [from] when [pen] is false, else
/// the pen position; [at]: where [text] starts in the new line's text; [end]: where the replaced stretch ended (the words after it keep their distance to the new end).
/// [style]: the word whose look [text] takes. Null when the line has no usable words (Arabic, words
/// the line's text doesn't hold) — then the whole line is retyped.
({int from, int to, String text, int at, double x, double end, bool pen, int style})? editSpan(RecognizedLine l, String text) {
  final words = l.words, old = l.text;
  if (words.isEmpty || l.rtl || text == old) return null;
  final starts = <int>[], ends = <int>[];
  var cursor = 0;
  for (final w in words) {
    final i = old.indexOf(w.text, cursor);
    if (i < 0 || w.text.isEmpty) return null;
    starts.add(i);
    ends.add(cursor = i + w.text.length);
  }
  final (p, b0) = changeRange(old, text);
  final s = old.length - b0;
  final n = words.length;
  String newText(int a, int b) => text.substring(a, text.length - (old.length - b));
  // Words [from, to) redrawn from old offset [a, b): at word [from]'s ink edge, or after the word before when the
  // change starts in the space between them (a word deleted with its space).
  ({int from, int to, String text, int at, double x, double end, bool pen, int style}) span(int from, int to, int a, int b) {
    final atWord = a == starts[from];
    final end = to < n && b == starts[to] ? words[to].box.left : words[to - 1].box.right;
    return (from: from, to: to, text: newText(a, b), at: a, x: atWord || from == 0 ? words[from].box.left : words[from - 1].box.right, end: end, pen: !atWord, style: from);
  }

  final a = p, b = old.length - s;
  if (a == b) {
    // A pure insertion: inside a word (that word is redrawn), right after one (it keeps its letters), or before one.
    for (var k = 0; k < n; k++) {
      if (starts[k] < a && a < ends[k]) return span(k, k + 1, starts[k], ends[k]);
    }
    for (var k = 0; k < n; k++) {
      if (ends[k] == a) return (from: k + 1, to: k + 1, text: newText(a, a), at: a, x: words[k].box.right, end: words[k].box.right, pen: true, style: k);
    }
    final k = starts.indexWhere((v) => v >= a);
    if (k < 0) return (from: n, to: n, text: newText(a, a), at: a, x: words[n - 1].box.right, end: words[n - 1].box.right, pen: true, style: n - 1);
    return (from: k, to: k, text: newText(a, a), at: a, x: words[k].box.left, end: words[k].box.left, pen: true, style: k);
  }
  var from = -1, to = -1;
  for (var k = 0; k < n; k++) {
    if (starts[k] < b && ends[k] > a) {
      if (from < 0) from = k;
      to = k + 1;
    }
  }
  if (from < 0) {
    // Only spaces between words removed (two words joined): both are redrawn.
    final left = ends.lastIndexWhere((v) => v <= a), right = starts.indexWhere((v) => v >= b);
    from = left >= 0 ? left : right;
    to = (right >= 0 ? right : left) + 1;
  }
  return span(from, to, math.min(a, starts[from]), math.max(b, ends[to - 1]));
}

/// The stretch [old] offsets [a] to [b] that becomes something else in [text] (longest common start, then end).
(int, int) changeRange(String old, String text) {
  var p = 0;
  while (p < old.length && p < text.length && old.codeUnitAt(p) == text.codeUnitAt(p)) {
    p++;
  }
  var s = 0;
  while (s < old.length - p && s < text.length - p && old.codeUnitAt(old.length - 1 - s) == text.codeUnitAt(text.length - 1 - s)) {
    s++;
  }
  return (p, old.length - s);
}

/// A scanned glyph: its ink core's columns [x0, x1) (view x) and the size of the word it belongs to.
typedef ScanGlyph = ({double x0, double x1, double size});

/// Round 21 (owner's USB-stick label: "X5TECH" read "XSTEE.", "WIRELESS USB" read "WIRELESSJSB"; one letter added
/// redrew the whole word from the OCR text, misreads and all, in a substitute face): an edit is cut at the scanned
/// GLYPHS. [runs]: per word of [l], its ink column runs (view x, left to right) as the scan shows them. When the change
/// [text] makes falls inside one word, that word is split into sub-words at the glyph gaps around the change, so
/// [editSpan] redraws only the changed letters and the others keep their pixels. A word whose runs match its letters
/// one to one maps each letter; otherwise a cut goes to the gap nearest its share of the word, and only the first and
/// last letters (and those beside a cut) are taken as known glyphs. [glyphs]: old-text offsets → scanned glyph (the
/// source of [clonePlan]); [gap]: the space a new glyph keeps (view points): the gap it goes into, else the word's usual;
/// [whole]: the word that was cut and where its [n] pieces start (new letters are typeset calibrated on all of it).
({RecognizedLine line, Map<int, ScanGlyph> glyphs, double gap, ({int at, int n, RecognizedLine word})? whole}) glyphSplit(RecognizedLine l, String text, List<List<(double, double)>> runs) {
  final ws = l.words, old = l.text;
  final glyphs = <int, ScanGlyph>{};
  final none = (line: l, glyphs: glyphs, gap: .1 * l.size, whole: null);
  if (ws.isEmpty || runs.length != ws.length || l.rtl) return none;
  final starts = <int>[];
  var cursor = 0;
  for (final w in ws) {
    final i = old.indexOf(w.text, cursor);
    if (i < 0 || w.text.isEmpty) return none;
    starts.add(i);
    cursor = i + w.text.length;
  }
  final (a, b) = changeRange(old, text);
  final k = [for (var j = 0; j < ws.length; j++) j].where((j) => starts[j] <= a && b <= starts[j] + ws[j].text.length).firstOrNull;
  final size = k == null ? null : ws[k].size;
  for (final (j, w) in ws.indexed) {
    final r = runs[j], n = w.text.length;
    if (size != null && (w.size / size - 1).abs() > .15) continue; // another size: its letters don't stand in
    ScanGlyph gl(int i) => (x0: r[i].$1, x1: r[i].$2, size: w.size);
    if (r.length == n) {
      for (var i = 0; i < n; i++) {
        glyphs[starts[j] + i] = gl(i);
      }
    } else if (r.length >= 2) {
      glyphs[starts[j]] = gl(0);
      glyphs[starts[j] + n - 1] = gl(r.length - 1);
    }
  }
  double median(List<double> v) => (v..sort())[v.length ~/ 2];
  List<double> gapsOf(List<(double, double)> r) => [for (var i = 1; i < r.length; i++) r[i].$1 - r[i - 1].$2];
  final all = [for (final r in runs) ...gapsOf(r)], own = k == null ? <double>[] : gapsOf(runs[k]);
  final gap = own.isNotEmpty ? median(own) : (all.isNotEmpty ? median(all) : .1 * l.size);
  if (k == null) return (line: l, glyphs: glyphs, gap: gap, whole: null);
  final w = ws[k], r = runs[k], n = w.text.length, la = a - starts[k], lb = b - starts[k];
  // Nothing to cut: the whole word changes, or letters go before / after it ([editSpan] keeps it whole then).
  if ((la == 0 && lb == n) || (la == lb && (la == 0 || la == n))) return (line: l, glyphs: glyphs, gap: gap, whole: null);
  // The gap (index of the run after it) a cut before letter [c] falls in.
  int? cut(int c) {
    if (r.length < 2) return null;
    if (r.length == n) return c;
    final est = r.first.$1 + c / n * (r.last.$2 - r.first.$1);
    var best = 1;
    for (var i = 2; i < r.length; i++) {
      if (((r[i - 1].$2 + r[i].$1) / 2 - est).abs() < ((r[best - 1].$2 + r[best].$1) / 2 - est).abs()) best = i;
    }
    return best;
  }

  final ca = la > 0 ? cut(la) : 0, cb = lb < n ? (lb == la ? ca : cut(lb)) : r.length;
  if (ca == null || cb == null || cb < ca || (lb > la && cb == ca)) return (line: l, glyphs: glyphs, gap: gap, whole: null);
  // The glyphs beside a cut stand for the letters beside it.
  if (la > 0) {
    glyphs[a - 1] = (x0: r[ca - 1].$1, x1: r[ca - 1].$2, size: w.size);
    if (la == lb) glyphs[a] = (x0: r[ca].$1, x1: r[ca].$2, size: w.size);
  }
  if (lb < n && lb > la) glyphs[b] = (x0: r[cb].$1, x1: r[cb].$2, size: w.size);
  final bounds = <(int, double, double)>[
    // (letter offset in the word, ink left of the piece starting there, ink right of the piece ending there)
    (0, math.min(w.box.left, r.first.$1), 0.0), // (an engine's word box can miss a full stop)
    if (la > 0) (la, r[ca].$1, r[ca - 1].$2),
    if (lb < n && lb > la) (lb, r[cb].$1, r[cb - 1].$2),
    (n, 0.0, math.max(w.box.right, r.last.$2)),
  ];
  RecognizedLine sub(int from, int to, double left, double right) => RecognizedLine(
    text: w.text.substring(from, to),
    box: Rect.fromLTRB(left, w.box.top, right, w.box.bottom),
    baseline: w.baseline,
    size: w.size,
    argb: w.argb,
    paper: w.paper,
    bold: w.bold,
    serif: w.serif,
    italic: w.italic,
    inverted: w.inverted,
  );
  final pieces = [for (var i = 1; i < bounds.length; i++) sub(bounds[i - 1].$1, bounds[i].$1, bounds[i - 1].$2, bounds[i].$3)];
  return (
    line: RecognizedLine(
      text: l.text,
      box: l.box,
      baseline: l.baseline,
      size: l.size,
      argb: l.argb,
      paper: l.paper,
      bold: l.bold,
      serif: l.serif,
      italic: l.italic,
      inverted: l.inverted,
      rtl: l.rtl,
      align: l.align,
      order: l.order,
      neighbours: l.neighbours,
      words: [...ws.take(k), ...pieces, ...ws.skip(k + 1)],
      turns: l.turns,
      angle: l.angle,
      upright: l.upright,
    ),
    glyphs: glyphs,
    gap: la == lb ? r[ca].$1 - r[ca - 1].$2 : gap, // a letter set in a gap: that gap's spacing (a tight pair stays tight)
    whole: (at: k, n: pieces.length, word: w),
  );
}

/// The new letters of [span] (an [editSpan] of [l]) as copies of scanned glyphs of the same line (round 21, owner:
/// "if I want to add another X it is added next to the original X, same line and same style"): for each letter, the
/// glyph beside the change when it is that letter (a doubled letter copies its neighbour), else the nearest known
/// glyph of it ([glyphSplit]). [parts]: the glyphs copied (source core left, right, destination left), view x, a
/// gap apart; [right]: the copies'
/// ink right; [after]: room kept after them (a letter set before a word keeps a glyph gap to it). Null when a letter
/// has no scanned glyph (the edit is typeset then) or the new text holds a space.
({List<(double, double, double)> parts, double right, double after})? clonePlan(RecognizedLine l, ({int from, int to, String text, int at, double x, double end, bool pen, int style}) span, Map<int, ScanGlyph> glyphs, double gap) {
  final t = span.text, old = l.text;
  if (t.isEmpty || t.contains(RegExp(r'\s')) || glyphs.isEmpty) return null;
  final insert = span.from == span.to, a = span.at;
  final parts = <(double, double, double)>[];
  final lead = span.pen && span.from > 0 && span.x == l.words[span.from - 1].box.right; // after a word's ink
  var x = lead ? (glyphs[a - 1]?.x1 ?? span.x) + gap : span.x; // a glyph gap after the scanned ink
  for (final ch in t.split('')) {
    ScanGlyph? g;
    if (insert && a > 0 && old[a - 1] == ch) g = glyphs[a - 1];
    if (g == null && insert && a < old.length && old[a] == ch) g = glyphs[a];
    if (g == null) {
      var best = -1;
      for (final j in glyphs.keys) {
        if (old[j] == ch && (best < 0 || (j - a).abs() < (best - a).abs())) best = j;
      }
      if (best >= 0) g = glyphs[best];
    }
    if (g == null) return null;
    parts.add((g.x0, g.x1, x));
    x += g.x1 - g.x0 + gap;
  }
  final before = insert && span.pen && !lead && span.from < l.words.length; // set before word [from]
  return (parts: parts, right: x - gap, after: before ? gap : 0);
}

/// A view [vw] × [vh] turned [q] quarter turns counter-clockwise (round 18, sideways text: [PdfiumPage.turned]): where
/// a view point lands in that frame, and back.
Offset turnPoint(int q, Offset p, double vw, double vh) => switch (q % 4) {
  1 => Offset(p.dy, vw - p.dx),
  2 => Offset(vw - p.dx, vh - p.dy),
  3 => Offset(vh - p.dy, p.dx),
  _ => p,
};
Offset unturnPoint(int q, Offset f, double vw, double vh) => switch (q % 4) {
  1 => Offset(vw - f.dy, f.dx),
  2 => Offset(vw - f.dx, vh - f.dy),
  3 => Offset(f.dy, vh - f.dx),
  _ => f,
};
Rect turnRect(int q, Rect r, double vw, double vh) => Rect.fromPoints(turnPoint(q, r.topLeft, vw, vh), turnPoint(q, r.bottomRight, vw, vh));
Rect unturnRect(int q, Rect r, double vw, double vh) => Rect.fromPoints(unturnPoint(q, r.topLeft, vw, vh), unturnPoint(q, r.bottomRight, vw, vh));
Offset turnVector(int q, Offset d) => turnPoint(q, d, 0, 0);
Offset unturnVector(int q, Offset d) => unturnPoint(q, d, 0, 0);

/// BGRA pixels of a view [vw] × [vh] as the frame turned [q] quarter turns counter-clockwise shows them ([turnPoint]),
/// and back ([unturnPixels], from the frame's [fw] × [fh]): quarter turns move whole pixels, nothing is resampled.
Uint8List turnPixels(Uint8List src, int vw, int vh, int q) {
  q %= 4;
  if (q == 0) return src;
  final fw = q.isOdd ? vh : vw, fh = q.isOdd ? vw : vh;
  final out = Uint8List(src.length);
  for (var fy = 0; fy < fh; fy++) {
    for (var fx = 0; fx < fw; fx++) {
      final (vx, vy) = switch (q) {
        1 => (vw - 1 - fy, fx),
        2 => (vw - 1 - fx, vh - 1 - fy),
        _ => (fy, vh - 1 - fx),
      };
      out.setRange((fy * fw + fx) * 4, (fy * fw + fx) * 4 + 4, src, (vy * vw + vx) * 4);
    }
  }
  return out;
}

Uint8List unturnPixels(Uint8List src, int fw, int fh, int q) {
  q %= 4;
  if (q == 0) return src;
  final vw = q.isOdd ? fh : fw, vh = q.isOdd ? fw : fh;
  final out = Uint8List(src.length);
  for (var vy = 0; vy < vh; vy++) {
    for (var vx = 0; vx < vw; vx++) {
      final (fx, fy) = switch (q) {
        1 => (vy, vw - 1 - vx),
        2 => (vw - 1 - vx, vh - 1 - vy),
        _ => (vh - 1 - vy, vx),
      };
      out.setRange((vy * vw + vx) * 4, (vy * vw + vx) * 4 + 4, src, (fy * fw + fx) * 4);
    }
  }
  return out;
}

/// The pieces of an edit of a recognised line on a scan ([PdfiumPage.patchRecognized]), on the scan's own pixel grid:
/// [region] (view points) and its [w] × [h] pixels as [paper] — the scan with the line's letters taken out — and the
/// [letters] to draw over it ([glyphLayer]: the scanned letters for a move, the new words in the scan's style for an
/// edit), laid at the line's original place, to be shifted by [delta] (view points, snapped to whole pixels: [dx] /
/// [dy]). [target]: the box of the [words] afterwards (view points) for the search layer, in the face [resolution].
/// [still]: for a change of words in place (round 17), the scan as it was but where the changed words are — what
/// Save writes, so the letters left alone keep their exact pixels. [layer]: the [words] one by one with their boxes
/// afterwards (view points; in the upright frame when [uprightTarget] is set), so a saved line reopens word by word.
class ScanPatch {
  const ScanPatch({required this.region, required this.w, required this.h, required this.paper, required this.letters, required this.delta, required this.dx, required this.dy, required this.target, required this.words, required this.resolution, this.lines = 1, this.still, this.uprightTarget, this.layer = const []});
  final Rect region;
  final int w, h;
  final Uint8List paper, letters;
  final Uint8List? still;
  final Offset delta;
  final int dx, dy;
  final Rect target;
  final String words;
  final FontResolution resolution;
  final int lines;

  /// A tilted line's words afterwards in its upright frame ([RecognizedLine.angle]; [target] is the view box around).
  final Rect? uprightTarget;
  final List<(String, Rect)> layer;

  /// This patch, made in a frame turned [q] quarter turns from a view [vw] × [vh], as the view shows it.
  ScanPatch unturned(int q, double vw, double vh) {
    if (q % 4 == 0) return this;
    final px = unturnVector(q, Offset(dx.toDouble(), dy.toDouble()));
    return ScanPatch(
      region: unturnRect(q, region, vw, vh),
      w: q.isOdd ? h : w,
      h: q.isOdd ? w : h,
      paper: unturnPixels(paper, w, h, q),
      letters: unturnPixels(letters, w, h, q),
      still: still == null ? null : unturnPixels(still!, w, h, q),
      delta: unturnVector(q, delta),
      dx: px.dx.round(),
      dy: px.dy.round(),
      target: unturnRect(q, target, vw, vh),
      words: words,
      resolution: resolution,
      lines: lines,
      layer: [for (final (t, b) in layer) (t, unturnRect(q, b, vw, vh))],
    );
  }

  /// What Save writes over the scan: the [paper] with the [letters] at their new place.
  Uint8List composed() {
    if (still != null) return Uint8List.fromList(still!);
    final out = Uint8List.fromList(paper);
    blendLayer(out, w, h, letters, dx: dx, dy: dy);
    return out;
  }
}

final _rtlChar = RegExp(r'[֐-ࣿיִ-﷿ﹰ-﻿]');

/// [text] (reading order) in the visual order a PDF stores right-to-left script: the runs swap places and each
/// right-to-left run is reversed; digits and Latin inside keep their left-to-right order (Unicode bidi, simplified
/// to one level, which is what a single OCR word needs). After Arabic, a space ends a number: two numbers a space
/// apart are two runs ("فهد 3 7" shows "7 3 …", as bidi has it; such a line could not be written before, 2026-10-31).
/// A hyphen still joins ("2026-0147" stays one run): PDFium reads the bidi-exact "0147-2026" back as another text.
String visualOrder(String text) {
  final runs = <(bool, String)>[];
  for (final ch in text.runes.map(String.fromCharCode)) {
    final alnum = RegExp(r'[0-9A-Za-z]').hasMatch(ch);
    final endsNumber = ch.trim().isEmpty && runs.any((r) => r.$1) && RegExp(r'^[0-9,.:/]+$').hasMatch(runs.last.$2);
    final rtl = _rtlChar.hasMatch(ch) || endsNumber || (runs.isNotEmpty && runs.last.$1 && !alnum);
    if (runs.isNotEmpty && runs.last.$1 == rtl) {
      runs.last = (rtl, runs.last.$2 + ch);
    } else {
      runs.add((rtl, ch));
    }
  }
  return [for (final (rtl, s) in runs.reversed) rtl ? _clusters(s).reversed.map((c) => c.$2 + c.$1).join() : s].join();
}

/// Letters with the vowel marks that follow them. Reversed for the PDF, a letter's marks go just before it (in
/// their own order), which is how PDFium hands them back after the letter when it restores reading order.
List<(String, String)> _clusters(String s) {
  final out = <(String, String)>[];
  for (final r in s.runes) {
    final mark = (r >= 0x064B && r <= 0x065F) || r == 0x0670 || (r >= 0x06D6 && r <= 0x06ED);
    if (mark && out.isNotEmpty) {
      out.last = (out.last.$1, out.last.$2 + String.fromCharCode(r));
    } else {
      out.add((String.fromCharCode(r), ''));
    }
  }
  return out;
}

/// Whether [data] is a JPEG with an APP1 "Exif" segment (pure; unit tested).
bool jpegHasExif(Uint8List data) {
  if (data.length < 4 || data[0] != 0xFF || data[1] != 0xD8) return false;
  var i = 2;
  while (i + 10 < data.length && data[i] == 0xFF) {
    final marker = data[i + 1];
    if (marker == 0xDA || marker == 0xD9) return false; // image data starts: no more metadata segments
    final size = (data[i + 2] << 8) | data[i + 3];
    if (marker == 0xE1 && data[i + 4] == 0x45 && data[i + 5] == 0x78 && data[i + 6] == 0x69 && data[i + 7] == 0x66 && data[i + 8] == 0) return true;
    i += 2 + size;
  }
  return false;
}

/// Page-space geometry: PDF user space, origin bottom-left, points, *unrotated* page.
class PdfiumPage {
  PdfiumPage._(this._e, this.handle, this.width, this.height, this.rotation, this.origin, [int? pdfRotation]) : pdfRotation = pdfRotation ?? rotation;
  final PdfiumEditor _e;
  final pd.FPDF_PAGE handle;
  final double width; // unrotated
  final double height;
  final int rotation; // 0..3 quarter turns clockwise (/Rotate), as this view shows the page

  /// The page's own /Rotate: how PDFium displays it. Differs from [rotation] in a [turned] view.
  final int pdfRotation;

  /// This page seen turned [q] quarter turns counter-clockwise from its display (round 18: a line printed sideways
  /// reads left to right there): every view coordinate, rendering and drawing of this object is in that frame, so the
  /// whole patch pipeline runs on sideways text unchanged — exactly, a quarter turn moves no pixel off the grid.
  PdfiumPage turned(int q) => q % 4 == 0 ? this : PdfiumPage._(_e, handle, width, height, (rotation - q) % 4, origin, pdfRotation);

  /// The displayed page's width and height (points).
  double get viewWidth => rotation.isOdd ? height : width;
  double get viewHeight => rotation.isOdd ? width : height;

  /// Which way a text object reads in this view: quarter turns ([RecognizedLine.turns]) from its matrix's baseline.
  int turnsOfText(PdfFontDescriptor st) {
    final o = toView(origin.dx, origin.dy), d = toView(origin.dx + st.a, origin.dy + st.b) - o;
    if (d.dx.abs() >= d.dy.abs()) return d.dx >= 0 ? 0 : 2;
    return d.dy > 0 ? 1 : 3;
  }

  /// Which way a text object reads in this view, in degrees (clockwise, y down; [RecognizedLine.angle]).
  double angleOfText(PdfFontDescriptor st) {
    final o = toView(origin.dx, origin.dy), d = toView(origin.dx + st.a, origin.dy + st.b) - o;
    return math.atan2(d.dy, d.dx) * 180 / math.pi;
  }

  /// The corners of page object [index] as drawn (view points), turned with it; null when PDFium can't tell.
  List<Offset>? viewQuad(int index) {
    final lib = _e._lib;
    final q = _e._arenaAlloc<pd.FS_QUADPOINTSF>(1);
    if (lib.FPDFPageObj_GetRotatedBounds(lib.FPDFPage_GetObject(handle, index), q) == 0) return null;
    final r = q.ref;
    return [toView(r.x1, r.y1), toView(r.x2, r.y2), toView(r.x3, r.y3), toView(r.x4, r.y4)];
  }

  /// [text] written invisibly over the view rect [box], reading along a line turned [turns] (search layer, round 18).
  /// [angle]: a tilted line's ([RecognizedLine.angle]); [box] is then the text's rect in that line's upright frame.
  void addInvisibleTextTurned(String text, Rect box, {required bool arabic, int turns = 0, double? angle}) {
    if (angle != null) {
      if (box.width <= 0 || box.height <= 0) return;
      final t = _invisibleText(text, arabic: arabic);
      if (t == null) return;
      final lib = _e._lib;
      final (obj, w, h) = t;
      final m = Affine(box.width / w, 0, 0, -box.height / h, box.left, box.bottom).then(Affine.rotationAbout(Offset.zero, angle)).then(viewToPage);
      lib.FPDFPageObj_Transform(obj, m.a, m.b, m.c, m.d, m.e, m.f);
      lib.FPDFPage_InsertObject(handle, obj);
      dirty = true;
      return;
    }
    final t = turned(turns);
    t.addInvisibleText(text, t.rectFromView(turnRect(turns, box, viewWidth, viewHeight)), arabic: arabic);
    if (t.dirty) dirty = true; // the page's content is written from this object
  }
  /// Lower-left corner of the visible box (CropBox, else MediaBox) in user space. Many scanned/cropped PDFs
  /// don't start at (0,0); view coordinates are relative to this corner.
  final Offset origin;
  bool dirty = false;

  /// Converts a point in the *displayed* page (top-left origin, y down, rotated view, points) to page space.
  Offset fromView(double x, double y) =>
      origin +
      switch (rotation) {
        1 => Offset(y, x),
        2 => Offset(width - x, y),
        3 => Offset(width - y, height - x),
        _ => Offset(x, height - y),
      };

  /// Displayed-view rect (top-left origin) → page-space rect (normalised).
  Rect rectFromView(Rect r) {
    final a = fromView(r.left, r.top), b = fromView(r.right, r.bottom);
    return Rect.fromPoints(a, b);
  }

  /// Page space → displayed view (inverse of [fromView]).
  Offset toView(double px, double py) {
    final x = px - origin.dx, y = py - origin.dy;
    return switch (rotation) {
      1 => Offset(y, x),
      2 => Offset(width - x, y),
      3 => Offset(height - y, width - x),
      _ => Offset(x, height - y),
    };
  }

  Rect rectToView(Rect r) => Rect.fromPoints(toView(r.left, r.top), toView(r.right, r.bottom));

  /// [view] (view points of an upright page) as PDFium draws it, on white, at [scale] pixels per point: BGRA rows top to
  /// bottom. The editor previews an existing-text edit with it (round 12), so the preview is the export's renderer.
  /// By default the page is drawn as a whole-page render at [scale] would draw it (page size and offset on whole
  /// pixels). [exact]: view points map exactly to pixels, at [scaleY] for the rows if given (round 13: a patch on a scan
  /// must sit on the scan's own pixels, whose rows are rarely exactly as tall as its columns are wide in points).
  ({Uint8List bgra, int w, int h}) renderView(Rect view, double scale, {double? scaleY, bool exact = false}) {
    final lib = _e._lib;
    final sy = scaleY ?? scale;
    final w = math.max(1, (view.width * scale - 1e-3).ceil()), h = math.max(1, (view.height * sy - 1e-3).ceil());
    // Callers map view points to pixels with their own [scale], so the view can't be shrunk or cropped: refuse instead
    // of allocating an unbounded bitmap (8000 px a side, as renderPageBgra).
    if (w > 8000 || h > 8000) throw StateError('renderView: ${w}x$h px is over the 8000 px limit');
    // A [turned] view: PDFium draws the page as displayed, this frame is that turned q quarter turns counter-clockwise
    // (frame x = fa·x + fc·y + fe, frame y = fb·x + fd·y + ff of the displayed point).
    final q = (pdfRotation - rotation) % 4;
    final dw = pdfRotation.isOdd ? height : width, dh = pdfRotation.isOdd ? width : height;
    final (fa, fb, fc, fd, fe, ff) = switch (q) {
      1 => (0.0, -1.0, 1.0, 0.0, 0.0, dw),
      2 => (-1.0, 0.0, 0.0, -1.0, dw, dh),
      3 => (0.0, 1.0, -1.0, 0.0, dh, 0.0),
      _ => (1.0, 0.0, 0.0, 1.0, 0.0, 0.0),
    };
    final bmp = lib.FPDFBitmap_Create(w, h, 1);
    try {
      lib.FPDFBitmap_FillRect(bmp, 0, 0, w, h, 0xFFFFFFFF);
      // 0x01 = FPDF_ANNOT: annotations drawn, as in the page view.
      final m = _e._arenaAlloc<pd.FS_MATRIX>(1);
      if (q != 0) {
        m.ref
          ..a = scale * fa
          ..b = sy * fb
          ..c = scale * fc
          ..d = sy * fd
          ..e = scale * (fe - view.left)
          ..f = sy * (ff - view.top);
      } else {
        m.ref
          ..a = exact ? scale : (width * scale).round() / width
          ..b = 0
          ..c = 0
          ..d = exact ? sy : (height * sy).round() / height
          ..e = exact ? -view.left * scale : -(view.left * scale).roundToDouble()
          ..f = exact ? -view.top * sy : -(view.top * sy).roundToDouble();
      }
      final clip = _e._arenaAlloc<pd.FS_RECTF>(1);
      clip.ref
        ..left = 0
        ..top = 0
        ..right = w.toDouble()
        ..bottom = h.toDouble();
      lib.FPDF_RenderPageBitmapWithMatrix(bmp, handle, m, clip, 0x01);
      final stride = lib.FPDFBitmap_GetStride(bmp);
      final src = lib.FPDFBitmap_GetBuffer(bmp).cast<ffi.Uint8>().asTypedList(stride * h);
      final out = Uint8List(w * h * 4);
      for (var y = 0; y < h; y++) {
        out.setRange(y * w * 4, (y + 1) * w * 4, src, y * stride);
      }
      return (bgra: out, w: w, h: h);
    } finally {
      lib.FPDFBitmap_Destroy(bmp);
    }
  }

  /// View space (top-left origin, y down, displayed page) → page space, as an affine map.
  Affine get viewToPage {
    final (ox, oy) = (origin.dx, origin.dy);
    return switch (rotation) {
      1 => Affine(0, 1, 1, 0, ox, oy),
      2 => Affine(-1, 0, 0, 1, width + ox, oy),
      3 => Affine(0, -1, -1, 0, width + ox, height + oy),
      _ => Affine(1, 0, 0, -1, ox, height + oy),
    };
  }

  /// Text written left-to-right in the *displayed* page with its baseline at view point ([x], [baseline]),
  /// turned [rotation] degrees clockwise about [pivot] (view space). Returns the run's measured width (view points).
  /// [font]: 'sans' (Inter, embedded) | 'serif' (Times) | 'mono' (Courier). Arabic text always uses the embedded
  /// Noto Naskh; text the standard fonts can't encode falls back to Inter.
  /// Add Text in a font-library face (round 11): [fontBytes] is the chosen family / weight / slant
  /// (FontLibrary.faceBytes), embedded under its Nova PostScript name, loaded once per run and [fontKey]; never a
  /// synthetic bold or slant. Right-to-left text is shaped to presentation forms in visual order, as editText writes it.
  /// [anchor]: the point of the run placed at [x] (0 its pen origin, .5 its middle, 1 its right end), from its real width.
  double addViewText(
    String text,
    double x,
    double baseline,
    double size,
    int argb, {
    String font = 'sans',
    bool bold = false,
    bool italic = false,
    double rotation = 0,
    Offset? pivot,
    Uint8List? fontBytes,
    String? fontKey,
    double anchor = 0,
  }) {
    if (text.isEmpty) return 0;
    final lib = _e._lib;
    final own = fontBytes == null ? null : (_e._loaded['library:${fontKey ?? fontBytes.length}'] ??= _e._loadTtf(fontBytes));
    final pick = own != null && own != ffi.nullptr ? (font: own, fakeItalic: false) : _e._pickFont(text, family: font, bold: bold, italic: italic);
    final obj = lib.FPDFPageObj_CreateTextObj(_e.doc, pick.font, size);
    lib.FPDFText_SetText(obj, _e._wide(_rtlChar.hasMatch(text) ? visualOrder(shapeArabic(text)) : text));
    lib.FPDFPageObj_SetFillColor(obj, (argb >> 16) & 0xff, (argb >> 8) & 0xff, argb & 0xff, (argb >> 24) & 0xff);
    // Pen origin → right end of the ink, at the origin before the transform (the advance less the last side bearing).
    final width = math.max(0.0, _e._bounds(obj).right);
    // glyph space (y up) → view (y down) at the baseline → rotated about the pivot → page
    var m = pick.fakeItalic ? Affine.skewX(.21) : Affine.identity;
    m = m.then(Affine(1, 0, 0, -1, x - width * anchor, baseline));
    if (rotation != 0) m = m.then(Affine.rotationAbout(pivot ?? Offset(x, baseline), rotation));
    _transform(obj, m.then(viewToPage));
    lib.FPDFPage_InsertObject(handle, obj);
    dirty = true;
    return width;
  }

  /// BGRA image filling the view-space [box], turned [rotation] degrees clockwise about its centre.
  void addViewImage(Uint8List bgra, int w, int h, Rect box, {double rotation = 0, String? blendMode}) {
    // Image space is the unit square with its top row at y = 1.
    var m = Affine(box.width, 0, 0, -box.height, box.left, box.top + box.height);
    if (rotation != 0) m = m.then(Affine.rotationAbout(box.center, rotation));
    _insertImage(bgra, w, h, m.then(viewToPage), blendMode: blendMode);
  }

  /// Vector path given in view space (shapes, rotated bars). Null colours mean no stroke / no fill.
  void addViewPath(List<(PathVerb, List<Offset>)> ops, {int? strokeArgb, double strokeWidth = 1, int? fillArgb, String? blendMode}) {
    if (ops.isEmpty || (strokeArgb == null && fillArgb == null)) return;
    final lib = _e._lib;
    final v = viewToPage;
    final first = v.apply(ops.first.$2.first);
    final obj = lib.FPDFPageObj_CreateNewPath(first.dx, first.dy);
    for (final (verb, pts) in ops.skip(1)) {
      final q = [for (final pt in pts) v.apply(pt)];
      switch (verb) {
        case PathVerb.move:
          lib.FPDFPath_MoveTo(obj, q[0].dx, q[0].dy);
        case PathVerb.line:
          lib.FPDFPath_LineTo(obj, q[0].dx, q[0].dy);
        case PathVerb.cubic:
          lib.FPDFPath_BezierTo(obj, q[0].dx, q[0].dy, q[1].dx, q[1].dy, q[2].dx, q[2].dy);
        case PathVerb.close:
          lib.FPDFPath_Close(obj);
      }
    }
    if (fillArgb != null) lib.FPDFPageObj_SetFillColor(obj, (fillArgb >> 16) & 0xff, (fillArgb >> 8) & 0xff, fillArgb & 0xff, (fillArgb >> 24) & 0xff);
    if (strokeArgb != null) {
      lib.FPDFPageObj_SetStrokeColor(obj, (strokeArgb >> 16) & 0xff, (strokeArgb >> 8) & 0xff, strokeArgb & 0xff, (strokeArgb >> 24) & 0xff);
      lib.FPDFPageObj_SetStrokeWidth(obj, strokeWidth);
      lib.FPDFPageObj_SetLineCap(obj, pd.FPDF_LINECAP_ROUND);
      lib.FPDFPageObj_SetLineJoin(obj, pd.FPDF_LINEJOIN_ROUND);
    }
    lib.FPDFPath_SetDrawMode(obj, fillArgb != null ? pd.FPDF_FILLMODE_WINDING : pd.FPDF_FILLMODE_NONE, strokeArgb != null ? 1 : 0);
    if (blendMode != null) lib.FPDFPageObj_SetBlendMode(obj, _e._bytes(blendMode));
    lib.FPDFPage_InsertObject(handle, obj);
    dirty = true;
  }

  void _transform(pd.FPDF_PAGEOBJECT obj, Affine m) => _e._lib.FPDFPageObj_Transform(obj, m.a, m.b, m.c, m.d, m.e, m.f);

  /// Resize pages: the page becomes [w]×[h] points (portrait/landscape follows the page as displayed) and its
  /// content is scaled to fit inside [margin], centred, proportions kept. Annotations (links, form fields) keep
  /// their old positions.
  /// Makes the page [w]×[h] points. [orientation]: 0 follows the page, 1 portrait, 2 landscape. [scale]: 0 fits the
  /// content inside [margin] keeping its proportions, 1 stretches it to fill, 2 keeps it at 100 % and centres it.
  /// [zoom] multiplies the chosen scale; [ax] / [ay] (0–1, as displayed: 0 = left / top) anchor the content in the
  /// space that is left (.5 = centred).
  void fitInto(double w, double h, double margin, {int orientation = 0, int scale = 0, double zoom = 1, double ax = .5, double ay = .5}) {
    final lib = _e._lib;
    final landscape = switch (orientation) {
      1 => false,
      2 => true,
      _ => (rotation.isOdd ? height : width) > (rotation.isOdd ? width : height),
    };
    var (tw, th) = landscape == (w > h) ? (w, h) : (h, w); // target as displayed
    if (rotation.isOdd) (tw, th) = (th, tw); // the page's own (unrotated) axes
    final fit = math.min((tw - 2 * margin) / width, (th - 2 * margin) / height);
    final (bx, by) = switch (scale) {
      1 => ((tw - 2 * margin) / width, (th - 2 * margin) / height),
      2 => (1.0, 1.0),
      _ => (fit, fit),
    };
    final sx = bx * zoom, sy = by * zoom;
    // The anchor in the page's own axes (x from the left, y from the bottom), whatever its rotation.
    final (px, py) = switch (rotation % 4) {
      1 => (ay, ax),
      2 => (1 - ax, ay),
      3 => (1 - ay, 1 - ax),
      _ => (ax, 1 - ay),
    };
    final dx = margin + (tw - 2 * margin - width * sx) * px - origin.dx * sx, dy = margin + (th - 2 * margin - height * sy) * py - origin.dy * sy;
    for (var i = 0; i < lib.FPDFPage_CountObjects(handle); i++) {
      lib.FPDFPageObj_Transform(lib.FPDFPage_GetObject(handle, i), sx, 0, 0, sy, dx, dy);
    }
    lib.FPDFPage_SetMediaBox(handle, 0, 0, tw, th);
    lib.FPDFPage_SetCropBox(handle, 0, 0, tw, th);
    dirty = true;
  }

  /// Letterhead / background: [template] (a page of another PDF, see [PdfiumEditor.pageTemplate]) placed *behind*
  /// everything on this page, scaled to the page's width and aligned to its top (stretched when the proportions
  /// already match within 3 %).
  void insertTemplateBehind(PdfTemplate template) {
    final lib = _e._lib;
    final obj = lib.FPDF_NewFormObjectFromXObject(pd.FPDF_XOBJECT.fromAddress(template.handle));
    if (obj == ffi.nullptr) return;
    // In the displayed page (view space, then viewToPage): on a page with /Rotate (turned in Organize, a landscape
    // scan) the band landed on a side edge (audit 2026-11-21).
    final sx = viewWidth / template.width, sy = ((viewHeight / template.height) / sx - 1).abs() < .03 ? viewHeight / template.height : sx;
    final m = Affine(sx, 0, 0, -sy, 0, template.height * sy).then(viewToPage);
    lib.FPDFPageObj_Transform(obj, m.a, m.b, m.c, m.d, m.e, m.f);
    lib.FPDFPage_InsertObjectAtIndex(handle, obj, 0);
    dirty = true;
  }

  /// A BGRA image filling the page *behind* its content (letterhead from a picture).
  void insertImageBehind(Uint8List bgra, int w, int h) {
    final lib = _e._lib;
    final buf = _e._arenaAlloc<ffi.Uint8>(bgra.length);
    buf.asTypedList(bgra.length).setAll(0, bgra);
    final bmp = lib.FPDFBitmap_CreateEx(w, h, pd.FPDFBitmap_BGRA, buf.cast(), w * 4);
    final obj = lib.FPDFPageObj_NewImageObj(_e.doc);
    final pages = _e._arenaAlloc<pd.FPDF_PAGE>(1)..value = handle;
    lib.FPDFImageObj_SetBitmap(pages, 1, obj, bmp);
    lib.FPDFBitmap_Destroy(bmp);
    final ih = viewWidth * h / w; // keep the picture's proportions, full displayed width, from the displayed top
    _e._setMatrix(obj, Affine(viewWidth, 0, 0, -ih, 0, ih).then(viewToPage));
    lib.FPDFPage_InsertObjectAtIndex(handle, obj, 0);
    dirty = true;
  }

  /// Pictures drawn on this page at their own resolution, as BGRA (smaller than [minSide] px on a side skipped).
  /// JPEG pictures on this page that carry EXIF data (camera model, GPS position, capture time): the raw stream
  /// starts a JPEG and has an APP1 "Exif" segment. With [strip], each is re-embedded from its decoded pixels, which
  /// leaves the EXIF block out (the file may grow). Returns how many were found.
  int exifImages({bool strip = false}) {
    final lib = _e._lib;
    var n = 0;
    // Pictures inside form XObjects (stamped or overlaid pages, InDesign exports, a letterhead) count too: they were
    // reported as "0 found" while their GPS position stayed (audit 2026-11-21). PDFium can't rewrite a form's stream,
    // so those are counted, not stripped: the result screen then says how many photos still carry EXIF.
    void visit(pd.FPDF_PAGEOBJECT obj, int depth) {
      final type = lib.FPDFPageObj_GetType(obj);
      if (type == pd.FPDF_PAGEOBJ_FORM && depth < 4) {
        for (var i = 0; i < lib.FPDFFormObj_CountObjects(obj); i++) {
          visit(lib.FPDFFormObj_GetObject(obj, i), depth + 1);
        }
        return;
      }
      if (type != pd.FPDF_PAGEOBJ_IMAGE) return;
      final len = lib.FPDFImageObj_GetImageDataRaw(obj, ffi.nullptr, 0);
      if (len < 16) return;
      final buf = _e._arenaAlloc<ffi.Uint8>(len);
      lib.FPDFImageObj_GetImageDataRaw(obj, buf.cast(), len);
      if (!jpegHasExif(buf.asTypedList(len))) return;
      n++;
      if (!strip || depth > 0) return;
      // The rendered bitmap carries the /SMask or /Mask as alpha (GetBitmap alone drops it: transparency lost);
      // a rotated picture can't be rendered that way and falls back to the colour data.
      final bmp = _maskedBitmap(obj, 16000000, native: true) ?? lib.FPDFImageObj_GetBitmap(obj);
      if (bmp == ffi.nullptr) return;
      final pages = _e._arenaAlloc<pd.FPDF_PAGE>(1)..value = handle;
      lib.FPDFImageObj_SetBitmap(pages, 1, obj, bmp);
      lib.FPDFBitmap_Destroy(bmp);
      dirty = true;
    }

    for (var i = 0; i < lib.FPDFPage_CountObjects(handle); i++) {
      visit(lib.FPDFPage_GetObject(handle, i), 0);
    }
    return n;
  }

  List<({Uint8List bgra, int w, int h})> images({int minSide = 24}) {
    final lib = _e._lib;
    final out = <({Uint8List bgra, int w, int h})>[];
    void visit(pd.FPDF_PAGEOBJECT obj, int depth) {
      final type = lib.FPDFPageObj_GetType(obj);
      if (type == pd.FPDF_PAGEOBJ_FORM && depth < 4) {
        for (var i = 0; i < lib.FPDFFormObj_CountObjects(obj); i++) {
          visit(lib.FPDFFormObj_GetObject(obj, i), depth + 1);
        }
      }
      if (type != pd.FPDF_PAGEOBJ_IMAGE) return;
      // With its /SMask or /Mask applied: FPDFImageObj_GetBitmap alone returns the colour data of a transparent logo or
      // signature without its mask, so it came out as a filled (often black) rectangle.
      final bmp = (depth == 0 ? _maskedBitmap(obj, 16000000, native: true) : null) ?? lib.FPDFImageObj_GetBitmap(obj);
      if (bmp == ffi.nullptr) return;
      try {
        final w = lib.FPDFBitmap_GetWidth(bmp), h = lib.FPDFBitmap_GetHeight(bmp), stride = lib.FPDFBitmap_GetStride(bmp);
        final format = lib.FPDFBitmap_GetFormat(bmp);
        if (w < minSide || h < minSide) return;
        final src = lib.FPDFBitmap_GetBuffer(bmp).cast<ffi.Uint8>().asTypedList(stride * h);
        final bgra = Uint8List(w * h * 4);
        final bpp = switch (format) {
          pd.FPDFBitmap_Gray => 1,
          pd.FPDFBitmap_BGR => 3,
          _ => 4,
        };
        for (var y = 0; y < h; y++) {
          for (var x = 0; x < w; x++) {
            final i = y * stride + x * bpp, o = (y * w + x) * 4;
            if (bpp == 1) {
              bgra[o] = bgra[o + 1] = bgra[o + 2] = src[i];
            } else {
              bgra[o] = src[i];
              bgra[o + 1] = src[i + 1];
              bgra[o + 2] = src[i + 2];
            }
            bgra[o + 3] = format == pd.FPDFBitmap_BGRA ? src[i + 3] : 255;
          }
        }
        out.add((bgra: bgra, w: w, h: h));
      } finally {
        lib.FPDFBitmap_Destroy(bmp);
      }
    }

    for (var i = 0; i < lib.FPDFPage_CountObjects(handle); i++) {
      visit(lib.FPDFPage_GetObject(handle, i), 0);
    }
    return out;
  }

  /// Top-level pictures with where they're drawn (view points) and their pixels as BGRA (for converters).
  /// Pictures with a transparency mask (signatures, stamps, logos) keep it in the alpha channel.
  List<({Rect box, Uint8List bgra, int w, int h})> placedImages({double minSide = 8, int maxPixels = 4000000}) {
    final lib = _e._lib;
    final out = <({Rect box, Uint8List bgra, int w, int h})>[];
    for (var i = 0; i < lib.FPDFPage_CountObjects(handle); i++) {
      final obj = lib.FPDFPage_GetObject(handle, i);
      if (lib.FPDFPageObj_GetType(obj) != pd.FPDF_PAGEOBJ_IMAGE) continue;
      final box = rectToView(_e._bounds(obj));
      if (box.width < minSide || box.height < minSide) continue;
      final bmp = _maskedBitmap(obj, maxPixels) ?? lib.FPDFImageObj_GetBitmap(obj);
      if (bmp == ffi.nullptr) continue;
      try {
        final w = lib.FPDFBitmap_GetWidth(bmp), h = lib.FPDFBitmap_GetHeight(bmp), stride = lib.FPDFBitmap_GetStride(bmp);
        if (w * h > maxPixels || w < 2 || h < 2) continue;
        final format = lib.FPDFBitmap_GetFormat(bmp);
        final bpp = switch (format) {
          pd.FPDFBitmap_Gray => 1,
          pd.FPDFBitmap_BGR => 3,
          _ => 4,
        };
        final src = lib.FPDFBitmap_GetBuffer(bmp).cast<ffi.Uint8>().asTypedList(stride * h);
        final bgra = Uint8List(w * h * 4);
        for (var y = 0; y < h; y++) {
          for (var x = 0; x < w; x++) {
            final s = y * stride + x * bpp, o = (y * w + x) * 4;
            if (bpp == 1) {
              bgra[o] = bgra[o + 1] = bgra[o + 2] = src[s];
            } else {
              bgra[o] = src[s];
              bgra[o + 1] = src[s + 1];
              bgra[o + 2] = src[s + 2];
            }
            bgra[o + 3] = format == pd.FPDFBitmap_BGRA ? src[s + 3] : 255;
          }
        }
        out.add((box: box, bgra: bgra, w: w, h: h));
      } finally {
        lib.FPDFBitmap_Destroy(bmp);
      }
    }
    return out;
  }

  /// The picture [obj] as drawn: its /SMask or /Mask applied (FPDFPageObj_HasTransparency doesn't see those, so every
  /// picture goes this way), at about its own resolution; null when it is rotated. FPDFImageObj_GetRenderedBitmap
  /// renders one pixel per point of the image matrix, so the matrix is scaled up while rendering (this is a
  /// read-only copy of the document) and put back afterwards.
  /// [native]: exactly the picture's own pixel size (extraction); otherwise never below one pixel per point.
  pd.FPDF_BITMAP? _maskedBitmap(pd.FPDF_PAGEOBJECT obj, int maxPixels, {bool native = false}) {
    final lib = _e._lib;
    final m = _e._matrix(obj);
    if (m.b.abs() > 1e-3 || m.c.abs() > 1e-3 || m.a <= 0 || m.d <= 0) return null;
    final px = _e._arenaAlloc<ffi.UnsignedInt>(2);
    if (lib.FPDFImageObj_GetImagePixelSize(obj, px, px + 1) == 0 || px[0] < 2 || px[1] < 2) return null;
    var k = native ? px[0] / m.a : math.max(1.0, px[0] / m.a);
    k = math.min(k, math.sqrt(maxPixels / (m.a * m.d))); // stay within the pixel budget
    _e._setMatrix(obj, Affine(m.a * k, 0, 0, m.d * k, m.e, m.f));
    try {
      final bmp = lib.FPDFImageObj_GetRenderedBitmap(_e.doc, handle, obj);
      return bmp == ffi.nullptr ? null : bmp;
    } finally {
      _e._setMatrix(obj, m);
    }
  }

  /// Rectangles and straight lines drawn on this page (backgrounds, coloured bands, rules, table borders) in view
  /// points and drawing order, for a converter to redraw as editable shapes. A straight line becomes a thin filled
  /// rectangle. Curved or many-sided paths (logos, charts) are only reported by their area in `complex`. Near-white
  /// fills (paper-coloured page backgrounds) are skipped.
  ({List<({Rect box, int? fill, int? stroke, double strokeWidth})> shapes, List<Rect> complex}) vectorShapes({int max = 600}) {
    final lib = _e._lib;
    final shapes = <({Rect box, int? fill, int? stroke, double strokeWidth})>[];
    final complex = <Rect>[];
    final rgba = _e._arenaAlloc<ffi.UnsignedInt>(4);
    final mode = _e._arenaAlloc<ffi.Int>(2);
    final strokeBuf = _e._arenaAlloc<ffi.Float>(1);
    final xy = _e._arenaAlloc<ffi.Float>(2);
    final page = Rect.fromLTWH(0, 0, rotation.isOdd ? height : width, rotation.isOdd ? width : height);
    int? color(bool Function() read) {
      if (!read()) return null;
      final a = rgba[3];
      if (a == 0) return null;
      return a << 24 | rgba[0] << 16 | rgba[1] << 8 | rgba[2];
    }

    void visit(pd.FPDF_PAGEOBJECT obj, Affine outer, int depth) {
      final type = lib.FPDFPageObj_GetType(obj);
      if (type == pd.FPDF_PAGEOBJ_FORM && depth < 4) {
        final m = _e._matrix(obj).then(outer);
        for (var i = 0; i < lib.FPDFFormObj_CountObjects(obj); i++) {
          visit(lib.FPDFFormObj_GetObject(obj, i), m, depth + 1);
        }
        return;
      }
      if (type != pd.FPDF_PAGEOBJ_PATH || shapes.length >= max) return;
      final total = _e._matrix(obj).then(outer);
      Offset view(double x, double y) {
        final p = total.apply(Offset(x, y));
        return toView(p.dx, p.dy);
      }

      final n = lib.FPDFPath_CountSegments(obj);
      if (n <= 0 || lib.FPDFPath_GetDrawMode(obj, mode, mode + 1) == 0) return;
      final fill = mode[0] == pd.FPDF_FILLMODE_NONE ? null : color(() => lib.FPDFPageObj_GetFillColor(obj, rgba, rgba + 1, rgba + 2, rgba + 3) != 0);
      final stroke = mode[1] == 0 ? null : color(() => lib.FPDFPageObj_GetStrokeColor(obj, rgba, rgba + 1, rgba + 2, rgba + 3) != 0);
      if (fill == null && stroke == null) return;
      final scale = math.sqrt((total.a * total.d - total.b * total.c).abs());
      final sw = lib.FPDFPageObj_GetStrokeWidth(obj, strokeBuf) != 0 ? math.max(.25, strokeBuf.value * scale) : 1.0;
      final subpaths = <List<Offset>>[];
      Rect? bounds;
      var curved = false;
      for (var i = 0; i < n; i++) {
        final seg = lib.FPDFPath_GetPathSegment(obj, i);
        final t = lib.FPDFPathSegment_GetType(seg);
        if (lib.FPDFPathSegment_GetPoint(seg, xy, xy + 1) == 0) continue;
        final p = view(xy[0], xy[1]);
        bounds = bounds == null ? Rect.fromPoints(p, p) : bounds.expandToInclude(Rect.fromPoints(p, p));
        curved |= t == pd.FPDF_SEGMENT_BEZIERTO;
        if (t == pd.FPDF_SEGMENT_MOVETO || subpaths.isEmpty) subpaths.add([]);
        subpaths.last.add(p);
      }
      if (curved) {
        if (bounds != null) complex.add(bounds);
        return;
      }
      bool flat(Offset a, Offset b) => (a.dx - b.dx).abs() < .5 || (a.dy - b.dy).abs() < .5;
      for (var pts in subpaths) {
        pts = [
          for (final (i, p) in pts.indexed)
            if (i == 0 || (p - pts[i - 1]).distance > .05) p,
        ];
        if (pts.length > 2 && (pts.last - pts.first).distance < .05) pts.removeLast();
        final box = pts.isEmpty ? null : pts.skip(1).fold(Rect.fromPoints(pts.first, pts.first), (r, p) => r.expandToInclude(Rect.fromPoints(p, p)));
        if (box == null || !box.overlaps(page.inflate(1))) continue;
        if (pts.length == 2 && flat(pts[0], pts[1])) {
          // A rule or a table border: a thin rectangle as thick as the stroke.
          if (stroke != null) shapes.add((box: box.inflate(sw / 2).intersect(page), fill: stroke, stroke: null, strokeWidth: 0));
        } else if (pts.length == 4 && [for (var i = 0; i < 4; i++) flat(pts[i], pts[(i + 1) % 4])].every((f) => f)) {
          final white = fill != null && ((fill >> 16) & 0xff) > 247 && ((fill >> 8) & 0xff) > 247 && (fill & 0xff) > 247;
          if (box.width < .3 && box.height < .3) continue;
          final f = white ? null : fill;
          if (f != null || stroke != null) shapes.add((box: box.intersect(page), fill: f, stroke: stroke, strokeWidth: stroke == null ? 0 : sw));
        } else if (pts.length > 1) {
          complex.add(box);
        }
      }
    }

    for (var i = 0; i < lib.FPDFPage_CountObjects(handle); i++) {
      visit(lib.FPDFPage_GetObject(handle, i), Affine.identity, 0);
    }
    return (shapes: shapes, complex: complex);
  }

  /// Removes every text object (a converter draws the text itself on top of what's left).
  void removeAllText() {
    final lib = _e._lib;
    for (var i = lib.FPDFPage_CountObjects(handle) - 1; i >= 0; i--) {
      final obj = lib.FPDFPage_GetObject(handle, i);
      if (lib.FPDFPageObj_GetType(obj) == pd.FPDF_PAGEOBJ_TEXT && lib.FPDFPage_RemoveObject(handle, obj) != 0) {
        lib.FPDFPageObj_Destroy(obj);
        dirty = true;
      }
    }
  }

  /// Where pictures are drawn on this page, in view points. A form XObject holding pictures counts as one area
  /// (the bounds of objects inside a form are in the form's own space).
  List<Rect> imageBounds({double minSide = 12}) {
    final lib = _e._lib;
    bool holdsImage(pd.FPDF_PAGEOBJECT obj, int depth) => switch (lib.FPDFPageObj_GetType(obj)) {
      pd.FPDF_PAGEOBJ_IMAGE => true,
      pd.FPDF_PAGEOBJ_FORM when depth < 4 => [for (var i = 0; i < lib.FPDFFormObj_CountObjects(obj); i++) i].any((i) => holdsImage(lib.FPDFFormObj_GetObject(obj, i), depth + 1)),
      _ => false,
    };
    return [
      for (var i = 0; i < lib.FPDFPage_CountObjects(handle); i++)
        if (holdsImage(lib.FPDFPage_GetObject(handle, i), 0)) rectToView(_e._bounds(lib.FPDFPage_GetObject(handle, i))),
    ].where((r) => r.width >= minSide && r.height >= minSide).toList();
  }

  /// Round 24: the page's own pictures (top-level image objects), with their object index and view rect.
  List<({int index, Rect view})> pictures({double minSide = 8}) {
    final lib = _e._lib;
    return [
      for (var i = 0; i < lib.FPDFPage_CountObjects(handle); i++)
        if (lib.FPDFPageObj_GetType(lib.FPDFPage_GetObject(handle, i)) == pd.FPDF_PAGEOBJ_IMAGE) (index: i, view: rectToView(_e._bounds(lib.FPDFPage_GetObject(handle, i)))),
    ].where((p) => p.view.width >= minSide && p.view.height >= minSide).toList();
  }

  /// Round 24: moves / scales picture [index] so that its view rect [from] becomes [to]. Only the object's matrix
  /// changes — the image data is neither decoded nor encoded again.
  void transformPicture(int index, Rect from, Rect to) {
    final lib = _e._lib;
    final obj = lib.FPDFPage_GetObject(handle, index);
    if (obj == ffi.nullptr || from.width <= 0 || from.height <= 0) return;
    final a = rectFromView(from), b = rectFromView(to);
    final sx = b.width / a.width, sy = b.height / a.height;
    lib.FPDFPageObj_Transform(obj, sx, 0, 0, sy, b.left - a.left * sx, b.top - a.top * sy);
    dirty = true;
  }

  /// Round 24: the pixels of picture [index] replaced by [bgra] ([w] × [h]); its place and size on the page are kept.
  void replacePicture(int index, Uint8List bgra, int w, int h) {
    final lib = _e._lib;
    final obj = lib.FPDFPage_GetObject(handle, index);
    if (obj == ffi.nullptr || lib.FPDFPageObj_GetType(obj) != pd.FPDF_PAGEOBJ_IMAGE) return;
    final buf = _e._arenaAlloc<ffi.Uint8>(bgra.length);
    buf.asTypedList(bgra.length).setAll(0, bgra);
    final bmp = lib.FPDFBitmap_CreateEx(w, h, pd.FPDFBitmap_BGRA, buf.cast(), w * 4);
    final pages = _e._arenaAlloc<pd.FPDF_PAGE>(1)..value = handle;
    lib.FPDFImageObj_SetBitmap(pages, 1, obj, bmp);
    lib.FPDFBitmap_Destroy(bmp);
    dirty = true;
  }

  void _insertImage(Uint8List bgra, int w, int h, Affine m, {String? blendMode}) {
    final lib = _e._lib;
    final buf = _e._arenaAlloc<ffi.Uint8>(bgra.length);
    buf.asTypedList(bgra.length).setAll(0, bgra);
    final bmp = lib.FPDFBitmap_CreateEx(w, h, pd.FPDFBitmap_BGRA, buf.cast(), w * 4);
    final obj = lib.FPDFPageObj_NewImageObj(_e.doc);
    final pages = _e._arenaAlloc<pd.FPDF_PAGE>(1)..value = handle;
    lib.FPDFImageObj_SetBitmap(pages, 1, obj, bmp);
    lib.FPDFBitmap_Destroy(bmp);
    _e._setMatrix(obj, m);
    if (blendMode != null) lib.FPDFPageObj_SetBlendMode(obj, _e._bytes(blendMode));
    lib.FPDFPage_InsertObject(handle, obj);
    dirty = true;
  }

  /// Invisible text stretched to exactly cover [box] (page space). Used for OCR text layers.
  void addInvisibleText(String text, Rect box, {required bool arabic}) {
    if (box.width <= 0 || box.height <= 0) return;
    final t = _invisibleText(text, arabic: arabic);
    if (t == null) return;
    final lib = _e._lib;
    final (obj, w, h) = t;
    // Map the object's reading direction onto the page so the word reads left-to-right in the *displayed* (rotated)
    // page and exactly covers [box]. PDFium transform: x' = a*x + c*y + e, y' = b*x + d*y + f.  (box.top = min y,
    // box.bottom = max y)
    switch (rotation) {
      case 1: // reading along +Y, text "up" along -X
        lib.FPDFPageObj_Transform(obj, 0, box.height / w, -box.width / h, 0, box.right, box.top);
      case 2: // reading along -X, up along -Y
        lib.FPDFPageObj_Transform(obj, -box.width / w, 0, 0, -box.height / h, box.right, box.bottom);
      case 3: // reading along -Y, up along +X
        lib.FPDFPageObj_Transform(obj, 0, -box.height / w, box.width / h, 0, box.left, box.bottom);
      default:
        lib.FPDFPageObj_Transform(obj, box.width / w, 0, 0, box.height / h, box.left, box.top);
    }
    lib.FPDFPage_InsertObject(handle, obj);
    dirty = true;
  }

  /// An invisible text object of [text] (not on the page yet), its natural bounds moved to the origin, with their width
  /// and height; null when no font writes it.
  (pd.FPDF_PAGEOBJECT, double, double)? _invisibleText(String text, {required bool arabic}) {
    if (text.trim().isEmpty) return null;
    final lib = _e._lib;
    // PDF text is stored in visual order; readers (PDFium, Acrobat) turn right-to-left runs back into reading order
    // when extracting. Written in reading order, an Arabic word comes back reversed and can't be found by search.
    if (arabic) text = visualOrder(text);
    final font = arabic ? _e._arabicLayerFont : _e._helvetica;
    if (font == ffi.nullptr) return null;
    final obj = lib.FPDFPageObj_CreateTextObj(_e.doc, font, 10);
    if (obj == ffi.nullptr) return null;
    if (lib.FPDFText_SetText(obj, _e._wide(text)) == 0) {
      lib.FPDFPageObj_Destroy(obj);
      return null;
    }
    lib.FPDFTextObj_SetTextRenderMode(obj, pd.FPDF_TEXT_RENDERMODE.FPDF_TEXTRENDERMODE_INVISIBLE);
    final b = _e._bounds(obj);
    lib.FPDFPageObj_Transform(obj, 1, 0, 0, 1, -b.left, -b.top);
    return (obj, b.width <= 0 ? 1.0 : b.width, b.height <= 0 ? 1.0 : b.height);
  }

  /// Opaque filled rectangle (page space). Used for whiteout and redaction masks.
  void addRect(Rect r, int argb, {int? strokeArgb, double strokeWidth = 0}) {
    final lib = _e._lib;
    final obj = lib.FPDFPageObj_CreateNewRect(r.left, r.top, r.width, r.height);
    lib.FPDFPageObj_SetFillColor(obj, (argb >> 16) & 0xff, (argb >> 8) & 0xff, argb & 0xff, (argb >> 24) & 0xff);
    if (strokeArgb != null) {
      lib.FPDFPageObj_SetStrokeColor(obj, (strokeArgb >> 16) & 0xff, (strokeArgb >> 8) & 0xff, strokeArgb & 0xff, (strokeArgb >> 24) & 0xff);
      lib.FPDFPageObj_SetStrokeWidth(obj, strokeWidth);
    }
    lib.FPDFPath_SetDrawMode(obj, pd.FPDF_FILLMODE_WINDING, strokeArgb != null ? 1 : 0);
    lib.FPDFPage_InsertObject(handle, obj);
    dirty = true;
  }

  /// Visible text at a baseline position (page space). Latin → embedded Inter, Arabic → Noto Naskh.
  void addText(String text, double x, double baselineY, double size, int argb, {required bool arabic}) {
    if (text.isEmpty) return;
    final lib = _e._lib;
    final font = arabic ? _e._arabicFont : _e._latinFont;
    if (font == ffi.nullptr) throw const PdfNovaFailure(FailureKind.processingFailed, detail: 'font');
    final obj = lib.FPDFPageObj_CreateTextObj(_e.doc, font, size);
    lib.FPDFText_SetText(obj, _e._wide(text));
    lib.FPDFPageObj_SetFillColor(obj, (argb >> 16) & 0xff, (argb >> 8) & 0xff, argb & 0xff, (argb >> 24) & 0xff);
    lib.FPDFPageObj_Transform(obj, 1, 0, 0, 1, x, baselineY);
    lib.FPDFPage_InsertObject(handle, obj);
    dirty = true;
  }

  /// Ink annotation (freehand) with page-space strokes.
  void addInk(List<List<Offset>> strokes, int argb, double width) {
    final lib = _e._lib;
    final annot = lib.FPDFPage_CreateAnnot(handle, pd.FPDF_ANNOT_INK);
    if (annot == ffi.nullptr) return;
    lib.FPDFAnnot_SetColor(annot, pd.FPDFANNOT_COLORTYPE.FPDFANNOT_COLORTYPE_Color, (argb >> 16) & 0xff, (argb >> 8) & 0xff, argb & 0xff, (argb >> 24) & 0xff);
    _e._setBorderWidth(annot, width);
    var bounds = Rect.zero;
    for (final s in strokes) {
      if (s.length < 2) continue;
      final pts = _e._arenaAlloc<pd.FS_POINTF>(s.length);
      for (var i = 0; i < s.length; i++) {
        pts[i].x = s[i].dx;
        pts[i].y = s[i].dy;
        bounds = bounds == Rect.zero ? Rect.fromPoints(s[i], s[i]) : bounds.expandToInclude(Rect.fromPoints(s[i], s[i]));
      }
      lib.FPDFAnnot_AddInkStroke(annot, pts, s.length);
    }
    _e._setRect(annot, bounds.inflate(width));
    lib.FPDFPage_CloseAnnot(annot); // an annotation: the page content is not written again
  }

  /// Markup annotation over text quads (highlight / underline / strikeout).
  void addMarkup(int subtype, List<Rect> rects, int argb) {
    final lib = _e._lib;
    final annot = lib.FPDFPage_CreateAnnot(handle, subtype);
    if (annot == ffi.nullptr) return;
    lib.FPDFAnnot_SetColor(annot, pd.FPDFANNOT_COLORTYPE.FPDFANNOT_COLORTYPE_Color, (argb >> 16) & 0xff, (argb >> 8) & 0xff, argb & 0xff, (argb >> 24) & 0xff);
    var bounds = rects.first;
    for (final r in rects) {
      final q = _e._arenaAlloc<pd.FS_QUADPOINTSF>(1);
      q.ref
        ..x1 = r.left
        ..y1 = r.bottom
        ..x2 = r.right
        ..y2 = r.bottom
        ..x3 = r.left
        ..y3 = r.top
        ..x4 = r.right
        ..y4 = r.top;
      lib.FPDFAnnot_AppendAttachmentPoints(annot, q);
      bounds = bounds.expandToInclude(r);
    }
    _e._setRect(annot, bounds);
    lib.FPDFPage_CloseAnnot(annot); // an annotation: the page content is not written again
  }

  /// Square/circle/line annotations and sticky notes.
  void addShape(int subtype, Rect r, int argb, double width, {String? contents}) {
    final lib = _e._lib;
    final annot = lib.FPDFPage_CreateAnnot(handle, subtype);
    if (annot == ffi.nullptr) return;
    lib.FPDFAnnot_SetColor(annot, pd.FPDFANNOT_COLORTYPE.FPDFANNOT_COLORTYPE_Color, (argb >> 16) & 0xff, (argb >> 8) & 0xff, argb & 0xff, (argb >> 24) & 0xff);
    _e._setBorderWidth(annot, width);
    _e._setRect(annot, r);
    if (contents != null) lib.FPDFAnnot_SetStringValue(annot, _e._bytes('Contents'), _e._wide(contents));
    lib.FPDFPage_CloseAnnot(annot); // an annotation: the page content is not written again
  }

  void setCropBox(Rect r) {
    _e._lib.FPDFPage_SetCropBox(handle, r.left, r.top, r.right, r.bottom);
    dirty = true;
  }

  /// Bakes annotations and form widgets into page content.
  void flatten() {
    _e._lib.FPDFPage_Flatten(handle, pd.FLAT_PRINT);
    dirty = true;
  }

  /// Every object's [spliceSignature] (round 24: the check of a spliced page).
  List<String> spliceSignatures() {
    final lib = _e._lib;
    final tp = lib.FPDFText_LoadPage(handle);
    try {
      return [for (var i = 0; i < lib.FPDFPage_CountObjects(handle); i++) _e._spliceObject(lib.FPDFPage_GetObject(handle, i), tp).sig];
    } finally {
      lib.FPDFText_ClosePage(tp);
    }
  }

  /// Text objects on the page with their page-space bounds and style (for the text editor).
  List<PdfTextObject> textObjects() {
    final lib = _e._lib;
    final textPage = lib.FPDFText_LoadPage(handle);
    try {
      final ti = _TextIndex(_e, textPage);
      final n = lib.FPDFPage_CountObjects(handle);
      final out = <PdfTextObject>[];
      for (var i = 0; i < n; i++) {
        final obj = lib.FPDFPage_GetObject(handle, i);
        if (lib.FPDFPageObj_GetType(obj) != pd.FPDF_PAGEOBJ_TEXT) continue;
        final text = _e._objText(obj, textPage);
        if (text.isEmpty) continue;
        out.add(PdfTextObject(i, text, _e._bounds(obj), _e._textStyle(obj, ti)));
      }
      return out;
    } finally {
      lib.FPDFText_ClosePage(textPage);
    }
  }

  /// The page's text as runs of characters drawn next to each other in one style, with page-space bounds. Unlike
  /// [textObjects], a run ends at a wide gap: many PDFs write text from several columns as one object and only move
  /// the pen ("58 912 279 ⟶ Échéance :"); converters need each part where it is drawn.
  List<PdfTextObject> textRuns() {
    final lib = _e._lib;
    final tp = lib.FPDFText_LoadPage(handle);
    try {
      final ti = _TextIndex(_e, tp);
      final n = lib.FPDFText_CountChars(tp);
      final r = _e._arenaAlloc<pd.FS_RECTF>(1);
      final styles = <int, PdfFontDescriptor>{};
      final out = <PdfTextObject>[];
      final buf = StringBuffer();
      Rect? box, last;
      int? style;
      var size = 0.0;
      void flush() {
        final t = buf.toString().trimRight();
        if (t.trim().isNotEmpty && box != null && style != null) out.add(PdfTextObject(-1, t, box!, styles[style]!));
        buf.clear();
        box = last = null;
        style = null;
      }

      for (var i = 0; i < n; i++) {
        final code = lib.FPDFText_GetUnicode(tp, i);
        if (code == 10 || code == 13) {
          flush();
          continue;
        }
        if (code < 32 || code == 0xFFFE || code == 0xFFFF) continue;
        if (code == 32 || code == 0xA0 || code == 9) {
          if (buf.isNotEmpty) buf.write(' ');
          continue;
        }
        if (lib.FPDFText_GetLooseCharBox(tp, i, r) == 0) continue;
        final c = Rect.fromLTRB(r.ref.left, r.ref.bottom, r.ref.right, r.ref.top); // y up, like [_bounds]
        if (c.width <= 0 && c.height <= 0) continue;
        final obj = lib.FPDFText_GetTextObject(tp, i);
        final key = obj == ffi.nullptr ? (style ?? 0) : obj.address;
        styles.putIfAbsent(key, () => obj == ffi.nullptr ? const PdfFontDescriptor(size: 11, effectiveSize: 11) : _e._textStyle(obj, ti));
        final s = lib.FPDFText_GetFontSize(tp, i);
        if (last != null) {
          final st = styles[key]!, prev = styles[style]!;
          final gap = math.max(c.left - last!.right, last!.left - c.right); // either direction: Arabic runs right to left
          final sameLine = (c.center.dy - last!.center.dy).abs() < math.max(c.height, last!.height) * .5;
          final sameStyle = key == style || (st.baseFont == prev.baseFont && st.fillArgb == prev.fillArgb && (s - size).abs() < .6);
          if (!sameLine || gap > math.max(s, size) * .9 || !sameStyle) flush();
        }
        if (buf.isEmpty) size = s;
        buf.writeCharCode(code);
        box = box == null ? c : box!.expandToInclude(c);
        last = c;
        style = key;
      }
      flush();
      return out;
    } finally {
      lib.FPDFText_ClosePage(tp);
    }
  }

  /// Replaces the text of object #[index] (edit existing text) in a face that matches the original: [editText] with
  /// just the outcome the index-based callers need. Returns true when the replacement was appended as new object(s)
  /// and the caller must remove the original (after all index-based edits on the page); false when the object was
  /// changed in place, or when nothing could write the text (the object is then untouched).
  bool replaceText(int index, String newText, {TextFit fit = TextFit.expand, TextOverrides? overrides}) => editText(index, newText, fit: fit, overrides: overrides).appended;

  /// Re-sets text object #[index] to [newText] keeping its look (SPEC §24–29): size, colour, render mode, matrix
  /// (position, rotation, skew), letter / word spacing, and a face chosen in this order, each step verified by reading
  /// the text back through PDFium (a font that cannot encode a character writes glyph 0 and still reports success):
  ///  (a) the object's own font program when every new rune is drawn with that font somewhere on the page (a subset
  ///      lacks the others) or the font is not embedded, and its licence allows editing (OS/2 fsType) — in place;
  ///  (b) the matching standard-14 face for the Helvetica / Arial, Times and Courier classes (WinAnsi text), which is
  ///      what PDFium renders a non-embedded original with anyway;
  ///  (c) the bundled metric-compatible face of the family (Arial → Liberation Sans, Calibri → Carlito, …);
  ///  (d) the nearest bundled face by class, weight and slant;
  ///  (e) full Inter / Noto Naskh for text outside the bundled Latin subsets; Arabic is shaped to presentation forms
  ///      and written in visual order, PDFium having no shaper.
  /// Spacing: FPDFPage_GenerateContent drops Tc / Tw from every text object of a regenerated page, so a replacement
  /// of letter-spaced text is written one object per glyph at the positions the spacing dictates (and [withPage]
  /// does the same for untouched spaced objects before regenerating). Trade-off: such headings become one object per
  /// letter — the stream grows, and the editor joins them back into one line (groupTextLines) — but they keep their
  /// look, which readers would otherwise lose silently.
  /// [fit] / [overrides] as documented on their types; [maxWidth] (page points) bounds wrapped lines, default the
  /// original box; [linePitch] (page points) is the wrap pitch, default 1.2 × the effective size. [members]: the other
  /// objects of a line drawn word by word (#41): the box is the whole line's, the new words go at [index]'s place and
  /// the caller removes the members; a line drawn glyph by glyph keeps its tracking ([_glyphRunSpacing]). [align]: the
  /// original's alignment in its paragraph (detected by the editor, round 8 #38) — a right-aligned or centred line keeps
  /// its right edge / centre instead of its start. Other objects never move. Returns [TextEdit.failed] when no face could
  /// write it.
  TextEdit editText(
    int index,
    String newText, {
    TextFit fit = TextFit.expand,
    TextOverrides? overrides,
    double? maxWidth,
    double? linePitch,
    List<int> members = const [],
    LineAlign align = LineAlign.left,
  }) {
    final lib = _e._lib;
    final obj = lib.FPDFPage_GetObject(handle, index);
    if (obj == ffi.nullptr || lib.FPDFPageObj_GetType(obj) != pd.FPDF_PAGEOBJ_TEXT || newText.trim().isEmpty) return TextEdit.failed;
    final (own, oldText, coverage) = _inspect(obj);
    // A CID subset of a page set word by word (package:pdf, PDF NOVA's own outputs) has no space glyph: PDFium would write
    // glyph 0 for every space (a box). Such a line is re-set in its own font one object per word, the words spaced as
    // the original was (owner, round 11).
    final ownSpace = _ownHasSpace(own, newText, coverage);
    final gap = ownSpace ? null : _wordGap(own, [index, ...members]);
    final st = members.isEmpty || own.hasSpacing ? own : (_glyphRunSpacing(own, [index, ...members]) ?? own);
    final ov = overrides ?? const TextOverrides();
    final bold = ov.bold ?? st.bold, italic = ov.italic ?? st.italic;
    final argb = ov.argb ?? st.fillArgb;
    final m0 = _e._matrix(obj);
    final k = ov.size == null || st.effectiveSize <= 0 ? 1.0 : ov.size! / st.effectiveSize;
    final box = members.fold(_e._bounds(obj), (Rect b, i) => b.expandToInclude(objectBounds(i)));
    final sx = math.sqrt(m0.a * m0.a + m0.b * m0.b), sy = math.sqrt(m0.c * m0.c + m0.d * m0.d);
    final pitch = linePitch ?? st.effectiveSize * k * 1.2; // a size override changes the pitch with it
    // [dirty] is set only once something is written: a line no face can write leaves the page untouched (it used to be
    // regenerated anyway, and the original could come back altered by the in-place attempt below).
    for (final face in _e._candidates(st, newText, bold: bold, italic: italic, allowOwn: bold == st.bold && italic == st.italic, coverage: coverage)) {
      if (face.own && fit != TextFit.wrap && !st.hasSpacing && ownSpace) {
        // One line in its own font: change the object itself (keeps its z-order). Tried first on a scratch copy, so a
        // font that can't write it never touches the original (restoring it through ToUnicode can lose ligatures and
        // subset glyphs).
        final probe = _textObj(face, st, newText, m0, st.fillArgb, obj);
        lib.FPDFPage_InsertObject(handle, probe);
        final writable = _verify([probe], newText, hide: obj, hideIndex: index);
        _discard([probe]);
        if (!writable) continue; // the same font cannot write it as a new object either
        dirty = true;
        if (lib.FPDFText_SetText(obj, _e._wide(newText)) != 0 && _verify([obj], newText)) {
          var m = _scaled(m0, k);
          _e._setMatrix(obj, m);
          if (fit == TextFit.fit) {
            final w = _e._bounds(obj).width;
            if (w > box.width + .5) _e._setMatrix(obj, m = _scaled(m, math.max(.85, box.width / w)));
          }
          if (argb != st.fillArgb) _e._fill(obj, argb);
          _align([
            [obj],
          ], box, align);
          return TextEdit(false, face.resolution, _e._bounds(obj));
        }
        lib.FPDFText_SetText(obj, _e._wide(oldText)); // best effort: a broken object goes with the original once a fallback is appended
        continue; // the same font cannot write it as a new object either
      }
      final space = face.own ? gap : null;
      final lines = fit == TextFit.wrap && sx * k > 0 ? _wrap(face, st, newText, (maxWidth ?? box.width) / (sx * k), space: space) : [newText];
      var m = _scaled(m0, k);
      if (fit == TextFit.fit) {
        final w = _advance(face, st, newText, space: space) * sx * k;
        if (w > box.width + .5) m = _scaled(m, math.max(.85, box.width / w));
      }
      final perLine = <List<pd.FPDF_PAGEOBJECT>>[];
      for (final (n, line) in lines.indexed) {
        // Line n sits n pitches down the matrix's vertical direction.
        final lm = n == 0 || sy <= 0 ? m : Affine(m.a, m.b, m.c, m.d, m.e - n * pitch * m0.c / sy, m.f - n * pitch * m0.d / sy);
        perLine.add((st.hasSpacing || space != null) && !face.shape ? _glyphObjects(face, st, line, lm, argb, obj, spaceAdvance: space) : [_textObj(face, st, line, lm, argb, obj)]);
      }
      final made = [for (final l in perLine) ...l];
      for (final o in made) {
        lib.FPDFPage_InsertObject(handle, o);
      }
      _align(perLine, box, align);
      if (made.isNotEmpty && _verify(made, lines.join(), hide: obj, hideIndex: index, shaped: face.shape)) {
        dirty = true;
        return TextEdit(true, face.resolution, made.map(_e._bounds).reduce((a, b) => a.expandToInclude(b)), lines: lines.length);
      }
      _discard(made);
    }
    return TextEdit.failed;
  }

  /// Geometry and face of a replacement for text object #[index] before anything is written (live preview and the
  /// inspector's font notice): the natural width of [newText] in the face [editText] would pick, the original box,
  /// free room to its right on the same line and below it, and the pitch of the nearest line. View points. The page
  /// is left as it was.
  TextMeasure measureText(int index, String newText, {TextOverrides? overrides, List<int> members = const []}) {
    final lib = _e._lib;
    final obj = lib.FPDFPage_GetObject(handle, index);
    if (obj == ffi.nullptr || lib.FPDFPageObj_GetType(obj) != pd.FPDF_PAGEOBJ_TEXT) {
      return const TextMeasure(width: 0, height: 0, box: Rect.zero, resolution: FontResolution.failed, spaceRight: 0, spaceBelow: 0);
    }
    final (own, _, coverage) = _inspect(obj);
    final gap = _ownHasSpace(own, newText, coverage) ? null : _wordGap(own, [index, ...members]);
    final st = members.isEmpty || own.hasSpacing ? own : (_glyphRunSpacing(own, [index, ...members]) ?? own); // as [editText] writes it
    final ov = overrides ?? const TextOverrides();
    final bold = ov.bold ?? st.bold, italic = ov.italic ?? st.italic;
    final k = ov.size == null || st.effectiveSize <= 0 ? 1.0 : ov.size! / st.effectiveSize;
    final sx = math.sqrt(st.a * st.a + st.b * st.b), sy = math.sqrt(st.c * st.c + st.d * st.d);
    var res = FontResolution.failed;
    var adv = 0.0;
    if (newText.trim().isNotEmpty) {
      for (final face in _e._candidates(st, newText, bold: bold, italic: italic, allowOwn: bold == st.bold && italic == st.italic, coverage: coverage)) {
        final o = _textObj(face, st, newText, Affine(st.a, st.b, st.c, st.d, st.e, st.f), st.fillArgb, obj);
        lib.FPDFPage_InsertObject(handle, o);
        final ok = _verify([o], newText, hide: obj, hideIndex: index, shaped: face.shape);
        _discard([o]);
        if (ok) {
          res = face.resolution;
          adv = _advance(face, st, newText, space: face.own ? gap : null);
          break;
        }
      }
    }
    final box = rectToView(members.fold(_e._bounds(obj), (Rect b, i) => b.expandToInclude(objectBounds(i))));
    final others = [
      for (final o in textObjects())
        if (o.index != index && !members.contains(o.index)) rectToView(o.bounds),
    ];
    final viewW = rotation.isOdd ? height : width, viewH = rotation.isOdd ? width : height;
    bool overlapsX(Rect r) => r.left < box.right && r.right > box.left;
    final right = [
      for (final r in others)
        if ((r.center.dy - box.center.dy).abs() < box.height / 2 && r.left >= box.right - 1) r.left,
    ];
    final below = [
      for (final r in others)
        if (r.top >= box.bottom - 1 && overlapsX(r)) r,
    ];
    final above = [
      for (final r in others)
        if (r.bottom <= box.top + 1 && overlapsX(r)) r,
    ];
    final pitches = [for (final r in below) r.bottom - box.bottom, for (final r in above) box.bottom - r.bottom].where((p) => p > 1).toList();
    return TextMeasure(
      width: adv * sx * k,
      height: (st.ascent - st.descent) * sy * k,
      box: box,
      resolution: res,
      spaceRight: (right.isEmpty ? viewW : right.reduce(math.min)) - box.right,
      spaceBelow: (below.isEmpty ? viewH : below.map((r) => r.top).reduce(math.min)) - box.bottom,
      linePitch: pitches.isEmpty ? null : pitches.reduce(math.min),
    );
  }

  /// The style a recognised line is written in: the standard face of its class (Helvetica / Times, metric-compatible
  /// with Arial / Times New Roman), which the face chain of [editText] widens to the bundled Liberation faces for Latin
  /// text outside WinAnsi and to Noto Naskh (shaped, visual order) for Arabic.
  static PdfFontDescriptor _recognizedStyle(RecognizedLine l) => PdfFontDescriptor(
    baseFont: l.serif ? (l.bold ? 'Times-Bold' : 'Times-Roman') : (l.bold ? 'Helvetica-Bold' : 'Helvetica'),
    family: l.serif ? 'Times' : 'Helvetica',
    genericClass: l.serif ? 'serif' : 'sans',
    bold: l.bold,
    weight: l.bold ? 700 : 400,
    size: l.size,
    effectiveSize: l.size,
    fillArgb: l.argb | 0xFF000000,
  );

  /// First face that verifiably writes [text] in [st], with its natural advance (text space at [st]'s size).
  (_Face, double)? _recognizedFace(PdfFontDescriptor st, String text, {required bool bold, required bool italic}) {
    for (final face in _e._candidates(st, text, bold: bold, italic: italic, allowOwn: false)) {
      final o = _textObj(face, st, text, Affine.identity, st.fillArgb, null);
      _e._lib.FPDFPage_InsertObject(handle, o);
      final ok = _verify([o], text, shaped: face.shape);
      _discard([o]);
      if (ok) return (face, _advance(face, st, text));
    }
    return null;
  }

  /// Horizontal scale that makes the line's own words, in the face they are written in, as wide as the scan shows them
  /// (bounded to 0.8–1.25 so a poor face guess doesn't distort glyphs). Replacements keep it.
  double _recognizedScale(RecognizedLine l, PdfFontDescriptor st) {
    final r = _recognizedFace(st, l.text, bold: l.bold, italic: l.italic);
    if (r == null || r.$2 <= 0) return 1;
    return (l.box.width / r.$2).clamp(.8, 1.25).toDouble();
  }

  /// Whether [text] is mostly capitals or digits (as tall as capitals).
  static bool _capitals(String text) {
    final cs = [
      for (final r in text.runes)
        if (String.fromCharCode(r).toLowerCase() != String.fromCharCode(r).toUpperCase() || (r >= 48 && r <= 57)) String.fromCharCode(r),
    ];
    return cs.where((c) => c == c.toUpperCase()).length * 2 > cs.length;
  }

  /// Whether word [w] of [line] has a look of its own (round 17: the small italic "opalia" after the big upright
  /// "Aciclovir"): another size, slant or weight, read from at least 3 letters. An edit of it then takes the word's
  /// style; otherwise the line's, read from more letters and so steadier.
  static bool _ownLook(RecognizedLine line, RecognizedLine w) =>
      w.text.runes.where((r) => String.fromCharCode(r).toLowerCase() != String.fromCharCode(r).toUpperCase()).length >= 3 &&
      ((w.size / line.size - 1).abs() > .15 || w.italic != line.italic || w.bold != line.bold);

  /// [measureText] for a recognised [line]: natural width of [newText] (view points) in the face [applyRecognized]
  /// would use, the line's box, and the free room to the page's edges.
  TextMeasure measureRecognized(RecognizedLine line, String newText, {TextOverrides? overrides}) {
    final ov = overrides ?? const TextOverrides();
    final st = _recognizedStyle(line);
    final k = ov.size == null || line.size <= 0 ? 1.0 : ov.size! / line.size;
    final hs = _recognizedScale(line, st);
    final r = newText.trim().isEmpty ? null : _recognizedFace(st, newText, bold: ov.bold ?? line.bold, italic: ov.italic ?? false);
    final viewW = rotation.isOdd ? height : width, viewH = rotation.isOdd ? width : height;
    return TextMeasure(
      width: (r?.$2 ?? 0) * hs * k,
      height: line.size * k * 1.2,
      box: line.box,
      resolution: r?.$1.resolution ?? FontResolution.failed,
      spaceRight: viewW - line.box.right,
      spaceBelow: viewH - line.box.bottom,
    );
  }

  /// Applies an edit of a recognised (OCR) line on a scanned page (SPEC 15/19; round 13: the scan stays the picture):
  /// the [patchRecognized] pieces composed into one image patch drawn 1:1 over the scan. Words of an invisible OCR
  /// layer under the line are removed and the line's (new) words are written there invisibly at their new place, so
  /// search finds what is shown. Nothing happens when nothing changed. Returns the outcome with the new words' page
  /// bounds ([TextEdit.failed]: page untouched, or deleted).
  TextEdit applyRecognized(RecognizedLine line, {String? text, Offset delta = Offset.zero, bool delete = false, TextFit fit = TextFit.fit, TextOverrides? overrides}) {
    final ov = overrides ?? const TextOverrides();
    if (text == null && delta == Offset.zero && !delete && ov.isEmpty) return TextEdit.failed;
    final stale = [
      for (final o in textObjects())
        if (o.style.renderMode == 3 && line.covers(rectToView(o.bounds).center)) o.index,
    ];
    final s = patchRecognized(line, text: text, delta: delta, delete: delete, fit: fit, overrides: ov);
    if (s == null) return TextEdit.failed;
    for (final i in stale.reversed) {
      removeObject(i);
    }
    // A fiftieth of a pixel inside the region: the picture's device rectangle must not grow by a row of float noise
    // when PDFium rounds it outwards (round 16: for some region heights the patch was stretched by one row, which
    // softened every edge in it and shifted the untouched neighbours by up to a pixel).
    final ex = .02 * s.region.width / s.w, ey = .02 * s.region.height / s.h;
    addViewImage(s.composed(), s.w, s.h, Rect.fromLTRB(s.region.left + ex, s.region.top + ey, s.region.right - ex, s.region.bottom - ey));
    if (delete) return TextEdit.failed;
    // The search layer, along the line (sideways and tilted too), one object per word as the scanner writes it: the
    // saved file reopens with the line's words, and a second edit again redraws only the word it changes.
    final tilted = s.uprightTarget != null;
    for (final (t, b) in s.layer.isEmpty ? [(s.words, s.uprightTarget ?? s.target)] : s.layer) {
      addInvisibleTextTurned(t, b, arabic: line.rtl, turns: tilted ? 0 : line.turns % 4, angle: tilted ? line.angle : null);
    }
    return TextEdit(true, s.resolution, rectFromView(s.target), lines: s.lines);
  }

  /// What an edit of a recognised line draws ([applyRecognized] writes it; the editor shows the same pieces, round 16).
  /// The region around the line and its new place is rendered on the scan's own pixel grid (at most ~400 dpi; drawn
  /// back 1:1 there is no resampling and no seam, and a moved letter is the same pixels — the move is snapped to whole
  /// pixels). Only the line's own letters are taken out (borders, rules, underlines and neighbouring lines' letters
  /// stay, [inkAlpha]) and the paper is grown back over them with its grain ([inpaint]): that is [ScanPatch.paper]. The
  /// [ScanPatch.letters] then go over it shifted by the (snapped) delta: a move (no new [text], no [overrides]) keeps
  /// the ORIGINAL letter pixels — same face, size, colour and grain by construction; an edit or restyle typesets the
  /// new words on a scratch page in the line's estimated style (serif / sans, weight, size from the x-height, the
  /// scan's width per em; anchored as the line was aligned) in the sampled ink, blurred to the scan's softness. Works
  /// on rotated pages too (everything is in view points). Null when no face writes the words.
  ScanPatch? patchRecognized(RecognizedLine line, {String? text, Offset delta = Offset.zero, bool delete = false, TextFit fit = TextFit.fit, TextOverrides? overrides}) {
    if (line.angle != null && line.upright != null) return _patchTilted(line, text: text, delta: delta, delete: delete, fit: fit, overrides: overrides);
    // A line printed sideways (round 18): worked out in the frame where it reads left to right, then turned back.
    if (line.turns % 4 != 0) {
      final q = line.turns % 4, vw = rotation.isOdd ? height : width, vh = rotation.isOdd ? width : height;
      return turned(q).patchRecognized(line.framed(vw, vh), text: text, delta: turnVector(q, delta), delete: delete, fit: fit, overrides: overrides)?.unturned(q, vw, vh);
    }
    final ov = overrides ?? const TextOverrides();
    // Light letters on a dark ground (round 18): worked out on inverted pixels, where they are dark ink on light paper,
    // and turned back at the end — a white "Lumia 610" on blue keeps its blue and gets white letters.
    final neg = line.inverted;
    if (neg) line = line.negative;
    if (ov.serif != null && ov.serif != line.serif) line = line.withSerif(ov.serif!); // the class set by hand
    final lib = _e._lib;
    final g = _scanUnder(line.box);
    final step = g == null ? 1 : math.max(1, (g.kx * 72 / 400).ceil());
    final scale = g == null ? 300 / 72 : g.kx / step, sy = g == null ? scale : g.ky / step;
    if (g != null) delta = Offset((delta.dx * scale).round() / scale, (delta.dy * sy).round() / sy);
    final dx = (delta.dx * scale).round(), dy = (delta.dy * sy).round();
    final words = text ?? line.text;
    final retype = !delete && ((text != null && text != line.text) || !ov.isEmpty);
    // Round 17: a change of the words redraws only the words it changes ([editSpan]) in THEIR look; the others keep
    // their scanned pixels — in place before the change, shifted along the line by the change in width after it.
    // Round 21: and only the letters it changes, cut at the scanned glyphs; new letters the line already shows are
    // copies of those glyphs.
    final byWords = retype && ov.size == null && ov.argb == null && ov.bold == null && ov.italic == null && fit != TextFit.wrap && line.words.isNotEmpty && !line.rtl;
    final cut = byWords ? glyphSplit(line, words, _glyphRuns(line, g, scale, sy, neg)) : null;
    if (cut != null) line = cut.line;
    final span = byWords ? editSpan(line, words) : null;
    final clone = span == null || cut == null || !ov.isEmpty ? null : clonePlan(line, span, cut.glyphs, cut.gap); // a face set by hand is typeset
    // A word cut at its glyphs: new letters typeset take the look of the whole word, calibrated on all its letters.
    final whole = cut?.whole, part = whole != null && span != null && span.style >= whole.at && span.style < whole.at + whole.n;
    var shift = 0.0; // view points the words after the change move by
    var back = 0.0; // view points the whole line moves left by, when it grows into a block beside it
    var ink = line.argb; // the new letters' colour
    // The words of the scanned letters the new ones stand for (their look is matched).
    pd.FPDF_PAGEOBJECT? newObj, refObj; // the new words and those scanned words, typeset alike on the scratch page
    var refPlaced = false;
    var refText = line.text;
    double? drawnWidth; // the new words' width as typeset (view points)
    Rect? drawn; // the new words as typeset (view points)
    final newWords = <(int, int, double, double)>[]; // their words: offsets in the new text, typeset left and right
    // The search layer's words with their boxes, at the line's original place ([ScanPatch.layer]).
    var layer = !retype && !delete ? [for (final w in line.words) (w.text, w.box)] : <(String, Rect)>[];
    var grow = 0.0; // what bringing the new letters to the scanned height adds to their width (view points)
    var typeset = line.box; // where the words are laid at the line's original place (they move with the letters)
    var resolution = const FontResolution(FontMatch.exact, FontNotice.none, requested: '', familyUsed: '', psName: '', reason: 'the scanned letters themselves, moved');
    var lineCount = 1;
    final viewW = rotation.isOdd ? height : width, viewH = rotation.isOdd ? width : height;
    PdfiumPage? scratch;
    final scratchIndex = lib.FPDF_GetPageCount(_e.doc);
    try {
      if (span != null) {
        final sp = lib.FPDFPage_New(_e.doc, scratchIndex, viewW, viewH);
        final page = scratch = PdfiumPage._(_e, sp, viewW, viewH, 0, Offset.zero);
        final w = part ? whole.word : line.words[span.style];
        // The word's own size, weight, slant and ink when it has a look of its own; the typeface class stays the line's
        // (read from more letters: a short blurred word of a serif line can pass for sans — round 17, the owner's form).
        final src = _ownLook(line, w)
            ? RecognizedLine(text: w.text, box: w.box, baseline: w.baseline, size: w.size, argb: w.argb, paper: w.paper, bold: w.bold, serif: line.serif, italic: w.italic)
            : line;
        final st = _recognizedStyle(src);
        // Width per em from the words being replaced (or the word an ending is added to) in this face: a word swapped for
        // one as wide takes the same room, and the rest of the line stays where it is.
        final old = part || span.to == span.from ? [w] : line.words.sublist(span.from, span.to);
        final oldFace = _recognizedFace(st, old.map((o) => o.text).join(' '), bold: src.bold, italic: src.italic);
        final oldBox = old.map((o) => o.box).reduce((a, b) => a.expandToInclude(b));
        final hs = oldFace == null || oldFace.$2 <= 0 ? _recognizedScale(src, st) : (oldBox.width / oldFace.$2).clamp(.8, 1.25).toDouble();
        ink = src.argb;
        refText = old.map((o) => o.text).join(' ');
        final after = span.pen && span.from > 0 && span.x == line.words[span.from - 1].box.right; // an added ending
        final x = after ? span.x + .03 * src.size * hs : span.x;
        var newRight = x;
        double? proportional;
        if (clone != null) {
          // Copies of scanned glyphs: their own width and the word's glyph gap, exactly.
          newRight = clone.right + clone.after;
          drawn = Rect.fromLTRB(clone.parts.first.$3, w.box.top, clone.right, w.box.bottom);
          newWords.add((span.at, span.at + span.text.length, drawn.left, drawn.right));
        } else if (span.text.trim().isNotEmpty) {
          final r = _recognizedFace(st, span.text, bold: src.bold, italic: src.italic);
          if (r == null) return null;
          if (!span.pen && oldFace != null) proportional = (r.$2 - (part ? _advance(r.$1, st, line.words.sublist(span.from, span.to).map((o) => o.text).join()) : oldFace.$2)) * hs;
          final o = newObj = page._textObj(r.$1, st, span.text, Affine(hs, 0, 0, -1, x, src.baseline).then(page.viewToPage), 0xFF000000, null);
          lib.FPDFPage_InsertObject(sp, o);
          if (!page._verify([o], span.text, shaped: r.$1.shape)) return null;
          // The scanned words it stands for, typeset alike where they are (placed on the page once the new words are
          // rendered): set against the scan, they show how this scan draws the face.
          if (oldFace != null) refObj = page._textObj(oldFace.$1, st, refText, Affine(hs, 0, 0, -1, oldBox.left, src.baseline).then(page.viewToPage), 0xFF000000, null);
          var b = page.rectToView(_e._bounds(o));
          var pen = x;
          if (!span.pen) {
            // Replacing whole words: the new ink starts where the old ink did.
            final a = page.fromView(0, 0), c = page.fromView(span.x - b.left, 0);
            lib.FPDFPageObj_Transform(o, 1, 0, 0, 1, c.dx - a.dx, c.dy - a.dy);
            pen += span.x - b.left;
            b = b.shift(Offset(span.x - b.left, 0));
          }
          newRight = span.text.trimRight().length < span.text.length ? pen + r.$2 * hs - .03 * src.size * hs : b.right;
          for (final m in RegExp(r'\S+').allMatches(span.text)) {
            newWords.add((span.at + m.start, span.at + m.end, pen + _advance(r.$1, st, span.text.substring(0, m.start)) * hs, pen + _advance(r.$1, st, span.text.substring(0, m.end)) * hs));
          }
          drawn = b;
          drawnWidth = b.width;
          resolution = r.$1.resolution;
        } else {
          newRight = x + span.text.length * .28 * src.size * hs;
        }
        // Whole words replaced: the rest of the line moves by what the new words add or take in this face (their own
        // ink edges would carry the substitute face's side bearings); under a pixel and a half it stays put.
        shift = proportional ?? newRight - span.end;
        if ((shift * scale).abs() < 1.5) shift = 0;
        // The words afterwards (the search layer's box): across, the kept words, the new ones and the shifted ones; down,
        // the letters' band, not the engine's box (which may reach into the line above).
        final parts = [
          for (final w in line.words.take(span.from)) w.box,
          ?drawn,
          for (final w in line.words.skip(span.to)) w.box.shift(Offset(shift, 0)),
        ];
        if (parts.isNotEmpty) {
          final u = parts.reduce((a, b) => a.expandToInclude(b));
          final top = math.max(line.box.top, line.baseline - line.size * .85), bottom = math.min(line.box.bottom, line.baseline + line.size * .25);
          typeset = Rect.fromLTRB(u.left, math.min(top, drawn?.top ?? top), u.right, math.max(bottom, drawn?.bottom ?? bottom));
          // Round 21 (owner: "XX5TECH" ran over the "XBL-LW02" beside it): a line that grows into a block on its rows
          // moves left into the free space before it, as far as that goes (never past the block on its left or the
          // scan's edge); what still doesn't fit is hidden under the block, never drawn over it (below).
          bool row(Rect n) => math.min(n.bottom, line.box.bottom) - math.max(n.top, line.box.top) > .3 * math.min(n.height, line.box.height);
          // (Only text stops it on the right: a sticker or a frame after the words is ground the new letters may take.)
          final right = [for (final n in line.neighbours) if (row(n) && n.left >= line.box.right - 1) n.left - .15 * line.size].fold(viewW, (a, b) => math.min(a, b));
          if (typeset.right > line.box.right && typeset.right > right) {
            final free = _freeBeside(line, g, scale, sy, neg);
            final left = [for (final n in line.neighbours) if (row(n) && n.right <= line.box.left + 1) n.right + .15 * line.size].fold(free.left + .15 * line.size, (a, b) => math.max(a, b));
            back = math.min(typeset.right - right, math.max(0.0, typeset.left - left));
            back = (back * scale).round() / scale;
            typeset = typeset.shift(Offset(-back, 0));
          }
        }
      } else if (retype) {
        // The new words, typeset alone on a scratch page the size of the displayed page, in black: their coverage is what
        // is drawn.
        final sp = lib.FPDFPage_New(_e.doc, scratchIndex, viewW, viewH);
        final page = scratch = PdfiumPage._(_e, sp, viewW, viewH, 0, Offset.zero);
        final st = _recognizedStyle(line);
        final k = ov.size == null || line.size <= 0 ? 1.0 : ov.size! / line.size;
        final hs = _recognizedScale(line, st);
        final r = _recognizedFace(st, words, bold: ov.bold ?? line.bold, italic: ov.italic ?? line.italic);
        if (r == null) return null;
        final face = r.$1;
        final lines = fit == TextFit.wrap ? _wrap(face, st, words, line.box.width / (hs * k)) : [words];
        var f = 1.0;
        if (fit == TextFit.fit) {
          final w = r.$2 * hs * k;
          if (w > line.box.width + .5) f = math.max(.85, line.box.width / w);
        }
        final made = <pd.FPDF_PAGEOBJECT>[];
        final across = <(String, int, double, double)>[]; // each word: its row, left and right
        for (final (n, s) in lines.indexed) {
          final w = _advance(face, st, s) * hs * k * f;
          final x = switch (line.align) {
            LineAlign.left => line.box.left,
            LineAlign.center => line.box.center.dx - w / 2,
            LineAlign.right => line.box.right - w,
          };
          final o = page._textObj(face, st, s, Affine(hs * k * f, 0, 0, -k * f, x, line.baseline + n * line.size * k * 1.2).then(page.viewToPage), 0xFF000000, null);
          lib.FPDFPage_InsertObject(sp, o);
          made.add(o);
          for (final m in RegExp(r'\S+').allMatches(s)) {
            final a = _advance(face, st, s.substring(0, m.start)) * hs * k * f, b = _advance(face, st, s.substring(0, m.end)) * hs * k * f;
            across.add(line.rtl ? (m[0]!, n, x + w - b, x + w - a) : (m[0]!, n, x + a, x + b));
          }
        }
        if (!page._verify(made, lines.join(), shaped: face.shape)) return null;
        final rows = [for (final o in made) page.rectToView(_e._bounds(o))];
        layer = [for (final (t, n, l, r) in across) (t, Rect.fromLTRB(l, rows[n].top, r, rows[n].bottom))];
        typeset = page.rectToView(made.map(_e._bounds).reduce((a, b) => a.expandToInclude(b)));
        resolution = face.resolution;
        lineCount = lines.length;
      }
      final target = typeset.shift(delta);
      // The region: the old box, the words and their new place, and half an em around (borders are told from letters
      // by what carries on).
      final em = line.size;
      var region = Rect.fromLTRB(0, 0, viewW, viewH).intersect((delete ? line.box : line.box.expandToInclude(typeset).expandToInclude(target)).inflate(math.max(4, em * .6)));
      region = _onScanGrid(region, g, scale, sy);
      if (region.isEmpty) return null;
      final px = renderView(region, scale, scaleY: sy, exact: true);
      if (neg) negate(px.bgra);
      Rect toPx(Rect r) => Rect.fromLTRB((r.left - region.left) * scale, (r.top - region.top) * sy, (r.right - region.left) * scale, (r.bottom - region.top) * sy);
      final keep = Uint8List(px.w * px.h);
      final alpha = inkAlpha(px.bgra, px.w, px.h, toPx(line.box), ink: line.argb, paper: line.paper, em: em * scale, hRun: line.rtl ? 6 : 2.2, others: [for (final o in line.touching) toPx(o)], keepOut: keep);
      final before = Uint8List.fromList(px.bgra);
      final halo = math.max(2, (em * scale * .1).round());
      inpaint(px.bgra, px.w, px.h, alpha, paper: line.paper, halo: halo, keep: keep, em: em * scale);
      final Uint8List letters;
      Uint8List? still;
      if (delete) {
        letters = Uint8List(px.w * px.h * 4);
      } else if (span != null) {
        // Each inked pixel's glyph, by the middle of its core (view x): a slanted letter reaching over its neighbour's
        // columns goes, stays or moves whole (round 21: the oblique "5" lost a sliver to the X before it).
        final gl = inkGlyphs(alpha, px.w, px.h);
        double? glyphX(int i) {
          final l = gl.label[i];
          if (l <= 0) return null;
          final (a, b) = gl.spans[l - 1];
          return region.left + (a + b) / 2 / scale;
        }

        var fresh = clone != null
            ? () {
                // The scanned glyphs copied, pixels and all (their soft edges too, a neighbour's not), to their new place.
                final out = Uint8List(px.w * px.h * 4);
                for (final (s0, s1, d) in clone.parts) {
                  final m = Float32List(alpha.length);
                  for (var i = 0; i < alpha.length; i++) {
                    final c = glyphX(i);
                    if (c != null && c >= s0 && c < s1) m[i] = alpha[i];
                  }
                  overLayer(out, px.w, glyphLayer(m, line.argb | 0xFF000000, src: before), dx: ((d - s0) * scale).round());
                }
                return out;
              }()
            : span.text.trim().isEmpty
            ? Uint8List(px.w * px.h * 4)
            : () {
                final t = scratch!.renderView(region, scale, scaleY: sy, exact: true);
                // Calibrated on the scanned letters the new ones stand for (the replaced words, or the word an ending is
                // added to): their own ink colour; then those words typeset alike, rendered and set against the scan,
                // give how this scan draws the face — softness, width, height, baseline, stroke weight — and the new
                // letters get the same (round 17: on the owner's photocopied form a retyped word came out smaller,
                // darker and crisper than the scanned ones beside it).
                // Those letters whole: the line's ink between the middles of the gaps around them (an engine's word box
                // can miss an L's foot or a full stop).
                final ws = line.words;
                final rf = part ? whole.at : (span.to > span.from ? span.from : span.style), rt = part ? whole.at + whole.n : (span.to > span.from ? span.to : span.style + 1);
                final zl = rf > 0 ? (((ws[rf - 1].box.right + ws[rf].box.left) / 2 - region.left) * scale).round() : 0;
                final zr = rt < ws.length ? (((ws[rt - 1].box.right + ws[rt].box.left) / 2 - region.left) * scale).round() : px.w;
                final ref = Float32List(alpha.length);
                for (var y = 0; y < px.h; y++) {
                  for (var x = math.max(0, zl); x < math.min(px.w, zr); x++) {
                    ref[y * px.w + x] = alpha[y * px.w + x];
                  }
                }
                final cores = [
                  for (var i = 0; i < ref.length; i++)
                    if (ref[i] >= .3) i,
                ]..sort((p, q) => ref[q].compareTo(ref[p]));
                if (cores.length >= 20) {
                  final top = cores.sublist(0, math.max(10, cores.length ~/ 5));
                  int ch(int c) => ([for (final i in top) before[i * 4 + c]]..sort())[top.length ~/ 2];
                  ink = 0xFF000000 | (ch(2) << 16) | (ch(1) << 8) | ch(0);
                }
                double lumOf(int c) => .299 * ((c >> 16) & 255) + .587 * ((c >> 8) & 255) + .114 * (c & 255);
                // The scan's coverage is against the line's ink; the new letters are drawn in [ink].
                final k = ((lumOf(line.paper) - lumOf(line.argb)) / math.max(8.0, lumOf(line.paper) - lumOf(ink))).clamp(.5, 2.0);
                final scan = Float32List.fromList([for (final v in ref) (v * k).clamp(0.0, 1.0).toDouble()]);
                final target = softness(ref);
                var a = matchSoftness(alphaOfRender(t.bgra, t.w, t.h), t.w, t.h, target);
                final o = newObj, r = refObj;
                if (o == null || r == null) return glyphLayer(a, ink | 0xFF000000);
                lib.FPDFPage_RemoveObject(scratch.handle, o);
                lib.FPDFPageObj_Destroy(o);
                newObj = null;
                lib.FPDFPage_InsertObject(scratch.handle, r);
                refPlaced = true;
                final tr = scratch.renderView(region, scale, scaleY: sy, exact: true);
                final typed = matchSoftness(alphaOfRender(tr.bgra, tr.w, tr.h), tr.w, tr.h, target);
                final bs = inkBox(scan, px.w, px.h, .35), br = inkBox(typed, tr.w, tr.h, .35), bn = inkBox(a, t.w, t.h, .35);
                if (bs == null || br == null || bn == null) return glyphLayer(a, ink | 0xFF000000);
                final kx = ((bs.$3 - bs.$1) / math.max(1, br.$3 - br.$1)).clamp(.8, 1.25).toDouble();
                // Down, zone by zone (ascenders, x-height, descenders: a substitute face rarely has the scan's
                // proportions), as the reference maps — the new words sit on the same baseline. Across: replacing
                // words, the new ink starts where the scanned ink did; an added ending keeps its place (the letter gap
                // is set below).
                // Lowercase: the densest band of rows is the x-height in both. Capitals: their densest rows are bars and
                // feet, not the same ones in a scan and a crisp rendering — they map by their full height.
                final lower = !_capitals(refText);
                final rows = rowPairs(br, bs, lower ? inkBand(typed, tr.w, tr.h, .35) : null, lower ? inkBand(scan, px.w, px.h, .35) : null);
                final bandS = lower ? inkBand(scan, px.w, px.h, .35) : null;
                // (Letters replaced inside a word: their ink starts where the replaced letters' did.)
                a = mapLayer(a, t.w, t.h, sx: kx, fromX: bn.$1.toDouble(), toX: span.pen ? bn.$1.toDouble() : (part ? (span.x - region.left) * scale : bs.$1.toDouble()), rows: rows);
                // The words after the change move by what the new words add in this face, at the scan's width: by pen
                // advance, as type sets them (ink edges carry side bearings — "notre" → "votre" moved the rest of the
                // line by 2 px).
                grow = (kx - 1) * (span.pen ? drawnWidth ?? 0 : shift);
                final mapped = mapLayer(typed, tr.w, tr.h, sx: kx, fromX: br.$1.toDouble(), toX: bs.$1.toDouble(), rows: rows);
                final band = bandS ?? (bs.$2, bs.$4), bh = band.$2 - band.$1;
                final y0 = band.$1 + (bh * .25).round(), y1 = band.$1 + (bh * .75).round() + 1;
                // Stroke weight needs a few letters to measure: from one or two ("ia" on the owner's photo) the stems are
                // too few and the new letters came out lighter than the scanned ones — the face's own weight stays.
                // Digits are stems too (round 19: "610" → "6100" drew a regular 0 beside the bold scanned digits).
                final few = RegExp(r'[\p{L}\p{N}]', unicode: true).allMatches(refText).length < 3;
                final fit = few ? null : weightFit(mapped, px.w, y0, y1, stemWeight(scan, px.w, y0, y1));
                return glyphLayer(fit == null ? a : reweigh(a, fit.t, thicker: fit.thicker), ink | 0xFF000000);
              }();
        // The line's letters by column: before the change (kept), the changed words (gone), after it (moved along).
        final ws = line.words, n = ws.length;
        double mid(int k) => (ws[k - 1].box.right + ws[k].box.left) / 2;
        final cut1 = span.from == 0 ? double.negativeInfinity : (span.from < n ? mid(span.from) : ws[n - 1].box.right + em);
        final cut2 = span.to >= n ? double.infinity : (span.to > span.from ? mid(span.to) : cut1);
        // An added ending starts a letter gap after the word's real ink, not its OCR box (engines' boxes run loose): the
        // closest approach row by row, so a slanted pair is spaced along its slant.
        var nudge = 0;
        if (clone == null && span.pen && span.from > 0 && span.text.trim().isNotEmpty && span.x == ws[span.from - 1].box.right) {
          final s = line.words[span.style], wsz = _ownLook(line, s) ? s.size : line.size;
          final c1 = ((cut1.isFinite ? cut1 : ws[span.from - 1].box.right + em) - region.left) * scale;
          var gap = 1 << 30;
          for (var y = 0; y < px.h; y++) {
            var right = -1, left = -1;
            for (var x = 0; x < px.w; x++) {
              final i = y * px.w + x;
              if (x < c1 && alpha[i] >= .3) right = x; // a faint foot or serif counts (round 21: "AL." → "ALI.")
              if (left < 0 && fresh[i * 4 + 3] >= 128) left = x;
            }
            if (right >= 0 && left >= 0) gap = math.min(gap, left - right - 1);
          }
          if (gap < 1 << 30) {
            nudge = (.06 * wsz * scale).round() - gap;
            final moved = Uint8List(fresh.length);
            overLayer(moved, px.w, fresh, dx: nudge);
            fresh = moved;
          }
        }
        // The rest of the line moves only for a real change of length: narrower by under 0.3 em (often only the
        // substitute face's metrics), the gap just grows a little; wider by over a tenth of an em, it makes room.
        // Glyphs copied in or letters taken out are measured on the scan itself: the rest follows exactly. (A letter
        // swapped for a copy of about its width still lets the gap take the difference.)
        var move = shift + grow;
        final measured = (clone != null && span.from == span.to) || span.text.isEmpty;
        if ((!measured && (move < 0 ? -move < .3 * em : move < .1 * em)) || (move * scale).abs() < 1.5) move = 0;
        final sx = (move * scale).round() + nudge;
        // The search layer word by word: the kept words where they are, the moved ones where they went, the new ones
        // where their letters were drawn (as typeset, carried onto the drawn ink's extent); one word may be all three.
        var i0 = px.w, i1 = -1;
        for (var i = 0; i < alpha.length; i++) {
          if (fresh[i * 4 + 3] < 128) continue;
          i0 = math.min(i0, i % px.w);
          i1 = math.max(i1, i % px.w);
        }
        final dr = drawn;
        double onInk(double x) => dr == null || dr.width <= 0 || i1 < i0 ? x : region.left + (i0 + (x - dr.left) / dr.width * (i1 + 1 - i0)) / scale;
        final d = words.length - line.text.length, pieces = <(int, int, Rect)>[];
        var c = 0;
        for (final (k, w) in ws.indexed) {
          final i = line.text.indexOf(w.text, c);
          c = i + w.text.length;
          if (k < span.from) pieces.add((i, c, w.box));
          if (k >= span.to) pieces.add((i + d, c + d, w.box.shift(Offset(sx / scale, 0))));
        }
        for (final (a, b, l, r) in newWords) {
          pieces.add((a, b, Rect.fromLTRB(onInk(l), typeset.top, onInk(r), typeset.bottom))); // down: the letters' band
        }
        // The whole line moved left ([back]): every piece of it, kept letters included.
        final bx = (back * scale).round();
        layer = [for (final (t, b) in _wordsOf(words, pieces)) (t, b.shift(Offset(-bx / scale, 0)))];
        if (bx != 0) {
          final f = Uint8List(fresh.length);
          overLayer(f, px.w, fresh, dx: -bx);
          fresh = f;
        }
        final kept = Float32List(alpha.length), gone = Float32List(alpha.length), moved = Float32List(alpha.length);
        for (var i = 0; i < alpha.length; i++) {
          if (alpha[i] == 0) continue;
          final xv = glyphX(i) ?? region.left + (i % px.w + .5) / scale;
          (xv < cut1 || (xv >= cut2 && sx == 0) ? kept : (xv < cut2 ? gone : moved))[i] = alpha[i];
        }
        final movedLayer = glyphLayer(moved, line.argb | 0xFF000000, src: before), keptLayer = glyphLayer(kept, line.argb | 0xFF000000, src: before);
        letters = Uint8List(px.w * px.h * 4);
        overLayer(letters, px.w, keptLayer, dx: -bx);
        overLayer(letters, px.w, movedLayer, dx: sx - bx);
        overLayer(letters, px.w, fresh);
        // New letters past the line's own ground (a white sticker after white digits on blue) carry that ground along.
        final inkNow = line.argb | 0xFF000000;
        groundUnder(px.bgra, px.w, px.h, fresh, paper: line.paper, ink: inkNow, halo: halo, own: alpha);
        if (dx == 0 && dy == 0) {
          // Saved in place: the scan exactly as it was but where the changed words were (and the words after them,
          // moved along) — never the unchanged letters re-laid.
          final s = Uint8List.fromList(before), out = Float32List(alpha.length), stay = Uint8List.fromList(keep);
          for (var i = 0; i < alpha.length; i++) {
            out[i] = gone[i] + moved[i] + (bx != 0 ? kept[i] : 0);
            if (kept[i] > .02 && bx == 0) stay[i] = 1;
          }
          inpaint(s, px.w, px.h, out, paper: line.paper, halo: halo, keep: stay, em: em * scale);
          if (bx != 0) blendLayer(s, px.w, px.h, keptLayer, dx: -bx);
          blendLayer(s, px.w, px.h, movedLayer, dx: sx - bx);
          groundUnder(s, px.w, px.h, fresh, paper: line.paper, ink: inkNow, halo: halo, own: alpha);
          blendLayer(s, px.w, px.h, fresh);
          still = s;
        }
      } else if (retype) {
        final t = scratch!.renderView(region, scale, scaleY: sy, exact: true);
        final ink = (ov.argb == null ? line.argb : (neg ? ~ov.argb! & 0x00FFFFFF : ov.argb!)) | 0xFF000000;
        letters = glyphLayer(matchSoftness(alphaOfRender(t.bgra, t.w, t.h), t.w, t.h, softness(alpha)), ink);
        groundUnder(px.bgra, px.w, px.h, letters, paper: line.paper, ink: ink, halo: halo, own: alpha);
      } else {
        letters = glyphLayer(alpha, line.argb | 0xFF000000, src: before);
      }
      if (retype) {
        // Round 21: a changed line never draws over, or rubs out, a block beside it — outside its own box, the pixels of
        // the other lines' boxes (and a pixel or two around: their letters' soft edges) stay as scanned; a block on its
        // rows stops it at its edge from top to bottom (a line too long for the room is cut there, not run past).
        bool row(Rect n) => math.min(n.bottom, line.box.bottom) - math.max(n.top, line.box.top) > .3 * math.min(n.height, line.box.height);
        final own = toPx(line.box), others = [
          for (final n in line.neighbours)
            if (row(n) && n.left >= line.box.right - 1)
              Rect.fromLTRB(toPx(n).left - 2, -1, px.w + 1.0, px.h + 1.0) // and all past it
            else if (row(n) && n.right <= line.box.left + 1)
              Rect.fromLTRB(-1, -1, toPx(n).right + 2, px.h + 1.0)
            else
              toPx(n).inflate(2),
        ];
        for (var y = 0; y < px.h; y++) {
          for (var x = 0; x < px.w; x++) {
            final c = Offset(x + .5, y + .5);
            if (own.contains(c) || !others.any((o) => o.contains(c))) continue;
            final i = y * px.w + x;
            px.bgra.setRange(i * 4, i * 4 + 4, before, i * 4);
            if (still != null) still.setRange(i * 4, i * 4 + 4, before, i * 4);
            final sx0 = x - dx, sy0 = y - dy; // the letter pixel that lands here
            if (sx0 >= 0 && sy0 >= 0 && sx0 < px.w && sy0 < px.h) letters[(sy0 * px.w + sx0) * 4 + 3] = 0;
          }
        }
      }
      if (neg) {
        negate(px.bgra);
        negate(letters);
        if (still != null) negate(still);
      }
      return ScanPatch(region: region, w: px.w, h: px.h, paper: px.bgra, letters: letters, delta: delta, dx: dx, dy: dy, target: target, words: words, resolution: resolution, lines: lineCount, still: still, layer: [for (final (t, b) in layer) (t, b.shift(delta))]);
    } finally {
      if (refObj != null && !refPlaced) lib.FPDFPageObj_Destroy(refObj);
      if (scratch != null) {
        lib.FPDF_ClosePage(scratch.handle);
        lib.FPDFPage_Delete(_e.doc, scratchIndex);
      }
    }
  }

  /// The words of [text] with their boxes, each the union of the [pieces] (offsets in [text], box) it overlaps; empty
  /// when a word has none.
  static List<(String, Rect)> _wordsOf(String text, List<(int, int, Rect)> pieces) {
    final out = <(String, Rect)>[];
    for (final m in RegExp(r'\S+').allMatches(text)) {
      Rect? box;
      for (final (a, b, r) in pieces) {
        if (a < m.end && b > m.start) box = box?.expandToInclude(r) ?? r;
      }
      if (box == null) return const [];
      out.add((m[0]!, box));
    }
    return out;
  }

  /// Each word of [line]: its glyphs as the scan shows them, the runs of columns with the line's ink (view x, left to
  /// right) between the middles of the gaps to its neighbours ([glyphSplit]). [neg]: the line is light on dark (its
  /// pixels are inverted first, as [patchRecognized] works).
  List<List<(double, double)>> _glyphRuns(RecognizedLine line, ({Rect box, double kx, double ky})? g, double scale, double sy, bool neg) {
    final em = line.size, viewW = rotation.isOdd ? height : width, viewH = rotation.isOdd ? width : height;
    final region = _onScanGrid(Rect.fromLTRB(0, 0, viewW, viewH).intersect(line.box.inflate(math.max(4, em * .6))), g, scale, sy);
    if (region.isEmpty) return const [];
    final px = renderView(region, scale, scaleY: sy, exact: true);
    if (neg) negate(px.bgra);
    Rect toPx(Rect r) => Rect.fromLTRB((r.left - region.left) * scale, (r.top - region.top) * sy, (r.right - region.left) * scale, (r.bottom - region.top) * sy);
    final alpha = inkAlpha(px.bgra, px.w, px.h, toPx(line.box), ink: line.argb, paper: line.paper, em: em * scale, others: [for (final o in line.touching) toPx(o)]);
    // Glyphs ([inkGlyphs]); pieces of one letter stacked over each other (an i's dot, a colon) join. A glyph at the edge
    // of the scan may be cut by it and is no glyph (a copy would be a sliver: the owner's form ends in a cut-off "v").
    final edge = g?.box ?? region, margin = em * .3 * scale;
    final glyphs = [
      for (final s in inkGlyphs(alpha, px.w, px.h).reach)
        if (s.$2 > s.$1 && region.left + s.$1 / scale - edge.left > margin / scale && edge.right - region.left - s.$2 / scale > margin / scale) s,
    ]..sort((a, b) => a.$1.compareTo(b.$1));
    final merged = <(int, int)>[];
    for (final g in glyphs) {
      final last = merged.isEmpty ? null : merged.last;
      if (last != null && math.min(last.$2, g.$2) - math.max(last.$1, g.$1) > .5 * math.min(last.$2 - last.$1, g.$2 - g.$1)) {
        merged.last = (last.$1, math.max(last.$2, g.$2));
      } else {
        merged.add(g);
      }
    }
    final ws = line.words;
    return [
      for (final (k, wd) in ws.indexed)
        () {
          final lo = k > 0 ? (ws[k - 1].box.right + wd.box.left) / 2 : double.negativeInfinity;
          final hi = k < ws.length - 1 ? (wd.box.right + ws[k + 1].box.left) / 2 : double.infinity;
          return [
            for (final (a, b) in merged)
              if (region.left + (a + b) / 2 / scale >= lo && region.left + (a + b) / 2 / scale < hi) (region.left + a / scale, region.left + b / scale),
          ];
        }(),
    ];
  }

  /// The free space on [line]'s rows (view x): from its box out to the first column, each way, holding anything but
  /// its paper — another block's ink, a border, the edge of a label — or to the scan's edges (round 21: a line an edit
  /// makes longer may move into it). [neg]: light on dark (the pixels are inverted first).
  ({double left, double right}) _freeBeside(RecognizedLine line, ({Rect box, double kx, double ky})? g, double scale, double sy, bool neg) {
    final viewW = rotation.isOdd ? height : width, viewH = rotation.isOdd ? width : height;
    final b = line.box, inset = b.height * .1;
    final strip = _onScanGrid(Rect.fromLTRB(0, 0, viewW, viewH).intersect(Rect.fromLTRB(g?.box.left ?? 0, b.top + inset, g?.box.right ?? viewW, b.bottom - inset)), g, scale, sy);
    if (strip.isEmpty) return (left: b.left, right: b.right);
    final px = renderView(strip, scale, scaleY: sy, exact: true);
    if (neg) negate(px.bgra);
    double l(int c) => .299 * ((c >> 16) & 255) + .587 * ((c >> 8) & 255) + .114 * (c & 255);
    final paper = l(line.paper), need = .5 * (paper - l(line.argb)).abs();
    bool clear(int x) {
      for (var y = 0; y < px.h; y++) {
        final o = (y * px.w + x) * 4;
        if (((.299 * px.bgra[o + 2] + .587 * px.bgra[o + 1] + .114 * px.bgra[o]) - paper).abs() > need) return false;
      }
      return true;
    }

    var x0 = ((b.left - line.size * .1 - strip.left) * scale).floor().clamp(0, px.w - 1), x1 = ((b.right + line.size * .1 - strip.left) * scale).ceil().clamp(0, px.w - 1);
    while (x0 > 0 && clear(x0 - 1)) {
      x0--;
    }
    while (x1 < px.w - 1 && clear(x1 + 1)) {
      x1++;
    }
    return (left: strip.left + x0 / scale, right: strip.left + (x1 + 1) / scale);
  }

  /// [region] grown to whole pixels of the scan [g] (at [scale] × [sy] pixels per point), within it.
  static Rect _onScanGrid(Rect region, ({Rect box, double kx, double ky})? g, double scale, double sy) {
    if (g == null) return region;
    double snap(double v, double o, double k, bool up) {
      final t = (v - o) * k;
      return o + (up ? (t - 1e-6).ceil() : (t + 1e-6).floor()) / k;
    }

    return Rect.fromLTRB(snap(region.left, g.box.left, scale, false), snap(region.top, g.box.top, sy, false), snap(region.right, g.box.left, scale, true), snap(region.bottom, g.box.top, sy, true)).intersect(g.box);
  }

  /// [patchRecognized] for a line tilted off its quarter turn (round 18, [RecognizedLine.angle]): the scan around it is
  /// resampled upright onto a scratch page (one picture, as a scan is), the edit is worked out there as on a level
  /// line, and only the pixels the edit changes are resampled back onto the scan's grid — every other pixel of the
  /// patch is the scan's own, exactly.
  ScanPatch? _patchTilted(RecognizedLine line, {String? text, required Offset delta, required bool delete, required TextFit fit, TextOverrides? overrides}) {
    final lib = _e._lib;
    final a = line.angle!, up = line.upright!, em = line.size;
    final viewW = rotation.isOdd ? height : width, viewH = rotation.isOdd ? width : height;
    final g = _scanUnder(line.box);
    final step = g == null ? 1 : math.max(1, (g.kx * 72 / 400).ceil());
    final scale = g == null ? 300 / 72 : g.kx / step, sy = g == null ? scale : g.ky / step;
    final sc = (scale + sy) / 2; // pixels per point of the upright frame
    if (g != null) delta = Offset((delta.dx * scale).round() / scale, (delta.dy * sy).round() / sy);
    final du = uprightPoint(delta, a);
    // The upright crop: the line, its new place, room for longer words and the half em the region takes around.
    final c0 = up.expandToInclude(up.shift(du)).inflate(em * 1.5);
    final cw = ((c0.width + math.max(4 * em, up.width * .6)) * sc).ceil(), ch = (c0.height * sc).ceil();
    final o = c0.topLeft, crop = Rect.fromLTWH(o.dx, o.dy, cw / sc, ch / sc);
    final src = _onScanGrid(Rect.fromLTRB(0, 0, viewW, viewH).intersect(unuprightBox(crop, a).inflate(2 / sc)), g, scale, sy);
    if (src.isEmpty) return null;
    final s0 = renderView(src, scale, scaleY: sy, exact: true);
    final upPx = warpPixels(s0.bgra, s0.w, s0.h, cw, ch, (x, y) {
      final v = unuprightPoint(Offset(o.dx + x / sc, o.dy + y / sc), a);
      return Offset((v.dx - src.left) * scale, (v.dy - src.top) * sy);
    });
    Rect flatRect(Rect view) => uprightBox([view.topLeft, view.topRight, view.bottomRight, view.bottomLeft], a).shift(-o);
    RecognizedLine flat(RecognizedLine l) => RecognizedLine(
      text: l.text,
      box: l.upright == null ? flatRect(l.box) : l.upright!.shift(-o),
      baseline: l.baseline - o.dy,
      size: l.size,
      argb: l.argb,
      paper: l.paper,
      bold: l.bold,
      serif: l.serif,
      italic: l.italic,
      inverted: l.inverted,
      rtl: l.rtl,
      order: l.order,
      neighbours: [for (final n in l.neighbours) n.shift(-o)],
      words: [for (final w in l.words) flat(w)],
    );
    final index = lib.FPDF_GetPageCount(_e.doc);
    final sp = lib.FPDFPage_New(_e.doc, index, crop.width, crop.height);
    try {
      final flatPage = PdfiumPage._(_e, sp, crop.width, crop.height, 0, Offset.zero);
      final ex = .02 / sc;
      flatPage.addViewImage(upPx, cw, ch, Rect.fromLTRB(ex, ex, crop.width - ex, crop.height - ex));
      final fl = flat(line);
      final f = flatPage.patchRecognized(fl, text: text, delta: du, delete: delete, fit: fit, overrides: overrides);
      if (f == null) return null;
      // The scratch page's scan grid, as the edit there used it.
      final fg = flatPage._scanUnder(fl.box);
      final fstep = fg == null ? 1 : math.max(1, (fg.kx * 72 / 400).ceil());
      final fs = fg == null ? 300 / 72 : fg.kx / fstep, fsy = fg == null ? fs : fg.ky / fstep;
      final was = flatPage.renderView(f.region, fs, scaleY: fsy, exact: true).bgra; // what the edit started from
      // Back on the scan's grid: the scan as it is, but where the edit changed pixels (and a pixel around them).
      final region = _onScanGrid(Rect.fromLTRB(0, 0, viewW, viewH).intersect(unuprightBox(f.region.shift(o), a).inflate(1 / sc)), g, scale, sy);
      if (region.isEmpty) return null;
      final scan = renderView(region, scale, scaleY: sy, exact: true);
      final w = scan.w, h = scan.h;
      Offset at(double x, double y) {
        final u = uprightPoint(Offset(region.left + x / scale, region.top + y / sy), a) - o;
        return Offset((u.dx - f.region.left) * fs, (u.dy - f.region.top) * fsy);
      }

      final inside = Uint8List(w * h);
      for (var y = 0; y < h; y++) {
        for (var x = 0; x < w; x++) {
          final p = at(x + .5, y + .5);
          if (p.dx >= 0 && p.dy >= 0 && p.dx <= f.w && p.dy <= f.h) inside[y * w + x] = 1;
        }
      }
      Uint8List changed(Uint8List now) {
        final m = Uint8List(f.w * f.h * 4);
        for (var y = 0; y < f.h; y++) {
          for (var x = 0; x < f.w; x++) {
            final i = (y * f.w + x) * 4;
            if (now[i] == was[i] && now[i + 1] == was[i + 1] && now[i + 2] == was[i + 2]) continue;
            for (var yy = math.max(0, y - 1); yy <= math.min(f.h - 1, y + 1); yy++) {
              for (var xx = math.max(0, x - 1); xx <= math.min(f.w - 1, x + 1); xx++) {
                m[(yy * f.w + xx) * 4 + 3] = 255;
              }
            }
          }
        }
        return m;
      }

      Uint8List back(Uint8List now) {
        final px = warpPixels(now, f.w, f.h, w, h, at), m = warpPixels(changed(now), f.w, f.h, w, h, at);
        final out = Uint8List.fromList(scan.bgra);
        for (var i = 0; i < w * h; i++) {
          final k = inside[i] == 0 ? 0.0 : m[i * 4 + 3] / 255;
          if (k == 0) continue;
          for (var c = 0; c < 3; c++) {
            out[i * 4 + c] = (out[i * 4 + c] * (1 - k) + px[i * 4 + c] * k).round();
          }
        }
        return out;
      }

      final letters = warpPixels(f.letters, f.w, f.h, w, h, at, layer: true);
      for (var i = 0; i < w * h; i++) {
        if (inside[i] == 0) letters[i * 4 + 3] = 0;
      }
      final ut = f.target.shift(o);
      return ScanPatch(
        region: region,
        w: w,
        h: h,
        paper: back(f.paper),
        letters: letters,
        still: f.still == null ? null : back(f.still!),
        delta: delta,
        dx: (delta.dx * scale).round(),
        dy: (delta.dy * sy).round(),
        target: unuprightBox(ut, a),
        words: f.words,
        resolution: f.resolution,
        lines: f.lines,
        uprightTarget: ut,
        layer: [for (final (t, b) in f.layer) (t, b.shift(o))],
      );
    } finally {
      lib.FPDF_ClosePage(sp);
      lib.FPDFPage_Delete(_e.doc, index);
    }
  }

  /// The scan under [box]: the largest upright picture covering it, with its box (view points) and pixels per point
  /// across ([kx]) and down ([ky]); null when there is none.
  ({Rect box, double kx, double ky})? _scanUnder(Rect box) {
    final lib = _e._lib;
    ({Rect box, double kx, double ky})? best;
    final px = _e._arenaAlloc<ffi.UnsignedInt>(2);
    for (var i = 0; i < lib.FPDFPage_CountObjects(handle); i++) {
      final obj = lib.FPDFPage_GetObject(handle, i);
      if (lib.FPDFPageObj_GetType(obj) != pd.FPDF_PAGEOBJ_IMAGE) continue;
      final m = _e._matrix(obj);
      if (m.b.abs() > 1e-3 || m.c.abs() > 1e-3 || m.a <= 0 || m.d <= 0) continue;
      final v = rectToView(_e._bounds(obj));
      if (!v.inflate(.5).contains(box.topLeft) || !v.inflate(.5).contains(box.bottomRight)) continue;
      if (lib.FPDFImageObj_GetImagePixelSize(obj, px, px + 1) == 0 || px[0] < 2 || px[1] < 2) continue;
      // Pixels per page point across / down; a page displayed on its side swaps them (round 16: rotated scans).
      final sx = px[0] / m.a, sy = px[1] / m.d;
      if (best == null || v.width * v.height > best.box.width * best.box.height) best = (box: v, kx: rotation.isOdd ? sy : sx, ky: rotation.isOdd ? sx : sy);
    }
    return best;
  }

  /// Style, current text and the page-wide rune coverage of the font of [obj].
  (PdfFontDescriptor, String, Set<int>?) _inspect(pd.FPDF_PAGEOBJECT obj) {
    final lib = _e._lib;
    final tp = lib.FPDFText_LoadPage(handle);
    try {
      final ti = _TextIndex(_e, tp);
      final st = _e._textStyle(obj, ti);
      return (st, _e._objText(obj, tp), ti.runes[st.fontHandle]);
    } finally {
      lib.FPDFText_ClosePage(tp);
    }
  }

  /// Shifts each line of a replacement so it keeps the original's [align]ment within [box] (page space): right edges
  /// or centres meet along the displayed page's horizontal axis. Left alignment needs nothing (lines start at the origin).
  void _align(List<List<pd.FPDF_PAGEOBJECT>> lines, Rect box, LineAlign align) {
    if (align == LineAlign.left) return;
    final want = rectToView(box);
    for (final objs in lines.where((l) => l.isNotEmpty)) {
      final got = rectToView(objs.map(_e._bounds).reduce((a, b) => a.expandToInclude(b)));
      final dx = align == LineAlign.right ? want.right - got.right : want.center.dx - got.center.dx;
      final a = fromView(0, 0), b = fromView(dx, 0);
      for (final o in objs) {
        _e._lib.FPDFPageObj_Transform(o, 1, 0, 0, 1, b.dx - a.dx, b.dy - a.dy);
      }
    }
  }

  /// The tracking of a line drawn one object per glyph ([indices], left to right: PDF NOVA's own letter-spaced
  /// rewrites, some generators), which no single object can tell: [st] with the Tc its glyph origins show beyond the
  /// advances (median gap) and the Tw that makes a word gap come out as drawn, page points. Null when the objects are
  /// not single glyphs or the spacing is too small to matter ([PdfFontDescriptor.hasSpacing]).
  PdfFontDescriptor? _glyphRunSpacing(PdfFontDescriptor st, List<int> indices) {
    final sx = math.sqrt(st.a * st.a + st.b * st.b);
    if (sx <= 0 || st.fontHandle == 0 || indices.length < 3) return null;
    final byIndex = {for (final o in textObjects()) o.index: o};
    final glyphs = [for (final i in indices) byIndex[i]].nonNulls.toList();
    if (glyphs.length != indices.length || glyphs.any((o) => o.text.trim().runes.length != 1)) return null;
    final ux = st.a / sx, uy = st.b / sx;
    double along(PdfTextObject o) => o.style.baselineX * ux + o.style.baselineY * uy;
    glyphs.sort((p, q) => along(p).compareTo(along(q)));
    final font = pd.FPDF_FONT.fromAddress(st.fontHandle);
    double advance(int rune) => _e._glyphWidth(font, rune, st.size) * sx;
    final gaps = [for (var i = 1; i < glyphs.length; i++) along(glyphs[i]) - along(glyphs[i - 1]) - advance(glyphs[i - 1].text.trim().runes.first)];
    double median(List<double> v) => (v..sort())[v.length ~/ 2];
    final tc = median([...gaps]);
    final words = [for (final g in gaps) if (g > tc + st.effectiveSize * .15) g];
    final tw = words.isEmpty ? 0.0 : median(words) - 2 * tc - advance(32);
    final spaced = st.withSpacing(tc, tw);
    return spaced.hasSpacing ? spaced : null;
  }

  static Affine _scaled(Affine m, double k) => k == 1 ? m : Affine(m.a * k, m.b * k, m.c * k, m.d * k, m.e, m.f);

  /// A new text object in [face] at [st]'s size, paint and render mode (copied from [like], else filled) with matrix [m].
  pd.FPDF_PAGEOBJECT _textObj(_Face face, PdfFontDescriptor st, String text, Affine m, int argb, pd.FPDF_PAGEOBJECT? like) {
    final lib = _e._lib;
    final n = lib.FPDFPageObj_CreateTextObj(_e.doc, face.font, st.size);
    lib.FPDFText_SetText(n, _e._wide(face.shape ? visualOrder(_e.shapedFor(face.font, text)) : text));
    _e._fill(n, argb);
    if (like != null) lib.FPDFTextObj_SetTextRenderMode(n, lib.FPDFTextObj_GetTextRenderMode(like)); // invisible OCR layers stay invisible
    if (st.stroked) {
      final s = st.strokeArgb ?? argb;
      lib.FPDFPageObj_SetStrokeColor(n, (s >> 16) & 0xff, (s >> 8) & 0xff, s & 0xff, (s >> 24) & 0xff);
      lib.FPDFPageObj_SetStrokeWidth(n, st.strokeWidth);
    }
    _e._setMatrix(n, face.fakeItalic ? Affine.skewX(.21).then(m) : m);
    return n;
  }

  /// One text object per glyph of [line] — per WORD when only the word spacing matters (justified paragraphs: Tc is
  /// nil, Word's Tw carries the justification) — each at the advance the original's Tc / Tw dictate (text space along
  /// the baseline, mapped through [m]), so the spacing survives content regeneration without turning every letter
  /// into an object (owner, round 11 item 8). Whitespace draws nothing.
  List<pd.FPDF_PAGEOBJECT> _glyphObjects(_Face face, PdfFontDescriptor st, String line, Affine m, int argb, pd.FPDF_PAGEOBJECT like, {double? spaceAdvance}) {
    final sx = math.sqrt(st.a * st.a + st.b * st.b);
    final tc = sx > 0 ? st.charSpacing / sx : 0.0, tw = sx > 0 ? st.wordSpacing / sx : 0.0;
    final perWord = tc.abs() < .15 / math.max(sx, 1e-6);
    final out = <pd.FPDF_PAGEOBJECT>[];
    var x = 0.0;
    final word = StringBuffer();
    var wordX = 0.0;
    void flush() {
      if (word.isNotEmpty) out.add(_textObj(face, st, word.toString(), Affine(m.a, m.b, m.c, m.d, m.e + m.a * wordX, m.f + m.b * wordX), argb, like));
      word.clear();
    }

    for (final r in line.runes) {
      final space = r == 32 || r == 0xA0;
      if (space) {
        flush();
      } else if (perWord) {
        if (word.isEmpty) wordX = x;
        word.writeCharCode(r);
      } else {
        out.add(_textObj(face, st, String.fromCharCode(r), Affine(m.a, m.b, m.c, m.d, m.e + m.a * x, m.f + m.b * x), argb, like));
      }
      x += (r == 32 && spaceAdvance != null ? spaceAdvance : _e._glyphWidth(face.font, r, st.size)) + tc + (r == 32 ? tw : 0);
    }
    flush();
    return out;
  }

  /// Advance of [text] in [face] at [st]'s size, text-space units (× the matrix's horizontal scale = page points),
  /// including the original's letter / word spacing when known (between glyphs, not after the last one).
  double _advance(_Face face, PdfFontDescriptor st, String text, {double? space}) {
    final sx = math.sqrt(st.a * st.a + st.b * st.b);
    final tc = st.hasSpacing && sx > 0 ? st.charSpacing / sx : 0.0, tw = st.hasSpacing && sx > 0 ? st.wordSpacing / sx : 0.0;
    var x = 0.0;
    for (final r in (face.shape ? _e.shapedFor(face.font, text) : text).runes) {
      x += (r == 32 && space != null ? space : _e._glyphWidth(face.font, r, st.size)) + tc + (r == 32 ? tw : 0);
    }
    return x == 0 ? 0 : x - tc; // no letter spacing after the last glyph: Fit compares what is drawn with the box
  }

  /// Greedy word wrap of [text] to [maxAdvance] text-space units; explicit line breaks are kept.
  List<String> _wrap(_Face face, PdfFontDescriptor st, String text, double maxAdvance, {double? space}) {
    final out = <String>[];
    for (final para in text.split('\n')) {
      var line = '';
      for (final word in para.split(' ')) {
        if (word.isEmpty) continue;
        final t = line.isEmpty ? word : '$line $word';
        if (line.isNotEmpty && _advance(face, st, t, space: space) > maxAdvance) {
          out.add(line);
          line = word;
        } else {
          line = t;
        }
      }
      if (line.isNotEmpty) out.add(line);
    }
    return out.isEmpty ? [text] : out;
  }

  /// Reads [objs] back through a fresh text page: what PDFium extracts must be [intended] (whitespace and Arabic
  /// presentation forms aside). Catches fonts that silently wrote glyph 0 for characters they cannot encode and
  /// Arabic written in the wrong order. [hide] (at [hideIndex]) is taken off the page meanwhile: PDFium drops a text
  /// object that duplicates the one before it, which a replacement drawn over its original would be.
  /// Every character must also have ink: a font whose /Widths cover a character its program lacks extracts fine and
  /// draws nothing (a subset with its unused outlines emptied — owner, round 11).
  /// [shaped] (Arabic written as presentation forms): PDFium's own ToUnicode for a font it loaded loses some final /
  /// isolated forms on extraction (waw, ra, teh marbuta, ain …) although every glyph is drawn — an engine limit, see
  /// docs/round11/progress_text.md — so such a run passes when what comes back is most of the text in its order.
  bool _verify(List<pd.FPDF_PAGEOBJECT> objs, String intended, {pd.FPDF_PAGEOBJECT? hide, int hideIndex = 0, bool shaped = false}) {
    final lib = _e._lib;
    final hidden = hide != null && lib.FPDFPage_RemoveObject(handle, hide) != 0;
    final tp = lib.FPDFText_LoadPage(handle);
    try {
      final got = _canon(objs.map((o) => _e._objText(o, tp)).join()), want = _canon(intended);
      if (got != want && !(shaped && _mostly(got, want))) return false;
      for (final o in objs) {
        final box = _e._bounds(o);
        final text = _e._objText(o, tp).trim();
        if (text.isNotEmpty && (box.width <= 0 || box.height <= 0)) return false; // FPDFPageObj_GetBounds: the drawn glyphs' box
      }
      return true;
    } finally {
      lib.FPDFText_ClosePage(tp);
      if (hidden) lib.FPDFPage_InsertObjectAtIndex(handle, hide, hideIndex);
    }
  }

  /// Yeh, alef maksura and Farsi yeh are one letter here: Noto Naskh draws their joined forms with shared glyphs, and
  /// PDFium extracts the yeh of a shaped word as Farsi yeh (ی), so "يرجى" reads back as "یرجی".
  /// A lam-alef ligature comes back from PDFium decomposed, and bidi may hand the pair back either way round (round 11).
  /// Arabic punctuation next to a number comes back on its other side ("9،" reads "،9"): it is drawn, so it is left
  /// out of the order check (2026-10-31: an Arabic address "فهد 3، الرياض" could not be retyped).
  static String _canon(String s) => unshapeArabic(s)
      .replaceAll(RegExp('[ىی]'), 'ي')
      .replaceAllMapped(RegExp('ل([آأإا])|([آأإا])ل'), (m) => 'ﻻ${m[1] ?? m[2]}')
      .replaceAll(RegExp('[\\s،؛؟]'), '');

  /// [got] is a subsequence of [want] holding at least 60 % of its characters (order kept).
  static bool _mostly(String got, String want) {
    if (want.isEmpty || got.length * 10 < want.length * 6) return false;
    var i = 0;
    for (final r in got.runes) {
      while (i < want.length && want.codeUnitAt(i) != r) {
        i++;
      }
      if (i == want.length) return false;
      i++;
    }
    return true;
  }

  void _discard(List<pd.FPDF_PAGEOBJECT> objs) {
    for (final o in objs) {
      if (_e._lib.FPDFPage_RemoveObject(handle, o) != 0) _e._lib.FPDFPageObj_Destroy(o);
    }
  }

  /// Whether the object's own font draws a space: one is drawn with it on this page, or its program maps U+0020 to an
  /// outline, or the font is not embedded (the standard faces have one). Only asked when [text] has a space.
  bool _ownHasSpace(PdfFontDescriptor st, String text, Set<int>? coverage) =>
      !text.contains(' ') || !st.embedded || (coverage?.contains(32) ?? false) || (_e._facts[st.fontHandle]?.sfnt?.glyphs?.contains(32) ?? false);

  /// Advance of a word gap (text space at [st]'s size) as the line's objects [indices] show it: the median distance
  /// from a word's pen origin plus its advance to the next word's origin along the baseline; a quarter em when the
  /// line is one object or the words are not in the object's own font.
  double _wordGap(PdfFontDescriptor st, List<int> indices) {
    final sx = math.sqrt(st.a * st.a + st.b * st.b);
    if (indices.length < 2 || sx <= 0 || st.fontHandle == 0) return st.size * .25;
    final font = pd.FPDF_FONT.fromAddress(st.fontHandle);
    final byIndex = {for (final o in textObjects()) o.index: o};
    final words = [for (final i in indices) byIndex[i]].nonNulls.toList()..sort((p, q) => p.style.baselineX.compareTo(q.style.baselineX));
    final ux = st.a / sx, uy = st.b / sx;
    double along(PdfTextObject o) => o.style.baselineX * ux + o.style.baselineY * uy;
    final gaps = <double>[];
    for (var i = 1; i < words.length; i++) {
      var adv = 0.0;
      for (final r in words[i - 1].text.trimRight().runes) {
        adv += _e._glyphWidth(font, r, st.size);
      }
      final g = (along(words[i]) - along(words[i - 1])) / sx - adv;
      if (g > 0 && g < st.size * 2) gaps.add(g);
    }
    gaps.sort();
    return gaps.isEmpty ? st.size * .25 : gaps[gaps.length ~/ 2];
  }

  /// Before the content stream is regenerated: text objects whose letter / word spacing (Tc / Tw, which the generator
  /// does not write) was inferred are split into one object per glyph at the measured origins, so spaced headings keep
  /// their look after any edit on the page. See [editText] for the trade-off.
  void _preserveSpacing() {
    final lib = _e._lib;
    final tp = lib.FPDFText_LoadPage(handle);
    final victims = <(int, pd.FPDF_PAGEOBJECT, PdfFontDescriptor, List<(int, double, double)>)>[];
    try {
      final ti = _TextIndex(_e, tp);
      for (var i = 0; i < lib.FPDFPage_CountObjects(handle); i++) {
        final obj = lib.FPDFPage_GetObject(handle, i);
        if (lib.FPDFPageObj_GetType(obj) != pd.FPDF_PAGEOBJ_TEXT) continue;
        final g = ti.glyphs(obj);
        if (g.length < 3) continue; // single glyphs carry no spacing (and are what an earlier split produced)
        final st = _e._textStyle(obj, ti);
        if (st.hasSpacing) victims.add((i, obj, st, g));
      }
    } finally {
      lib.FPDFText_ClosePage(tp);
    }
    // Highest index first: removing a victim shifts only the objects after it, and its glyphs go to the end.
    for (final (i, obj, st, g) in victims.reversed) {
      final face = _Face(pd.FPDF_FONT.fromAddress(st.fontHandle), FontResolution.failed);
      final m = _e._matrix(obj);
      final made = <pd.FPDF_PAGEOBJECT>[];
      final buf = StringBuffer();
      // One object per word when only the word spacing is set (justified text), per glyph with letter spacing.
      final perWord = st.charSpacing.abs() < .15;
      final word = StringBuffer();
      var wx = 0.0, wy = 0.0;
      void flush() {
        if (word.isNotEmpty) made.add(_textObj(face, st, word.toString(), Affine(m.a, m.b, m.c, m.d, wx, wy), st.fillArgb, obj));
        word.clear();
      }

      for (final (u, x, y) in g) {
        if (u == 32 || u == 0xA0 || u == 9) {
          flush();
          continue; // no ink; readers regenerate the spaces from the gaps
        }
        if (perWord) {
          if (word.isEmpty) (wx, wy) = (x, y);
          word.writeCharCode(u);
        } else {
          made.add(_textObj(face, st, String.fromCharCode(u), Affine(m.a, m.b, m.c, m.d, x, y), st.fillArgb, obj));
        }
        buf.writeCharCode(u);
      }
      flush();
      for (final o in made) {
        lib.FPDFPage_InsertObject(handle, o);
      }
      if (made.isNotEmpty && _verify(made, buf.toString(), hide: obj, hideIndex: i)) {
        removeObject(i);
      } else {
        _discard(made); // the font cannot re-encode its own glyphs (odd ToUnicode): the spacing is lost, as before
      }
    }
  }

  int get objectCount => _e._lib.FPDFPage_CountObjects(handle);

  /// Page-space bounds of object #[index], as it is now.
  Rect objectBounds(int index) => _e._bounds(_e._lib.FPDFPage_GetObject(handle, index));

  void moveObject(int index, double dx, double dy) {
    final lib = _e._lib;
    final obj = lib.FPDFPage_GetObject(handle, index);
    if (obj == ffi.nullptr) return;
    lib.FPDFPageObj_Transform(obj, 1, 0, 0, 1, dx, dy);
    dirty = true;
  }

  /// The handle address of object #[index] (stays valid while other objects are added or removed); 0 when none.
  int objectAddress(int index) => _e._lib.FPDFPage_GetObject(handle, index).address;

  /// Removes the object whose handle address is [address] ([objectAddress]), wherever it is now.
  void removeObjectAt(int address) {
    final lib = _e._lib;
    for (var i = lib.FPDFPage_CountObjects(handle) - 1; i >= 0; i--) {
      if (lib.FPDFPage_GetObject(handle, i).address == address) return removeObject(i);
    }
  }

  void removeObject(int index) {
    final lib = _e._lib;
    final obj = lib.FPDFPage_GetObject(handle, index);
    if (obj == ffi.nullptr) return;
    if (lib.FPDFPage_RemoveObject(handle, obj) != 0) {
      lib.FPDFPageObj_Destroy(obj);
      dirty = true;
    }
  }
}

class PdfTextObject {
  const PdfTextObject(this.index, this.text, this.bounds, this.style);
  final int index;
  final String text;
  final Rect bounds; // page space

  /// Everything PDFium reports about the object's font and paint (plus the inferred spacing).
  final PdfFontDescriptor style;

  double get fontSize => style.size;
  double get effectiveSize => style.effectiveSize; // font size x vertical matrix scale = what the reader sees, in points
  String get fontName => style.baseFont;
  FontTraits get traits => FontTraits(style.genericClass, style.bold, style.italic);
  int get argb => style.fillArgb;

  /// Letter spacing as drawn (page points; 0 when none or not inferable), for converters' character spacing.
  double get charSpacing => style.charSpacing;
}

/// A font able to write a replacement, with how it relates to the original ([resolution]). [own]: the object's own
/// font program (the object can be changed in place); [fakeItalic]: slant the matrix; [shape]: Arabic text must be
/// shaped to presentation forms and written in visual order.
class _Face {
  const _Face(this.font, this.resolution, {this.own = false, this.fakeItalic = false, this.shape = false});
  final pd.FPDF_FONT font;
  final FontResolution resolution;
  final bool own, fakeItalic, shape;
}

/// One pass over a text page: the characters each text object draws (PDFium's extraction order, generated spaces
/// left out) and the runes each font handle draws anywhere on the page — the coverage a subset font can be trusted
/// with when text is re-set in it.
class _TextIndex {
  _TextIndex(this._e, this.tp) {
    final lib = _e._lib;
    final n = lib.FPDFText_CountChars(tp);
    final fontOf = <int, int>{};
    for (var i = 0; i < n; i++) {
      final obj = lib.FPDFText_GetTextObject(tp, i);
      if (obj == ffi.nullptr || lib.FPDFText_IsGenerated(tp, i) != 0) continue;
      final u = lib.FPDFText_GetUnicode(tp, i);
      if (u == 0) continue;
      (chars[obj.address] ??= []).add(i);
      final f = fontOf[obj.address] ??= lib.FPDFTextObj_GetFont(obj).address;
      (runes[f] ??= {}).add(u);
    }
  }
  final PdfiumEditor _e;
  final pd.FPDF_TEXTPAGE tp;
  final chars = <int, List<int>>{};
  final runes = <int, Set<int>>{};

  /// (unicode, origin x, origin y) in page space of the characters [obj] draws.
  List<(int, double, double)> glyphs(pd.FPDF_PAGEOBJECT obj) {
    final lib = _e._lib;
    final xy = _e._d2;
    return [
      for (final i in chars[obj.address] ?? const <int>[])
        if (lib.FPDFText_GetCharOrigin(tp, i, xy, xy + 1) != 0) (lib.FPDFText_GetUnicode(tp, i), xy[0], xy[1]),
    ];
  }

  /// Letter (Tc) and word (Tw) spacing of [obj] as drawn, from the gaps between consecutive glyph origins and the
  /// glyphs' advance widths: a constant residual is Tc, the extra after spaces Tw. Unknown when the residuals vary
  /// (kerned or justified text), for right-to-left text, or with fewer than two usable gaps.
  ({double tc, double tw, bool known}) spacing(pd.FPDF_PAGEOBJECT obj, pd.FPDF_FONT font, double size, Affine m) {
    const none = (tc: 0.0, tw: 0.0, known: false);
    final g = glyphs(obj);
    final sx = math.sqrt(m.a * m.a + m.b * m.b), sy = math.sqrt(m.c * m.c + m.d * m.d);
    if (g.length < 3 || sx < 1e-6) return none;
    final ux = m.a / sx, uy = m.b / sx; // baseline direction
    final res = <double>[], spaces = <double>[];
    for (var k = 0; k + 1 < g.length; k++) {
      final (u, x, y) = g[k];
      if (_rtlChar.hasMatch(String.fromCharCode(u))) return none;
      final dx = g[k + 1].$2 - x, dy = g[k + 1].$3 - y;
      final along = dx * ux + dy * uy, across = (dx * uy - dy * ux).abs();
      if (across > size * sy * .3) continue; // next line of the same object
      final w = _e._glyphWidth(font, u, size);
      if (w <= 0) return none;
      (u == 32 ? spaces : res).add(along - w * sx);
    }
    if (res.length < 2) return none;
    res.sort();
    if (res.last - res.first > math.max(.2, size * sx * .02)) return none;
    var tc = res[res.length ~/ 2];
    if (tc.abs() < .05) tc = 0;
    spaces.sort();
    var tw = spaces.isEmpty ? 0.0 : spaces[spaces.length ~/ 2] - tc;
    if (tw.abs() < .05) tw = 0;
    return (tc: tc, tw: tw, known: true);
  }
}

typedef _FontFacts = ({String baseFont, bool subset, NormalizedFontName norm, FontTraits traits, int weight, int italicAngle, int flags, bool embedded, int dataLength, int fsType, SfntFacts? sfnt});

/// Font class used to pick a replacement when a subset font can't render edited text.
class FontTraits {
  const FontTraits(this.family, this.bold, this.italic);
  final String family; // sans | serif | mono
  final bool bold, italic;
}

final _subsetPrefix = RegExp(r'^[A-Z]{6}\+');

/// Derives [FontTraits] from what PDFium reports: base font name (subset prefix allowed), weight (-1 unknown),
/// italic angle and the PDF font-descriptor flags. Names win over flags because many producers set flags badly.
FontTraits fontTraits(String name, {int weight = -1, int italicAngle = 0, int flags = 0}) {
  final n = name.replaceFirst(_subsetPrefix, '').toLowerCase();
  final sansName = RegExp(r'sans|arial|helvetica|calibri|verdana|tahoma|segoe|roboto|inter|dejavu|liberation ?sans|gotham|futura|avenir').hasMatch(n);
  final mono = RegExp(r'courier|mono|consol|menlo|inconsolata|lucida ?console|typewriter|fixed|cousine').hasMatch(n) || (flags & 1) != 0;
  final serifName = RegExp(r'times|georgia|garamond|cambria|minion|palatino|book ?antiqua|baskerville|bodoni|caslon|century|bookman|didot|charter|constantia|serif|caladea|gelasio|tinos').hasMatch(n);
  final serif = !mono && !sansName && (serifName || (flags & 2) != 0);
  final bold = RegExp(r'bold|black|heavy|semibold|demi').hasMatch(n) || weight >= 600 || (flags & (1 << 18)) != 0;
  final italic = RegExp(r'italic|oblique|slanted').hasMatch(n) || italicAngle != 0 || (flags & (1 << 6)) != 0;
  return FontTraits(mono ? 'mono' : (serif ? 'serif' : 'sans'), bold, italic);
}

/// 2-D affine map in PDF convention: x' = a*x + c*y + e, y' = b*x + d*y + f.
class Affine {
  const Affine(this.a, this.b, this.c, this.d, this.e, this.f);
  final double a, b, c, d, e, f;
  static const identity = Affine(1, 0, 0, 1, 0, 0);
  factory Affine.skewX(double k) => Affine(1, 0, k, 1, 0, 0);

  /// Clockwise in view space (y down).
  factory Affine.rotationAbout(Offset p, double degrees) {
    final r = degrees * math.pi / 180, cs = math.cos(r), sn = math.sin(r);
    return Affine(cs, sn, -sn, cs, p.dx - (cs * p.dx - sn * p.dy), p.dy - (sn * p.dx + cs * p.dy));
  }

  Offset apply(Offset p) => Offset(a * p.dx + c * p.dy + e, b * p.dx + d * p.dy + f);

  /// This map first, then [o].
  Affine then(Affine o) => Affine(o.a * a + o.c * b, o.b * a + o.d * b, o.a * c + o.c * d, o.b * c + o.d * d, o.a * e + o.c * f + o.e, o.b * e + o.d * f + o.f);
}

enum PathVerb { move, line, cubic, close }

typedef PathOp = (PathVerb, List<Offset>);

class PdfiumEditor {
  PdfiumEditor._(this._lib, this.doc, this._arenaAlloc);
  final pd.PDFium _lib;
  final pd.FPDF_DOCUMENT doc;
  final Arena _arenaAlloc;

  Uint8List? latinFontBytes;
  Uint8List? latinBoldFontBytes;
  Uint8List? arabicFontBytes;
  /// The invisible text layers' Arabic face (assets/fonts/ArabicTextLayer.ttf); null: [arabicFontBytes]. The full Noto
  /// Naskh shares glyphs between letters and their presentation forms, and PDFium then extracts no و or م from them.
  Uint8List? arabicLayerFontBytes;

  /// Bundled faces for [PdfiumPage.editText]; null leaves the standard-14 faces and the bytes above.
  PdfFontPack? fonts;
  BundledFonts? _reg;
  BundledFonts? get _registry => fonts == null ? null : (_reg ??= fonts!.registry);

  pd.FPDF_FONT? _latin, _latinBold, _arabicF, _arabicLayer, _helv;
  final _std = <String, pd.FPDF_FONT>{};
  final _loaded = <String, pd.FPDF_FONT>{}; // pack asset → face loaded under its Nova PostScript name
  final _psNames = <int, String>{}; // loaded font handle → PostScript name written to the PDF
  final _facts = <int, _FontFacts>{}; // per font handle: what the font program / dictionary says (document-lived)
  late final _f1 = _arenaAlloc<ffi.Float>(1), _d2 = _arenaAlloc<ffi.Double>(2);
  late final _u4 = _arenaAlloc<ffi.UnsignedInt>(4);

  /// Round 24 (splice save, exact_splice.dart): when set, [withPage] generates a changed page's content from ONLY what
  /// the edits made or changed — the objects that were on the page when it was loaded and are still as they were are
  /// taken off first — and records in [spliced] which original objects the edits removed or changed. The page then
  /// holds just the new drawing, which the splice appends to the page's own, untouched content stream.
  bool spliceMode = false;
  final spliced = <int, SplicePage>{};

  /// Every object of [page]: its address, a fingerprint of what it draws, and how to find it in the content stream.
  List<(int, String, SpliceObject)> _snapshot(pd.FPDF_PAGE page) {
    final tp = _lib.FPDFText_LoadPage(page);
    try {
      return [
        for (var i = 0; i < _lib.FPDFPage_CountObjects(page); i++)
          if (_lib.FPDFPage_GetObject(page, i) case final o) (o.address, _fingerprint(o, tp), _spliceObject(o, tp)),
      ];
    } finally {
      _lib.FPDFText_ClosePage(tp);
    }
  }

  SpliceObject _spliceObject(pd.FPDF_PAGEOBJECT o, pd.FPDF_TEXTPAGE tp) {
    final t = _lib.FPDFPageObj_GetType(o), m = _matrix(o);
    final kind = switch (t) {
      pd.FPDF_PAGEOBJ_TEXT => SpliceKind.text,
      pd.FPDF_PAGEOBJ_IMAGE => SpliceKind.image,
      pd.FPDF_PAGEOBJ_FORM => SpliceKind.form,
      pd.FPDF_PAGEOBJ_PATH => SpliceKind.path,
      pd.FPDF_PAGEOBJ_SHADING => SpliceKind.shading,
      _ => SpliceKind.other,
    };
    final text = kind == SpliceKind.text ? _objText(o, tp) : '';
    return SpliceObject(kind, [m.a, m.b, m.c, m.d, m.e, m.f], text: text, sig: spliceSignature(kind, text));
  }

  /// What [o] draws, as far as an edit can change it: kind, matrix, bounds, colours; text, size and render mode; the
  /// image's encoded size; the path's segment count. Spaces are left out of the text (a text page may attach the
  /// spaces it makes up from gaps to a neighbouring object).
  String _fingerprint(pd.FPDF_PAGEOBJECT o, pd.FPDF_TEXTPAGE tp) {
    final t = _lib.FPDFPageObj_GetType(o), m = _matrix(o), b = _bounds(o);
    final sb = StringBuffer('$t|${m.a} ${m.b} ${m.c} ${m.d} ${m.e} ${m.f}|${b.left} ${b.top} ${b.right} ${b.bottom}');
    if (_lib.FPDFPageObj_GetFillColor(o, _u4, _u4 + 1, _u4 + 2, _u4 + 3) != 0) sb.write('|f${_u4[0]} ${_u4[1]} ${_u4[2]} ${_u4[3]}');
    if (_lib.FPDFPageObj_GetStrokeColor(o, _u4, _u4 + 1, _u4 + 2, _u4 + 3) != 0) sb.write('|s${_u4[0]} ${_u4[1]} ${_u4[2]} ${_u4[3]}');
    if (t == pd.FPDF_PAGEOBJ_TEXT) {
      _lib.FPDFTextObj_GetFontSize(o, _f1);
      sb.write('|${_objText(o, tp).replaceAll(_space, '')}|${_f1.value}|${_lib.FPDFTextObj_GetTextRenderMode(o).value}|${_lib.FPDFTextObj_GetFont(o).address}');
    } else if (t == pd.FPDF_PAGEOBJ_IMAGE) {
      sb.write('|${_lib.FPDFImageObj_GetImageDataRaw(o, ffi.nullptr, 0)}');
    } else if (t == pd.FPDF_PAGEOBJ_PATH) {
      sb.write('|${_lib.FPDFPath_CountSegments(o)}');
    }
    return sb.toString();
  }

  static final _space = RegExp(r'\s');

  /// Splice mode, after the edits of page [index]: records the original objects they removed or changed, then takes
  /// every untouched original off the page, so its generated content is only the new drawing.
  void _spliceStrip(int index, PdfiumPage p, List<(int, String, SpliceObject)> before) {
    final page = p.handle;
    final tp = _lib.FPDFText_LoadPage(page);
    final now = <int, String>{};
    try {
      for (var i = 0; i < _lib.FPDFPage_CountObjects(page); i++) {
        final o = _lib.FPDFPage_GetObject(page, i);
        now[o.address] = _fingerprint(o, tp);
      }
    } finally {
      _lib.FPDFText_ClosePage(tp);
    }
    final remove = <SpliceObject>[], changed = <int>{};
    for (final (a, print, o) in before) {
      final n = now[a];
      if (n == null) {
        remove.add(o);
      } else if (n != print) {
        remove.add(o);
        changed.add(a);
      }
    }
    final originals = {for (final (a, _, _) in before) a};
    for (var i = _lib.FPDFPage_CountObjects(page) - 1; i >= 0; i--) {
      final a = _lib.FPDFPage_GetObject(page, i).address;
      if (originals.contains(a) && !changed.contains(a)) p.removeObject(i);
    }
    spliced[index] = SplicePage(index, remove, overlay: _lib.FPDFPage_CountObjects(page) > 0);
  }

  /// Chooses the font for [text]: Arabic -> embedded Noto Naskh; serif/mono -> the standard Times/Courier faces
  /// (real bold/italic variants) when every character is WinAnsi-encodable; otherwise embedded Inter, with a
  /// synthetic slant for italics.
  ({pd.FPDF_FONT font, bool fakeItalic}) _pickFont(String text, {required String family, required bool bold, required bool italic}) {
    if (_arabicRe.hasMatch(text)) return (font: _check(_arabicFont), fakeItalic: false);
    if ((family == 'serif' || family == 'mono') && winAnsiText(text)) {
      final v = (bold ? 1 : 0) + (italic ? 2 : 0);
      final name = family == 'serif' ? const ['Times-Roman', 'Times-Bold', 'Times-Italic', 'Times-BoldItalic'][v] : const ['Courier', 'Courier-Bold', 'Courier-Oblique', 'Courier-BoldOblique'][v];
      return (font: _check(_standard(name)), fakeItalic: false);
    }
    return (font: _check(bold ? _latinBoldFont : _latinFont), fakeItalic: italic);
  }

  /// Faces able to write [text] for an object in style [st], best first (the order documented on
  /// [PdfiumPage.editText]); the caller tries and verifies each. [coverage]: runes drawn with the object's own font
  /// anywhere on the page; [allowOwn] is false when another weight / slant is wanted.
  Iterable<_Face> _candidates(PdfFontDescriptor st, String text, {required bool bold, required bool italic, required bool allowOwn, Set<int>? coverage}) sync* {
    final runes = text.runes.where((r) => r != 32 && r != 0xA0).toSet();
    final own = st.fontHandle == 0 ? null : pd.FPDF_FONT.fromAddress(st.fontHandle);
    var ownCovers = false;
    if (own != null && allowOwn) {
      // The embedded program's own cmap / glyf says which characters it draws (Word embeds the characters of the
      // whole document, not just this page — owner, round 11); a program that cannot be read falls back to what the
      // page draws with it; a non-embedded font takes WinAnsi text.
      final glyphs = _facts[st.fontHandle]?.sfnt?.glyphs;
      final covered = runes.every((r) => (coverage?.contains(r) ?? false) || (glyphs?.contains(r) ?? false)) || (!st.embedded && winAnsiText(text));
      ownCovers = covered && runes.every((r) => _glyphWidth(own, r, st.size) > 0);
    }
    final plan = planFaces(
      st,
      text,
      bold: bold,
      italic: italic,
      allowOwn: allowOwn,
      ownCovers: ownCovers,
      registry: _registry,
      library: fonts?.faces ?? const [],
      interAvailable: latinFontBytes != null || (fonts?.bytes.containsKey(PdfFontPack.interRegular) ?? false),
      naskhAvailable: arabicFontBytes != null || (fonts?.bytes.containsKey(PdfFontPack.notoNaskh) ?? false),
    );
    for (final c in plan) {
      final f = switch (c.source) {
        FaceSource.own => own,
        FaceSource.standard => _standard(c.standardName!),
        FaceSource.library || FaceSource.bundled || FaceSource.nearest => _packFont(c.key!),
        FaceSource.script => c.shape ? _arabicFont : (bold ? _latinBoldFont : _latinFont),
      };
      if (f == null || f == ffi.nullptr) continue;
      if (c.source == FaceSource.script && !_rtlChar.hasMatch(text) && runes.any((r) => _glyphWidth(f, r, st.size) <= 0)) continue;
      yield _Face(
        f,
        FontResolution(c.match, c.notice, requested: st.family, familyUsed: c.family, psName: c.source == FaceSource.own ? st.baseFont : (c.standardName ?? _psNames[f.address] ?? ''), reason: c.reason),
        own: c.source == FaceSource.own,
        fakeItalic: c.fakeItalic,
        shape: c.shape,
      );
    }
  }

  static final _arabicRe = RegExp('[؀-ۿݐ-ݿﭐ-﷿ﹰ-﻿]');

  static pd.FPDF_FONT _check(pd.FPDF_FONT f) => f == ffi.nullptr ? throw const PdfNovaFailure(FailureKind.processingFailed, detail: 'font') : f;

  /// Advance width of [rune] in [font] at [size] (text-space points); 0 when PDFium cannot map it.
  double _glyphWidth(pd.FPDF_FONT font, int rune, double size) => _lib.FPDFFont_GetGlyphWidth(font, rune, size, _f1) != 0 ? _f1.value : 0;

  void _fill(pd.FPDF_PAGEOBJECT obj, int argb) => _lib.FPDFPageObj_SetFillColor(obj, (argb >> 16) & 0xff, (argb >> 8) & 0xff, argb & 0xff, (argb >> 24) & 0xff);

  String _fontName(pd.FPDF_FONT font, int Function(pd.FPDF_FONT, ffi.Pointer<ffi.Char>, int) f) {
    final len = f(font, ffi.nullptr, 0);
    if (len <= 1) return '';
    final buf = _arenaAlloc<ffi.Char>(len);
    f(font, buf, len);
    return buf.cast<Utf8>().toDartString();
  }

  /// What the font program / dictionary behind [font] says, read once per handle (fonts are document-lived) and kept
  /// across runs in [_factsCache] (the inspector measures on every keystroke; parsing a 300 KB program each time is
  /// waste — owner, round 11 item 28).
  _FontFacts _fontFacts(pd.FPDF_FONT font) => _facts.putIfAbsent(font.address, () {
    final raw = _fontName(font, _lib.FPDFFont_GetBaseFontName);
    final pdfWeight = _lib.FPDFFont_GetWeight(font);
    final angle = _arenaAlloc<ffi.Int>(1)..value = 0;
    _lib.FPDFFont_GetItalicAngle(font, angle);
    final flags = _lib.FPDFFont_GetFlags(font);
    final embedded = _lib.FPDFFont_GetIsEmbedded(font) != 0;
    var dataLength = 0;
    final len = _arenaAlloc<ffi.Size>(1);
    if (embedded && _lib.FPDFFont_GetFontData(font, ffi.nullptr, 0, len) != 0 && len.value > 0) dataLength = len.value;
    final key = '$raw|$pdfWeight|${angle.value}|$flags|$embedded|$dataLength';
    final cached = _factsCache[key];
    if (cached != null) return cached;
    final base = raw.replaceFirst(_subsetPrefix, '');
    final norm = normalizeFontName(base);
    SfntFacts? sfnt;
    if (dataLength > 0) {
      final buf = calloc<ffi.Uint8>(dataLength); // transient: a full font can be hundreds of KB
      try {
        if (_lib.FPDFFont_GetFontData(font, buf, dataLength, len) != 0) sfnt = SfntFacts.parse(buf.asTypedList(dataLength));
      } finally {
        calloc.free(buf);
      }
    }
    final traits = fontTraits(base, weight: pdfWeight, italicAngle: angle.value, flags: flags);
    final facts = (
      baseFont: base,
      subset: raw.length != base.length,
      norm: norm,
      traits: FontTraits(traits.family, traits.bold || (sfnt?.weightClass ?? 0) >= 600, traits.italic || (sfnt?.italic ?? false)),
      weight: resolveWeight(base, weightClass: sfnt?.weightClass, flags: flags, stemWeight: pdfWeight),
      italicAngle: angle.value,
      flags: flags,
      embedded: embedded,
      dataLength: dataLength,
      fsType: sfnt?.fsType ?? -1,
      sfnt: sfnt,
    );
    if (_factsCache.length >= 256) _factsCache.clear(); // ponytail: a plain cap, not an LRU
    return _factsCache[key] = facts;
  });

  /// Per-process cache of [_fontFacts] by font name / size / flags (the worker isolate lives as long as the app).
  static final _factsCache = <String, _FontFacts>{};

  /// Everything the editor needs to know about text object [obj]; [ti] (the page's text index) adds the inferred
  /// spacing and the first glyph's origin.
  PdfFontDescriptor _textStyle(pd.FPDF_PAGEOBJECT obj, [_TextIndex? ti]) {
    _lib.FPDFTextObj_GetFontSize(obj, _f1);
    final size = _f1.value;
    final rgba = _arenaAlloc<ffi.UnsignedInt>(4);
    // No colour operator before the text (the PDF default: opaque black) makes PDFium report nothing; a replacement
    // painted from the zeroed buffer would be transparent (owner, round 11).
    final fill = _lib.FPDFPageObj_GetFillColor(obj, rgba, rgba + 1, rgba + 2, rgba + 3) != 0 ? (rgba[3] << 24) | (rgba[0] << 16) | (rgba[1] << 8) | rgba[2] : 0xFF000000;
    final mode = _lib.FPDFTextObj_GetTextRenderMode(obj).value;
    int? stroke;
    var strokeWidth = 1.0;
    if (mode == 1 || mode == 2 || mode == 5 || mode == 6) {
      if (_lib.FPDFPageObj_GetStrokeColor(obj, rgba, rgba + 1, rgba + 2, rgba + 3) != 0) stroke = (rgba[3] << 24) | (rgba[0] << 16) | (rgba[1] << 8) | rgba[2];
      if (_lib.FPDFPageObj_GetStrokeWidth(obj, _f1) != 0) strokeWidth = _f1.value;
    }
    final m = _matrix(obj);
    // Vertical scale: |d| when there is no rotation (a skew must not inflate it), else the column length.
    final sx = math.sqrt(m.a * m.a + m.b * m.b), sy = m.b.abs() < 1e-3 ? m.d.abs() : math.sqrt(m.c * m.c + m.d * m.d);
    final font = _lib.FPDFTextObj_GetFont(obj);
    final glyphs = ti?.glyphs(obj);
    final origin = glyphs == null || glyphs.isEmpty ? null : glyphs.first;
    if (font == ffi.nullptr) {
      return PdfFontDescriptor(
        size: size,
        effectiveSize: size * sy,
        renderMode: mode,
        fillArgb: fill,
        strokeArgb: stroke,
        strokeWidth: strokeWidth,
        a: m.a,
        b: m.b,
        c: m.c,
        d: m.d,
        e: m.e,
        f: m.f,
        baselineX: origin?.$2 ?? m.e,
        baselineY: origin?.$3 ?? m.f,
        horizontalScaling: sy > 0 ? sx / sy : 1,
      );
    }
    final fx = _fontFacts(font);
    final asc = _arenaAlloc<ffi.Float>(2);
    _lib.FPDFFont_GetAscent(font, size, asc);
    _lib.FPDFFont_GetDescent(font, size, asc + 1);
    final sp = ti?.spacing(obj, font, size, m) ?? (tc: 0.0, tw: 0.0, known: false);
    return PdfFontDescriptor(
      baseFont: fx.baseFont,
      subset: fx.subset,
      family: fx.norm.family,
      genericClass: fx.traits.family,
      bold: fx.norm.bold || fx.traits.bold,
      italic: fx.norm.italic || fx.traits.italic,
      weight: fx.weight,
      italicAngle: fx.italicAngle,
      flags: fx.flags,
      embedded: fx.embedded,
      fontHandle: font.address,
      fontDataLength: fx.dataLength,
      fsType: fx.fsType,
      programGlyphs: fx.sfnt?.glyphs?.length ?? -1,
      size: size,
      effectiveSize: size * sy,
      ascent: asc[0],
      descent: asc[1],
      renderMode: mode,
      fillArgb: fill,
      strokeArgb: stroke,
      strokeWidth: strokeWidth,
      a: m.a,
      b: m.b,
      c: m.c,
      d: m.d,
      e: m.e,
      f: m.f,
      baselineX: origin?.$2 ?? m.e,
      baselineY: origin?.$3 ?? m.f,
      charSpacing: sp.tc,
      wordSpacing: sp.tw,
      horizontalScaling: sy > 0 ? sx / sy : 1,
      spacingKnown: sp.known,
    );
  }

  Affine _matrix(pd.FPDF_PAGEOBJECT obj) {
    final m = _arenaAlloc<pd.FS_MATRIX>(1);
    _lib.FPDFPageObj_GetMatrix(obj, m);
    return Affine(m.ref.a, m.ref.b, m.ref.c, m.ref.d, m.ref.e, m.ref.f);
  }

  void _setMatrix(pd.FPDF_PAGEOBJECT obj, Affine a) {
    final m = _arenaAlloc<pd.FS_MATRIX>(1);
    m.ref
      ..a = a.a
      ..b = a.b
      ..c = a.c
      ..d = a.d
      ..e = a.e
      ..f = a.f;
    _lib.FPDFPageObj_SetMatrix(obj, m);
  }

  int get pageCount => _lib.FPDF_GetPageCount(doc);

  /// Document-level data a page-only rebuild ([assemblePdf]) loses: file attachments (e.g. a Factur-X invoice's XML),
  /// named destinations (internal links), a structure tree (tagged PDF), page labels, a form (AcroForm / XFA).
  bool get hasCatalogData =>
      _lib.FPDFDoc_GetAttachmentCount(doc) > 0 ||
      _lib.FPDF_CountNamedDests(doc) > 0 ||
      _lib.FPDFCatalog_IsTagged(doc) != 0 ||
      _lib.FPDF_GetFormType(doc) != 0 ||
      _lib.FPDF_GetPageLabel(doc, 0, ffi.nullptr, 0) > 0;

  /// Digital signatures in the document (round 22: any saved change invalidates them; the editor says so).
  int get signatureCount => _lib.FPDF_GetSignatureCount(doc);

  pd.FPDF_WIDESTRING _wide(String s) {
    final units = s.codeUnits;
    final p = _arenaAlloc<pd.FPDF_WCHAR>(units.length + 1);
    final l = p.cast<ffi.Uint16>().asTypedList(units.length + 1);
    l.setAll(0, units);
    l[units.length] = 0;
    return p;
  }

  String _objText(pd.FPDF_PAGEOBJECT obj, pd.FPDF_TEXTPAGE textPage) {
    final len = _lib.FPDFTextObj_GetText(obj, textPage, ffi.nullptr, 0);
    if (len <= 2) return '';
    final buf = _arenaAlloc<pd.FPDF_WCHAR>(len ~/ 2);
    _lib.FPDFTextObj_GetText(obj, textPage, buf, len);
    return String.fromCharCodes(buf.cast<ffi.Uint16>().asTypedList(len ~/ 2 - 1));
  }

  pd.FPDF_BYTESTRING _bytes(String s) => s.toNativeUtf8(allocator: _arenaAlloc).cast();

  /// Loads a TrueType program as a CID font under a Nova PostScript name ([novaPsName]). PDFium merges font resources
  /// by BaseFont when it regenerates a page, so a face named like one already subset into the document (every PDF
  /// NOVA-made PDF embeds "Inter-Regular") would be written with that subset's glyph ids and render as garbage.
  pd.FPDF_FONT _loadTtf(Uint8List? bytes) {
    if (bytes == null) return ffi.nullptr;
    final renamed = psRename(bytes, novaPsName(readPsName(bytes) ?? 'NovaFont'));
    final p = _arenaAlloc<ffi.Uint8>(renamed.length);
    p.asTypedList(renamed.length).setAll(0, renamed);
    final f = _lib.FPDFText_LoadFont(doc, p, renamed.length, pd.FPDF_FONT_TRUETYPE, 1);
    if (f != ffi.nullptr) {
      _psNames[f.address] = readPsName(renamed) ?? '';
      _loadedFacts[f.address] = _loadedFactsCache[_factsKey(bytes)] ??= SfntFacts.parse(bytes);
    }
    return f;
  }

  /// What a face loaded by [_loadTtf] maps (for [SfntFacts.reachableForms]); parsed once per program.
  final _loadedFacts = <int, SfntFacts?>{};
  static final _loadedFactsCache = <String, SfntFacts?>{};

  /// By content, not identity: the font bytes are copied into the worker isolate on every call, so the old
  /// `hashCode` (identity) key never matched and the static cache grew with every measure / preview / save.
  static String _factsKey(Uint8List b) {
    var h = 0x811c9dc5; // FNV-1a over a sample: cheap for multi-MB fonts, distinct for different subsets
    final step = b.length > 65536 ? b.length ~/ 65536 : 1;
    for (var i = 0; i < b.length; i += step) {
      h = ((h ^ b[i]) * 0x01000193) & 0xffffffff;
    }
    return '${b.length}:${readPsName(b)}:$h';
  }

  /// Arabic [text] shaped for [font]: presentation forms, those sharing their glyph with a base letter as that letter.
  String shapedFor(pd.FPDF_FONT font, String text) {
    final s = shapeArabic(text);
    return _loadedFacts[font.address]?.reachableForms(s) ?? s;
  }

  pd.FPDF_FONT _standard(String name) => _std.putIfAbsent(name, () => _lib.FPDFText_LoadStandardFont(doc, _bytes(name)));

  /// A face of the pack by asset path (null without the pack or the bytes).
  pd.FPDF_FONT? _packFont(String asset) {
    final bytes = fonts?.bytes[asset];
    if (bytes == null) return null;
    final f = _loaded[asset] ??= _loadTtf(bytes);
    return f == ffi.nullptr ? null : f;
  }

  pd.FPDF_FONT get _latinFont => _latin ??= _loadTtf(fonts?.bytes[PdfFontPack.interRegular] ?? latinFontBytes);
  pd.FPDF_FONT get _latinBoldFont => _latinBold ??= _loadTtf(fonts?.bytes[PdfFontPack.interBold] ?? latinBoldFontBytes ?? latinFontBytes);
  pd.FPDF_FONT get _arabicFont => _arabicF ??= _loadTtf(arabicFontBytes ?? fonts?.bytes[PdfFontPack.notoNaskh]);
  pd.FPDF_FONT get _arabicLayerFont => _arabicLayer ??= arabicLayerFontBytes == null ? _arabicFont : _loadTtf(arabicLayerFontBytes);
  pd.FPDF_FONT get _helvetica => _helv ??= _standard('Helvetica');

  void _closeFonts() {
    // A handle can sit in two caches (Helvetica is both _helv and _std['Helvetica']): close each one once, or PDFium
    // frees it twice and the process crashes.
    final seen = <int>{};
    for (final f in [_latin, _latinBold, _arabicF, _arabicLayer, _helv, ..._std.values, ..._loaded.values]) {
      if (f != null && f != ffi.nullptr && seen.add(f.address)) _lib.FPDFFont_Close(f);
    }
    for (final x in _templates) {
      _lib.FPDF_CloseXObject(x);
    }
    for (final d in _extraDocs) {
      _lib.FPDF_CloseDocument(d);
    }
  }

  final _templates = <pd.FPDF_XOBJECT>[];
  final _extraDocs = <pd.FPDF_DOCUMENT>[];

  /// Page [page] of another PDF ([pdf] bytes) as a reusable template for [PdfiumPage.insertTemplateBehind].
  PdfTemplate? pageTemplate(Uint8List pdf, {int page = 0, String? password}) {
    final buf = _arenaAlloc<ffi.Uint8>(pdf.length);
    buf.asTypedList(pdf.length).setAll(0, pdf);
    final src = _lib.FPDF_LoadMemDocument(buf.cast(), pdf.length, password == null ? ffi.nullptr : password.toNativeUtf8(allocator: _arenaAlloc).cast());
    if (src == ffi.nullptr) return null;
    _extraDocs.add(src);
    final p = _lib.FPDF_LoadPage(src, page);
    if (p == ffi.nullptr) return null;
    final w = _lib.FPDF_GetPageWidthF(p), h = _lib.FPDF_GetPageHeightF(p);
    _lib.FPDF_ClosePage(p);
    final x = _lib.FPDF_NewXObjectFromPage(doc, src, page);
    if (x == ffi.nullptr) return null;
    _templates.add(x);
    return PdfTemplate(x.address, w, h);
  }

  Rect _bounds(pd.FPDF_PAGEOBJECT obj) {
    final l = _arenaAlloc<ffi.Float>(4);
    _lib.FPDFPageObj_GetBounds(obj, l, l + 1, l + 2, l + 3);
    return Rect.fromLTRB(l[0], l[1], l[2], l[3]); // note: top < bottom in PDF space (y up)
  }

  void _setRect(pd.FPDF_ANNOTATION a, Rect r) {
    final p = _arenaAlloc<pd.FS_RECTF>(1);
    p.ref
      ..left = r.left
      ..bottom = r.top
      ..right = r.right
      ..top = r.bottom;
    _lib.FPDFAnnot_SetRect(a, p);
  }

  void _setBorderWidth(pd.FPDF_ANNOTATION a, double w) {
    _lib.FPDFAnnot_SetBorder(a, 0, 0, w);
  }

  /// Loads page [index] (0-based), runs [f], regenerates the content stream if changed, closes the page.
  T withPage<T>(int index, T Function(PdfiumPage page) f) {
    final page = _lib.FPDF_LoadPage(doc, index);
    if (page == ffi.nullptr) throw const PdfNovaFailure(FailureKind.corruptPdf, detail: 'page');
    try {
      final w = _lib.FPDF_GetPageWidthF(page), h = _lib.FPDF_GetPageHeightF(page);
      final rot = _lib.FPDFPage_GetRotation(page) % 4;
      // FPDF_GetPageWidthF reports the rotated size; convert back to unrotated.
      final (uw, uh) = rot.isOdd ? (h, w) : (w, h);
      // The corner of the box PDFium lays the page out in (CropBox intersected with MediaBox), whose size the width /
      // height above are: the raw CropBox shifted every placement when it reached past the MediaBox (audit 2026-11-21).
      final bb = _arenaAlloc<pd.FS_RECTF>(1);
      final Offset origin;
      if (_lib.FPDF_GetPageBoundingBox(page, bb) != 0) {
        origin = Offset(math.min(bb.ref.left, bb.ref.right), math.min(bb.ref.top, bb.ref.bottom));
      } else {
        final box = _arenaAlloc<ffi.Float>(4);
        final hasBox = _lib.FPDFPage_GetCropBox(page, box, box + 1, box + 2, box + 3) != 0 || _lib.FPDFPage_GetMediaBox(page, box, box + 1, box + 2, box + 3) != 0;
        origin = hasBox ? Offset(box[0] < box[2] ? box[0] : box[2], box[1] < box[3] ? box[1] : box[3]) : Offset.zero;
      }
      final p = PdfiumPage._(this, page, uw, uh, rot, origin);
      final before = spliceMode ? _snapshot(page) : null;
      final r = f(p);
      if (p.dirty) {
        if (before != null) _spliceStrip(index, p, before);
        p._preserveSpacing();
        _lib.FPDFPage_GenerateContent(page);
      }
      return r;
    } finally {
      _lib.FPDF_ClosePage(page);
    }
  }
}

import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' show Rect;

import '../pdf/table_extract.dart';

/// Page layout recovered from a PDF for PDF → Word / PowerPoint: styled lines, paragraphs (alignment, indent,
/// spacing), tables, pictures, coloured areas and rules, and the header/footer lines that repeat on every page. All
/// rectangles are PDF points as displayed (top-left origin). Pure code; the PDF reading lives in pdf_to_office.dart.

/// A rectangle drawn on the page: a coloured area ([fill]), an outline ([stroke]), or a rule/border (a thin fill).
typedef LayoutShape = ({Rect box, int? fill, int? stroke, double strokeWidth});

/// A piece of text as drawn (usually one PDF text object). [charSpacing]: extra space between characters (PDF Tc,
/// points); the PDFium reader doesn't expose it yet, so it is 0 until it does.
class TextPiece {
  const TextPiece(this.text, this.box, {this.size = 11, this.bold = false, this.italic = false, this.font = 'Arial', this.argb = 0xFF000000, this.charSpacing = 0});
  final String text;
  final Rect box;
  final double size; // points
  final bool bold, italic;
  final String font; // Office font name (see [officeFont])
  final int argb;
  final double charSpacing;
}

/// A run of text with one style. [field] = a Word field instead of text (PAGE, NUMPAGES).
class StyledRun {
  const StyledRun(this.text, {this.size = 11, this.bold = false, this.italic = false, this.font = 'Arial', this.argb = 0xFF000000, this.field, this.charSpacingPt = 0});
  final String text;
  final double size;
  final bool bold, italic;
  final String font;
  final int argb;
  final String? field;
  final double charSpacingPt; // extra character spacing (Word w:spacing); 0 = none

  bool sameStyle(StyledRun o) =>
      (size - o.size).abs() < .6 && bold == o.bold && italic == o.italic && font == o.font && argb == o.argb && field == null && o.field == null && (charSpacingPt - o.charSpacingPt).abs() < .1;
  StyledRun withText(String t) => StyledRun(t, size: size, bold: bold, italic: italic, font: font, argb: argb, field: field, charSpacingPt: charSpacingPt);
}

/// Weight and slant read from a PDF font name ("Arial-BoldItalicMT", "Calibri,Bold", "MinionPro-Semibold"), for
/// fonts whose descriptor flags miss them.
({bool bold, bool italic}) styleFromName(String pdfName) {
  final n = pdfName.toLowerCase();
  // "It" is Adobe's italic suffix ("MinionPro-SemiboldIt", "MyriadPro-It").
  return (
    bold: RegExp(r'bold|black|heavy|semibold|demibold|extrabold|ultrabold').hasMatch(n),
    italic: RegExp(r'italic|oblique|slanted|(bold|light|black|medium|regular|book|cond|[-,])it$').hasMatch(n),
  );
}

/// Marker kinds of a list paragraph. The bullet's glyph is kept in [LayoutParagraph.listText].
enum ListKind { bullet, decimal, lowerLetter, upperLetter, lowerRoman, upperRoman }

enum ParaAlign { left, center, right, justify }

final _rtlChars = RegExp(r'[֐-ࣿיִ-﷿ﹰ-﻿]');
final _latinChars = RegExp(r'[A-Za-z]');

class LayoutLine {
  const LayoutLine(this.box, this.runs, {this.rtl = false, this.tabs = const []});
  final Rect box;
  final List<StyledRun> runs;
  final bool rtl;
  final List<double> tabs; // where the text after each tab starts (x, points)
  String get text => runs.map((r) => r.text).join();
  double get size => runs.isEmpty ? 11 : runs.map((r) => r.size).reduce(math.max);
  bool get allBold => runs.every((r) => r.bold || r.text.trim().isEmpty);
}

sealed class LayoutBlock {
  const LayoutBlock(this.box, {this.floating = false, this.column = -1});
  final Rect box;
  final bool floating; // kept at its exact place on the page instead of in the text flow (side-by-side content)
  final int column; // text column of a multi-column page ([LayoutPage.columns]); -1 = full width
}

class LayoutParagraph extends LayoutBlock {
  const LayoutParagraph(
    super.box,
    this.runs, {
    this.align = ParaAlign.left,
    this.indent = 0,
    this.rtl = false,
    this.lineSpacing = 0,
    this.lines = 1,
    this.tabs = const [],
    this.listKind,
    this.listText = '',
    this.listStart = 1,
    this.hanging = 0,
    super.floating,
    super.column,
  });
  final List<StyledRun> runs;
  final List<double> tabs; // tab stops (x, points): the text after a tab starts where it did in the PDF
  final int lines; // how many lines it has in the PDF
  final ParaAlign align;
  final double indent; // from the text column's left edge (a list item: where its text starts)
  final bool rtl;
  final double lineSpacing; // distance between the lines' tops in the PDF (0 = one line / automatic)
  final ListKind? listKind; // a list item: its marker was removed from [runs]
  final String listText; // the marker as written ("•", "1.", "a)")
  final int listStart; // the number the marker shows (1 for bullets)
  final double hanging; // list item: how far the marker hangs left of the text
  double get size => runs.isEmpty ? 11 : runs.map((r) => r.size).reduce(math.max);

  LayoutParagraph copyWith({List<StyledRun>? runs, double? indent, bool? floating, int? column}) => LayoutParagraph(
    box,
    runs ?? this.runs,
    align: align,
    indent: indent ?? this.indent,
    rtl: rtl,
    lineSpacing: lineSpacing,
    lines: lines,
    tabs: tabs,
    listKind: listKind,
    listText: listText,
    listStart: listStart,
    hanging: hanging,
    floating: floating ?? this.floating,
    column: column ?? this.column,
  );
}

class LayoutTable extends LayoutBlock {
  const LayoutTable(
    super.box,
    this.rows, {
    this.size = 10,
    this.borders = true,
    this.font = 'Arial',
    this.boldHeader = false,
    this.cols = const [],
    this.rowY = const [],
    this.rowH = const [],
    this.rightAligned = const [],
    this.styles = const [],
    this.spans = const [],
    super.floating,
    super.column,
  });
  final List<List<String>> rows;
  final List<List<StyledRun?>> styles; // each cell's font, size, weight and colour in the PDF (null: the table's)
  final List<List<int>> spans; // per cell: how many columns its text spans (1; 0 = covered by the cell before it)
  final List<(double, double)> cols; // where each column's text starts and ends (empty: sized by content)
  final List<double> rowY; // each row's vertical centre
  final List<double> rowH; // and the height of its text
  final List<bool> rightAligned; // amount columns
  final double size;
  final bool borders; // false: text laid out in columns, not a real table
  final String font;
  final bool boldHeader; // the first row is bold in the PDF

  int spanOf(int r, int c) => r < spans.length && c < spans[r].length ? spans[r][c] : 1;

  LayoutTable copyWith({bool? floating, int? column}) => LayoutTable(
    box,
    rows,
    size: size,
    borders: borders,
    font: font,
    boldHeader: boldHeader,
    cols: cols,
    rowY: rowY,
    rowH: rowH,
    rightAligned: rightAligned,
    styles: styles,
    spans: spans,
    floating: floating ?? this.floating,
    column: column ?? this.column,
  );

  /// The cells' edges on the page: column borders half-way between the text columns, row borders between the
  /// rows' text (empty when the table has no geometry).
  ({List<double> xs, List<double> ys}) edges() {
    final n = rows.length, w = rows.map((r) => r.length).fold(0, math.max);
    if (cols.length != w || rowY.length != n || rowH.length != n || n == 0) return (xs: const [], ys: const []);
    return (
      xs: [cols.first.$1 - 2, for (var c = 1; c < w; c++) (cols[c - 1].$2 + cols[c].$1) / 2, cols.last.$2 + 2],
      ys: [rowY.first - rowH.first / 2, for (var r = 0; r < n; r++) rowY[r] + rowH[r] / 2],
    );
  }
}

class LayoutImage extends LayoutBlock {
  const LayoutImage(super.box, this.png, this.pixelWidth, this.pixelHeight, {super.floating, super.column}); // floating: behind the text
  final Uint8List png;
  final int pixelWidth, pixelHeight;
}

class LayoutPage {
  const LayoutPage(
    this.width,
    this.height,
    this.blocks,
    this.lines, {
    required this.left,
    required this.top,
    required this.right,
    required this.bottom,
    this.shapes = const [],
    this.columns = const [],
  });
  final double width, height;
  final List<LayoutBlock> blocks; // body, reading order; floating pictures are here too
  final List<LayoutShape> shapes; // coloured areas, outlines and rules, in drawing order
  final List<LayoutLine> lines; // every line, running headers/footers included (PowerPoint places them all)
  final double left, top, right, bottom; // margins
  final List<(double, double)> columns; // x-ranges of the page's text columns (newspaper layout); empty = one
}

/// What the page draws under a table cell: its fill and the rules along its edges (with their colour and width).
typedef CellDecor = ({int? fill, int? top, int? bottom, int? left, int? right, double rule});

/// Each cell's fill and borders from the shapes drawn under the table, and which shapes the cells account for
/// (so a writer that draws the cells' decoration need not draw those shapes again). Empty when [t] has no geometry.
({List<List<CellDecor>> cells, Set<int> consumed}) cellDecor(LayoutTable t, List<LayoutShape> shapes) {
  final (:xs, :ys) = t.edges();
  if (xs.isEmpty) return (cells: const [], consumed: const {});
  final near = t.box.inflate(24);
  // Rules: thin fills and the four edges of outlined rectangles, as (horizontal?, position, from, to, colour, width).
  final rules = <(bool, double, double, double, int, double, int)>[];
  final fills = <(Rect, int, int)>[];
  for (final (i, s) in shapes.indexed) {
    final b = s.box;
    if (!near.overlaps(b)) continue;
    final thin = math.min(b.width, b.height) <= 2.5 && math.max(b.width, b.height) > 4;
    if (s.fill != null && thin) {
      final h = b.width > b.height;
      rules.add((h, h ? b.center.dy : b.center.dx, h ? b.left : b.top, h ? b.right : b.bottom, s.fill!, math.min(b.width, b.height), i));
    } else if (s.fill != null && (s.fill! & 0xFFFFFF) != 0xFFFFFF && ((s.fill! >> 24) & 0xff) > 0x30 && b.width < t.box.width * 1.6 + 48 && b.height < t.box.height + 48) {
      fills.add((b, s.fill!, i));
    }
    if (s.stroke != null) {
      rules.addAll([
        (true, b.top, b.left, b.right, s.stroke!, s.strokeWidth, i),
        (true, b.bottom, b.left, b.right, s.stroke!, s.strokeWidth, i),
        (false, b.left, b.top, b.bottom, s.stroke!, s.strokeWidth, i),
        (false, b.right, b.top, b.bottom, s.stroke!, s.strokeWidth, i),
      ]);
    }
  }
  final consumed = <int>{};
  // The rule along a cell edge: anywhere between the texts of the two rows (columns) it separates — cell padding
  // keeps rules a few points away from the text — and within a row's height (24 points) of an outer edge; it must
  // run along at least half the edge. The nearest to the edge wins.
  (int, double)? along(bool horizontal, double at, double lo, double hi, double from, double to) {
    int? bestI;
    var bestPos = 0.0;
    (int, double)? found;
    for (final (h, pos, a, b, color, width, i) in rules) {
      if (h != horizontal || pos < lo || pos > hi || math.min(b, to) - math.max(a, from) < (to - from) * .5) continue;
      if (bestI == null || (pos - at).abs() < (bestPos - at).abs()) {
        bestI = i;
        bestPos = pos;
        found = (color, width);
      }
    }
    if (bestI != null) consumed.add(bestI);
    return found;
  }

  final w = xs.length - 1, n = ys.length - 1;
  (double, double) yRange(int r) => (r == 0 ? ys[0] - t.rowH[0] : ys[r] - 1, r == n ? ys[n] + t.rowH[n - 1] : t.rowY[r] - t.rowH[r] / 2 + 1);
  (double, double) xRange(int c) => (c == 0 ? xs[0] - 24 : t.cols[c - 1].$2 - 1, c == w ? xs[w] + 24 : t.cols[c].$1 + 1);

  final cells = <List<CellDecor>>[];
  for (var r = 0; r < t.rows.length; r++) {
    final row = <CellDecor>[];
    for (var c = 0; c < t.rows[r].length; c++) {
      final cell = Rect.fromLTRB(xs[c], ys[r], xs[c + 1], ys[r + 1]);
      int? fill;
      var area = double.infinity;
      for (final (b, color, i) in fills) {
        if (!b.contains(cell.center) || b.width * b.height >= area) continue;
        fill = color;
        area = b.width * b.height;
        consumed.add(i);
      }
      final (t0, t1) = yRange(r);
      final (b0, b1) = yRange(r + 1);
      final (l0, l1) = xRange(c);
      final (r0, r1) = xRange(c + 1);
      final top = along(true, cell.top, t0, t1, cell.left, cell.right), bottom = along(true, cell.bottom, b0, b1, cell.left, cell.right);
      final left = along(false, cell.left, l0, l1, cell.top, cell.bottom), right = along(false, cell.right, r0, r1, cell.top, cell.bottom);
      row.add((fill: fill, top: top?.$1, bottom: bottom?.$1, left: left?.$1, right: right?.$1, rule: [top, bottom, left, right].whereType<(int, double)>().map((e) => e.$2).fold(0.0, math.max)));
    }
    cells.add(row);
  }
  // Only shapes that lie within the table are the cells' own: a page-wide band stays a shape too.
  consumed.removeWhere((i) => !t.box.inflate(12).contains(shapes[i].box.topLeft) || !t.box.inflate(12).contains(shapes[i].box.bottomRight));
  return (cells: cells, consumed: consumed);
}

/// Office font for a PDF font: its real family, spelled as Office knows it when it's a common one
/// ("ABCDEF+TimesNewRomanPS-BoldMT" → Times New Roman, "Calibri-Light" → Calibri Light), else the cleaned family
/// name ("MinionPro-Regular" → Minion Pro: Office substitutes if it's absent); a meaningless name ("F12") becomes
/// the closest generic one for [family] (sans / serif / mono).
String officeFont(String pdfName, String family) {
  final parts = pdfName.replaceFirst(RegExp(r'^[A-Z]{6}\+'), '').split(RegExp(r'[-,]'));
  var n = parts.first.replaceAll(RegExp(r'(PSMT|PS|MT|Std|LT)$'), '');
  // Width and weight names Office keeps as part of the family ("Arial Narrow", "Calibri Light"), wherever they are.
  const families = ['Narrow', 'Condensed', 'Light', 'Black'];
  final extra = [
    for (final p in [n, ...parts.skip(1)])
      for (final f in families)
        if (RegExp('$f(?![a-z])', caseSensitive: false).hasMatch(p) && !RegExp('Ultra$f|Extra$f|Semi$f', caseSensitive: false).hasMatch(p)) f,
  ];
  for (final f in extra) {
    n = n.replaceAll(RegExp(f, caseSensitive: false), '');
  }
  final key = n.toLowerCase().replaceAll(RegExp(r'[^a-z]'), '');
  const known = {
    'arial': 'Arial',
    'helvetica': 'Arial',
    'helveticaneue': 'Arial',
    'timesnewroman': 'Times New Roman',
    'times': 'Times New Roman',
    'timesroman': 'Times New Roman',
    'couriernew': 'Courier New',
    'courier': 'Courier New',
    'calibri': 'Calibri',
    'cambria': 'Cambria',
    'georgia': 'Georgia',
    'verdana': 'Verdana',
    'tahoma': 'Tahoma',
    'garamond': 'Garamond',
    'segoeui': 'Segoe UI',
    'roboto': 'Roboto',
    'opensans': 'Open Sans',
    'inter': 'Inter',
    'lato': 'Lato',
    'montserrat': 'Montserrat',
    'trebuchetms': 'Trebuchet MS',
    'bookantiqua': 'Book Antiqua',
    'palatino': 'Palatino Linotype',
    'palatinolinotype': 'Palatino Linotype',
    'consolas': 'Consolas',
    'century': 'Century',
    'centurygothic': 'Century Gothic',
    'gillsans': 'Gill Sans MT',
    'franklingothic': 'Franklin Gothic Book',
    'notosans': 'Noto Sans',
    'notoserif': 'Noto Serif',
    'dejavusans': 'DejaVu Sans',
    'liberationsans': 'Arial',
    'liberationserif': 'Times New Roman',
    'symbol': 'Symbol',
  };
  final suffix = extra.isEmpty ? '' : ' ${extra.toSet().join(' ')}';
  if (known[key] != null) return '${known[key]!}$suffix';
  // The cleaned name, words split ("MinionPro" → "Minion Pro"), style words dropped; too short to be a name → generic.
  final cleaned = n
      .replaceAll(RegExp(r'(Bold|Italic|Oblique|Regular|Roman|Medium|Semibold|Demibold|Heavy|Book)+$', caseSensitive: false), '')
      .replaceAllMapped(RegExp(r'(?<=[a-z])(?=[A-Z])|(?<=[A-Za-z])(?=\d)|[_.]'), (_) => ' ')
      .replaceAll(RegExp(r'\s+'), ' ')
      .trim();
  if (RegExp(r'^[A-Za-z][A-Za-z ]{2,}').hasMatch(cleaned) && !RegExp(r'^(F|T|TT|C|Font)\s*\d*$', caseSensitive: false).hasMatch(cleaned)) return '$cleaned$suffix';
  return switch (family) {
    'serif' => 'Times New Roman',
    'mono' => 'Courier New',
    _ => 'Arial',
  };
}

final _marker = RegExp(r'^(?<m>[•◦▪■●○‣⁃*]|[-–—]|\(?\d{1,3}[.)]|\(?[a-zA-Z]\)|\(?[ivxl]{1,6}[.)]|\(?[IVXL]{1,6}[.)])[ \t]+');

/// A list marker at the start of [text]: its kind, number and the length of text it occupies (marker and the space
/// after it), or null. Letters count only with a bracket ("a)"), so an initial ("A. Smith") is not a list.
({ListKind kind, String text, int start, int length})? listMarker(String text) {
  final m = _marker.firstMatch(text);
  if (m == null) return null;
  final t = m.namedGroup('m')!, core = t.replaceAll(RegExp(r'[().]'), '');
  int roman(String s) {
    const v = {'i': 1, 'v': 5, 'x': 10, 'l': 50};
    var n = 0;
    final u = s.toLowerCase();
    for (var i = 0; i < u.length; i++) {
      final a = v[u[i]]!, b = i + 1 < u.length ? v[u[i + 1]]! : 0;
      n += a < b ? -a : a;
    }
    return n;
  }

  // A single letter is a letter ("i)" after "h)"), unless it ends with a dot, which only roman numerals may.
  final romanLike = (core.length > 1 || t.endsWith('.')) && RegExp(r'^([ivxl]+|[IVXL]+)$').hasMatch(core);
  final (kind, start) = RegExp(r'^\d').hasMatch(core)
      ? (ListKind.decimal, int.parse(core))
      : romanLike
      ? (core == core.toLowerCase() ? ListKind.lowerRoman : ListKind.upperRoman, roman(core))
      : RegExp(r'^[a-z]$').hasMatch(core)
      ? (ListKind.lowerLetter, core.codeUnitAt(0) - 96)
      : RegExp(r'^[A-Z]$').hasMatch(core)
      ? (ListKind.upperLetter, core.codeUnitAt(0) - 64)
      : (ListKind.bullet, 1);
  return (kind: kind, text: t, start: start, length: m.end);
}

/// Text columns of a page (newspaper or paper layout): the x-ranges of two or more side-by-side columns of prose,
/// or empty. Pieces are split at vertical gutters no narrow piece crosses (a title or a full-width paragraph above
/// the columns may); a column counts when it holds at least three prose lines (several words, no tab, nearly as
/// wide as the column) level with the other columns' — so tables, forms and label/value pairs don't qualify.
List<(double, double)> textColumns(List<TextPiece> pieces, double pageWidth) {
  final ps = pieces.where((p) => p.text.trim().isNotEmpty).toList();
  if (ps.length < 6) return const [];
  final left = ps.map((p) => p.box.left).reduce(math.min), right = ps.map((p) => p.box.right).reduce(math.max);
  final width = right - left;
  if (width < pageWidth * .3) return const [];
  final sizes = ps.map((p) => p.size).toList()..sort();
  final size = sizes[sizes.length ~/ 2];
  final narrow = ps.where((p) => p.box.width < width * .6).toList();
  if (narrow.length < 6) return const [];
  // Gutters come from the pieces that have a neighbour level with them across a gap (the other column's line): a
  // title or a paragraph alone on its line may reach across the gutter without closing it.
  bool level(TextPiece a, TextPiece b) => math.min(a.box.bottom, b.box.bottom) - math.max(a.box.top, b.box.top) > .5 * math.min(a.box.height, b.box.height);
  final paired = [
    for (final p in narrow)
      if (narrow.any((q) => q != p && level(p, q) && math.max(q.box.left - p.box.right, p.box.left - q.box.right) > size * .8)) p,
  ];
  if (paired.length < 6) return const [];
  final spans = paired.map((p) => (p.box.left, p.box.right)).toList()..sort((a, b) => a.$1.compareTo(b.$1));
  final gutters = <(double, double)>[];
  var cover = spans.first.$2;
  for (final (l, r) in spans.skip(1)) {
    if (l - cover > math.max(6, size * .8)) gutters.add((cover, l));
    cover = math.max(cover, r);
  }
  if (gutters.isEmpty || gutters.length > 3) return const [];
  final edges = [
    left,
    for (final g in gutters) ...[g.$1, g.$2],
    right,
  ];
  final cols = [for (var i = 0; i < edges.length; i += 2) (edges[i], edges[i + 1])];
  if (cols.any((c) => c.$2 - c.$1 < width * .2)) return const [];
  bool prose(LayoutLine l, (double, double) c) => !l.text.contains('\t') && RegExp(r'\S+').allMatches(l.text).length >= 4 && l.box.width > (c.$2 - c.$1) * .5;
  final extents = <(double, double)>[];
  for (final c in cols) {
    final lines = groupLines(narrow.where((p) => p.box.center.dx >= c.$1 && p.box.center.dx <= c.$2).toList()).where((l) => prose(l, c)).toList();
    if (lines.length < 3) return const [];
    extents.add((lines.map((l) => l.box.top).reduce(math.min), lines.map((l) => l.box.bottom).reduce(math.max)));
  }
  // Level with each other: the columns' prose shares at least three lines' height.
  final top = extents.map((e) => e.$1).reduce(math.max), bottom = extents.map((e) => e.$2).reduce(math.min);
  return bottom - top < size * 3 ? const [] : cols;
}

/// Pieces → lines: pieces whose vertical extents overlap by half share a line; within a line they go in reading
/// order (right to left for Arabic/Hebrew lines). A wide gap inside a line becomes a tab.
List<LayoutLine> groupLines(List<TextPiece> pieces) {
  final ps = pieces.where((p) => p.text.trim().isNotEmpty && p.box.height > 0).toList()..sort((a, b) => a.box.center.dy.compareTo(b.box.center.dy));
  final groups = <List<TextPiece>>[];
  final spans = <Rect>[];
  for (final p in ps) {
    var target = -1;
    for (var g = groups.length - 1; g >= 0 && g >= groups.length - 4; g--) {
      final s = spans[g];
      final overlap = math.min(s.bottom, p.box.bottom) - math.max(s.top, p.box.top);
      if (overlap > .5 * math.min(s.height, p.box.height)) {
        target = g;
        break;
      }
    }
    if (target < 0) {
      groups.add([p]);
      spans.add(p.box);
    } else {
      groups[target].add(p);
      spans[target] = spans[target].expandToInclude(p.box);
    }
  }
  final lines = <LayoutLine>[];
  for (final g in groups) {
    final text = g.map((p) => p.text).join();
    final rtl = _rtlChars.allMatches(text).length > _latinChars.allMatches(text).length;
    g.sort((a, b) => rtl ? b.box.right.compareTo(a.box.right) : a.box.left.compareTo(b.box.left));
    final runs = <StyledRun>[];
    final tabs = <double>[];
    TextPiece? prev;
    for (final p in g) {
      var t = p.text;
      if (prev != null) {
        final gap = rtl ? prev.box.left - p.box.right : p.box.left - prev.box.right;
        final size = math.max(prev.size, p.size);
        final spaced = prev.text.endsWith(' ') || t.startsWith(' ');
        if (gap > size * 2.2) {
          t = '\t${t.trimLeft()}';
          tabs.add(rtl ? p.box.right : p.box.left);
        } else if (gap > size * .18 && !spaced) {
          t = ' $t';
        }
      }
      final r = StyledRun(t, size: p.size, bold: p.bold, italic: p.italic, font: p.font, argb: p.argb, charSpacingPt: p.charSpacing);
      if (runs.isNotEmpty && runs.last.sameStyle(r)) {
        runs[runs.length - 1] = runs.last.withText(runs.last.text + t);
      } else {
        runs.add(r);
      }
      prev = p;
    }
    if (runs.isNotEmpty) runs[runs.length - 1] = runs.last.withText(runs.last.text.trimRight());
    if (runs.isNotEmpty) runs[0] = runs.first.withText(runs.first.text.trimLeft());
    lines.add(LayoutLine(g.map((p) => p.box).reduce((a, b) => a.expandToInclude(b)), runs, rtl: rtl, tabs: tabs));
  }
  lines.sort((a, b) => a.box.top.compareTo(b.box.top));
  return lines;
}

/// Key of a header/footer line for comparing pages: zone + text with numbers blanked ("Page 3 of 9" ≈ "Page 4 of 9").
String? runningKey(LayoutLine l, double pageHeight) {
  final zone = l.box.bottom < pageHeight * .1
      ? 'H'
      : l.box.top > pageHeight * .9
      ? 'F'
      : null;
  if (zone == null) return null;
  final t = l.text.trim().toLowerCase().replaceAll(RegExp(r'\d+'), '#').replaceAll(RegExp(r'\s+'), ' ');
  return t.isEmpty ? null : '$zone$t';
}

/// Header/footer lines that repeat on at least half the pages (two at least).
Set<String> runningKeys(List<({double height, List<LayoutLine> lines})> pages) {
  if (pages.length < 2) return const {};
  final seen = <String, Set<int>>{};
  for (final (i, p) in pages.indexed) {
    for (final l in p.lines) {
      final k = runningKey(l, p.height);
      if (k != null) (seen[k] ??= {}).add(i);
    }
  }
  final need = math.max(2, (pages.length / 2).ceil());
  return {
    for (final e in seen.entries)
      if (e.value.length >= need) e.key,
  };
}

/// A repeated header/footer line as a Word paragraph: its page number becomes a PAGE field and the page count a
/// NUMPAGES field, so every page shows its own.
LayoutParagraph runningParagraph(LayoutLine l, int page, int total, double pageWidth) {
  final runs = <StyledRun>[];
  for (final r in l.runs) {
    var last = 0;
    for (final m in RegExp(r'\d+').allMatches(r.text)) {
      final n = int.parse(m.group(0)!);
      final field = n == page ? 'PAGE' : (n == total && total != page ? 'NUMPAGES' : null);
      if (field == null) continue;
      if (m.start > last) runs.add(r.withText(r.text.substring(last, m.start)));
      runs.add(StyledRun(m.group(0)!, size: r.size, bold: r.bold, italic: r.italic, font: r.font, argb: r.argb, field: field));
      last = m.end;
    }
    if (last < r.text.length) runs.add(r.withText(r.text.substring(last)));
  }
  final c = l.box.center.dx;
  final align = (c - pageWidth / 2).abs() < pageWidth * .08
      ? ParaAlign.center
      : c > pageWidth / 2
      ? ParaAlign.right
      : ParaAlign.left;
  return LayoutParagraph(l.box, runs, align: align, rtl: l.rtl, tabs: l.tabs);
}

/// Words of a text piece with boxes split in proportion to characters (pieces are usually a word or a cell), for
/// table detection: the columns come out where the PDF really put them.
List<PositionedWord> _words(TextPiece p) {
  final t = p.text;
  if (t.trim().isEmpty) return const [];
  final perChar = p.box.width / t.length;
  return [for (final m in RegExp(r'\S+').allMatches(t)) (text: m.group(0)!, box: Rect.fromLTWH(p.box.left + m.start * perChar, p.box.top, (m.end - m.start) * perChar, p.box.height))];
}

/// Tables where the words of [pieces] line up in columns, and paragraphs from the other lines, for one text flow
/// (a page, or one column of it). [left]/[right]: the flow's column, or null for the text's own extent.
({List<LayoutTable> tables, List<LayoutParagraph> paragraphs, double left, double right}) _flow(
  List<TextPiece> pieces,
  List<LayoutLine> body,
  List<LayoutShape> shapes,
  double width, {
  double? left,
  double? right,
}) {
  // Tables: only from lines that really have separate cells (a tab or several wide gaps).
  final tables = <LayoutTable>[];
  final words = [for (final p in pieces) ..._words(p)];
  for (final t in extractTablesWithBounds(words, gapFactor: 1.4)) {
    if (t.rows.first.length < 2) continue;
    final cells = t.rows.expand((r) => r).where((c) => c.isNotEmpty).toList();
    final avg = cells.isEmpty ? 0 : cells.map((c) => c.length).reduce((a, b) => a + b) / cells.length;
    final inside = body.where((l) => t.box.inflate(1).contains(l.box.center)).toList();
    final size = inside.isEmpty ? 10.0 : inside.map((l) => l.size).reduce(math.min);
    final fonts = [
      for (final l in inside)
        for (final r in l.runs) r.font,
    ];
    final font = fonts.isEmpty ? 'Arial' : (fonts.toSet().toList()..sort((a, b) => fonts.where((f) => f == b).length.compareTo(fonts.where((f) => f == a).length))).first;
    final topRow = inside.where((l) => (l.box.center.dy - inside.first.box.center.dy).abs() < l.box.height / 2);
    final boldHeader = inside.length > topRow.length && topRow.every((l) => l.allBold) && inside.any((l) => !l.allBold);
    // With the page's own lines and colours redrawn (shapes), the table adds no borders of its own.
    final borders = shapes.isEmpty && !(t.rows.first.length == 2 && avg > 40);
    // Each cell keeps the style of the first text drawn in it; a piece reaching across empty neighbouring cells
    // (a heading over several columns) spans them.
    final styles = [for (final r in t.rows) List<StyledRun?>.filled(r.length, null)];
    final spans = [for (final r in t.rows) List<int>.filled(r.length, 1)];
    for (final p in pieces) {
      if (!t.box.inflate(1).contains(p.box.center) || t.rowY.isEmpty || t.cols.isEmpty) continue;
      var row = 0, col = 0;
      for (var r = 1; r < t.rowY.length; r++) {
        if ((p.box.center.dy - t.rowY[r]).abs() < (p.box.center.dy - t.rowY[row]).abs()) row = r;
      }
      col = columnOfSpan(t.cols, p.box.left, p.box.right);
      if (row >= styles.length || col >= styles[row].length) continue;
      styles[row][col] ??= StyledRun('', size: p.size, bold: p.bold, italic: p.italic, font: p.font, argb: p.argb);
      var n = 1;
      while (col + n < t.cols.length && col + n < t.rows[row].length && t.rows[row][col + n].isEmpty && p.box.right > t.cols[col + n].$1 + 2 && spans[row][col + n] == 1) {
        n++;
      }
      if (n > 1 && spans[row][col] == 1) {
        spans[row][col] = n;
        for (var k = 1; k < n; k++) {
          spans[row][col + k] = 0;
        }
      }
    }
    tables.add(
      LayoutTable(
        t.box,
        t.rows,
        size: size,
        borders: borders,
        font: font,
        boldHeader: boldHeader,
        cols: t.cols,
        rowY: t.rowY,
        rowH: t.rowH,
        rightAligned: t.rightAligned,
        styles: styles,
        spans: spans,
      ),
    );
  }
  // Paragraphs from the text outside the tables, regrouped: a line that ran into a table beside it ("Remarks:"
  // next to "Subtotal: 264.71") loses the table's part instead of repeating it.
  final text = groupLines([
    for (final p in pieces)
      if (!tables.any((t) => t.box.inflate(1).contains(p.box.center))) p,
  ]);
  final l = left ?? (text.isEmpty ? width * .1 : text.map((x) => x.box.left).reduce(math.min));
  final r = right ?? (text.isEmpty ? width * .9 : text.map((x) => x.box.right).reduce(math.max));
  return (tables: tables, paragraphs: paragraphs(text, l, r), left: l, right: r);
}

/// One page's body: tables where the words line up in columns, paragraphs from the other lines, pictures in place,
/// and the page's coloured areas and rules ([shapes]). A page whose text sits in side-by-side columns of prose
/// ([textColumns]) gets one flow per column ([LayoutPage.columns], blocks tagged with their column); a title or a
/// paragraph across the columns stays full width (column -1).
LayoutPage layoutPage(double width, double height, List<TextPiece> pieces, {List<LayoutImage> images = const [], Set<String> running = const {}, List<LayoutShape> shapes = const []}) {
  final all = groupLines(pieces);
  final runningBoxes = [
    for (final l in all)
      if (running.contains(runningKey(l, height))) l.box.inflate(.5),
  ];
  final bodyPieces = [
    for (final p in pieces)
      if (!runningBoxes.any((b) => b.contains(p.box.center))) p,
  ];
  final bodyLines = [
    for (final l in all)
      if (!running.contains(runningKey(l, height))) l,
  ];
  // A picture over text (stamp, signature) or behind a whole page stays at its exact place instead of pushing text.
  final placed = [for (final im in images) im.floating || all.any((l) => l.box.overlaps(im.box.deflate(1))) ? LayoutImage(im.box, im.png, im.pixelWidth, im.pixelHeight, floating: true) : im];
  var columns = textColumns(bodyPieces, width);
  final tables = <LayoutTable>[];
  List<LayoutBlock> blocks;
  double left, right;
  if (columns.isEmpty) {
    final f = _flow(bodyPieces, bodyLines, shapes, width);
    tables.addAll(f.tables);
    (left, right) = (f.left, f.right);
    blocks = sideBySide([...f.paragraphs, ...tables, ...placed]..sort((a, b) => a.box.top.compareTo(b.box.top)));
  } else {
    // Which column a box belongs to: -1 when it reaches across a gutter.
    int colOf(Rect b) {
      for (final (k, c) in columns.indexed) {
        if (b.center.dx >= c.$1 && b.center.dx <= c.$2) return b.left < c.$1 - 2 || b.right > c.$2 + 2 ? -1 : k;
      }
      return -1;
    }

    blocks = [];
    for (var k = -1; k < columns.length; k++) {
      final ps = bodyPieces.where((p) => colOf(p.box) == k).toList();
      final ims = placed.where((im) => colOf(im.box) == k).toList();
      if (ps.isEmpty && ims.isEmpty) continue;
      final f = _flow(ps, bodyLines, shapes, width, left: k < 0 ? null : columns[k].$1, right: k < 0 ? null : columns[k].$2);
      tables.addAll(f.tables);
      blocks.addAll([
        for (final b in sideBySide([...f.paragraphs, ...f.tables, ...ims]..sort((a, b) => a.box.top.compareTo(b.box.top))))
          switch (b) {
            LayoutParagraph() => b.copyWith(column: k),
            LayoutTable() => b.copyWith(column: k),
            LayoutImage() => LayoutImage(b.box, b.png, b.pixelWidth, b.pixelHeight, floating: b.floating, column: k),
          },
      ]);
    }
    left = columns.first.$1;
    right = columns.last.$2;
    // Full-width content between the columns (a figure caption across them) can't be laid out as Word columns:
    // the columns' blocks then keep their places as text boxes instead.
    final inCols = blocks.where((b) => b.column >= 0 && !(b is LayoutImage && b.floating)).map((b) => b.box);
    final wide = blocks.where((b) => b.column < 0 && !(b is LayoutImage && b.floating)).map((b) => b.box);
    if (inCols.isNotEmpty) {
      final top = inCols.map((b) => b.top).reduce(math.min), bottom = inCols.map((b) => b.bottom).reduce(math.max);
      if (wide.any((b) => b.top > top && b.bottom < bottom)) {
        columns = const [];
        blocks = sideBySide([for (final b in blocks) b is LayoutParagraph && b.floating ? b.copyWith(floating: false) : b]..sort((a, b) => a.box.top.compareTo(b.box.top)));
      }
    }
  }
  final content = [
    for (final b in blocks)
      if (b is! LayoutImage || !b.floating) b.box,
  ];
  final top = content.isEmpty ? 72.0 : content.map((r) => r.top).reduce(math.min);
  final bottom = content.isEmpty ? 72.0 : height - content.map((r) => r.bottom).reduce(math.max);
  return LayoutPage(
    width,
    height,
    blocks,
    all,
    left: left.clamp(18.0, width / 3),
    // Word's text column reaches the widest content (tables too) plus a little room, so a line that ended at the
    // PDF's right edge doesn't wrap in a font a hair wider.
    right: (width - math.max(right, tables.fold(right, (r, t) => math.max(r, t.box.right))) - 4).clamp(18.0, width / 3),
    top: top.clamp(18.0, height / 4),
    bottom: bottom.clamp(18.0, height / 4),
    shapes: shapes,
    columns: columns,
  );
}

/// [b] taken out of the text flow, to be kept at its exact place.
LayoutBlock floated(LayoutBlock b) => switch (b) {
  LayoutParagraph() => b.copyWith(floating: true),
  LayoutTable() => b.copyWith(floating: true),
  LayoutImage() => LayoutImage(b.box, b.png, b.pixelWidth, b.pixelHeight, floating: true, column: b.column),
};

/// Side-by-side content (an address next to invoice details, bank lines next to a stamp): Word's text flows one
/// block under the other, so a block sharing its height with one already in the flow beside it floats instead —
/// preferably the table (Word positions tables natively), else the later block. [blocks] are in reading order.
List<LayoutBlock> sideBySide(List<LayoutBlock> blocks) {
  bool beside(Rect a, Rect b) => math.min(a.bottom, b.bottom) - math.max(a.top, b.top) > 1 && (a.right < b.left || b.right < a.left);
  final flow = <LayoutBlock>[];
  final out = <LayoutBlock>[];
  for (final b in blocks) {
    if (b.floating) {
      out.add(b);
      continue;
    }
    final clash = [
      for (final a in flow)
        if (beside(a.box, b.box)) a,
    ];
    if (clash.isEmpty) {
      flow.add(b);
      out.add(b);
    } else if (b is! LayoutTable && clash.every((a) => a is LayoutTable)) {
      for (final t in clash) {
        flow.remove(t);
        out[out.indexOf(t)] = floated(t);
      }
      flow.add(b);
      out.add(b);
    } else {
      out.add(floated(b));
    }
  }
  return out;
}

/// Lines → paragraphs: a new paragraph starts after extra vertical space, a size or weight change, a different
/// indent, or when the previous line stopped well short of the right edge or with room left for the next line's first
/// word. Alignment comes from how the lines sit in the column [left]..[right].
List<LayoutParagraph> paragraphs(List<LayoutLine> lines, double left, double right) {
  final groups = <List<LayoutLine>>[];
  for (final l in lines) {
    final cur = groups.isEmpty ? null : groups.last;
    final prev = cur?.last;
    var newPara = prev == null;
    if (prev != null) {
      final size = prev.size;
      final gap = l.box.top - prev.box.bottom;
      final firstLineIndent = cur!.length == 1 && prev.box.left > l.box.left && prev.box.left - l.box.left < size * 4;
      // A list item's first line starts at its marker; the lines after it hang to the right of it.
      final hanging = cur.length == 1 && !prev.rtl && listMarker(prev.text) != null && l.box.left > prev.box.left && l.box.left - prev.box.left < size * 4;
      final markerTab = !prev.rtl && listMarker(prev.text)?.text.length == prev.text.indexOf('\t'); // "•\ttext": the tab is the marker's gap
      // The next line's first word would have fitted at the end of this line (the width judged by this paragraph's
      // lines and the next one): this line ended its paragraph (round 10: a title 3.8 em shorter than the line under
      // it, at a 1.57× line pitch, merged into it).
      final reach = cur.fold(l.box.right, (r, x) => math.max(r, x.box.right));
      final firstWord = l.box.width / math.max(1, l.text.length) * (l.text.split(' ').first.length + 1);
      final wordFitted = !l.rtl && prev.box.right + firstWord < reach - size;
      newPara =
          gap > prev.box.height * .8 ||
          gap < -prev.box.height * .3 ||
          (l.size - prev.size).abs() > prev.size * .15 ||
          l.text.contains('\t') ||
          (prev.text.contains('\t') && !markerTab) || // a line with a wide gap is a label and its value, never prose
          l.allBold != prev.allBold ||
          l.rtl != prev.rtl ||
          (!firstLineIndent && !hanging && (l.box.left - prev.box.left).abs() > size * 1.5) ||
          prev.box.right < right - size * 4 ||
          wordFitted ||
          l.text.startsWith('\t') ||
          (!l.rtl && listMarker(l.text) != null);
    }
    if (newPara) {
      groups.add([l]);
    } else {
      cur!.add(l);
    }
  }
  final width = math.max(1.0, right - left), centre = (left + right) / 2;
  final tol = math.max(3.0, width * .02);
  return [
    for (final g in groups)
      () {
        // A lone short line can sit at the centre by chance: with a list marker near the column's left it is a list item.
        final item = g.length == 1 && listMarker(g.first.text) != null && g.first.box.left - left < g.first.size * 4;
        final centred = !item && g.every((l) => (l.box.center.dx - centre).abs() < tol) && g.any((l) => l.box.left > left + tol * 2);
        final righted = !centred && g.every((l) => (l.box.right - right).abs() < tol) && g.any((l) => l.box.left > left + width * .15);
        final justified = !centred && !righted && g.length >= 2 && g.take(g.length - 1).every((l) => (l.box.right - right).abs() < tol);
        final align = centred
            ? ParaAlign.center
            : righted
            ? ParaAlign.right
            : justified
            ? ParaAlign.justify
            : ParaAlign.left;
        final runs = <StyledRun>[];
        for (final (i, l) in g.indexed) {
          for (final (k, r) in l.runs.indexed) {
            var t = r.text;
            if (i > 0 && k == 0) {
              final before = runs.isEmpty ? '' : runs.last.text;
              // "exam-" + "ple" → "example"; otherwise the line break is a space.
              if (before.endsWith('-') && t.isNotEmpty && t[0].toLowerCase() == t[0] && t[0].toUpperCase() != t[0]) {
                runs[runs.length - 1] = runs.last.withText(before.substring(0, before.length - 1));
              } else {
                t = ' $t';
              }
            }
            final run = r.withText(t);
            if (runs.isNotEmpty && runs.last.sameStyle(run)) {
              runs[runs.length - 1] = runs.last.withText(runs.last.text + t);
            } else {
              runs.add(run);
            }
          }
        }
        final box = g.map((l) => l.box).reduce((a, b) => a.expandToInclude(b));
        var indent = align == ParaAlign.left || align == ParaAlign.justify ? math.max(0.0, g.map((l) => l.box.left).reduce(math.min) - left) : 0.0;
        final pitch = g.length < 2 ? 0.0 : (g.last.box.top - g.first.box.top) / (g.length - 1);
        var tabs = [for (final l in g) ...l.tabs];
        // A list item: the marker leaves the text (Word numbers the paragraph itself) and the text's indent is where
        // it started in the PDF: at the tab after the marker, where the next line starts, or past the marker's width.
        final first = g.first;
        final marker = first.rtl || align != ParaAlign.left && align != ParaAlign.justify ? null : listMarker(first.text);
        var hanging = 0.0;
        if (marker != null && runs.isNotEmpty) {
          var drop = marker.length;
          while (drop > 0 && runs.isNotEmpty) {
            final r = runs.first;
            if (r.text.length <= drop) {
              drop -= r.text.length;
              runs.removeAt(0);
            } else {
              runs[0] = r.withText(r.text.substring(drop));
              drop = 0;
            }
          }
          final size = first.size;
          final textLeft = first.text.substring(0, marker.length).contains('\t') && first.tabs.isNotEmpty
              ? first.tabs.first
              : g.length > 1 && g[1].box.left > first.box.left + size * .5
              ? g[1].box.left
              : first.box.left + marker.text.length * size * .55 + size * .3;
          if (first.text.substring(0, marker.length).contains('\t') && tabs.isNotEmpty) tabs = tabs.sublist(1);
          hanging = math.max(size * .6, textLeft - first.box.left);
          indent = math.max(0, textLeft - left);
        }
        return LayoutParagraph(
          box,
          runs,
          align: align,
          indent: indent < 3 && marker == null ? 0 : indent,
          rtl: first.rtl,
          lineSpacing: pitch > 0 ? pitch : 0,
          lines: g.length,
          tabs: tabs,
          listKind: marker?.kind,
          listText: marker?.text ?? '',
          listStart: marker?.start ?? 1,
          hanging: hanging,
        );
      }(),
  ];
}

import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' show Rect;

import '../pdf/table_extract.dart';

/// Page layout recovered from a PDF for PDF → Word / PowerPoint: styled lines, paragraphs (alignment, indent,
/// spacing), tables, pictures, coloured areas and rules, and the header/footer lines that repeat on every page. All
/// rectangles are PDF points as displayed (top-left origin). Pure code; the PDF reading lives in pdf_to_office.dart.

/// A rectangle drawn on the page: a coloured area ([fill]), an outline ([stroke]), or a rule/border (a thin fill).
typedef LayoutShape = ({Rect box, int? fill, int? stroke, double strokeWidth});

/// A piece of text as drawn (usually one PDF text object).
class TextPiece {
  const TextPiece(this.text, this.box, {this.size = 11, this.bold = false, this.italic = false, this.font = 'Arial', this.argb = 0xFF000000});
  final String text;
  final Rect box;
  final double size; // points
  final bool bold, italic;
  final String font; // Office font name (see [officeFont])
  final int argb;
}

/// A run of text with one style. [field] = a Word field instead of text (PAGE, NUMPAGES).
class StyledRun {
  const StyledRun(this.text, {this.size = 11, this.bold = false, this.italic = false, this.font = 'Arial', this.argb = 0xFF000000, this.field});
  final String text;
  final double size;
  final bool bold, italic;
  final String font;
  final int argb;
  final String? field;

  bool sameStyle(StyledRun o) => (size - o.size).abs() < .6 && bold == o.bold && italic == o.italic && font == o.font && argb == o.argb && field == null && o.field == null;
  StyledRun withText(String t) => StyledRun(t, size: size, bold: bold, italic: italic, font: font, argb: argb, field: field);
}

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
  const LayoutBlock(this.box, {this.floating = false});
  final Rect box;
  final bool floating; // kept at its exact place on the page instead of in the text flow (side-by-side content)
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
    super.floating,
  });
  final List<StyledRun> runs;
  final List<double> tabs; // tab stops (x, points): the text after a tab starts where it did in the PDF
  final int lines; // how many lines it has in the PDF
  final ParaAlign align;
  final double indent; // from the text column's left edge
  final bool rtl;
  final double lineSpacing; // distance between the lines' tops in the PDF (0 = one line / automatic)
  double get size => runs.isEmpty ? 11 : runs.map((r) => r.size).reduce(math.max);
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
    super.floating,
  });
  final List<List<String>> rows;
  final List<List<StyledRun?>> styles; // each cell's font, size, weight and colour in the PDF (null: the table's)
  final List<(double, double)> cols; // where each column's text starts and ends (empty: sized by content)
  final List<double> rowY; // each row's vertical centre
  final List<double> rowH; // and the height of its text
  final List<bool> rightAligned; // amount columns
  final double size;
  final bool borders; // false: text laid out in columns, not a real table
  final String font;
  final bool boldHeader; // the first row is bold in the PDF
}

class LayoutImage extends LayoutBlock {
  const LayoutImage(super.box, this.png, this.pixelWidth, this.pixelHeight, {super.floating}); // floating: behind the text
  final Uint8List png;
  final int pixelWidth, pixelHeight;
}

class LayoutPage {
  const LayoutPage(this.width, this.height, this.blocks, this.lines, {required this.left, required this.top, required this.right, required this.bottom, this.shapes = const []});
  final double width, height;
  final List<LayoutBlock> blocks; // body, reading order; floating pictures are here too
  final List<LayoutShape> shapes; // coloured areas, outlines and rules, in drawing order
  final List<LayoutLine> lines; // every line, running headers/footers included (PowerPoint places them all)
  final double left, top, right, bottom; // margins
}

/// Office font for a PDF font: its real family when it's a common one ("ABCDEF+TimesNewRomanPS-BoldMT" → Times New
/// Roman), else the closest generic one for [family] (sans / serif / mono).
String officeFont(String pdfName, String family) {
  var n = pdfName.replaceFirst(RegExp(r'^[A-Z]{6}\+'), '');
  n = n.split(RegExp(r'[-,]')).first.replaceAll(RegExp(r'(PSMT|PS|MT|Std|Pro|LT)$'), '');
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
  if (known[key] != null) return known[key]!;
  return switch (family) {
    'serif' => 'Times New Roman',
    'mono' => 'Courier New',
    _ => 'Arial',
  };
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
      final r = StyledRun(t, size: p.size, bold: p.bold, italic: p.italic, font: p.font, argb: p.argb);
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
  return [
    for (final m in RegExp(r'\S+').allMatches(t)) (text: m.group(0)!, box: Rect.fromLTWH(p.box.left + m.start * perChar, p.box.top, (m.end - m.start) * perChar, p.box.height)),
  ];
}

/// One page's body: tables where the words line up in columns, paragraphs from the other lines, pictures in place,
/// and the page's coloured areas and rules ([shapes]).
LayoutPage layoutPage(double width, double height, List<TextPiece> pieces, {List<LayoutImage> images = const [], Set<String> running = const {}, List<LayoutShape> shapes = const []}) {
  final all = groupLines(pieces);
  final body = [
    for (final l in all)
      if (!running.contains(runningKey(l, height))) l,
  ];
  final runningBoxes = [
    for (final l in all)
      if (running.contains(runningKey(l, height))) l.box.inflate(.5),
  ];
  // Tables: only from lines that really have separate cells (a tab or several wide gaps).
  final tables = <LayoutTable>[];
  final words = [
    for (final p in pieces)
      if (!runningBoxes.any((b) => b.contains(p.box.center))) ..._words(p),
  ];
  for (final t in extractTablesWithBounds(words, gapFactor: 1.4)) {
    if (t.rows.first.length < 2) continue;
    final cells = t.rows.expand((r) => r).where((c) => c.isNotEmpty).toList();
    final avg = cells.isEmpty ? 0 : cells.map((c) => c.length).reduce((a, b) => a + b) / cells.length;
    final inside = body.where((l) => t.box.inflate(1).contains(l.box.center)).toList();
    final size = inside.isEmpty ? 10.0 : inside.map((l) => l.size).reduce(math.min);
    final fonts = [for (final l in inside) for (final r in l.runs) r.font];
    final font = fonts.isEmpty ? 'Arial' : (fonts.toSet().toList()..sort((a, b) => fonts.where((f) => f == b).length.compareTo(fonts.where((f) => f == a).length))).first;
    final topRow = inside.where((l) => (l.box.center.dy - inside.first.box.center.dy).abs() < l.box.height / 2);
    final boldHeader = inside.length > topRow.length && topRow.every((l) => l.allBold) && inside.any((l) => !l.allBold);
    // With the page's own lines and colours redrawn (shapes), the table adds no borders of its own.
    final borders = shapes.isEmpty && !(t.rows.first.length == 2 && avg > 40);
    // Each cell keeps the style of the first text drawn in it.
    final styles = [for (final r in t.rows) List<StyledRun?>.filled(r.length, null)];
    for (final p in pieces) {
      if (!t.box.inflate(1).contains(p.box.center) || t.rowY.isEmpty || t.cols.isEmpty) continue;
      var row = 0, col = 0;
      for (var r = 1; r < t.rowY.length; r++) {
        if ((p.box.center.dy - t.rowY[r]).abs() < (p.box.center.dy - t.rowY[row]).abs()) row = r;
      }
      double score((double, double) c) => math.min(c.$2, p.box.right) - math.max(c.$1, p.box.left);
      for (var c = 1; c < t.cols.length; c++) {
        if (score(t.cols[c]) > score(t.cols[col])) col = c;
      }
      if (row < styles.length && col < styles[row].length) styles[row][col] ??= StyledRun('', size: p.size, bold: p.bold, italic: p.italic, font: p.font, argb: p.argb);
    }
    tables.add(
      LayoutTable(t.box, t.rows, size: size, borders: borders, font: font, boldHeader: boldHeader, cols: t.cols, rowY: t.rowY, rowH: t.rowH, rightAligned: t.rightAligned, styles: styles),
    );
  }
  // Paragraphs from the text outside the tables, regrouped: a line that ran into a table beside it ("Remarks:"
  // next to "Subtotal: 264.71") loses the table's part instead of repeating it.
  final text = groupLines([
    for (final p in pieces)
      if (!runningBoxes.any((b) => b.contains(p.box.center)) && !tables.any((t) => t.box.inflate(1).contains(p.box.center))) p,
  ]);
  final left = text.isEmpty ? width * .1 : text.map((l) => l.box.left).reduce(math.min);
  final right = text.isEmpty ? width * .9 : text.map((l) => l.box.right).reduce(math.max);
  // A picture over text (stamp, signature) or behind a whole page stays at its exact place instead of pushing text.
  final placed = [
    for (final im in images)
      im.floating || all.any((l) => l.box.overlaps(im.box.deflate(1))) ? LayoutImage(im.box, im.png, im.pixelWidth, im.pixelHeight, floating: true) : im,
  ];
  final blocks = sideBySide([...paragraphs(text, left, right), ...tables, ...placed]..sort((a, b) => a.box.top.compareTo(b.box.top)));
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
  );
}

/// [b] taken out of the text flow, to be kept at its exact place.
LayoutBlock floated(LayoutBlock b) => switch (b) {
  LayoutParagraph() => LayoutParagraph(b.box, b.runs, align: b.align, indent: b.indent, rtl: b.rtl, lineSpacing: b.lineSpacing, lines: b.lines, tabs: b.tabs, floating: true),
  LayoutTable() => LayoutTable(
    b.box,
    b.rows,
    size: b.size,
    borders: b.borders,
    font: b.font,
    boldHeader: b.boldHeader,
    cols: b.cols,
    rowY: b.rowY,
    rowH: b.rowH,
    rightAligned: b.rightAligned,
    styles: b.styles,
    floating: true,
  ),
  LayoutImage() => LayoutImage(b.box, b.png, b.pixelWidth, b.pixelHeight, floating: true),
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
/// indent, or when the previous line stopped well short of the right edge. Alignment comes from how the lines sit
/// in the column [left]..[right].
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
      newPara =
          gap > prev.box.height * .8 ||
          gap < -prev.box.height * .3 ||
          (l.size - prev.size).abs() > prev.size * .15 ||
          l.text.contains('\t') ||
          prev.text.contains('\t') || // a line with a wide gap is a label and its value, never prose
          l.allBold != prev.allBold ||
          l.rtl != prev.rtl ||
          (!firstLineIndent && (l.box.left - prev.box.left).abs() > size * 1.5) ||
          prev.box.right < right - size * 4 ||
          l.text.startsWith('\t');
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
        final centred = g.every((l) => (l.box.center.dx - centre).abs() < tol) && g.any((l) => l.box.left > left + tol * 2);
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
        final indent = align == ParaAlign.left || align == ParaAlign.justify ? math.max(0.0, g.map((l) => l.box.left).reduce(math.min) - left) : 0.0;
        final pitch = g.length < 2 ? 0.0 : (g.last.box.top - g.first.box.top) / (g.length - 1);
        return LayoutParagraph(
          box,
          runs,
          align: align,
          indent: indent < 3 ? 0 : indent,
          rtl: g.first.rtl,
          lineSpacing: pitch > 0 ? pitch : 0,
          lines: g.length,
          tabs: [for (final l in g) ...l.tabs],
        );
      }(),
  ];
}

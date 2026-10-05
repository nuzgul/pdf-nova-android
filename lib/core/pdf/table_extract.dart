import 'dart:ui';

/// A word with its box in view points (top-left origin).
typedef PositionedWord = ({String text, Rect box});

/// Words from page text + per-character rects (whitespace separates words).
List<PositionedWord> wordsFromChars(String text, List<Rect> charRects) {
  final out = <PositionedWord>[];
  final buf = StringBuffer();
  Rect? box;
  void flush() {
    if (buf.isNotEmpty && box != null) out.add((text: buf.toString(), box: box!));
    buf.clear();
    box = null;
  }

  for (var i = 0; i < text.length && i < charRects.length; i++) {
    final ch = text[i];
    if (ch.trim().isEmpty) {
      flush();
      continue;
    }
    final r = charRects[i];
    if (r.isEmpty) continue;
    buf.write(ch);
    box = box == null ? r : box!.expandToInclude(r);
  }
  flush();
  return out;
}

/// Heuristic table detection for digitally created PDFs:
/// words → lines (by vertical overlap) → cells (split at gaps wider than [gapFactor] × line height) →
/// a table is a run of ≥ [minRows] consecutive lines with ≥ 2 cells and no large vertical gap.
/// Columns come from projecting the body rows' cells onto the x-axis (so a centred header over
/// left-aligned data still lands in the right column). Rows are padded to a rectangular grid.
List<List<List<String>>> extractTables(List<PositionedWord> words, {double gapFactor = 1.2, int minRows = 2}) => [
  for (final t in extractTablesWithBounds(words, gapFactor: gapFactor, minRows: minRows)) t.rows,
];

/// A table found on a page (view points): its cells, where it sits, the column spans (left, right), each row's
/// vertical centre, and which columns are right-aligned (amounts).
typedef FoundTable = ({List<List<String>> rows, Rect box, List<(double, double)> cols, List<double> rowY, List<double> rowH, List<bool> rightAligned});

/// [extractTables] with where each table sits on the page (view points), so a converter can put the table in
/// place of its words.
List<FoundTable> extractTablesWithBounds(List<PositionedWord> words, {double gapFactor = 1.2, int minRows = 2}) {
  if (words.isEmpty) return const [];
  final sorted = [...words]..sort((a, b) => a.box.center.dy.compareTo(b.box.center.dy));
  // A new line where the centres jump: words of one line sit at (almost) the same height, while a label a few
  // points lower than the text beside it belongs to the next row.
  final lines = <List<PositionedWord>>[];
  for (final w in sorted) {
    final prev = lines.isEmpty ? null : lines.last.last;
    if (prev != null && w.box.center.dy - prev.box.center.dy < (w.box.height < prev.box.height ? w.box.height : prev.box.height) * .35) {
      lines.last.add(w);
    } else {
      lines.add([w]);
    }
  }
  // Each row: vertical centre, line height, cells as (left, right, text).
  final rows = <({double y, double h, List<(double, double, String)> cells})>[];
  for (final line in lines) {
    line.sort((a, b) => a.box.left.compareTo(b.box.left));
    final h = line.map((w) => w.box.height).reduce((a, b) => a > b ? a : b);
    final cells = <(double, double, String)>[];
    for (final w in line) {
      if (cells.isNotEmpty && w.box.left - cells.last.$2 < h * gapFactor) {
        final c = cells.removeLast();
        cells.add((c.$1, w.box.right, '${c.$3} ${w.text}'));
      } else {
        cells.add((w.box.left, w.box.right, w.text));
      }
    }
    rows.add((y: line.first.box.center.dy, h: h, cells: cells));
  }

  final tables = <FoundTable>[];
  var i = 0;
  while (i < rows.length) {
    if (rows[i].cells.length < 2) {
      i++;
      continue;
    }
    var j = i + 1;
    while (j < rows.length && rows[j].cells.length >= 2 && rows[j].y - rows[j - 1].y < rows[j - 1].h * 3.5) {
      j++;
    }
    if (j - i >= minRows) {
      final block = rows.sublist(i, j);
      final left = block.expand((r) => r.cells).map((c) => c.$1).reduce((a, b) => a < b ? a : b);
      final right = block.expand((r) => r.cells).map((c) => c.$2).reduce((a, b) => a > b ? a : b);
      final box = Rect.fromLTRB(left, block.first.y - block.first.h / 2, right, block.last.y + block.last.h / 2);
      final g = _grid(block.map((r) => r.cells).toList());
      tables.add((rows: g.rows, box: box, cols: g.cols, rowY: [for (final r in block) r.y], rowH: [for (final r in block) r.h], rightAligned: g.right));
    }
    i = j;
  }
  return tables;
}

/// The column of [cols] (x-ranges, left to right) that the text spanning [left]..[right] belongs to: the leftmost
/// column it covers at least half of (a value reaching over several columns starts in the first), else the one it
/// overlaps most, else the nearest.
int columnOfSpan(List<(double, double)> cols, double left, double right) {
  var best = 0;
  var bestScore = double.negativeInfinity;
  for (final (k, col) in cols.indexed) {
    final overlap = (right < col.$2 ? right : col.$2) - (left > col.$1 ? left : col.$1);
    final small = (right - left) < (col.$2 - col.$1) ? right - left : col.$2 - col.$1;
    if (overlap > 0 && overlap >= small * .5) return k;
    final score = overlap > 0 ? overlap : -((left + right) / 2 - (col.$1 + col.$2) / 2).abs();
    if (score > bestScore) {
      bestScore = score;
      best = k;
    }
  }
  return best;
}

({List<List<String>> rows, List<(double, double)> cols, List<bool> right}) _grid(List<List<(double, double, String)>> block) {
  // Column intervals from the body (first row may be a differently aligned header).
  final body = block.length >= 3 ? block.skip(1) : block;
  // Narrowest cells first: a cell reaching over two columns the narrow cells already made (a value spanning them)
  // must not merge the two into one.
  final spans = [
    for (final r in body)
      for (final c in r) (c.$1, c.$2),
  ]..sort((a, b) => (a.$2 - a.$1).compareTo(b.$2 - b.$1));
  final cols = <(double, double)>[];
  for (final s in spans) {
    final hit = [
      for (final (k, c) in cols.indexed)
        if (s.$1 <= c.$2 && s.$2 >= c.$1) k,
    ];
    if (hit.isEmpty) {
      cols.add(s);
    } else if (hit.length == 1) {
      final c = cols[hit.single];
      cols[hit.single] = (s.$1 < c.$1 ? s.$1 : c.$1, s.$2 > c.$2 ? s.$2 : c.$2);
    }
  }
  cols.sort((a, b) => a.$1.compareTo(b.$1));
  int colOf((double, double, String) c) => columnOfSpan(cols, c.$1, c.$2);

  // A column is right-aligned when its body cells end together but start at different places (amounts).
  final ends = [for (final _ in cols) <(double, double)>[]];
  for (final r in body) {
    for (final c in r) {
      ends[colOf(c)].add((c.$1, c.$2));
    }
  }
  double spread(Iterable<double> v) => v.isEmpty ? 0 : v.reduce((a, b) => a > b ? a : b) - v.reduce((a, b) => a < b ? a : b);
  final right = [for (final e in ends) e.length >= 2 && spread(e.map((s) => s.$2)) < 2 && spread(e.map((s) => s.$1)) > 3];
  final rows = [
    for (final r in block)
      () {
        final cells = List<String>.filled(cols.length, '');
        for (final c in r) {
          final k = colOf(c);
          cells[k] = cells[k].isEmpty ? c.$3 : '${cells[k]} ${c.$3}';
        }
        return cells;
      }(),
  ];
  return (rows: rows, cols: cols, right: right);
}

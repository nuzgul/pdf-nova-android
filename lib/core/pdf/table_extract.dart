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

/// [extractTables] with where each table sits on the page (view points), so a converter can put the table in
/// place of its words.
List<({List<List<String>> rows, Rect box})> extractTablesWithBounds(List<PositionedWord> words, {double gapFactor = 1.2, int minRows = 2}) {
  if (words.isEmpty) return const [];
  final sorted = [...words]..sort((a, b) => a.box.center.dy.compareTo(b.box.center.dy));
  final lines = <List<PositionedWord>>[];
  for (final w in sorted) {
    final last = lines.isEmpty ? null : lines.last;
    if (last != null && (w.box.center.dy - last.first.box.center.dy).abs() < last.first.box.height * .5) {
      last.add(w);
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

  final tables = <({List<List<String>> rows, Rect box})>[];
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
      tables.add((rows: _grid(block.map((r) => r.cells).toList()), box: box));
    }
    i = j;
  }
  return tables;
}

List<List<String>> _grid(List<List<(double, double, String)>> block) {
  // Column intervals from the body (first row may be a differently aligned header).
  final body = block.length >= 3 ? block.skip(1) : block;
  final spans = [
    for (final r in body)
      for (final c in r) (c.$1, c.$2),
  ]..sort((a, b) => a.$1.compareTo(b.$1));
  final cols = <(double, double)>[];
  for (final s in spans) {
    if (cols.isNotEmpty && s.$1 <= cols.last.$2) {
      cols[cols.length - 1] = (cols.last.$1, s.$2 > cols.last.$2 ? s.$2 : cols.last.$2);
    } else {
      cols.add(s);
    }
  }
  int colOf((double, double, String) c) {
    var best = 0;
    var bestScore = double.negativeInfinity;
    for (final (k, col) in cols.indexed) {
      final overlap = (c.$2 < col.$2 ? c.$2 : col.$2) - (c.$1 > col.$1 ? c.$1 : col.$1);
      final score = overlap > 0 ? overlap : -((c.$1 + c.$2) / 2 - (col.$1 + col.$2) / 2).abs();
      if (score > bestScore) {
        bestScore = score;
        best = k;
      }
    }
    return best;
  }

  return [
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
}

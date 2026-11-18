import 'dart:isolate';
import 'dart:typed_data';

enum DiffOp { same, added, removed }

typedef DiffPart = ({DiffOp op, String text});

List<String> diffTokens(String s) => RegExp(r'\S+').allMatches(s).map((m) => m.group(0)!).toList();

/// Word-level Myers diff (O((N+M)·D)). Consecutive tokens with the same op are merged.
/// [maxEdits] bounds the work for wildly different inputs; beyond it the texts are reported as
/// fully replaced rather than spending unbounded time.
List<DiffPart> diffWords(String a, String b, {int maxEdits = 4000}) {
  final x = diffTokens(a), y = diffTokens(b);
  final n = x.length, m = y.length;
  final max = n + m;
  if (max == 0) return const [];
  final v = List<int>.filled(2 * max + 2, 0);
  final trace = <Int32List>[];
  var found = false;
  for (var d = 0; d <= max && d <= maxEdits; d++) {
    trace.add(Int32List.fromList(v.sublist(_lo(max, d), max + d + 2)));
    for (var k = -d; k <= d; k += 2) {
      int px;
      if (k == -d || (k != d && v[max + k - 1] < v[max + k + 1])) {
        px = v[max + k + 1];
      } else {
        px = v[max + k - 1] + 1;
      }
      var py = px - k;
      while (px < n && py < m && x[px] == y[py]) {
        px++;
        py++;
      }
      v[max + k] = px;
      if (px >= n && py >= m) {
        found = true;
        break;
      }
    }
    if (found) break;
  }
  if (!found) {
    return [if (n > 0) (op: DiffOp.removed, text: x.join(' ')), if (m > 0) (op: DiffOp.added, text: y.join(' '))];
  }
  // Backtrack.
  final ops = <(DiffOp, String)>[];
  var px = n, py = m;
  for (var d = trace.length - 1; d >= 0; d--) {
    final vv = trace[d], lo = _lo(max, d);
    final k = px - py;
    int prevK;
    if (k == -d || (k != d && vv[max + k - 1 - lo] < vv[max + k + 1 - lo])) {
      prevK = k + 1;
    } else {
      prevK = k - 1;
    }
    final prevX = vv[max + prevK - lo];
    final prevY = prevX - prevK;
    while (px > prevX && py > prevY) {
      ops.add((DiffOp.same, x[px - 1]));
      px--;
      py--;
    }
    if (d > 0) {
      if (px == prevX) {
        ops.add((DiffOp.added, y[py - 1]));
      } else {
        ops.add((DiffOp.removed, x[px - 1]));
      }
    }
    px = prevX;
    py = prevY;
  }
  final merged = <DiffPart>[];
  for (final (op, t) in ops.reversed) {
    if (merged.isNotEmpty && merged.last.op == op) {
      merged[merged.length - 1] = (op: op, text: '${merged.last.text} $t');
    } else {
      merged.add((op: op, text: t));
    }
  }
  return merged;
}

int _lo(int max, int d) => max - d - 1 < 0 ? 0 : max - d - 1;

/// Diffs every page pair off the UI isolate (a big page must not freeze the screen).
Future<List<List<DiffPart>>> diffPages(List<String> ta, List<String> tb, {required bool ignoreFormatting}) =>
    Isolate.run(() {
      final pages = ta.length > tb.length ? ta.length : tb.length;
      return [
        for (var i = 0; i < pages; i++)
          diffWords(
            normalizeForDiff(i < ta.length ? ta[i] : '', ignoreFormatting: ignoreFormatting),
            normalizeForDiff(i < tb.length ? tb[i] : '', ignoreFormatting: ignoreFormatting),
          ),
      ];
    });

int changeCount(List<DiffPart> parts) => parts.where((p) => p.op != DiffOp.same).length;

/// Prepares page text for [diffWords]. With [ignoreFormatting] words hyphenated at a line end are joined and
/// typographic variants (curly quotes, dashes, non-breaking spaces) are unified, so reflowed text is not reported;
/// without it every line break is a token ("¶") and a reflow shows up as a change.
String normalizeForDiff(String s, {required bool ignoreFormatting}) {
  s = s.replaceAll('\r\n', '\n');
  if (!ignoreFormatting) return s.replaceAll('\n', ' ¶ ');
  return s
      .replaceAllMapped(RegExp(r'(\w)-\n(\w)'), (m) => '${m[1]}${m[2]}')
      .replaceAll(RegExp('[\u2018\u2019\u201A]'), "'")
      .replaceAll(RegExp('[\u201C\u201D\u201E]'), '"')
      .replaceAll(RegExp('[\u2010-\u2015]'), '-')
      .replaceAll('\u00A0', ' ');
}

enum ChangeKind { same, added, removed, replaced }

typedef DiffSegment = ({ChangeKind kind, String before, String after});

/// A diff as a sequence of unchanged runs and changes; a removal next to an addition is one replacement.
List<DiffSegment> diffSegments(List<DiffPart> parts) {
  final out = <DiffSegment>[];
  for (var i = 0; i < parts.length; i++) {
    final a = parts[i], b = i + 1 < parts.length ? parts[i + 1] : null;
    if (a.op == DiffOp.same) {
      out.add((kind: ChangeKind.same, before: a.text, after: a.text));
    } else if (b != null && b.op != DiffOp.same && b.op != a.op) {
      out.add((kind: ChangeKind.replaced, before: a.op == DiffOp.removed ? a.text : b.text, after: a.op == DiffOp.added ? a.text : b.text));
      i++;
    } else if (a.op == DiffOp.removed) {
      out.add((kind: ChangeKind.removed, before: a.text, after: ''));
    } else {
      out.add((kind: ChangeKind.added, before: '', after: a.text));
    }
  }
  return out;
}

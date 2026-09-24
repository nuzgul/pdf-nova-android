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
  final trace = <List<int>>[];
  var found = false;
  for (var d = 0; d <= max && d <= maxEdits; d++) {
    trace.add(List<int>.of(v));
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
    final vv = trace[d];
    final k = px - py;
    int prevK;
    if (k == -d || (k != d && vv[max + k - 1] < vv[max + k + 1])) {
      prevK = k + 1;
    } else {
      prevK = k - 1;
    }
    final prevX = vv[max + prevK];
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

int changeCount(List<DiffPart> parts) => parts.where((p) => p.op != DiffOp.same).length;

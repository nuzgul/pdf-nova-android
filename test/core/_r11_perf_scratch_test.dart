// Scratch (round 11 scan agent, not committed): detection stage timings on the robust test's live-sized frame.
import 'package:flutter_test/flutter_test.dart';
import 'package:pdf_nova/core/scanner/edge_detect.dart';

import 'edge_detect_robust_test.dart' show frame;

void main() {
  test('timings', () {
    const w = 240, h = 320;
    final corners = [
      [36.0, 48.0],
      [206.0, 30.0],
      [220.0, 282.0],
      [22.0, 296.0],
    ];
    final g = frame(w, h, corners, bg: (x, y) => 150 + x ~/ 8, page: (x, y) => 190, noise: 6);
    final bySrc = <String, int>{};
    detectCandidates(g, w, h, trace: (q, src, d) {
      final k = '${src.split('+').first}${d == null ? (src.contains('+') ? '+' + src.split('+').last : '-rej') : ''}';
      bySrc[k] = (bySrc[k] ?? 0) + 1;
    });
    // ignore: avoid_print
    print(bySrc);
    for (var i = 0; i < 6; i++) {
      final r = detectCandidates(g, w, h);
      // ignore: avoid_print
      if (i >= 3) print('${r.timing} candidates ${r.candidates}');
    }
  });
}

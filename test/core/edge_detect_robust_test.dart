import 'dart:math' as math;
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:paperly/core/scanner/edge_detect.dart';

/// Synthetic camera frame: background function, page polygon filled by [page], then extra painters and noise.
Uint8List frame(
  int w,
  int h,
  List<List<double>> poly, {
  required int Function(int x, int y) bg,
  required int Function(int x, int y) page,
  List<void Function(Uint8List g)> extra = const [],
  int noise = 0,
  int seed = 7,
}) {
  final rnd = math.Random(seed);
  final g = Uint8List(w * h);
  bool inside(double x, double y) {
    var c = false;
    for (var i = 0, j = poly.length - 1; i < poly.length; j = i++) {
      final xi = poly[i][0], yi = poly[i][1], xj = poly[j][0], yj = poly[j][1];
      if (((yi > y) != (yj > y)) && (x < (xj - xi) * (y - yi) / (yj - yi) + xi)) c = !c;
    }
    return c;
  }

  for (var y = 0; y < h; y++) {
    for (var x = 0; x < w; x++) {
      g[y * w + x] = (inside(x + .5, y + .5) ? page(x, y) : bg(x, y)).clamp(0, 255);
    }
  }
  for (final e in extra) {
    e(g);
  }
  if (noise > 0) {
    for (var i = 0; i < g.length; i++) {
      g[i] = (g[i] + rnd.nextInt(2 * noise + 1) - noise).clamp(0, 255);
    }
  }
  return g;
}

void main() {
  const w = 240, h = 320;
  final corners = [
    [36.0, 48.0],
    [206.0, 30.0],
    [220.0, 282.0],
    [22.0, 296.0],
  ];
  const tol = .03;

  void expectCorners(Detection? d, List<List<double>> c, int w, int h) {
    expect(d, isNotNull);
    final q = d!.quad;
    for (final (i, pt) in q.points.indexed) {
      expect(pt.dist(NPoint(c[i][0] / w, c[i][1] / h)), lessThan(tol), reason: 'corner $i: $pt vs ${c[i]}');
    }
  }

  test('low contrast: light paper on a light, unevenly lit desk with noise', () {
    final g = frame(w, h, corners, bg: (x, y) => 150 + x ~/ 8, page: (x, y) => 188 + x ~/ 10 - y ~/ 20, noise: 6);
    expectCorners(detectDocument(g, w, h), corners, w, h);
  });

  test('a thumb over the bottom edge and a printed page do not break the outline', () {
    final g = frame(
      w,
      h,
      corners,
      bg: (x, y) => 60,
      page: (x, y) => 225,
      noise: 4,
      extra: [
        (g) {
          // text lines inside the page
          for (var y = 80; y < 260; y += 14) {
            for (var x = 60; x < 190; x++) {
              if ((x ~/ 6) % 5 != 0) g[y * w + x] = g[(y + 1) * w + x] = 40;
            }
          }
        },
        (g) {
          // thumb: dark ellipse straddling the bottom edge
          for (var y = 0; y < h; y++) {
            for (var x = 0; x < w; x++) {
              final dx = (x - 120) / 26, dy = (y - 300) / 40;
              if (dx * dx + dy * dy < 1) g[y * w + x] = 95;
            }
          }
        },
      ],
    );
    expectCorners(detectDocument(g, w, h), corners, w, h);
  });

  test('textured desk (wood-like stripes)', () {
    final g = frame(w, h, corners, bg: (x, y) => 90 + ((x + y ~/ 3) % 17) * 3, page: (x, y) => 215, noise: 5);
    expectCorners(detectDocument(g, w, h), corners, w, h);
  });

  test('receipts: long strip found with receipt options, rejected as a document', () {
    final strip = [
      [100.0, 20.0],
      [140.0, 22.0],
      [142.0, 300.0],
      [98.0, 298.0],
    ];
    final g = frame(w, h, strip, bg: (x, y) => 55, page: (x, y) => 230, noise: 3);
    expectCorners(detectDocument(g, w, h, options: DetectOptions.receipt), strip, w, h);
    expect(detectDocument(g, w, h), isNull, reason: 'too small and too narrow for a page');
  });

  test('nothing to find in clutter-free or random frames', () {
    expect(detectDocument(frame(w, h, const [], bg: (x, y) => 120, page: (x, y) => 0, noise: 20), w, h), isNull);
  });

  test('live-sized frame is analysed well within the 5–10 fps budget', () {
    final g = frame(w, h, corners, bg: (x, y) => 150 + x ~/ 8, page: (x, y) => 190, noise: 6);
    detectDocument(g, w, h); // warm-up
    final sw = Stopwatch()..start();
    for (var i = 0; i < 5; i++) {
      detectDocument(g, w, h);
    }
    expect(sw.elapsedMilliseconds / 5, lessThan(100), reason: 'host JIT; devices run AOT in an isolate');
  });

  test('smoother glides, snaps on a new page, holds briefly through misses', () {
    final s = QuadSmoother(alpha: .5, jump: .1, hold: 2);
    const a = Quad(NPoint(.1, .1), NPoint(.9, .1), NPoint(.9, .9), NPoint(.1, .9));
    const b = Quad(NPoint(.12, .1), NPoint(.9, .1), NPoint(.9, .9), NPoint(.1, .9));
    const far = Quad(NPoint(.4, .4), NPoint(.6, .4), NPoint(.6, .6), NPoint(.4, .6));
    expect(s.push(a), a);
    expect(s.push(b)!.tl.x, closeTo(.11, 1e-9));
    expect(s.push(far), far, reason: 'big jump = new page, no sliding across the screen');
    expect(s.push(null), far);
    expect(s.push(null), far);
    expect(s.push(null), isNull);
  });
}

import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:paperly/core/scanner/edge_detect.dart';

/// Dark desk (value 50) with a bright, slightly skewed sheet (value 220).
Uint8List scene(int w, int h, List<List<double>> poly, {int bg = 50, int fg = 220}) {
  final g = Uint8List(w * h)..fillRange(0, w * h, bg);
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
      if (inside(x + .5, y + .5)) g[y * w + x] = fg;
    }
  }
  return g;
}

void main() {
  const w = 200, h = 260;

  test('finds the corners of a skewed sheet', () {
    final g = scene(w, h, [
      [30, 40],
      [170, 30],
      [180, 230],
      [20, 240],
    ]);
    final d = detectDocument(g, w, h);
    expect(d, isNotNull);
    final q = d!.quad;
    expect(q.tl.dist(const NPoint(30 / w, 40 / h)), lessThan(.03));
    expect(q.tr.dist(const NPoint(170 / w, 30 / h)), lessThan(.03));
    expect(q.br.dist(const NPoint(180 / w, 230 / h)), lessThan(.03));
    expect(q.bl.dist(const NPoint(20 / w, 240 / h)), lessThan(.03));
    expect(d.confidence, greaterThan(.9));
  });

  test('rejects empty scenes and tiny objects', () {
    expect(detectDocument(Uint8List(w * h)..fillRange(0, w * h, 90), w, h), isNull);
    final tiny = scene(w, h, [
      [90, 100],
      [110, 100],
      [110, 120],
      [90, 120],
    ]);
    expect(detectDocument(tiny, w, h), isNull);
  });

  test('stability tracker requires consecutive steady frames', () {
    final t = StabilityTracker(frames: 3, tolerance: .02);
    const q = Quad(NPoint(.1, .1), NPoint(.9, .1), NPoint(.9, .9), NPoint(.1, .9));
    expect(t.push(q), isFalse);
    expect(t.push(q), isFalse);
    expect(t.push(q), isTrue);
    expect(t.push(null), isFalse);
    expect(t.push(q), isFalse);
  });

  test('sharpness is higher for hard edges than flat images', () {
    final flat = Uint8List(w * h)..fillRange(0, w * h, 128);
    final edgy = scene(w, h, [
      [30, 40],
      [170, 30],
      [180, 230],
      [20, 240],
    ]);
    expect(sharpness(edgy, w, h), greaterThan(sharpness(flat, w, h)));
    expect(Quad.full.area, closeTo(1, 1e-9));
    expect(Quad.full.isConvex, isTrue);
  });
}

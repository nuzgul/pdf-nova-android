import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:pdf_nova/core/scanner/edge_detect.dart';
import 'package:pdf_nova/core/scanner/page_tracker.dart';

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

  group('page tracker gate', () {
    const q = Quad(NPoint(.1, .1), NPoint(.9, .1), NPoint(.9, .9), NPoint(.1, .9));

    test('ready only after consecutive steady, confident frames; a miss restarts the count', () {
      final t = PageTracker(frames: 3, tolerance: .02);
      expect(t.push([Detection(q, .9)]).ready, isFalse);
      expect(t.push([Detection(q, .9)]).ready, isFalse);
      final s = t.push([Detection(q, .9)]);
      expect(s.ready, isTrue);
      expect(s.confidence, greaterThan(.6));
      expect(t.push(const []).ready, isFalse, reason: 'a frame without the page breaks the stillness');
      expect(t.push([Detection(q, .9)]).ready, isFalse);
    });

    test('a stable but low-confidence quad is NOT ready', () {
      final t = PageTracker(frames: 3);
      late TrackState s;
      for (var i = 0; i < 12; i++) {
        s = t.push([Detection(q, .45)]);
      }
      expect(s.stable, isTrue, reason: 'it holds perfectly still');
      expect(s.confidence, lessThan(.6));
      expect(s.ready, isFalse);
    });

    test('two equally good, different outlines: stable but ambiguous, not ready', () {
      const other = Quad(NPoint(.2, .25), NPoint(.8, .25), NPoint(.8, .75), NPoint(.2, .75));
      final t = PageTracker(frames: 3);
      late TrackState s;
      for (var i = 0; i < 12; i++) {
        s = t.push([Detection(q, .9), Detection(other, .88)]);
      }
      expect(s.stable, isTrue);
      expect(s.confidence, lessThan(.6), reason: 'a close runner-up lowers the margin');
      expect(s.ready, isFalse);
    });

    test('variants of the same page in one frame (a few % apart) are one hypothesis, not a rival', () {
      const variant = Quad(NPoint(.13, .1), NPoint(.9, .12), NPoint(.9, .9), NPoint(.1, .9));
      final t = PageTracker(frames: 3);
      late TrackState s;
      for (var i = 0; i < 6; i++) {
        s = t.push([Detection(q, .85), Detection(variant, .84)]);
      }
      expect(s.confidence, greaterThan(.6));
      expect(s.ready, isTrue);
    });

    test('an outline sharing three corners with the leader is the same page: only a close one (the corner in doubt) blocks', () {
      const shadowLine = Quad(NPoint(.1, .1), NPoint(.9, .1), NPoint(.98, .9), NPoint(.1, .9)); // BR 8 % off: own track
      TrackState run(double variant) {
        final t = PageTracker(frames: 3);
        late TrackState s;
        for (var i = 0; i < 4; i++) {
          s = t.push([Detection(q, .85), Detection(shadowLine, variant)]);
        }
        return s;
      }

      final clear = run(.78);
      expect(clear.raw, q);
      expect(clear.ready, isTrue, reason: 'a variant 0.07 behind is not a rival (it would be with the 0.15 rival margin): ${clear.confidence}');
      expect(run(.84).ready, isFalse, reason: 'a variant 0.01 behind: that corner is not decided');
    });

    test('the hold is a time, not a frame count: a slow phone waits as long as a fast one', () {
      final slow = PageTracker(frames: 5); // hold 800 ms
      expect(slow.push([Detection(q, .9)], at: Duration.zero).ready, isFalse);
      expect(slow.push([Detection(q, .9)], at: const Duration(milliseconds: 1000)).ready, isTrue, reason: 'two frames 1 s apart');
      final fast = PageTracker(frames: 5);
      for (var ms = 0; ms < 800; ms += 100) {
        expect(
          fast.push([Detection(q, .9)], at: Duration(milliseconds: ms)).ready,
          isFalse,
          reason: '$ms ms',
        );
      }
      expect(fast.push([Detection(q, .9)], at: const Duration(milliseconds: 800)).ready, isTrue);
    });

    test('visible part of the frame under a cover-fitted preview', () {
      // 20:9 phone, 4:3 streams, sensor at 90°: the preview shows the middle 74.7 % of the upright width, i.e. of
      // the sensor frame's height.
      final v = coverVisible(411.4 / 734.3, .75, .75, 90);
      expect([v.x0, v.y0, v.x1, v.y1], [closeTo(0, 1e-9), closeTo(.1265, 1e-3), closeTo(1, 1e-9), closeTo(.8735, 1e-3)]);
      final w = coverVisible(411.4 / 734.3, .75, .75, 270);
      expect([w.x0, w.y0, w.x1, w.y1], [closeTo(0, 1e-9), closeTo(.1265, 1e-3), closeTo(1, 1e-9), closeTo(.8735, 1e-3)]);
      final wide = coverVisible(1, .75, .75, 90); // a square viewport crops the upright top and bottom instead
      expect([wide.x0, wide.y0, wide.x1, wide.y1], [closeTo(.125, 1e-9), closeTo(0, 1e-9), closeTo(.875, 1e-9), closeTo(1, 1e-9)]);
    });

    test('completed sides, a corner off screen or a blurred frame are not ready', () {
      PageTracker steady(List<Detection> d, {double sharpness = 100, NRect visible = NRect.full}) {
        final t = PageTracker(frames: 3);
        for (var i = 0; i < 5; i++) {
          t.push(d, sharpness: sharpness, visible: visible);
        }
        return t;
      }

      expect(steady([Detection(q, .95)]).state.ready, isTrue);
      expect(steady([Detection(q, .95, null, null, null, 2)]).state.ready, isFalse, reason: 'two sides only completed');
      expect(steady([Detection(q, .95)], visible: const NRect(.15, 0, 1, 1)).state.ready, isFalse, reason: 'corners outside the visible preview');
      expect(steady([Detection(q, .95)], sharpness: 10).state.ready, isFalse, reason: 'blurred');
    });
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

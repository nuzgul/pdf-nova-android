// The curled/wood-grain scenes take 10–15 s each on an idle machine; under parallel test load they can pass 30 s.
@Timeout(Duration(minutes: 3))
library;

import 'dart:math' as math;
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:pdf_nova/core/scanner/edge_detect.dart';
import 'package:pdf_nova/core/scanner/scan_processing.dart';

import 'scanner_scenes.dart';

/// Centroid (normalised) of the black marks (darker than [below]; ruled lines are grey) inside the box [x0,x1]×[y0,y1] (normalised).
NPoint darkCentroid(img.Image im, double x0, double y0, double x1, double y1, {int below = 40}) {
  var sx = 0.0, sy = 0.0, n = 0;
  for (var y = (y0 * im.height).round(); y < (y1 * im.height).round(); y++) {
    for (var x = (x0 * im.width).round(); x < (x1 * im.width).round(); x++) {
      if (im.getPixel(x, y).luminance < below) {
        sx += x;
        sy += y;
        n++;
      }
    }
  }
  expect(n, greaterThan(20), reason: 'mark found');
  return NPoint(sx / n / (im.width - 1), sy / n / (im.height - 1));
}

/// Share of dark pixels (table) in the outer 1.5 % frame of the output — must be ~0: only the page is kept.
double darkBorder(img.Image im) {
  final bw = math.max(2, (im.width * .015).round()), bh = math.max(2, (im.height * .015).round());
  var dark = 0, all = 0;
  for (var y = 0; y < im.height; y++) {
    for (var x = 0; x < im.width; x++) {
      if (x >= bw && x < im.width - bw && y >= bh && y < im.height - bh) continue;
      all++;
      if (im.getPixel(x, y).luminance < 150) dark++;
    }
  }
  return dark / all;
}

Future<img.Image> warp(Uint8List jpeg, Quad q) async => img.decodeJpg((await processScan(jpeg, ScanEdit(quad: q, filter: ScanFilter.original), maxLongEdge: 1000, quality: 95)).jpeg)!;

void main() {
  test('perspective warp is a real homography: a page tilted 40° comes out flat, only the page', () async {
    final s = photoOfPage(tiltX: 40);
    final out = await warp(s.jpeg, s.truth);
    // The page centre dot lands in the output centre only under a projective map (a bilinear blend of the
    // corners puts it ~9 % too low for this tilt, because the far half of the page looks smaller).
    final dot = darkCentroid(out, .35, .35, .65, .65);
    expect(dot.dist(const NPoint(.5, .5)), lessThan(.012), reason: 'centre dot at $dot');
    final square = darkCentroid(out, .05, .03, .3, .2);
    expect(square.dist(NPoint(.16, .08 + .04 * .21 / .297)), lessThan(.015), reason: 'square at $square');
    expect(darkBorder(out), lessThan(.005), reason: 'no table in the output');
    expect(out.height / out.width, closeTo(297 / 210, .11), reason: 'A4 proportions restored, ${out.width}×${out.height}');
  });

  test('manual corners are used exactly: an inner rectangle drawn on the page is what comes out', () async {
    // The user drags the corners onto the page region u, v ∈ [0.3, 0.7]; the centre dot must be dead centre.
    final s = photoOfPage(tiltX: 30, rotZ: 8);
    final inner = Quad(s.at(.3, .3), s.at(.7, .3), s.at(.7, .7), s.at(.3, .7));
    final out = await warp(s.jpeg, inner);
    final dot = darkCentroid(out, .3, .3, .7, .7);
    expect(dot.dist(const NPoint(.5, .5)), lessThan(.015), reason: 'dot at $dot for the user-placed corners');
  });

  final positions = <String, ({double tiltX, double tiltY, double rotZ, double shiftX, double shiftY})>{
    'centred': (tiltX: 0, tiltY: 0, rotZ: 0, shiftX: 0, shiftY: 0),
    'near the left edge': (tiltX: 0, tiltY: 0, rotZ: 0, shiftX: -.048, shiftY: 0),
    'near the right edge': (tiltX: 0, tiltY: 0, rotZ: 0, shiftX: .048, shiftY: 0),
    'high in the frame': (tiltX: 0, tiltY: 0, rotZ: 0, shiftX: 0, shiftY: -.035),
    'low in the frame': (tiltX: 0, tiltY: 0, rotZ: 0, shiftX: 0, shiftY: .035),
    'turned clockwise': (tiltX: 0, tiltY: 0, rotZ: 12, shiftX: 0, shiftY: 0),
    'turned counter-clockwise': (tiltX: 0, tiltY: 0, rotZ: -12, shiftX: 0, shiftY: 0),
    'strong perspective (35° tilt)': (tiltX: 35, tiltY: 0, rotZ: 0, shiftX: 0, shiftY: .01),
    'sideways perspective (25°)': (tiltX: 10, tiltY: 25, rotZ: 5, shiftX: 0, shiftY: 0),
  };
  for (final MapEntry(key: name, value: c) in positions.entries) {
    test('page $name: detected corners within 0.6 % and the scan is page only', () async {
      final s = photoOfPage(tiltX: c.tiltX, tiltY: c.tiltY, rotZ: c.rotZ, shiftX: c.shiftX, shiftY: c.shiftY);
      final d = await detectOnStill(s.jpeg);
      expect(d, isNotNull);
      expect(d!.quad.maxCornerDistance(s.truth), lessThan(.006), reason: 'detected ${d.quad}\ntruth    ${s.truth}');
      final out = await warp(s.jpeg, d.quad);
      expect(darkBorder(out), lessThan(.005), reason: 'table visible along the edges');
      expect(darkCentroid(out, .35, .35, .65, .65).dist(const NPoint(.5, .5)), lessThan(.02));
      expect(out.height / out.width, closeTo(297 / 210, .11), reason: 'A4 proportions, ${out.width}×${out.height}');
    });
  }

  test('page running off the side of the frame: corners on the frame edge, still no table', () async {
    final s = photoOfPage(shiftX: -.07);
    expect(s.truth.tl.x, lessThan(0), reason: 'the scene really is cut off');
    final d = await detectOnStill(s.jpeg);
    expect(d, isNotNull);
    expect(d!.quad.tl.x, lessThan(.01));
    expect(d.quad.tr.dist(s.truth.tr), lessThan(.006));
    expect(darkBorder(await warp(s.jpeg, d.quad)), lessThan(.005));
  });

  test('live-camera outline wins over a printed rule when the real top edge is faint', () async {
    // Light box behind the page (weak paper edge) and a bold double rule just below the top edge.
    final s = photoOfPage(tiltX: 20, table: 205, rule: true);
    final hint = Quad(s.truth.tl + const NPoint(.012, .01), s.truth.tr + const NPoint(-.01, .012), s.truth.br + const NPoint(.008, -.01), s.truth.bl + const NPoint(-.01, -.008));
    final r = await preparePhoto(s.jpeg, hint: hint, hintAspect: 900 / 1200);
    expect(r.detection, isNotNull);
    expect(r.detection!.quad.maxCornerDistance(s.truth), lessThan(.008), reason: 'got ${r.detection!.quad}\ntruth ${s.truth}');
  });

  /// How far the ruled lines bow in an output (max vertical spread across the page, as a share of its height).
  double lineBow(img.Image out) {
    var worst = 0.0;
    for (var k = 1; k < 10; k++) {
      final expect = (.2 + .06 * k + .002) * out.height;
      final ys = <double>[];
      for (final fx in [.15, .35, .65, .85]) {
        // clear of the centre dot
        final x = (fx * out.width).round();
        var best = 255.0, by = expect;
        for (var y = (expect - out.height * .04).round(); y <= (expect + out.height * .04).round(); y++) {
          if (y < 0 || y >= out.height) continue;
          final lum = out.getPixel(x, y).luminance.toDouble();
          if (lum < best) (best, by) = (lum, y.toDouble());
        }
        ys.add(by);
      }
      worst = math.max(worst, (ys.reduce(math.max) - ys.reduce(math.min)) / out.height);
    }
    return worst;
  }

  test('curled page (not flat): edges followed, lines come out straight, no table', () async {
    final s = photoOfPage(bend: .012, tiltX: 12);
    final r = await preparePhoto(s.jpeg);
    final d = r.detection!;
    expect(d.bend, isNotNull, reason: 'the bowed sides are measured');
    expect(d.quad.maxCornerDistance(s.truth), lessThan(.008), reason: 'corners ${d.quad}\ntruth   ${s.truth}');
    Future<img.Image> scan(List<double>? bend) async =>
        img.decodeJpg((await processScan(s.jpeg, ScanEdit(quad: d.quad, bend: bend, filter: ScanFilter.original), maxLongEdge: 1000, quality: 95)).jpeg)!;
    final straight = await scan(null), curved = await scan(d.bend);
    final before = lineBow(straight), after = lineBow(curved);
    expect(before, greaterThan(.006), reason: 'the scene really is curled: straight edges leave bowed lines');
    // 0.35 % ≈ 3 px here: the ruled lines are 3-4 px thick, so that is the metric's own resolution.
    expect(after, lessThan(before / 2.5), reason: 'following the curved edges flattens the page ($before → $after)');
    expect(after, lessThan(.0035));
    expect(darkBorder(curved), lessThan(.005), reason: 'no table along the curved edges');
  });

  test('strongly curled, tilted, turned page on wood grain: found (not a ruled line), flattened, no table', () async {
    final s = photoOfPage(bend: .014, tiltX: 18, rotZ: 4, table: 70, grain: true, w: 1500, h: 2000);
    final r = await preparePhoto(s.jpeg);
    final d = r.detection!;
    expect(d.quad.maxCornerDistance(s.truth), lessThan(.006), reason: 'corners ${d.quad}  truth ${s.truth}');
    final out = img.decodeJpg((await processScan(s.jpeg, ScanEdit(quad: d.quad, bend: d.bend, filter: ScanFilter.original), maxLongEdge: 1000, quality: 95)).jpeg)!;
    expect(darkBorder(out), lessThan(.005));
    expect(lineBow(out), lessThan(.0045));
  });

  test('white paper on a light desk (low contrast): corners still within 0.6 %', () async {
    final s = photoOfPage(table: 200, tiltX: 20, rotZ: 5);
    final d = await detectOnStill(s.jpeg);
    expect(d, isNotNull);
    expect(d!.quad.maxCornerDistance(s.truth), lessThan(.006), reason: 'detected ${d.quad}\ntruth    ${s.truth}');
  });

  test('wood-grain desk with bright streaks: corners still within 0.6 %, no table in the scan', () async {
    final s = photoOfPage(table: 70, grain: true, tiltX: 15, rotZ: -6);
    final d = await detectOnStill(s.jpeg);
    expect(d, isNotNull);
    expect(d!.quad.maxCornerDistance(s.truth), lessThan(.006), reason: 'detected ${d.quad}\ntruth    ${s.truth}');
    expect(darkBorder(await warp(s.jpeg, d.quad)), lessThan(.005));
  });

  test('live outline from a 16:9 analysis frame maps onto a 4:3 photo', () {
    const q = Quad(NPoint(0, 0), NPoint(1, 0), NPoint(1, 1), NPoint(0, 1));
    final m = mapBetweenStreams(q, 9 / 16, 3 / 4); // portrait aspects
    expect(m.tl.dist(const NPoint(.125, 0)), lessThan(1e-9));
    expect(m.br.dist(const NPoint(.875, 1)), lessThan(1e-9));
    expect(mapBetweenStreams(m, 3 / 4, 9 / 16).maxCornerDistance(q), lessThan(1e-9), reason: 'round trip');
    expect(mapBetweenStreams(q, 3 / 4, 3 / 4), same(q));
  });

  test('corner order is always TL, TR, BR, BL', () {
    const tl = NPoint(.1, .12), tr = NPoint(.9, .1), br = NPoint(.85, .9), bl = NPoint(.12, .88);
    for (final pts in [
      [br, tl, bl, tr],
      [tr, br, bl, tl], // rotated order, as after turning a sensor-frame quad upright
      [tl, br, tr, bl], // self-crossing (two corners dragged past each other)
    ]) {
      final q = Quad.ordered(pts);
      expect([q.tl, q.tr, q.br, q.bl], [tl, tr, br, bl]);
      expect(q.isConvex, isTrue);
    }
  });
}

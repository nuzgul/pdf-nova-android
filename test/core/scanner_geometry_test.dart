import 'dart:math' as math;
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:paperly/core/scanner/edge_detect.dart';
import 'package:paperly/core/scanner/scan_processing.dart';

/// A phone photo of an A4 page on a table, rendered with a pinhole camera (independent of the app's homography
/// code): the page is turned [rotZ]° in its plane, tilted [tiltX]° / [tiltY]° away from the camera and shifted.
/// Page content in page coordinates (0..1): ruled lines, a black dot at the centre and a black square near the
/// top-left. [rule] adds a thick printed double rule just under the top edge (a strong line inside the page).
({Uint8List jpeg, Quad truth, NPoint Function(double u, double v) at}) photoOfPage({
  double tiltX = 0,
  double tiltY = 0,
  double rotZ = 0,
  double shiftX = 0,
  double shiftY = 0,
  double distance = .315,
  int table = 45,
  bool rule = false,
  int w = 900,
  int h = 1200,
}) {
  double rad(double d) => d * math.pi / 180;
  // R = Rx(tiltX) · Ry(tiltY) · Rz(rotZ), as rows.
  final cx = math.cos(rad(tiltX)), sx = math.sin(rad(tiltX)), cy = math.cos(rad(tiltY)), sy = math.sin(rad(tiltY));
  final cz = math.cos(rad(rotZ)), sz = math.sin(rad(rotZ));
  final ry = [
    [cy, 0.0, sy],
    [0.0, 1.0, 0.0],
    [-sy, 0.0, cy],
  ];
  final rx = [
    [1.0, 0.0, 0.0],
    [0.0, cx, -sx],
    [0.0, sx, cx],
  ];
  final rz = [
    [cz, -sz, 0.0],
    [sz, cz, 0.0],
    [0.0, 0.0, 1.0],
  ];
  List<List<double>> mul(List<List<double>> a, List<List<double>> b) => [
    for (var i = 0; i < 3; i++) [for (var j = 0; j < 3; j++) a[i][0] * b[0][j] + a[i][1] * b[1][j] + a[i][2] * b[2][j]],
  ];
  final r = mul(mul(rx, ry), rz);
  final t = [shiftX, shiftY, distance];
  const pw = .21, ph = .297; // metres
  final f = h * .75, ccx = (w - 1) / 2, ccy = (h - 1) / 2; // a phone main camera (≈26 mm equivalent)
  ({double x, double y}) project(double u, double v) {
    final lx = (u - .5) * pw, ly = (v - .5) * ph;
    final X = r[0][0] * lx + r[0][1] * ly + t[0], Y = r[1][0] * lx + r[1][1] * ly + t[1], Z = r[2][0] * lx + r[2][1] * ly + t[2];
    return (x: ccx + f * X / Z, y: ccy + f * Y / Z);
  }

  int page(double u, double v) {
    if ((u - .5) * (u - .5) / (.02 * .02) + (v - .5) * (v - .5) / (.02 * .02 * pw * pw / (ph * ph)) <= 1) return 15; // round dot
    if (u >= .12 && u <= .2 && v >= .08 && v <= .08 + .08 * pw / ph) return 15;
    if (rule && u > .04 && u < .96 && ((v > .045 && v < .052) || (v > .058 && v < .065))) return 20;
    if (u > .1 && u < .9 && v > .2 && v < .85 && ((v - .2) % .06) < .004) return 60;
    return 236;
  }

  final n = [r[0][2], r[1][2], r[2][2]]; // page normal
  final nt = n[0] * t[0] + n[1] * t[1] + n[2] * t[2];
  final im = img.Image(width: w, height: h);
  var seed = 7;
  for (var py = 0; py < h; py++) {
    for (var px = 0; px < w; px++) {
      final dx = (px - ccx) / f, dy = (py - ccy) / f;
      final k = nt / (n[0] * dx + n[1] * dy + n[2]);
      final ex = k * dx - t[0], ey = k * dy - t[1], ez = k - t[2];
      final u = (r[0][0] * ex + r[1][0] * ey + r[2][0] * ez) / pw + .5; // R^T · (X − T)
      final v = (r[0][1] * ex + r[1][1] * ey + r[2][1] * ez) / ph + .5;
      if (u >= 0 && u <= 1 && v >= 0 && v <= 1) {
        final l = page(u, v);
        im.setPixelRgb(px, py, l, l, (l * .97).round());
      } else {
        seed = (seed * 1103515245 + 12345) & 0x7fffffff;
        final l = (table + (seed >> 16) % 17 - 8).clamp(0, 255);
        im.setPixelRgb(px, py, l, (l * .9).round(), (l * .8).round());
      }
    }
  }
  NPoint at(double u, double v) {
    final p = project(u, v);
    return NPoint(p.x / (w - 1), p.y / (h - 1));
  }

  return (jpeg: img.encodeJpg(im, quality: 92), truth: Quad(at(0, 0), at(1, 0), at(1, 1), at(0, 1)), at: at);
}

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

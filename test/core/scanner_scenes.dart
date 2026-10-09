// Synthetic (and real) scanner benchmark scenes shared by scanner_geometry_test, scanner_benchmark_test and
// scanner_scenes_export_test. Pure Dart + package:image: no Flutter engine needed to render a scene (the page
// content textures are rendered once by scanner_scenes_export_test into test/fixtures/scanner/content_*.png).
import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:image/image.dart' as img;
import 'package:pdf_nova/core/scanner/edge_detect.dart';

const scannerFixtures = 'test/fixtures/scanner';

/// A pinhole camera looking at an A4 page (210 × 297 mm) lying in the z = 0 plane: the page is turned [rotZ]° in
/// its plane, tilted [tiltX]° / [tiltY]° away from the camera, shifted by [shiftX]/[shiftY] m and [distance] m away.
/// Independent of the app's homography code, so the tests check that code against real projective geometry.
class PageCamera {
  PageCamera({double tiltX = 0, double tiltY = 0, double rotZ = 0, this.shiftX = 0, this.shiftY = 0, this.distance = .315, required this.w, required this.h})
    : f = h * .75,
      ccx = (w - 1) / 2,
      ccy = (h - 1) / 2 {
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
    r = mul(mul(rx, ry), rz);
    n = [r[0][2], r[1][2], r[2][2]]; // page normal
    nt = n[0] * shiftX + n[1] * shiftY + n[2] * distance;
  }

  static const pw = .21, ph = .297; // metres
  final int w, h;
  final double shiftX, shiftY, distance;
  final double f, ccx, ccy; // a phone main camera (≈26 mm equivalent)
  late final List<List<double>> r;
  late final List<double> n;
  late final double nt;

  /// Page point (u, v ∈ 0..1, [lift] m towards the camera) → pixel.
  ({double x, double y}) project(double u, double v, {double lift = 0}) {
    final lx = (u - .5) * pw, ly = (v - .5) * ph, lz = -lift;
    final x = r[0][0] * lx + r[0][1] * ly + r[0][2] * lz + shiftX, y = r[1][0] * lx + r[1][1] * ly + r[1][2] * lz + shiftY;
    final z = r[2][0] * lx + r[2][1] * ly + r[2][2] * lz + distance;
    return (x: ccx + f * x / z, y: ccy + f * y / z);
  }

  /// Pixel → page coordinates on the (flat) page plane; inside the page when both are in 0..1.
  ({double u, double v}) unproject(double px, double py) {
    final dx = (px - ccx) / f, dy = (py - ccy) / f;
    final k = nt / (n[0] * dx + n[1] * dy + n[2]);
    final ex = k * dx - shiftX, ey = k * dy - shiftY, ez = k - distance;
    return (u: (r[0][0] * ex + r[1][0] * ey + r[2][0] * ez) / pw + .5, v: (r[0][1] * ex + r[1][1] * ey + r[2][1] * ez) / ph + .5); // R^T · (X − T)
  }

  NPoint at(double u, double v) {
    final p = project(u, v);
    return NPoint(p.x / (w - 1), p.y / (h - 1));
  }

  Quad get truth => Quad(at(0, 0), at(1, 0), at(1, 1), at(0, 1));
}

/// A phone photo of an A4 page on a table (see [PageCamera]). Page content in page coordinates (0..1): ruled
/// lines, a black dot at the centre and a black square near the top-left. [rule] adds a thick printed double rule
/// just under the top edge (a strong line inside the page). [bend] curls the page around its vertical axis (its
/// middle [bend] metres nearer the camera: paper that isn't flat, edges bow); [grain] gives the table
/// high-contrast wood-grain stripes. Sharp edges, flat table: the easy generator; [renderScene] is the realistic one.
({Uint8List jpeg, Quad truth, NPoint Function(double u, double v) at}) photoOfPage({
  double tiltX = 0,
  double tiltY = 0,
  double rotZ = 0,
  double shiftX = 0,
  double shiftY = 0,
  double distance = .315,
  int table = 45,
  bool rule = false,
  double bend = 0,
  bool grain = false,
  int w = 900,
  int h = 1200,
}) {
  final cam = PageCamera(tiltX: tiltX, tiltY: tiltY, rotZ: rotZ, shiftX: shiftX, shiftY: shiftY, distance: distance, w: w, h: h);
  const pw = PageCamera.pw, ph = PageCamera.ph;
  int page(double u, double v) {
    if ((u - .5) * (u - .5) / (.02 * .02) + (v - .5) * (v - .5) / (.02 * .02 * pw * pw / (ph * ph)) <= 1) return 15; // round dot
    if (u >= .12 && u <= .2 && v >= .08 && v <= .08 + .08 * pw / ph) return 15;
    if (rule && u > .04 && u < .96 && ((v > .045 && v < .052) || (v > .058 && v < .065))) return 20;
    if (u > .1 && u < .9 && v > .2 && v < .85 && ((v - .2) % .06) < .004) return 60;
    return 236;
  }

  final im = img.Image(width: w, height: h);
  var seed = 7;
  int tableAt(int px, int py) {
    seed = (seed * 1103515245 + 12345) & 0x7fffffff;
    final noise = (seed >> 16) % 17 - 8;
    return (table + noise + (grain ? 70 * math.sin(px / 2.3 + 3 * math.sin(py / 40)) : 0)).round().clamp(0, 255);
  }

  if (bend != 0) {
    // A curved page: fill the table, then splat the page surface (3 samples per pixel each way).
    for (var py = 0; py < h; py++) {
      for (var px = 0; px < w; px++) {
        final l = tableAt(px, py);
        im.setPixelRgb(px, py, l, (l * .9).round(), (l * .8).round());
      }
    }
    final corners = [cam.project(0, 0), cam.project(1, 0), cam.project(1, 1), cam.project(0, 1)];
    final span = corners.map((c) => math.max(c.x.abs(), c.y.abs())).reduce(math.max);
    final nu = (3 * span).round(), nv = (3 * span * ph / pw).round();
    for (var i = 0; i <= nu; i++) {
      for (var j = 0; j <= nv; j++) {
        final u = i / nu, v = j / nv;
        final p = cam.project(u, v, lift: bend * (1 - (2 * u - 1) * (2 * u - 1)));
        final px = p.x.round(), py = p.y.round();
        if (px < 0 || py < 0 || px >= w || py >= h) continue;
        final l = page(u, v);
        im.setPixelRgb(px, py, l, l, (l * .97).round());
      }
    }
  }
  for (var py = 0; py < h && bend == 0; py++) {
    for (var px = 0; px < w; px++) {
      final (:u, :v) = cam.unproject(px.toDouble(), py.toDouble());
      if (u >= 0 && u <= 1 && v >= 0 && v <= 1) {
        final l = page(u, v);
        im.setPixelRgb(px, py, l, l, (l * .97).round());
      } else {
        final l = tableAt(px, py);
        im.setPixelRgb(px, py, l, (l * .9).round(), (l * .8).round());
      }
    }
  }
  return (jpeg: img.encodeJpg(im, quality: 92), truth: cam.truth, at: cam.at);
}

/// Knobs of a realistic scene, measured against the user's light-desk photo (scratchpad/r4/audit.json,
/// "test-infra"): desk/page luma step of 4–18 on the bare sides, soft optics, clutter with strong straight edges.
class SceneSpec {
  const SceneSpec(
    this.name, {
    this.content = 'latin',
    this.tiltX = 12,
    this.tiltY = 0,
    this.rotZ = 3,
    this.shiftX = 0,
    this.shiftY = 0,
    this.distance = .315,
    this.desk = 205,
    this.deskTexture = 9,
    this.noise = 5,
    this.paper = 236,
    this.lampX = -.6,
    this.lampY = -1,
    this.gradient = .25,
    this.warm = true,
    this.contactWidth = 14,
    this.contactDepth = .3,
    this.castDepth = 0,
    this.castFrom = .1,
    this.blur = 3,
    this.jpegQuality = 80,
    this.keyboard = false,
    this.deskEdge = false,
    this.cable = false,
    this.hintOffsets,
    this.finger = false,
    this.pen = false,
  });

  final String name;
  final String content; // content_<name>.png in test/fixtures/scanner
  final double tiltX, tiltY, rotZ, shiftX, shiftY, distance; // see PageCamera
  final int desk; // desk luma 40..235 (page paper is [paper], 236 by default)
  final double deskTexture; // amplitude of the low-frequency laminate/wood texture
  final double noise; // ± sensor noise
  final int paper;
  final double lampX, lampY; // where the light comes FROM, in page units (x right, y down): (-.6, -1) = top-left
  final double gradient; // illumination fall-off across the frame away from the lamp (0..0.3)
  final bool warm; // warm colour cast (g · .99, b · .97)
  final double contactWidth; // px: contact shadow hugging the sides that face away from the lamp (8–25)
  final double contactDepth; // .15–.35; 0 = no shadow at all
  final double castDepth; // a soft cast shadow (e.g. the phone's) over the part of the page away from the lamp
  final double castFrom; // where it starts, page units from the centre along the away-from-lamp axis
  final int blur; // gaussian radius at 1080 × 1440 (2–5)
  final int jpegQuality;
  final bool keyboard; // keyboard body + key grid above the page
  final bool deskEdge; // the desk's front edge below the page: a dark line, dark floor beyond
  final bool cable; // a bright cable snaking across the desk below the page
  final List<NPoint>? hintOffsets; // added to the truth corners = a deliberately wrong live outline
  final bool finger; // a finger holding the page's left edge ([fingerCapsule], round 8 #29)
  final bool pen; // a pen lying across the page ([penCapsule])

  /// Every knob, so a cached render can tell when its spec changed.
  String get knobs =>
      '$name c=$content tilt=$tiltX/$tiltY rot=$rotZ shift=$shiftX/$shiftY d=$distance desk=$desk/$deskTexture/$noise paper=$paper '
      'lamp=$lampX/$lampY grad=$gradient warm=$warm contact=$contactWidth/$contactDepth cast=$castDepth/$castFrom blur=$blur q=$jpegQuality '
      'kb=$keyboard edge=$deskEdge cable=$cable hint=${hintOffsets?.map((p) => p.toString()).join()}${finger ? ' finger' : ''}${pen ? ' pen' : ''}';
}

/// A rendered scene: the photo (JPEG), its true page quad (normalised, TL TR BR BL; corners may lie outside
/// 0..1 when the page runs off the frame) and the content texture it was rendered with (for ink/paper masks).
class Scene {
  const Scene(this.name, this.jpeg, this.width, this.height, this.truth, {this.wrongHint, this.contentName, this.image});
  final String name;
  final Uint8List jpeg;
  final int width, height;
  final Quad truth;
  final Quad? wrongHint;
  final String? contentName;
  final img.Image? image; // the uncompressed render (export only)

  /// True page mask: inside the page ⇔ the truth homography maps the point into the unit square.
  bool Function(NPoint) get inPage {
    final hm = Homography.of(truth);
    return (p) {
      final q = hm.unmap(p);
      return q.x >= 0 && q.x <= 1 && q.y >= 0 && q.y <= 1;
    };
  }

  Map<String, Object?> toJson() => {
    'name': name,
    'width': width,
    'height': height,
    'truth': [
      for (final p in truth.points) [p.x, p.y],
    ],
    if (wrongHint != null)
      'wrongHint': [
        for (final p in wrongHint!.points) [p.x, p.y],
      ],
    if (contentName != null) 'content': contentName,
  };
}

final _contentCache = <String, img.Image>{};

/// The page content texture `content_<name>.png` (rendered by scanner_scenes_export_test; paper = white).
img.Image loadContent(String name) => _contentCache.putIfAbsent(name, () {
  final f = File('$scannerFixtures/content_$name.png');
  if (!f.existsSync()) throw StateError('${f.path} missing: run `flutter test test/core/scanner_scenes_export_test.dart` once to render the content textures');
  return img.decodePng(f.readAsBytesSync())!.convert(numChannels: 3);
});

/// Separable gaussian blur on packed RGB bytes (package:image's filter goes through Color objects: too slow here).
Uint8List _gaussianRgb(Uint8List src, int w, int h, int radius) {
  if (radius <= 0) return src;
  final sigma = radius * 2 / 3, k = List<double>.generate(2 * radius + 1, (i) => math.exp(-math.pow(i - radius, 2) / (2 * sigma * sigma)));
  final sum = k.reduce((a, b) => a + b);
  for (var i = 0; i < k.length; i++) {
    k[i] /= sum;
  }
  final tmp = Float32List(w * h * 3), out = Uint8List(w * h * 3);
  for (var y = 0; y < h; y++) {
    for (var x = 0; x < w; x++) {
      var r = 0.0, g = 0.0, b = 0.0;
      for (var i = -radius; i <= radius; i++) {
        final xx = (x + i).clamp(0, w - 1), o = (y * w + xx) * 3, kk = k[i + radius];
        r += src[o] * kk;
        g += src[o + 1] * kk;
        b += src[o + 2] * kk;
      }
      final o = (y * w + x) * 3;
      tmp[o] = r;
      tmp[o + 1] = g;
      tmp[o + 2] = b;
    }
  }
  for (var y = 0; y < h; y++) {
    for (var x = 0; x < w; x++) {
      var r = 0.0, g = 0.0, b = 0.0;
      for (var i = -radius; i <= radius; i++) {
        final yy = (y + i).clamp(0, h - 1), o = (yy * w + x) * 3, kk = k[i + radius];
        r += tmp[o] * kk;
        g += tmp[o + 1] * kk;
        b += tmp[o + 2] * kk;
      }
      final o = (y * w + x) * 3;
      out[o] = r.round().clamp(0, 255);
      out[o + 1] = g.round().clamp(0, 255);
      out[o + 2] = b.round().clamp(0, 255);
    }
  }
  return out;
}

/// The foreign objects of the round 8 #29 scenes, as capsules in page millimetres (x right, y down from the page's
/// top-left corner; they may reach past the page): the axis from (ax, ay) to (bx, by) and the radius.
typedef Capsule = ({double ax, double ay, double bx, double by, double r});

/// A thumb holding the left edge: from the desk 30 mm out to 23 mm into the page (18 mm wide).
const Capsule fingerCapsule = (ax: -30, ay: 178, bx: 14, by: 170, r: 9);

/// A 9-mm pen lying across the text, 22° off the page's axes.
const Capsule penCapsule = (ax: 48, ay: 92, bx: 165, by: 140, r: 4.5);

/// Distance (mm) of page point ([x], [y] mm) from [c]'s axis, and its signed offset across the axis.
({double d, double across}) capsuleAt(Capsule c, double x, double y) {
  final dx = c.bx - c.ax, dy = c.by - c.ay, l2 = dx * dx + dy * dy;
  final t = (((x - c.ax) * dx + (y - c.ay) * dy) / l2).clamp(0.0, 1.0);
  final px = c.ax + dx * t - x, py = c.ay + dy * t - y;
  return (d: math.sqrt(px * px + py * py), across: ((x - c.ax) * dy - (y - c.ay) * dx) / math.sqrt(l2));
}

/// How far (mm) page point ([x], [y] mm) lies past [c] and its shadow (cast [pen] ? (1.5, 2) : (2.5, 3.5) mm away
/// from the lamp, 1 mm wider than the object); ≤ 0 = under either.
double pastObject(Capsule c, double x, double y, {required bool pen}) =>
    math.min(capsuleAt(c, x, y).d - c.r, capsuleAt(c, x - (pen ? 1.5 : 2.5), y - (pen ? 2 : 3.5)).d - c.r - 1);

/// Whether page point (u, v ∈ 0..1) lies under [c].
bool underCapsule(Capsule c, double u, double v) => capsuleAt(c, u * PageCamera.pw * 1000, v * PageCamera.ph * 1000).d <= c.r;

/// Renders [spec] as a [w] × [h] photo: pinhole projection of the content texture, desk with texture, lamp
/// illumination + contact/cast shadows, clutter, optical blur, sensor noise, JPEG.
Scene renderScene(SceneSpec s, {int w = 1080, int h = 1440, bool keepImage = false}) {
  final cam = PageCamera(tiltX: s.tiltX, tiltY: s.tiltY, rotZ: s.rotZ, shiftX: s.shiftX, shiftY: s.shiftY, distance: s.distance, w: w, h: h);
  final content = loadContent(s.content), cw = content.width, chh = content.height, cb = content.getBytes(order: img.ChannelOrder.rgb);
  final tl = cam.project(0, 0), tr = cam.project(1, 0);
  final pagePx = math.sqrt(math.pow(tr.x - tl.x, 2) + math.pow(tr.y - tl.y, 2)); // page width in px
  final ll = math.sqrt(s.lampX * s.lampX + s.lampY * s.lampY), ax = -s.lampX / ll, ay = -s.lampY / ll; // away-from-lamp axis
  // Sides facing away from the lamp (outward normal · away axis): the paper's thickness shades the desk there.
  final shadeLeft = -ax > .3, shadeRight = ax > .3, shadeTop = -ay > .3, shadeBottom = ay > .3;
  final out = Uint8List(w * h * 3);
  var seed = 11;
  var o = 0;
  for (var py = 0; py < h; py++) {
    for (var px = 0; px < w; px++) {
      final (:u, :v) = cam.unproject(px.toDouble(), py.toDouble());
      final inside = u >= 0 && u <= 1 && v >= 0 && v <= 1;
      double r, g, b;
      if (inside) {
        final ci = ((cw - 1) * u).round(), cj = ((chh - 1) * v).round(), co = (cj * cw + ci) * 3;
        final k = s.paper / 255;
        r = cb[co] * k;
        g = cb[co + 1] * k;
        b = cb[co + 2] * k * .98;
      } else {
        final t = s.deskTexture * (math.sin(px / 37.0 + 2 * math.sin(py / 110.0)) * .6 + math.sin(py / 23.0 + px / 400.0) * .4);
        final l = s.desk + t;
        r = l;
        g = l * .97;
        b = l * .92;
        if (s.keyboard && u > -.3 && u < 1.25 && v > -.5 && v < -.1) {
          // Keyboard above the page: dark body with a grid of lighter keys (many straight, parallel edges).
          final pitch = 38 / pagePx, fx = (u + .3) % pitch / pitch, fy = (v + .5) % pitch / pitch;
          final kx = ((u + .3) / pitch).floor(), ky = ((v + .5) / pitch).floor();
          final key = fx > .1 && fx < .9 && fy > .1 && fy < .9 && v > -.47 && v < -.13;
          final l = key ? 95.0 + 10 * ((kx + ky) % 3) : 38.0;
          r = l;
          g = l;
          b = l * 1.05;
        }
        if (s.deskEdge && v > 1.25) {
          // The desk's front edge (a thin bright lip) and the dark floor/lap beyond it.
          final l = v < 1.27 ? 215.0 : 42.0;
          r = l;
          g = l * .9;
          b = l * .8;
        }
        if (s.cable && u > -.6 && u < 1.6 && (v - (1.12 + .05 * math.sin(u * 7))).abs() < .009) {
          r = 232;
          g = 232;
          b = 228;
        }
        // Contact shadow hugging the sides that face away from the lamp.
        final dx = u < 0 ? -u : (u > 1 ? u - 1 : 0.0), dy = (v < 0 ? -v : (v > 1 ? v - 1 : 0.0)) * PageCamera.ph / PageCamera.pw;
        final shaded = (u < 0 && shadeLeft) || (u > 1 && shadeRight) || (v < 0 && shadeTop) || (v > 1 && shadeBottom);
        if (shaded && s.contactDepth > 0) {
          final d = math.sqrt(dx * dx + dy * dy) * pagePx;
          final k = 1 - s.contactDepth * math.exp(-d / s.contactWidth);
          r *= k;
          g *= k;
          b *= k;
        }
      }
      if (s.finger || s.pen) {
        // Objects over the page (round 8 #29), on the page plane: a soft shadow 2.5 / 3.5 mm away from the lamp (top
        // left), then the object shaded like a cylinder; the pen has a specular stripe.
        final mx = u * PageCamera.pw * 1000, my = v * PageCamera.ph * 1000;
        for (final (c, isPen) in [if (s.finger) (fingerCapsule, false), if (s.pen) (penCapsule, true)]) {
          final shade = capsuleAt(c, mx - (isPen ? 1.5 : 2.5), my - (isPen ? 2 : 3.5));
          final k = 1 - .3 * ((c.r + 1 - shade.d) / 2).clamp(0.0, 1.0);
          r *= k;
          g *= k;
          b *= k;
          final at = capsuleAt(c, mx, my);
          if (at.d > c.r) continue;
          final cyl = math.sqrt(1 - (at.d / c.r) * (at.d / c.r));
          if (isPen) {
            final spec = at.across > -.5 * c.r && at.across < -.15 * c.r ? 80.0 : 0.0;
            r = 30 * (.55 + .45 * cyl) + spec;
            g = 52 * (.55 + .45 * cyl) + spec;
            b = 140 * (.55 + .45 * cyl) + spec;
          } else {
            // Light skin under the page's light: about 0.6 × the paper's luma.
            r = 208 * (.7 + .3 * cyl);
            g = 150 * (.7 + .3 * cyl);
            b = 120 * (.7 + .3 * cyl);
          }
        }
      }
      if (s.castDepth > 0) {
        // Soft-edged cast shadow over the part of the scene away from the lamp (page and desk alike).
        final t = (u - .5) * ax + (v - .5) * ay, e = ((t - s.castFrom) / .06).clamp(-1.0, 1.0);
        final k = 1 - s.castDepth * (e + 1) / 2;
        r *= k;
        g *= k;
        b *= k;
      }
      // Illumination falls off across the frame away from the lamp, plus the warm cast of a desk lamp.
      final it = ((px / w - .5) * ax + (py / h - .5) * ay + .5).clamp(0.0, 1.0), ik = 1 - s.gradient * it;
      r *= ik;
      g *= ik * (s.warm ? .99 : 1);
      b *= ik * (s.warm ? .97 : 1);
      seed = (seed * 1103515245 + 12345) & 0x7fffffff;
      final nz = ((seed >> 16) % 1001 / 1000 - .5) * 2 * s.noise;
      out[o++] = (r + nz).round().clamp(0, 255);
      out[o++] = (g + nz).round().clamp(0, 255);
      out[o++] = (b + nz).round().clamp(0, 255);
    }
  }
  final blurred = _gaussianRgb(out, w, h, s.blur);
  final im = img.Image.fromBytes(width: w, height: h, bytes: blurred.buffer, numChannels: 3, order: img.ChannelOrder.rgb);
  final truth = cam.truth;
  final hint = s.hintOffsets == null ? null : Quad(truth.tl + s.hintOffsets![0], truth.tr + s.hintOffsets![1], truth.br + s.hintOffsets![2], truth.bl + s.hintOffsets![3]);
  return Scene(
    s.name,
    img.encodeJpg(im, quality: s.jpegQuality),
    w,
    h,
    truth,
    wrongHint: hint,
    contentName: s.content,
    image: keepImage ? im : null,
  );
}

/// Bump when [renderScene] changes: cached renders whose key differs are re-rendered.
const _rendererVersion = 1;

/// [renderScene] with a JPEG cache in test/fixtures/scanner/generated (rendering 1080 × 1440 in pure Dart takes
/// seconds per scene; the benchmark must stay under 90 s). The cache is keyed by every knob plus the renderer
/// version, so a changed spec or renderer re-renders.
Scene cachedScene(SceneSpec s) {
  final dir = Directory('$scannerFixtures/generated')..createSync(recursive: true);
  final jpg = File('${dir.path}/${s.name}.jpg'), meta = File('${dir.path}/${s.name}.json');
  final key = 'v$_rendererVersion ${s.knobs} content=${File('$scannerFixtures/content_${s.content}.png').lengthSync()}';
  if (jpg.existsSync() && meta.existsSync()) {
    final j = jsonDecode(meta.readAsStringSync()) as Map<String, Object?>;
    if (j['key'] == key) {
      final t = (j['truth'] as List).map((p) => (p as List).cast<num>()).toList();
      final hint = (j['wrongHint'] as List?)?.map((p) => (p as List).cast<num>()).toList();
      Quad q(List<List<num>> v) => Quad(NPoint(v[0][0] * 1.0, v[0][1] * 1.0), NPoint(v[1][0] * 1.0, v[1][1] * 1.0), NPoint(v[2][0] * 1.0, v[2][1] * 1.0), NPoint(v[3][0] * 1.0, v[3][1] * 1.0));
      return Scene(s.name, jpg.readAsBytesSync(), j['width'] as int, j['height'] as int, q(t), wrongHint: hint == null ? null : q(hint), contentName: s.content);
    }
  }
  final scene = renderScene(s);
  jpg.writeAsBytesSync(scene.jpeg);
  meta.writeAsStringSync(jsonEncode({...scene.toJson(), 'key': key}));
  return scene;
}

/// The ten SPEC §17 acceptance cases, then the round 8 #29 object scenes. whiteOnWhite is the user's light-desk photo in synthetic form: desk within
/// 10 luma of the paper, lamp straight above so three sides are bare (no shadow), soft optics, keyboard above and
/// clutter below; its wrongHint is the page+desk blob the live detector produced on the real photo.
final benchmarkScenes = <SceneSpec>[
  const SceneSpec('whiteOnBlack', desk: 35, deskTexture: 4, tiltX: 15, rotZ: -4, blur: 2, contactWidth: 10),
  const SceneSpec(
    'whiteOnWhite',
    desk: 228,
    deskTexture: 6,
    tiltX: 25,
    rotZ: 4,
    shiftY: -.01,
    lampX: 0,
    lampY: -1,
    gradient: .22,
    contactWidth: 20,
    contactDepth: .3,
    blur: 5,
    keyboard: true,
    deskEdge: true,
    cable: true,
    hintOffsets: [NPoint(-.05, -.09), NPoint(.17, -.1), NPoint(.14, .03), NPoint(-.03, .03)],
  ),
  const SceneSpec('partlyShadowed', content: 'form', desk: 120, castDepth: .45, castFrom: .05, blur: 3, tiltX: 12, rotZ: 2),
  const SceneSpec('strongPerspective', desk: 150, tiltX: 40, rotZ: 0, shiftY: .01, blur: 2),
  const SceneSpec('slightlyRotated', desk: 160, tiltX: 8, rotZ: 12, blur: 3),
  const SceneSpec('weakEdges', desk: 228, deskTexture: 5, tiltX: 10, rotZ: 2, gradient: .15, contactWidth: 10, contactDepth: .12, blur: 4),
  const SceneSpec('printedArabic', content: 'arabic', desk: 90, tiltX: 15, rotZ: -3, blur: 3),
  const SceneSpec('handwriting', content: 'handwriting', desk: 180, tiltX: 10, rotZ: 6, castDepth: .2, castFrom: .2, blur: 3),
  const SceneSpec('colouredDocument', content: 'coloured', desk: 200, tiltX: 18, rotZ: -5, blur: 3, keyboard: true),
  const SceneSpec('manualCornerAdjust', content: 'form', desk: 140, tiltX: 20, rotZ: 5, blur: 3, hintOffsets: [NPoint(-.03, -.03), NPoint(.03, -.03), NPoint(.03, .03), NPoint(-.03, .03)]),
  // Round 8 #29: a finger holding the page and a pen over the text, found and offered for removal.
  const SceneSpec('fingerOnEdge', desk: 150, tiltX: 10, rotZ: 3, blur: 3, finger: true),
  const SceneSpec('penOnPage', content: 'form', desk: 170, tiltX: 12, rotZ: -2, blur: 3, pen: true),
];

/// A real photo fixture: `<name>.png` (a screenshot or photo) with a `<name>.json` sidecar
/// {crop:[x0,y0,x1,y1], truthCrop:[[x,y]×4] TL TR BR BL in crop px, wrongLiveQuad:[[x,y]×4] in the live analysis
/// frame (analysisWidth × analysisHeight, default 320 wide at the crop's aspect), sensorRotation: 90}.
/// The crop is upscaled to a 2000-px working photo (what preparePhoto sees from a real capture), stored rotated
/// like a phone sensor frame with the EXIF orientation that turns it upright again.
Scene? loadRealScene(String pngPath, String jsonPath) {
  final png = File(pngPath), sidecar = File(jsonPath);
  if (!png.existsSync() || !sidecar.existsSync()) return null;
  final j = jsonDecode(sidecar.readAsStringSync()) as Map<String, Object?>;
  final crop = (j['crop'] as List).cast<num>();
  final full = img.decodeImage(png.readAsBytesSync())!;
  final im = img.copyCrop(full, x: crop[0].toInt(), y: crop[1].toInt(), width: (crop[2] - crop[0]).toInt(), height: (crop[3] - crop[1]).toInt()).convert(numChannels: 3);
  final cw = im.width, ch = im.height;
  Quad quad(String key, double sx, double sy) {
    final pts = (j[key] as List).map((p) => (p as List).cast<num>()).toList();
    return Quad(NPoint(pts[0][0] / sx, pts[0][1] / sy), NPoint(pts[1][0] / sx, pts[1][1] / sy), NPoint(pts[2][0] / sx, pts[2][1] / sy), NPoint(pts[3][0] / sx, pts[3][1] / sy));
  }

  final truth = quad('truthCrop', cw.toDouble(), ch.toDouble());
  final aw = (j['analysisWidth'] as num?)?.toDouble() ?? 320, ah = (j['analysisHeight'] as num?)?.toDouble() ?? (aw * ch / cw).roundToDouble();
  final hint = j['wrongLiveQuad'] == null ? null : Quad.ordered(quad('wrongLiveQuad', aw, ah).points);
  final big = ch >= cw ? img.copyResize(im, height: 2000, interpolation: img.Interpolation.cubic) : img.copyResize(im, width: 2000, interpolation: img.Interpolation.cubic);
  final rot = (j['sensorRotation'] as num?)?.toInt() ?? 0;
  // EXIF 6 = "turn 90° clockwise to view": the stored pixels are the upright image turned counter-clockwise.
  final stored = rot == 90 ? (img.copyRotate(big, angle: -90)..exif.imageIfd.orientation = 6) : big;
  final name = png.uri.pathSegments.last.replaceAll('.png', '');
  return Scene(name, img.encodeJpg(stored, quality: 90), big.width, big.height, truth, wrongHint: hint);
}

/// The repo's real light-desk fixture plus any `<name>.png/.json` pairs in $PDFNOVA_EXTRA_SCENES (kept out of the
/// repo, e.g. the CamScanner preview, which is a benchmark only).
List<Scene> loadRealScenes() {
  final out = <Scene>[];
  final repo = loadRealScene('$scannerFixtures/light_desk_preview.png', '$scannerFixtures/light_desk_preview.json');
  if (repo != null) out.add(repo);
  final extra = Platform.environment['PDFNOVA_EXTRA_SCENES'];
  if (extra != null && Directory(extra).existsSync()) {
    for (final f in Directory(extra).listSync().whereType<File>().where((f) => f.path.endsWith('.png')).toList()..sort((a, b) => a.path.compareTo(b.path))) {
      final s = loadRealScene(f.path, f.path.replaceAll(RegExp(r'\.png$'), '.json'));
      if (s != null) out.add(s);
    }
  }
  return out;
}

// ───────────────────────────── round 11: coloured planar objects ─────────────────────────────

/// A box (or a flat card / sheet when [depthMm] is 0) lying on a desk, photographed like [renderScene]: its top face
/// ([face]: a printed design in face coordinates) is the target; its visible sides are the same print shaded darker,
/// so a detector that takes "the coloured blob" instead of the top face is caught. Desks: white, wood, darkWood,
/// dark, grey. [castDepth] lays a soft shadow band across object and desk alike; [flare] lifts the blacks (veiling
/// glare); [cover] adds the notebook's translucent plastic sheet sticking out on the right; [clutter] a dark mouse
/// pad with a red rim and a keyboard behind the object (the owner's desk).
class ObjectSpec {
  const ObjectSpec(
    this.name, {
    required this.face,
    this.wMm = 120,
    this.hMm = 80,
    this.depthMm = 30,
    this.desk = 'white',
    this.tiltX = 18,
    this.tiltY = 0,
    this.rotZ = 8,
    this.shiftX = 0,
    this.shiftY = 0,
    this.distance = .32,
    this.lampX = -.6,
    this.lampY = -1,
    this.gradient = .18,
    this.castDepth = 0,
    this.castFrom = 0,
    this.blur = 2,
    this.noise = 4,
    this.flare = 8,
    this.jpegQuality = 85,
    this.cover = false,
    this.clutter = false,
    this.edgeSoftness = 0,
  });
  final String name, face, desk;
  final double wMm, hMm, depthMm, tiltX, tiltY, rotZ, shiftX, shiftY, distance, lampX, lampY, gradient, castDepth, castFrom;
  final int blur, jpegQuality;
  final double noise, flare;
  final bool cover, clutter;
  final double edgeSoftness; // 0..1: the face's colour fades towards the desk colour over its outer 4 mm (low-contrast edges)

  String get knobs =>
      'obj $name $face ${wMm}x${hMm}x$depthMm desk=$desk tilt=$tiltX/$tiltY rot=$rotZ shift=$shiftX/$shiftY d=$distance lamp=$lampX/$lampY '
      'grad=$gradient cast=$castDepth/$castFrom blur=$blur noise=$noise flare=$flare q=$jpegQuality cover=$cover clutter=$clutter soft=$edgeSoftness';
}

/// The printed design of a face at (u, v) ∈ 0..1 of a [wMm] × [hMm] face, sRGB.
(double, double, double) objectFace(String face, double u, double v, double wMm, double hMm) {
  bool rows(double v0, double v1, double pitchMm, double inkMm) => v >= v0 && v <= v1 && ((v - v0) * hMm) % pitchMm < inkMm;
  bool disk(double cu, double cv, double rMm) => math.pow((u - cu) * wMm, 2) + math.pow((v - cv) * hMm, 2) <= rMm * rMm;
  switch (face) {
    case 'red': // medicine carton: red, a white band with text, a darker logo block, a yellow stripe
      if (v > .62 && v < .80) return u > .1 && u < .7 && rows(.65, .78, 3.2, 1.2) ? (40, 40, 45) : (238, 236, 232);
      if (u > .07 && u < .36 && v > .12 && v < .46) return disk(.215, .29, 9) ? (245, 240, 235) : (138, 18, 24);
      if (v > .88 && v < .93) return (242, 196, 40);
      if (u > .45 && u < .9 && rows(.15, .45, 4.5, 2)) return (250, 238, 236);
      return (196, 30, 38);
    case 'blue': // product box: deep blue, white title, a green badge, a light-blue panel
      if (disk(.8, .3, 12)) return (44, 160, 86);
      if (u > .08 && u < .62 && rows(.14, .32, 5, 2.6)) return (246, 246, 250);
      if (u > .1 && u < .9 && v > .56 && v < .86) return rows(.6, .82, 4, 1.4) && u < .7 ? (20, 40, 90) : (120, 170, 226);
      return (26, 74, 160);
    case 'lotion': // teal-green lotion box with a white label
      if (u > .15 && u < .85 && v > .3 && v < .72) return u > .22 && u < .78 && rows(.36, .66, 3.6, 1.3) ? (30, 70, 60) : (240, 242, 238);
      if (v < .12) return (24, 96, 80);
      return (36, 142, 118);
    case 'cookie': // multicolour cookie box: yellow ground, red title band, brown cookies, a blue badge, a gradient
      if (v < .22) return u > .1 && u < .75 && rows(.06, .18, 4.4, 2.2) ? (250, 244, 230) : (198, 40, 36);
      for (final (cu, cv) in [(.25, .5), (.48, .58), (.7, .48), (.36, .76), (.62, .78)]) {
        if (disk(cu, cv, 11)) return disk(cu + .02, cv - .03, 2.5) ? (60, 32, 16) : (128, 74, 34);
      }
      if (disk(.86, .86, 8)) return (30, 90, 190);
      if (v > .32) return (236 - 40 * (v - .32), 186 - 50 * (v - .32), 52.0);
      return (236, 188, 48);
    case 'card': // orange-pink loyalty card with a white text panel
      if (u > .06 && u < .55 && v > .55 && v < .86) return rows(.6, .82, 3.2, 1.2) && u < .48 ? (50, 40, 40) : (246, 240, 236);
      if (disk(.8, .3, 7)) return (255, 214, 80);
      return (232, 108, 86);
    case 'kraft': // kraft-orange packaging with dark print (the shadow-across scene)
      if (u > .1 && u < .8 && rows(.2, .5, 6, 3)) return (60, 34, 20);
      if (v > .7 && v < .85) return (180, 30, 40);
      return (206, 130, 64);
    case 'notebook': // white spiral notebook cover: red dot clusters top and bottom, a dotted red logo
      final cu = (u * 37).floor(), cv = (v * 53).floor(), rnd = (cu * 7919 + cv * 104729) % 97;
      final dot = rnd < 40 && disk((cu + .5) / 37, (cv + .5) / 53, 1.5);
      if (dot && ((v < .1 && u < .55) || (v > .86 && u < .45))) return (205, 52, 48);
      if (v > .44 && v < .48 && u > .38 && u < .66 && disk(((u * 60).floor() + .5) / 60, .46, 1.2)) return (200, 60, 56);
      return (232, 232, 228);
    default: // 'paper': white sheet, text rows
      if (u > .1 && u < .9 && rows(.1, .9, 6, 1.6)) return (44, 44, 48);
      return (240, 240, 236);
  }
}

(double, double, double) _deskAt(String desk, double lx, double ly) {
  final mmx = lx * 1000, mmy = ly * 1000;
  switch (desk) {
    case 'wood':
    case 'darkWood':
      final grain = .82 + .12 * math.sin(mmy / 2.1 + 3 * math.sin(mmx / 60)) + .06 * math.sin(mmy / .7 + mmx / 90);
      final base = desk == 'wood' ? (128.0, 82.0, 50.0) : (78.0, 50.0, 32.0);
      return (base.$1 * grain, base.$2 * grain, base.$3 * grain);
    case 'dark':
      final t = 2 * math.sin(mmx / 37 + 2 * math.sin(mmy / 110));
      return (38 + t, 36 + t, 35 + t);
    case 'grey':
      return (150, 150, 152);
    default: // white laminate
      final t = 4 * math.sin(mmx / 37 + 2 * math.sin(mmy / 110)) + 2 * math.sin(mmy / 23);
      return (226 + t, 225 + t, 220 + t);
  }
}

/// Renders an [ObjectSpec] as a 3:4 phone photo; [Scene.truth] = the top face's corners.
Scene renderObjectScene(ObjectSpec s, {int w = 1080, int h = 1440}) {
  final cam = PageCamera(tiltX: s.tiltX, tiltY: s.tiltY, rotZ: s.rotZ, shiftX: s.shiftX, shiftY: s.shiftY, distance: s.distance, w: w, h: h);
  final r = cam.r, t = [cam.shiftX, cam.shiftY, cam.distance];
  final bt = [for (var i = 0; i < 3; i++) r[0][i] * t[0] + r[1][i] * t[1] + r[2][i] * t[2]]; // Rᵀ·T
  final hw = s.wMm / 2000, hh = s.hMm / 2000, d = s.depthMm / 1000;
  ({double x, double y}) proj(double lx, double ly, double lz) {
    final x = r[0][0] * lx + r[0][1] * ly + r[0][2] * lz + t[0], y = r[1][0] * lx + r[1][1] * ly + r[1][2] * lz + t[1];
    final z = r[2][0] * lx + r[2][1] * ly + r[2][2] * lz + t[2];
    return (x: cam.ccx + cam.f * x / z, y: cam.ccy + cam.f * y / z);
  }

  NPoint np(({double x, double y}) p) => NPoint(p.x / (w - 1), p.y / (h - 1));
  final truth = Quad(np(proj(-hw, -hh, -d)), np(proj(hw, -hh, -d)), np(proj(hw, hh, -d)), np(proj(-hw, hh, -d)));
  final ll = math.sqrt(s.lampX * s.lampX + s.lampY * s.lampY), ax = -s.lampX / ll, ay = -s.lampY / ll;
  final out = Uint8List(w * h * 3);
  var seed = 13, o = 0;
  for (var py = 0; py < h; py++) {
    for (var px = 0; px < w; px++) {
      final dx = (px - cam.ccx) / cam.f, dy = (py - cam.ccy) / cam.f;
      final a = [for (var i = 0; i < 3; i++) r[0][i] * dx + r[1][i] * dy + r[2][i]]; // Rᵀ·d
      var bestK = double.infinity;
      var col = (0.0, 0.0, 0.0);
      var hitLx = 0.0, hitLy = 0.0;
      void consider(double k, (double, double, double) c, double lx, double ly) {
        if (k > 0 && k < bestK) {
          bestK = k;
          col = c;
          hitLx = lx;
          hitLy = ly;
        }
      }

      // Top face (z = −d) and the notebook's rings / translucent cover just beside it.
      if (a[2].abs() > 1e-9) {
        final k = (-d + bt[2]) / a[2], lx = k * a[0] - bt[0], ly = k * a[1] - bt[1];
        if (lx.abs() <= hw && ly.abs() <= hh) {
          final u = (lx + hw) / (2 * hw), v = (ly + hh) / (2 * hh);
          var c = objectFace(s.face, u, v, s.wMm, s.hMm);
          if (s.edgeSoftness > 0) {
            final edgeMm = math.min(math.min(u, 1 - u) * s.wMm, math.min(v, 1 - v) * s.hMm);
            final f = s.edgeSoftness * (1 - (edgeMm / 4).clamp(0.0, 1.0));
            final dc = _deskAt(s.desk, lx, ly);
            c = (c.$1 + (dc.$1 - c.$1) * f, c.$2 + (dc.$2 - c.$2) * f, c.$3 + (dc.$3 - c.$3) * f);
          }
          consider(k, c, lx, ly);
        } else if (s.face == 'notebook' && lx < -hw && lx > -hw - .007 && ly.abs() <= hh * .96) {
          if (((ly + hh) * 1000) % 6 < 2) consider(k, (196, 198, 204), lx, ly); // spiral wire every 6 mm
        } else if (s.cover && lx > hw && lx < hw + .016 && ly.abs() <= hh * .9) {
          final dc = _deskAt(s.desk, lx, ly);
          consider(k, (dc.$1 * .55 + 110, dc.$2 * .55 + 112, dc.$3 * .55 + 116), lx, ly);
        }
      }
      // Sides (a box with depth): x = ±hw, y = ±hh, z in [−d, 0]; shaded by which way they face the lamp.
      if (d > 0) {
        for (final (axis, sign) in [(0, -1.0), (0, 1.0), (1, -1.0), (1, 1.0)]) {
          if (a[axis].abs() < 1e-9) continue;
          final k = (sign * (axis == 0 ? hw : hh) + bt[axis]) / a[axis];
          final lx = k * a[0] - bt[0], ly = k * a[1] - bt[1], lz = k * a[2] - bt[2];
          if (lz < -d || lz > 0) continue;
          if (axis == 0 ? ly.abs() > hh : lx.abs() > hw) continue;
          final along = axis == 0 ? (ly + hh) / (2 * hh) : (lx + hw) / (2 * hw);
          final c = objectFace(s.face, axis == 0 ? (sign < 0 ? .02 : .98) : along, axis == 0 ? along : (sign < 0 ? .02 : .98), s.wMm, s.hMm);
          final facing = axis == 0 ? sign * -ax : sign * -ay; // > 0: faces the lamp
          final shade = .62 + .2 * facing.clamp(-1.0, 1.0);
          consider(k, (c.$1 * shade, c.$2 * shade, c.$3 * shade), lx, ly);
        }
      }
      // The desk (z = 0) with a soft contact shadow cast away from the lamp, and the clutter.
      if (a[2].abs() > 1e-9) {
        final k = bt[2] / a[2], lx = k * a[0] - bt[0], ly = k * a[1] - bt[1];
        var c = _deskAt(s.desk, lx, ly);
        if (s.clutter && ly < -hh - .03) {
          final pad = ly > -hh - .16 && lx > -hw * .3 && lx < hw + .12;
          final rim = pad && (ly < -hh - .155 || ly > -hh - .035 || lx < -hw * .3 + .005 || lx > hw + .115);
          if (pad) c = rim ? (190, 40, 44) : (30, 30, 34);
          if (ly < -hh - .19) {
            final key = ((lx * 1000) % 19).abs() < 15 && ((ly * 1000) % 19).abs() < 15;
            c = key ? (36, 36, 40) : (196, 196, 200);
          }
        }
        final sx = lx - ax * d * .8, sy = ly - ay * d * .8; // the footprint pushed away from the lamp
        final ex = math.max(0.0, sx.abs() - hw), ey = math.max(0.0, sy.abs() - hh);
        final dist = math.sqrt(ex * ex + ey * ey) * 1000; // mm
        final sh = 1 - (d > 0 ? .4 : .15) * math.exp(-dist / (d > 0 ? 6 : 2));
        consider(k, (c.$1 * sh, c.$2 * sh, c.$3 * sh), lx, ly);
      }
      var (cr, cg, cb) = col;
      if (s.castDepth > 0) {
        final tt = (hitLx / (2 * hw)) * ax + (hitLy / (2 * hh)) * ay, e = ((tt - s.castFrom) / .08).clamp(-1.0, 1.0);
        final kk = 1 - s.castDepth * (e + 1) / 2;
        cr *= kk;
        cg *= kk;
        cb *= kk;
      }
      final it = ((px / w - .5) * ax + (py / h - .5) * ay + .5).clamp(0.0, 1.0), ik = 1 - s.gradient * it;
      seed = (seed * 1103515245 + 12345) & 0x7fffffff;
      final nz = ((seed >> 16) % 1001 / 1000 - .5) * 2 * s.noise;
      final fl = s.flare, keep = 1 - fl / 255;
      out[o++] = (cr * ik * keep + fl + nz).round().clamp(0, 255);
      out[o++] = (cg * ik * .99 * keep + fl + nz).round().clamp(0, 255);
      out[o++] = (cb * ik * .96 * keep + fl + nz).round().clamp(0, 255);
    }
  }
  final blurred = _gaussianRgb(out, w, h, s.blur);
  final im = img.Image.fromBytes(width: w, height: h, bytes: blurred.buffer, numChannels: 3, order: img.ChannelOrder.rgb);
  return Scene(s.name, img.encodeJpg(im, quality: s.jpegQuality), w, h, truth);
}

/// [renderObjectScene] with the same JPEG cache as [cachedScene].
Scene cachedObjectScene(ObjectSpec s) {
  final dir = Directory('$scannerFixtures/generated')..createSync(recursive: true);
  final jpg = File('${dir.path}/${s.name}.jpg'), meta = File('${dir.path}/${s.name}.json');
  final key = 'v1 ${s.knobs}';
  if (jpg.existsSync() && meta.existsSync()) {
    final j = jsonDecode(meta.readAsStringSync()) as Map<String, Object?>;
    if (j['key'] == key) {
      final t = (j['truth'] as List).map((p) => (p as List).cast<num>()).toList();
      return Scene(s.name, jpg.readAsBytesSync(), j['width'] as int, j['height'] as int, Quad(NPoint(t[0][0] * 1.0, t[0][1] * 1.0), NPoint(t[1][0] * 1.0, t[1][1] * 1.0), NPoint(t[2][0] * 1.0, t[2][1] * 1.0), NPoint(t[3][0] * 1.0, t[3][1] * 1.0)));
    }
  }
  final scene = renderObjectScene(s);
  jpg.writeAsBytesSync(scene.jpeg);
  meta.writeAsStringSync(jsonEncode({...scene.toJson(), 'key': key}));
  return scene;
}

/// The round 11 planar-object set (owner's item 26 cases, synthetic until the real photos arrive).
const objectScenes = <ObjectSpec>[
  ObjectSpec('redCartonOnWhite', face: 'red', wMm: 120, hMm: 62, depthMm: 28, desk: 'white', tiltX: 20, rotZ: 9),
  ObjectSpec('blueBoxOnWood', face: 'blue', wMm: 150, hMm: 105, depthMm: 40, desk: 'wood', tiltX: 16, rotZ: -6),
  ObjectSpec('lotionOnWood', face: 'lotion', wMm: 110, hMm: 60, depthMm: 35, desk: 'wood', tiltX: 22, rotZ: 14, distance: .28),
  ObjectSpec('cookieOnGrey', face: 'cookie', wMm: 170, hMm: 120, depthMm: 50, desk: 'grey', tiltX: 14, rotZ: 4, distance: .36),
  ObjectSpec('cardOnDark', face: 'card', wMm: 85.6, hMm: 54, depthMm: 0.8, desk: 'dark', tiltX: 12, rotZ: -10, distance: .2),
  ObjectSpec('cardOnWood', face: 'card', wMm: 85.6, hMm: 54, depthMm: 0.8, desk: 'wood', tiltX: 25, rotZ: 18, distance: .24),
  ObjectSpec('kraftShadowAcross', face: 'kraft', wMm: 140, hMm: 100, depthMm: 40, desk: 'white', tiltX: 15, rotZ: 3, castDepth: .45, castFrom: 0),
  ObjectSpec('redCartonLowContrast', face: 'red', wMm: 120, hMm: 62, depthMm: 28, desk: 'wood', tiltX: 20, rotZ: -7, edgeSoftness: .6, blur: 3),
  ObjectSpec('notebookOnDarkWood', face: 'notebook', wMm: 105, hMm: 148, depthMm: 12, desk: 'darkWood', tiltX: 30, rotZ: 80, shiftX: .03, distance: .34, cover: true, clutter: true),
  ObjectSpec('smallRedCarton', face: 'red', wMm: 90, hMm: 45, depthMm: 25, desk: 'white', tiltX: 18, rotZ: -15, distance: .5),
];

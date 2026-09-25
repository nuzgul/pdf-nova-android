import 'dart:io';
import 'dart:isolate';
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:image/image.dart' as img;

import 'edge_detect.dart';

/// original: untouched colours · enhanced ("Auto"): levels + sharpen · document ("magic colour"): white paper,
/// shadows and colour cast removed, darker ink, colours kept · color: vivid · grayscale · bw: adaptive threshold.
enum ScanFilter { original, enhanced, document, color, grayscale, bw }

/// Everything needed to (re)produce a processed page from its original photo. Plain data → isolate-safe.
class ScanEdit {
  const ScanEdit({this.quad = Quad.full, this.bend, this.turns = 0, this.filter = ScanFilter.enhanced, this.brightness = 0, this.contrast = 1, this.sharpen = false, this.cleanup = false});
  final Quad quad;
  final List<double>? bend; // curvature of the sides from edge detection ([coons]); null = straight
  final int turns; // clockwise quarter turns
  final ScanFilter filter;
  final double brightness; // -0.5..0.5
  final double contrast; // 0.5..2
  final bool sharpen;
  final bool cleanup; // shadow / uneven-light / background noise removal

  ScanEdit copyWith({Quad? quad, int? turns, ScanFilter? filter, double? brightness, double? contrast, bool? sharpen, bool? cleanup}) => ScanEdit(
    quad: quad ?? this.quad,
    bend: bend,
    turns: turns ?? this.turns,
    filter: filter ?? this.filter,
    brightness: brightness ?? this.brightness,
    contrast: contrast ?? this.contrast,
    sharpen: sharpen ?? this.sharpen,
    cleanup: cleanup ?? this.cleanup,
  );

  /// The page outline from detection or the crop screen: corners plus the sides' curvature.
  ScanEdit withOutline(Quad q, List<double>? b) => ScanEdit(quad: q, bend: b, turns: turns, filter: filter, brightness: brightness, contrast: contrast, sharpen: sharpen, cleanup: cleanup);

  String get cacheKey =>
      '${quad.toList().map((v) => v.toStringAsFixed(3)).join(',')}|${bend == null ? '-' : Object.hashAll(bend!)}|$turns|${filter.name}|${brightness.toStringAsFixed(2)}|${contrast.toStringAsFixed(2)}|$sharpen|$cleanup';
}

/// Decodes a photo, applies EXIF orientation and returns an upright image.
img.Image decodeUpright(Uint8List bytes) {
  final im = img.decodeImage(bytes);
  if (im == null) throw const FormatException('unsupported image');
  return _upright(im);
}

/// EXIF orientation applied (bakeOrientation copies the whole image even when there is nothing to turn).
img.Image _upright(img.Image im) => (im.exif.imageIfd.orientation ?? 1) == 1 ? im : img.bakeOrientation(im);

/// What [preparePhoto] found for a captured or imported photo.
class PreparedPhoto {
  const PreparedPhoto(this.workJpeg, this.detection, {this.hint, this.raw, this.log = ''});
  final Uint8List workJpeg; // upright copy (long edge ≤ workEdge, no EXIF): the crop screen and previews use it
  final Detection? detection; // final page corners, normalised to the upright image (so valid for the original too)
  final Quad? hint; // live-camera outline mapped onto this photo
  final Quad? raw; // detector output before edge refinement
  final String log; // sizes and corners, printed in debug builds
}

/// One pipeline for camera and gallery photos: decode, apply EXIF orientation, make an upright working copy,
/// find the page on a small copy (preferring candidates near [hint], the outline the user saw in the live
/// camera, whose frame had aspect [hintAspect]), then snap the corners onto the page edges in the working copy.
Future<PreparedPhoto> preparePhoto(Uint8List bytes, {DetectOptions options = DetectOptions.document, Quad? hint, double? hintAspect, int workEdge = 2000}) =>
    Isolate.run(() => _prepare(bytes, options, hint, hintAspect, workEdge, encode: true));

/// Page corners on a photo (the crop screen's "Detect edges"): the same detection and refinement as [preparePhoto].
Future<Detection?> detectOnStill(Uint8List bytes, {DetectOptions options = DetectOptions.document}) => Isolate.run(() => _prepare(bytes, options, null, null, 2000, encode: false).detection);

Uint8List _luma(img.Image im) {
  if (im.numChannels < 3 || im.hasPalette || im.format != img.Format.uint8) return Uint8List.fromList([for (final p in im) p.luminance.toInt()]);
  final rgb = im.getBytes(order: img.ChannelOrder.rgb);
  final gray = Uint8List(im.width * im.height);
  for (var p = 0; p < gray.length; p++) {
    gray[p] = (rgb[p * 3] * 299 + rgb[p * 3 + 1] * 587 + rgb[p * 3 + 2] * 114) ~/ 1000;
  }
  return gray;
}

PreparedPhoto _prepare(Uint8List bytes, DetectOptions options, Quad? hint, double? hintAspect, int workEdge, {required bool encode}) {
  final raw = img.decodeImage(bytes);
  if (raw == null) throw const FormatException('unsupported image');
  final exif = raw.exif.imageIfd.orientation ?? 1;
  final upright = _upright(raw);
  final long = math.max(upright.width, upright.height);
  final work = long <= workEdge
      ? upright
      : upright.width >= upright.height
      ? img.copyResize(upright, width: workEdge, interpolation: img.Interpolation.average)
      : img.copyResize(upright, height: workEdge, interpolation: img.Interpolation.average);
  work.exif = img.ExifData(); // orientation is baked in; location and camera metadata stay out of the copy
  final aspect = work.width / work.height;
  final mapped = hint == null ? null : mapBetweenStreams(Quad.ordered(hint.points), hintAspect ?? aspect, aspect);
  // Detection on a small copy (the detector is tuned for a few hundred pixels), refinement at working size.
  final small = work.width >= work.height ? img.copyResize(work, width: 560, interpolation: img.Interpolation.average) : img.copyResize(work, height: 560, interpolation: img.Interpolation.average);
  final found = detectDocument(_luma(small), small.width, small.height, options: options, hint: mapped);
  final outline = found == null ? null : refineOutline(_luma(work), work.width, work.height, Quad.ordered(found.quad.points));
  final refined = outline == null ? null : Detection(outline.quad, found!.confidence, outline.bend);
  String px(Quad? q) => q == null ? '-' : q.points.map((p) => '(${(p.x * (upright.width - 1)).round()},${(p.y * (upright.height - 1)).round()})').join(' ');
  final log =
      'photo ${raw.width}×${raw.height} exif $exif → upright ${upright.width}×${upright.height}, work ${work.width}×${work.height}\n'
      'live ${hint ?? '-'} (frame aspect ${hintAspect?.toStringAsFixed(3) ?? '-'}) → photo $mapped\n'
      'detected ${found?.quad ?? '-'} score ${found?.confidence.toStringAsFixed(2) ?? '-'}\n'
      'refined ${refined?.quad ?? '-'} = full-res px ${px(refined?.quad)}, sides bend ${refined?.bend == null ? 'no' : 'max ${(refined!.bend!.map((v) => v.abs()).reduce(math.max) * 100).toStringAsFixed(1)} %'}';
  return PreparedPhoto(encode ? img.encodeJpg(work, quality: 90) : Uint8List(0), refined, hint: mapped, raw: found?.quad, log: log);
}

/// Where the gutter of a book spread is, 0..1 across the outline: the darkest vertical band (the shadow where the
/// pages meet) between 35 % and 65 % of the width, or the middle when there's no clear shadow.
Future<double> findGutter(Uint8List photo, Quad quad, List<double>? bend) => Isolate.run(() {
  final flat = _warp(decodeUpright(photo), quad, bend, 700);
  final w = flat.width, h = flat.height;
  final l = _luma(flat);
  final cols = List<double>.filled(w, 0);
  for (var x = 0; x < w; x++) {
    var s = 0;
    for (var y = h ~/ 10; y < h * 9 ~/ 10; y++) {
      s += l[y * w + x];
    }
    cols[x] = s / (h * .8);
  }
  final smooth = [for (var x = 0; x < w; x++) cols.sublist(math.max(0, x - 3), math.min(w, x + 4)).reduce((a, b) => a + b) / (math.min(w, x + 4) - math.max(0, x - 3))];
  final lo = (w * .35).round(), hi = (w * .65).round();
  var best = lo;
  for (var x = lo; x < hi; x++) {
    if (smooth[x] < smooth[best]) best = x;
  }
  final around = [...smooth.sublist(lo, hi)]..sort();
  return around[around.length ~/ 2] - smooth[best] >= 12 ? best / (w - 1) : .5;
});

/// Full pipeline: four-point perspective warp → rotate → cleanup → filter → adjustments → JPEG.
Future<({Uint8List jpeg, int width, int height})> processScan(Uint8List original, ScanEdit e, {int maxLongEdge = 2339, int quality = 85}) =>
    Isolate.run(() => _process(original, e, maxLongEdge, quality));

/// Debug builds only: one page's stages as JPEGs in [dir] (01 original … 05 enhanced), to see exactly where a
/// scan goes wrong. Quads on 03: yellow = live outline, red = detector, green = corners used.
Future<void> writeScanDebugImages(String dir, Uint8List original, Uint8List work, ScanEdit edit, {Quad? hint, Quad? raw}) => Isolate.run(() {
  Directory(dir).createSync(recursive: true);
  File('$dir/01_original.jpg').writeAsBytesSync(original);
  File('$dir/02_upright.jpg').writeAsBytesSync(work);
  final im = img.decodeJpg(work)!;
  void draw(Quad? q, img.Color c) {
    if (q == null) return;
    final p = [for (final n in q.points) (x: (n.x * (im.width - 1)).round(), y: (n.y * (im.height - 1)).round())];
    for (var k = 0; k < 4; k++) {
      img.drawLine(im, x1: p[k].x, y1: p[k].y, x2: p[(k + 1) % 4].x, y2: p[(k + 1) % 4].y, color: c, thickness: 4);
    }
  }

  draw(hint, img.ColorRgb8(255, 210, 0));
  draw(raw, img.ColorRgb8(230, 30, 30));
  final hm = Homography.of(edit.quad);
  for (var k = 0; k < 4 * 32; k++) {
    // the outline that is used, curved sides included
    NPoint along(int i) {
      final side = i ~/ 32, t = (i % 32) / 32;
      final (u, v) = switch (side) {
        0 => (t, 0.0),
        1 => (1.0, t),
        2 => (1 - t, 1.0),
        _ => (0.0, 1 - t),
      };
      final c = coons(edit.bend, u, v);
      return hm.map(c.x, c.y);
    }

    final a = along(k), b = along((k + 1) % (4 * 32));
    img.drawLine(
      im,
      x1: (a.x * (im.width - 1)).round(),
      y1: (a.y * (im.height - 1)).round(),
      x2: (b.x * (im.width - 1)).round(),
      y2: (b.y * (im.height - 1)).round(),
      color: img.ColorRgb8(40, 220, 90),
      thickness: 4,
    );
  }
  File('$dir/03_detected_quad.jpg').writeAsBytesSync(img.encodeJpg(im, quality: 85));
  File('$dir/04_warped.jpg').writeAsBytesSync(_process(work, edit.copyWith(filter: ScanFilter.original, cleanup: false), 2339, 90).jpeg);
  File('$dir/05_enhanced.jpg').writeAsBytesSync(_process(work, edit, 2339, 90).jpeg);
});

({Uint8List jpeg, int width, int height}) _process(Uint8List original, ScanEdit e, int maxLongEdge, int quality) {
  var im = decodeUpright(original);
  // 8-bit RGB from here on (gallery PNGs can be RGBA, 16-bit or palette).
  if (im.numChannels == 4 || im.hasPalette || im.format != img.Format.uint8) im = im.convert(format: img.Format.uint8, numChannels: 3);
  im = _warp(im, e.quad, e.bend, maxLongEdge);
  if (e.turns % 4 != 0) im = img.copyRotate(im, angle: 90 * (e.turns % 4));
  if (e.cleanup || e.filter == ScanFilter.bw || e.filter == ScanFilter.document || e.filter == ScanFilter.enhanced) _normalizeBackground(im);
  switch (e.filter) {
    case ScanFilter.original:
      break;
    case ScanFilter.enhanced:
      _autoLevels(im);
    case ScanFilter.document:
      _inkCurve(im, saturation: 1.3);
    case ScanFilter.color:
      _autoLevels(im);
      img.adjustColor(im, saturation: 1.35, contrast: 1.08);
    case ScanFilter.grayscale:
      im = img.grayscale(im);
      _autoLevels(im);
    case ScanFilter.bw:
      im = img.grayscale(im);
      _adaptiveThreshold(im);
  }
  if (e.brightness != 0 || e.contrast != 1) img.adjustColor(im, brightness: 1 + e.brightness, contrast: e.contrast);
  if (e.sharpen || e.filter == ScanFilter.enhanced || e.filter == ScanFilter.document) _sharpen(im);
  return (jpeg: img.encodeJpg(im, quality: quality), width: im.width, height: im.height);
}

/// Four-point perspective transform (homography), following curved sides when the page isn't flat ([coons]): the
/// outline becomes the whole output image, so nothing outside the page is kept. Output proportions are the page's
/// real ones ([pageAspect], snapped to A4 / Letter / Legal / ID-1 when within 3.5 %; the longest top/bottom side ×
/// longest left/right side when no estimate), at the resolution of the longest side, capped at [maxLongEdge].
/// A small inset (0.2 % of the short side, 2–6 px) drops the seam where paper meets background, [_trimEdges]
/// removes any strip of background that is left, and [whitenEdgeGaps] paints thin leftovers at the border white.
img.Image _warp(img.Image im, Quad q, List<double>? bend, int maxLongEdge) {
  var out = im;
  if (q.maxCornerDistance(Quad.full) >= .002 || bend != null) {
    final sw = im.width, sh = im.height, ch = im.numChannels.clamp(1, 3);
    final c = [for (final n in q.points) (x: n.x * (sw - 1), y: n.y * (sh - 1))];
    double d(int i, int j) => math.sqrt(math.pow(c[i].x - c[j].x, 2) + math.pow(c[i].y - c[j].y, 2));
    final sidesW = math.max(d(0, 1), d(3, 2)), sidesH = math.max(d(0, 3), d(1, 2));
    // Tilt shortens the sides leaning away from the camera (a 40° tilt made A4 come out almost square).
    final byPerspective = pageAspect(q, sw, sh);
    var ratio = byPerspective == null ? sidesW / sidesH : byPerspective.clamp(sidesW / sidesH / 1.8, sidesW / sidesH * 1.8);
    for (final paper in const [210 / 297, 8.5 / 11, 8.5 / 14, 53.98 / 85.6]) {
      for (final r in [paper, 1 / paper]) {
        if ((ratio / r - 1).abs() < .035) ratio = r; // a sheet of paper or a card: its exact proportions
      }
    }
    final ow = math.max(sidesW, sidesH * ratio), oh = ow / ratio;
    final s = math.min(1.0, maxLongEdge / math.max(ow, oh));
    final w = math.max(16, (ow * s).round()), h = math.max(16, (oh * s).round());
    final t = (math.min(w, h) * .002).round().clamp(2, 6);
    final hm = Homography.of(q);
    final order = ch == 1 ? img.ChannelOrder.red : img.ChannelOrder.rgb;
    final src = im.getBytes(order: order);
    final dst = Uint8List(w * h * ch);
    var o = 0;
    for (var y = 0; y < h; y++) {
      final r = (y + t) / (h - 1 + 2 * t);
      for (var x = 0; x < w; x++) {
        final u = coons(bend, (x + t) / (w - 1 + 2 * t), r);
        final z = hm.g * u.x + hm.h * u.y + 1;
        final rx = (hm.a * u.x + hm.b * u.y + hm.c) / z * (sw - 1), ry = (hm.d * u.x + hm.e * u.y + hm.f) / z * (sh - 1);
        if (rx < -.5 || ry < -.5 || rx > sw - .5 || ry > sh - .5) {
          // The outline reaches past the photo: nothing was photographed there, so it's blank paper, not a smear
          // of the photo's edge.
          for (var k = 0; k < ch; k++) {
            dst[o++] = 255;
          }
          continue;
        }
        final px = rx.clamp(0.0, sw - 1.0), py = ry.clamp(0.0, sh - 1.0);
        final ix = math.min(px.floor(), sw - 2), iy = math.min(py.floor(), sh - 2);
        final fx = px - ix, fy = py - iy;
        final i00 = (iy * sw + ix) * ch, i10 = i00 + ch, i01 = i00 + sw * ch, i11 = i01 + ch;
        for (var k = 0; k < ch; k++) {
          final top = src[i00 + k] + (src[i10 + k] - src[i00 + k]) * fx;
          final bottom = src[i01 + k] + (src[i11 + k] - src[i01 + k]) * fx;
          dst[o++] = (top + (bottom - top) * fy).round();
        }
      }
    }
    return whitenEdgeGaps(_trimEdges(img.Image.fromBytes(width: w, height: h, bytes: dst.buffer, numChannels: ch, order: order)));
  }
  final long = math.max(out.width, out.height);
  if (long > maxLongEdge) {
    out = out.width >= out.height
        ? img.copyResize(out, width: maxLongEdge, interpolation: img.Interpolation.average)
        : img.copyResize(out, height: maxLongEdge, interpolation: img.Interpolation.average);
  }
  return out;
}

/// Last safeguard after the warp: removes up to 1.5 % per side of rows/columns that are clearly not paper (over a
/// third of their pixels far darker than the page's paper level). Geometry does the real work; this only catches
/// a thin strip of desk the edge fit missed.
img.Image _trimEdges(img.Image im) {
  final w = im.width, h = im.height;
  final l = _luma(im);
  final centre = <int>[
    for (var y = h ~/ 5; y < h * 4 ~/ 5; y += 4)
      for (var x = w ~/ 5; x < w * 4 ~/ 5; x += 4) l[y * w + x],
  ]..sort();
  if (centre.isEmpty) return im;
  final dark = centre[(centre.length * .9).floor()] * .62; // well below the paper level
  bool background(int x0, int y0, int dx, int dy, int n) {
    var count = 0;
    for (var i = 0; i < n; i++) {
      if (l[(y0 + dy * i) * w + x0 + dx * i] < dark) count++;
    }
    return count > n / 3;
  }

  final maxX = (w * .015).floor(), maxY = (h * .015).floor();
  var top = 0, bottom = 0, left = 0, right = 0;
  while (top < maxY && background(0, top, 1, 0, w)) {
    top++;
  }
  while (bottom < maxY && background(0, h - 1 - bottom, 1, 0, w)) {
    bottom++;
  }
  while (left < maxX && background(left, 0, 0, 1, h)) {
    left++;
  }
  while (right < maxX && background(w - 1 - right, 0, 0, 1, h)) {
    right++;
  }
  if (top + bottom + left + right == 0) return im;
  return img.copyCrop(im, x: left, y: top, width: w - left - right, height: h - top - bottom);
}

/// Last cleanup at the page border: desk that still touches the edge after the warp and [_trimEdges] (a small
/// wedge at a corner, a partial strip the outline missed by a few pixels) is painted white. Only pixels far darker
/// than the paper, connected to the border and within a narrow band (2.5 % of the short side) qualify, and nothing
/// is painted when that would cover more than 1.5 % of the page: then the corners are clearly wrong, and a big
/// white patch would only hide it (the user fixes the corners instead).
img.Image whitenEdgeGaps(img.Image im) {
  final w = im.width, h = im.height;
  if (w < 16 || h < 16) return im;
  final l = _luma(im);
  final centre = <int>[
    for (var y = h ~/ 5; y < h * 4 ~/ 5; y += 4)
      for (var x = w ~/ 5; x < w * 4 ~/ 5; x += 4) l[y * w + x],
  ]..sort();
  final paper = centre[(centre.length * .9).floor()];
  if (paper < 120) return im; // a dark page (or a photo of one): nothing to call "desk"
  final dark = paper * .7;
  final band = math.max(3, (math.min(w, h) * .025).round());
  final mark = Uint8List(w * h);
  final queue = <int>[];
  void seed(int x, int y) {
    final i = y * w + x;
    if (mark[i] == 0 && l[i] < dark) {
      mark[i] = 1;
      queue.add(i);
    }
  }

  for (var x = 0; x < w; x++) {
    seed(x, 0);
    seed(x, h - 1);
  }
  for (var y = 1; y < h - 1; y++) {
    seed(0, y);
    seed(w - 1, y);
  }
  for (var head = 0; head < queue.length; head++) {
    if (queue.length > w * h * .015) return im; // too much: wrong corners, don't hide them
    final i = queue[head], x = i % w, y = i ~/ w;
    for (final (nx, ny) in [(x - 1, y), (x + 1, y), (x, y - 1), (x, y + 1)]) {
      if (nx < 0 || ny < 0 || nx >= w || ny >= h) continue;
      if (math.min(math.min(nx, ny), math.min(w - 1 - nx, h - 1 - ny)) >= band) continue;
      seed(nx, ny);
    }
  }
  if (queue.isEmpty) return im;
  final ch = im.numChannels.clamp(1, 3);
  final order = ch == 1 ? img.ChannelOrder.red : img.ChannelOrder.rgb;
  final bytes = im.getBytes(order: order);
  for (final i in queue) {
    for (var c = 0; c < ch; c++) {
      bytes[i * ch + c] = 255;
    }
  }
  _writeBack(im, bytes, ch);
  return im;
}

/// Width / height of the real page from its perspective outline in a [w]×[h] photo (Zhang & He 2007,
/// "Whiteboard scanning and image enhancement"). The focal length comes from the two vanishing points when both
/// exist; with only one (a page tilted straight away from the camera) a typical phone lens is assumed, 0.75 × the
/// long edge (≈26 mm equivalent). The principal point is taken at the image centre. Null when not computable.
double? pageAspect(Quad q, int w, int h) {
  List<double> m(NPoint p) => [p.x * (w - 1), p.y * (h - 1), 1];
  List<double> cross(List<double> a, List<double> b) => [a[1] * b[2] - a[2] * b[1], a[2] * b[0] - a[0] * b[2], a[0] * b[1] - a[1] * b[0]];
  double dot(List<double> a, List<double> b) => a[0] * b[0] + a[1] * b[1] + a[2] * b[2];
  final m1 = m(q.tl), m2 = m(q.tr), m3 = m(q.bl), m4 = m(q.br);
  final k2 = dot(cross(m1, m4), m3) / dot(cross(m2, m4), m3);
  final k3 = dot(cross(m1, m4), m2) / dot(cross(m3, m4), m2);
  final n2 = [for (var i = 0; i < 3; i++) k2 * m2[i] - m1[i]]; // along the top side (width)
  final n3 = [for (var i = 0; i < 3; i++) k3 * m3[i] - m1[i]]; // along the left side (height)
  final u0 = (w - 1) / 2, v0 = (h - 1) / 2, long = math.max(w, h).toDouble();
  var f = .75 * long;
  final den = n2[2] * n3[2];
  if (den.abs() > 1e-9) {
    final f2 = -((n2[0] * n3[0] - (n2[0] * n3[2] + n2[2] * n3[0]) * u0 + n2[2] * n3[2] * u0 * u0) + (n2[1] * n3[1] - (n2[1] * n3[2] + n2[2] * n3[1]) * v0 + n2[2] * n3[2] * v0 * v0)) / den;
    if (f2 > 0 && math.sqrt(f2) > .3 * long && math.sqrt(f2) < 3 * long) f = math.sqrt(f2);
  }
  double len2(List<double> n) {
    final x = (n[0] - u0 * n[2]) / f, y = (n[1] - v0 * n[2]) / f;
    return x * x + y * y + n[2] * n[2];
  }

  final r = math.sqrt(len2(n2) / len2(n3));
  return r.isFinite && r > 0 ? r : null;
}

/// Per-channel 1%–99% stretch (removes grey cast, lifts faded ink).
void _autoLevels(img.Image im) {
  final n = im.width * im.height;
  final ch = im.numChannels.clamp(1, 3);
  final bytes = im.getBytes(order: ch == 1 ? img.ChannelOrder.red : img.ChannelOrder.rgb);
  for (var c = 0; c < ch; c++) {
    final hist = List<int>.filled(256, 0);
    for (var i = c; i < bytes.length; i += ch) {
      hist[bytes[i]]++;
    }
    int lo = 0, hi = 255, acc = 0;
    for (var v = 0; v < 256; v++) {
      acc += hist[v];
      if (acc > n * .01) {
        lo = v;
        break;
      }
    }
    acc = 0;
    for (var v = 255; v >= 0; v--) {
      acc += hist[v];
      if (acc > n * .01) {
        hi = v;
        break;
      }
    }
    if (hi - lo < 16) continue;
    final lut = Uint8List(256);
    for (var v = 0; v < 256; v++) {
      lut[v] = (((v - lo) * 255) / (hi - lo)).round().clamp(0, 255);
    }
    for (var i = c; i < bytes.length; i += ch) {
      bytes[i] = lut[bytes[i]];
    }
  }
  _writeBack(im, bytes, ch);
}

/// Divides by a heavily blurred estimate of the paper under each pixel: flattens shadows, gradients and paper
/// texture, and removes colour casts (warm lamps, blue daylight), so paper comes out white.
/// - Brightness: areas whose "background" is far darker than the paper (photos, dark boxes, big signatures)
///   fade from local to global correction, so they keep their tones.
/// - Colour: light tints paper only slightly and smoothly, while coloured content (a logo, a banner, a photo,
///   a big highlight) differs strongly from the paper colour. So the local colour correction applies only where
///   the background is within ~6 % of the paper's colour and fades out by 14 %; elsewhere only the page-wide
///   white balance applies, and colours are kept.
/// The gain is computed on a 1/16 copy and interpolated per pixel (it varies slowly by construction).
void _normalizeBackground(img.Image im) {
  final small = img.copyResize(im, width: math.max(8, im.width ~/ 16), interpolation: img.Interpolation.average);
  // "Closing" towards the paper colour: a max filter then blur keeps ink out of the background estimate.
  final bg = img.gaussianBlur(_maxFilter(small, 2), radius: 3);
  final ch = im.numChannels.clamp(1, 3);
  final order = ch == 1 ? img.ChannelOrder.red : img.ChannelOrder.rgb;
  final sb = bg.getBytes(order: order);
  final bw = bg.width, bh = bg.height, n = bw * bh;
  final lum = Uint8List(n);
  for (var p = 0; p < n; p++) {
    lum[p] = ch == 1 ? sb[p] : (sb[p * 3] * 299 + sb[p * 3 + 1] * 587 + sb[p * 3 + 2] * 114) ~/ 1000;
  }
  final paperLum = math.max(_percentile(lum, .9), 48);
  final paper = [
    for (var c = 0; c < ch; c++) math.max(_percentile(Uint8List.fromList([for (var p = c; p < sb.length; p += ch) sb[p]]), .9), 24),
  ];
  final gain = Float32List(n * ch);
  for (var p = 0; p < n; p++) {
    // weight 1 = paper-like background (full local correction), 0 = content-dark (global only)
    final bl = math.max(lum[p], 16);
    final wLocal = ((bl - .45 * paperLum) / (.2 * paperLum)).clamp(0.0, 1.0);
    final lumGain = wLocal * 245 / bl + (1 - wLocal) * 245 / paperLum;
    // How far the local background's colour is from the paper's (0 = same tint).
    var dev = 0.0;
    for (var c = 0; c < ch; c++) {
      dev = math.max(dev, ((math.max(sb[p * ch + c], 16) / bl) / (paper[c] / paperLum) - 1).abs());
    }
    final wChroma = ch == 1 ? 0.0 : wLocal * ((.14 - dev) / .08).clamp(0.0, 1.0);
    for (var c = 0; c < ch; c++) {
      final local = bl / math.max(sb[p * ch + c], 16), global = paperLum / paper[c];
      gain[p * ch + c] = lumGain * (wChroma * local + (1 - wChroma) * global);
    }
  }
  final w = im.width, h = im.height;
  final bytes = im.getBytes(order: order);
  final x0s = Int32List(w), x1s = Int32List(w), txs = Float32List(w);
  for (var x = 0; x < w; x++) {
    final fx = ((x + .5) * bw / w - .5).clamp(0.0, bw - 1.0);
    x0s[x] = fx.floor();
    x1s[x] = math.min(x0s[x] + 1, bw - 1);
    txs[x] = fx - x0s[x];
  }
  for (var y = 0; y < h; y++) {
    final fy = ((y + .5) * bh / h - .5).clamp(0.0, bh - 1.0);
    final y0 = fy.floor(), y1 = math.min(y0 + 1, bh - 1), ty = fy - y0;
    for (var x = 0; x < w; x++) {
      final a = (y0 * bw + x0s[x]) * ch, b = (y0 * bw + x1s[x]) * ch, c2 = (y1 * bw + x0s[x]) * ch, d = (y1 * bw + x1s[x]) * ch, tx = txs[x];
      final i = (y * w + x) * ch;
      for (var c = 0; c < ch; c++) {
        final top = gain[a + c] + (gain[b + c] - gain[a + c]) * tx, bottom = gain[c2 + c] + (gain[d + c] - gain[c2 + c]) * tx;
        bytes[i + c] = (bytes[i + c] * (top + (bottom - top) * ty)).round().clamp(0, 255);
      }
    }
  }
  _writeBack(im, bytes, ch);
}

/// "Magic colour" tone curve, after background normalisation (paper ≈ 245): paper (≥ 236) → pure white; below that
/// a gamma of 1.6 makes ink darker and never lighter, so faint pencil and light-grey text survive. Then colours
/// are pushed away from grey by [saturation] (highlighter, stamps and logos stay vivid).
void _inkCurve(img.Image im, {double saturation = 1}) {
  final lut = Uint8List(256);
  for (var v = 0; v < 256; v++) {
    lut[v] = (math.pow((v / 236).clamp(0.0, 1.0), 1.6) * 255).round().clamp(0, 255);
  }
  final ch = im.numChannels.clamp(1, 3);
  final bytes = im.getBytes(order: ch == 1 ? img.ChannelOrder.red : img.ChannelOrder.rgb);
  for (var i = 0; i < bytes.length; i++) {
    bytes[i] = lut[bytes[i]];
  }
  if (ch == 3 && saturation != 1) {
    for (var i = 0; i < bytes.length; i += 3) {
      final r = bytes[i], g = bytes[i + 1], b = bytes[i + 2];
      final l = (r * 299 + g * 587 + b * 114) / 1000;
      bytes[i] = (l + (r - l) * saturation).round().clamp(0, 255);
      bytes[i + 1] = (l + (g - l) * saturation).round().clamp(0, 255);
      bytes[i + 2] = (l + (b - l) * saturation).round().clamp(0, 255);
    }
  }
  _writeBack(im, bytes, ch);
}

/// Light sharpening: centre × 3 − half of each 4-neighbour (the same kernel img.convolution applied, on bytes).
void _sharpen(img.Image im) {
  final w = im.width, h = im.height, ch = im.numChannels.clamp(1, 3);
  final bytes = im.getBytes(order: ch == 1 ? img.ChannelOrder.red : img.ChannelOrder.rgb);
  final src = Uint8List.fromList(bytes);
  final row = w * ch;
  for (var y = 1; y < h - 1; y++) {
    for (var i = y * row + ch; i < (y + 1) * row - ch; i++) {
      bytes[i] = ((6 * src[i] - src[i - ch] - src[i + ch] - src[i - row] - src[i + row]) >> 1).clamp(0, 255);
    }
  }
  _writeBack(im, bytes, ch);
}

int _percentile(Uint8List v, double q) {
  final hist = List<int>.filled(256, 0);
  for (final x in v) {
    hist[x]++;
  }
  final target = (v.length * q).round();
  var acc = 0;
  for (var i = 0; i < 256; i++) {
    acc += hist[i];
    if (acc >= target) return i;
  }
  return 255;
}

/// Per-channel maximum over a (2r+1)² window (separable).
img.Image _maxFilter(img.Image g, int r) {
  final w = g.width, h = g.height, ch = g.numChannels.clamp(1, 3);
  final order = ch == 1 ? img.ChannelOrder.red : img.ChannelOrder.rgb;
  final src = g.getBytes(order: order);
  final tmp = Uint8List(src.length), out = Uint8List(src.length);
  for (final (from, to, horizontal) in [(src, tmp, true), (tmp, out, false)]) {
    for (var y = 0; y < h; y++) {
      for (var x = 0; x < w; x++) {
        for (var c = 0; c < ch; c++) {
          var m = 0;
          for (var d = -r; d <= r; d++) {
            final i = horizontal ? y * w + (x + d).clamp(0, w - 1) : (y + d).clamp(0, h - 1) * w + x;
            if (from[i * ch + c] > m) m = from[i * ch + c];
          }
          to[(y * w + x) * ch + c] = m;
        }
      }
    }
  }
  return img.Image.fromBytes(width: w, height: h, bytes: out.buffer, numChannels: ch, order: order);
}

/// Mean-based adaptive threshold via an integral image (window ≈ 1/24 of the width).
void _adaptiveThreshold(img.Image gray) {
  final w = gray.width, h = gray.height;
  final src = gray.getBytes(order: img.ChannelOrder.red);
  final integral = Uint32List((w + 1) * (h + 1));
  for (var y = 0; y < h; y++) {
    var row = 0;
    for (var x = 0; x < w; x++) {
      row += src[y * w + x];
      integral[(y + 1) * (w + 1) + x + 1] = integral[y * (w + 1) + x + 1] + row;
    }
  }
  final r = math.max(4, w ~/ 48);
  final out = Uint8List(w * h);
  for (var y = 0; y < h; y++) {
    final y0 = math.max(0, y - r), y1 = math.min(h - 1, y + r);
    for (var x = 0; x < w; x++) {
      final x0 = math.max(0, x - r), x1 = math.min(w - 1, x + r);
      final count = (x1 - x0 + 1) * (y1 - y0 + 1);
      final sum = integral[(y1 + 1) * (w + 1) + x1 + 1] - integral[y0 * (w + 1) + x1 + 1] - integral[(y1 + 1) * (w + 1) + x0] + integral[y0 * (w + 1) + x0];
      out[y * w + x] = src[y * w + x] * count < sum * .88 ? 0 : 255;
    }
  }
  _writeBack(gray, out, 1);
}

void _writeBack(img.Image im, Uint8List bytes, int ch) {
  // getBytes() hands out the image's own buffer when the channel layout already matches: nothing to copy back.
  if (ch == im.numChannels && bytes.buffer == im.buffer) return;
  var i = 0;
  for (final p in im) {
    if (ch == 1) {
      final v = bytes[i++];
      p
        ..r = v
        ..g = v
        ..b = v;
    } else {
      p
        ..r = bytes[i++]
        ..g = bytes[i++]
        ..b = bytes[i++];
    }
  }
}

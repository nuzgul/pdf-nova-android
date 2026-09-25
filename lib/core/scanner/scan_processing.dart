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
  const ScanEdit({this.quad = Quad.full, this.turns = 0, this.filter = ScanFilter.enhanced, this.brightness = 0, this.contrast = 1, this.sharpen = false, this.cleanup = false});
  final Quad quad;
  final int turns; // clockwise quarter turns
  final ScanFilter filter;
  final double brightness; // -0.5..0.5
  final double contrast; // 0.5..2
  final bool sharpen;
  final bool cleanup; // shadow / uneven-light / background noise removal

  ScanEdit copyWith({Quad? quad, int? turns, ScanFilter? filter, double? brightness, double? contrast, bool? sharpen, bool? cleanup}) => ScanEdit(
    quad: quad ?? this.quad,
    turns: turns ?? this.turns,
    filter: filter ?? this.filter,
    brightness: brightness ?? this.brightness,
    contrast: contrast ?? this.contrast,
    sharpen: sharpen ?? this.sharpen,
    cleanup: cleanup ?? this.cleanup,
  );

  String get cacheKey => '${quad.toList().map((v) => v.toStringAsFixed(3)).join(',')}|$turns|${filter.name}|${brightness.toStringAsFixed(2)}|${contrast.toStringAsFixed(2)}|$sharpen|$cleanup';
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
  final refined = found == null ? null : Detection(Quad.ordered(refineQuad(_luma(work), work.width, work.height, found.quad).points), found.confidence);
  String px(Quad? q) => q == null ? '-' : q.points.map((p) => '(${(p.x * (upright.width - 1)).round()},${(p.y * (upright.height - 1)).round()})').join(' ');
  final log =
      'photo ${raw.width}×${raw.height} exif $exif → upright ${upright.width}×${upright.height}, work ${work.width}×${work.height}\n'
      'live ${hint ?? '-'} (frame aspect ${hintAspect?.toStringAsFixed(3) ?? '-'}) → photo $mapped\n'
      'detected ${found?.quad ?? '-'} score ${found?.confidence.toStringAsFixed(2) ?? '-'}\n'
      'refined ${refined?.quad ?? '-'} = full-res px ${px(refined?.quad)}';
  return PreparedPhoto(encode ? img.encodeJpg(work, quality: 90) : Uint8List(0), refined, hint: mapped, raw: found?.quad, log: log);
}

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
  draw(edit.quad, img.ColorRgb8(40, 220, 90));
  File('$dir/03_detected_quad.jpg').writeAsBytesSync(img.encodeJpg(im, quality: 85));
  File('$dir/04_warped.jpg').writeAsBytesSync(_process(work, edit.copyWith(filter: ScanFilter.original, cleanup: false), 2339, 90).jpeg);
  File('$dir/05_enhanced.jpg').writeAsBytesSync(_process(work, edit, 2339, 90).jpeg);
});

({Uint8List jpeg, int width, int height}) _process(Uint8List original, ScanEdit e, int maxLongEdge, int quality) {
  var im = decodeUpright(original);
  // 8-bit RGB from here on (gallery PNGs can be RGBA, 16-bit or palette).
  if (im.numChannels == 4 || im.hasPalette || im.format != img.Format.uint8) im = im.convert(format: img.Format.uint8, numChannels: 3);
  im = _warp(im, e.quad, maxLongEdge);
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

/// Four-point perspective transform (homography): the quad becomes the whole output image, so nothing outside
/// the page is kept. Output proportions are the page's real ones ([pageAspect]; the longest top/bottom side ×
/// longest left/right side when that estimate isn't usable), at the resolution of the longest side, capped at
/// [maxLongEdge]. A small inset (0.2 % of the short side, 2–6 px) drops the seam where paper meets background.
img.Image _warp(img.Image im, Quad q, int maxLongEdge) {
  var out = im;
  if (q.maxCornerDistance(Quad.full) >= .002) {
    final sw = im.width, sh = im.height, ch = im.numChannels.clamp(1, 3);
    final c = [for (final n in q.points) (x: n.x * (sw - 1), y: n.y * (sh - 1))];
    double d(int i, int j) => math.sqrt(math.pow(c[i].x - c[j].x, 2) + math.pow(c[i].y - c[j].y, 2));
    final sidesW = math.max(d(0, 1), d(3, 2)), sidesH = math.max(d(0, 3), d(1, 2));
    // Tilt shortens the sides leaning away from the camera (a 40° tilt made A4 come out almost square).
    final byPerspective = pageAspect(q, sw, sh);
    final ratio = byPerspective == null ? sidesW / sidesH : byPerspective.clamp(sidesW / sidesH / 1.8, sidesW / sidesH * 1.8);
    final ow = math.max(sidesW, sidesH * ratio), oh = ow / ratio;
    final s = math.min(1.0, maxLongEdge / math.max(ow, oh));
    final w = math.max(16, (ow * s).round()), h = math.max(16, (oh * s).round());
    final t = (math.min(w, h) * .002).round().clamp(2, 6);
    // Unit square → quad projective map (Heckbert 1989): (u, v) → ((a·u + b·v + c) / z, (d·u + e·v + f) / z),
    // z = g·u + h·v + 1, with (0,0) → TL, (1,0) → TR, (1,1) → BR, (0,1) → BL.
    final (x0, y0, x1, y1, x2, y2, x3, y3) = (c[0].x, c[0].y, c[1].x, c[1].y, c[2].x, c[2].y, c[3].x, c[3].y);
    final sx = x0 - x1 + x2 - x3, sy = y0 - y1 + y2 - y3;
    double a, b, cx, dd, e, f, g = 0, hh = 0;
    if (sx.abs() < 1e-9 && sy.abs() < 1e-9) {
      (a, b, cx, dd, e, f) = (x1 - x0, x3 - x0, x0, y1 - y0, y3 - y0, y0); // parallelogram: affine
    } else {
      final dx1 = x1 - x2, dx2 = x3 - x2, dy1 = y1 - y2, dy2 = y3 - y2;
      final den = dx1 * dy2 - dx2 * dy1;
      g = (sx * dy2 - dx2 * sy) / den;
      hh = (dx1 * sy - sx * dy1) / den;
      (a, b, cx, dd, e, f) = (x1 - x0 + g * x1, x3 - x0 + hh * x3, x0, y1 - y0 + g * y1, y3 - y0 + hh * y3, y0);
    }
    final order = ch == 1 ? img.ChannelOrder.red : img.ChannelOrder.rgb;
    final src = im.getBytes(order: order);
    final dst = Uint8List(w * h * ch);
    var o = 0;
    for (var y = 0; y < h; y++) {
      final v = (y + t) / (h - 1 + 2 * t);
      for (var x = 0; x < w; x++) {
        final u = (x + t) / (w - 1 + 2 * t);
        final z = g * u + hh * v + 1;
        final px = ((a * u + b * v + cx) / z).clamp(0.0, sw - 1.0), py = ((dd * u + e * v + f) / z).clamp(0.0, sh - 1.0);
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
    return img.Image.fromBytes(width: w, height: h, bytes: dst.buffer, numChannels: ch, order: order);
  }
  final long = math.max(out.width, out.height);
  if (long > maxLongEdge) {
    out = out.width >= out.height
        ? img.copyResize(out, width: maxLongEdge, interpolation: img.Interpolation.average)
        : img.copyResize(out, height: maxLongEdge, interpolation: img.Interpolation.average);
  }
  return out;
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

/// "Magic colour" tone curve, after background normalisation (paper ≈ 245): paper → pure white, ink darker; then
/// colours pushed away from grey by [saturation] (highlighter, stamps and logos stay vivid).
void _inkCurve(img.Image im, {double saturation = 1}) {
  final lut = Uint8List(256);
  for (var v = 0; v < 256; v++) {
    lut[v] = (math.pow(((v / 255 - .06) / .8).clamp(0.0, 1.0), 1.35) * 255).round();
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

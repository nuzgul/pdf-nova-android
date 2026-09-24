import 'dart:isolate';
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:image/image.dart' as img;

import 'edge_detect.dart';

/// original: untouched colours · enhanced ("Auto"): levels + sharpen · document: white paper, shadows removed,
/// ink kept in colour · color: vivid · grayscale · bw: adaptive threshold.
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
  return img.bakeOrientation(im);
}

/// Detects the page quad on a captured still or gallery photo (runs on a ~400px copy) — the same detector the
/// live camera uses, so camera and gallery pages go through one pipeline (docs/SCANNER_ARCHITECTURE.md).
Future<Detection?> detectOnStill(Uint8List bytes, {DetectOptions options = DetectOptions.document}) => Isolate.run(() {
  final im = decodeUpright(bytes);
  final small = img.copyResize(im, width: 400, interpolation: img.Interpolation.average);
  final gray = Uint8List(small.width * small.height);
  var i = 0;
  for (final p in small) {
    gray[i++] = p.luminance.toInt();
  }
  return detectDocument(gray, small.width, small.height, options: options);
});

/// Full pipeline: rectify → rotate → cleanup → filter → adjustments → resize → JPEG.
Future<({Uint8List jpeg, int width, int height})> processScan(Uint8List original, ScanEdit e, {int maxLongEdge = 2339, int quality = 85}) {
  return Isolate.run(() {
    var im = decodeUpright(original);
    im = _rectify(im, e.quad, maxLongEdge);
    if (e.turns % 4 != 0) im = img.copyRotate(im, angle: 90 * (e.turns % 4));
    if (im.numChannels == 4) im = im.convert(numChannels: 3);
    if (e.cleanup || e.filter == ScanFilter.bw || e.filter == ScanFilter.document) _normalizeBackground(im);
    switch (e.filter) {
      case ScanFilter.original:
        break;
      case ScanFilter.enhanced:
        _autoLevels(im);
      case ScanFilter.document:
        _autoLevels(im);
        img.adjustColor(im, contrast: 1.12, saturation: 1.1);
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
    if (e.sharpen || e.filter == ScanFilter.enhanced || e.filter == ScanFilter.document) img.convolution(im, filter: const [0, -.5, 0, -.5, 3, -.5, 0, -.5, 0], div: 1);
    return (jpeg: img.encodeJpg(im, quality: quality), width: im.width, height: im.height);
  });
}

img.Image _rectify(img.Image im, Quad q, int maxLongEdge) {
  img.Point pt(NPoint n) => img.Point(n.x * (im.width - 1), n.y * (im.height - 1));
  final isFull = q.maxCornerDistance(Quad.full) < .002;
  img.Image out;
  if (isFull) {
    out = im;
  } else {
    double len(NPoint a, NPoint b) => math.sqrt(math.pow((a.x - b.x) * im.width, 2) + math.pow((a.y - b.y) * im.height, 2));
    final w = ((len(q.tl, q.tr) + len(q.bl, q.br)) / 2).round().clamp(16, 10000);
    final h = ((len(q.tl, q.bl) + len(q.tr, q.br)) / 2).round().clamp(16, 10000);
    // Scale the target first so we never rectify into a bigger buffer than we'll keep.
    final s = math.min(1.0, maxLongEdge / math.max(w, h));
    out = img.copyRectify(
      im,
      topLeft: pt(q.tl),
      topRight: pt(q.tr),
      bottomLeft: pt(q.bl),
      bottomRight: pt(q.br),
      toImage: img.Image(width: (w * s).round(), height: (h * s).round(), numChannels: im.numChannels),
      interpolation: img.Interpolation.linear,
    );
  }
  final long = math.max(out.width, out.height);
  if (long > maxLongEdge) {
    out = out.width >= out.height
        ? img.copyResize(out, width: maxLongEdge, interpolation: img.Interpolation.average)
        : img.copyResize(out, height: maxLongEdge, interpolation: img.Interpolation.average);
  }
  return out;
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

/// Divides by a heavily blurred luminance estimate: flattens shadows, gradients and paper texture.
/// Areas whose "background" is far darker than the paper (photos, dark boxes, large signatures) fade from
/// local correction to a global exposure correction, so they aren't washed out.
void _normalizeBackground(img.Image im) {
  final small = img.copyResize(im, width: math.max(8, im.width ~/ 16), interpolation: img.Interpolation.average);
  // "Closing" towards the paper colour: a max filter then blur keeps ink out of the background estimate.
  final bg = img.gaussianBlur(_maxFilter(img.grayscale(small), 2), radius: 3);
  final bgFull = img.copyResize(bg, width: im.width, height: im.height, interpolation: img.Interpolation.linear);
  final ch = im.numChannels.clamp(1, 3);
  final bytes = im.getBytes(order: ch == 1 ? img.ChannelOrder.red : img.ChannelOrder.rgb);
  final bgBytes = bgFull.getBytes(order: img.ChannelOrder.red);
  final paper = math.max(_percentile(bgBytes, .9), 48);
  for (var p = 0; p < bgBytes.length; p++) {
    final b = math.max(bgBytes[p], 24);
    // weight 1 = paper-like background (full local correction), 0 = content-dark (global only)
    final wLocal = ((b - .45 * paper) / (.2 * paper)).clamp(0.0, 1.0);
    final gain = wLocal * 245 / b + (1 - wLocal) * 245 / paper;
    for (var c = 0; c < ch; c++) {
      final i = p * ch + c;
      bytes[i] = (bytes[i] * gain).round().clamp(0, 255);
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

img.Image _maxFilter(img.Image g, int r) {
  final out = img.Image.from(g);
  for (var y = 0; y < g.height; y++) {
    for (var x = 0; x < g.width; x++) {
      var m = 0;
      for (var dy = -r; dy <= r; dy++) {
        final yy = (y + dy).clamp(0, g.height - 1);
        for (var dx = -r; dx <= r; dx++) {
          final v = g.getPixel((x + dx).clamp(0, g.width - 1), yy).r.toInt();
          if (v > m) m = v;
        }
      }
      out.setPixelRgb(x, y, m, m, m);
    }
  }
  return out;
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

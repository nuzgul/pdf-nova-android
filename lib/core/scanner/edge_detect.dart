import 'dart:math' as math;
import 'dart:typed_data';

/// Normalised (0..1) point.
class NPoint {
  const NPoint(this.x, this.y);
  final double x;
  final double y;
  NPoint operator +(NPoint o) => NPoint(x + o.x, y + o.y);
  double dist(NPoint o) => math.sqrt((x - o.x) * (x - o.x) + (y - o.y) * (y - o.y));
  @override
  String toString() => '(${x.toStringAsFixed(3)}, ${y.toStringAsFixed(3)})';
}

/// Document corners in reading order: top-left, top-right, bottom-right, bottom-left (normalised).
class Quad {
  const Quad(this.tl, this.tr, this.br, this.bl);
  final NPoint tl, tr, br, bl;

  static const full = Quad(NPoint(0, 0), NPoint(1, 0), NPoint(1, 1), NPoint(0, 1));

  List<NPoint> get points => [tl, tr, br, bl];

  double get area {
    // Shoelace formula.
    final p = points;
    var s = 0.0;
    for (var i = 0; i < 4; i++) {
      final a = p[i], b = p[(i + 1) % 4];
      s += a.x * b.y - b.x * a.y;
    }
    return s.abs() / 2;
  }

  bool get isConvex {
    final p = points;
    int? sign;
    for (var i = 0; i < 4; i++) {
      final a = p[i], b = p[(i + 1) % 4], c = p[(i + 2) % 4];
      final cross = (b.x - a.x) * (c.y - b.y) - (b.y - a.y) * (c.x - b.x);
      final s = cross.sign.toInt();
      if (s == 0) continue;
      sign ??= s;
      if (s != sign) return false;
    }
    return true;
  }

  double maxCornerDistance(Quad o) => [tl.dist(o.tl), tr.dist(o.tr), br.dist(o.br), bl.dist(o.bl)].reduce(math.max);

  Quad map(NPoint Function(NPoint) f) => Quad(f(tl), f(tr), f(br), f(bl));

  List<double> toList() => [for (final p in points) ...[p.x, p.y]];
  static Quad fromList(List<double> v) => Quad(NPoint(v[0], v[1]), NPoint(v[2], v[3]), NPoint(v[4], v[5]), NPoint(v[6], v[7]));

  @override
  String toString() => 'Quad($tl $tr $br $bl)';
}

class Detection {
  const Detection(this.quad, this.confidence);
  final Quad quad;
  final double confidence; // 0..1: how well the region fills its quadrilateral
}

/// Samples an 8-bit luminance plane (e.g. camera Y plane with row stride) down to ≈[target] px wide.
({Uint8List gray, int width, int height}) downsampleLuma(Uint8List plane, int width, int height, int rowStride, {int target = 200}) {
  final step = math.max(1, width ~/ target);
  final w = width ~/ step, h = height ~/ step;
  final out = Uint8List(w * h);
  for (var y = 0; y < h; y++) {
    final row = y * step * rowStride;
    for (var x = 0; x < w; x++) {
      out[y * w + x] = plane[row + x * step];
    }
  }
  return (gray: out, width: w, height: h);
}

Uint8List _boxBlur(Uint8List src, int w, int h) {
  final out = Uint8List(w * h);
  for (var y = 0; y < h; y++) {
    for (var x = 0; x < w; x++) {
      var s = 0, n = 0;
      for (var dy = -1; dy <= 1; dy++) {
        final yy = y + dy;
        if (yy < 0 || yy >= h) continue;
        for (var dx = -1; dx <= 1; dx++) {
          final xx = x + dx;
          if (xx < 0 || xx >= w) continue;
          s += src[yy * w + xx];
          n++;
        }
      }
      out[y * w + x] = s ~/ n;
    }
  }
  return out;
}

int otsuThreshold(Uint8List g) {
  final hist = List<int>.filled(256, 0);
  for (final v in g) {
    hist[v]++;
  }
  final total = g.length;
  var sum = 0.0;
  for (var i = 0; i < 256; i++) {
    sum += i * hist[i];
  }
  var sumB = 0.0, wB = 0, best = 0.0, threshold = 127;
  for (var t = 0; t < 256; t++) {
    wB += hist[t];
    if (wB == 0) continue;
    final wF = total - wB;
    if (wF == 0) break;
    sumB += t * hist[t];
    final mB = sumB / wB, mF = (sum - sumB) / wF;
    final between = wB * wF * (mB - mF) * (mB - mF);
    if (between > best) {
      best = between;
      threshold = t;
    }
  }
  return threshold;
}

/// Finds the most likely document quadrilateral in a small grayscale image, or null.
/// Heuristic: paper is brighter than its surroundings → largest bright connected region after Otsu,
/// corners from extreme points (min/max of x+y and x−y). Rejects regions that don't look like a sheet.
Detection? detectDocument(Uint8List gray, int w, int h) {
  if (w < 16 || h < 16) return null;
  final blurred = _boxBlur(_boxBlur(gray, w, h), w, h);
  final t = otsuThreshold(blurred);
  final mask = Uint8List(w * h);
  for (var i = 0; i < mask.length; i++) {
    mask[i] = blurred[i] > t ? 1 : 0;
  }
  // Largest 4-connected bright component (iterative flood fill).
  final label = Int32List(w * h);
  var bestLabel = 0, bestSize = 0, next = 1;
  final stack = Int32List(w * h);
  for (var start = 0; start < mask.length; start++) {
    if (mask[start] == 0 || label[start] != 0) continue;
    var sp = 0, size = 0;
    stack[sp++] = start;
    label[start] = next;
    while (sp > 0) {
      final i = stack[--sp];
      size++;
      final x = i % w, y = i ~/ w;
      if (x > 0 && mask[i - 1] == 1 && label[i - 1] == 0) {
        label[i - 1] = next;
        stack[sp++] = i - 1;
      }
      if (x < w - 1 && mask[i + 1] == 1 && label[i + 1] == 0) {
        label[i + 1] = next;
        stack[sp++] = i + 1;
      }
      if (y > 0 && mask[i - w] == 1 && label[i - w] == 0) {
        label[i - w] = next;
        stack[sp++] = i - w;
      }
      if (y < h - 1 && mask[i + w] == 1 && label[i + w] == 0) {
        label[i + w] = next;
        stack[sp++] = i + w;
      }
    }
    if (size > bestSize) {
      bestSize = size;
      bestLabel = next;
    }
    next++;
  }
  final areaFrac = bestSize / (w * h);
  if (bestLabel == 0 || areaFrac < .12 || areaFrac > .985) return null;

  var minSum = 1 << 30, maxSum = -1, minDiff = 1 << 30, maxDiff = -(1 << 30);
  int tl = 0, br = 0, tr = 0, bl = 0;
  for (var i = 0; i < label.length; i++) {
    if (label[i] != bestLabel) continue;
    final x = i % w, y = i ~/ w;
    final s = x + y, d = x - y;
    if (s < minSum) (minSum, tl) = (s, i);
    if (s > maxSum) (maxSum, br) = (s, i);
    if (d > maxDiff) (maxDiff, tr) = (d, i);
    if (d < minDiff) (minDiff, bl) = (d, i);
  }
  NPoint np(int i) => NPoint((i % w + .5) / w, (i ~/ w + .5) / h);
  final quad = Quad(np(tl), np(tr), np(br), np(bl));
  final qa = quad.area;
  if (!quad.isConvex || qa < .12) return null;
  final fill = (bestSize / (w * h)) / qa;
  if (fill < .80) return null; // blob, not a sheet
  return Detection(quad, fill.clamp(0, 1).toDouble());
}

/// Variance of the Laplacian — a standard focus measure (higher = sharper).
double sharpness(Uint8List g, int w, int h) {
  var sum = 0.0, sq = 0.0, n = 0;
  for (var y = 1; y < h - 1; y++) {
    for (var x = 1; x < w - 1; x++) {
      final i = y * w + x;
      final lap = 4 * g[i] - g[i - 1] - g[i + 1] - g[i - w] - g[i + w];
      sum += lap;
      sq += lap * lap;
      n++;
    }
  }
  if (n == 0) return 0;
  final mean = sum / n;
  return sq / n - mean * mean;
}

/// Auto-capture gate: the quad must be present, well-filled and stable across recent frames.
class StabilityTracker {
  StabilityTracker({this.frames = 5, this.tolerance = .025});
  final int frames;
  final double tolerance;
  final _recent = <Quad>[];

  /// Returns true when the last [frames] detections moved less than [tolerance].
  bool push(Quad? q) {
    if (q == null) {
      _recent.clear();
      return false;
    }
    _recent.add(q);
    if (_recent.length > frames) _recent.removeAt(0);
    if (_recent.length < frames) return false;
    final first = _recent.first;
    return _recent.every((r) => r.maxCornerDistance(first) < tolerance);
  }

  void reset() => _recent.clear();
}

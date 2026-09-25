import 'dart:math' as math;
import 'dart:typed_data';

/// Normalised (0..1) point.
class NPoint {
  const NPoint(this.x, this.y);
  final double x;
  final double y;
  NPoint operator +(NPoint o) => NPoint(x + o.x, y + o.y);
  double dist(NPoint o) => math.sqrt((x - o.x) * (x - o.x) + (y - o.y) * (y - o.y));
  NPoint lerp(NPoint o, double t) => NPoint(x + (o.x - x) * t, y + (o.y - y) * t);
  @override
  String toString() => '(${x.toStringAsFixed(3)}, ${y.toStringAsFixed(3)})';
}

/// Document corners in reading order: top-left, top-right, bottom-right, bottom-left (normalised).
class Quad {
  const Quad(this.tl, this.tr, this.br, this.bl);
  final NPoint tl, tr, br, bl;

  static const full = Quad(NPoint(0, 0), NPoint(1, 0), NPoint(1, 1), NPoint(0, 1));

  List<NPoint> get points => [tl, tr, br, bl];

  /// The same four points as top-left, top-right, bottom-right, bottom-left, whatever order they came in:
  /// clockwise by angle around the centroid, starting from the point nearest the top-left (smallest x + y).
  /// A self-crossing corner order (e.g. two dragged corners swapped) becomes a proper outline again.
  static Quad ordered(List<NPoint> pts) {
    final cx = pts.fold(0.0, (s, p) => s + p.x) / 4, cy = pts.fold(0.0, (s, p) => s + p.y) / 4;
    final s = [...pts]..sort((a, b) => math.atan2(a.y - cy, a.x - cx).compareTo(math.atan2(b.y - cy, b.x - cx)));
    var start = 0;
    for (var i = 1; i < 4; i++) {
      if (s[i].x + s[i].y < s[start].x + s[start].y) start = i;
    }
    return Quad(s[start], s[(start + 1) % 4], s[(start + 2) % 4], s[(start + 3) % 4]);
  }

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
  Quad lerp(Quad o, double t) => Quad(tl.lerp(o.tl, t), tr.lerp(o.tr, t), br.lerp(o.br, t), bl.lerp(o.bl, t));

  List<double> toList() => [
    for (final p in points) ...[p.x, p.y],
  ];
  static Quad fromList(List<double> v) => Quad(NPoint(v[0], v[1]), NPoint(v[2], v[3]), NPoint(v[4], v[5]), NPoint(v[6], v[7]));

  @override
  String toString() => 'Quad($tl $tr $br $bl)';
}

class Detection {
  const Detection(this.quad, this.confidence);
  final Quad quad;
  final double confidence; // 0..1 quad score (edge support, contrast, geometry)
}

/// What to look for. Receipts are long and narrow; cards are small in the frame.
class DetectOptions {
  const DetectOptions({this.minArea = .12, this.maxAspect = 2.4, this.minScore = .42});
  final double minArea; // fraction of the frame
  final double maxAspect; // long side / short side, in pixels
  final double minScore;
  static const document = DetectOptions();
  static const receipt = DetectOptions(minArea: .035, maxAspect: 8);
  static const card = DetectOptions(minArea: .035, maxAspect: 2.2);
}

/// Maps a quad normalised to one camera stream (e.g. the live analysis frame) onto another stream of the same
/// scene (e.g. the captured photo). Aspects are width / height of the upright images. Both streams are taken as
/// the largest centred crop of a 4:3 sensor, as CameraX does: a 16:9 stream shows less on the sides in portrait.
// ponytail: assumes a 4:3 sensor (phone standard); a 16:9 sensor would need its real aspect from the camera.
Quad mapBetweenStreams(Quad q, double fromAspect, double toAspect) {
  if ((fromAspect - toAspect).abs() < .01) return q;
  const sensor = 3 / 4; // portrait width / height
  ({double w, double h}) crop(double a) => a < sensor ? (w: a / sensor, h: 1.0) : (w: 1.0, h: sensor / a);
  final from = crop(fromAspect), to = crop(toAspect);
  return q.map((p) => NPoint(.5 + (p.x - .5) * from.w / to.w, .5 + (p.y - .5) * from.h / to.h));
}

/// Samples an 8-bit luminance plane (e.g. camera Y plane with row stride) down to ≈[target] px wide.
({Uint8List gray, int width, int height}) downsampleLuma(Uint8List plane, int width, int height, int rowStride, {int target = 320}) {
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
///
/// Two candidate generators feed one scorer:
/// 1. **Edges → lines → quads:** Sobel gradients on a blurred frame, a Hough transform where each edge pixel
///    only votes near its own gradient direction, the strongest lines split into "horizontal-ish" and
///    "vertical-ish" families, and every pair × pair intersected into a quad. Works on low-contrast backgrounds
///    and when a finger or clutter breaks the page outline.
/// 2. **Bright region:** largest bright component after Otsu, corners from its extreme points (the original
///    detector; good for a white page on a dark desk even with weak edges).
/// Each quad is scored on edge support along its four sides, inside/outside contrast, corner angles, aspect and
/// size (`_scoreQuad`); the best one above [DetectOptions.minScore] wins.
///
/// With a [hint] (the outline the user saw in the live camera), candidates are penalised by their distance from
/// it, so a strong printed rule or a table edge can't replace the page the user framed; when no candidate is good
/// enough the hint itself is returned.
Detection? detectDocument(Uint8List gray, int w, int h, {DetectOptions options = DetectOptions.document, Quad? hint}) {
  if (w < 16 || h < 16) return null;
  final blurred = _boxBlur(_boxBlur(gray, w, h), w, h);
  final g = _gradients(blurred, w, h);
  final candidates = <Quad>[..._houghQuads(g, w, h, options)];
  final region = _regionQuad(blurred, w, h);
  if (region != null) candidates.add(region);
  if (hint != null) candidates.add(hint);
  Quad? best;
  var bestScore = 0.0, bestRank = 0.0;
  for (final q in candidates) {
    final s = _scoreQuad(q, g, blurred, w, h, options);
    final rank = hint == null ? s : s - 1.5 * q.maxCornerDistance(hint);
    if (s > 0 && rank > bestRank) {
      bestRank = rank;
      bestScore = s;
      best = q;
    }
  }
  if (best == null || bestScore < options.minScore) return hint == null ? null : Detection(hint, bestScore);
  return Detection(best, bestScore);
}

/// Snaps each side of [q] onto the page edge in a larger [gray] image, for corners accurate to about a pixel
/// instead of the detection grid. Along each side, the strongest brightness step across it (page brighter
/// than what's outside, averaged over a few pixels so a thin printed rule near the edge loses to the real edge)
/// is found within [maxShift] × the image diagonal; a line is fitted to those points (least squares, one pass
/// of outlier removal) and neighbouring lines are intersected into corners. A side with too little evidence,
/// or a fit that turns too far, keeps its original line; a result that isn't a sane outline returns [q].
Quad refineQuad(Uint8List gray, int w, int h, Quad q, {double maxShift = .02}) {
  final g = _boxBlur(gray, w, h);
  double at(double x, double y) {
    final x0 = x.floor().clamp(0, w - 2), y0 = y.floor().clamp(0, h - 2);
    final fx = (x - x0).clamp(0.0, 1.0), fy = (y - y0).clamp(0.0, 1.0);
    final i = y0 * w + x0;
    return (g[i] * (1 - fx) + g[i + 1] * fx) * (1 - fy) + (g[i + w] * (1 - fx) + g[i + w + 1] * fx) * fy;
  }

  final p = [for (final n in q.points) (x: n.x * (w - 1), y: n.y * (h - 1))];
  final cx = p.fold(0.0, (s, e) => s + e.x) / 4, cy = p.fold(0.0, (s, e) => s + e.y) / 4;
  final reach = math.max(4, (math.sqrt(w * w + h * h) * maxShift).round());
  final lines = <({double px, double py, double dx, double dy})>[];
  for (var i = 0; i < 4; i++) {
    final a = p[i], b = p[(i + 1) % 4];
    final len = math.sqrt((b.x - a.x) * (b.x - a.x) + (b.y - a.y) * (b.y - a.y));
    final ux = (b.x - a.x) / len, uy = (b.y - a.y) / len;
    var nx = -uy, ny = ux; // outward normal
    if ((a.x + b.x) / 2 * nx + (a.y + b.y) / 2 * ny < cx * nx + cy * ny) (nx, ny) = (-nx, -ny);
    final xs = <double>[], ys = <double>[];
    for (var k = 0; k < 60; k++) {
      final t = .1 + .8 * k / 59;
      final sx = a.x + (b.x - a.x) * t, sy = a.y + (b.y - a.y) * t;
      // A page edge separates two even regions: the darkest pixel just inside must still be brighter than the
      // brightest just outside. A printed rule has paper beyond it, so it fails this even though it's darker.
      var best = 0.0, from = 0, to = 0;
      for (var d = -reach; d <= reach; d++) {
        final ex = sx + nx * d, ey = sy + ny * d;
        if (ex + nx * 7 < 0 || ey + ny * 7 < 0 || ex + nx * 7 > w - 1 || ey + ny * 7 > h - 1) continue; // outside unseen
        var inside = 255.0, outside = 0.0;
        for (var o = 2; o <= 6; o++) {
          inside = math.min(inside, at(ex - nx * o, ey - ny * o));
          outside = math.max(outside, at(ex + nx * o, ey + ny * o));
        }
        final step = inside - outside;
        if (step > best + .5) {
          (best, from, to) = (step, d, d);
        } else if (step >= best - .5 && d == to + 1) {
          to = d; // plateau of equally good positions: take its middle
        }
      }
      if (best >= 10) {
        xs.add(sx + nx * (from + to) / 2);
        ys.add(sy + ny * (from + to) / 2);
      }
    }
    var line = (px: a.x, py: a.y, dx: ux, dy: uy);
    final fit = _fitLine(xs, ys);
    if (fit != null && (fit.dx * ux + fit.dy * uy).abs() > math.cos(8 * math.pi / 180)) line = fit;
    lines.add(line);
  }
  final out = <NPoint>[];
  for (var i = 0; i < 4; i++) {
    final l1 = lines[(i + 3) % 4], l2 = lines[i]; // corner i sits between side i-1 and side i
    final det = l1.dx * l2.dy - l1.dy * l2.dx;
    var x = p[i].x, y = p[i].y;
    if (det.abs() > 1e-6) {
      final t = ((l2.px - l1.px) * l2.dy - (l2.py - l1.py) * l2.dx) / det;
      final ix = l1.px + l1.dx * t, iy = l1.py + l1.dy * t;
      if ((ix - x) * (ix - x) + (iy - y) * (iy - y) <= 2.25 * reach * reach) (x, y) = (ix, iy);
    }
    out.add(NPoint((x / (w - 1)).clamp(0.0, 1.0), (y / (h - 1)).clamp(0.0, 1.0)));
  }
  final r = Quad(out[0], out[1], out[2], out[3]);
  return r.isConvex && r.area > q.area * .7 ? r : q;
}

/// Total-least-squares line through the points, refitted once without points more than 2 px off; null when
/// there are too few points to trust.
({double px, double py, double dx, double dy})? _fitLine(List<double> xs, List<double> ys) {
  ({double px, double py, double dx, double dy})? fit(List<int> idx) {
    if (idx.length < 12) return null;
    var mx = 0.0, my = 0.0;
    for (final i in idx) {
      mx += xs[i];
      my += ys[i];
    }
    mx /= idx.length;
    my /= idx.length;
    var sxx = 0.0, syy = 0.0, sxy = 0.0;
    for (final i in idx) {
      final dx = xs[i] - mx, dy = ys[i] - my;
      sxx += dx * dx;
      syy += dy * dy;
      sxy += dx * dy;
    }
    final theta = .5 * math.atan2(2 * sxy, sxx - syy); // principal direction
    return (px: mx, py: my, dx: math.cos(theta), dy: math.sin(theta));
  }

  final all = [for (var i = 0; i < xs.length; i++) i];
  final first = fit(all);
  if (first == null) return null;
  final kept = [
    for (final i in all)
      if (((xs[i] - first.px) * first.dy - (ys[i] - first.py) * first.dx).abs() <= 2) i,
  ];
  return fit(kept) ?? first;
}

class _Grad {
  _Grad(this.mag, this.angle, this.threshold);
  final Uint16List mag;
  final Uint8List angle; // gradient direction, degrees 0..179 (normal of the edge)
  final int threshold; // "is an edge" magnitude
}

_Grad _gradients(Uint8List b, int w, int h) {
  final mag = Uint16List(w * h);
  final ang = Uint8List(w * h);
  final hist = List<int>.filled(1024, 0);
  for (var y = 1; y < h - 1; y++) {
    for (var x = 1; x < w - 1; x++) {
      final i = y * w + x;
      final gx = (b[i - w + 1] + 2 * b[i + 1] + b[i + w + 1]) - (b[i - w - 1] + 2 * b[i - 1] + b[i + w - 1]);
      final gy = (b[i + w - 1] + 2 * b[i + w] + b[i + w + 1]) - (b[i - w - 1] + 2 * b[i - w] + b[i - w + 1]);
      final m = (gx.abs() + gy.abs()) >> 1; // L1 ≈ magnitude, 0..1020
      mag[i] = m;
      hist[math.min(m, 1023)]++;
      var a = (math.atan2(gy, gx) * 180 / math.pi).round();
      if (a < 0) a += 180;
      ang[i] = a % 180;
    }
  }
  // Edge threshold: 90th percentile of the frame, bounded so flat frames don't invent edges.
  final target = (w * h * .90).round();
  var acc = 0, p = 0;
  for (; p < 1024; p++) {
    acc += hist[p];
    if (acc >= target) break;
  }
  return _Grad(mag, ang, p.clamp(12, 220));
}

class _Line {
  _Line(this.theta, this.rho, this.votes);
  final int theta; // degrees, normal direction
  final double rho;
  final int votes;
  double get _c => math.cos(theta * math.pi / 180);
  double get _s => math.sin(theta * math.pi / 180);
}

List<Quad> _houghQuads(_Grad g, int w, int h, DetectOptions o) {
  final diag = math.sqrt(w * w + h * h).ceil();
  const nTheta = 180, spread = 7;
  final nRho = 2 * diag + 1;
  final acc = Int32List(nTheta * nRho);
  final cosT = Float64List(nTheta), sinT = Float64List(nTheta);
  for (var t = 0; t < nTheta; t++) {
    cosT[t] = math.cos(t * math.pi / 180);
    sinT[t] = math.sin(t * math.pi / 180);
  }
  for (var y = 1; y < h - 1; y++) {
    for (var x = 1; x < w - 1; x++) {
      final i = y * w + x;
      if (g.mag[i] < g.threshold) continue;
      final a = g.angle[i];
      for (var d = -spread; d <= spread; d++) {
        final t = (a + d + nTheta) % nTheta;
        final r = (x * cosT[t] + y * sinT[t]).round() + diag;
        acc[t * nRho + r]++;
      }
    }
  }
  // Peaks with non-maximum suppression.
  final minVotes = (math.min(w, h) * .18).round();
  final peaks = <_Line>[];
  for (var t = 0; t < nTheta; t++) {
    for (var r = 1; r < nRho - 1; r++) {
      final v = acc[t * nRho + r];
      if (v < minVotes) continue;
      var isMax = true;
      for (var dt = -3; dt <= 3 && isMax; dt++) {
        final tt = (t + dt + nTheta) % nTheta;
        // Wrapping past 180° flips the sign of rho.
        final wrap = (t + dt) < 0 || (t + dt) >= nTheta;
        for (var dr = -4; dr <= 4; dr++) {
          if (dt == 0 && dr == 0) continue;
          final rr = wrap ? (2 * diag - r) + dr : r + dr;
          if (rr < 0 || rr >= nRho) continue;
          final o2 = acc[tt * nRho + rr];
          if (o2 > v || (o2 == v && (dt < 0 || (dt == 0 && dr < 0)))) {
            isMax = false;
            break;
          }
        }
      }
      if (isMax) peaks.add(_Line(t, (r - diag).toDouble(), v));
    }
  }
  peaks.sort((a, b) => b.votes.compareTo(a.votes));
  final horiz = <_Line>[], vert = <_Line>[];
  for (final l in peaks) {
    final isH = l.theta >= 45 && l.theta < 135; // normal points up/down → line runs left-right
    final list = isH ? horiz : vert;
    if (list.length < 7) list.add(l);
    if (horiz.length >= 7 && vert.length >= 7) break;
  }
  // Position of a line across the frame centre, to order top/bottom and left/right.
  final cx = w / 2, cy = h / 2;
  double yAt(_Line l) => (l.rho - cx * l._c) / l._s;
  double xAt(_Line l) => (l.rho - cy * l._s) / l._c;
  NPoint? meet(_Line a, _Line b) {
    final det = a._c * b._s - a._s * b._c;
    if (det.abs() < 1e-6) return null;
    final x = (a.rho * b._s - b.rho * a._s) / det, y = (b.rho * a._c - a.rho * b._c) / det;
    final nx = x / w, ny = y / h;
    if (nx < -.06 || nx > 1.06 || ny < -.06 || ny > 1.06) return null; // corner may sit just outside the frame
    return NPoint(nx.clamp(0.0, 1.0), ny.clamp(0.0, 1.0));
  }

  int angleGap(_Line a, _Line b) {
    final d = (a.theta - b.theta).abs();
    return math.min(d, 180 - d);
  }

  final out = <Quad>[];
  for (var i = 0; i < horiz.length; i++) {
    for (var j = i + 1; j < horiz.length; j++) {
      if (angleGap(horiz[i], horiz[j]) > 30) continue;
      final (top, bottom) = yAt(horiz[i]) < yAt(horiz[j]) ? (horiz[i], horiz[j]) : (horiz[j], horiz[i]);
      if (yAt(bottom) - yAt(top) < h * .12) continue;
      for (var k = 0; k < vert.length; k++) {
        for (var m = k + 1; m < vert.length; m++) {
          if (angleGap(vert[k], vert[m]) > 30) continue;
          final (left, right) = xAt(vert[k]) < xAt(vert[m]) ? (vert[k], vert[m]) : (vert[m], vert[k]);
          if (xAt(right) - xAt(left) < w * .08) continue;
          final tl = meet(top, left), tr = meet(top, right), br = meet(bottom, right), bl = meet(bottom, left);
          if (tl == null || tr == null || br == null || bl == null) continue;
          out.add(Quad(tl, tr, br, bl));
        }
      }
    }
  }
  return out;
}

/// The original detector: largest bright connected region after Otsu, corners from extreme points.
Quad? _regionQuad(Uint8List blurred, int w, int h) {
  final t = otsuThreshold(blurred);
  final mask = Uint8List(w * h);
  for (var i = 0; i < mask.length; i++) {
    mask[i] = blurred[i] > t ? 1 : 0;
  }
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
  if (bestLabel == 0 || areaFrac < .03 || areaFrac > .985) return null;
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
  return Quad(np(tl), np(tr), np(br), np(bl));
}

/// 0..1 plausibility of [q] as a document outline in this frame (0 = rejected by geometry).
double _scoreQuad(Quad q, _Grad g, Uint8List blurred, int w, int h, DetectOptions o) {
  if (!q.isConvex) return 0;
  final area = q.area;
  if (area < o.minArea || area > .985) return 0;
  final p = [for (final n in q.points) (x: n.x * w, y: n.y * h)];
  double len(int i) {
    final a = p[i], b = p[(i + 1) % 4];
    return math.sqrt((a.x - b.x) * (a.x - b.x) + (a.y - b.y) * (a.y - b.y));
  }

  final sides = [for (var i = 0; i < 4; i++) len(i)];
  if (sides.reduce(math.min) < math.min(w, h) * .08) return 0;
  final wAvg = (sides[0] + sides[2]) / 2, hAvg = (sides[1] + sides[3]) / 2;
  if (math.max(wAvg, hAvg) / math.min(wAvg, hAvg) > o.maxAspect) return 0;
  for (var i = 0; i < 4; i++) {
    final a = p[(i + 3) % 4], b = p[i], c = p[(i + 1) % 4];
    final v1x = a.x - b.x, v1y = a.y - b.y, v2x = c.x - b.x, v2y = c.y - b.y;
    final cos = (v1x * v2x + v1y * v2y) / (math.sqrt(v1x * v1x + v1y * v1y) * math.sqrt(v2x * v2x + v2y * v2y));
    final deg = math.acos(cos.clamp(-1.0, 1.0)) * 180 / math.pi;
    if (deg < 45 || deg > 135) return 0;
  }

  // Per-side evidence. Along each side (corners skipped: often out of frame or under a thumb) a sample counts
  // fully when there is a strong gradient nearby AND the brightness just inside vs just outside differs
  // consistently with the rest of that side (paper vs desk); a gradient alone counts half. Text lines, table
  // rules and folds have edges but the same paper on both sides, so they score low as page sides. The weakest
  // side weighs as much as the average so one strong line can't carry a bad quad.
  final cx = p.map((e) => e.x).reduce((a, b) => a + b) / 4, cy = p.map((e) => e.y).reduce((a, b) => a + b) / 4;
  final off = math.max(3.0, math.min(w, h) * .015);
  double sampleAt(double x, double y) => blurred[(y.round().clamp(0, h - 1)) * w + x.round().clamp(0, w - 1)].toDouble();
  final sideScores = <double>[];
  for (var i = 0; i < 4; i++) {
    final a = p[i], b = p[(i + 1) % 4];
    final len = math.sqrt((b.x - a.x) * (b.x - a.x) + (b.y - a.y) * (b.y - a.y));
    var nx = -(b.y - a.y) / len, ny = (b.x - a.x) / len; // a normal of the side
    final mx = (a.x + b.x) / 2, my = (a.y + b.y) / 2;
    if ((cx - mx) * nx + (cy - my) * ny < 0) (nx, ny) = (-nx, -ny); // make it point inwards
    final edges = <bool>[], diffs = <double>[];
    for (var k = 1; k <= 24; k++) {
      final t = .08 + .84 * k / 25;
      final x = a.x + (b.x - a.x) * t, y = a.y + (b.y - a.y) * t;
      final xi = x.round(), yi = y.round();
      if (xi < 2 || yi < 2 || xi >= w - 2 || yi >= h - 2) continue; // outside the frame: no evidence either way
      var found = false;
      for (var dy = -2; dy <= 2 && !found; dy++) {
        for (var dx = -2; dx <= 2; dx++) {
          if (g.mag[(yi + dy) * w + xi + dx] >= g.threshold) {
            found = true;
            break;
          }
        }
      }
      edges.add(found);
      final ox = x - nx * off, oy = y - ny * off;
      diffs.add(ox < 0 || oy < 0 || ox >= w || oy >= h ? double.nan : sampleAt(x + nx * off, y + ny * off) - sampleAt(ox, oy));
    }
    if (edges.length < 6) {
      sideScores.add(.5);
      continue;
    }
    final valid = diffs.where((d) => !d.isNaN && d.abs() >= 6);
    final sign = valid.where((d) => d > 0).length >= valid.where((d) => d < 0).length ? 1 : -1;
    var sum = 0.0;
    for (var k = 0; k < edges.length; k++) {
      final d = diffs[k];
      final consistent = !d.isNaN && d.abs() >= 6 && d.sign == sign;
      sum += edges[k] ? (consistent || d.isNaN ? 1 : .5) : (consistent ? .25 : 0);
    }
    sideScores.add(sum / edges.length);
  }
  final evidence = (sideScores.reduce((a, b) => a + b) / 4 + sideScores.reduce(math.min)) / 2;
  final size = .6 + .4 * math.min(1.0, area / .5);
  return evidence * .85 + size * .15;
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

/// Temporal smoothing of live detections: corners glide (exponential average) instead of jittering, a jump
/// larger than [jump] snaps to the new page, and a few missed frames keep the last outline instead of flickering.
class QuadSmoother {
  QuadSmoother({this.alpha = .4, this.jump = .12, this.hold = 2});
  final double alpha, jump;
  final int hold;
  Quad? _q;
  int _misses = 0;

  Quad? get current => _q;

  Quad? push(Quad? q) {
    if (q == null) {
      if (++_misses > hold) _q = null;
      return _q;
    }
    _misses = 0;
    final prev = _q;
    return _q = prev == null || q.maxCornerDistance(prev) > jump ? q : prev.lerp(q, alpha);
  }

  void reset() {
    _q = null;
    _misses = 0;
  }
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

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

/// A normalised rectangle of the frame: the part of the analysis frame the user can see on screen.
class NRect {
  const NRect(this.x0, this.y0, this.x1, this.y1);
  final double x0, y0, x1, y1;
  static const full = NRect(0, 0, 1, 1);
  double get area => (x1 - x0) * (y1 - y0);
  bool contains(NPoint p, [double margin = 0]) => p.x >= x0 + margin && p.x <= x1 - margin && p.y >= y0 + margin && p.y <= y1 - margin;
  @override
  String toString() => 'NRect(${x0.toStringAsFixed(2)} ${y0.toStringAsFixed(2)} ${x1.toStringAsFixed(2)} ${y1.toStringAsFixed(2)})';
}

/// One scored page outline. [confidence] is the scorer's 0..1 value (see [detectCandidates]); [terms] holds the
/// per-term values behind it, [sides] the per-side evidence (0.5 = completed from the aspect prior, or unseen:
/// outside the frame), [realSides] how many sides have real edge evidence, [source] which generator made it.
class Detection {
  const Detection(this.quad, this.confidence, [this.bend, this.terms, this.sides, this.realSides = 4, this.source = '']);
  final Quad quad;
  final double confidence;
  final List<double>? bend; // how much the sides curve ([coons]); null = straight
  final Map<String, double>? terms;
  final List<double>? sides;
  final int realSides;
  final String source;

  Detection withOutline(Quad q, List<double>? b) => Detection(q, confidence, b, terms, sides, realSides, source);

  String get termsLine => terms == null ? '' : terms!.entries.map((e) => '${e.key} ${e.value.toStringAsFixed(2)}').join(' ');
}

/// What to look for. Receipts are long and narrow; cards are small in the frame. [minArea] is a fraction of the
/// VISIBLE part of the frame (round 11: 3 % for documents, so a carton or a card a little away from the camera is
/// still a candidate; the `fill` term keeps preferring big outlines); [aspects] are the metric long/short ratios the
/// page is expected to have (A4 1.414, Letter 1.294, ID-1 1.586; empty = anything).
class DetectOptions {
  const DetectOptions({this.minArea = .03, this.maxAspect = 2.4, this.minScore = .5, this.aspects = const [1.414, 1.294]});
  final double minArea;
  final double maxAspect; // long side / short side, in pixels
  final double minScore;
  final List<double> aspects;
  static const document = DetectOptions();
  static const receipt = DetectOptions(minArea: .035, maxAspect: 8, aspects: []);
  static const card = DetectOptions(minArea: .035, maxAspect: 2.2, aspects: [1.586]);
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

/// Box-averages an 8-bit luminance plane (e.g. camera Y plane with row stride) down to ≈[target] px wide. With
/// the camera's [u] and [v] planes (YUV420, [uvPixelStride] 1 planar / 2 interleaved, sampled at half size) the two
/// chroma planes come along: [chroma] 128 = neutral, below = warmer (red/yellow), above = bluer ([chromaFromRgb]);
/// [chroma2] the other opponent axis, above = greener, below = magenta ([chroma2FromRgb]). Together they separate any
/// two hues (a green box on a grey desk has no blue–red difference at all).
({Uint8List gray, int width, int height, Uint8List? chroma, Uint8List? chroma2}) downsampleLuma(
  Uint8List plane,
  int width,
  int height,
  int rowStride, {
  int target = 400,
  Uint8List? u,
  Uint8List? v,
  int uvRowStride = 0,
  int uvPixelStride = 1,
}) {
  final step = math.max(1, width ~/ target);
  final w = width ~/ step, h = height ~/ step, n = step * step;
  final out = Uint8List(w * h);
  for (var y = 0; y < h; y++) {
    final row = y * step * rowStride;
    for (var x = 0; x < w; x++) {
      var s = 0;
      for (var dy = 0; dy < step; dy++) {
        final o = row + dy * rowStride + x * step;
        for (var dx = 0; dx < step; dx++) {
          s += plane[o + dx];
        }
      }
      out[y * w + x] = s ~/ n;
    }
  }
  Uint8List? chroma, chroma2;
  if (u != null && v != null && uvRowStride > 0) {
    chroma = Uint8List(w * h);
    chroma2 = Uint8List(w * h);
    final uw = (width ~/ 2), uh = (height ~/ 2);
    for (var y = 0; y < h; y++) {
      final cy = math.min(uh - 1, (y * step + step ~/ 2) ~/ 2);
      for (var x = 0; x < w; x++) {
        final cx = math.min(uw - 1, (x * step + step ~/ 2) ~/ 2);
        final i = cy * uvRowStride + cx * uvPixelStride;
        if (i >= u.length || i >= v.length) continue;
        // Cb − Cr ≈ 0.56·(B−Y) − 0.71·(R−Y): the same sign and roughly the scale of chromaFromRgb's 0.6·(B−R).
        chroma[y * w + x] = (128 + (u[i] - v[i]) * .5).round().clamp(0, 255);
        // 0.6·(G − (R + B)/2) = −0.85·(Cr − 128) − 0.74·(Cb − 128).
        chroma2[y * w + x] = (128 - .85 * (v[i] - 128) - .74 * (u[i] - 128)).round().clamp(0, 255);
      }
    }
  }
  return (gray: out, width: w, height: h, chroma: chroma, chroma2: chroma2);
}

/// The chroma plane [detectDocument] takes, from packed RGB bytes: 128 + 0.6·(B − R).
Uint8List chromaFromRgb(Uint8List rgb, int w, int h) {
  final c = Uint8List(w * h);
  for (var p = 0; p < c.length; p++) {
    c[p] = (128 + (rgb[p * 3 + 2] - rgb[p * 3]) * .6).round().clamp(0, 255);
  }
  return c;
}

/// The second chroma plane, from packed RGB bytes: 128 + 0.6·(G − (R + B)/2) (green above, magenta below).
Uint8List chroma2FromRgb(Uint8List rgb, int w, int h) {
  final c = Uint8List(w * h);
  for (var p = 0; p < c.length; p++) {
    c[p] = (128 + (rgb[p * 3 + 1] - (rgb[p * 3] + rgb[p * 3 + 2]) / 2) * .6).round().clamp(0, 255);
  }
  return c;
}

/// 3 × 3 mean over the pixels inside the image (fewer at the border), as row sums then column sums: the same values
/// as the 9-tap loop it replaced at a third of the reads (round 8 #33).
Uint8List _boxBlur(Uint8List src, int w, int h) {
  final row = Uint16List(w * h);
  for (var y = 0; y < h; y++) {
    final o = y * w;
    for (var x = 0; x < w; x++) {
      var s = src[o + x];
      if (x > 0) s += src[o + x - 1];
      if (x + 1 < w) s += src[o + x + 1];
      row[o + x] = s;
    }
  }
  final out = Uint8List(w * h);
  for (var y = 0; y < h; y++) {
    final ny = 1 + (y > 0 ? 1 : 0) + (y + 1 < h ? 1 : 0);
    for (var x = 0; x < w; x++) {
      final i = y * w + x;
      var s = row[i];
      if (y > 0) s += row[i - w];
      if (y + 1 < h) s += row[i + w];
      out[i] = s ~/ (ny * (1 + (x > 0 ? 1 : 0) + (x + 1 < w ? 1 : 0)));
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

// ───────────────────────────────────────────── preprocessing ─────────────────────────────────────────────

/// Luma with the illumination flattened: each pixel divided by the paper-level background under it (a 1/16-scale
/// max filter + blur, like the processing stage's _normalizeBackground), so a shadowed page corner and a lamp
/// gradient no longer hide the page/desk step. Backgrounds far darker than the paper (a black desk) only get the
/// global gain: they stay dark instead of being lifted to paper white. Paper ends up ≈ 240.
Uint8List _flatten(Uint8List gray, int w, int h) {
  const s = 16;
  final sw = (w + s - 1) ~/ s, sh = (h + s - 1) ~/ s;
  final small = Float32List(sw * sh);
  for (var cy = 0; cy < sh; cy++) {
    for (var cx = 0; cx < sw; cx++) {
      var sum = 0, n = 0;
      for (var y = cy * s; y < math.min(h, cy * s + s); y++) {
        for (var x = cx * s; x < math.min(w, cx * s + s); x++) {
          sum += gray[y * w + x];
          n++;
        }
      }
      small[cy * sw + cx] = sum / n;
    }
  }
  Float32List maxF(Float32List a, int r) {
    final t = Float32List(a.length), o = Float32List(a.length);
    for (var y = 0; y < sh; y++) {
      for (var x = 0; x < sw; x++) {
        var m = 0.0;
        for (var d = -r; d <= r; d++) {
          m = math.max(m, a[y * sw + (x + d).clamp(0, sw - 1)]);
        }
        t[y * sw + x] = m;
      }
    }
    for (var y = 0; y < sh; y++) {
      for (var x = 0; x < sw; x++) {
        var m = 0.0;
        for (var d = -r; d <= r; d++) {
          m = math.max(m, t[(y + d).clamp(0, sh - 1) * sw + x]);
        }
        o[y * sw + x] = m;
      }
    }
    return o;
  }

  Float32List blurF(Float32List a) {
    final o = Float32List(a.length);
    for (var y = 0; y < sh; y++) {
      for (var x = 0; x < sw; x++) {
        var sum = 0.0, n = 0;
        for (var dy = -1; dy <= 1; dy++) {
          for (var dx = -1; dx <= 1; dx++) {
            final yy = y + dy, xx = x + dx;
            if (yy < 0 || yy >= sh || xx < 0 || xx >= sw) continue;
            sum += a[yy * sw + xx];
            n++;
          }
        }
        o[y * sw + x] = sum / n;
      }
    }
    return o;
  }

  final bg = blurF(blurF(maxF(small, 2)));
  final sorted = Float32List.fromList(bg)..sort();
  final paperLum = math.max(sorted[(sorted.length * .9).floor()], 48);
  final gain = Float32List(bg.length);
  for (var i = 0; i < bg.length; i++) {
    final bl = math.max(bg[i], 16);
    final wLocal = ((bl - .45 * paperLum) / (.2 * paperLum)).clamp(0.0, 1.0);
    gain[i] = wLocal * 240 / bl + (1 - wLocal) * 240 / paperLum;
  }
  final out = Uint8List(w * h);
  final x0s = Int32List(w), x1s = Int32List(w), txs = Float32List(w);
  for (var x = 0; x < w; x++) {
    final fx = ((x + .5) / s - .5).clamp(0.0, sw - 1.0);
    x0s[x] = fx.floor();
    x1s[x] = math.min(x0s[x] + 1, sw - 1);
    txs[x] = fx - x0s[x];
  }
  for (var y = 0; y < h; y++) {
    final fy = ((y + .5) / s - .5).clamp(0.0, sh - 1.0);
    final y0 = fy.floor(), y1 = math.min(y0 + 1, sh - 1), ty = fy - y0;
    for (var x = 0; x < w; x++) {
      final a = gain[y0 * sw + x0s[x]], b = gain[y0 * sw + x1s[x]], c = gain[y1 * sw + x0s[x]], d = gain[y1 * sw + x1s[x]], tx = txs[x];
      final top = a + (b - a) * tx, bottom = c + (d - c) * tx;
      out[y * w + x] = (gray[y * w + x] * (top + (bottom - top) * ty)).round().clamp(0, 255);
    }
  }
  return out;
}

/// Local texture: standard deviation of a 5 × 5 window (integral images). Paper ≈ sensor noise, a laminate or wood
/// desk is 2–3 × that, text is far above.
Uint8List _texture(Uint8List f, int w, int h) {
  final ww = w + 1;
  final s1 = Int32List(ww * (h + 1)), s2 = Float64List(ww * (h + 1));
  for (var y = 0; y < h; y++) {
    var r1 = 0, r2 = 0.0;
    for (var x = 0; x < w; x++) {
      final v = f[y * w + x];
      r1 += v;
      r2 += v * v;
      s1[(y + 1) * ww + x + 1] = s1[y * ww + x + 1] + r1;
      s2[(y + 1) * ww + x + 1] = s2[y * ww + x + 1] + r2;
    }
  }
  final out = Uint8List(w * h);
  for (var y = 0; y < h; y++) {
    final y0 = math.max(0, y - 2), y1 = math.min(h - 1, y + 2);
    for (var x = 0; x < w; x++) {
      final x0 = math.max(0, x - 2), x1 = math.min(w - 1, x + 2);
      final n = (x1 - x0 + 1) * (y1 - y0 + 1);
      final a = (y1 + 1) * ww + x1 + 1, b = y0 * ww + x1 + 1, c = (y1 + 1) * ww + x0, d = y0 * ww + x0;
      final sum = s1[a] - s1[b] - s1[c] + s1[d], sq = s2[a] - s2[b] - s2[c] + s2[d];
      final mean = sum / n;
      out[y * w + x] = math.sqrt(math.max(0, sq / n - mean * mean)).round().clamp(0, 255);
    }
  }
  return out;
}

class _Grad {
  _Grad(this.mag, this.angle, this.edge, this.thr, this.tiles);
  final Uint16List mag;
  final Uint8List angle; // gradient direction, degrees 0..179 (normal of the edge); edge pixels only
  final Uint8List edge; // 1 where mag ≥ the local threshold
  final Int32List thr; // per 32 × 32 tile
  final int tiles; // tiles per row
}

/// Sobel gradients with a LOCAL edge threshold: per 32 × 32 tile, max(6, 1.5 × the tile's 75th percentile). A
/// faint page edge on a quiet light desk is an edge in its own tile even when a keyboard elsewhere in the frame
/// has gradients ten times stronger (a frame-wide percentile hid it).
/// With the two chroma planes [ca] / [cb] (blurred) a colour edge counts too (round 11 #18): the Di Zenzo gradient of
/// the chroma pair (the strongest direction of change across both planes) replaces the luma gradient where it is
/// stronger. A red carton on brown wood (luma step 12, chroma step 48) or a blue box on wood (luma 69 vs 64–92) has an
/// edge only in colour. Without chroma the map is exactly the luma one.
_Grad _gradients(Uint8List b, int w, int h, {Uint8List? ca, Uint8List? cb}) {
  final mag = Uint16List(w * h);
  final ang = Uint8List(w * h);
  // The direction's two components (luma: gx, gy; colour: 2·Jxy, Jxx − Jyy, half the angle), turned into degrees
  // only for edge pixels below (atan2 for every pixel was a quarter of the maps' time; round 11).
  final dy = Float32List(w * h), dx = Float32List(w * h);
  final half = Uint8List(w * h);
  final colour = ca != null && cb != null;
  for (var y = 1; y < h - 1; y++) {
    for (var x = 1; x < w - 1; x++) {
      final i = y * w + x;
      final gx = (b[i - w + 1] + 2 * b[i + 1] + b[i + w + 1]) - (b[i - w - 1] + 2 * b[i - 1] + b[i + w - 1]);
      final gy = (b[i + w - 1] + 2 * b[i + w] + b[i + w + 1]) - (b[i - w - 1] + 2 * b[i - w] + b[i - w + 1]);
      var m = (gx.abs() + gy.abs()) >> 1; // L1 ≈ magnitude, 0..1020
      dx[i] = gx.toDouble();
      dy[i] = gy.toDouble();
      if (colour) {
        final ax = (ca[i - w + 1] + 2 * ca[i + 1] + ca[i + w + 1]) - (ca[i - w - 1] + 2 * ca[i - 1] + ca[i + w - 1]);
        final ay = (ca[i + w - 1] + 2 * ca[i + w] + ca[i + w + 1]) - (ca[i - w - 1] + 2 * ca[i - w] + ca[i - w + 1]);
        final bx = (cb[i - w + 1] + 2 * cb[i + 1] + cb[i + w + 1]) - (cb[i - w - 1] + 2 * cb[i - 1] + cb[i + w - 1]);
        final by = (cb[i + w - 1] + 2 * cb[i + w] + cb[i + w + 1]) - (cb[i - w - 1] + 2 * cb[i - w] + cb[i - w + 1]);
        // sqrt(λmax) ≤ |ax| + |ay| + |bx| + |by|: skip the eigenvalue where colour cannot beat the luma
        if ((ax.abs() + ay.abs() + bx.abs() + by.abs()) * .6 > m) {
          final jxx = ax * ax + bx * bx, jyy = ay * ay + by * by, jxy = ax * ay + bx * by;
          // largest eigenvalue of the 2 × 2 structure tensor; × 0.6 puts a single-plane step on the luma L1/2 scale
          final l = math.sqrt(.5 * (jxx + jyy + math.sqrt((jxx - jyy) * (jxx - jyy) + 4 * jxy * jxy)));
          final cm = (l * .6).round();
          if (cm > m + 12) {
            m = cm;
            dx[i] = (jxx - jyy).toDouble();
            dy[i] = 2.0 * jxy;
            half[i] = 1;
          }
        }
      }
      mag[i] = m;
    }
  }
  const t = 32;
  final tw = (w + t - 1) ~/ t, th = (h + t - 1) ~/ t;
  final thr = Int32List(tw * th);
  final buf = Uint16List(t * t);
  for (var ty = 0; ty < th; ty++) {
    for (var tx = 0; tx < tw; tx++) {
      var n = 0;
      for (var y = ty * t; y < math.min(h, ty * t + t); y++) {
        for (var x = tx * t; x < math.min(w, tx * t + t); x++) {
          buf[n++] = mag[y * w + x];
        }
      }
      final v = buf.sublist(0, n)..sort();
      thr[ty * tw + tx] = math.max(6, (1.5 * v[(n * .75).floor()]).round());
    }
  }
  final edge = Uint8List(w * h);
  for (var y = 1; y < h - 1; y++) {
    final ty = y ~/ t;
    for (var x = 1; x < w - 1; x++) {
      final i = y * w + x;
      if (mag[i] < thr[ty * tw + x ~/ t]) continue;
      edge[i] = 1;
      var a = (math.atan2(dy[i], dx[i]) * (half[i] == 1 ? 90 : 180) / math.pi).round();
      if (a < 0) a += 180;
      ang[i] = a % 180;
    }
  }
  return _Grad(mag, ang, edge, thr, tw);
}

/// Is (x, y) on a thin coloured line drawn on a neutral surface (a pen stroke, a coloured rule, a polygon overlay
/// in a screenshot)? The strongest chroma within ±2 px along the normal (nx, ny) is far from neutral while both
/// sides 4-8 px away are neutral. A page edge against a coloured desk keeps its colour on one side and is not one.
/// Used by the refinement probe only: such a line next to a page edge would pull the snap onto itself.
bool _colouredLine(Uint8List chroma, int w, int h, double x, double y, double nx, double ny) {
  int at(double o) => chroma[(y + ny * o).round().clamp(0, h - 1) * w + (x + nx * o).round().clamp(0, w - 1)];
  var peak = 0;
  for (var o = -2; o <= 2; o++) {
    peak = math.max(peak, (at(o.toDouble()) - 128).abs());
  }
  if (peak <= 35) return false;
  bool neutral(double sign) => math.min((at(4 * sign) - 128).abs(), (at(8 * sign) - 128).abs()) < 20;
  return neutral(1) && neutral(-1);
}

class _Line {
  _Line(this.theta, this.rho, this.votes);
  final int theta; // degrees, normal direction
  final double rho;
  final int votes;
  double get c => math.cos(theta * math.pi / 180);
  double get s => math.sin(theta * math.pi / 180);

  /// Signed distance of a point from the line (along the normal).
  double dist(double x, double y) => x * c + y * s - rho;
  @override
  String toString() => 'L(θ$theta ρ${rho.round()} v$votes)';
}

int _angDiff(int a, int b) {
  final d = (a - b).abs() % 180;
  return d > 90 ? 180 - d : d;
}

/// Distance between two near-parallel lines: from the foot of (cx, cy) on [a] to [b]. (Comparing their signed
/// rhos fails when their normals point opposite ways, e.g. θ 1° and θ 169° for a page turned 10°.)
double _separation(_Line a, _Line b, double cx, double cy) {
  final d = a.dist(cx, cy);
  return b.dist(cx - a.c * d, cy - a.s * d).abs();
}

/// Hough peaks of the local-threshold edge map: each edge pixel votes ±7° around its own gradient direction;
/// non-maximum suppression; sorted by votes.
List<_Line> _houghLines(_Grad g, int w, int h) {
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
      if (g.edge[i] == 0) continue;
      final a = g.angle[i];
      for (var d = -spread; d <= spread; d++) {
        final t = (a + d + nTheta) % nTheta;
        final r = (x * cosT[t] + y * sinT[t]).round() + diag;
        acc[t * nRho + r]++;
      }
    }
  }
  final minVotes = (math.min(w, h) * .08).round();
  final peaks = <_Line>[];
  for (var t = 0; t < nTheta; t++) {
    for (var r = 1; r < nRho - 1; r++) {
      final v = acc[t * nRho + r];
      if (v < minVotes) continue;
      var isMax = true;
      for (var dt = -3; dt <= 3 && isMax; dt++) {
        final tt = (t + dt + nTheta) % nTheta;
        final wrap = (t + dt) < 0 || (t + dt) >= nTheta; // past 180° the sign of rho flips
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
  return peaks.length > 80 ? peaks.sublist(0, 80) : peaks;
}

/// Hough peaks with the ones running inside paper moved to the end: bright on both sides with no step in the
/// flattened luma, the raw luma (smooth rings only), the chroma or the texture = a printed rule or a text row, not
/// a page edge. Pages carry many of those, and they out-vote a page's own (bowed, shaded, faint) edges.
List<_Line> _rankLines(_Frame f, List<_Line> peaks) {
  final ring = math.max(3.0, f.diag * .03);
  bool interior(_Line l) {
    // Clip the line to the frame: points p = (ρ·c, ρ·s) + t·(−s, c).
    final px = l.rho * l.c, py = l.rho * l.s, dx = -l.s, dy = l.c;
    var t0 = -1e9, t1 = 1e9;
    for (final (p, d, lim) in [(px, dx, f.w - 2.0), (py, dy, f.h - 2.0)]) {
      if (d.abs() < 1e-9) {
        if (p < 1 || p > lim) return false;
        continue;
      }
      final a = (1 - p) / d, b = (lim - p) / d;
      t0 = math.max(t0, math.min(a, b));
      t1 = math.min(t1, math.max(a, b));
    }
    if (t1 - t0 < 8) return false;
    final fa = <double>[], fb = <double>[], ra = <double>[], rb = <double>[], ta = <double>[], tb = <double>[], ca = <double>[], cb = <double>[], da = <double>[], db = <double>[];
    for (var k = 0; k < 24; k++) {
      final t = t0 + (t1 - t0) * (k + .5) / 24, x = px + dx * t, y = py + dy * t;
      final xa = x + l.c * ring, ya = y + l.s * ring, xb = x - l.c * ring, yb = y - l.s * ring;
      if (!f.inside(xa, ya) || !f.inside(xb, yb)) continue;
      final ia = f.idx(xa, ya), ib = f.idx(xb, yb);
      fa.add(f.flat[ia].toDouble());
      fb.add(f.flat[ib].toDouble());
      ra.add(f.rawBlur[ia].toDouble());
      rb.add(f.rawBlur[ib].toDouble());
      ta.add(f.tex[ia].toDouble());
      tb.add(f.tex[ib].toDouble());
      if (f.chroma != null) {
        ca.add(f.chroma![ia].toDouble());
        cb.add(f.chroma![ib].toDouble());
      }
      if (f.chroma2 != null) {
        da.add(f.chroma2![ia].toDouble());
        db.add(f.chroma2![ib].toDouble());
      }
    }
    if (fa.length < 8) return false;
    final flatA = _median(fa), flatB = _median(fb), texA = _median(ta), texB = _median(tb);
    if (flatA < 150 || flatB < 150 || (flatA - flatB).abs() >= 8) return false;
    if (texA <= 12 && texB <= 12 && (_median(ra) - _median(rb)).abs() >= 6) return false;
    if (ca.length >= 8 && f.chromaStep(_median(ca), _median(cb), da.length >= 8 ? _median(da) : 0, db.length >= 8 ? _median(db) : 0) >= 5) return false;
    return true;
  }

  final edges = <_Line>[], inner = <_Line>[];
  for (final l in peaks) {
    (interior(l) ? inner : edges).add(l);
  }
  return [...edges, ...inner];
}

/// The maps every stage of one frame's detection reads. Built lazily: the live path needs all of them, a
/// re-score of two quads only some.
class _Frame {
  _Frame(this.gray, this.w, this.h, this.chroma, this.visible, this.o, {this.turned = false, this.chroma2});
  final Uint8List gray;
  final int w, h;
  final Uint8List? chroma; // 128 + 0.6·(B − R)
  final Uint8List? chroma2; // 128 + 0.6·(G − (R + B)/2): with [chroma], any two hues differ
  final NRect visible;
  final DetectOptions o;
  final bool turned; // the frame is the camera sensor's, a quarter turn from upright: text runs along the quad's v axis
  late final double diag = math.sqrt(w * w + h * h);
  late final Uint8List flat = _flatten(gray, w, h);
  late final Uint8List blur = _boxBlur(flat, w, h);
  late final Uint8List rawBlur = _boxBlur(gray, w, h); // 3 × 3 mean of the unflattened luma
  late final Uint8List? chromaBlur = chroma == null || chroma2 == null ? null : _boxBlur(chroma!, w, h);
  late final Uint8List? chroma2Blur = chroma == null || chroma2 == null ? null : _boxBlur(chroma2!, w, h);
  late final _Grad g = _gradients(blur, w, h, ca: chromaBlur, cb: chroma2Blur);
  late final Uint8List tex = _texture(flat, w, h);
  late final Uint8List paper = _paperness();
  late final List<_Line> lines = _rankLines(this, _houghLines(g, w, h));

  /// How coloured each pixel is (0 = neutral): |chroma − 128|, or the length of the (chroma, chroma2) pair.
  late final Uint8List? colourfulness = chroma == null ? null : _colourfulness();

  Uint8List _colourfulness() {
    final a = chroma!, b = chroma2, out = Uint8List(w * h);
    for (var i = 0; i < out.length; i++) {
      final da = a[i] - 128;
      if (b == null) {
        out[i] = da.abs();
      } else {
        final db = b[i] - 128;
        out[i] = math.sqrt(da * da + db * db).round().clamp(0, 255);
      }
    }
    return out;
  }

  /// "Paperness": bright flattened luma × low texture × near-neutral chroma, 0..255.
  Uint8List _paperness() {
    final out = Uint8List(w * h);
    final cf = colourfulness;
    for (var i = 0; i < out.length; i++) {
      final b = ((flat[i] - 140) / 90).clamp(0.0, 1.0), t = (1 - tex[i] / 24).clamp(0.0, 1.0);
      final c = cf == null ? 1.0 : (1 - cf[i] / 48).clamp(0.0, 1.0);
      out[i] = (255 * b * t * c).round();
    }
    return out;
  }

  /// Colour difference of two ring medians: |Δchroma|, or the length of the (Δchroma, Δchroma2) pair.
  double chromaStep(double a1, double a2, double b1, double b2) => chroma2 == null ? (a1 - a2).abs() : math.sqrt((a1 - a2) * (a1 - a2) + (b1 - b2) * (b1 - b2));

  int idx(double x, double y) => y.round().clamp(0, h - 1) * w + x.round().clamp(0, w - 1);
  bool inside(double x, double y) => x >= 1 && y >= 1 && x <= w - 2 && y <= h - 2;

  /// Ink on paper at pixel [i]: a stroke nearby (texture) in a surround as bright as the paper at [ref] (raw luma,
  /// so a keyboard's grey key caps, darker than the page under the same light, do not count). Not much brighter
  /// either: a red card or a dark box held over a white desk would otherwise see the desk's clutter as its own
  /// page going on (owner's real photos, round 11).
  bool inkLike(int i, double ref) => tex[i] >= 12 && rawBlur[i] >= 100 && rawBlur[i] >= .85 * ref && rawBlur[i] <= 1.25 * ref;
}

// ───────────────────────────────────────────── candidates ─────────────────────────────────────────────

/// A candidate before scoring: its corners and, for a 3-side completion, which side (index) was inferred.
class _Cand {
  _Cand(this.q, this.source, [this.completed = -1, this.completedFound = false]);
  final Quad q;
  final String source;
  final int completed; // side index inferred from the aspect prior (3-side completion), or -1
  final bool completedFound; // the slide found edge support for it (else it is the bare prior)
}

NPoint? _meet(_Line a, _Line b, int w, int h) {
  final det = a.c * b.s - a.s * b.c;
  if (det.abs() < 1e-6) return null;
  final x = (a.rho * b.s - b.rho * a.s) / det, y = (b.rho * a.c - a.rho * b.c) / det;
  final nx = x / w, ny = y / h;
  if (nx < -.15 || nx > 1.15 || ny < -.15 || ny > 1.15) return null; // a corner may sit outside the frame
  return NPoint(nx, ny);
}

/// Two line families (normals near θ and θ + 90°) for the dominant orientation(s) of the Hough peaks: pages on
/// a desk are usually aligned with the clutter, but a page turned 20–30° on a cluttered desk gets its own pair.
List<(List<_Line>, List<_Line>)> _families(List<_Line> peaks) {
  if (peaks.isEmpty) return const [];
  final fold = List<double>.filled(90, 0);
  for (final l in peaks.take(60)) {
    for (var d = -4; d <= 4; d++) {
      fold[(l.theta + d + 180) % 90] += l.votes * (1 - d.abs() / 6);
    }
  }
  int circ(int a, int b) {
    final d = (a - b).abs() % 90;
    return d > 45 ? 90 - d : d;
  }

  var t1 = 0;
  for (var t = 1; t < 90; t++) {
    if (fold[t] > fold[t1]) t1 = t;
  }
  final bases = [t1];
  var t2 = -1;
  for (var t = 0; t < 90; t++) {
    if (circ(t, t1) >= 25 && (t2 < 0 || fold[t] > fold[t2])) t2 = t;
  }
  if (t2 >= 0 && fold[t2] >= .25 * fold[t1]) bases.add(t2);
  final out = <(List<_Line>, List<_Line>)>[];
  for (final b in bases) {
    final fa = <_Line>[], fb = <_Line>[];
    for (final l in peaks) {
      if (_angDiff(l.theta, b) <= 30) {
        if (fa.length < 16) fa.add(l);
      } else if (_angDiff(l.theta, b + 90) <= 30) {
        if (fb.length < 16) fb.add(l);
      }
    }
    // "horizontal" family first (normal nearer 90°: the lines run left-right), to name top/bottom vs left/right.
    out.add(_angDiff(b, 90) <= 45 ? (fa, fb) : (fb, fa));
  }
  return out;
}

/// Quads from every pair × pair of near-parallel lines in the two families.
void _houghQuads(_Frame f, List<_Line> horiz, List<_Line> vert, List<_Cand> out) {
  final w = f.w, h = f.h, cx = w / 2, cy = h / 2;
  for (var i = 0; i < horiz.length; i++) {
    for (var j = i + 1; j < horiz.length; j++) {
      if (_angDiff(horiz[i].theta, horiz[j].theta) > 35 || _separation(horiz[i], horiz[j], cx, cy) < h * .1) continue;
      for (var k = 0; k < vert.length; k++) {
        for (var m = k + 1; m < vert.length; m++) {
          if (_angDiff(vert[k].theta, vert[m].theta) > 35 || _separation(vert[k], vert[m], cx, cy) < w * .08) continue;
          final a = _meet(horiz[i], vert[k], w, h), b = _meet(horiz[i], vert[m], w, h), c = _meet(horiz[j], vert[m], w, h), d = _meet(horiz[j], vert[k], w, h);
          if (a == null || b == null || c == null || d == null) continue;
          out.add(_Cand(Quad.ordered([a, b, c, d]), 'hough'));
        }
      }
    }
  }
}

/// Three-side completion: two near-parallel lines of one family plus one crossing line of the other make a "U";
/// the fourth side is placed from the page-aspect prior (both ways round the crossing line, every expected
/// ratio), then slid ±20 % to the position with the most edge support, if any. This is how a page whose fourth
/// side is invisible in luma (white paper on a white desk under flat light) is still found.
void _completedQuads(_Frame f, List<_Line> pair, List<_Line> cross, List<_Cand> out) {
  final w = f.w, h = f.h, cx = w / 2, cy = h / 2;
  final ratios = <double>{
    for (final r in f.o.aspects) ...[r, 1 / r],
    if (f.o.aspects.isEmpty) ...[1.414, 1 / 1.414, 1.0],
  }.toList();
  final pairN = math.min(pair.length, 10), crossN = math.min(cross.length, 10);
  for (var i = 0; i < pairN; i++) {
    for (var j = i + 1; j < pairN; j++) {
      final a = pair[i], b = pair[j];
      if (_angDiff(a.theta, b.theta) > 35 || _separation(a, b, cx, cy) < math.min(w, h) * .1) continue;
      for (var k = 0; k < crossN; k++) {
        final c = cross[k];
        final p1 = _meet(a, c, w, h), p2 = _meet(b, c, w, h);
        if (p1 == null || p2 == null) continue;
        final x1 = p1.x * w, y1 = p1.y * h, x2 = p2.x * w, y2 = p2.y * h;
        final len = math.sqrt((x2 - x1) * (x2 - x1) + (y2 - y1) * (y2 - y1));
        if (len < math.min(w, h) * .1) continue;
        // Directions along a and b (perpendicular to their normals), made to agree.
        var dax = -a.s, day = a.c, dbx = -b.s, dby = b.c;
        if (dax * dbx + day * dby < 0) (dbx, dby) = (-dbx, -dby);
        for (final sign in const [1.0, -1.0]) {
          for (final r in ratios) {
            final (best, found) = _slideFourthSide(f, x1, y1, x2, y2, dax * sign, day * sign, dbx * sign, dby * sign, len * r);
            final p4 = NPoint((x1 + dax * sign * best) / w, (y1 + day * sign * best) / h), p3 = NPoint((x2 + dbx * sign * best) / w, (y2 + dby * sign * best) / h);
            if (p3.x < -.15 || p3.x > 1.15 || p3.y < -.15 || p3.y > 1.15 || p4.x < -.15 || p4.x > 1.15 || p4.y < -.15 || p4.y > 1.15) continue;
            final q = Quad.ordered([p1, p2, p3, p4]);
            final pts = q.points;
            var side = -1;
            for (var s = 0; s < 4; s++) {
              final e1 = pts[s], e2 = pts[(s + 1) % 4];
              if ((e1 == p3 && e2 == p4) || (e1 == p4 && e2 == p3)) side = s;
            }
            if (side >= 0) out.add(_Cand(q, 'complete', side, found));
          }
          // Round 11 #18: a carton, a card or a notebook seen at an angle has no paper aspect; the fourth side is
          // also searched freely along the rails (0.25–2.5 × the crossing side) for an edge or a region step.
          if (i < 5 && j < 5 && k < 5) {
            for (final d in _freeFourthSides(f, x1, y1, x2, y2, dax * sign, day * sign, dbx * sign, dby * sign, len)) {
              final p4 = NPoint((x1 + dax * sign * d) / w, (y1 + day * sign * d) / h), p3 = NPoint((x2 + dbx * sign * d) / w, (y2 + dby * sign * d) / h);
              if (p3.x < -.15 || p3.x > 1.15 || p3.y < -.15 || p3.y > 1.15 || p4.x < -.15 || p4.x > 1.15 || p4.y < -.15 || p4.y > 1.15) continue;
              final q = Quad.ordered([p1, p2, p3, p4]);
              final pts = q.points;
              var side = -1;
              for (var s = 0; s < 4; s++) {
                final e1 = pts[s], e2 = pts[(s + 1) % 4];
                if ((e1 == p3 && e2 == p4) || (e1 == p4 && e2 == p3)) side = s;
              }
              if (side >= 0) out.add(_Cand(q, 'complete-free', side, true));
            }
          }
        }
      }
    }
  }
}

/// Up to two positions (distance along the rails) of a fourth side anywhere from 0.25 to 2.5 × [len]: local maxima of
/// the share of 24 samples with an edge of the side's direction within ±2 px OR a region step across it (raw luma
/// ≥ 18 or a colour step ≥ 10 between 3 px inside and 3 px outside), at least 0.55, best first.
List<double> _freeFourthSides(_Frame f, double x1, double y1, double x2, double y2, double dax, double day, double dbx, double dby, double len) {
  final ca = f.chromaBlur, cb = f.chroma2Blur;
  final steps = <(double, double)>[];
  for (var d = .25 * len; d <= 2.5 * len; d += math.max(1.5, .05 * len)) {
    final ax = x1 + dax * d, ay = y1 + day * d, bx = x2 + dbx * d, by = y2 + dby * d;
    final sl = math.sqrt((bx - ax) * (bx - ax) + (by - ay) * (by - ay));
    if (sl < 4) continue;
    final nx = -(by - ay) / sl, ny = (bx - ax) / sl;
    final nDeg = ((math.atan2(ny, nx) * 180 / math.pi).round() + 180) % 180;
    // inward = back towards the crossing side
    final mx = (ax + bx) / 2, my = (ay + by) / 2, ix = (x1 + x2) / 2 - mx, iy = (y1 + y2) / 2 - my;
    final sgn = nx * ix + ny * iy >= 0 ? 1.0 : -1.0;
    var hit = 0, n = 0;
    for (var k = 0; k < 24; k++) {
      final t = .06 + .88 * k / 23, x = ax + (bx - ax) * t, y = ay + (by - ay) * t;
      if (!f.inside(x, y)) continue;
      n++;
      var edge = false;
      for (var o = -2; o <= 2 && !edge; o++) {
        final i = f.idx(x + nx * o, y + ny * o);
        if (f.g.edge[i] == 1 && _angDiff(f.g.angle[i], nDeg) <= 25) edge = true;
      }
      if (!edge) {
        final xi = x + nx * 3 * sgn, yi = y + ny * 3 * sgn, xo = x - nx * 3 * sgn, yo = y - ny * 3 * sgn;
        if (f.inside(xi, yi) && f.inside(xo, yo)) {
          final qi = f.idx(xi, yi), qo = f.idx(xo, yo);
          final dl = (f.rawBlur[qi] - f.rawBlur[qo]).abs();
          final dc = ca == null || cb == null ? 0.0 : f.chromaStep(ca[qi].toDouble(), ca[qo].toDouble(), cb[qi].toDouble(), cb[qo].toDouble());
          edge = dl >= 18 || dc >= 10;
        }
      }
      if (edge) hit++;
    }
    if (n >= 8) steps.add((d, hit / n));
  }
  final peaks = <(double, double)>[];
  for (var i = 0; i < steps.length; i++) {
    final v = steps[i].$2;
    if (v < .55) continue;
    if ((i > 0 && steps[i - 1].$2 > v) || (i + 1 < steps.length && steps[i + 1].$2 >= v)) continue;
    peaks.add(steps[i]);
  }
  peaks.sort((a, b) => b.$2.compareTo(a.$2));
  return [for (final p in peaks.take(2)) p.$1];
}

/// The distance along the two rails at which the fourth side has the most edge support within ±20 % of the
/// prior [d0], and whether any position had support; [d0] itself when nothing there looks like an edge.
(double, bool) _slideFourthSide(_Frame f, double x1, double y1, double x2, double y2, double dax, double day, double dbx, double dby, double d0) {
  var best = d0, bestSupport = .2, found = false;
  for (var k = -4; k <= 4; k++) {
    final d = d0 * (1 + .05 * k);
    final ax = x1 + dax * d, ay = y1 + day * d, bx = x2 + dbx * d, by = y2 + dby * d;
    final len = math.sqrt((bx - ax) * (bx - ax) + (by - ay) * (by - ay));
    if (len < 4) continue;
    final nx = -(by - ay) / len, ny = (bx - ax) / len;
    final nDeg = ((math.atan2(ny, nx) * 180 / math.pi).round() + 180) % 180;
    var hit = 0, n = 0;
    for (var s = 0; s < 24; s++) {
      final t = .06 + .88 * s / 23, x = ax + (bx - ax) * t, y = ay + (by - ay) * t;
      if (!f.inside(x, y)) continue;
      n++;
      for (var o = -2; o <= 2; o++) {
        final i = f.idx(x + nx * o, y + ny * o);
        if (f.g.edge[i] == 1 && _angDiff(f.g.angle[i], nDeg) <= 25) {
          hit++;
          break;
        }
      }
    }
    if (n < 8) continue;
    final support = hit / n - .02 * k.abs(); // prefer the prior when support ties
    if (support > bestSupport) (best, bestSupport, found) = (d, support, true);
  }
  return (best, found);
}

/// Blob candidates: three segmentations (Otsu on the flattened luma, Otsu on paperness, brighter than the local
/// mean) → the 3 largest components each → convex hull → the 4 most significant hull corners AND the minimum-area
/// rotated rectangle.
void _blobQuads(_Frame f, List<_Cand> out) {
  final w = f.w, h = f.h;
  // Blobs are labelled on every second pixel of frames over 60 k px (round 11: six segmentations instead of three;
  // their outlines are approximate anyway and get snapped onto lines at full resolution, [_snapQuads]).
  final k = w * h > 60000 ? 2 : 1, kw = w ~/ k, kh = h ~/ k;
  for (final (name, full) in _masks(f)) {
    final mask = k == 1 ? full : Uint8List(kw * kh);
    if (k > 1) {
      for (var y = 0; y < kh; y++) {
        for (var x = 0; x < kw; x++) {
          mask[y * kw + x] = full[(y * k) * w + x * k];
        }
      }
    }
    for (final blob in _components(mask, kw, kh)) {
      final hull = _hull(blob);
      if (hull.length < 4) continue;
      NPoint np((double, double) p) => NPoint((p.$1 * k + .5 * k) / w, (p.$2 * k + .5 * k) / h);
      final corners = _fourCorners(hull);
      if (corners != null) out.add(_Cand(Quad.ordered([for (final p in corners) np(p)]), 'blob-$name'));
      final rect = _minAreaRect(hull);
      if (rect != null) out.add(_Cand(Quad.ordered([for (final p in rect) np(p)]), 'rect-$name'));
    }
  }
}

/// The segmentations [_blobQuads] takes blobs from, by name.
List<(String, Uint8List)> _masks(_Frame f) {
  final w = f.w, h = f.h, n = w * h;
  final masks = <(String, Uint8List)>[];
  final tFlat = otsuThreshold(f.blur), tPaper = otsuThreshold(f.paper);
  final m1 = Uint8List(n), m2 = Uint8List(n), m3 = Uint8List(n);
  // Local mean of the flattened luma over a window of 1/6 of the frame (integral image).
  final ww = w + 1;
  final integral = Int32List(ww * (h + 1));
  for (var y = 0; y < h; y++) {
    var row = 0;
    for (var x = 0; x < w; x++) {
      row += f.blur[y * w + x];
      integral[(y + 1) * ww + x + 1] = integral[y * ww + x + 1] + row;
    }
  }
  final r = math.max(8, math.min(w, h) ~/ 6);
  for (var y = 0; y < h; y++) {
    final y0 = math.max(0, y - r), y1 = math.min(h - 1, y + r);
    for (var x = 0; x < w; x++) {
      final i = y * w + x;
      m1[i] = f.blur[i] > tFlat ? 1 : 0;
      m2[i] = f.paper[i] > tPaper ? 1 : 0;
      final x0 = math.max(0, x - r), x1 = math.min(w - 1, x + r);
      final cnt = (x1 - x0 + 1) * (y1 - y0 + 1);
      final sum = integral[(y1 + 1) * ww + x1 + 1] - integral[y0 * ww + x1 + 1] - integral[(y1 + 1) * ww + x0] + integral[y0 * ww + x0];
      m3[i] = f.blur[i] * cnt > sum * 1.01 ? 1 : 0;
    }
  }
  masks.addAll([('otsu', m1), ('paper', m2), ('local', m3)]);
  // Round 11 #18: three segmentations that do not assume a bright interior. "dark": the darker side of the same Otsu
  // split (a dark or coloured object on a light desk, which the bright masks only see as a hole in the desk);
  // "colour": more coloured than the Otsu split of the colourfulness (a carton on a neutral desk); "bg": unlike all
  // four frame borders (the desk reaches the frame's edges, the object does not; [_unlikeBorder]).
  final m4 = Uint8List(n);
  for (var i = 0; i < n; i++) {
    m4[i] = f.blur[i] <= tFlat ? 1 : 0;
  }
  masks.add(('dark', m4));
  final cf = f.colourfulness;
  if (cf != null) {
    final tc = otsuThreshold(cf);
    if (tc >= 8) masks.add(('colour', Uint8List.fromList([for (var i = 0; i < n; i++) cf[i] > tc ? 1 : 0])));
  }
  final bg = _unlikeBorder(f);
  if (bg != null) masks.add(('bg', bg));
  return masks;
}

/// Pixels unlike every frame border (round 11 #18): per border a model = the median raw luma and chroma of a
/// band 4 % deep along it (raw: the flattening lifts a dark desk towards the paper); a pixel's distance = its
/// smallest distance to the four models (|Δluma| + 1.2 × the chroma pair's L1 distance); the mask = distances above
/// their Otsu split. Null when the split is not a real one (a frame of one surface) or covers more than 70 % of the
/// frame.
Uint8List? _unlikeBorder(_Frame f) {
  final w = f.w, h = f.h, n = w * h;
  final ca = f.chromaBlur ?? f.chroma, cb = f.chroma2Blur ?? f.chroma2;
  final bw = math.max(2, (w * .04).round()), bh = math.max(2, (h * .04).round());
  final models = <List<double>>[];
  for (final (x0, y0, x1, y1) in [(0, 0, w, bh), (0, h - bh, w, h), (0, 0, bw, h), (w - bw, 0, w, h)]) {
    final l = <double>[], a = <double>[], b = <double>[];
    for (var y = y0; y < y1; y += 2) {
      for (var x = x0; x < x1; x += 2) {
        final i = y * w + x;
        l.add(f.rawBlur[i].toDouble());
        if (ca != null) a.add(ca[i].toDouble());
        if (cb != null) b.add(cb[i].toDouble());
      }
    }
    models.add([_median(l), a.isEmpty ? 128 : _median(a), b.isEmpty ? 128 : _median(b)]);
  }
  final d = Uint8List(n);
  for (var i = 0; i < n; i++) {
    final l = f.rawBlur[i].toDouble(), a = ca == null ? 128.0 : ca[i].toDouble(), b = cb == null ? 128.0 : cb[i].toDouble();
    var best = double.infinity;
    for (final m in models) {
      best = math.min(best, (l - m[0]).abs() + 1.2 * ((a - m[1]).abs() + (b - m[2]).abs()));
    }
    d[i] = best.round().clamp(0, 255);
  }
  final t = otsuThreshold(d);
  if (t < 12) return null;
  var on = 0;
  final mask = Uint8List(n);
  for (var i = 0; i < n; i++) {
    if (d[i] > t) {
      mask[i] = 1;
      on++;
    }
  }
  return on > n * .7 ? null : mask;
}

/// Round 11 #18, segmentation + geometry: a blob's outline is only as straight as the blob (a spiral binding, a
/// transparent sleeve, coloured print cut out of a "paper" mask or a side face bends its hull), so each blob
/// candidate also comes snapped: every side moves to the strongest straight edge near it ([_localLine]),
/// corners where the (snapped or kept) sides meet.
void _snapQuads(_Frame f, List<_Cand> out) {
  final n0 = out.length;
  for (var k = 0; k < n0; k++) {
    final c = out[k];
    if (!c.source.startsWith('blob') || !_geometryOk(c.q, f)) continue;
    final p = [for (final n in c.q.points) (x: n.x * f.w, y: n.y * f.h)];
    final sides = <({double px, double py, double dx, double dy})>[];
    var moved = false;
    for (var i = 0; i < 4; i++) {
      final a = p[i], b = p[(i + 1) % 4];
      final len = math.sqrt((b.x - a.x) * (b.x - a.x) + (b.y - a.y) * (b.y - a.y));
      if (len < 4) break;
      final l = _localLine(f, a, b);
      if (l == null) {
        sides.add((px: a.x, py: a.y, dx: (b.x - a.x) / len, dy: (b.y - a.y) / len));
      } else {
        sides.add(l);
        moved = true;
      }
    }
    if (!moved || sides.length < 4) continue;
    final pts = <NPoint>[];
    for (var i = 0; i < 4; i++) {
      final l1 = sides[(i + 3) % 4], l2 = sides[i];
      final det = l1.dx * l2.dy - l1.dy * l2.dx;
      if (det.abs() < 1e-6) break;
      final t = ((l2.px - l1.px) * l2.dy - (l2.py - l1.py) * l2.dx) / det;
      pts.add(NPoint((l1.px + l1.dx * t) / f.w, (l1.py + l1.dy * t) / f.h));
    }
    if (pts.length == 4) out.add(_Cand(Quad.ordered(pts), 'snap-${c.source}'));
  }
}

/// The strongest straight edge near side a → b (pixels): a small Hough transform over the band within 4 % of the
/// diagonal of the side (the middle 90 % of its length), orientations within ±10° of it, fed by edge pixels of about
/// the side's direction weighted 1–4 by their strength over their tile's threshold. Null unless the peak holds at
/// least 0.35 × the side's length in votes. As a point and a unit direction.
({double px, double py, double dx, double dy})? _localLine(_Frame f, ({double x, double y}) a, ({double x, double y}) b) {
  final len = math.sqrt((b.x - a.x) * (b.x - a.x) + (b.y - a.y) * (b.y - a.y));
  if (len < 8) return null;
  final ux = (b.x - a.x) / len, uy = (b.y - a.y) / len, nx = -uy, ny = ux;
  final mx = (a.x + b.x) / 2, my = (a.y + b.y) / 2;
  final reach = math.max(3, (f.diag * .04).round()), nr = 2 * reach + 1;
  final phi = math.atan2(ny, nx);
  final nDeg = ((phi * 180 / math.pi).round() + 360) % 180;
  const nd = 21; // −10..10 degrees
  final cs = Float64List(nd), sn = Float64List(nd);
  for (var k = 0; k < nd; k++) {
    final t = phi + (k - 10) * math.pi / 180;
    cs[k] = math.cos(t);
    sn[k] = math.sin(t);
  }
  final acc = Int32List(nd * nr);
  final half = len * .45;
  for (var t = -half; t <= half; t += 1) {
    for (var o = -reach; o <= reach; o++) {
      final x = mx + ux * t + nx * o, y = my + uy * t + ny * o;
      if (!f.inside(x, y)) continue;
      final i = f.idx(x, y);
      if (f.g.edge[i] == 0 || _angDiff(f.g.angle[i], nDeg) > 15) continue;
      final wgt = (f.g.mag[i] ~/ math.max(1, f.g.thr[(i ~/ f.w ~/ 32) * f.g.tiles + (i % f.w) ~/ 32])).clamp(1, 4);
      final px = (i % f.w) - mx, py = (i ~/ f.w) - my;
      for (var k = 0; k < nd; k++) {
        final r = (px * cs[k] + py * sn[k]).round() + reach;
        if (r >= 0 && r < nr) acc[k * nr + r] += wgt;
      }
    }
  }
  var best = 0, bk = 0, br = 0;
  for (var k = 0; k < nd; k++) {
    for (var r = 0; r < nr; r++) {
      if (acc[k * nr + r] > best) (best, bk, br) = (acc[k * nr + r], k, r);
    }
  }
  if (best < .35 * len) return null;
  final c = cs[bk], s = sn[bk], rho = (br - reach).toDouble();
  return (px: mx + c * rho, py: my + s * rho, dx: -s, dy: c);
}

/// Outline points (each row's leftmost and rightmost pixel) of the (up to 3) largest 4-connected components of [mask]
/// that cover 2–98 % of the frame.
List<List<(double, double)>> _components(Uint8List mask, int w, int h) {
  final label = Int32List(w * h);
  final sizes = <int>[0];
  final stack = Int32List(w * h);
  var next = 1;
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
    sizes.add(size);
    next++;
  }
  final order = [for (var l = 1; l < sizes.length; l++) l]..sort((a, b) => sizes[b].compareTo(sizes[a]));
  final keep = [
    for (final l in order.take(3))
      if (sizes[l] / (w * h) >= .02 && sizes[l] / (w * h) <= .98) l,
  ];
  if (keep.isEmpty) return const [];
  // The convex hull only needs each row's leftmost and rightmost pixel (one pass for all kept components, round 11:
  // was every boundary pixel, one pass per component).
  final lo = Int32List(keep.length * h)..fillRange(0, keep.length * h, w), hi = Int32List(keep.length * h)..fillRange(0, keep.length * h, -1);
  for (var y = 0; y < h; y++) {
    final row = y * w;
    for (var x = 0; x < w; x++) {
      final l = label[row + x];
      if (l == 0) continue;
      final k = keep.indexOf(l);
      if (k < 0) continue;
      if (x < lo[k * h + y]) lo[k * h + y] = x;
      if (x > hi[k * h + y]) hi[k * h + y] = x;
    }
  }
  return [
    for (var k = 0; k < keep.length; k++)
      [
        for (var y = 0; y < h; y++)
          if (hi[k * h + y] >= 0) ...[(lo[k * h + y].toDouble(), y.toDouble()), (hi[k * h + y].toDouble(), y.toDouble())],
      ],
  ];
}

/// Convex hull (Andrew's monotone chain), counter-clockwise in image coordinates.
List<(double, double)> _hull(List<(double, double)> pts) {
  if (pts.length < 3) return pts;
  final p = [...pts]..sort((a, b) => a.$1 != b.$1 ? a.$1.compareTo(b.$1) : a.$2.compareTo(b.$2));
  double cross((double, double) o, (double, double) a, (double, double) b) => (a.$1 - o.$1) * (b.$2 - o.$2) - (a.$2 - o.$2) * (b.$1 - o.$1);
  final lower = <(double, double)>[], upper = <(double, double)>[];
  for (final q in p) {
    while (lower.length >= 2 && cross(lower[lower.length - 2], lower.last, q) <= 0) {
      lower.removeLast();
    }
    lower.add(q);
  }
  for (final q in p.reversed) {
    while (upper.length >= 2 && cross(upper[upper.length - 2], upper.last, q) <= 0) {
      upper.removeLast();
    }
    upper.add(q);
  }
  return [...lower.sublist(0, lower.length - 1), ...upper.sublist(0, upper.length - 1)];
}

/// The four most significant corners of a convex polygon: vertices are dropped one at a time, always the one
/// whose triangle with its neighbours is smallest (Visvalingam–Whyatt), until four remain.
List<(double, double)>? _fourCorners(List<(double, double)> hull) {
  final v = [...hull];
  while (v.length > 4) {
    var worst = 0, worstArea = double.infinity;
    for (var i = 0; i < v.length; i++) {
      final a = v[(i + v.length - 1) % v.length], b = v[i], c = v[(i + 1) % v.length];
      final area = ((b.$1 - a.$1) * (c.$2 - a.$2) - (b.$2 - a.$2) * (c.$1 - a.$1)).abs();
      if (area < worstArea) (worst, worstArea) = (i, area);
    }
    v.removeAt(worst);
  }
  return v.length == 4 ? v : null;
}

/// Minimum-area rectangle around a convex polygon (one side is always flush with a hull edge).
List<(double, double)>? _minAreaRect(List<(double, double)> hull) {
  List<(double, double)>? best;
  var bestArea = double.infinity;
  for (var i = 0; i < hull.length; i++) {
    final a = hull[i], b = hull[(i + 1) % hull.length];
    final len = math.sqrt((b.$1 - a.$1) * (b.$1 - a.$1) + (b.$2 - a.$2) * (b.$2 - a.$2));
    if (len < 1e-6) continue;
    final ux = (b.$1 - a.$1) / len, uy = (b.$2 - a.$2) / len;
    var lo1 = double.infinity, hi1 = -double.infinity, lo2 = double.infinity, hi2 = -double.infinity;
    for (final p in hull) {
      final d1 = p.$1 * ux + p.$2 * uy, d2 = -p.$1 * uy + p.$2 * ux;
      lo1 = math.min(lo1, d1);
      hi1 = math.max(hi1, d1);
      lo2 = math.min(lo2, d2);
      hi2 = math.max(hi2, d2);
    }
    final area = (hi1 - lo1) * (hi2 - lo2);
    if (area < bestArea) {
      bestArea = area;
      (double, double) at(double d1, double d2) => (d1 * ux - d2 * uy, d1 * uy + d2 * ux);
      best = [at(lo1, lo2), at(hi1, lo2), at(hi1, hi2), at(lo1, hi2)];
    }
  }
  return best;
}

// ───────────────────────────────────────────── scoring ─────────────────────────────────────────────

double _median(List<double> v) {
  if (v.isEmpty) return double.nan;
  v.sort();
  return v[v.length ~/ 2];
}

/// Evidence for one side of a quad: edge inliers of the side's line on the local-threshold map (consistent
/// in/out step counts fully, a bare edge half), inliers near each end (for the corners), and the difference
/// between a ring just outside and just inside (flattened luma, chroma, texture).
class _Side {
  double support = .5, contrast = .5, startSupport = .5, endSupport = .5, lumaStep = 0;
  double inkOut = 0; // share of the outside that looks like ink on paper: the page goes on beyond this side
  double overrunStart = 0, overrunEnd = 0; // edge inliers on the side's line beyond each end: not a corner there
  double crossing = 0; // share of samples with an edge running across the side just INSIDE it (the side cuts clutter or text)
  double lumIn = -1, lumOut = -1, texIn = -1, texOut = -1, rawIn = -1, rawOut = -1; // ring medians (debug)
  double inkRing = 0; // share of the outside ring that is ink on paper (text rows: the "textured outside" is still page)
  bool seen = false;
  bool border = false; // the side runs along the frame border: nothing is known about its outside
}

/// Share of sample points between two pixel points that have an edge of about the right direction within ±2 px.
/// null when fewer than 6 samples lie inside the frame.
double? _lineSupport(_Frame f, double x1, double y1, double x2, double y2, int nDeg, {int k = 12}) {
  var hit = 0, n = 0;
  final nx = math.cos(nDeg * math.pi / 180), ny = math.sin(nDeg * math.pi / 180);
  for (var j = 0; j < k; j++) {
    final t = (j + .5) / k, x = x1 + (x2 - x1) * t, y = y1 + (y2 - y1) * t;
    if (!f.inside(x, y)) continue;
    n++;
    for (var o = -2; o <= 2; o++) {
      final q = f.idx(x + nx * o, y + ny * o);
      if (f.g.edge[q] == 1 && _angDiff(f.g.angle[q], nDeg) <= 25) {
        hit++;
        break;
      }
    }
  }
  return n < 6 ? null : hit / n;
}

/// Hard geometry gate: convex, corners within 15 % outside the frame, not tiny, not too narrow, corner angles
/// 60–120°, area at least [DetectOptions.minArea] of the visible frame.
bool _geometryOk(Quad q, _Frame f) {
  if (!q.isConvex) return false;
  for (final p in q.points) {
    if (p.x < -.15 || p.x > 1.15 || p.y < -.15 || p.y > 1.15) return false;
  }
  final area = q.area;
  if (area < f.o.minArea * f.visible.area || area > 1.3) return false;
  final p = [for (final n in q.points) (x: n.x * f.w, y: n.y * f.h)];
  final sides = <double>[];
  for (var i = 0; i < 4; i++) {
    final a = p[i], b = p[(i + 1) % 4];
    sides.add(math.sqrt((a.x - b.x) * (a.x - b.x) + (a.y - b.y) * (a.y - b.y)));
  }
  if (sides.reduce(math.min) < math.min(f.w, f.h) * .08) return false;
  final wAvg = (sides[0] + sides[2]) / 2, hAvg = (sides[1] + sides[3]) / 2;
  if (math.max(wAvg, hAvg) / math.min(wAvg, hAvg) > f.o.maxAspect) return false;
  for (var i = 0; i < 4; i++) {
    final a = p[(i + 3) % 4], b = p[i], c = p[(i + 1) % 4];
    final v1x = a.x - b.x, v1y = a.y - b.y, v2x = c.x - b.x, v2y = c.y - b.y;
    final cos = (v1x * v2x + v1y * v2y) / (math.sqrt(v1x * v1x + v1y * v1y) * math.sqrt(v2x * v2x + v2y * v2y));
    final deg = math.acos(cos.clamp(-1.0, 1.0)) * 180 / math.pi;
    if (deg < 60 || deg > 120) return false;
  }
  return true;
}

_Side _sideEvidence(_Frame f, List<({double x, double y})> p, int i, double cx, double cy, double paperRef) {
  final s = _Side();
  final a = p[i], b = p[(i + 1) % 4];
  final len = math.sqrt((b.x - a.x) * (b.x - a.x) + (b.y - a.y) * (b.y - a.y));
  if (len < 4) return s;
  var nx = -(b.y - a.y) / len, ny = (b.x - a.x) / len;
  if ((cx - a.x) * nx + (cy - a.y) * ny < 0) (nx, ny) = (-nx, -ny); // inwards
  final nDeg = ((math.atan2(ny, nx) * 180 / math.pi).round() + 180) % 180;
  final ring = math.max(3.0, f.diag * .03), loose = math.max(4, (f.diag * .025).round());
  const k = 32;
  final found = List<bool>.filled(k, false), nearby = List<bool>.filled(k, false), diffs = Float64List(k), ts = Float64List(k), xs = Float64List(k), ys = Float64List(k);
  var n = 0;
  final lumIn = <double>[], lumOut = <double>[], chIn = <double>[], chOut = <double>[], c2In = <double>[], c2Out = <double>[], txIn = <double>[], txOut = <double>[], rwIn = <double>[], rwOut = <double>[];
  var crossing = 0, inkRing = 0;
  for (var j = 0; j < k; j++) {
    final t = .05 + .9 * j / (k - 1), x = a.x + (b.x - a.x) * t, y = a.y + (b.y - a.y) * t;
    if (!f.inside(x, y)) continue;
    var hit = false, across = false, near = false;
    for (var o = -2; o <= 2; o++) {
      final q = f.idx(x + nx * o, y + ny * o);
      if (f.g.edge[q] == 1 && _angDiff(f.g.angle[q], nDeg) <= 25) hit = true;
    }
    if (!hit) {
      for (var o = 3; o <= loose && !near; o++) {
        for (final sg in const [1, -1]) {
          final q = f.idx(x + nx * o * sg, y + ny * o * sg);
          if (f.g.edge[q] == 1 && _angDiff(f.g.angle[q], nDeg) <= 25) near = true;
        }
      }
    }
    // Edges running across the side 3-5 px INSIDE it: a real page side has paper there (wood grain or cables
    // outside stop at the paper); a side through text or desk clutter has across-edges on both sides.
    for (var o = 3; o <= 5 && !across; o++) {
      final q = f.idx(x + nx * o, y + ny * o);
      if (f.g.edge[q] == 1 && _angDiff(f.g.angle[q], nDeg) >= 65) across = true;
    }
    found[n] = hit;
    nearby[n] = near;
    if (across) crossing++;
    diffs[n] = f.flat[f.idx(x + nx * 3, y + ny * 3)] - f.flat[f.idx(x - nx * 3, y - ny * 3)].toDouble();
    ts[n] = t;
    xs[n] = x;
    ys[n] = y;
    n++;
    final xi = x + nx * ring, yi = y + ny * ring, xo = x - nx * ring, yo = y - ny * ring;
    if (f.inside(xi, yi)) {
      final q = f.idx(xi, yi);
      lumIn.add(f.flat[q].toDouble());
      txIn.add(f.tex[q].toDouble());
      rwIn.add(f.rawBlur[q].toDouble());
      if (f.chroma != null) chIn.add(f.chroma![q].toDouble());
      if (f.chroma2 != null) c2In.add(f.chroma2![q].toDouble());
    }
    if (f.inside(xo, yo)) {
      final q = f.idx(xo, yo);
      lumOut.add(f.flat[q].toDouble());
      txOut.add(f.tex[q].toDouble());
      rwOut.add(f.rawBlur[q].toDouble());
      if (f.chroma != null) chOut.add(f.chroma![q].toDouble());
      if (f.chroma2 != null) c2Out.add(f.chroma2![q].toDouble());
      if (f.inkLike(q, paperRef)) inkRing++;
    }
  }
  if (n < k * .3) {
    // Mostly outside the frame: nothing known either way, except what lies just inside it (the desk-to-frame rule
    // in [_score]: the owner's notebook, an outline out to the frame edge over the dark wood beside the cover).
    for (var j = 0; j < k; j++) {
      final t = .05 + .9 * j / (k - 1), xi = a.x + (b.x - a.x) * t + nx * ring, yi = a.y + (b.y - a.y) * t + ny * ring;
      if (!f.inside(xi, yi)) continue;
      lumIn.add(f.flat[f.idx(xi, yi)].toDouble());
      rwIn.add(f.rawBlur[f.idx(xi, yi)].toDouble());
    }
    if (lumIn.length >= 4) {
      s.lumIn = _median(lumIn);
      s.rawIn = _median(rwIn);
    }
    return s;
  }
  s.seen = true;
  s.border = lumOut.length < 4; // the outside ring is off the frame
  s.crossing = crossing / n;
  if (lumOut.isNotEmpty) s.inkRing = inkRing / lumOut.length;
  // Ink on paper beyond the side (text, a rule, as bright as the page's paper): the page continues there.
  // Several distances, because a side along a text row sees one row phase at any one distance.
  {
    final ref = paperRef;
    var ink = 0, seen = 0;
    for (var j = 0; j < n; j++) {
      var any = false, inFrame = false;
      for (final m in const [.5, 1.0, 1.5, 2.0, 2.5]) {
        final xm = xs[j] - nx * ring * m, ym = ys[j] - ny * ring * m;
        if (!f.inside(xm, ym)) break;
        inFrame = true;
        if (f.inkLike(f.idx(xm, ym), ref)) {
          any = true;
          break;
        }
      }
      if (inFrame) seen++;
      if (any) ink++;
    }
    if (seen >= 6) s.inkOut = ink / seen;
  }
  s.lumIn = lumIn.isEmpty ? -1 : _median([...lumIn]);
  s.lumOut = lumOut.isEmpty ? -1 : _median([...lumOut]);
  s.rawIn = rwIn.isEmpty ? -1 : _median([...rwIn]);
  s.rawOut = rwOut.isEmpty ? -1 : _median([...rwOut]);
  s.texIn = txIn.isEmpty ? -1 : _median([...txIn]);
  s.texOut = txOut.isEmpty ? -1 : _median([...txOut]);
  // The side's line continued 4-16 % of its length past each end.
  final ux = (b.x - a.x) / len, uy = (b.y - a.y) / len;
  s.overrunStart = _lineSupport(f, a.x - ux * len * .16, a.y - uy * len * .16, a.x - ux * len * .04, a.y - uy * len * .04, nDeg) ?? 0;
  s.overrunEnd = _lineSupport(f, b.x + ux * len * .04, b.y + uy * len * .04, b.x + ux * len * .16, b.y + uy * len * .16, nDeg) ?? 0;
  var pos = 0, neg = 0;
  for (var j = 0; j < n; j++) {
    if (diffs[j] >= 4) pos++;
    if (diffs[j] <= -4) neg++;
  }
  final sign = pos >= neg ? 1 : -1;
  var sum = 0.0, startSum = 0.0, endSum = 0.0, startN = 0, endN = 0;
  for (var j = 0; j < n; j++) {
    final consistent = diffs[j].abs() >= 4 && diffs[j].sign == sign;
    final v = found[j] ? (consistent ? 1.0 : .5) : (nearby[j] ? .7 : 0.0);
    sum += v;
    if (ts[j] < .3) {
      startSum += v;
      startN++;
    }
    if (ts[j] > .7) {
      endSum += v;
      endN++;
    }
  }
  s.support = sum / n;
  s.startSupport = startN == 0 ? .5 : startSum / startN;
  s.endSupport = endN == 0 ? .5 : endSum / endN;
  if (lumIn.length >= 4 && lumOut.length >= 4) {
    final luma = _median(lumIn) - _median(lumOut);
    s.lumaStep = luma;
    // The flattening equalises a light desk with the paper (both become the local background): the raw luma
    // keeps that 10-20 level step, at a lower weight because it also carries shading.
    final raw = s.texIn <= 12 && s.texOut <= 12 ? (s.rawIn - s.rawOut).abs() : 0.0;
    final chroma = chIn.length >= 4 && chOut.length >= 4
        ? f.chromaStep(_median(chIn), _median(chOut), c2In.length >= 4 ? _median(c2In) : 0, c2Out.length >= 4 ? _median(c2Out) : 0)
        : 0.0;
    // Texture outside vs smooth inside says "desk out, paper in" only when the textured outside is not ink on
    // paper (a text row beyond a side that runs through the page's margin).
    final texture = math.max(0.0, _median(txOut) - _median(txIn)) * (1 - s.inkRing / .3).clamp(0.0, 1.0);
    // A flattened step with no raw step at all under it (or one the other way) is the flattening's own halo around
    // a bright object on a dark desk (the background estimate dips next to it), not a page edge.
    final confirmed = s.rawIn < 0 || s.rawOut < 0 ? 1.0 : (((s.rawIn - s.rawOut) * luma.sign) / 2).clamp(0.0, 1.0);
    // Ink just inside and smooth paper as bright as the page's just outside: the side runs along a text row or a
    // heading inside the page (its top margin beyond), and that step is the text's, not the page's edge.
    final textEdge = luma < 0 && s.texIn > 12 && s.texOut <= 12 && s.rawOut >= .95 * paperRef;
    s.contrast = [textEdge ? 0.0 : luma.abs() / 30 * confirmed, raw / 40, chroma / 14, texture / 6].reduce(math.max).clamp(0.0, 1.0);
  }
  return s;
}

/// Mean of the known (≥ 0) cells of a [g] × [g] grid within ±[r] cells of each cell, −1 where none is known.
Float64List _gridMean(Float64List grid, int g, int r) {
  final out = Float64List(g * g);
  for (var j = 0; j < g; j++) {
    for (var i = 0; i < g; i++) {
      var s = 0.0, n = 0;
      for (var jj = math.max(0, j - r); jj <= math.min(g - 1, j + r); jj++) {
        for (var ii = math.max(0, i - r); ii <= math.min(g - 1, i + r); ii++) {
          final v = grid[jj * g + ii];
          if (v < 0) continue;
          s += v;
          n++;
        }
      }
      out[j * g + i] = n == 0 ? -1 : s / n;
    }
  }
  return out;
}

/// Metric width / height of the page from its outline (Zhang & He 2007; same maths as scan_processing's
/// pageAspect, kept here so the scorer has no dependency on the processing stage). Null when not computable.
double? _metricAspect(Quad q, int w, int h) {
  List<double> m(NPoint p) => [p.x * (w - 1), p.y * (h - 1), 1];
  List<double> cross(List<double> a, List<double> b) => [a[1] * b[2] - a[2] * b[1], a[2] * b[0] - a[0] * b[2], a[0] * b[1] - a[1] * b[0]];
  double dot(List<double> a, List<double> b) => a[0] * b[0] + a[1] * b[1] + a[2] * b[2];
  final m1 = m(q.tl), m2 = m(q.tr), m3 = m(q.bl), m4 = m(q.br);
  final k2 = dot(cross(m1, m4), m3) / dot(cross(m2, m4), m3);
  final k3 = dot(cross(m1, m4), m2) / dot(cross(m3, m4), m2);
  final n2 = [for (var i = 0; i < 3; i++) k2 * m2[i] - m1[i]];
  final n3 = [for (var i = 0; i < 3; i++) k3 * m3[i] - m1[i]];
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

/// Cheap pre-score: soft-min over the sides of the edge inliers along each (completed side 0.5, unseen 0.45).
double _quickSupport(_Frame f, _Cand cand) {
  final p = [for (final n in cand.q.points) (x: n.x * f.w, y: n.y * f.h)];
  var sum = 0.0, min = 1.0;
  for (var i = 0; i < 4; i++) {
    final a = p[i], b = p[(i + 1) % 4];
    final nDeg = ((math.atan2(b.x - a.x, -(b.y - a.y)) * 180 / math.pi).round() + 360) % 180;
    final sup = i == cand.completed ? .5 : (_lineSupport(f, a.x + (b.x - a.x) * .05, a.y + (b.y - a.y) * .05, a.x + (b.x - a.x) * .95, a.y + (b.y - a.y) * .95, nDeg, k: 24) ?? .45);
    sum += sup;
    min = math.min(min, sup);
  }
  final mean = sum / 4;
  return mean - .5 * (mean - min);
}

/// 0..1 plausibility of [cand] as the document in this frame, with every term (null = rejected by geometry).
///
/// Terms: `sides` = soft-min over the four sides of (0.6 × edge inliers of the side's line + 0.4 × outside-vs-
/// inside difference); `interior` = 1 − dark-pixel share penalty − penalty for region boundaries (strong lines
/// with a luma step, not thin rules) crossing the interior; `text` = ink arranged in rows parallel to the top side
/// (0.5 for a blank page); `corner` = inliers near each corner on both sides; `geometry` = right-ish corner angles
/// and a metric aspect near a paper ratio; `fill` = covers at least a quarter of the visible frame. Combined as the
/// weighted mean minus half its distance to the weaker of `sides` and `interior`, so one invisible side does not
/// veto a page whose other cues are strong, but a quad that is bright and big yet full of clutter cannot win.
Detection? _score(_Frame f, _Cand cand) {
  final q = cand.q;
  if (!_geometryOk(q, f)) return null;
  final w = f.w, h = f.h;
  final p = [for (final n in q.points) (x: n.x * w, y: n.y * h)];
  final cx = p.fold(0.0, (s, e) => s + e.x) / 4, cy = p.fold(0.0, (s, e) => s + e.y) / 4;

  // Interior: a grid of samples through the homography, 5 % inside the outline.
  final hm = Homography.of(q);
  const g = 20;
  final lum = <double>[], raw = <double>[];
  final rowInk = List<int>.filled(g, 0), rowN = List<int>.filled(g, 0), colInk = List<int>.filled(g, 0);
  final samples = <(int, int, double, int)>[]; // (row, column, flattened luma, pixel index)
  final grid = Float64List(g * g)..fillRange(0, g * g, -1);
  for (var j = 0; j < g; j++) {
    for (var i = 0; i < g; i++) {
      final m = hm.map(.05 + .9 * (i + .5) / g, .05 + .9 * (j + .5) / g);
      final x = m.x * w, y = m.y * h;
      if (!f.inside(x, y)) continue;
      final q = f.idx(x, y), v = f.flat[q].toDouble();
      lum.add(v);
      raw.add(f.rawBlur[q].toDouble());
      samples.add((j, i, v, q));
      grid[j * g + i] = v;
    }
  }
  var interior = .5, text = .5, layout = .5, paperRef = 255.0;
  if (lum.length >= 20) {
    // Dark = below half the paper level (the 75th percentile: text and photos are a minority of a page; a quad
    // that is half desk would make the desk its own median and see nothing dark).
    final paper = ([...lum]..sort())[(lum.length * .75).floor()];
    paperRef = ([...raw]..sort())[(raw.length * .75).floor()]; // the page's paper level (raw luma)
    final localMean = _gridMean(grid, g, 2);
    var dark = 0;
    for (final (j, i, v, q) in samples) {
      // Rows run along the text lines: the quad's u axis upright, its v axis in a sideways (sensor) frame.
      final (row, col) = f.turned ? (i, j) : (j, i);
      rowN[row]++;
      // Round 11 #17: dark against the surface around it (the mean sample within a quarter of the outline, at most
      // the paper level, at least 0.6 × it): a cast shadow over half a carton or a page is not "dark", the desk or a
      // keyboard in a page-plus-desk outline still is.
      final local = localMean[j * g + i];
      if (v < .5 * math.max(.6 * paper, math.min(local < 0 ? paper : local, paper))) dark++;
      if (f.inkLike(q, paperRef)) {
        rowInk[row]++;
        colInk[col]++;
      }
    }
    // Printed pages have their text centred left-right: the ink's first and last columns are about as far from
    // the sides. A page-plus-desk-strip quad has all its ink on one side.
    var first = -1, last = -1;
    for (var i = 0; i < g; i++) {
      if (colInk[i] < 2) continue;
      if (first < 0) first = i;
      last = i;
    }
    if (first >= 0) layout = (1 - (((first - (g - 1 - last)).abs() / g) - .1) / .25).clamp(0.0, 1.0);
    final darkShare = dark / lum.length;
    var inkRows = 0, anyInk = 0;
    for (var j = 0; j < g; j++) {
      if (rowN[j] == 0) continue;
      final fr = rowInk[j] / rowN[j];
      if (fr > 0) anyInk++;
      if (fr > .03 && fr < .6) inkRows++;
    }
    // Ink in rows is a (weak) vote for a page; a blank page is neutral, never below it.
    text = anyInk == 0 ? .5 : .5 + .5 * (inkRows / (.35 * g)).clamp(0.0, 1.0);
    interior = 1 - ((darkShare - .06) / .3).clamp(0.0, 1.0);
  }

  final sides = [for (var i = 0; i < 4; i++) _sideEvidence(f, p, i, cx, cy, paperRef)];
  final ev = <double>[];
  var real = 0;
  // Round 11 #17: two or more sides along (or outside) the frame border is the desk's own frame-wide rectangle far
  // more often than a page (its bright, even interior and full fill out-scored a carton in the middle): such sides
  // then count 0.2. One such side stays a page cut by the frame (0.45).
  final borderSides = sides.where((s) => !s.seen || s.border).length;
  // A page cut by the frame has its paper running up to the frame: a border side whose inner ring is far darker
  // (flattened luma under 0.6 × the brightest side's) than the rest of the interior is the desk between the object
  // and the frame (the owner's notebook: a "completed" outline out to the frame over the wood, 0.70 vs 0.73).
  final brightestIn = sides.fold(0.0, (m, s) => math.max(m, s.lumIn));
  for (var i = 0; i < 4; i++) {
    final s = sides[i];
    // A side outside the frame, or running along its border (a screenshot's inset, a page cut by the frame),
    // has no evidence either way (0.45: a little below a completed side's prior).
    final known = s.seen && !s.border;
    // Raw luma too, against the page's paper level: the flattening lifts a wide dark desk strip to paper level (the
    // owner's notebook: flattened 190, raw 98 against paper 195).
    final deskToFrame = !known && s.lumIn >= 0 && (s.lumIn < .6 * brightestIn || s.rawIn < .6 * paperRef);
    var e = known ? .6 * s.support + .4 * s.contrast : (borderSides >= 2 || deskToFrame ? .2 : .45);
    if (i == cand.completed) {
      // From the aspect prior: 0.4 bare, at least 0.45 when the slide found some edge support for it.
      e = cand.completedFound ? math.max(.45, e) : .4;
    } else if (known) {
      real++;
    }
    // Ink beyond the side: a line inside a page (a text row, a completed side through the text), not an edge.
    // Not when the outside is a brighter surface than this quad's paper (raw ring median well above both the inner
    // ring and the paper level): that "ink" is mid-tone desk clutter beside a darker object (the owner's Nokia box
    // front, the red card front over a white desk); a page that goes on has its own paper level out there.
    final brighterOut = s.rawOut < 0 || s.rawIn < 0 ? 0.0 : ((s.rawOut / math.max(s.rawIn, paperRef) - 1.05) / .15).clamp(0.0, 1.0);
    e *= 1 - ((s.inkOut - .25) / .3).clamp(0.0, 1.0) * (1 - brighterOut);
    // Edges running across the side: the side cuts through clutter (cables, keys) or through text.
    e *= 1 - ((s.crossing - .1) / .3).clamp(0.0, 1.0);
    // Both neighbouring sides' lines go on past this side's ends: the page goes on too (a half-page quad whose
    // "side" is a blank band between paragraphs).
    final prev = sides[(i + 3) % 4], next = sides[(i + 1) % 4];
    final through = math.min(prev.border ? 0.0 : prev.overrunEnd, next.border ? 0.0 : next.overrunStart);
    e *= 1 - ((through - .3) / .5).clamp(0.0, 1.0);
    ev.add(e);
  }
  final evMean = ev.reduce((a, b) => a + b) / 4, evMin = ev.reduce(math.min);
  final sideTerm = evMean - .5 * (evMean - evMin);

  // Corners: inliers on both sides near each corner (unseen corner = neutral).
  var cornerSum = 0.0;
  for (var i = 0; i < 4; i++) {
    final c = q.points[i];
    if (c.x < 0 || c.x > 1 || c.y < 0 || c.y > 1) {
      cornerSum += .5;
      continue;
    }
    // Inliers on both sides near the corner; a side line that goes on past the corner means the page does too.
    final before = sides[(i + 3) % 4], after = sides[i];
    final b = before.border ? .5 : before.endSupport, a = after.border ? .5 : after.startSupport;
    cornerSum += ((b + a) / 2 - .5 * math.max(before.border ? 0 : before.overrunEnd, after.border ? 0 : after.overrunStart)).clamp(0.0, 1.0);
  }
  final corner = cornerSum / 4;

  // Geometry priors.
  var worstAngle = 0.0;
  for (var i = 0; i < 4; i++) {
    final a = p[(i + 3) % 4], b = p[i], c = p[(i + 1) % 4];
    final v1x = a.x - b.x, v1y = a.y - b.y, v2x = c.x - b.x, v2y = c.y - b.y;
    final cos = (v1x * v2x + v1y * v2y) / (math.sqrt(v1x * v1x + v1y * v1y) * math.sqrt(v2x * v2x + v2y * v2y));
    worstAngle = math.max(worstAngle, (math.acos(cos.clamp(-1.0, 1.0)) * 180 / math.pi - 90).abs());
  }
  final angle = (1 - worstAngle / 45).clamp(0.0, 1.0);
  var aspect = .7;
  if (f.o.aspects.isNotEmpty) {
    final r = _metricAspect(q, w, h);
    if (r != null) {
      var dev = double.infinity;
      for (final a in f.o.aspects) {
        dev = math.min(dev, math.min((math.log(r / a)).abs(), (math.log(r * a)).abs()));
      }
      aspect = (1 - dev / .5).clamp(0.0, 1.0);
    }
  }
  final geometry = .5 * angle + .5 * aspect;
  final fill = (q.area / (.25 * f.visible.area)).clamp(0.0, 1.0);

  const wSides = 3.0, wInterior = 2.0, wCorner = 1.0, wGeometry = 1.0, wFill = 1.0, wText = .5, wLayout = 1.0;
  final mean =
      (wSides * sideTerm + wInterior * interior + wCorner * corner + wGeometry * geometry + wFill * fill + wText * text + wLayout * layout) /
      (wSides + wInterior + wCorner + wGeometry + wFill + wText + wLayout);
  final score = (mean - .5 * (mean - math.min(sideTerm, interior))).clamp(0.0, 1.0);
  final terms = <String, double>{
    'sides': sideTerm,
    'interior': interior,
    'corner': corner,
    'geometry': geometry,
    'fill': fill,
    'text': text,
    'layout': layout,
    'ref': paperRef,
    for (var i = 0; i < 4; i++) 's$i': sides[i].seen ? sides[i].support : -1,
    for (var i = 0; i < 4; i++) 'c$i': sides[i].seen ? sides[i].contrast : -1,
    for (var i = 0; i < 4; i++) 'k$i': sides[i].inkOut,
    for (var i = 0; i < 4; i++) 'o$i': math.max(sides[i].overrunStart, sides[i].overrunEnd),
    for (var i = 0; i < 4; i++) 'x$i': sides[i].crossing,
    for (var i = 0; i < 4; i++) 'li$i': sides[i].lumIn,
    for (var i = 0; i < 4; i++) 'lo$i': sides[i].lumOut,
    for (var i = 0; i < 4; i++) 'ti$i': sides[i].texIn,
    for (var i = 0; i < 4; i++) 'to$i': sides[i].texOut,
    for (var i = 0; i < 4; i++) 'ri$i': sides[i].rawIn,
    for (var i = 0; i < 4; i++) 'ro$i': sides[i].rawOut,
    for (var i = 0; i < 4; i++) 'ir$i': sides[i].inkRing,
    for (var i = 0; i < 4; i++) 'b$i': sides[i].border ? 1 : 0,
  };
  return Detection(q, score, null, terms, ev, real, cand.source);
}

// ───────────────────────────────────────────── detection ─────────────────────────────────────────────

/// Everything one detection pass produced: the ranked outlines (best first; [best] is the first one when it
/// clears [DetectOptions.minScore]), how many quads were scored, and the stage timings in ms.
class DetectResult {
  const DetectResult(this.ranked, this.best, this.candidates, this.timing);
  final List<Detection> ranked;
  final Detection? best;
  final int candidates;
  final Map<String, int> timing;
  static const empty = DetectResult([], null, 0, {});
}

/// Finds the most likely document quadrilateral in a small grayscale image, or null: [detectCandidates]' best.
Detection? detectDocument(
  Uint8List gray,
  int w,
  int h, {
  DetectOptions options = DetectOptions.document,
  Quad? hint,
  double hintConfidence = 0,
  Uint8List? chroma,
  Uint8List? chroma2,
  List<Quad> seeds = const [],
  NRect visible = NRect.full,
}) => detectCandidates(gray, w, h, options: options, hint: hint, hintConfidence: hintConfidence, chroma: chroma, chroma2: chroma2, seeds: seeds, visible: visible).best;

/// The multi-cue page detector. [gray] is a few hundred px wide (the live analysis frame or a small copy of a
/// photo), [chroma] its optional chroma plane ([downsampleLuma], [chromaFromRgb]), [visible] the part of it the
/// user sees (sizes and the fill prior are relative to it). [turned]: the frame is a quarter turn from upright (the
/// live camera's sensor frame), so the text-row and centred-text priors run along the quad's other axis.
///
/// 1. Preprocessing: illumination flattening, Sobel gradients with a local edge threshold, texture, paperness.
/// 2. Candidates, tagged by source: Hough line pairs of the two dominant orientations; blobs of three
///    segmentations (hull corners and min-area rectangles); three-side completions from the page-aspect prior;
///    [seeds] (the tracker's previous leaders).
/// 3. Scoring ([_score]): per-side edge support and outside/inside difference, interior paperness and crossing
///    boundaries, text rows, corner support, geometry priors, fill.
///
/// [hint] (the outline the user saw in the live camera) is a prior, not a candidate: with [hintConfidence] ≥ 0.6
/// candidates are ranked by score − 0.5·min(distance to the hint, 0.15); it is never returned itself, and a frame
/// where nothing reaches minScore yields no detection (the crop editor then opens with the full frame).
DetectResult detectCandidates(
  Uint8List gray,
  int w,
  int h, {
  DetectOptions options = DetectOptions.document,
  Quad? hint,
  double hintConfidence = 0,
  Uint8List? chroma,
  Uint8List? chroma2,
  List<Quad> seeds = const [],
  NRect visible = NRect.full,
  bool turned = false,
  int keep = 5,
  void Function(Quad q, String source, Detection? scored)? trace, // every generated quad: scored, or null when rejected by geometry or a duplicate (source + '+dup')
}) {
  if (w < 16 || h < 16) return DetectResult.empty;
  final sw = Stopwatch()..start();
  final timing = <String, int>{};
  final c1 = chroma != null && chroma.length == w * h ? chroma : null;
  final f = _Frame(gray, w, h, c1, visible, options, turned: turned, chroma2: c1 != null && chroma2 != null && chroma2.length == w * h ? chroma2 : null);
  f.lines;
  f.paper;
  timing['maps'] = sw.elapsedMilliseconds;
  final cands = <_Cand>[];
  for (final (horiz, vert) in _families(f.lines)) {
    _houghQuads(f, horiz, vert, cands);
    _completedQuads(f, horiz, vert, cands);
    _completedQuads(f, vert, horiz, cands);
  }
  timing['lines'] = sw.elapsedMilliseconds - timing['maps']!;
  _blobQuads(f, cands);
  timing['blobs'] = sw.elapsedMilliseconds - timing['maps']! - timing['lines']!;
  _snapQuads(f, cands);
  for (final s in seeds) {
    cands.add(_Cand(Quad.ordered(s.points), 'seed'));
  }
  timing['snap'] = sw.elapsedMilliseconds - timing['maps']! - timing['lines']! - timing['blobs']!;
  // Dedupe on a 1 % grid, gate on geometry, keep the 120 with the best edge support (soft-min over the sides), score.
  final seen = <int>{};
  final quick = <(double, _Cand)>[];
  for (final c in cands) {
    var key = 17;
    for (final p in c.q.points) {
      key = key * 1000003 + (p.x * 100).round() * 1009 + (p.y * 100).round();
    }
    if (!seen.add(key)) {
      trace?.call(c.q, '${c.source}+dup', null);
      continue;
    }
    if (!_geometryOk(c.q, f)) {
      trace?.call(c.q, c.source, null);
      continue;
    }
    // Round 11: blob outlines compete on edge support too (with a 0.15 head start: a blob's hull may sit a pixel or
    // two off its edges); the tracker's seeds and the snapped blobs (≤ 3 per segmentation, the object outlines that
    // need no line pair) are always scored: on the owner's notebook a JPEG round trip moved its snapped outline out
    // of the best-supported 100. 100 scored (was 120 with every blob forced in).
    quick.add((c.source == 'seed' || c.source.startsWith('snap') ? 2.0 : _quickSupport(f, c) + (c.source.startsWith('blob') || c.source.startsWith('rect') ? .15 : 0), c));
  }
  quick.sort((a, b) => b.$1.compareTo(a.$1));
  // Near-duplicates (all corners within 1 %) of a better-supported candidate are not scored again: the blob, snap and
  // line generators often land on the same outline (round 11).
  final picked = <_Cand>[];
  for (final (_, c) in quick) {
    if (picked.length == 100) break;
    if (c.source != 'seed' && picked.any((p) => p.q.maxCornerDistance(c.q) < .01)) {
      trace?.call(c.q, '${c.source}+near', null);
      continue;
    }
    picked.add(c);
  }
  final scored = <Detection>[];
  for (final c in picked) {
    final d = _score(f, c);
    trace?.call(c.q, c.source, d);
    if (d != null) scored.add(d);
  }
  final usePrior = hint != null && hintConfidence >= .6;
  double rank(Detection d) => usePrior ? d.confidence - .5 * math.min(d.quad.maxCornerDistance(hint), .15) : d.confidence;
  scored.sort((a, b) => rank(b).compareTo(rank(a)));
  // Near-duplicates (within 2 %) of a better-ranked outline are dropped from the ranking.
  final ranked = <Detection>[];
  for (final d in scored) {
    if (ranked.any((r) => r.quad.maxCornerDistance(d.quad) < .02)) continue;
    ranked.add(d);
    if (ranked.length == keep) break;
  }
  timing['score'] = sw.elapsedMilliseconds - timing['maps']! - timing['lines']! - timing['blobs']! - timing['snap']!;
  timing['total'] = sw.elapsedMilliseconds;
  final best = ranked.isNotEmpty && ranked.first.confidence >= options.minScore ? ranked.first : null;
  return DetectResult(ranked, best, seen.length, timing);
}

/// Scores an outline on a frame it was not generated on (the refinement guard: refined vs original at work
/// resolution). Null when it fails the geometry gate.
Detection? scoreOutline(Uint8List gray, int w, int h, Quad q, {DetectOptions options = DetectOptions.document, Uint8List? chroma, Uint8List? chroma2}) {
  final c1 = chroma != null && chroma.length == w * h ? chroma : null;
  return _score(_Frame(gray, w, h, c1, NRect.full, options, chroma2: c1 != null && chroma2 != null && chroma2.length == w * h ? chroma2 : null), _Cand(q, 'rescore'));
}

/// Debug view of the preprocessing: the flattened luma, the edge map, the paperness and the Otsu segmentation
/// on the flattened luma, each w × h bytes.
({Uint8List flat, Uint8List edge, Uint8List paper, Uint8List segmentation, List<({int theta, double rho, int votes})> lines}) detectionMaps(Uint8List gray, int w, int h, {Uint8List? chroma, Uint8List? chroma2}) {
  final f = _Frame(gray, w, h, chroma, NRect.full, DetectOptions.document, chroma2: chroma == null ? null : chroma2);
  final t = otsuThreshold(f.blur);
  final seg = Uint8List(w * h);
  for (var i = 0; i < seg.length; i++) {
    seg[i] = f.blur[i] > t ? 255 : 0;
  }
  return (flat: f.flat, edge: f.g.edge, paper: f.paper, segmentation: seg, lines: [for (final l in f.lines) (theta: l.theta, rho: l.rho, votes: l.votes)]);
}

/// Debug view of the blob segmentations (round 11): each mask [_blobQuads] takes blobs from, w × h bytes, 1 = in.
List<(String, Uint8List)> detectionMasks(Uint8List gray, int w, int h, {Uint8List? chroma, Uint8List? chroma2}) =>
    _masks(_Frame(gray, w, h, chroma, NRect.full, DetectOptions.document, chroma2: chroma == null ? null : chroma2));

/// Projective map from the unit square onto a quad in normalised image coordinates (Heckbert 1989):
/// (u, v) → ((a·u + b·v + c) / z, (d·u + e·v + f) / z), z = g·u + h·v + 1, with (0,0) → TL, (1,0) → TR,
/// (1,1) → BR, (0,1) → BL. Scaling to pixels afterwards keeps it projective, so one map serves every resolution.
class Homography {
  const Homography._(this.a, this.b, this.c, this.d, this.e, this.f, this.g, this.h);

  factory Homography.of(Quad q) {
    final (x0, y0, x1, y1, x2, y2, x3, y3) = (q.tl.x, q.tl.y, q.tr.x, q.tr.y, q.br.x, q.br.y, q.bl.x, q.bl.y);
    final sx = x0 - x1 + x2 - x3, sy = y0 - y1 + y2 - y3;
    if (sx.abs() < 1e-12 && sy.abs() < 1e-12) return Homography._(x1 - x0, x3 - x0, x0, y1 - y0, y3 - y0, y0, 0, 0); // parallelogram
    final dx1 = x1 - x2, dx2 = x3 - x2, dy1 = y1 - y2, dy2 = y3 - y2;
    final den = dx1 * dy2 - dx2 * dy1;
    final g = (sx * dy2 - dx2 * sy) / den, h = (dx1 * sy - sx * dy1) / den;
    return Homography._(x1 - x0 + g * x1, x3 - x0 + h * x3, x0, y1 - y0 + g * y1, y3 - y0 + h * y3, y0, g, h);
  }

  final double a, b, c, d, e, f, g, h;

  NPoint map(double u, double v) {
    final z = g * u + h * v + 1;
    return NPoint((a * u + b * v + c) / z, (d * u + e * v + f) / z);
  }

  /// Image point → unit square (the adjugate of [[a b c][d e f][g h 1]]).
  NPoint unmap(NPoint p) {
    final u = (e - f * h) * p.x + (c * h - b) * p.y + (b * f - c * e);
    final v = (f * g - d) * p.x + (a - c * g) * p.y + (c * d - a * f);
    final w = (d * h - e * g) * p.x + (b * g - a * h) * p.y + (a * e - b * d);
    return NPoint(u / w, v / w);
  }
}

/// Samples per side in a page's bend (see [coons]).
const bendSamples = 17;

double _bendAt(List<double> bend, int side, double t) {
  final x = t.clamp(0.0, 1.0) * (bendSamples - 1);
  final i = x.floor().clamp(0, bendSamples - 2);
  final f = x - i, o = side * bendSamples;
  return bend[o + i] * (1 - f) + bend[o + i + 1] * f;
}

/// Where output position (s, r) comes from in the unit square of the page's corners when its sides are curved
/// (paper that isn't perfectly flat): a Coons patch that blends each side's offset across the page, so the
/// output's edges follow the real edges and the lines in between are straightened too.
/// [bend]: 4 × [bendSamples] offsets from the straight sides in unit-square units, sides in the order top (v
/// offset along u), right (u offset along v), bottom, left; 0 at the corners. null = straight sides.
NPoint coons(List<double>? bend, double s, double r) {
  if (bend == null) return NPoint(s, r);
  return NPoint(s + (1 - s) * _bendAt(bend, 3, r) + s * _bendAt(bend, 1, r), r + (1 - r) * _bendAt(bend, 0, s) + r * _bendAt(bend, 2, s));
}

/// A page outline: its corners and how much its sides bend ([coons]).
class PageOutline {
  const PageOutline(this.quad, [this.bend]);
  final Quad quad;
  final List<double>? bend;
}

/// The part of an outline between u0 and u1 (0..1 across the page), with its own corners on the real curved
/// edges and its own bend: used to split a book spread into its left and right pages at the gutter.
PageOutline subOutline(Quad quad, List<double>? bend, double u0, double u1) {
  final hm = Homography.of(quad);
  NPoint at(double u, double v) {
    final c = coons(bend, u, v);
    return hm.map(c.x, c.y);
  }

  final sub = Quad(at(u0, 0), at(u1, 0), at(u1, 1), at(u0, 1));
  if (bend == null) return PageOutline(sub);
  final hs = Homography.of(sub);
  final b = List<double>.filled(4 * bendSamples, 0);
  for (var k = 0; k < bendSamples; k++) {
    final t = k / (bendSamples - 1), u = u0 + (u1 - u0) * t;
    b[k] = hs.unmap(at(u, 0)).y; // top
    b[bendSamples + k] = hs.unmap(at(u1, t)).x - 1; // right
    b[2 * bendSamples + k] = hs.unmap(at(u, 1)).y - 1; // bottom
    b[3 * bendSamples + k] = hs.unmap(at(u0, t)).x; // left
  }
  for (var s = 0; s < 4; s++) {
    final o = s * bendSamples, e0 = b[o], e1 = b[o + bendSamples - 1];
    for (var k = 0; k < bendSamples; k++) {
      b[o + k] -= e0 + (e1 - e0) * k / (bendSamples - 1); // 0 at the corners
    }
  }
  return PageOutline(sub, b);
}

// ───────────────────────────────────────────── refinement ─────────────────────────────────────────────

/// Finds where the page meets the background across a side, in a lightly blurred, illumination-flattened
/// grayscale image.
class _EdgeProbe {
  _EdgeProbe(Uint8List gray, this.w, this.h, [this.chroma, Uint8List? chroma2])
    : g = _boxBlur(_flatten(gray, w, h), w, h),
      r = _boxBlur(gray, w, h),
      ca = chroma == null || chroma2 == null ? null : _boxBlur(chroma, w, h),
      cb = chroma == null || chroma2 == null ? null : _boxBlur(chroma2, w, h);
  final Uint8List g; // flattened: shadows and lamp gradients removed
  final Uint8List r; // raw: a light desk's faint step survives here
  final Uint8List? chroma; // drawn coloured lines are skipped as edge positions
  final Uint8List? ca, cb; // blurred chroma pair (round 11): a colour edge is an edge too
  final int w, h;
  final _in = List<double>.filled(7, 0), _out = List<double>.filled(7, 0), _rin = List<double>.filled(7, 0), _rout = List<double>.filled(7, 0);
  final _ain = List<double>.filled(7, 0), _aout = List<double>.filled(7, 0), _bin = List<double>.filled(7, 0), _bout = List<double>.filled(7, 0);

  double at(double x, double y, [Uint8List? plane]) {
    final g = plane ?? this.g;
    final x0 = x.floor().clamp(0, w - 2), y0 = y.floor().clamp(0, h - 2);
    final fx = (x - x0).clamp(0.0, 1.0), fy = (y - y0).clamp(0.0, 1.0);
    final i = y0 * w + x0;
    return (g[i] * (1 - fx) + g[i + 1] * fx) * (1 - fy) + (g[i + w] * (1 - fx) + g[i + w + 1] * fx) * fy;
  }

  /// The second-smallest (or [largest]) of [v]: sorted [v] at 1 (or length − 2), without sorting.
  static double _second(List<double> v, {bool largest = false}) {
    var a = double.infinity, b = double.infinity;
    for (final x in v) {
      final k = largest ? -x : x;
      if (k < a) {
        b = a;
        a = k;
      } else if (k < b) {
        b = k;
      }
    }
    return largest ? -b : b;
  }

  /// Offset along the outward normal (nx, ny) from (sx, sy), within ±[reach] px, of the page edge, and the step
  /// there; null without clear evidence. A page edge separates two even regions: of 7 pixels just inside, the
  /// second-darkest is still brighter than the second-brightest of 7 just outside. One stray pixel (noise, wood
  /// grain, a speck) is ignored; a printed rule near the edge has paper beyond it and fails.
  /// [darkInside] (round 11): the object may be darker than its surround (a carton on a light desk), so a step the
  /// other way counts too (either way, not only the dark one: a light desk brighter than its page kept the page's
  /// own bright step). With the chroma pair a colour step counts in either direction.
  (double, double)? edgeAt(double sx, double sy, double nx, double ny, int reach, {bool darkInside = false}) {
    var best = 0.0, from = 0, to = 0;
    for (var d = -reach; d <= reach; d++) {
      final ex = sx + nx * d, ey = sy + ny * d;
      if (ex + nx * 9 < 0 || ey + ny * 9 < 0 || ex + nx * 9 > w - 1 || ey + ny * 9 > h - 1) continue; // beyond the photo
      if (chroma != null && _colouredLine(chroma!, w, h, ex, ey, nx, ny)) continue;
      for (var o = 2; o <= 8; o++) {
        _in[o - 2] = at(ex - nx * o, ey - ny * o);
        _out[o - 2] = at(ex + nx * o, ey + ny * o);
        _rin[o - 2] = at(ex - nx * o, ey - ny * o, r);
        _rout[o - 2] = at(ex + nx * o, ey + ny * o, r);
      }
      // Second-darkest inside minus second-brightest outside (selected, no longer four sorts per position, #33).
      var step = math.max(_second(_in) - _second(_out, largest: true), _second(_rin) - _second(_rout, largest: true));
      if (darkInside) step = math.max(step, math.max(_second(_out) - _second(_in, largest: true), _second(_rout) - _second(_rin, largest: true)));
      if (ca != null) {
        for (var o = 2; o <= 8; o++) {
          _ain[o - 2] = at(ex - nx * o, ey - ny * o, ca);
          _aout[o - 2] = at(ex + nx * o, ey + ny * o, ca);
          _bin[o - 2] = at(ex - nx * o, ey - ny * o, cb);
          _bout[o - 2] = at(ex + nx * o, ey + ny * o, cb);
        }
        // chroma planes are 0.6 × the RGB difference; weight 1 (not the 1.5 that would put a colour step on the luma
        // scale): wood grain is a colour texture, and at 1.5 it pulled a curled page's side onto the grain
        final colour = 1.0 *
            [
              _second(_ain) - _second(_aout, largest: true),
              _second(_aout) - _second(_ain, largest: true),
              _second(_bin) - _second(_bout, largest: true),
              _second(_bout) - _second(_bin, largest: true),
            ].reduce(math.max);
        step = math.max(step, colour);
      }
      if (step > best + .5) {
        (best, from, to) = (step, d, d);
      } else if (step >= best - .5 && d == to + 1) {
        to = d; // plateau of equally good positions: take its middle
      }
    }
    return best >= 6 ? ((from + to) / 2, best) : null;
  }

  /// Edge points (pixels) along side a → b of a page whose centre is (cx, cy), for t in [t0, t1] (default 1 - t0).
  List<(double t, double x, double y)> side(({double x, double y}) a, ({double x, double y}) b, double cx, double cy, int reach, {int samples = 60, double t0 = .08, double? t1}) {
    final len = math.sqrt((b.x - a.x) * (b.x - a.x) + (b.y - a.y) * (b.y - a.y));
    if (len < 8) return const [];
    var nx = -(b.y - a.y) / len, ny = (b.x - a.x) / len;
    if ((a.x + b.x) / 2 * nx + (a.y + b.y) / 2 * ny < cx * nx + cy * ny) (nx, ny) = (-nx, -ny); // outward
    final dark = darkInside(a, b, nx, ny, reach);
    final out = <(double, double, double)>[];
    final end = t1 ?? 1 - t0;
    for (var k = 0; k < samples; k++) {
      final t = t0 + (end - t0) * k / (samples - 1);
      final sx = a.x + (b.x - a.x) * t, sy = a.y + (b.y - a.y) * t;
      final d = edgeAt(sx, sy, nx, ny, reach, darkInside: dark);
      if (d != null) out.add((t, sx + nx * d.$1, sy + ny * d.$1));
    }
    return out;
  }

  /// Whether the object is darker than its surround along side a → b (outward normal (nx, ny)): the raw luma just
  /// beyond [reach] + 8 px inside vs outside, medians over the side, by more than 8 levels.
  bool darkInside(({double x, double y}) a, ({double x, double y}) b, double nx, double ny, int reach) {
    final o = reach + 10.0, inside = <double>[], outside = <double>[];
    for (var k = 0; k < 16; k++) {
      final t = .1 + .8 * k / 15, x = a.x + (b.x - a.x) * t, y = a.y + (b.y - a.y) * t;
      final xi = x - nx * o, yi = y - ny * o, xo = x + nx * o, yo = y + ny * o;
      if (xi < 0 || yi < 0 || xi > w - 1 || yi > h - 1 || xo < 0 || yo < 0 || xo > w - 1 || yo > h - 1) continue;
      inside.add(at(xi, yi, r));
      outside.add(at(xo, yo, r));
    }
    return inside.length >= 6 && _median(inside) < _median(outside) - 8;
  }

  /// How much of a line (between pixel points a and b, outward normal towards the side away from (cx, cy)) is a
  /// page edge: the count of samples with an edge within ±2 px and the median step there.
  (int count, double step) evidence(({double x, double y}) a, ({double x, double y}) b, double cx, double cy) {
    final len = math.sqrt((b.x - a.x) * (b.x - a.x) + (b.y - a.y) * (b.y - a.y));
    if (len < 8) return (0, 0);
    var nx = -(b.y - a.y) / len, ny = (b.x - a.x) / len;
    if ((a.x + b.x) / 2 * nx + (a.y + b.y) / 2 * ny < cx * nx + cy * ny) (nx, ny) = (-nx, -ny);
    final dark = darkInside(a, b, nx, ny, 2);
    var count = 0;
    final steps = <double>[];
    for (var k = 0; k < 40; k++) {
      final t = .08 + .84 * k / 39, sx = a.x + (b.x - a.x) * t, sy = a.y + (b.y - a.y) * t;
      final e = edgeAt(sx, sy, nx, ny, 2, darkInside: dark);
      if (e == null) continue;
      count++;
      steps.add(e.$2);
    }
    return (count, steps.isEmpty ? 0 : _median(steps));
  }
}

/// Whether the inside of [q] (normalised) is a coloured surface: the median length of the chroma pair over a 12 × 12
/// grid is at least 12 (0.6 × an RGB spread of 20; paper, even under a warm lamp, stays below).
bool _colourfulInside(Quad q, Uint8List ca, Uint8List cb, int w, int h) {
  final hm = Homography.of(q), d = <double>[];
  for (var j = 0; j < 12; j++) {
    for (var i = 0; i < 12; i++) {
      final m = hm.map(.1 + .8 * (i + .5) / 12, .1 + .8 * (j + .5) / 12);
      final x = (m.x * (w - 1)).round(), y = (m.y * (h - 1)).round();
      if (x < 0 || y < 0 || x >= w || y >= h) continue;
      final a = ca[y * w + x] - 128, b = cb[y * w + x] - 128;
      d.add(math.sqrt(a * a + b * b));
    }
  }
  return d.length >= 20 && _median(d) >= 12;
}

/// Snaps [q] onto the page's real edges in a larger [gray] image (corners to about a pixel) and measures how much
/// each side bends:
/// 1. straight passes, coarse then fine: along each side the position where the page meets the background, a
///    line through those points (least squares, outliers dropped), corners where neighbouring lines meet. A side's
///    new line is taken only when its edge evidence (inliers and in/out step) beats the current line's and it is
///    not a jump of more than 2 % of the diagonal (a keyboard edge, a cable), and the refined outline is kept only
///    when the scorer rates it at least as well as the start;
/// 2. curve passes: those edge points in the unit square of the corners, a cubic through each side, corners moved
///    to where the curves meet (four rounds: a line fitted through a bowed side starts them off), then the curves
///    become the [PageOutline.bend].
/// A side without enough evidence keeps its line; an implausible result falls back to [q] (straight).
PageOutline refineOutline(
  Uint8List gray,
  int w,
  int h,
  Quad q, {
  DetectOptions options = DetectOptions.document,
  Uint8List? chroma,
  Uint8List? chroma2,
  void Function(String)? log,
}) {
  final c1 = chroma != null && chroma.length == w * h ? chroma : null;
  // Colour steps only for a coloured object (round 11): on paper the edge is a luma step, and the colour probe cost
  // ~80 % more refinement time and followed JPEG colour noise / desk clutter.
  final c2 = c1 != null && chroma2 != null && chroma2.length == w * h && _colourfulInside(q, c1, chroma2, w, h) ? chroma2 : null;
  final probe = _EdgeProbe(gray, w, h, c1, c2);
  final diag = math.sqrt(w * w + h * h);
  var quad = q;
  for (final reach in [.03, .012]) {
    final r = _refineLines(probe, quad, math.max(4, (diag * reach).round()), diag, log: log);
    log?.call('reach $reach -> ${r ?? 'null (non-convex)'}');
    if (r == null) break;
    quad = r;
  }
  if (!quad.isConvex || quad.area < q.area * .7) return PageOutline(q);
  if (quad.maxCornerDistance(q) > .01) {
    // The guard: refined vs original on a 560-px copy with the detector's own edge terms (a move below 1 % is
    // what refinement is for: at 560 px the scorer cannot tell the two apart and would veto it on noise). Only the
    // terms a snap onto a wrong edge changes: side evidence, interior (desk or keyboard pulled in) and corners —
    // not the text layout, which swings on a 1 % move of a side next to a text column.
    final sm = _shrink(gray, w, h, 560), sc = c1 == null ? null : _shrink(c1, w, h, 560).gray, sc2 = c2 == null ? null : _shrink(c2, w, h, 560).gray;
    double edges(Quad o) {
      final t = scoreOutline(sm.gray, sm.width, sm.height, o, options: options, chroma: sc, chroma2: sc2)?.terms;
      return t == null ? 0 : (3 * t['sides']! + 2 * t['interior']! + t['corner']!) / 6;
    }

    final before = edges(q), after = edges(quad);
    log?.call('guard: before ${before.toStringAsFixed(3)} after ${after.toStringAsFixed(3)}');
    if (after < before - .03) return PageOutline(q);
  }
  // After the guard: on a curled page the true corners sit off the straight chords, which the 560-px scorer rates
  // lower although they are right.
  quad = _refineCorners(probe, quad, math.max(4, (diag * .008).round()), diag * .02, log: log);

  List<double>? bend;
  final straight = quad, moving = <int>{}; // sides whose curve ends have moved corners
  for (var pass = 0; pass < 5; pass++) {
    final hm = Homography.of(quad);
    final p = [for (final n in quad.points) (x: n.x * (w - 1), y: n.y * (h - 1))];
    final cx = p.fold(0.0, (s, e) => s + e.x) / 4, cy = p.fold(0.0, (s, e) => s + e.y) / 4;
    final curves = <List<double>?>[];
    for (var i = 0; i < 4; i++) {
      final a = p[i], b = p[(i + 1) % 4];
      // A bowed side sits within ±1.5 % of the chord the straight passes fitted through it; a wider search picks
      // up neighbouring edges (a keyboard, a shadow) and bends the side onto them.
      final pts = probe.side(a, b, cx, cy, math.max(3, (diag * .015).round()), samples: 80, t0: .04);
      final len = math.sqrt((b.x - a.x) * (b.x - a.x) + (b.y - a.y) * (b.y - a.y));
      final ts = <double>[], offs = <double>[];
      for (final (_, x, y) in pts) {
        final u = hm.unmap(NPoint(x / (w - 1), y / (h - 1)));
        // param along the side and offset across it, in unit-square units
        final (t, o) = switch (i) {
          0 => (u.x, u.y),
          1 => (u.y, u.x - 1),
          2 => (u.x, u.y - 1),
          _ => (u.y, u.x),
        };
        ts.add(t);
        offs.add(o);
      }
      curves.add(_fitCubic(ts, offs, tolerance: 3 / math.max(len, 1)));
    }
    double off(int side, double t) {
      final c = curves[side];
      return c == null ? 0 : c[0] + t * (c[1] + t * (c[2] + t * c[3]));
    }

    // A curl bows a side between its corners: the line fitted through it sits off both ends alike (about 2/3 of
    // the bow) and the middle bulges the other way. A curve that leaves the line at one end only, or shifts the
    // whole side without bending it, has picked up a neighbouring edge (a cable or a keyboard next to a weak
    // corner, a shadow along a faint side): that side stays straight and moves no corner.
    for (var s = 0; s < 4; s++) {
      final o0 = off(s, 0), o1 = off(s, 1), m = (o0 + o1) / 2, bow = off(s, .5) - m;
      final oneSided = (o0 - o1).abs() > .004 + .5 * math.max(o0.abs(), o1.abs());
      final shifted = m.abs() > .002 && (bow * m > 0 || bow.abs() < m.abs());
      if (oneSided || shifted) {
        log?.call('curve pass $pass: side $s ends ${o0.toStringAsFixed(4)} / ${o1.toStringAsFixed(4)} bow ${bow.toStringAsFixed(4)}: ${oneSided ? 'one-sided' : 'shifted'}, kept straight');
        // A side that already moved corners and now looks one-sided or shifted had followed a neighbouring edge
        // when it moved them (light desk: a corner pulled 1.5 % out onto the desk): undo every curve move.
        if (moving.contains(s)) {
          log?.call('curve pass $pass: side $s had moved corners: back to the straight outline');
          return PageOutline(straight);
        }
        curves[s] = null;
      }
    }
    // Corners where the curves meet (first order: each corner takes the two offsets that end there). Ends within
    // 0.6 % of the line are the cubic's extrapolation noise (the corner pass placed those corners): not moved.
    final ends = [for (var s = 0; s < 4; s++) math.max(off(s, 0).abs(), off(s, 1).abs()) >= .006];
    if (pass < 4 && ends.contains(true)) {
      double end(int side, double t) => ends[side] ? off(side, t) : 0;
      final moved = Quad(hm.map(end(3, 0), end(0, 0)), hm.map(1 + end(1, 0), end(0, 1)), hm.map(1 + end(1, 1), 1 + end(2, 1)), hm.map(end(3, 1), 1 + end(2, 0)));
      if (!moved.isConvex || moved.maxCornerDistance(quad) > .02) break;
      for (var s = 0; s < 4; s++) {
        if (ends[s]) moving.add(s);
      }
      quad = moved;
      continue;
    }
    // Last pass, or no corner moves (the passes left would measure these same curves again: a flat page used to
    // probe its sides five times, round 8 #33). Offsets from the straight sides, 0 at the corners; negligible
    // curvature counts as straight.
    final b = List<double>.filled(4 * bendSamples, 0);
    var any = false;
    for (var s = 0; s < 4; s++) {
      final o0 = off(s, 0), o1 = off(s, 1);
      for (var k = 0; k < bendSamples; k++) {
        final t = k / (bendSamples - 1);
        final v = (off(s, t) - (o0 + (o1 - o0) * t)).clamp(-.06, .06);
        b[s * bendSamples + k] = v;
        if (v.abs() > .0015) any = true;
      }
    }
    bend = any ? b : null;
    break;
  }
  return PageOutline(quad, bend);
}

/// Box-average shrink of a plane to [target] px on its long edge.
({Uint8List gray, int width, int height}) _shrink(Uint8List plane, int w, int h, int target) {
  final long = math.max(w, h);
  if (long <= target) return (gray: plane, width: w, height: h);
  final r = downsampleLuma(plane, w, h, w, target: w >= h ? target : (target * w / h).round());
  return (gray: r.gray, width: r.width, height: r.height);
}

/// One straight pass of [refineOutline]: edge points along each side, a line through them, corners where lines
/// meet. Guarded per side (see [refineOutline]).
Quad? _refineLines(_EdgeProbe probe, Quad q, int reach, double diag, {void Function(String)? log}) {
  final w = probe.w, h = probe.h;
  final p = [for (final n in q.points) (x: n.x * (w - 1), y: n.y * (h - 1))];
  final cx = p.fold(0.0, (s, e) => s + e.x) / 4, cy = p.fold(0.0, (s, e) => s + e.y) / 4;
  final lines = <({double px, double py, double dx, double dy})>[];
  for (var i = 0; i < 4; i++) {
    final a = p[i], b = p[(i + 1) % 4];
    final len = math.sqrt((b.x - a.x) * (b.x - a.x) + (b.y - a.y) * (b.y - a.y));
    final ux = (b.x - a.x) / len, uy = (b.y - a.y) / len;
    final pts = probe.side(a, b, cx, cy, reach);
    var line = (px: a.x, py: a.y, dx: ux, dy: uy);
    final fit = _fitLine([for (final e in pts) e.$2], [for (final e in pts) e.$3]);
    if (fit != null && (fit.dx * ux + fit.dy * uy).abs() > math.cos(8 * math.pi / 180)) {
      // The fitted line between the projections of the side's ends; how far the side would move.
      ({double x, double y}) proj(({double x, double y}) e) {
        final t = (e.x - fit.px) * fit.dx + (e.y - fit.py) * fit.dy;
        return (x: fit.px + fit.dx * t, y: fit.py + fit.dy * t);
      }

      final na = proj(a), nb = proj(b);
      final move = math.max(math.sqrt(math.pow(na.x - a.x, 2) + math.pow(na.y - a.y, 2)), math.sqrt(math.pow(nb.x - b.x, 2) + math.pow(nb.y - b.y, 2)));
      if (move <= diag * .02) {
        final (oldN, oldStep) = probe.evidence(a, b, cx, cy);
        final (newN, newStep) = probe.evidence(na, nb, cx, cy);
        if (newN >= oldN && newStep >= oldStep * .9) line = fit;
        log?.call(
          'side $i: pts ${pts.length} move ${move.toStringAsFixed(1)} px old $oldN/${oldStep.toStringAsFixed(1)} new $newN/${newStep.toStringAsFixed(1)} -> ${line == fit ? 'accepted' : 'kept'}',
        );
      } else {
        log?.call('side $i: pts ${pts.length} move ${move.toStringAsFixed(1)} px > 2 % -> kept');
      }
    } else {
      log?.call('side $i: pts ${pts.length} no fit (${fit == null ? 'too few' : 'angle'})');
    }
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
    out.add(NPoint((x / (w - 1)).clamp(-.15, 1.15), (y / (h - 1)).clamp(-.15, 1.15)));
  }
  final r = Quad(out[0], out[1], out[2], out[3]);
  return r.isConvex ? r : null;
}

/// The corner pass of [refineOutline]: each corner moves to where lines through the edge points of the nearest
/// quarter of its two sides meet. A page side is rarely straight end to end (a curled or dog-eared corner; on a
/// light desk a side whose edge shows only near its ends), and a line through the whole side is a compromise that
/// misses both corners by a few px — enough for a dark sliver in the scan. A corner moves only when both local
/// lines are well supported (≥ 50 % of the samples within 2 px), stay within 10° of the side and meet within
/// [maxMove] px; otherwise it keeps the full-side intersection.
Quad _refineCorners(_EdgeProbe probe, Quad q, int reach, double maxMove, {void Function(String)? log}) {
  final w = probe.w, h = probe.h;
  final p = [for (final n in q.points) (x: n.x * (w - 1), y: n.y * (h - 1))];
  final cx = p.fold(0.0, (s, e) => s + e.x) / 4, cy = p.fold(0.0, (s, e) => s + e.y) / 4;
  const samples = 24;
  ({double px, double py, double dx, double dy})? local(({double x, double y}) a, ({double x, double y}) b, bool atStart) {
    final pts = probe.side(a, b, cx, cy, reach, samples: samples, t0: atStart ? .01 : .75, t1: atStart ? .25 : .99);
    final fit = _fitLine([for (final e in pts) e.$2], [for (final e in pts) e.$3]);
    if (fit == null) return null;
    final len = math.sqrt((b.x - a.x) * (b.x - a.x) + (b.y - a.y) * (b.y - a.y));
    if ((fit.dx * (b.x - a.x) + fit.dy * (b.y - a.y)).abs() / len < math.cos(10 * math.pi / 180)) return null;
    final inliers = pts.where((e) => ((e.$2 - fit.px) * fit.dy - (e.$3 - fit.py) * fit.dx).abs() <= 2).length;
    return inliers >= samples * .5 ? fit : null;
  }

  final out = <NPoint>[];
  for (var i = 0; i < 4; i++) {
    final prev = p[(i + 3) % 4], c = p[i], next = p[(i + 1) % 4];
    final l1 = local(prev, c, false), l2 = local(c, next, true);
    var x = c.x, y = c.y;
    if (l1 != null && l2 != null) {
      final det = l1.dx * l2.dy - l1.dy * l2.dx;
      if (det.abs() > .2) {
        final t = ((l2.px - l1.px) * l2.dy - (l2.py - l1.py) * l2.dx) / det;
        final ix = l1.px + l1.dx * t, iy = l1.py + l1.dy * t;
        final move = math.sqrt((ix - x) * (ix - x) + (iy - y) * (iy - y));
        log?.call('corner $i: local lines meet ${move.toStringAsFixed(1)} px away${move <= maxMove ? '' : ' > max, kept'}');
        if (move <= maxMove) (x, y) = (ix, iy);
      }
    } else {
      log?.call('corner $i: local evidence ${l1 == null ? 'missing before' : ''}${l2 == null ? ' missing after' : ''}, kept');
    }
    out.add(NPoint((x / (w - 1)).clamp(-.15, 1.15), (y / (h - 1)).clamp(-.15, 1.15)));
  }
  final r = Quad(out[0], out[1], out[2], out[3]);
  return r.isConvex ? r : q;
}

/// Least-squares cubic y(t) = c0 + c1·t + c2·t² + c3·t³, refitted once without points further than [tolerance];
/// null with too few points, points that don't span the side, or an implausible bend (> 6 % of the page).
List<double>? _fitCubic(List<double> ts, List<double> ys, {required double tolerance}) {
  List<double>? fit(List<int> idx) {
    if (idx.length < 16) return null;
    final lo = idx.map((i) => ts[i]).reduce(math.min), hi = idx.map((i) => ts[i]).reduce(math.max);
    if (lo > .3 || hi < .7) return null;
    final m = List.generate(4, (_) => List<double>.filled(5, 0)); // normal equations [A | b]
    for (final i in idx) {
      final pw = [1.0, ts[i], ts[i] * ts[i], ts[i] * ts[i] * ts[i]];
      for (var r = 0; r < 4; r++) {
        for (var c = 0; c < 4; c++) {
          m[r][c] += pw[r] * pw[c];
        }
        m[r][4] += pw[r] * ys[i];
      }
    }
    for (var c = 0; c < 4; c++) {
      var piv = c;
      for (var r = c + 1; r < 4; r++) {
        if (m[r][c].abs() > m[piv][c].abs()) piv = r;
      }
      if (m[piv][c].abs() < 1e-12) return null;
      final row = m[c];
      m[c] = m[piv];
      m[piv] = row;
      for (var r = 0; r < 4; r++) {
        if (r == c) continue;
        final k = m[r][c] / m[c][c];
        for (var k2 = c; k2 < 5; k2++) {
          m[r][k2] -= k * m[c][k2];
        }
      }
    }
    return [for (var c = 0; c < 4; c++) m[c][4] / m[c][c]];
  }

  double at(List<double> c, double t) => c[0] + t * (c[1] + t * (c[2] + t * c[3]));
  final all = [for (var i = 0; i < ts.length; i++) i];
  final first = fit(all);
  if (first == null) return null;
  final kept = [
    for (final i in all)
      if ((at(first, ts[i]) - ys[i]).abs() <= tolerance) i,
  ];
  final c = fit(kept) ?? first;
  for (var k = 0; k <= 10; k++) {
    if (at(c, k / 10).abs() > .06) return null;
  }
  return c;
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

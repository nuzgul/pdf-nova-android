import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' show Rect;

/// Pixel work behind editing a recognised (OCR) line on a scanned page (round 13, [PdfiumPage.applyRecognized]): the
/// scan stays the picture. Only the line's own letters are taken out ([inkAlpha]: ink against the line's sampled paper /
/// ink, long straight runs — table borders, rules, underlines — left in place), the paper is grown back over them
/// ([inpaint], with the paper's own grain), and the letters come back where they belong ([paintGlyphs]): the original
/// pixels for a move, the new words in the sampled ink, as soft as the scan's ([matchSoftness]), for an edit.
/// Pure (no Flutter, no PDFium): BGRA rows top to bottom, [w] × [h].

double _lum(int argb) => .299 * ((argb >> 16) & 255) + .587 * ((argb >> 8) & 255) + .114 * (argb & 255);
double _px(Uint8List bgra, int i) => .299 * bgra[i * 4 + 2] + .587 * bgra[i * 4 + 1] + .114 * bgra[i * 4];

/// Ink coverage 0..1 of the letters inside [box] (pixels of the region, which should reach about half an em beyond the
/// box so borders can be told from letters): how far each pixel is from the [paper] towards the [ink] luminance. Long
/// straight dark runs are the form, not the line, and stay 0 (with their anti-aliased edge row): a horizontal run of at
/// least [hRun] em, or one that carries on beyond the box's side (a table border, a rule under the line); a vertical
/// run of at least 1.3 em, or one that crosses the box's top or bottom (a cell border). [em]: the line's size in pixels.
Float32List inkAlpha(Uint8List bgra, int w, int h, Rect box, {required int ink, required int paper, required double em, double hRun = 2.2}) {
  final a = Float32List(w * h);
  final pl = _lum(paper), span = math.max(24.0, pl - _lum(ink));
  double raw(int i) => ((pl - _px(bgra, i)) / span).clamp(0.0, 1.0).toDouble();
  final bx0 = box.left.floor().clamp(0, w), bx1 = box.right.ceil().clamp(0, w), by0 = box.top.floor().clamp(0, h), by1 = box.bottom.ceil().clamp(0, h);
  // Letters stick out of an OCR box (descenders, accents, the scan's blur): the band around it where they may be.
  final x0 = (box.left - em * .15).floor().clamp(0, w), x1 = (box.right + em * .15).ceil().clamp(0, w);
  final y0 = (box.top - em * .3).floor().clamp(0, h), y1 = (box.bottom + em * .3).ceil().clamp(0, h);
  bool dark(int i) => _px(bgra, i) < pl - span * .5;
  final keep = Uint8List(w * h); // 1 = form structure
  final out = (em * .3).round();
  // Horizontal runs, over the whole region width: a border carries on past the box.
  for (var y = y0; y < y1; y++) {
    var x = 0;
    while (x < w) {
      if (!dark(y * w + x)) {
        x++;
        continue;
      }
      final s = x;
      while (x < w && dark(y * w + x)) {
        x++;
      }
      if (x - s >= hRun * em || s < x0 - out || x > x1 + out) {
        for (var k = math.max(s, x0); k < math.min(x, x1); k++) {
          for (final yy in [y - 1, y, y + 1]) {
            if (yy >= 0 && yy < h) keep[yy * w + k] = 1;
          }
        }
      }
    }
  }
  // Vertical runs, over the whole region height: a cell border crosses the line's box.
  for (var x = x0; x < x1; x++) {
    var y = 0;
    while (y < h) {
      if (!dark(y * w + x)) {
        y++;
        continue;
      }
      final s = y;
      while (y < h && dark(y * w + x)) {
        y++;
      }
      if (y - s >= 1.3 * em || s < y0 - out || y > y1 + out) {
        for (var k = math.max(s, y0); k < math.min(y, y1); k++) {
          for (final xx in [x - 1, x, x + 1]) {
            if (xx >= 0 && xx < w) keep[k * w + xx] = 1;
          }
        }
      }
    }
  }
  // Inside the box every pixel's coverage; around it only ink connected to the box's letters (never the form).
  final queue = <int>[];
  for (var y = by0; y < by1; y++) {
    for (var x = bx0; x < bx1; x++) {
      final i = y * w + x;
      if (keep[i] == 1) continue;
      a[i] = raw(i);
      if (a[i] >= .3) queue.add(i);
    }
  }
  while (queue.isNotEmpty) {
    final i = queue.removeLast(), x = i % w, y = i ~/ w;
    for (var dy = -1; dy <= 1; dy++) {
      for (var dx = -1; dx <= 1; dx++) {
        final xx = x + dx, yy = y + dy;
        if (xx < x0 || xx >= x1 || yy < y0 || yy >= y1) continue;
        final j = yy * w + xx;
        if (a[j] > 0 || keep[j] == 1 || (xx >= bx0 && xx < bx1 && yy >= by0 && yy < by1)) continue;
        final v = raw(j);
        if (v <= .06) continue;
        a[j] = v;
        if (v >= .3) queue.add(j);
      }
    }
  }
  return a;
}

/// Grows the paper back over every pixel where [alpha] > [threshold] (and the two-pixel halo around clear ink), from the
/// outside in: each round fills the pixels touching at least two known neighbours with their mean (onion peeling), so
/// paper tone, gradients and the borders running through the box carry on. Then the [paper]'s own grain (the standard
/// deviation of the paper pixels around) is put back with a fixed-seed noise, so the patch is not smoother than the scan.
void inpaint(Uint8List bgra, int w, int h, Float32List alpha, {required int paper, double threshold = .06, int seed = 7}) {
  final todo = Uint8List(w * h);
  var left = 0;
  for (var y = 0; y < h; y++) {
    for (var x = 0; x < w; x++) {
      final i = y * w + x;
      // The letters and a two-pixel halo around clear ink (a scan blurs each stroke's edge into the paper).
      var hit = alpha[i] > threshold;
      if (!hit) {
        for (var dy = -2; dy <= 2 && !hit; dy++) {
          for (var dx = -2; dx <= 2 && !hit; dx++) {
            final xx = x + dx, yy = y + dy;
            if (xx >= 0 && yy >= 0 && xx < w && yy < h && alpha[yy * w + xx] > .3) hit = true;
          }
        }
      }
      if (hit) {
        todo[i] = 1;
        left++;
      }
    }
  }
  if (left == 0) return;
  final filled = Uint8List.fromList(todo);
  // Paper grain from the known paper pixels.
  final pl = _lum(paper);
  var n = 0;
  var sum = 0.0, sq = 0.0;
  for (var i = 0; i < w * h; i++) {
    if (todo[i] == 0) {
      final v = _px(bgra, i);
      if ((v - pl).abs() < 40) {
        n++;
        sum += v;
        sq += v * v;
      }
    }
  }
  final grain = n < 20 ? 0.0 : math.sqrt(math.max(0, sq / n - (sum / n) * (sum / n)));
  for (var round = 0; round < 400 && left > 0; round++) {
    final next = <(int, int, int, int)>[];
    for (var need = 2; need >= 1 && next.isEmpty; need--) {
      for (var y = 0; y < h; y++) {
        for (var x = 0; x < w; x++) {
          final i = y * w + x;
          if (todo[i] == 0) continue;
          var k = 0, b = 0, g = 0, r = 0;
          for (var dy = -1; dy <= 1; dy++) {
            for (var dx = -1; dx <= 1; dx++) {
              final xx = x + dx, yy = y + dy;
              if ((dx == 0 && dy == 0) || xx < 0 || yy < 0 || xx >= w || yy >= h) continue;
              final j = yy * w + xx;
              if (todo[j] != 0) continue;
              k++;
              b += bgra[j * 4];
              g += bgra[j * 4 + 1];
              r += bgra[j * 4 + 2];
            }
          }
          if (k >= need) next.add((i, b ~/ k, g ~/ k, r ~/ k));
        }
      }
    }
    if (next.isEmpty) break;
    for (final (i, b, g, r) in next) {
      bgra[i * 4] = b;
      bgra[i * 4 + 1] = g;
      bgra[i * 4 + 2] = r;
      bgra[i * 4 + 3] = 255;
      todo[i] = 0;
    }
    left -= next.length;
  }
  if (grain <= .5) return;
  // Grain: the paper's own texture, copied from just above or below the filled rows (each pixel's deviation from its
  // 5 × 5 neighbourhood), so the patch has the scan's grain at the scan's scale; white noise only where no paper is near.
  var top = h, bottom = -1;
  for (var i = 0; i < w * h; i++) {
    if (filled[i] == 1) {
      top = math.min(top, i ~/ w);
      bottom = math.max(bottom, i ~/ w);
    }
  }
  final shift = bottom - top + 3;
  final src = Uint8List.fromList(bgra);
  // A source pixel needs its whole 5 × 5 neighbourhood to be known paper: next to a border or a letter the mean is
  // darker, and the copied "texture" would be a bright streak.
  bool paperAt(int x, int y) {
    if (x < 2 || y < 2 || x >= w - 2 || y >= h - 2) return false;
    for (var dy = -2; dy <= 2; dy++) {
      for (var dx = -2; dx <= 2; dx++) {
        final j = (y + dy) * w + x + dx;
        if (filled[j] != 0 || (_px(src, j) - pl).abs() >= 40) return false;
      }
    }
    return true;
  }

  final rnd = math.Random(seed);
  for (var i = 0; i < w * h; i++) {
    if (filled[i] == 0) continue;
    final x = i % w, y = i ~/ w;
    var q = -1;
    for (final s in [-shift, shift, -2 * shift, 2 * shift]) {
      if (paperAt(x, y + s)) {
        q = (y + s) * w + x;
        break;
      }
    }
    final noise = (rnd.nextDouble() + rnd.nextDouble() + rnd.nextDouble() - 1.5) * 2 * grain; // ~N(0, grain)
    for (var c = 0; c < 3; c++) {
      var d = noise;
      if (q >= 0) {
        final qx = q % w, qy = q ~/ w;
        var s = 0;
        for (var dy = -2; dy <= 2; dy++) {
          for (var dx = -2; dx <= 2; dx++) {
            s += src[((qy + dy) * w + qx + dx) * 4 + c];
          }
        }
        d = src[q * 4 + c] - s / 25;
      }
      bgra[i * 4 + c] = (bgra[i * 4 + c] + d).round().clamp(0, 255);
    }
  }
}

/// Draws letters of coverage [alpha] onto [dst] shifted by ([dx], [dy]) pixels, in [ink]; where [src] (the region before
/// [inpaint]) is given and a pixel is solid ink (≥ 0.85), that pixel's own colour is used, so a moved line keeps its
/// exact look, grain included.
void paintGlyphs(Uint8List dst, int w, int h, Float32List alpha, int ink, {Uint8List? src, int dx = 0, int dy = 0}) {
  final ib = ink & 255, ig = (ink >> 8) & 255, ir = (ink >> 16) & 255;
  for (var y = 0; y < h; y++) {
    final ty = y + dy;
    if (ty < 0 || ty >= h) continue;
    for (var x = 0; x < w; x++) {
      final a = alpha[y * w + x];
      final tx = x + dx;
      if (a <= .02 || tx < 0 || tx >= w) continue;
      final i = y * w + x, t = ty * w + tx;
      final solid = src != null && a >= .85;
      final b = solid ? src[i * 4] : ib, g = solid ? src[i * 4 + 1] : ig, r = solid ? src[i * 4 + 2] : ir;
      dst[t * 4] = (dst[t * 4] * (1 - a) + b * a).round();
      dst[t * 4 + 1] = (dst[t * 4 + 1] * (1 - a) + g * a).round();
      dst[t * 4 + 2] = (dst[t * 4 + 2] * (1 - a) + r * a).round();
    }
  }
}

/// Coverage of black text drawn on white (a scratch rendering of the new words).
Float32List alphaOfRender(Uint8List bgra, int w, int h) => Float32List.fromList([for (var i = 0; i < w * h; i++) ((255 - _px(bgra, i)) / 255).clamp(0.0, 1.0)]);

/// Share of the ink pixels that are only partly covered: a scan's letters are softer than a fresh rendering.
double softness(Float32List a) {
  var ink = 0, mid = 0;
  for (final v in a) {
    if (v > .2) {
      ink++;
      if (v < .8) mid++;
    }
  }
  return ink == 0 ? 0 : mid / ink;
}

/// [a] blurred (1-2-1 binomial, 3 × 3) until it is about as soft as [target] (at most three passes), so new words don't
/// look sharper than the scanned ones around them.
Float32List matchSoftness(Float32List a, int w, int h, double target) {
  var out = a;
  for (var pass = 0; pass < 3 && softness(out) < target * .85; pass++) {
    final next = Float32List(w * h);
    for (var y = 0; y < h; y++) {
      for (var x = 0; x < w; x++) {
        var s = 0.0, k = 0;
        for (var dy = -1; dy <= 1; dy++) {
          for (var dx = -1; dx <= 1; dx++) {
            final xx = x + dx, yy = y + dy;
            if (xx < 0 || yy < 0 || xx >= w || yy >= h) continue;
            final wt = (dx == 0 ? 2 : 1) * (dy == 0 ? 2 : 1);
            s += out[yy * w + xx] * wt;
            k += wt;
          }
        }
        next[y * w + x] = s / k;
      }
    }
    out = next;
  }
  return out;
}

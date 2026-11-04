import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' show Offset, Rect;

/// Pixel work behind editing a recognised (OCR) line on a scanned page (round 13, [PdfiumPage.applyRecognized]): the
/// scan stays the picture. Only the line's own letters are taken out ([inkAlpha]: ink against the line's sampled paper /
/// ink, long straight runs — table borders, rules, underlines — and the letters of neighbouring lines whose OCR boxes
/// overlap left in place), the paper is grown back over them ([inpaint], with the paper's own grain), and the letters
/// come back where they belong as a layer ([glyphLayer], drawn by [blendLayer]): the original pixels for a move, the new
/// words in the sampled ink, as soft as the scan's ([matchSoftness]), for an edit. The editor draws the same two pieces
/// (round 16), so what it shows is what Save writes.
/// Pure (no Flutter, no PDFium): BGRA rows top to bottom, [w] × [h].

double _lum(int argb) => .299 * ((argb >> 16) & 255) + .587 * ((argb >> 8) & 255) + .114 * (argb & 255);
double _px(Uint8List bgra, int i) => .299 * bgra[i * 4 + 2] + .587 * bgra[i * 4 + 1] + .114 * bgra[i * 4];

/// Ink coverage 0..1 of the letters inside [box] (pixels of the region, which should reach about half an em beyond the
/// box so borders can be told from letters): how far each pixel is from the [paper] towards the [ink] luminance. Long
/// straight dark runs are the form, not the line, and stay 0 (with their anti-aliased edge row): a horizontal run of at
/// least [hRun] em, or one that carries on beyond the box's side (a table border, a rule under the line); a vertical
/// run of at least 1.3 em, or one that crosses the box's top or bottom (a cell border). [em]: the line's size in pixels.
/// [others]: the boxes of the other recognised lines around (pixels). OCR boxes overlap on tight scans (round 16, the
/// owner's "AMEN BANK" box reached into the lines above and below): ink connected to a neighbour's letters outside this
/// box is the neighbour's and stays 0, even inside this box; so do the letters of a smaller line whose box lies inside
/// this one ([markNested], round 17). [keepOut] (w × h) receives 1 where the ink is the form's
/// or a neighbour's, so [inpaint] leaves it alone.
Float32List inkAlpha(Uint8List bgra, int w, int h, Rect box, {required int ink, required int paper, required double em, double hRun = 2.2, List<Rect> others = const [], Uint8List? keepOut}) {
  final a = Float32List(w * h);
  final pl = _lum(paper), span = math.max(24.0, pl - _lum(ink));
  double raw(int i) => ((pl - _px(bgra, i)) / span).clamp(0.0, 1.0).toDouble();
  final bx0 = box.left.floor().clamp(0, w), bx1 = box.right.ceil().clamp(0, w), by0 = box.top.floor().clamp(0, h), by1 = box.bottom.ceil().clamp(0, h);
  // Letters stick out of an OCR box (descenders, accents, the scan's blur): the band around it where they may be.
  final x0 = (box.left - em * .15).floor().clamp(0, w), x1 = (box.right + em * .15).ceil().clamp(0, w);
  final y0 = (box.top - em * .3).floor().clamp(0, h), y1 = (box.bottom + em * .3).ceil().clamp(0, h);
  bool dark(int i) => _px(bgra, i) < pl - span * .5;
  final keep = keepOut ?? Uint8List(w * h); // 1 = form structure, a neighbour's letters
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
  // A neighbour's letters: ink inside another line's box (and the band around it) that is connected to ink of that box
  // lying outside this one. Marked like the form, so it is neither taken out nor moved.
  final queue = <int>[];
  for (final o in others) {
    final ox0 = (o.left - em * .15).floor().clamp(0, w), ox1 = (o.right + em * .15).ceil().clamp(0, w);
    final oy0 = (o.top - em * .3).floor().clamp(0, h), oy1 = (o.bottom + em * .3).ceil().clamp(0, h);
    bool inBox(int x, int y) => x >= bx0 && x < bx1 && y >= by0 && y < by1;
    final seen = Uint8List(w * h);
    for (var y = oy0; y < oy1; y++) {
      for (var x = ox0; x < ox1; x++) {
        final i = y * w + x;
        if (inBox(x, y) || keep[i] == 1 || raw(i) < .3) continue;
        seen[i] = 1;
        queue.add(i);
      }
    }
    while (queue.isNotEmpty) {
      final i = queue.removeLast(), x = i % w, y = i ~/ w;
      keep[i] = 1;
      for (var dy = -1; dy <= 1; dy++) {
        for (var dx = -1; dx <= 1; dx++) {
          final xx = x + dx, yy = y + dy;
          if (xx < ox0 || xx >= ox1 || yy < oy0 || yy >= oy1) continue;
          final j = yy * w + xx;
          if (seen[j] == 1 || keep[j] == 1 || raw(j) <= .06) continue;
          seen[j] = 1;
          queue.add(j);
        }
      }
    }
  }
  // A smaller line lying wholly inside this one's box keeps its letters too (round 17).
  markNested(w, h, box, others, (i) => keep[i] == 0 && raw(i) >= .3, (i) => keep[i] = 1, faint: (i) => raw(i) > .06);
  // The clear ink inside the box, then the soft edges connected to it, inside the box and in the band around it (never
  // the form, nor a lone speck of grain: the scan's texture stays).
  for (var y = by0; y < by1; y++) {
    for (var x = bx0; x < bx1; x++) {
      final i = y * w + x;
      if (keep[i] == 1) continue;
      final v = raw(i);
      if (v < .3) continue;
      a[i] = v;
      queue.add(i);
    }
  }
  while (queue.isNotEmpty) {
    final i = queue.removeLast(), x = i % w, y = i ~/ w;
    for (var dy = -1; dy <= 1; dy++) {
      for (var dx = -1; dx <= 1; dx++) {
        final xx = x + dx, yy = y + dy;
        if (xx < x0 || xx >= x1 || yy < y0 || yy >= y1) continue;
        final j = yy * w + xx;
        if (a[j] > 0 || keep[j] == 1) continue;
        final v = raw(j);
        if (v <= .06) continue;
        a[j] = v;
        if (v >= .3) queue.add(j);
      }
    }
  }
  return a;
}

/// Grows the paper back over every pixel where [alpha] > [threshold] (and the [halo] of pixels around clear ink, never
/// over [keep] pixels — the form, a neighbour's letters). Each pixel takes the tone of the clean paper around it (a
/// window of about an [em], pixels whose whole 5 × 5 neighbourhood is paper within the grain's reach: not the strokes'
/// blurred fringe, not a border, not a neighbour's letters — round 16: peeling inwards from the fringe left a faint
/// ghost of the words); where no clean paper is near, the hole is peeled from the outside in instead, each round
/// filling the pixels touching at least two known neighbours with their mean, so borders running through it carry on.
/// Then the [paper]'s own grain (the standard deviation of the paper pixels around) is put back with a fixed-seed noise,
/// so the patch is not smoother than the scan.
void inpaint(Uint8List bgra, int w, int h, Float32List alpha, {required int paper, double threshold = .06, int seed = 7, int halo = 2, Uint8List? keep, double em = 0}) {
  final todo = Uint8List(w * h);
  var left = 0;
  for (var y = 0; y < h; y++) {
    for (var x = 0; x < w; x++) {
      final i = y * w + x;
      // The letters and the halo around clear ink (a scan blurs each stroke's edge into the paper).
      var hit = alpha[i] > threshold;
      if (!hit && (keep == null || keep[i] == 0)) {
        for (var dy = -halo; dy <= halo && !hit; dy++) {
          for (var dx = -halo; dx <= halo && !hit; dx++) {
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
  // Clean paper: known pixels in the paper's range — the grey haze a soft scan leaves around its words included — that
  // are no letter ([alpha]), nothing [keep]s (a border, a neighbour's letters) and not touching the hole (the strokes'
  // outer fringe: round 16, it carried a ghost of the words inwards). Summed in integral images so each hole pixel gets
  // the mean of the clean paper in its window. (Round 17: asking for the paper's bright tone over a whole 5 × 5
  // neighbourhood kept only the white between words, and a retyped word sat on a white box in a photocopy's haze.)
  final tol = math.max(40.0, 3 * grain);
  final clean = Uint8List(w * h);
  for (var y = 1; y < h - 1; y++) {
    for (var x = 1; x < w - 1; x++) {
      final i = y * w + x;
      if (alpha[i] > threshold || (keep != null && keep[i] != 0) || (_px(bgra, i) - pl).abs() >= tol) continue;
      var ok = true;
      for (var dy = -1; dy <= 1 && ok; dy++) {
        for (var dx = -1; dx <= 1 && ok; dx++) {
          if (todo[(y + dy) * w + x + dx] != 0) ok = false;
        }
      }
      if (ok) clean[i] = 1;
    }
  }
  final stride = w + 1;
  final cnt = Int32List(stride * (h + 1)), sums = [for (var c = 0; c < 3; c++) Int32List(stride * (h + 1))];
  for (var y = 0; y < h; y++) {
    for (var x = 0; x < w; x++) {
      final i = y * w + x, o = (y + 1) * stride + x + 1, up = y * stride + x + 1, lf = (y + 1) * stride + x, ul = y * stride + x;
      cnt[o] = cnt[up] + cnt[lf] - cnt[ul] + clean[i];
      for (var c = 0; c < 3; c++) {
        sums[c][o] = sums[c][up] + sums[c][lf] - sums[c][ul] + (clean[i] == 1 ? bgra[i * 4 + c] : 0);
      }
    }
  }
  int boxSum(Int32List s, int x0, int y0, int x1, int y1) => s[y1 * stride + x1] - s[y0 * stride + x1] - s[y1 * stride + x0] + s[y0 * stride + x0];
  final reach = math.max(8, (em * .6).round());
  for (var y = 0; y < h; y++) {
    for (var x = 0; x < w; x++) {
      final i = y * w + x;
      if (todo[i] == 0) continue;
      final x0 = math.max(0, x - reach), y0 = math.max(0, y - reach), x1 = math.min(w, x + reach + 1), y1 = math.min(h, y + reach + 1);
      final k = boxSum(cnt, x0, y0, x1, y1);
      if (k < 25) continue;
      for (var c = 0; c < 3; c++) {
        bgra[i * 4 + c] = (boxSum(sums[c], x0, y0, x1, y1) / k).round();
      }
      bgra[i * 4 + 3] = 255;
      todo[i] = 0;
      left--;
    }
  }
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

/// The letters as a layer: BGRA with straight alpha = their coverage [alpha], in [ink]; where [src] (the region before
/// [inpaint]) is given and a pixel is solid ink (≥ 0.85), that pixel's own colour, so a moved line keeps its exact look,
/// grain included. Clear where there is no ink.
Uint8List glyphLayer(Float32List alpha, int ink, {Uint8List? src}) {
  final out = Uint8List(alpha.length * 4);
  final ib = ink & 255, ig = (ink >> 8) & 255, ir = (ink >> 16) & 255;
  for (var i = 0; i < alpha.length; i++) {
    final a = alpha[i];
    if (a <= .02) continue;
    final solid = src != null && a >= .85;
    out[i * 4] = solid ? src[i * 4] : ib;
    out[i * 4 + 1] = solid ? src[i * 4 + 1] : ig;
    out[i * 4 + 2] = solid ? src[i * 4 + 2] : ir;
    out[i * 4 + 3] = (a * 255).round();
  }
  return out;
}

/// The letters of lines nested in this one (round 17: the owner's small "Aciclovir" lay wholly inside the OCR box of
/// the big "Aciclovir opalia" above it; with no ink outside that box to connect to, the round-16 rule took it for the
/// big line's own letters and erased it). For each box of [others] lying inside [box] (≥ 70 % of it, and at most half
/// [box]'s area: a smaller line, not a duplicate reading), every component of [clear] ink (8-connected, in w × h) that
/// stays inside that box (2 px slack) goes to [mark], pixel by pixel, with the [faint] pixels within 2 px of it (its
/// soft edge). Components reaching out of the nested box are this line's letters passing by.
void markNested(int w, int h, Rect box, List<Rect> others, bool Function(int i) clear, void Function(int i) mark, {bool Function(int i)? faint}) {
  final seen = Uint8List(w * h);
  for (final o in others) {
    final cut = o.intersect(box);
    if (cut.isEmpty || cut.width * cut.height < .7 * o.width * o.height || o.width * o.height > .5 * box.width * box.height) continue;
    final x0 = (o.left - 2).floor().clamp(0, w), x1 = (o.right + 2).ceil().clamp(0, w), y0 = (o.top - 2).floor().clamp(0, h), y1 = (o.bottom + 2).ceil().clamp(0, h);
    for (var y = o.top.floor().clamp(0, h); y < o.bottom.ceil().clamp(0, h); y++) {
      for (var x = o.left.floor().clamp(0, w); x < o.right.ceil().clamp(0, w); x++) {
        final s = y * w + x;
        if (seen[s] == 1 || !clear(s)) continue;
        final comp = <int>[s];
        seen[s] = 1;
        var inside = true;
        for (var q = 0; q < comp.length; q++) {
          final i = comp[q], cx = i % w, cy = i ~/ w;
          if (cx < x0 || cx >= x1 || cy < y0 || cy >= y1) inside = false;
          for (var dy = -1; dy <= 1; dy++) {
            for (var dx = -1; dx <= 1; dx++) {
              final xx = cx + dx, yy = cy + dy;
              if (xx < 0 || yy < 0 || xx >= w || yy >= h) continue;
              final j = yy * w + xx;
              if (seen[j] == 1 || !clear(j)) continue;
              seen[j] = 1;
              comp.add(j);
            }
          }
        }
        if (!inside) continue;
        for (final i in comp) {
          mark(i);
          if (faint == null) continue;
          final cx = i % w, cy = i ~/ w;
          for (var dy = -2; dy <= 2; dy++) {
            for (var dx = -2; dx <= 2; dx++) {
              final xx = cx + dx, yy = cy + dy;
              if (xx >= 0 && yy >= 0 && xx < w && yy < h && faint(yy * w + xx)) mark(yy * w + xx);
            }
          }
        }
      }
    }
  }
}

/// The glyphs of a line's [alpha] ([w] × [h]; round 21): its ink cores (alpha ≥ [core], 8-connected, at least three
/// pixels), so letters a soft scan blurs into each other at their edges stay apart while a letter's own strokes (an
/// H's bar) hold together. [label]: each inked pixel's glyph, 1-based — a core's own, a soft edge's the core it hangs
/// on to by the strongest ink; 0 = none. [spans]: each glyph's core columns [x0, x1) (a speck's empty);
/// [reach]: the columns of all its ink (alpha ≥ .3: a faint L's foot the core misses).
({Int32List label, List<(int, int)> spans, List<(int, int)> reach}) inkGlyphs(Float32List alpha, int w, int h, {double core = .65}) {
  final label = Int32List(w * h);
  final spans = <(int, int)>[];
  final queue = <int>[];
  for (var s = 0; s < w * h; s++) {
    if (label[s] != 0 || alpha[s] < core) continue;
    final id = spans.length + 1, stack = [s], mine = <int>[];
    label[s] = id;
    var x0 = s % w, x1 = x0;
    while (stack.isNotEmpty) {
      final i = stack.removeLast(), x = i % w, y = i ~/ w;
      mine.add(i);
      x0 = math.min(x0, x);
      x1 = math.max(x1, x);
      for (var dy = -1; dy <= 1; dy++) {
        for (var dx = -1; dx <= 1; dx++) {
          final xx = x + dx, yy = y + dy;
          if (xx < 0 || yy < 0 || xx >= w || yy >= h) continue;
          final j = yy * w + xx;
          if (label[j] == 0 && alpha[j] >= core) {
            label[j] = id;
            stack.add(j);
          }
        }
      }
    }
    if (mine.length < 3) {
      for (final i in mine) {
        label[i] = -1; // a speck: no glyph (cleared below)
      }
    } else {
      queue.addAll(mine);
    }
    spans.add(mine.length < 3 ? (x0, x0) : (x0, x1 + 1)); // a speck spans nothing
  }
  // The soft edges, each to the core it hangs on to by the strongest ink (a priority flood, darkest first): a faint L
  // foot stays with its stem, not with the full stop just past its end (round 21, the owner's "AL.").
  final buckets = List.generate(101, (_) => <int>[]);
  var top = 0;
  void grow(int i) {
    final x = i % w, y = i ~/ w;
    for (final j in [if (x > 0) i - 1, if (x < w - 1) i + 1, if (y > 0) i - w, if (y < h - 1) i + w]) {
      if (label[j] != 0 || alpha[j] <= .02) continue;
      final b = (alpha[j] * 100).floor().clamp(0, 100);
      buckets[b]
        ..add(j)
        ..add(label[i]);
      top = math.max(top, b);
    }
  }

  queue.forEach(grow);
  while (true) {
    while (top > 0 && buckets[top].isEmpty) {
      top--;
    }
    final bk = buckets[top];
    if (bk.isEmpty) break;
    final l = bk.removeLast(), j = bk.removeLast();
    if (label[j] != 0) continue;
    label[j] = l;
    grow(j);
  }
  final reach = [for (final s in spans) s];
  for (var i = 0; i < label.length; i++) {
    if (label[i] < 0) label[i] = 0;
    final l = label[i];
    if (l <= 0 || alpha[i] < .3 || spans[l - 1].$2 <= spans[l - 1].$1) continue;
    final x = i % w, r = reach[l - 1];
    if (x < r.$1 || x >= r.$2) reach[l - 1] = (math.min(r.$1, x), math.max(r.$2, x + 1));
  }
  return (label: label, spans: spans, reach: reach);
}

/// [src] (a [glyphLayer]) laid over the layer [dst] (both straight alpha, [w] wide) shifted by [dx] pixels.
void overLayer(Uint8List dst, int w, Uint8List src, {int dx = 0}) {
  for (var i = 0; i < src.length; i += 4) {
    final as = src[i + 3] / 255;
    final x = (i ~/ 4) % w + dx;
    if (as == 0 || x < 0 || x >= w) continue;
    final t = i + dx * 4, ad = dst[t + 3] / 255, ao = as + ad * (1 - as);
    for (var c = 0; c < 3; c++) {
      dst[t + c] = ((src[i + c] * as + dst[t + c] * ad * (1 - as)) / ao).round().clamp(0, 255);
    }
    dst[t + 3] = (ao * 255).round();
  }
}

/// [bgra]'s colours inverted in place (255 - c per channel, alpha kept): light letters on a dark ground become dark
/// ink on light paper for the patch's work, and back (round 18).
void negate(Uint8List bgra) {
  for (var i = 0; i < bgra.length; i += 4) {
    bgra[i] = 255 - bgra[i];
    bgra[i + 1] = 255 - bgra[i + 1];
    bgra[i + 2] = 255 - bgra[i + 2];
  }
}

/// Draws [layer] (a [glyphLayer], [w] × [h]) onto [dst] shifted by ([dx], [dy]) pixels.
void blendLayer(Uint8List dst, int w, int h, Uint8List layer, {int dx = 0, int dy = 0}) {
  for (var y = 0; y < h; y++) {
    final ty = y + dy;
    if (ty < 0 || ty >= h) continue;
    for (var x = 0; x < w; x++) {
      final i = (y * w + x) * 4, a = layer[i + 3] / 255;
      final tx = x + dx;
      if (a == 0 || tx < 0 || tx >= w) continue;
      final t = (ty * w + tx) * 4;
      for (var c = 0; c < 3; c++) {
        dst[t + c] = (dst[t + c] * (1 - a) + layer[i + c] * a).round();
      }
    }
  }
}

/// The line's own ground carried on under new letters that leave it (round 19: "610" → "6100" on the owner's box, the
/// added white 0 ran onto the white sticker after the blue band and vanished). Where letters of [layer] (a
/// [glyphLayer], [w] × [h]) stand on pixels of [bgra] the [ink] would not stand out on (under half the contrast it has on
/// [paper]), the band goes on under them: across those letters' columns and down the new letters' rows, [halo] px around,
/// such pixels become [paper] — a straight-edged continuation of the printed band, not a halo per letter. Ground the
/// letters already read on stays as scanned, and so do the line's own scanned letters ([own] coverage). Returns the
/// pixels painted.
int groundUnder(Uint8List bgra, int w, int h, Uint8List layer, {required int paper, required int ink, int halo = 2, Float32List? own}) {
  final il = _lum(ink), need = (_lum(paper) - il).abs() * .5;
  if (need < 8) return 0;
  bool dim(int i) => (_px(bgra, i) - il).abs() < need;
  var x0 = w, x1 = -1, y0 = h, y1 = -1;
  for (var i = 0; i < w * h; i++) {
    if (layer[i * 4 + 3] < 24) continue;
    y0 = math.min(y0, i ~/ w);
    y1 = math.max(y1, i ~/ w);
    if (!dim(i)) continue;
    x0 = math.min(x0, i % w);
    x1 = math.max(x1, i % w);
  }
  if (x1 < 0) return 0;
  var n = 0;
  for (var y = math.max(0, y0 - halo); y <= math.min(h - 1, y1 + halo); y++) {
    for (var x = math.max(0, x0 - halo); x <= math.min(w - 1, x1 + halo); x++) {
      final i = y * w + x;
      if ((own != null && own[i] > .05) || !dim(i)) continue;
      bgra[i * 4] = paper & 255;
      bgra[i * 4 + 1] = (paper >> 8) & 255;
      bgra[i * 4 + 2] = (paper >> 16) & 255;
      n++;
    }
  }
  return n;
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

/// Median stroke weight (px) of the letters in [a] (w wide): the ink coverage summed across each horizontal run of rows
/// [y0]..[y1] (the middle of the letters' band) between columns [x0]..[x1] — blur spreads a stem but keeps its sum, so
/// a soft scan and a crisp rendering of the same weight read alike. 0 when no stem is found.
double stemWeight(Float32List a, int w, int y0, int y1, {int x0 = 0, int? x1}) {
  final runs = <double>[];
  final xe = x1 ?? w;
  for (var y = math.max(0, y0); y < y1 && y * w < a.length; y++) {
    var sum = 0.0;
    var len = 0;
    for (var x = math.max(0, x0); x <= xe; x++) {
      final v = x < xe && x < w ? a[y * w + x] : 0.0;
      if (v > .12) {
        sum += v;
        len++;
      } else if (len > 0) {
        if (sum >= .6) runs.add(sum);
        sum = 0;
        len = 0;
      }
    }
  }
  if (runs.length < 3) return 0;
  runs.sort();
  return runs[runs.length ~/ 2];
}

/// [a] (soft letters) lighter by [t] (a × (1 - t): every stroke kept, as a lighter toner draws it — cutting the soft
/// edge back instead erased a Times A's thin leg and bar) or, when [thicker], filled in (a / (1 - t)).
Float32List reweigh(Float32List a, double t, {bool thicker = false}) =>
    Float32List.fromList([for (final v in a) (thicker ? v / (1 - t) : v * (1 - t)).clamp(0.0, 1.0).toDouble()]);

/// The [reweigh] (t ≤ 0.7) that gives [a]'s letters the stroke weight [target] ([stemWeight] over rows [y0]..[y1]); null
/// when they already have it. Round 17: on the owner's photocopied form a retyped word came out heavier and darker than
/// the light grey words around it.
({double t, bool thicker})? weightFit(Float32List a, int w, int y0, int y1, double target) {
  final now = stemWeight(a, w, y0, y1);
  if (target <= 0 || now <= 0 || (now - target).abs() < target * .08) return null;
  final thicker = now < target;
  ({double t, bool thicker})? best;
  var err = (now - target).abs();
  for (var t = .05; t < .72; t += .05) {
    final e = (stemWeight(reweigh(a, t, thicker: thicker), w, y0, y1) - target).abs();
    if (e >= err) break;
    err = e;
    best = (t: t, thicker: thicker);
  }
  return best;
}

/// The box of [a]'s ink (rows and columns holding at least two pixels ≥ [thr]) between columns [x0]..[x1]: left, top,
/// right, bottom (inclusive) in pixels; null without ink.
(int, int, int, int)? inkBox(Float32List a, int w, int h, double thr, {int x0 = 0, int? x1}) {
  final xe = math.min(w, x1 ?? w);
  final cols = List<int>.filled(w, 0), rows = List<int>.filled(h, 0);
  for (var y = 0; y < h; y++) {
    for (var x = math.max(0, x0); x < xe; x++) {
      if (a[y * w + x] >= thr) {
        cols[x]++;
        rows[y]++;
      }
    }
  }
  final l = cols.indexWhere((c) => c >= 2), r = cols.lastIndexWhere((c) => c >= 2);
  final t = rows.indexWhere((c) => c >= 2), b = rows.lastIndexWhere((c) => c >= 2);
  return l < 0 || t < 0 || r <= l || b <= t ? null : (l, t, r, b);
}

/// The densest band of rows of [a] between columns [x0]..[x1]: rows holding at least 40 % of the fullest row's count of
/// pixels ≥ [thr], one-row gaps bridged — the x-height of lowercase, the cap height of capitals. Rows [top, bottom]
/// (inclusive); null without ink.
(int, int)? inkBand(Float32List a, int w, int h, double thr, {int x0 = 0, int? x1}) {
  final rows = List<int>.filled(h, 0);
  for (var y = 0; y < h; y++) {
    for (var x = math.max(0, x0); x < math.min(w, x1 ?? w); x++) {
      if (a[y * w + x] >= thr) rows[y]++;
    }
  }
  final most = rows.reduce(math.max);
  if (most < 2) return null;
  (int, int)? best;
  var start = -1, gap = 0;
  for (var y = 0; y <= h; y++) {
    if (y < h && rows[y] >= most * .4) {
      if (start < 0) start = y;
      gap = 0;
    } else if (start >= 0) {
      if (y < h && ++gap <= 1) continue;
      final end = y - gap - 1;
      if (best == null || end - start > best.$2 - best.$1) best = (start, end);
      start = -1;
      gap = 0;
    }
  }
  return best;
}

/// The letters' rows to map, from a rendering of a word to a scan of the same word (ink boxes [from] / [to] and densest
/// bands [fromBand] / [toBand]): ascender top, x-height (or cap) line, baseline, descender bottom, as (from, to) pairs
/// sorted down the page — a substitute face rarely shares the scan's proportions, so each zone maps on its own.
List<(double, double)> rowPairs((int, int, int, int) from, (int, int, int, int) to, (int, int)? fromBand, (int, int)? toBand) {
  final pairs = <(double, double)>[(from.$2.toDouble(), to.$2.toDouble())];
  if (fromBand != null && toBand != null) {
    pairs.add((fromBand.$1.toDouble(), toBand.$1.toDouble()));
    pairs.add((fromBand.$2 + 1.0, toBand.$2 + 1.0));
  }
  pairs.add((from.$4 + 1.0, to.$4 + 1.0));
  final out = <(double, double)>[];
  for (final p in pairs) {
    // Zones thinner than two rows are dropped, so no zone folds over.
    if (out.isEmpty || (p.$1 - out.last.$1 >= 2 && p.$2 - out.last.$2 >= 2)) out.add(p);
  }
  // A zone stretched or squeezed beyond reason means the two bands are not the same line of the letters: top and
  // bottom alone then.
  for (var i = 1; i < out.length; i++) {
    final k = (out[i].$2 - out[i - 1].$2) / (out[i].$1 - out[i - 1].$1);
    if (k < .6 || k > 1.7) return [out.first, out.last];
  }
  return out;
}

/// [a] mapped (bilinear): across, the column [fromX] goes to [toX] and distances from it are scaled by [sx]; down, row
/// by row along [rows] ((from, to) pairs sorted down the page, the end zones carried on) — new letters brought to the
/// width, heights and baseline the scan draws its face at.
Float32List mapLayer(Float32List a, int w, int h, {required double sx, required double fromX, required double toX, required List<(double, double)> rows}) {
  final out = Float32List(w * h);
  double source(double y) {
    if (rows.length == 1) return rows.first.$1 + y - rows.first.$2;
    var i = 0;
    while (i < rows.length - 2 && y > rows[i + 1].$2) {
      i++;
    }
    final (f0, t0) = rows[i];
    final (f1, t1) = rows[i + 1];
    return f0 + (y - t0) * (f1 - f0) / (t1 - t0);
  }

  for (var y = 0; y < h; y++) {
    final fy0 = source(y.toDouble()), y0 = fy0.floor();
    if (y0 < 0 || y0 + 1 >= h) continue;
    final fy = fy0 - y0;
    for (var x = 0; x < w; x++) {
      final fx0 = fromX + (x - toX) / sx, x0 = fx0.floor();
      if (x0 < 0 || x0 + 1 >= w) continue;
      final fx = fx0 - x0, i = y0 * w + x0;
      out[y * w + x] = (a[i] * (1 - fx) + a[i + 1] * fx) * (1 - fy) + (a[i + w] * (1 - fx) + a[i + w + 1] * fx) * fy;
    }
  }
  return out;
}

/// [a] blurred (1-2-1 binomial, 3 × 3) until it is about as soft as [target] (at most eight passes: a photocopy can be
/// blurred over several pixels), so new words don't look sharper than the scanned ones around them.
Float32List matchSoftness(Float32List a, int w, int h, double target) {
  var out = a;
  for (var pass = 0; pass < 8 && softness(out) < target * .85; pass++) {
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

/// Lines further than this off their quarter turn are worked out in their own upright frame ([OcrLine.angle]); closer
/// ones stay on the scan's pixel grid (a quarter turn moves no pixel off it).
const minTilt = 2.0;

/// [p] in the upright frame of a line reading at [angle] degrees: turned by -[angle] about the origin; and back.
Offset uprightPoint(Offset p, double angle) {
  final r = -angle * math.pi / 180, c = math.cos(r), s = math.sin(r);
  return Offset(p.dx * c - p.dy * s, p.dx * s + p.dy * c);
}

Offset unuprightPoint(Offset u, double angle) => uprightPoint(u, -angle);

/// The box, in the upright frame of [angle], around [points] (e.g. a word's corners).
Rect uprightBox(Iterable<Offset> points, double angle) {
  final u = [for (final p in points) uprightPoint(p, angle)];
  return Rect.fromLTRB(u.map((p) => p.dx).reduce(math.min), u.map((p) => p.dy).reduce(math.min), u.map((p) => p.dx).reduce(math.max), u.map((p) => p.dy).reduce(math.max));
}

/// The corners (image / view coordinates) of the upright-frame rect [u] of [angle], and their bounding box.
List<Offset> unuprightCorners(Rect u, double angle) => [for (final c in [u.topLeft, u.topRight, u.bottomRight, u.bottomLeft]) unuprightPoint(c, angle)];
Rect unuprightBox(Rect u, double angle) => uprightBox(unuprightCorners(u, angle), 0);

/// [src] ([sw] × [sh] BGRA) resampled onto a [dw] × [dh] grid: the destination pixel centred at (x + .5, y + .5) reads
/// [src] bilinearly at [at] of that centre (source pixel units, pixel k centred at k + .5; edges clamped). [layer]: a
/// straight-alpha [glyphLayer], its colour averaged by alpha, so the clear pixels around a letter do not darken it.
Uint8List warpPixels(Uint8List src, int sw, int sh, int dw, int dh, Offset Function(double x, double y) at, {bool layer = false}) {
  final out = Uint8List(dw * dh * 4);
  for (var y = 0; y < dh; y++) {
    for (var x = 0; x < dw; x++) {
      final p = at(x + .5, y + .5);
      final fx = (p.dx - .5).clamp(0.0, sw - 1.0), fy = (p.dy - .5).clamp(0.0, sh - 1.0);
      final x0 = fx.floor(), y0 = fy.floor(), x1 = math.min(x0 + 1, sw - 1), y1 = math.min(y0 + 1, sh - 1);
      final ax = fx - x0, ay = fy - y0;
      final o = (y * dw + x) * 4;
      final i00 = (y0 * sw + x0) * 4, i10 = (y0 * sw + x1) * 4, i01 = (y1 * sw + x0) * 4, i11 = (y1 * sw + x1) * 4;
      final w00 = (1 - ax) * (1 - ay), w10 = ax * (1 - ay), w01 = (1 - ax) * ay, w11 = ax * ay;
      if (!layer) {
        for (var c = 0; c < 4; c++) {
          out[o + c] = (src[i00 + c] * w00 + src[i10 + c] * w10 + src[i01 + c] * w01 + src[i11 + c] * w11).round().clamp(0, 255);
        }
        continue;
      }
      final a00 = src[i00 + 3] * w00, a10 = src[i10 + 3] * w10, a01 = src[i01 + 3] * w01, a11 = src[i11 + 3] * w11;
      final a = a00 + a10 + a01 + a11;
      if (a < 1) continue;
      for (var c = 0; c < 3; c++) {
        out[o + c] = ((src[i00 + c] * a00 + src[i10 + c] * a10 + src[i01 + c] * a01 + src[i11 + c] * a11) / a).round().clamp(0, 255);
      }
      out[o + 3] = a.round().clamp(0, 255);
    }
  }
  return out;
}

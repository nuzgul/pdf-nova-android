// Output-quality metrics for the scanner benchmark (scanner_benchmark_test.dart). Every metric maps output pixels
// back through the quad that produced the output (as processScan's warp does) and then through the TRUE page
// homography, so "background", "paper" and "ink" are judged against the scene's ground truth, not the output.
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:image/image.dart' as img;
import 'package:pdf_nova/core/scanner/edge_detect.dart';

/// Max corner distance between [quad] and [truth] (same TL TR BR BL order, no re-matching) in pixels of a
/// [width] × [height] photo, as a percentage of its long edge.
double cornerErrorPct(Quad quad, Quad truth, int width, int height) {
  var worst = 0.0;
  for (var i = 0; i < 4; i++) {
    final a = quad.points[i], b = truth.points[i];
    worst = math.max(worst, math.sqrt(math.pow((a.x - b.x) * (width - 1), 2) + math.pow((a.y - b.y) * (height - 1), 2)));
  }
  return 100 * worst / math.max(width, height);
}

/// The output is upright iff every corner of [quad] is nearest its own truth corner (the warp maps TL→top-left).
bool orientationOk(Quad quad, Quad truth) {
  for (var i = 0; i < 4; i++) {
    for (var j = 0; j < 4; j++) {
      if (j != i && quad.points[i].dist(truth.points[j]) < quad.points[i].dist(truth.points[i])) return false;
    }
  }
  return true;
}

/// What a page content pixel is: white paper, dark ink, or something else (highlight, photo block, header band).
enum Inkness { paper, ink, other }

/// Per-pixel classes of a content texture (loadContent): ink = luma < 110, paper = every channel ≥ 225. "Clean"
/// paper is paper with nothing but paper within [_erode] content px: the app's warp trims and insets the output by
/// a few px, so an output pixel's page coordinates are only known to ~1 %, and the metrics must not mistake a
/// stroke's neighbourhood for paper.
class ContentMask {
  ContentMask(img.Image content) : width = content.width, height = content.height, _cls = Uint8List(content.width * content.height) {
    final b = _rgb = content.getBytes(order: img.ChannelOrder.rgb);
    for (var p = 0; p < _cls.length; p++) {
      final r = b[p * 3], g = b[p * 3 + 1], bl = b[p * 3 + 2];
      final luma = (r * 299 + g * 587 + bl * 114) ~/ 1000;
      _cls[p] = luma < 110 ? 1 : (math.min(r, math.min(g, bl)) >= 225 ? 0 : 2);
    }
    // Separable binary dilation of "not paper" → _clean = paper far from anything else.
    final row = Uint8List(_cls.length);
    for (var y = 0; y < height; y++) {
      var last = -1 << 20;
      for (var x = 0; x < width; x++) {
        if (_cls[y * width + x] != 0) last = x;
        row[y * width + x] = x - last <= _erode ? 1 : 0;
      }
      last = 1 << 20;
      for (var x = width - 1; x >= 0; x--) {
        if (_cls[y * width + x] != 0) last = x;
        if (last - x <= _erode) row[y * width + x] = 1;
      }
    }
    _clean = Uint8List(_cls.length);
    for (var x = 0; x < width; x++) {
      var last = -1 << 20;
      for (var y = 0; y < height; y++) {
        if (row[y * width + x] != 0) last = y;
        _clean[y * width + x] = y - last <= _erode ? 0 : 1;
      }
      last = 1 << 20;
      for (var y = height - 1; y >= 0; y--) {
        if (row[y * width + x] != 0) last = y;
        if (last - y <= _erode) _clean[y * width + x] = 0;
      }
    }
  }
  static const _erode = 14; // content px ≈ 12 output px at 1000 px
  final int width, height;
  final Uint8List _cls;
  late final Uint8List _clean;
  late final Uint8List _rgb;

  /// Coloured interior: channel spread ≥ 50 here and at every 3rd px within ±6 content px (off blurred edges).
  late final Uint8List _colour = () {
    int spread(int p) => math.max(_rgb[p * 3], math.max(_rgb[p * 3 + 1], _rgb[p * 3 + 2])) - math.min(_rgb[p * 3], math.min(_rgb[p * 3 + 1], _rgb[p * 3 + 2]));
    final out = Uint8List(width * height);
    for (var y = 0; y < height; y++) {
      for (var x = 0; x < width; x++) {
        var ok = true;
        for (var dy = -6; dy <= 6 && ok; dy += 3) {
          for (var dx = -6; dx <= 6 && ok; dx += 3) {
            ok = spread((y + dy).clamp(0, height - 1) * width + (x + dx).clamp(0, width - 1)) >= 50;
          }
        }
        out[y * width + x] = ok ? 1 : 0;
      }
    }
    return out;
  }();

  int _idx(double u, double v) => (v * (height - 1)).round().clamp(0, height - 1) * width + (u * (width - 1)).round().clamp(0, width - 1);
  Inkness at(double u, double v) => Inkness.values[_cls[_idx(u, v)]];
  bool cleanPaperAt(double u, double v) => _clean[_idx(u, v)] != 0;
}

/// Maps output pixels of a scan made with [quad] (+[bend]) back to page coordinates of the TRUE page: output
/// (x, y) → unit square with the warp's edge inset → photo point via [quad]'s homography → [truth].unmap.
// ponytail: replicates _warp's inset t but not _trimEdges (≤ 1.5 % per side, rarely triggered); good to ~2 px.
class OutputMap {
  OutputMap(img.Image out, Quad quad, List<double>? bend, Quad truth)
    : w = out.width,
      h = out.height,
      _bend = bend,
      _inset = (math.min(out.width, out.height) * .002).round().clamp(2, 6),
      _quad = Homography.of(quad),
      _truth = Homography.of(truth),
      luma = _lumaOf(out);
  final int w, h;
  final List<double>? _bend;
  final int _inset;
  final Homography _quad, _truth;
  final Uint8List luma;

  /// Page coordinates (inside the true page ⇔ both in 0..1) of output pixel (x, y).
  NPoint page(int x, int y) {
    final u = coons(_bend, (x + _inset) / (w - 1 + 2 * _inset), (y + _inset) / (h - 1 + 2 * _inset));
    return _truth.unmap(_quad.map(u.x, u.y));
  }

  static bool inside(NPoint p) => p.x >= -1e-6 && p.x <= 1 + 1e-6 && p.y >= -1e-6 && p.y <= 1 + 1e-6;

  static Uint8List _lumaOf(img.Image im) {
    final ch = im.numChannels.clamp(1, 3), b = im.getBytes(order: ch == 1 ? img.ChannelOrder.red : img.ChannelOrder.rgb);
    final out = Uint8List(im.width * im.height);
    for (var p = 0; p < out.length; p++) {
      out[p] = ch == 1 ? b[p] : (b[p * 3] * 299 + b[p * 3 + 1] * 587 + b[p * 3 + 2] * 114) ~/ 1000;
    }
    return out;
  }
}

/// Share (%) of output pixels that lie outside the true page: desk, keyboard, shadowed table — anything that is
/// not paper. Sampled every [step] pixels.
double backgroundFraction(OutputMap m, {int step = 2}) {
  var outside = 0, all = 0;
  for (var y = 0; y < m.h; y += step) {
    for (var x = 0; x < m.w; x += step) {
      all++;
      if (!OutputMap.inside(m.page(x, y))) outside++;
    }
  }
  return 100 * outside / all;
}

int _median(List<int> v) {
  v.sort();
  return v[v.length ~/ 2];
}

/// Paper whiteness and evenness: an 8 × 10 grid of cells over the output; each cell's value is the median luma of
/// its paper pixels (inside the true page and, with a [mask], on clean paper of the content; without one every
/// pixel counts — text is sparse, so a cell median is paper anyway). Returns the darkest cell, the 5th percentile
/// and the share of cells ≥ 235. Cells with too few paper samples are skipped.
({int min, int p5, double share235, int cells}) paperUniformity(OutputMap m, {ContentMask? mask, int step = 2}) {
  final cells = List.generate(80, (_) => <int>[]);
  for (var y = 0; y < m.h; y += step) {
    for (var x = 0; x < m.w; x += step) {
      final p = m.page(x, y);
      if (!OutputMap.inside(p)) continue;
      if (mask != null && !mask.cleanPaperAt(p.x, p.y)) continue;
      cells[(y * 10 ~/ m.h) * 8 + x * 8 ~/ m.w].add(m.luma[y * m.w + x]);
    }
  }
  final meds = [
    for (final c in cells)
      if (c.length >= 40) _median(c),
  ]..sort();
  if (meds.isEmpty) return (min: 0, p5: 0, share235: 0, cells: 0);
  return (min: meds.first, p5: meds[(meds.length * .05).floor()], share235: meds.where((v) => v >= 235).length / meds.length, cells: meds.length);
}

/// Median paper luma − median ink luma over the true page. Paper = clean paper of the content [mask] warped the
/// same way as the output; ink = at every ink pixel of the mask, the darkest output pixel within ±1 % of the long
/// edge (the stroke itself, wherever the warp's trim/inset shifted it by a few px). Without a mask (real photos)
/// ink = the darkest 1 % of page pixels. A thin stroke blurred by the optics never reaches full black, so this
/// measures legibility, not the content's own contrast.
({int paper, int ink, int contrast}) inkContrast(OutputMap m, {ContentMask? mask, int step = 2}) {
  final paper = <int>[], ink = <int>[];
  final r = (math.max(m.w, m.h) * .01).round();
  for (var y = 0; y < m.h; y += step) {
    for (var x = 0; x < m.w; x += step) {
      final p = m.page(x, y);
      if (!OutputMap.inside(p)) continue;
      final l = m.luma[y * m.w + x];
      if (mask == null) {
        paper.add(l);
      } else if (mask.cleanPaperAt(p.x, p.y)) {
        paper.add(l);
      } else if (mask.at(p.x, p.y) == Inkness.ink) {
        var darkest = 255;
        for (var yy = math.max(0, y - r); yy <= math.min(m.h - 1, y + r); yy++) {
          for (var xx = math.max(0, x - r); xx <= math.min(m.w - 1, x + r); xx++) {
            darkest = math.min(darkest, m.luma[yy * m.w + xx]);
          }
        }
        ink.add(darkest);
      }
    }
  }
  if (mask == null) {
    paper.sort();
    ink.addAll(paper.sublist(0, math.max(1, paper.length ~/ 100)));
  }
  if (paper.isEmpty || ink.isEmpty) return (paper: 0, ink: 0, contrast: 0);
  final pm = _median(paper), im = _median(ink);
  return (paper: pm, ink: im, contrast: pm - im);
}

/// Colour fidelity over the content's coloured areas ([ContentMask] coloured interior): mean output chroma (channel
/// spread) ÷ mean printed chroma, and mean output luma − printed luma (> 0 = washed out, < 0 = darker). Null when the
/// page has no colour.
({double chroma, double dLuma})? colourFidelity(OutputMap m, img.Image out, ContentMask mask, {int step = 2}) {
  final ob = out.getBytes(order: img.ChannelOrder.rgb);
  double luma(Uint8List b, int o) => b[o] * .299 + b[o + 1] * .587 + b[o + 2] * .114;
  double chroma(Uint8List b, int o) => (math.max(b[o], math.max(b[o + 1], b[o + 2])) - math.min(b[o], math.min(b[o + 1], b[o + 2]))).toDouble();
  var n = 0;
  var cIn = 0.0, cOut = 0.0, dl = 0.0;
  for (var y = 0; y < m.h; y += step) {
    for (var x = 0; x < m.w; x += step) {
      final p = m.page(x, y);
      if (!OutputMap.inside(p)) continue;
      final i = mask._idx(p.x, p.y);
      if (mask._colour[i] == 0) continue;
      final o = (y * m.w + x) * 3;
      n++;
      cIn += chroma(mask._rgb, i * 3);
      cOut += chroma(ob, o);
      dl += luma(ob, o) - luma(mask._rgb, i * 3);
    }
  }
  return n < 100 ? null : (chroma: cOut / cIn, dLuma: dl / n);
}

/// Corners of the output whose 3 % × 3 % block is darker than 0.6 × the paper level (median of the central 60 %):
/// the black triangles a wrong homography or an off-frame corner leaves. Empty = fine. With the output [map] and
/// the content [mask], a corner whose block is mostly the page's own non-paper content (a dark header band printed
/// into the corner) is skipped: the metric is about desk / black fill, not about what the page shows there.
List<String> darkCornerTriangles(img.Image out, {OutputMap? map, ContentMask? mask}) {
  final w = out.width, h = out.height, l = OutputMap._lumaOf(out);
  final centre = <int>[
    for (var y = h ~/ 5; y < h * 4 ~/ 5; y += 3)
      for (var x = w ~/ 5; x < w * 4 ~/ 5; x += 3) l[y * w + x],
  ];
  final paper = _median(centre), bw = math.max(2, (w * .03).round()), bh = math.max(2, (h * .03).round());
  final bad = <String>[];
  for (final (name, x0, y0) in [('TL', 0, 0), ('TR', w - bw, 0), ('BR', w - bw, h - bh), ('BL', 0, h - bh)]) {
    final v = <int>[];
    var content = 0;
    for (var y = y0; y < y0 + bh; y++) {
      for (var x = x0; x < x0 + bw; x++) {
        v.add(l[y * w + x]);
        if (map != null && mask != null) {
          final p = map.page(x, y);
          if (OutputMap.inside(p) && mask.at(p.x, p.y) != Inkness.paper) content++; // off-page (desk) counts as paper expected
        }
      }
    }
    if (content * 2 > v.length) continue;
    if (_median(v) < .6 * paper) bad.add(name);
  }
  return bad;
}

/// Desk left along the output's edges (round 8 #31: no background in document mode, clean bounds): the share (%) of
/// the outermost 2-px ring that is visibly darker than the paper (by more than 25 levels) while the page 12 px
/// further in is paper: a seam or a sliver of desk the outline missed. Content printed up to the edge (dark further
/// in too) does not count. Pure pixels, no ground truth: the real photos are judged too.
double edgeSeams(img.Image out) {
  final w = out.width, h = out.height, l = OutputMap._lumaOf(out);
  final centre = <int>[
    for (var y = h ~/ 5; y < h * 4 ~/ 5; y += 3)
      for (var x = w ~/ 5; x < w * 4 ~/ 5; x += 3) l[y * w + x],
  ]..sort();
  final paper = centre[(centre.length * .9).floor()];
  const depth = 12;
  var ring = 0, seams = 0;
  for (var y = 0; y < h; y++) {
    for (var x = 0; x < w; x++) {
      if (x >= 2 && y >= 2 && x < w - 2 && y < h - 2) continue;
      ring++;
      final ix = x < 2 ? depth : (x >= w - 2 ? w - 1 - depth : x), iy = y < 2 ? depth : (y >= h - 2 ? h - 1 - depth : y);
      if (l[y * w + x] < paper - 25 && l[iy * w + ix] >= paper - 15) seams++;
    }
  }
  return 100 * seams / ring;
}

// ───────────────────────────── round 11: colour fidelity ─────────────────────────────

/// sRGB 0..255 → CIELAB (D65).
List<double> lab(num r, num g, num b) {
  double lin(num v) => v / 255 <= .04045 ? v / 255 / 12.92 : math.pow((v / 255 + .055) / 1.055, 2.4).toDouble();
  final rl = lin(r), gl = lin(g), bl = lin(b);
  final x = (rl * .4124 + gl * .3576 + bl * .1805) / .95047, y = rl * .2126 + gl * .7152 + bl * .0722, z = (rl * .0193 + gl * .1192 + bl * .9505) / 1.08883;
  double f(double t) => t > 216 / 24389 ? math.pow(t, 1 / 3).toDouble() : (24389 / 27 * t + 16) / 116;
  final fx = f(x), fy = f(y), fz = f(z);
  return [116 * fy - 16, 500 * (fx - fy), 200 * (fy - fz)];
}

/// CIEDE2000 colour difference between two Lab colours (Sharma, Wu & Dalal 2005).
double deltaE2000(List<double> a, List<double> b) {
  double deg(double r) => r * 180 / math.pi;
  double rad(double d) => d * math.pi / 180;
  final c1 = math.sqrt(a[1] * a[1] + a[2] * a[2]), c2 = math.sqrt(b[1] * b[1] + b[2] * b[2]), cm = (c1 + c2) / 2;
  final g = .5 * (1 - math.sqrt(math.pow(cm, 7) / (math.pow(cm, 7) + math.pow(25, 7))));
  final a1 = a[1] * (1 + g), a2 = b[1] * (1 + g);
  final cp1 = math.sqrt(a1 * a1 + a[2] * a[2]), cp2 = math.sqrt(a2 * a2 + b[2] * b[2]);
  double hue(double bb, double aa) => (bb == 0 && aa == 0) ? 0 : (deg(math.atan2(bb, aa)) + 360) % 360;
  final h1 = hue(a[2], a1), h2 = hue(b[2], a2);
  final dl = b[0] - a[0], dc = cp2 - cp1;
  var dh = 0.0;
  if (cp1 * cp2 != 0) {
    dh = h2 - h1;
    if (dh > 180) dh -= 360;
    if (dh < -180) dh += 360;
  }
  final dH = 2 * math.sqrt(cp1 * cp2) * math.sin(rad(dh / 2));
  final lm = (a[0] + b[0]) / 2, cpm = (cp1 + cp2) / 2;
  var hm = h1 + h2;
  if (cp1 * cp2 != 0) {
    hm = (h1 - h2).abs() <= 180 ? (h1 + h2) / 2 : ((h1 + h2) < 360 ? (h1 + h2 + 360) / 2 : (h1 + h2 - 360) / 2);
  }
  final t = 1 - .17 * math.cos(rad(hm - 30)) + .24 * math.cos(rad(2 * hm)) + .32 * math.cos(rad(3 * hm + 6)) - .2 * math.cos(rad(4 * hm - 63));
  final sl = 1 + .015 * math.pow(lm - 50, 2) / math.sqrt(20 + math.pow(lm - 50, 2)), sc = 1 + .045 * cpm, sh = 1 + .015 * cpm * t;
  final rt = -2 * math.sqrt(math.pow(cpm, 7) / (math.pow(cpm, 7) + math.pow(25, 7))) * math.sin(rad(60 * math.exp(-math.pow((hm - 275) / 25, 2))));
  return math.sqrt(math.pow(dl / sl, 2) + math.pow(dc / sc, 2) + math.pow(dH / sh, 2) + rt * (dc / sc) * (dH / sh));
}

/// Mean CIEDE2000 between two same-size images (matched pixel for pixel: the same warp), every [step]-th pixel,
/// skipping a 3 % border (the inset / trim may differ by a pixel between filters).
double meanDeltaE(img.Image a, img.Image b, {int step = 4}) {
  final w = math.min(a.width, b.width), h = math.min(a.height, b.height);
  final mx = (w * .03).round(), my = (h * .03).round();
  var s = 0.0, n = 0;
  for (var y = my; y < h - my; y += step) {
    for (var x = mx; x < w - mx; x += step) {
      final p = a.getPixel(x, y), q = b.getPixel(x, y);
      s += deltaE2000(lab(p.r, p.g, p.b), lab(q.r, q.g, q.b));
      n++;
    }
  }
  return n == 0 ? 0 : s / n;
}

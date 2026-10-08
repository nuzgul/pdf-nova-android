import 'dart:math' as math;
import 'dart:typed_data';

import 'package:image/image.dart' as img;

import 'scan_processing.dart';

/// What can lie over a page without being part of it (round 8 #29).
enum ObjectKind { finger, pen, clip }

/// A foreign object found with high confidence: what it is and the region a removal fills (cells over the warped,
/// unturned page, grown 1.5 mm around the object).
class ForeignObject {
  const ForeignObject(this.kind, this.mask);
  final ObjectKind kind;
  final EraseMask mask;
}

/// Conservative detector of obvious foreign objects over the paper (round 8 #29), on the warped, unturned page before
/// any enhancement (judged at ≤ 800 px; [pageMm] = the page's long side, A4 by default). It only reports what it is
/// sure of; the review offers removal and nothing is removed without a tap.
/// 1. Paper and content as the illumination stage sees them ([flattenIllumination]: shadows gone, colours kept);
///    non-paper = luma < 200 or a channel spread ≥ 45.
/// 2. Only what is thick: at least 3 mm from any paper (6 mm across). Text, rules, handwriting and signatures
///    never are, so they can never be reported. The thick cores are grown back into the non-paper around them.
///    An object found also takes its shadow (light grey next to it, up to 3 mm out, away from text) into the region a
///    removal fills.
/// 3. Each such region is a candidate when it covers 80 mm² … 12 % of the page and touches at most two sides, then:
///    finger = skin-coloured (YCbCr) over 60 % of it, entering from one side (contact ≤ 35 % of that side, reaching in
///    at least 0.4 × its contact width); pen = a bar 4–20 mm wide, ≥ 4 × as long, lying ≥ 5° off the page axes
///    (printed bars, bands and table rows follow the axes); clip = a compact object entering from one side, not
///    skin, 8–60 mm wide, reaching ≥ 6 mm in. All three must be shaded (the photo's luma σ ≥ 6 over the core, or
///    its middle ≥ 4 levels brighter than its rim: [_rise]): a printed solid fill is flat. Anything else is left
///    alone: a printed photo or logo (no side, not a tilted bar), a header band (three sides), a desk strip along a
///    side (contact too long for its depth).
// ponytail: the mm scale assumes an A4-sized page; on a receipt or a card a finger looks bigger than 12 % of the page
// and is left (never wrongly removed). Pass the scan mode's paper size if small documents need it.
List<ForeignObject> findForeignObjects(img.Image page, {double pageMm = 297}) {
  final long = math.max(page.width, page.height);
  var im = long > 800 ? (page.width >= page.height ? shrinkAverage(page, width: 800) : shrinkAverage(page, height: 800)) : img.Image.from(page);
  if (im.numChannels != 3 || im.hasPalette || im.format != img.Format.uint8) im = im.convert(format: img.Format.uint8, numChannels: 3);
  final w = im.width, h = im.height, n = w * h;
  final photo = im.getBytes(order: img.ChannelOrder.rgb);
  // Shading is judged on the photo's own luma: the illumination stage can clip a light object (a finger's red).
  final shade = Uint8List(n), luma = Uint8List(n), non = Uint8List(n);
  for (var p = 0; p < n; p++) {
    shade[p] = (photo[p * 3] * 299 + photo[p * 3 + 1] * 587 + photo[p * 3 + 2] * 114) ~/ 1000;
  }
  flattenIllumination(im);
  final rgb = im.getBytes(order: img.ChannelOrder.rgb); // the flattened page
  final mm = math.max(w, h) / pageMm; // px per mm
  for (var p = 0; p < n; p++) {
    final r = rgb[p * 3], g = rgb[p * 3 + 1], b = rgb[p * 3 + 2];
    luma[p] = (r * 299 + g * 587 + b * 114) ~/ 1000;
    if (luma[p] < 200 || math.max(r, math.max(g, b)) - math.min(r, math.min(g, b)) >= 45) non[p] = 1;
  }
  final dist = _chamfer(non, w, h), r3 = (3 * mm).round(), core = 3 * r3;
  final lab = Int32List(n);
  final cw = (w + 3) ~/ 4, chh = (h + 3) ~/ 4; // EraseMask cells: ≈ 4 px here, spanning the page exactly
  final out = <ForeignObject>[];
  var id = 0;
  for (var s = 0; s < n; s++) {
    if (dist[s] < core || lab[s] != 0) continue;
    id++;
    // The thick core (8-connected), then grown into the non-paper around it by its radius + 2 px.
    final region = <int>[s];
    lab[s] = id;
    for (var head = 0; head < region.length; head++) {
      final p = region[head], x = p % w, y = p ~/ w;
      for (var dy = -1; dy <= 1; dy++) {
        for (var dx = -1; dx <= 1; dx++) {
          final nx = x + dx, ny = y + dy;
          if (nx < 0 || ny < 0 || nx >= w || ny >= h) continue;
          final q = ny * w + nx;
          if (lab[q] == 0 && dist[q] >= core) {
            lab[q] = id;
            region.add(q);
          }
        }
      }
    }
    final coreCount = region.length;
    var frontier = List.of(region);
    for (var step = 0; step < r3 + 2 && frontier.isNotEmpty; step++) {
      final next = <int>[];
      for (final p in frontier) {
        final x = p % w, y = p ~/ w;
        for (final q in [if (x > 0) p - 1, if (x + 1 < w) p + 1, if (y > 0) p - w, if (y + 1 < h) p + w]) {
          if (lab[q] == 0 && non[q] != 0) {
            lab[q] = id;
            region.add(q);
            next.add(q);
          }
        }
      }
      frontier = next;
    }
    final kind = _classify(region, coreCount, rgb, shade, dist, w, h, mm);
    if (kind == null) continue;
    // Its shadow goes with it: the light grey touching it (175–237: not paper, not ink), up to 3 mm out, but never
    // within 2 px of anything darker (a letter's edge is grey too). Without this a crisp shadow edge stayed as a
    // grey line where the finger had been.
    frontier = List.of(region);
    for (var step = 0; step < (3 * mm).round() && frontier.isNotEmpty; step++) {
      final next = <int>[];
      for (final p in frontier) {
        final x = p % w, y = p ~/ w;
        for (final q in [if (x > 0) p - 1, if (x + 1 < w) p + 1, if (y > 0) p - w, if (y + 1 < h) p + w]) {
          if (lab[q] == 0 && luma[q] >= 175 && luma[q] < 238 && !_nearInk(luma, lab, q, w, h)) {
            lab[q] = id;
            region.add(q);
            next.add(q);
          }
        }
      }
      frontier = next;
    }
    // The region grown by 1.5 mm (soft edge, a pixel of misregistration between this page and the export's), as cells.
    final grow = (1.5 * mm).round(), cells = Uint8List(cw * chh);
    for (final p in region) {
      final x = p % w, y = p ~/ w;
      final cx0 = math.max(0, x - grow) * cw ~/ w, cx1 = math.min(w - 1, x + grow) * cw ~/ w;
      final cy0 = math.max(0, y - grow) * chh ~/ h, cy1 = math.min(h - 1, y + grow) * chh ~/ h;
      for (var cy = cy0; cy <= cy1; cy++) {
        cells.fillRange(cy * cw + cx0, cy * cw + cx1 + 1, 1);
      }
    }
    out.add(ForeignObject(kind, EraseMask(cw, chh, cells)));
  }
  return out;
}

/// Which object [region] is (its first [coreCount] pixels are the thick core; [rgb] the flattened page, [shade] the
/// photo's luma), or null when not sure: see [findForeignObjects].
ObjectKind? _classify(List<int> region, int coreCount, Uint8List rgb, Uint8List shade, Int32List dist, int w, int h, double mm) {
  final area = region.length;
  if (area < 80 * mm * mm || area > .12 * w * h) return null;
  var sx = 0.0, sy = 0.0, sxx = 0.0, syy = 0.0, sxy = 0.0;
  var skin = 0, minX = w, maxX = 0, minY = h, maxY = 0;
  final edge = [0, 0, 0, 0]; // pixels within 2 px of the top, bottom, left, right side
  for (final p in region) {
    final x = p % w, y = p ~/ w;
    sx += x;
    sy += y;
    sxx += x * x;
    syy += y * y;
    sxy += x * y;
    minX = math.min(minX, x);
    maxX = math.max(maxX, x);
    minY = math.min(minY, y);
    maxY = math.max(maxY, y);
    if (y < 2) edge[0]++;
    if (y >= h - 2) edge[1]++;
    if (x < 2) edge[2]++;
    if (x >= w - 2) edge[3]++;
    if (_skin(rgb[p * 3], rgb[p * 3 + 1], rgb[p * 3 + 2])) skin++;
  }
  final touched = [
    for (var k = 0; k < 4; k++)
      if (edge[k] >= 6) k,
  ];
  if (touched.length > 2) return null;
  // Shading: a printed solid fill is flat; a finger, a pen, a clip are round (or shiny). A camera that flattens
  // contrast (σ 3.3 on the emulator's finger) still shows the round body's middle brighter than its rim ([_rise]).
  var m = 0.0, m2 = 0.0;
  for (var i = 0; i < coreCount; i++) {
    m += shade[region[i]];
    m2 += shade[region[i]] * shade[region[i]];
  }
  m /= coreCount;
  final sigma = math.sqrt(math.max(0, m2 / coreCount - m * m)), rise = _rise(region, coreCount, shade, dist);
  if (sigma < 6 && rise < 4) return null;
  // Shape: principal axes (a uniform bar of length L has variance L² / 12 along it).
  final mx = sx / area, my = sy / area, a = sxx / area - mx * mx, c = syy / area - my * my, b = sxy / area - mx * my;
  final half = math.sqrt((a - c) * (a - c) / 4 + b * b);
  final len = math.sqrt(12 * ((a + c) / 2 + half)) / mm, wid = math.sqrt(12 * math.max(0, (a + c) / 2 - half)) / mm;
  final angle = (0.5 * math.atan2(2 * b, a - c) * 180 / math.pi).abs() % 90, tilt = math.min(angle, 90 - angle);
  if (touched.length == 1) {
    final side = touched.single, along = side < 2 ? w : h;
    final contact = edge[side] / 2; // two rows of pixels
    final depth =
        switch (side) {
          0 => maxY + 1,
          1 => h - minY,
          2 => maxX + 1,
          _ => w - minX,
        } /
        mm;
    final entering = contact <= .35 * along && depth >= .4 * contact / mm;
    if (entering && skin >= .6 * area) return ObjectKind.finger;
    if (entering && skin < .2 * area && contact / mm >= 8 && contact / mm <= 60 && depth >= 6 && len < 4 * wid) return ObjectKind.clip;
  }
  if (len >= 4 * wid && wid >= 4 && wid <= 20 && tilt >= 5) return ObjectKind.pen;
  return null;
}

/// How much brighter the core's middle is than its rim (luma levels): the least-squares slope of the photo's luma
/// on the distance from the paper, times the core's depth. A round body under a lamp (a finger, a pen, a clip) is
/// lit most where it faces up, so it rises; a printed solid fill is flat, and the camera's blur only lightens its
/// rim (paper bleeds in), so it never rises.
double _rise(List<int> region, int coreCount, Uint8List shade, Int32List dist) {
  var sd = 0.0, sdd = 0.0, sl = 0.0, sdl = 0.0, lo = 1 << 30, hi = 0;
  for (var i = 0; i < coreCount; i++) {
    final d = dist[region[i]], l = shade[region[i]];
    sd += d;
    sdd += d * d;
    sl += l;
    sdl += d * l;
    lo = math.min(lo, d);
    hi = math.max(hi, d);
  }
  final varD = sdd / coreCount - (sd / coreCount) * (sd / coreCount);
  if (varD <= 0) return 0;
  return (sdl / coreCount - sd / coreCount * sl / coreCount) / varD * (hi - lo);
}

/// Whether a pixel within 2 px of [q] is darker than 175 and not part of the object (labelled): text, a rule.
bool _nearInk(Uint8List luma, Int32List lab, int q, int w, int h) {
  final x = q % w, y = q ~/ w;
  for (var yy = math.max(0, y - 2); yy <= math.min(h - 1, y + 2); yy++) {
    for (var xx = math.max(0, x - 2); xx <= math.min(w - 1, x + 2); xx++) {
      final i = yy * w + xx;
      if (luma[i] < 175 && lab[i] == 0) return true;
    }
  }
  return false;
}

/// Skin in YCbCr (the usual Cb 77–127, Cr 133–180 box), red over blue and a red-to-orange hue (green nearer blue
/// than red): a pale yellow highlighter falls in the box, not in the hue.
bool _skin(int r, int g, int b) {
  final cb = 128 - .168736 * r - .331264 * g + .5 * b, cr = 128 + .5 * r - .418688 * g - .081312 * b;
  return r > b + 20 && g - b < .6 * (r - b) && cb >= 77 && cb <= 127 && cr >= 133 && cr <= 180;
}

/// Distance of every non-paper pixel to the nearest paper pixel, × 3 (two-pass 3-4 chamfer). Outside the image is
/// not paper: an object entering from the edge is as thick there as further in.
Int32List _chamfer(Uint8List non, int w, int h) {
  const far = 1 << 28;
  final d = Int32List(w * h);
  for (var p = 0; p < d.length; p++) {
    d[p] = non[p] == 0 ? 0 : far;
  }
  for (var y = 0; y < h; y++) {
    for (var x = 0; x < w; x++) {
      final p = y * w + x;
      if (d[p] == 0) continue;
      var v = d[p];
      if (x > 0) v = math.min(v, d[p - 1] + 3);
      if (y > 0) {
        v = math.min(v, d[p - w] + 3);
        if (x > 0) v = math.min(v, d[p - w - 1] + 4);
        if (x + 1 < w) v = math.min(v, d[p - w + 1] + 4);
      }
      d[p] = v;
    }
  }
  for (var y = h - 1; y >= 0; y--) {
    for (var x = w - 1; x >= 0; x--) {
      final p = y * w + x;
      if (d[p] == 0) continue;
      var v = d[p];
      if (x + 1 < w) v = math.min(v, d[p + 1] + 3);
      if (y + 1 < h) {
        v = math.min(v, d[p + w] + 3);
        if (x + 1 < w) v = math.min(v, d[p + w + 1] + 4);
        if (x > 0) v = math.min(v, d[p + w - 1] + 4);
      }
      d[p] = v;
    }
  }
  return d;
}

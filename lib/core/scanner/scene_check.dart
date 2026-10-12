import 'dart:math' as math;
import 'dart:typed_data';

import 'edge_detect.dart';

/// Round 14: what the outline the live detector leads with holds, on the live frame (luma + the two chroma planes of
/// [downsampleLuma]): the share of paper (at least 60 % as bright as the frame's white, its brightest 5 %, and
/// near-neutral once the light's tint is taken out) and of clearly coloured pixels, over a 16 × 16 grid inside [q].
({double paper, double coloured}) surfaceShares(Uint8List gray, Uint8List chroma, Uint8List chroma2, int w, int h, Quad q) {
  final hist = List.filled(256, 0);
  for (final v in gray) {
    hist[v]++;
  }
  var white = 255, seen = 0;
  while (white > 1 && (seen += hist[white]) < gray.length * .05) {
    white--;
  }
  // The light's tint: the mean chroma of the brightest pixels, when it is small (a red card's own white is not light).
  var t1 = 0.0, t2 = 0.0, n = 0;
  for (var i = 0; i < gray.length; i++) {
    if (gray[i] >= .9 * white) {
      t1 += chroma[i] - 128;
      t2 += chroma2[i] - 128;
      n++;
    }
  }
  final tinted = n > 0 && math.sqrt(t1 * t1 + t2 * t2) / n < 20;
  final tint1 = tinted ? t1 / n : 0.0, tint2 = tinted ? t2 / n : 0.0;
  var paper = 0, coloured = 0;
  for (var j = 0; j < 16; j++) {
    for (var k = 0; k < 16; k++) {
      final s = .08 + .84 * k / 15, t = .08 + .84 * j / 15;
      final x = (1 - t) * ((1 - s) * q.tl.x + s * q.tr.x) + t * ((1 - s) * q.bl.x + s * q.br.x);
      final y = (1 - t) * ((1 - s) * q.tl.y + s * q.tr.y) + t * ((1 - s) * q.bl.y + s * q.br.y);
      final i = (y * (h - 1)).round().clamp(0, h - 1) * w + (x * (w - 1)).round().clamp(0, w - 1);
      final a = chroma[i] - 128 - tint1, b = chroma2[i] - 128 - tint2;
      final col = math.sqrt(a * a + b * b);
      if (gray[i] >= .6 * white && col < 16) paper++;
      if (col >= 26) coloured++;
    }
  }
  return (paper: paper / 256, coloured: coloured / 256);
}

/// AUTO's object rule ([classifyScan]: paper share < 0.4 or coloured share ≥ 25 %) on [surfaceShares]: the live
/// outline holds a box, a card or foil, where Google's scanner does better than ours (round 14).
// ponytail: colour only; a white box reads as paper and stays ours (the manual Google button covers it).
bool isObjectSurface(({double paper, double coloured}) s) => s.paper < .4 || s.coloured >= .25;

/// The outline is what the user aims at: its centre within 20 % (of the visible size) of the view's centre. A bare
/// desk's mouse pad or keyboard leads too, but off-centre (22–25 % on the synthetic desks; aimed objects ≤ 15 % on the
/// owner's photos and the emulator).
bool isAimedAt(Quad q, NRect visible) {
  final p = q.points;
  final cx = p.fold(0.0, (a, e) => a + e.x) / 4, cy = p.fold(0.0, (a, e) => a + e.y) / 4;
  return ((cx - (visible.x0 + visible.x1) / 2) / (visible.x1 - visible.x0)).abs() <= .2 && ((cy - (visible.y0 + visible.y1) / 2) / (visible.y1 - visible.y0)).abs() <= .2;
}

/// Round 14's automatic switch to Google's scanner, per live frame: the leading outline is aimed at and holds an
/// object. Measured on the live path (docs/round14/PROGRESS.md): 5 / 10 owner object photos, 8 / 9 synthetic objects,
/// 0 / 16 document scenes, 0 / 10 bare desks.
bool isAimedObject(Uint8List gray, Uint8List chroma, Uint8List chroma2, int w, int h, Quad q, NRect visible) => isAimedAt(q, visible) && isObjectSurface(surfaceShares(gray, chroma, chroma2, w, h, q));

import 'dart:math' as math;
import 'dart:typed_data';

import 'package:image/image.dart' as img;

/// What a scanned surface is, for the processing profile AUTO picks (round 11 #19, #24):
/// paper = white paper with dark text (shadows out, paper white, text crisp); colorDocument = white paper with
/// colour areas (shadows out, colours kept at their own saturation and depth); object = a coloured planar surface
/// (a carton, a card, packaging: geometry, realistic exposure and white balance, nothing whitened).
enum ScanProfile { paper, colorDocument, object }

/// Colour statistics of an image: mean saturation (HSV, (max − min) / max over pixels brighter than 20), the share of
/// highlight-clipped pixels (a channel at 254–255) and mean luma. Used by the classifier and the QA diagnostics
/// (before / after processing).
class ColourStats {
  const ColourStats(this.saturation, this.clipped, this.luma);
  final double saturation; // 0..1
  final double clipped; // 0..1
  final double luma; // 0..255
  @override
  String toString() => 'sat ${saturation.toStringAsFixed(3)} clip ${(clipped * 100).toStringAsFixed(2)} % luma ${luma.toStringAsFixed(0)}';
}

/// [ColourStats] of [im] (every [step]-th pixel each way).
ColourStats colourStats(img.Image im, {int step = 2}) {
  final ch = im.numChannels.clamp(1, 3);
  final b = im.getBytes(order: ch == 1 ? img.ChannelOrder.red : img.ChannelOrder.rgb);
  final w = im.width, h = im.height;
  var sat = 0.0, satN = 0, clip = 0, n = 0, luma = 0.0;
  for (var y = 0; y < h; y += step) {
    for (var x = 0; x < w; x += step) {
      final o = (y * w + x) * ch;
      final r = b[o], g = ch == 1 ? r : b[o + 1], bl = ch == 1 ? r : b[o + 2];
      final mx = math.max(r, math.max(g, bl)), mn = math.min(r, math.min(g, bl));
      n++;
      luma += r * .299 + g * .587 + bl * .114;
      if (mx >= 254) clip++;
      if (mx > 20) {
        sat += (mx - mn) / mx;
        satN++;
      }
    }
  }
  return ColourStats(satN == 0 ? 0 : sat / satN, n == 0 ? 0 : clip / n, n == 0 ? 0 : luma / n);
}

/// The classifier's verdict and the measurements behind it (shown in the QA diagnostics).
class ProfileGuess {
  const ProfileGuess(this.profile, {required this.paperShare, required this.colouredShare, required this.darkShare, required this.saturation});
  final ScanProfile profile;
  final double paperShare; // near-neutral and bright relative to the surface's white: paper
  final double colouredShare; // clearly coloured (saturation ≥ 0.3 after the white estimate)
  final double darkShare; // luma < 25 % of the surface's white
  final double saturation; // mean saturation after the white estimate
  @override
  String toString() =>
      '${profile.name} (paper ${(paperShare * 100).round()} %, coloured ${(colouredShare * 100).round()} %, dark ${(darkShare * 100).round()} %, sat ${saturation.toStringAsFixed(2)})';
}

/// Paper, colour document or coloured object, from the warped page before any enhancement (round 11 #19). Judged on a
/// ≤ 160-px copy, relative to the surface's own white (the mean colour of its brightest tenth, taken as the light's
/// colour only when it is near-neutral: a warm lamp on white paper is still paper, a red carton is not):
/// - paper: near-neutral (saturation < 0.18) and at least 55 % as bright as that white;
/// - coloured: saturation ≥ 0.3;
/// - paper share < 0.4, or coloured share ≥ 25 % → object (a carton, a card, packaging, a dark surface; a colour
///   document's figures and fills rarely cover a quarter of the page: the owner's half-white, half-red loyalty card
///   was whitened as a colour document, its crimson turned bright red); otherwise coloured share ≥ 4 % → colour
///   document, else paper.
// ponytail: global shares, no layout or text analysis; a mostly white carton is processed as a colour document
// (its white really is white). Add a text-density term if real cartons show it.
ProfileGuess classifyScan(img.Image page) {
  final long = math.max(page.width, page.height);
  final step = math.max(1, (long / 160).ceil());
  final ch = page.numChannels.clamp(1, 3);
  if (ch == 1) return const ProfileGuess(ScanProfile.paper, paperShare: 1, colouredShare: 0, darkShare: 0, saturation: 0);
  final b = page.getBytes(order: img.ChannelOrder.rgb);
  final w = page.width, h = page.height;
  final px = <int>[];
  for (var y = step ~/ 2; y < h; y += step) {
    for (var x = step ~/ 2; x < w; x += step) {
      px.add((y * w + x) * 3);
    }
  }
  if (px.isEmpty) return const ProfileGuess(ScanProfile.paper, paperShare: 1, colouredShare: 0, darkShare: 0, saturation: 0);
  int lum(int o) => (b[o] * 299 + b[o + 1] * 587 + b[o + 2] * 114) ~/ 1000;
  final byLum = [...px]..sort((a, c) => lum(c).compareTo(lum(a)));
  final top = byLum.take(math.max(1, byLum.length ~/ 10));
  var wr = 0.0, wg = 0.0, wb = 0.0;
  for (final o in top) {
    wr += b[o];
    wg += b[o + 1];
    wb += b[o + 2];
  }
  final k = top.length;
  wr /= k;
  wg /= k;
  wb /= k;
  final wMax = math.max(wr, math.max(wg, wb)), wMin = math.min(wr, math.min(wg, wb));
  // The white's tint is the light's only when it is near-neutral; a saturated "white" is the surface's own colour.
  final neutralWhite = wMax > 0 && (wMax - wMin) / wMax < .25;
  final gr = neutralWhite ? wMax / math.max(wr, 1) : 1.0, gg = neutralWhite ? wMax / math.max(wg, 1) : 1.0, gb = neutralWhite ? wMax / math.max(wb, 1) : 1.0;
  final white = math.max(wMax, 1.0);
  var paper = 0, coloured = 0, dark = 0;
  var sat = 0.0;
  for (final o in px) {
    final r = b[o] * gr, g = b[o + 1] * gg, bl = b[o + 2] * gb;
    final mx = math.max(r, math.max(g, bl)), mn = math.min(r, math.min(g, bl));
    final s = mx <= 1 ? 0.0 : (mx - mn) / mx;
    sat += s;
    final l = r * .299 + g * .587 + bl * .114;
    if (l < .25 * white) dark++;
    if (s < .18 && l >= .55 * white) paper++;
    if (s >= .3 && mx > 40) coloured++;
  }
  final n = px.length;
  final ps = paper / n, cs = coloured / n;
  final profile = ps < .4 || cs >= .25 ? ScanProfile.object : (cs >= .04 ? ScanProfile.colorDocument : ScanProfile.paper);
  return ProfileGuess(profile, paperShare: ps, colouredShare: cs, darkShare: dark / n, saturation: sat / n);
}

/// sRGB (0..255) → linear light (0..1), as a 256-entry table.
final Float32List srgbToLinear = Float32List.fromList([
  for (var v = 0; v < 256; v++) v / 255 <= .04045 ? v / 255 / 12.92 : math.pow((v / 255 + .055) / 1.055, 2.4).toDouble(),
]);

/// Linear light (0..1) → sRGB 0..255, through a 4096-entry table ([linearToSrgb]).
final Uint8List _toSrgb = Uint8List.fromList([
  for (var i = 0; i < 4096; i++) (255 * (i / 4095 <= .0031308 ? 12.92 * i / 4095 : 1.055 * math.pow(i / 4095, 1 / 2.4) - .055)).round().clamp(0, 255),
]);

int linearToSrgb(double v) => _toSrgb[(v * 4095).round().clamp(0, 4095)];

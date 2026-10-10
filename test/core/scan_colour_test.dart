// Colour fidelity and text sharpening of the scan filters (round 8 #26/#27), on a flat colour page photographed
// the way a phone does: uneven lamp light, warm cast, veiling flare (blacks lifted), optical blur, noise, JPEG.
// The printed page is the ground truth every filter is measured against. PDFNOVA_SCAN_DUMP=<dir> saves the outputs.
import 'dart:io';
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:pdf_nova/core/scanner/scan_processing.dart';

const _w = 900, _h = 1260;

/// An area of the page and its printed colour; [text] = rows of a black text line on it (skipped by [_mean]).
typedef _Area = ({String name, int x0, int y0, int x1, int y1, int r, int g, int b, (int, int)? text});

const _swatches = <_Area>[
  (name: 'header', x0: 0, y0: 0, x1: 900, y1: 120, r: 0x0C, g: 0x4A, b: 0x9E, text: (40, 64)),
  (name: 'red', x0: 60, y0: 520, x1: 160, y1: 640, r: 0xC6, g: 0x28, b: 0x28, text: null),
  (name: 'green', x0: 180, y0: 520, x1: 280, y1: 640, r: 0x2E, g: 0x7D, b: 0x32, text: null),
  (name: 'orange', x0: 300, y0: 520, x1: 400, y1: 640, r: 0xF5, g: 0x7C, b: 0x00, text: null),
  (name: 'purple', x0: 420, y0: 520, x1: 520, y1: 640, r: 0x6A, g: 0x1B, b: 0x9A, text: null),
  (name: 'highlight', x0: 60, y0: 670, x1: 520, y1: 730, r: 0xFF, g: 0xEB, b: 0x7A, text: (694, 702)),
  (name: 'sky', x0: 560, y0: 660, x1: 860, y1: 780, r: 0x4A, g: 0x8F, b: 0xD9, text: null),
  (name: 'hill', x0: 560, y0: 780, x1: 860, y1: 900, r: 0x2E, g: 0x6B, b: 0x3A, text: null),
];

/// Light fills of forms and invoices, each with a black text line 20 px in.
const _pastels = <_Area>[
  (name: 'paleBlue', x0: 560, y0: 160, x1: 860, y1: 260, r: 0xE3, g: 0xEE, b: 0xFA, text: (180, 186)),
  (name: 'paleYellow', x0: 560, y0: 280, x1: 860, y1: 380, r: 0xFF, g: 0xF6, b: 0xC8, text: (300, 306)),
  (name: 'paleGreen', x0: 560, y0: 400, x1: 860, y1: 500, r: 0xE2, g: 0xF3, b: 0xE4, text: (420, 426)),
  (name: 'palePink', x0: 560, y0: 520, x1: 860, y1: 620, r: 0xFC, g: 0xE4, b: 0xEC, text: (540, 546)),
];

/// The printed page: white paper, a blue header band with a white title, black and grey text lines, saturated
/// swatches, a highlighted line, a photo block (sky over a hill) and pastel boxes with text.
img.Image colourPage() {
  final im = img.Image(width: _w, height: _h)..clear(img.ColorRgb8(255, 255, 255));
  void box(int x0, int y0, int x1, int y1, int r, int g, int b) => img.fillRect(im, x1: x0, y1: y0, x2: x1 - 1, y2: y1 - 1, color: img.ColorRgb8(r, g, b));
  for (final s in [..._swatches, ..._pastels]) {
    box(s.x0, s.y0, s.x1, s.y1, s.r, s.g, s.b);
  }
  box(60, 40, 420, 64, 255, 255, 255); // white title on the header
  for (var y = 160; y < 480; y += 30) {
    final v = y % 90 == 40 ? 120 : 25; // every third line grey
    box(60, y, 520, y + 6, v, v, v);
  }
  for (final p in _pastels) {
    box(p.x0 + 20, p.text!.$1, p.x0 + 160, p.text!.$2, 25, 25, 25);
  }
  box(70, 694, 480, 702, 25, 25, 25); // the highlighted line's text
  for (var y = 940; y < 1200; y += 30) {
    box(60, y, 860, y + 6, 25, 25, 25);
  }
  return im;
}

/// The page as a phone photographs it, filling the frame: light falling off by 22 % towards the bottom right, a
/// warm cast, 16 levels of veiling flare (black ink at ≈ 40, colours greyed), noise ±4, blur, JPEG 88.
Uint8List colourPhoto(img.Image page) {
  final src = page.getBytes(order: img.ChannelOrder.rgb), out = Uint8List(_w * _h * 3);
  var seed = 5;
  for (var y = 0; y < _h; y++) {
    for (var x = 0; x < _w; x++) {
      final light = (1 - .22 * (x / _w * .4 + y / _h * .6)) * 236 / 255, o = (y * _w + x) * 3;
      seed = (seed * 1103515245 + 12345) & 0x7fffffff;
      final nz = (seed >> 16) % 801 / 100 - 4;
      for (final (c, cast) in [(0, 1.0), (1, .985), (2, .94)]) {
        out[o + c] = (src[o + c] * light * cast + 16 + nz).round().clamp(0, 255);
      }
    }
  }
  final im = img.gaussianBlur(img.Image.fromBytes(width: _w, height: _h, bytes: out.buffer, numChannels: 3, order: img.ChannelOrder.rgb), radius: 2);
  return img.encodeJpg(im, quality: 88);
}

double _luma(List<num> c) => c[0] * .299 + c[1] * .587 + c[2] * .114;
double _chroma(List<num> c) => (math.max(c[0], math.max(c[1], c[2])) - math.min(c[0], math.min(c[1], c[2]))).toDouble();

/// Hue angle in degrees (hexagonal approximation), for colours with some chroma.
double _hue(List<num> c) {
  final a = c[0] - (c[1] + c[2]) / 2, b = math.sqrt(3) / 2 * (c[1] - c[2]);
  return math.atan2(b, a) * 180 / math.pi;
}

/// Mean RGB over [a] inset by 14 px (away from the blurred edges), its text rows ± 8 px left out.
List<double> _mean(img.Image im, _Area a) {
  var r = 0.0, g = 0.0, b = 0.0, n = 0;
  for (var y = a.y0 + 14; y < a.y1 - 14; y++) {
    if (a.text != null && y >= a.text!.$1 - 8 && y < a.text!.$2 + 8) continue;
    for (var x = a.x0 + 14; x < a.x1 - 14; x++) {
      final p = im.getPixel(x, y);
      r += p.r;
      g += p.g;
      b += p.b;
      n++;
    }
  }
  return [r / n, g / n, b / n];
}

int _l(img.Image im, int x, int y) => im.getPixel(x, y).luminance.toInt();

/// Mean over columns [x0, x1) of the steepest step between two rows within [y0, y1): how crisp a text line's edges are.
double _edgeSteepness(img.Image im, int x0, int x1, int y0, int y1) {
  var s = 0.0;
  for (var x = x0; x < x1; x++) {
    var best = 0;
    for (var y = y0; y < y1; y++) {
      best = math.max(best, (_l(im, x, y + 1) - _l(im, x, y)).abs());
    }
    s += best;
  }
  return s / (x1 - x0);
}

/// Light rim along a dark text line: mean over columns of the brightest pixel in the [band] rows next to the line,
/// minus the mean of the background [plateau] rows. > 0 = a halo brighter than the background it sits on.
double _rim(img.Image im, int x0, int x1, (int, int) band, (int, int) plateau, {bool dark = false}) {
  var rim = 0.0, base = 0.0, n = 0;
  for (var x = x0; x < x1; x++) {
    var e = dark ? 255 : 0;
    for (var y = band.$1; y < band.$2; y++) {
      e = dark ? math.min(e, _l(im, x, y)) : math.max(e, _l(im, x, y));
    }
    rim += e;
    for (var y = plateau.$1; y < plateau.$2; y++) {
      base += _l(im, x, y);
      n++;
    }
  }
  final d = rim / (x1 - x0) - base / n;
  return dark ? -d : d;
}

void main() {
  final photo = colourPhoto(colourPage());
  final outs = <ScanFilter, img.Image>{};
  final plain = <ScanFilter, img.Image>{}; // sharpening off
  final dump = Platform.environment['PDFNOVA_SCAN_DUMP'];

  setUpAll(() async {
    Future<img.Image> run(ScanEdit e) async => img.decodeJpg((await processScan(photo, e, maxLongEdge: _h, quality: 95)).jpeg)!;
    for (final f in ScanFilter.values) {
      outs[f] = await run(ScanEdit(filter: f));
      plain[f] = await run(ScanEdit(filter: f, sharpen: false));
      if (dump != null) File('$dump/colour_${f.name}.png').writeAsBytesSync(img.encodePng(outs[f]!));
    }
  });

  ({double chroma, double dLuma, double hue}) swatchStats(img.Image out) {
    var cr = 0.0, dl = 0.0, hue = 0.0;
    for (final s in _swatches) {
      final m = _mean(out, s), t = [s.r, s.g, s.b];
      cr += _chroma(m) / _chroma(t) / _swatches.length;
      dl += (_luma(m) - _luma(t)) / _swatches.length;
      final dh = (_hue(m) - _hue(t)).abs();
      hue = math.max(hue, math.min(dh, 360 - dh));
    }
    return (chroma: cr, dLuma: dl, hue: hue);
  }

  test('colours keep their depth, saturation and hue; paper is clean white; pastel fills are not bleached', () {
    // Bands per filter, against the printed page: mean chroma ratio and mean luma shift of the swatches.
    // The photo itself measures chroma ×0.77 (greyed by the flare): every enhancing filter must undo that.
    const bands = {
      ScanFilter.enhanced: (chroma: (.92, 1.1), dLuma: (-12.0, 8.0)),
      ScanFilter.document: (chroma: (.98, 1.3), dLuma: (-25.0, 8.0)),
      // Round 11: Color is the COLOR DOCUMENT profile (the old faithful Auto), no longer the 1.3× "vivid" one.
      ScanFilter.color: (chroma: (.92, 1.1), dLuma: (-12.0, 8.0)),
    };
    final report = <String>[];
    for (final MapEntry(key: f, value: band) in bands.entries) {
      final out = outs[f]!, st = swatchStats(out);
      report.add('${f.name}: chroma ×${st.chroma.toStringAsFixed(2)}, Δluma ${st.dLuma.toStringAsFixed(1)}, max hue shift ${st.hue.toStringAsFixed(1)}°');
      expect(st.chroma, inInclusiveRange(band.chroma.$1, band.chroma.$2), reason: '$f saturation vs the page');
      expect(st.dLuma, inInclusiveRange(band.dLuma.$1, band.dLuma.$2), reason: '$f depth vs the page (> 0 = washed out)');
      expect(st.hue, lessThan(12), reason: '$f keeps every hue (a per-channel stretch turned the blue band violet)');
      // Black text stays neutral black (a per-channel stretch turned it dark red).
      final ink = _mean(out, (name: 'ink', x0: 86, y0: 177, x1: 494, y1: 209, r: 0, g: 0, b: 0, text: null)); // rows 191-194 of a line
      expect(_chroma(ink), lessThan(16), reason: '$f: black text neutral (${ink.map((v) => v.round()).join('/')})');
      expect(_luma(ink), lessThan(40), reason: '$f: black text black again, not flare grey');
      // Paper: white and neutral, also where the light fell off most.
      for (final p in [
        _mean(out, (name: 'paper', x0: 520, y0: 1196, x1: 900, y1: 1260, r: 0, g: 0, b: 0, text: null)),
        _mean(out, (name: 'paper', x0: 0, y0: 1196, x1: 300, y1: 1260, r: 0, g: 0, b: 0, text: null)),
      ]) {
        expect(_luma(p), greaterThan(250), reason: '$f: paper white');
        expect(_chroma(p), lessThan(5), reason: '$f: paper neutral, the lamp cast gone');
      }
      for (final s in _pastels) {
        final m = _mean(out, s), t = [s.r, s.g, s.b];
        expect(_chroma(m), greaterThan(_chroma(t) * .6), reason: '$f: ${s.name} keeps its tint (${m.map((v) => v.round()).join('/')})');
      }
    }
    // ignore: avoid_print
    print('COLOUR ${report.join(' · ')}');
  });

  test('the filters are distinct targets; AUTO takes the colour-document profile on a printed colour page', () {
    final st = {for (final f in ScanFilter.values) f: swatchStats(outs[f]!)};
    expect(st[ScanFilter.original]!.chroma, lessThan(.85), reason: 'original = the photo as taken (greyed by the flare)');
    expect(_luma(_mean(outs[ScanFilter.original]!, _pastels.first)), lessThan(225), reason: 'original keeps the lamp light');
    expect(st[ScanFilter.document]!.chroma, greaterThan(st[ScanFilter.enhanced]!.chroma + .05), reason: 'Document boosts colours more than Auto');
    expect(st[ScanFilter.document]!.chroma, greaterThan(st[ScanFilter.color]!.chroma + .05), reason: 'Document boosts colours more than Color');
    // Document darkens neutral grey text more than Auto (text first); Color does not boost it.
    int grey(ScanFilter f) => _l(outs[f]!, 300, 223);
    expect(grey(ScanFilter.document), lessThan(grey(ScanFilter.enhanced) - 15), reason: 'Document grey text darker than Auto');
    expect(st[ScanFilter.grayscale]!.chroma, lessThan(.02));
    var mid = 0;
    for (final p in outs[ScanFilter.bw]!) {
      if (p.r > 40 && p.r < 215) mid++;
    }
    expect(mid / (_w * _h), lessThan(.03), reason: 'B&W is binary');
    // Pairwise: every two filters differ visibly over the printed content (not paper).
    double diff(img.Image a, img.Image b) {
      var s = 0, n = 0;
      for (var y = 0; y < _h; y += 3) {
        for (var x = 0; x < 900; x += 3) {
          final p = a.getPixel(x, y), q = b.getPixel(x, y);
          if (math.min(p.luminance, q.luminance) > 245) continue;
          s += ((p.r - q.r).abs() + (p.g - q.g).abs() + (p.b - q.b).abs()).toInt();
          n += 3;
        }
      }
      return s / n;
    }

    // AUTO is one of the profiles (round 11): here the colour document one, pixel for pixel.
    expect(diff(outs[ScanFilter.enhanced]!, outs[ScanFilter.color]!), lessThan(.5), reason: 'AUTO = Color on a colour page');
    final distinct = ScanFilter.values.where((f) => f != ScanFilter.enhanced).toList();
    for (final a in distinct) {
      for (final b in distinct) {
        // Object is realistic by design: on paper it stays near the photo (flare out, light white balance, mild contrast).
        final object = {a, b}.containsAll([ScanFilter.original, ScanFilter.object]);
        if (a.index < b.index) expect(diff(outs[a]!, outs[b]!), greaterThan(object ? 2 : 6), reason: '$a vs $b');
      }
    }
  });

  test('text sharpening: steeper edges, no halo, no colour fringe, no added grain', () {
    final report = <String>[];
    for (final f in [ScanFilter.enhanced, ScanFilter.document, ScanFilter.color, ScanFilter.grayscale]) {
      final on = outs[f]!, off = plain[f]!;
      // Edge contrast: the black text lines of the main column (rows 190 and 250).
      final sOn = _edgeSteepness(on, 100, 480, 182, 200) + _edgeSteepness(on, 100, 480, 242, 260);
      final sOff = _edgeSteepness(off, 100, 480, 182, 200) + _edgeSteepness(off, 100, 480, 242, 260);
      expect(sOn, greaterThan(sOff * 1.1), reason: '$f: text edges steeper (${sOn.toStringAsFixed(1)} vs ${sOff.toStringAsFixed(1)})');
      // Halos: a light rim under black text on the highlighter and on each pastel, a dark rim under the white title.
      final rims = <String, double>{
        'highlight': _rim(on, 90, 460, (703, 710), (714, 724)) - _rim(off, 90, 460, (703, 710), (714, 724)),
        for (final p in _pastels)
          p.name:
              _rim(on, p.x0 + 30, p.x0 + 150, (p.text!.$2 + 1, p.text!.$2 + 8), (p.text!.$2 + 30, p.text!.$2 + 50)) -
              _rim(off, p.x0 + 30, p.x0 + 150, (p.text!.$2 + 1, p.text!.$2 + 8), (p.text!.$2 + 30, p.text!.$2 + 50)),
        'title': _rim(on, 90, 400, (65, 72), (84, 110), dark: true) - _rim(off, 90, 400, (65, 72), (84, 110), dark: true),
      };
      report.add('${f.name}: edges ×${(sOn / sOff).toStringAsFixed(2)}, worst added rim ${rims.values.reduce(math.max).toStringAsFixed(1)}');
      for (final MapEntry(key: k, value: v) in rims.entries) {
        expect(v, lessThan(1.5), reason: '$f: sharpening adds a ${v.toStringAsFixed(1)}-level rim at $k');
      }
      // Colour fringes: the paper right of each swatch must not pick up colour.
      if (f != ScanFilter.grayscale) {
        for (final s in _swatches.skip(1).take(4)) {
          var worst = 0.0;
          for (var y = s.y0 + 20; y < s.y1 - 20; y += 2) {
            for (var x = s.x1; x < s.x1 + 4; x++) {
              final p = on.getPixel(x, y), q = off.getPixel(x, y);
              worst = math.max(worst, _chroma([p.r, p.g, p.b]) - _chroma([q.r, q.g, q.b]));
            }
          }
          expect(worst, lessThan(8), reason: '$f: colour fringe beside ${s.name} (+${worst.round()})');
        }
      }
      // Grain: the flat hill and a pastel keep their noise level.
      double sigma(img.Image im, _Area a) {
        var s = 0.0, s2 = 0.0, n = 0;
        for (var y = a.y0 + 20; y < a.y1 - 20; y++) {
          if (a.text != null && y < a.text!.$2 + 10) continue;
          for (var x = a.x0 + 20; x < a.x1 - 20; x++) {
            final v = _l(im, x, y);
            s += v;
            s2 += v * v;
            n++;
          }
        }
        return math.sqrt(math.max(0, s2 / n - s / n * s / n));
      }

      for (final a in [_swatches.last, _pastels[2]]) {
        expect(sigma(on, a), lessThan(sigma(off, a) + .8), reason: '$f: grain on ${a.name}');
      }
    }
    // ignore: avoid_print
    print('SHARPEN ${report.join(' · ')}');
    // Original and B&W are never sharpened (the switch is off there).
    for (final f in [ScanFilter.original, ScanFilter.bw]) {
      expect(outs[f]!.getBytes(), plain[f]!.getBytes(), reason: '$f');
    }
  });
}

import 'dart:math' as math;
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:pdf_nova/core/scanner/edge_detect.dart';
import 'package:pdf_nova/core/scanner/scan_processing.dart';
import 'package:pdf_nova/core/scanner/scan_profile.dart';
import 'package:pdf_nova/core/scanner/scan_quality.dart';

/// 800×1000 "photo": dark desk, a light sheet (with a soft shadow gradient) and some "ink" lines.
Uint8List photo() {
  final im = img.Image(width: 800, height: 1000);
  img.fill(im, color: img.ColorRgb8(60, 55, 50));
  img.fillPolygon(im, vertices: [img.Point(100, 120), img.Point(700, 90), img.Point(730, 900), img.Point(80, 930)], color: img.ColorRgb8(235, 235, 230));
  for (var y = 200; y < 850; y += 40) {
    img.drawLine(im, x1: 160, y1: y, x2: 640, y2: y, color: img.ColorRgb8(30, 30, 30), thickness: 3);
  }
  // shadow across the lower part of the sheet
  for (var y = 600; y < 930; y++) {
    for (var x = 80; x < 730; x++) {
      final p = im.getPixel(x, y);
      if (p.r > 200) im.setPixelRgb(x, y, (p.r * .7).toInt(), (p.g * .7).toInt(), (p.b * .7).toInt());
    }
  }
  return img.encodeJpg(im, quality: 90);
}

/// A flat 1200×1600 page (no desk): paper 240 under a diagonal shadow gradient down to [darkest] at the bottom-right,
/// text lines every 44 px (dark 30, every third line light-grey 175), a 'photo' block at the bottom-right and, with
/// [hard], a hard shadow instead (110 beyond the diagonal x + y = 1800, 12-px penumbra), a black box and noise σ ≈ 6.
img.Image _shadowPage({int darkest = 90, bool hard = false}) {
  const w = 1200, h = 1600;
  final im = img.Image(width: w, height: h);
  final rnd = math.Random(7);
  for (var y = 0; y < h; y++) {
    for (var x = 0; x < w; x++) {
      double k;
      if (hard) {
        final d = x + y - 1800; // signed distance to the shadow edge (diagonal: ×1/√2 px)
        k = d < -6 ? 1 : (d > 6 ? 110 / 240 : 1 - (d + 6) / 12 * (1 - 110 / 240));
      } else {
        k = (240 - (240 - darkest) * ((x / w) * .5 + (y / h) * .5)) / 240;
      }
      var v = 240.0;
      final onLine = (y % 44) < 4 && x > 80 && x < w - 80 && y > 120 && y < h - 120;
      if (onLine) v = (y ~/ 44) % 3 == 0 ? 175 : 30;
      if (x > w * .55 && x < w * .85 && y > h * .62 && y < h * .78) v = 60 + ((x + y) % 7) * 4; // photo
      if (hard && x > 700 && x < 1000 && y > 300 && y < 420) v = 20; // black box
      if (hard) v += (rnd.nextDouble() + rnd.nextDouble() + rnd.nextDouble() - 1.5) * 12; // σ ≈ 6
      final o = (v * k).round().clamp(0, 255);
      im.setPixelRgb(x, y, o, o, (o * .97).round());
    }
  }
  return im;
}

/// Median luma of the paper pixels (off the lines, off the photo and box) of each cell of a 10 × 8 grid.
List<int> _paperCellMedians(img.Image out) {
  final w = out.width, h = out.height, meds = <int>[];
  for (var r = 0; r < 10; r++) {
    for (var c = 0; c < 8; c++) {
      final v = <int>[];
      for (var y = r * h ~/ 10; y < (r + 1) * h ~/ 10; y += 2) {
        for (var x = c * w ~/ 8; x < (c + 1) * w ~/ 8; x += 2) {
          final sy = y * 1600 ~/ h, sx = x * 1200 ~/ w; // source page coordinates
          if ((sy % 44) < 8 || (sx > 650 && sx < 1030 && sy > 980 && sy < 1260) || (sx > 690 && sx < 1010 && sy > 290 && sy < 430)) continue;
          v.add(out.getPixel(x, y).luminance.toInt());
        }
      }
      v.sort();
      meds.add(v[v.length ~/ 2]);
    }
  }
  return meds;
}

void main() {
  test('detects the sheet on a still and rectifies it for every filter', () async {
    final bytes = photo();
    final d = await detectOnStill(bytes);
    expect(d, isNotNull);
    expect(d!.quad.tl.dist(const NPoint(100 / 800, 120 / 1000)), lessThan(.04));

    for (final f in ScanFilter.values) {
      final r = await processScan(bytes, ScanEdit(quad: d.quad, filter: f, cleanup: true), maxLongEdge: 900);
      expect(r.width, lessThan(r.height), reason: '$f keeps portrait orientation');
      expect(r.height, lessThanOrEqualTo(900));
      expect(img.decodeJpg(r.jpeg), isNotNull, reason: '$f produces a valid JPEG');
    }
  });

  test('page proportions when the outline cannot tell the lens: a paper size some phone lens gives is exact, an odd page keeps its own', () {
    // Device QA round 1, poster whiteOnWhite: an A4 outline seen through the emulator's 0.8 zoom (a lens of 0.6 x the
    // long edge, ~21 mm equivalent) came out 1.476 with the 26 mm guess, 4.4 % off A4.
    final jpg = img.encodeJpg(img.Image(width: 960, height: 1280)..clear(img.ColorRgb8(240, 240, 236)));
    const a4 = Quad(NPoint(.197, .137), NPoint(.861, .177), NPoint(.699, .705), NPoint(.254, .687));
    expect(1 / pageAspect(a4, 960, 1280)!, closeTo(1.477, .005), reason: 'the 26 mm guess alone');
    final reach = pageAspectRange(a4, 960, 1280)!;
    expect(reach.$1 <= 210 / 297 && 210 / 297 <= reach.$2, isTrue, reason: 'A4 within what a phone lens gives: $reach');
    final out = warpPage(jpg, const ScanEdit(quad: a4), 2339);
    expect(out.height / out.width, closeTo(297 / 210, .004), reason: '${out.width} x ${out.height}');
    // Seen straight on, the lens changes nothing: a 2:3 card is neither A4 nor ID-1 (both 6 % away).
    const card = Quad(NPoint(.2, .2), NPoint(.6, .2), NPoint(.6, .65), NPoint(.2, .65));
    final flat = warpPage(jpg, const ScanEdit(quad: card), 2339);
    expect(flat.height / flat.width, closeTo(1.5, .01), reason: '${flat.width} x ${flat.height}');
  });

  test('rotation turns portrait into landscape', () async {
    final r = await processScan(photo(), const ScanEdit(turns: 1, filter: ScanFilter.original), maxLongEdge: 500);
    expect(r.width, greaterThan(r.height));
  });

  test('Document filter: shadow and colour cast removed (white paper), ink dark, a printed photo is not washed out', () async {
    final im = img.Image(width: 600, height: 800);
    img.fill(im, color: img.ColorRgb8(210, 208, 204));
    for (var y = 0; y < 800; y++) {
      for (var x = 0; x < 300; x++) {
        final k = .55 + .45 * x / 300; // warm (lamp-coloured) shadow on the left half
        final p = im.getPixel(x, y);
        im.setPixelRgb(x, y, (p.r * k).toInt(), (p.g * k * (.97 + .03 * x / 300)).toInt(), (p.b * k * (.9 + .1 * x / 300)).toInt());
      }
    }
    img.fillRect(im, x1: 330, y1: 420, x2: 560, y2: 640, color: img.ColorRgb8(70, 80, 95)); // "photo"
    img.fillRect(im, x1: 380, y1: 60, x2: 580, y2: 200, color: img.ColorRgb8(150, 215, 150)); // big pastel-green logo
    for (var y = 80; y < 380; y += 30) {
      img.drawLine(im, x1: 40, y1: y, x2: 560, y2: y, color: img.ColorRgb8(35, 35, 35), thickness: 3);
    }
    final r = await processScan(img.encodePng(im), const ScanEdit(filter: ScanFilter.document), maxLongEdge: 800, quality: 100);
    final out = img.decodeJpg(r.jpeg)!;
    double mean(int x0, int y0, int x1, int y1) {
      var s = 0.0, n = 0;
      for (var y = y0; y < y1; y++) {
        for (var x = x0; x < x1; x++) {
          s += out.getPixel(x, y).luminance;
          n++;
        }
      }
      return s / n;
    }

    expect(mean(20, 700, 120, 780), greaterThan(225), reason: 'shadowed paper becomes white');
    expect(mean(420, 700, 560, 780), greaterThan(225), reason: 'lit paper stays white');
    final shadowed = out.getPixel(60, 740);
    expect(shadowed.r - shadowed.b, lessThan(12), reason: 'the warm cast is gone (${shadowed.r}/${shadowed.g}/${shadowed.b})');
    expect(mean(420, 700, 560, 780), greaterThan(248), reason: 'paper is pure white, like a flatbed scan');
    final logo = out.getPixel(480, 130);
    expect(logo.g - logo.r, greaterThan(35), reason: 'a large coloured area is content, not a colour cast: it stays green (${logo.r}/${logo.g}/${logo.b})');
    expect(mean(380, 470, 510, 600), lessThan(150), reason: 'photo keeps its tones');
    expect(out.getPixel(200, 110).luminance, lessThan(110), reason: 'ink in the shadow stays dark');
  });

  test('240→90 shadow gradient: paper white everywhere, grey ink equal lit and shadowed, photo keeps its tones', () async {
    final png = img.encodePng(_shadowPage());
    for (final f in [ScanFilter.document, ScanFilter.enhanced]) {
      final r = await processScan(png, ScanEdit(filter: f), maxLongEdge: 1600, quality: 95);
      final out = img.decodeJpg(r.jpeg)!;
      expect(out.width, 1200);
      expect(_paperCellMedians(out).reduce(math.min), greaterThanOrEqualTo(235), reason: '$f: every paper cell median ≥ 235');
      int lum(int x, int y) => out.getPixel(x, y).luminance.toInt();
      expect((lum(200, 133) - lum(1000, 1453)).abs(), lessThanOrEqualTo(10), reason: '$f: light-grey ink lit (${lum(200, 133)}) vs shadowed (${lum(1000, 1453)})');
      expect(lum(1000, 1409), lessThan(60), reason: '$f: dark ink in the shadow stays dark');
      var s = 0.0;
      for (var y = 1000; y < 1240; y += 4) {
        for (var x = 680; x < 1000; x += 4) {
          s += lum(x, y);
        }
      }
      expect(s / (60 * 80), lessThan(150), reason: '$f: photo block mean');
    }
  }, timeout: const Timeout(Duration(minutes: 2)));

  test('hard shadow with a 12-px penumbra and noise: paper white, no black band in B&W, shadowed paper denoised', () async {
    final png = img.encodePng(_shadowPage(hard: true));
    final doc = img.decodeJpg((await processScan(png, const ScanEdit(filter: ScanFilter.document), maxLongEdge: 1600, quality: 95)).jpeg)!;
    expect(_paperCellMedians(doc).reduce(math.min), greaterThanOrEqualTo(230));
    // σ of the shadowed paper between two text lines (rows 1300..1315 are paper: 1276 + 24 .. 1320 − 4)
    var s = 0.0, s2 = 0.0;
    var n = 0;
    for (var y = 1300; y < 1316; y++) {
      for (var x = 900; x < 1100; x++) {
        final v = doc.getPixel(x, y).luminance;
        s += v;
        s2 += v * v;
        n++;
      }
    }
    final mean = s / n;
    expect(math.sqrt(math.max(0, s2 / n - mean * mean)), lessThan(12), reason: 'shadowed paper σ (mean ${mean.round()})');
    expect(mean, greaterThan(235));
    // B&W: black pixels in the 20-px band along the penumbra (off the lines, the box and the photo)
    final bw = img.decodeJpg((await processScan(png, const ScanEdit(filter: ScanFilter.bw), maxLongEdge: 1600, quality: 95)).jpeg)!;
    var black = 0, all = 0;
    for (var y = 500; y < 1500; y++) {
      for (var x = 1780 - y; x <= 1820 - y; x++) {
        if (x < 100 || x >= 1100 || (y % 44) < 8 || (x > 690 && x < 1010 && y > 290 && y < 430) || (x > 650 && x < 1030 && y > 980 && y < 1260)) continue;
        all++;
        if (bw.getPixel(x, y).r < 128) black++;
      }
    }
    expect(black / all, lessThan(.02), reason: 'black band along the penumbra: ${(100 * black / all).toStringAsFixed(1)} %');
    expect(bw.getPixel(850, 360).r, lessThan(128), reason: 'the black box stays black');
  }, timeout: const Timeout(Duration(minutes: 2)));

  test('a red strip along the page edge survives the warp (≤ 3 px trim, no whitening of a uniform feature)', () async {
    final im = img.Image(width: 1000, height: 1000)..clear(img.ColorRgb8(236, 236, 236));
    img.fillRect(im, x1: 98, y1: 98, x2: 901, y2: 901, color: img.ColorRgb8(20, 20, 20)); // desk ring
    img.fillRect(im, x1: 100, y1: 100, x2: 899, y2: 899, color: img.ColorRgb8(236, 236, 236));
    img.fillRect(im, x1: 100, y1: 100, x2: 899, y2: 105, color: img.ColorRgb8(200, 0, 0)); // 6-px red strip at the top edge
    const q = Quad(NPoint(100 / 999, 100 / 999), NPoint(899 / 999, 100 / 999), NPoint(899 / 999, 899 / 999), NPoint(100 / 999, 899 / 999));
    final r = await processScan(img.encodePng(im), const ScanEdit(quad: q, filter: ScanFilter.original), maxLongEdge: 2000, quality: 100);
    final out = img.decodeJpg(r.jpeg)!;
    expect(out.height, greaterThanOrEqualTo(797), reason: 'at most the 2-px inset and 1 px of trim per side');
    final top = out.getPixel(400, 0);
    expect(top.r, greaterThan(150), reason: 'row 0 is red (${top.r}/${top.g}/${top.b})');
    expect(top.g, lessThan(80));
  });

  test('a 20-px light-desk strip inside the outline is not whitened and the quality check reports it', () async {
    final im = img.Image(width: 1000, height: 1000)..clear(img.ColorRgb8(200, 200, 200));
    img.fillRect(im, x1: 100, y1: 100, x2: 899, y2: 899, color: img.ColorRgb8(236, 236, 236));
    for (var y = 160; y < 840; y += 40) {
      img.fillRect(im, x1: 160, y1: y, x2: 840, y2: y + 4, color: img.ColorRgb8(30, 30, 30));
    }
    const q = Quad(NPoint(80 / 999, 80 / 999), NPoint(920 / 999, 80 / 999), NPoint(920 / 999, 920 / 999), NPoint(80 / 999, 920 / 999)); // 20 px too wide
    final png = img.encodePng(im);
    final r = await processScan(png, const ScanEdit(quad: q, filter: ScanFilter.document), maxLongEdge: 2000, quality: 100);
    final out = img.decodeJpg(r.jpeg)!;
    expect(out.width, greaterThan(830));
    expect(out.getPixel(400, 8).luminance, lessThan(225), reason: 'the desk strip stays visibly grey');
    expect(out.getPixel(400, 420).luminance, greaterThan(250), reason: 'the paper is white (between two lines)');
    final quality = await assessScanPhoto(png, const ScanEdit(quad: q));
    expect(quality.issues, contains(ScanIssue.border));
  });

  test('clean bounds (#31): a 2-px desk seam is painted paper in Document and B&W, a red strip printed along the edge stays', () async {
    // Light desk (205): 0.87 × the paper, so the photo-stage edge whitening leaves it; the outline is 2 px too wide.
    final im = img.Image(width: 1000, height: 1000)..clear(img.ColorRgb8(205, 203, 200));
    img.fillRect(im, x1: 100, y1: 100, x2: 899, y2: 899, color: img.ColorRgb8(236, 236, 236));
    img.fillRect(im, x1: 100, y1: 100, x2: 899, y2: 105, color: img.ColorRgb8(200, 0, 0)); // 6-px red strip along the top
    for (var y = 160; y < 840; y += 40) {
      img.fillRect(im, x1: 160, y1: y, x2: 840, y2: y + 4, color: img.ColorRgb8(30, 30, 30));
    }
    const wide = Quad(NPoint(97 / 999, 97 / 999), NPoint(902 / 999, 97 / 999), NPoint(902 / 999, 902 / 999), NPoint(97 / 999, 902 / 999));
    final png = img.encodePng(im);
    double edgeLuma(img.Image o, String side) {
      final v = [
        for (var i = 20; i < (side == 'left' ? o.height : o.width) - 20; i++)
          switch (side) {
            'left' => o.getPixel(0, i),
            'bottom' => o.getPixel(i, o.height - 1),
            _ => o.getPixel(i, 0),
          }.luminance,
      ];
      return v.reduce((a, b) => a + b) / v.length;
    }

    for (final f in [ScanFilter.document, ScanFilter.bw, ScanFilter.enhanced]) {
      final out = img.decodeJpg((await processScan(png, ScanEdit(quad: wide, filter: f), maxLongEdge: 1000, quality: 100)).jpeg)!;
      expect(edgeLuma(out, 'left'), greaterThan(245), reason: '${f.name}: the left edge is paper, no desk seam');
      expect(edgeLuma(out, 'bottom'), greaterThan(245), reason: '${f.name}: the bottom edge is paper');
      if (f != ScanFilter.bw) {
        final top = out.getPixel(400, 3);
        expect(top.r - top.g, greaterThan(80), reason: '${f.name}: the printed red strip along the top stays (${top.r}/${top.g}/${top.b})');
      }
    }
    final original = img.decodeJpg((await processScan(png, const ScanEdit(quad: wide, filter: ScanFilter.original), maxLongEdge: 1000, quality: 100)).jpeg)!;
    expect(edgeLuma(original, 'left'), lessThan(225), reason: 'Original is the photo as taken: the seam is not painted over');
  });

  test('timing: 12 MP photo, Document and Original at 2339 px', () async {
    final im = img.Image(width: 4000, height: 3000);
    img.fill(im, color: img.ColorRgb8(70, 60, 50));
    img.fillPolygon(im, vertices: [img.Point(600, 300), img.Point(3500, 350), img.Point(3400, 2800), img.Point(500, 2700)], color: img.ColorRgb8(236, 234, 230));
    for (var y = 500; y < 2600; y += 60) {
      img.drawLine(im, x1: 800, y1: y, x2: 3200, y2: y, color: img.ColorRgb8(30, 30, 30), thickness: 4);
    }
    final jpeg = img.encodeJpg(im, quality: 92);
    const q = Quad(NPoint(600 / 3999, 300 / 2999), NPoint(3500 / 3999, 350 / 2999), NPoint(3400 / 3999, 2800 / 2999), NPoint(500 / 3999, 2700 / 2999));
    final times = <String, int>{};
    for (final f in [ScanFilter.document, ScanFilter.original, ScanFilter.bw]) {
      await processScan(jpeg, ScanEdit(quad: q, filter: f), maxLongEdge: 2339); // warm-up
      final sw = Stopwatch()..start();
      await processScan(jpeg, ScanEdit(quad: q, filter: f), maxLongEdge: 2339);
      times[f.name] = sw.elapsedMilliseconds;
    }
    // ignore: avoid_print
    print('processScan 12 MP → 2339 px: ${times.entries.map((e) => '${e.key} ${e.value} ms').join(', ')}');
    // Host JIT before this work: Document ≈ 3.1 s (scratchpad r4/illum_timing_before.log); the bound is loose
    // because other test runs share the machine.
    expect(times['document'], lessThan(8000));
  }, timeout: const Timeout(Duration(minutes: 5)));

  test('brightness / contrast come last: the export = the untoned page through toneMatrix (what the live preview draws)', () async {
    final bytes = photo();
    const e = ScanEdit(filter: ScanFilter.document, brightness: .2, contrast: .7);
    expect(e.untoned, const ScanEdit(filter: ScanFilter.document), reason: 'value equality: the preview provider key');
    final warped = warpPage(bytes, e, 500);
    final toned = finishPage(img.Image.from(warped), e), base = finishPage(img.Image.from(warped), e.untoned);
    final m = e.toneMatrix;
    var worst = 0;
    for (var y = 0; y < base.height; y += 3) {
      for (var x = 0; x < base.width; x += 3) {
        final b = base.getPixel(x, y), o = toned.getPixel(x, y);
        for (final (v, w) in [(b.r, o.r), (b.g, o.g), (b.b, o.b)]) {
          worst = math.max(worst, ((v * m[0] + m[4]).clamp(0, 255) - w).abs().round());
        }
      }
    }
    expect(worst, lessThanOrEqualTo(1));
  });

  test('object removal (#29) fills only its cells, with the paper around them; rotation and the other filters follow', () {
    // A paper page with text and a dark-blue blob (the object) at the cells of a 40 × 50 mask.
    final im = img.Image(width: 400, height: 500)..clear(img.ColorRgb8(226, 222, 214));
    for (var y = 20; y < 480; y += 20) {
      img.fillRect(im, x1: 20, y1: y, x2: 380, y2: y + 5, color: img.ColorRgb8(30, 30, 30));
    }
    img.fillRect(im, x1: 150, y1: 200, x2: 249, y2: 299, color: img.ColorRgb8(30, 50, 140));
    final cells = Uint8List(40 * 50);
    for (var cy = 19; cy < 31; cy++) {
      cells.fillRange(cy * 40 + 14, cy * 40 + 26, 1); // x 140..259, y 190..309: the blob and a 10-px margin
    }
    final mask = EraseMask(40, 50, cells), bytes = img.encodePng(im);
    final plain = warpPage(bytes, const ScanEdit(), 500), erased = warpPage(bytes, const ScanEdit().withErase(mask), 500);
    for (var y = 0; y < 500; y++) {
      for (var x = 0; x < 400; x++) {
        final a = plain.getPixel(x, y), b = erased.getPixel(x, y);
        if (x >= 140 && x < 260 && y >= 190 && y < 310) {
          // Paper where the blob and the text lines under it were: the fill takes known paper only.
          expect(b.r, inInclusiveRange(220, 232), reason: 'filled ($x, $y)');
          expect(b.b, inInclusiveRange(208, 220), reason: 'paper tint kept ($x, $y)');
        } else {
          expect([b.r, b.g, b.b], [a.r, a.g, a.b], reason: 'outside the mask nothing changes ($x, $y)');
        }
      }
    }
    // Turned pages: the region is in the unturned page, so the fill lands on the blob whatever the turns.
    final turned = warpPage(bytes, const ScanEdit(turns: 1).withErase(mask), 500);
    expect(turned.getPixel(500 - 1 - 250, 200).r, greaterThan(200));
    // A new outline drops the removal (it was found on the old page); the cache key follows it.
    const e = ScanEdit(filter: ScanFilter.document);
    expect(e.withErase(mask).cacheKey, isNot(e.cacheKey));
    expect(e.withErase(mask).withOutline(Quad.full, null).erase, isNull);
    expect(e.withErase(mask).copyWith(filter: ScanFilter.bw).erase, same(mask));
    expect(e.withErase(mask).copyWith(quad: Quad.full).erase, isNull);
  });

  test('shrinkAverage = copyResize(average) bit for bit (RGB and grey, odd sizes, one or both sides given, upscaling)', () {
    final rnd = math.Random(3);
    for (final ch in [3, 1]) {
      final src = img.Image(width: 997, height: 731, numChannels: ch);
      final b = src.toUint8List();
      for (var i = 0; i < b.length; i++) {
        b[i] = rnd.nextInt(256);
      }
      for (final (w, h) in [(200, null), (null, 560), (412, 309), (997, 731), (1300, 900)]) {
        final a = shrinkAverage(src, width: w, height: h), e = img.copyResize(src, width: w, height: h, interpolation: img.Interpolation.average);
        expect((a.width, a.height), (e.width, e.height));
        expect(a.toUint8List(), e.toUint8List(), reason: '$ch channels → $w × $h');
      }
    }
  });

  test('B&W output is binary', () async {
    final r = await processScan(photo(), const ScanEdit(filter: ScanFilter.bw), maxLongEdge: 400, quality: 100);
    final im = img.decodeJpg(r.jpeg)!;
    var mid = 0;
    for (final p in im) {
      if (p.r > 60 && p.r < 195) mid++;
    }
    expect(mid / (im.width * im.height), lessThan(.05));
  });

  test('QA diagnostics: a red carton face under AUTO is the Object profile, nothing clipped (round 11 #29)', () async {
    final im = img.Image(width: 400, height: 300, numChannels: 3);
    img.fill(im, color: img.ColorRgb8(196, 40, 36));
    img.fillRect(im, x1: 40, y1: 40, x2: 360, y2: 90, color: img.ColorRgb8(245, 240, 235)); // a white label band
    final text = await scanDiagnostics(img.encodePng(im), const ScanEdit(), confidence: .8);
    expect(text, contains('Detection mode = Colored planar object'));
    expect(text, contains('Chosen profile = object (AUTO)'));
    expect(text, contains('Confidence = 0.80'));
    expect(text, contains('Highlight clipping before/after = 0.0 % / 0.0 %'));
  });

  test('AUTO: a half-white, half-crimson loyalty card is an Object, not a colour document (owner photo, round 11)', () {
    final im = img.Image(width: 320, height: 200, numChannels: 3);
    img.fill(im, color: img.ColorRgb8(196, 196, 204)); // the white top, a little under-exposed
    img.fillRect(im, x1: 0, y1: 90, x2: 319, y2: 199, color: img.ColorRgb8(168, 52, 64)); // crimson lower part
    img.fillRect(im, x1: 70, y1: 30, x2: 250, y2: 60, color: img.ColorRgb8(20, 20, 20)); // barcode
    expect(classifyScan(im).profile, ScanProfile.object);
  });
}

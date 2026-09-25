import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:paperly/core/scanner/edge_detect.dart';
import 'package:paperly/core/scanner/scan_processing.dart';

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

  test('B&W output is binary', () async {
    final r = await processScan(photo(), const ScanEdit(filter: ScanFilter.bw), maxLongEdge: 400, quality: 100);
    final im = img.decodeJpg(r.jpeg)!;
    var mid = 0;
    for (final p in im) {
      if (p.r > 60 && p.r < 195) mid++;
    }
    expect(mid / (im.width * im.height), lessThan(.05));
  });
}

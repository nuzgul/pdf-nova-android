import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:pdf_nova/core/scanner/edge_detect.dart';
import 'package:pdf_nova/core/scanner/scan_processing.dart';

/// 800×1000 photo: white sheet on a black table, ink lines on the sheet.
const _sheet = [(120.0, 110.0), (690.0, 130.0), (700.0, 880.0), (100.0, 860.0)];

Uint8List _photo({int ink = 30}) {
  final im = img.Image(width: 800, height: 1000);
  img.fill(im, color: img.ColorRgb8(18, 18, 20));
  img.fillPolygon(im, vertices: [for (final (x, y) in _sheet) img.Point(x, y)], color: img.ColorRgb8(238, 238, 234));
  for (var y = 220; y < 800; y += 50) {
    img.drawLine(im, x1: 200, y1: y, x2: 600, y2: y + 10, color: img.ColorRgb8(ink, ink, ink), thickness: 3);
  }
  return img.encodePng(im);
}

Quad _quad({double growTl = 0}) => Quad(
  NPoint((_sheet[0].$1 - growTl) / 799, (_sheet[0].$2 - growTl) / 999),
  NPoint(_sheet[1].$1 / 799, _sheet[1].$2 / 999),
  NPoint(_sheet[2].$1 / 799, _sheet[2].$2 / 999),
  NPoint(_sheet[3].$1 / 799, _sheet[3].$2 / 999),
);

/// Pixels in the outer [band] fraction of the image darker than [below].
int _darkBorder(img.Image im, {double band = .02, int below = 120}) {
  final bx = (im.width * band).ceil(), by = (im.height * band).ceil();
  var n = 0;
  for (final p in im) {
    final edge = p.x < bx || p.y < by || p.x >= im.width - bx || p.y >= im.height - by;
    if (edge && p.luminance < below) n++;
  }
  return n;
}

void main() {
  test('white paper on a black table: detected, warped, no dark desk border in any filter', () async {
    final bytes = _photo();
    final d = await detectOnStill(bytes);
    expect(d, isNotNull);
    for (final f in [ScanFilter.original, ScanFilter.document, ScanFilter.enhanced, ScanFilter.grayscale]) {
      final r = await processScan(bytes, ScanEdit(quad: d!.quad, filter: f), maxLongEdge: 1000, quality: 95);
      final out = img.decodeJpg(r.jpeg)!;
      expect(_darkBorder(out), 0, reason: '$f: no desk along the page edges');
    }
  });

  test('corners a few pixels off: a wedge of desk within the 3-px band is cleaned to white, a wider one is kept', () async {
    // SPEC §10: only a conservative 1–3 px trim/whitening; a wider sliver stays visible (the quality check reports a
    // border band instead), so the earlier 9-px expectation is now the opposite.
    final r = await processScan(_photo(), ScanEdit(quad: _quad(growTl: 3), filter: ScanFilter.original), maxLongEdge: 1000, quality: 95);
    expect(_darkBorder(img.decodeJpg(r.jpeg)!), 0);
    final wide = await processScan(_photo(), ScanEdit(quad: _quad(growTl: 9), filter: ScanFilter.original), maxLongEdge: 1000, quality: 95);
    expect(_darkBorder(img.decodeJpg(wide.jpeg)!), greaterThan(0), reason: 'a 9-px wedge is not painted over');
  });

  test('corners badly off: nothing is painted over, so the mistake stays visible', () async {
    final r = await processScan(_photo(), ScanEdit(quad: _quad(growTl: 90), filter: ScanFilter.original), maxLongEdge: 1000, quality: 95);
    expect(_darkBorder(img.decodeJpg(r.jpeg)!, band: .06), greaterThan(500));
  });

  test('outline reaching past the photo: the missing part is white, not smeared', () async {
    final im = img.Image(width: 400, height: 500)..clear(img.ColorRgb8(236, 236, 236));
    img.fillRect(im, x1: 0, y1: 0, x2: 3, y2: 499, color: img.ColorRgb8(20, 20, 20)); // desk at the photo's edge
    const q = Quad(NPoint(-.05, 0), NPoint(1, 0), NPoint(1, 1), NPoint(-.05, 1));
    final r = await processScan(img.encodePng(im), const ScanEdit(quad: q, filter: ScanFilter.original), maxLongEdge: 600, quality: 95);
    final out = img.decodeJpg(r.jpeg)!;
    // The 5 % outside the photo (≈ 20 output columns) is white; the desk strip the outline really covers stays as
    // photographed (it is 4 px wide, beyond the 3-px whitening band).
    var dark = 0;
    for (var y = 0; y < out.height; y++) {
      for (var x = 0; x < 15; x++) {
        if (out.getPixel(x, y).luminance < 200) dark++;
      }
    }
    expect(dark, 0);
  });

  test('whitenEdgeGaps leaves content away from the border alone', () {
    final im = img.Image(width: 300, height: 400)..clear(img.ColorRgb8(240, 240, 240));
    img.fillRect(im, x1: 100, y1: 100, x2: 200, y2: 200, color: img.ColorRgb8(20, 20, 20)); // a dark photo on the page
    img.fillRect(im, x1: 0, y1: 0, x2: 6, y2: 30, color: img.ColorRgb8(15, 15, 15)); // desk sliver at the corner
    final out = whitenEdgeGaps(im);
    expect(out.getPixel(150, 150).luminance, lessThan(40));
    expect(out.getPixel(2, 10).luminance, 255);
  });

  test('Document filter keeps faint text (never lighter) and turns paper white', () async {
    final im = img.Image(width: 600, height: 800)..clear(img.ColorRgb8(236, 234, 230));
    for (var y = 100; y < 700; y += 40) {
      img.fillRect(im, x1: 80, y1: y, x2: 520, y2: y + 6, color: img.ColorRgb8(188, 188, 188)); // light pencil
    }
    final r = await processScan(img.encodePng(im), const ScanEdit(filter: ScanFilter.document), maxLongEdge: 800, quality: 100);
    final out = img.decodeJpg(r.jpeg)!;
    expect(out.getPixel(300, 103).luminance, lessThan(200), reason: 'faint text stays visible');
    expect(out.getPixel(300, 125).luminance, greaterThan(248), reason: 'paper is white');
  });
}

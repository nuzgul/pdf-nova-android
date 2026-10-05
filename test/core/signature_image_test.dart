import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:pdf_nova/features/sign/signature_capture.dart';

/// 400×200 canvas with a dark stroke from (150, 90) to (250, 110), on [background].
Uint8List _image(img.Color background, {bool png = true}) {
  final im = img.Image(width: 400, height: 200, numChannels: 4);
  img.fill(im, color: background);
  img.fillRect(im, x1: 150, y1: 90, x2: 250, y2: 110, color: img.ColorRgba8(20, 30, 90, 255));
  return png ? img.encodePng(im) : img.encodeJpg(im);
}

void main() {
  test('a transparent PNG keeps its transparency (clear pixels stored as black never become a black box)', () {
    final out = img.decodePng(prepareSignatureBytes(_image(img.ColorRgba8(0, 0, 0, 0)), removeBackground: true))!;
    expect(out.width, lessThan(140), reason: 'trimmed to the stroke and an 8 px margin');
    expect(out.height, lessThan(40));
    expect(out.getPixel(1, 1).a, 0, reason: 'corner stays transparent');
    expect(out.getPixel(out.width ~/ 2, out.height ~/ 2).a, 255, reason: 'ink stays opaque');
  });

  test('a photo on white paper: the paper becomes transparent, the ink keeps its colour, margins are cut', () {
    final out = img.decodePng(prepareSignatureBytes(_image(img.ColorRgba8(245, 245, 240, 255), png: false), removeBackground: true))!;
    expect(out.width, inInclusiveRange(100, 125));
    expect(out.getPixel(1, 1).a, 0);
    final ink = out.getPixel(out.width ~/ 2, out.height ~/ 2);
    expect(ink.a, 255);
    expect(ink.b, greaterThan(ink.r), reason: 'blue ink is still blue');
  });

  test('keeping the background still trims the empty white margins', () {
    final out = img.decodePng(prepareSignatureBytes(_image(img.ColorRgba8(255, 255, 255, 255)), removeBackground: false))!;
    expect(out.width, inInclusiveRange(100, 125));
    expect(out.getPixel(1, 1).a, 255, reason: 'white paper kept');
  });
}

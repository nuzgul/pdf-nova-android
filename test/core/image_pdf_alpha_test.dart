// Audit 2026-11-21: Images → PDF dropped the alpha channel without compositing, so a transparent PNG (logo,
// signature) whose hidden pixels are stored black came out on a black background.
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:pdf_nova/core/pdf/image_pdf.dart';

void main() {
  test('a transparent PNG becomes a JPEG on white paper; its opaque ink stays', () {
    final im = img.Image(width: 40, height: 40, numChannels: 4)..clear(img.ColorRgba8(0, 0, 0, 0));
    img.fillRect(im, x1: 10, y1: 10, x2: 29, y2: 29, color: img.ColorRgba8(20, 40, 200, 255));
    final out = prepareJpeg(Uint8List.fromList(img.encodePng(im)));
    final back = img.decodeJpg(out.jpeg)!;
    final corner = back.getPixel(1, 1), centre = back.getPixel(20, 20);
    expect([corner.r, corner.g, corner.b].every((c) => c > 240), isTrue, reason: 'transparent → white, was black: $corner');
    expect(centre.b, greaterThan(150), reason: 'the blue ink is kept: $centre');
    expect(centre.r, lessThan(80));
  });
}

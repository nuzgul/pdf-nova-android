// Round 15: a photo decoded by Android arrives as RGBA rows (Bitmap.copyPixelsToBuffer); rgbImageOf drops the alpha
// and honours the row stride.
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:pdf_nova/core/scanner/scan_processing.dart';

void main() {
  test('rgbImageOf drops alpha and honours the row stride', () {
    // 2 × 2 pixels, rows padded to 12 bytes.
    final rgba = Uint8List.fromList([1, 2, 3, 255, 4, 5, 6, 255, 99, 99, 99, 99, 7, 8, 9, 255, 10, 11, 12, 255, 99, 99, 99, 99]);
    final im = rgbImageOf((rgba: rgba, width: 2, height: 2, stride: 12, ms: 0, parts: ''));
    expect(im.numChannels, 3);
    expect([for (final (x, y) in [(0, 0), (1, 0), (0, 1), (1, 1)]) im.getPixel(x, y).toList()], [
      [1, 2, 3],
      [4, 5, 6],
      [7, 8, 9],
      [10, 11, 12],
    ]);
  });
}

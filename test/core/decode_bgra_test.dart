import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:pdf_nova/features/pdf_editor/edit_items.dart';

void main() {
  test('decodeBgra bounds the longest side, keeps aspect ratio and BGRA order', () async {
    final dir = Directory.systemTemp.createTempSync('decbgra');
    addTearDown(() => dir.deleteSync(recursive: true));
    final im = img.Image(width: 3000, height: 1500, numChannels: 4);
    img.fill(im, color: img.ColorRgba8(200, 100, 50, 255)); // R, G, B
    final f = File('${dir.path}/p.png')..writeAsBytesSync(img.encodePng(im));
    final r = await decodeBgra(f.path, 1000);
    expect((r.w, r.h), (1000, 500));
    expect(r.bgra.sublist(0, 4), Uint8List.fromList([50, 100, 200, 255]));
  });
}

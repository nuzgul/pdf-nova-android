import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:pdf_nova/features/pdf_editor/edit_items.dart';

void main() {
  test('an EXIF-rotated photo is decoded upright (portrait stays portrait)', () async {
    final dir = Directory.systemTemp.createTempSync('pdfnova_exif');
    addTearDown(() => dir.deleteSync(recursive: true));
    // Stored 400×200 landscape, EXIF orientation 6 (turn 90° clockwise): displayed 200×400 portrait.
    final im = img.Image(width: 400, height: 200)..exif.imageIfd.orientation = 6;
    img.fill(im, color: img.ColorRgb8(200, 30, 30));
    final f = File('${dir.path}/p.jpg')..writeAsBytesSync(img.encodeJpg(im));
    final out = await decodeBgra(f.path, 100);
    expect((out.w, out.h), (50, 100));
  });
}

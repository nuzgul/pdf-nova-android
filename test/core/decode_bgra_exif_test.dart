import 'dart:io';

import 'package:archive/archive.dart' show getCrc32;
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:pdf_nova/core/errors/pdf_nova_failure.dart';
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

  test('pictureSize: the drawn shape (EXIF turn applied) without a full decode; a dimension bomb is refused', () async {
    // Audit 2026-11-21: adding a picture decoded it at full size just to read its shape.
    final dir = Directory.systemTemp.createTempSync('pdfnova_size');
    addTearDown(() => dir.deleteSync(recursive: true));
    final im = img.Image(width: 4000, height: 2000)..exif.imageIfd.orientation = 6;
    final turned = File('${dir.path}/t.jpg')..writeAsBytesSync(img.encodeJpg(im, quality: 30));
    expect(await pictureSize(turned.path), (w: 2000, h: 4000));
    final flat = File('${dir.path}/f.png')..writeAsBytesSync(img.encodePng(img.Image(width: 300, height: 120)));
    expect(await pictureSize(flat.path), (w: 300, h: 120));
    // A PNG header claiming 30000 x 30000 (900 MP) is refused before anything is decoded.
    final bomb = img.encodePng(img.Image(width: 8, height: 8));
    bomb.setRange(16, 24, [0, 0, 0x75, 0x30, 0, 0, 0x75, 0x30]);
    final crc = getCrc32(bomb.sublist(12, 29)); // a valid IHDR: only the size is hostile
    bomb.setRange(29, 33, [crc >> 24 & 0xFF, crc >> 16 & 0xFF, crc >> 8 & 0xFF, crc & 0xFF]);
    final f = File('${dir.path}/bomb.png')..writeAsBytesSync(bomb);
    await expectLater(pictureSize(f.path), throwsA(isA<PdfNovaFailure>().having((e) => e.kind, 'kind', FailureKind.fileTooLarge)));
  });
}

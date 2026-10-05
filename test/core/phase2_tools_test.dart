import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:pdf_nova/core/pdf/pdf_ops.dart' show contentBounds;
import 'package:pdf_nova/core/pdf/pdf_tools.dart';
import 'package:pdf_nova/core/pdf/pdfium_edit.dart' show jpegHasExif;

/// A [w]×[h] white BGRA page with a black rectangle [ink] (pixels).
Uint8List page(int w, int h, {List<(int, int, int, int)> ink = const []}) {
  final b = Uint8List(w * h * 4)..fillRange(0, w * h * 4, 255);
  for (final (x0, y0, x1, y1) in ink) {
    for (var y = y0; y < y1; y++) {
      for (var x = x0; x < x1; x++) {
        final i = (y * w + x) * 4;
        b[i] = b[i + 1] = b[i + 2] = 0;
      }
    }
  }
  return b;
}

void main() {
  test('find: whole word and case styles', () {
    final re = findPattern('cat', wholeWord: true, matchCase: false);
    expect(re.allMatches('Cat, concat, catégorie, the cat.').length, 2);
    expect(findPattern('é', wholeWord: true).hasMatch('café'), isFalse, reason: 'accented letters count as word letters');
    expect(adaptCase('ACME', 'nova inc', ReplaceCase.matchOriginal), 'NOVA INC');
    expect(adaptCase('Acme', 'nova inc', ReplaceCase.matchOriginal), 'Nova inc');
    expect(adaptCase('acme', 'Nova Inc', ReplaceCase.matchOriginal), 'nova inc');
    expect(adaptCase('x', 'nova inc', ReplaceCase.title), 'Nova Inc');
    expect(adaptCase('x', 'nova', ReplaceCase.upper), 'NOVA');
  });

  test('blank pages: ink share and the three sensitivities', () {
    expect(inkFraction(page(100, 100), 100, 100), 0);
    final dust = inkFraction(page(100, 100, ink: [(10, 10, 11, 11)]), 100, 100); // 1 px
    expect(dust, closeTo(.0001, 1e-6));
    final footer = inkFraction(page(100, 100, ink: [(40, 95, 60, 97)]), 100, 100); // a short line
    expect(BlankSensitivity.strict.isBlank((page: 0, ink: dust, textChars: 0)), isTrue);
    expect(BlankSensitivity.smart.isBlank((page: 0, ink: footer, textChars: 0)), isFalse);
    expect(BlankSensitivity.aggressive.isBlank((page: 0, ink: footer, textChars: 3)), isTrue);
    expect(BlankSensitivity.smart.isBlank((page: 0, ink: 0, textChars: 30)), isFalse, reason: 'a page with text is never blank at the default level');
  });

  test('content bounds find the printed area, ignoring an empty page', () {
    final r = contentBounds(page(200, 100, ink: [(50, 20, 150, 60)]), 200, 100)!;
    expect(r.left, closeTo(.25, .01));
    expect(r.top, closeTo(.2, .01));
    expect(r.right, closeTo(.75, .01));
    expect(r.bottom, closeTo(.6, .01));
    expect(contentBounds(page(50, 50), 50, 50), isNull);
  });

  test('B&W keeps faint marks and auto document whitens gray paper', () {
    // Gray paper (200) with faint ink (150): B&W turns the ink black and the paper white.
    const w = 64, h = 64;
    final b = Uint8List(w * h * 4);
    for (var i = 0; i < w * h; i++) {
      final v = (i % w) > 20 && (i % w) < 24 ? 150 : 200;
      b[i * 4] = b[i * 4 + 1] = b[i * 4 + 2] = v;
      b[i * 4 + 3] = 255;
    }
    final bw = img.decodeJpg(recolorBgra(b, w, h, const RecolorSpec(mode: RecolorMode.bw)))!;
    expect(bw.getPixel(22, 32).r, lessThan(60), reason: 'faint ink kept');
    expect(bw.getPixel(5, 32).r, greaterThan(200), reason: 'paper white');
    final auto = img.decodeJpg(recolorBgra(b, w, h, const RecolorSpec(mode: RecolorMode.auto)))!;
    expect(auto.getPixel(5, 32).r, greaterThan(240), reason: 'gray paper stretched to white');
  });

  test('EXIF detection reads the JPEG segments', () {
    final plain = img.encodeJpg(img.Image(width: 4, height: 4));
    expect(jpegHasExif(plain), isFalse);
    final withExif = img.encodeJpg(img.Image(width: 4, height: 4)..exif.imageIfd['Model'] = 'Camera');
    expect(jpegHasExif(withExif), isTrue);
    expect(jpegHasExif(Uint8List.fromList([0x89, 0x50, 0x4E, 0x47])), isFalse, reason: 'not a JPEG');
  });
}

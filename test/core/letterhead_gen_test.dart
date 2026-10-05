import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:pdf_nova/core/pdf/letterhead_gen.dart';
import 'package:pdf_nova/core/pdf/sf_ops.dart' show Fonts;
import 'package:pdfrx/pdfrx.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() async {
    Pdfrx.pdfiumModulePath = File('build/native_assets/windows/pdfium.dll').absolute.path;
    await pdfrxInitialize();
  });

  test('built-in letterheads are one page of the document size, the header carries the organisation name', () async {
    final fonts = Fonts(File('assets/fonts/Inter-Regular.ttf').readAsBytesSync(), File('assets/fonts/NotoNaskhArabic-Regular.ttf').readAsBytesSync());
    for (final style in LetterheadStyle.values) {
      final bytes = await generateLetterhead(style, fonts, width: 612, height: 792, title: 'ACME Holdings', subtitle: '1 Main Street');
      final doc = await PdfDocument.openData(Uint8List.fromList(bytes));
      try {
        expect(doc.pages, hasLength(1));
        expect(doc.pages.first.width, closeTo(612, .5));
        expect(doc.pages.first.height, closeTo(792, .5));
        final text = (await doc.pages.first.loadText())?.fullText ?? '';
        expect(text.contains('ACME Holdings'), style == LetterheadStyle.header, reason: '$style');
      } finally {
        await doc.dispose();
      }
    }
  });
}

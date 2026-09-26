import 'dart:io';
import 'dart:ui' show Rect;

import 'package:flutter_test/flutter_test.dart';
import 'package:paperly/core/ocr/ocr_service.dart';
import 'package:paperly/core/ocr/searchable_pdf.dart';
import 'package:paperly/core/pdf/pdf_ops.dart';
import 'package:paperly/core/pdf/pdfium_edit.dart';
import 'package:pdf/pdf.dart' show PdfPageFormat;
import 'package:pdf/widgets.dart' as pw;
import 'package:pdfrx/pdfrx.dart';

OcrLine line(String text, Rect box, {double? confidence}) => OcrLine(text, box, [OcrWord(text, box)], rtl: isArabicText(text), confidence: confidence);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('all six Paperly languages plus Automatic; unknown settings fall back to Automatic', () {
    expect(OcrLanguage.values.map((e) => e.name), ['auto', 'en', 'fr', 'ar', 'es', 'de', 'it']);
    expect(
      [
        for (final l in OcrLanguage.values)
          if (l.latin) l.name,
      ],
      ['en', 'fr', 'es', 'de', 'it'],
    );
    expect(ocrLanguageFromSetting('de'), OcrLanguage.de);
    expect(ocrLanguageFromSetting('xx'), OcrLanguage.auto);
  });

  test('Arabic goes into the PDF in visual order (runs swapped, letters reversed, marks before their letter)', () {
    expect(visualOrder('مرحبا'), 'ابحرم');
    expect(visualOrder('عام2024'), '2024ماع', reason: 'digits keep their order');
    expect(visualOrder('سَّلا'), 'الَّس', reason: 'fatha and shadda travel with their letter, in order');
  });

  test('ligatures are split so typed searches match', () {
    expect(searchableForm('ﬁnal ofﬁce'), 'final office');
  });

  test('Automatic: ML Kit output that looks like another script triggers the Arabic pass', () {
    OcrPage page(List<OcrLine> lines) => OcrPage(lines, engine: 'mlkit-latin', language: 'en');
    final confident = page([for (var i = 0; i < 5; i++) line('Invoice number 4821 total due', Rect.fromLTWH(0, i * 40.0, 400, 30), confidence: .9)]);
    expect(looksLikeOtherScript(confident), isFalse);
    expect(looksLikeOtherScript(page([line('Ab', const Rect.fromLTWH(0, 0, 40, 20), confidence: .9)])), isTrue, reason: 'little text');
    final unsure = page([...confident.lines, line('llo oiL uıl', const Rect.fromLTWH(0, 300, 400, 30), confidence: .3), line('ul lıo', const Rect.fromLTWH(0, 340, 400, 30), confidence: .2)]);
    expect(looksLikeOtherScript(unsure), isTrue, reason: 'ML Kit unsure of 2 of 7 lines');
  });

  test('Automatic merge: Tesseract Arabic lines replace the Latin garbage under them; real Latin lines stay', () {
    final latin = OcrPage(
      [
        line('Facture numero 4821', const Rect.fromLTWH(100, 100, 500, 40), confidence: .9),
        line('ol yl8', const Rect.fromLTWH(300, 200, 300, 40), confidence: .3),
        line('Montant total', const Rect.fromLTWH(100, 300, 400, 40), confidence: .88),
      ],
      engine: 'mlkit-latin',
      language: 'fr',
    );
    final arabic = OcrPage([line('فاتورة رقم', const Rect.fromLTWH(290, 195, 320, 45)), line('Montant', const Rect.fromLTWH(100, 300, 200, 40))], engine: 'tesseract', language: 'ar');
    final merged = mergeAuto(latin, arabic);
    expect(merged.lines.map((l) => l.text), ['Facture numero 4821', 'فاتورة رقم', 'Montant total']);
    expect(merged.engine, 'mlkit+tesseract');
    // No Arabic found: the richer of the two readings wins.
    expect(mergeAuto(latin, OcrPage([line('x', const Rect.fromLTWH(0, 0, 9, 9))], engine: 'tesseract', language: 'ar')), same(latin));
  });

  test('words already in the text layer are not added again', () {
    final ocr = OcrPage(
      [
        OcrLine('Scanned with PhoneScan', const Rect.fromLTWH(0, 0, 400, 20), const [OcrWord('Scanned', Rect.fromLTWH(0, 0, 100, 20)), OcrWord('PhoneScan', Rect.fromLTWH(200, 0, 200, 20))]),
        OcrLine('Invoice', const Rect.fromLTWH(0, 100, 200, 30), const [OcrWord('Invoice', Rect.fromLTWH(0, 100, 200, 30))]),
      ],
      engine: 'mlkit-latin',
      language: 'en',
    );
    // pxToPt .5: the stamp's text sits at y 0-10 pt, x 0-200 pt.
    final left = withoutWordsOn(ocr, const [Rect.fromLTWH(0, 0, 200, 10)], .5);
    expect(left.lines.map((l) => l.text), ['Invoice']);
  });

  group('text layer on the host PDFium', () {
    final pdfium = File('build/native_assets/windows/pdfium.dll');
    setUpAll(() async {
      Pdfrx.pdfiumModulePath = pdfium.absolute.path;
      await pdfrxInitialize();
    });

    test('words of all six languages are found in the exported text layer, and verification passes', () async {
      final doc = pw.Document()..addPage(pw.Page(pageFormat: PdfPageFormat.a4, build: (_) => pw.SizedBox()));
      final dir = await Directory.systemTemp.createTemp('ocrlayer');
      final path = '${dir.path}/blank.pdf';
      await File(path).writeAsBytes(await doc.save());
      const words = ['Invoice', 'comptabilité', 'número', 'dreißig', 'contabilità', 'œuvre', 'فاتورة', 'المحاسبة', 'مرحبا', 'بالعالم', 'السَّلامُ', 'عام2024', 'ثلاثين', 'وصل'];
      final po = PageOcr(0, OcrPage([for (final (i, w) in words.indexed) line(w, Rect.fromLTWH(100, 100.0 + i * 50, 300, 40))], engine: 'test', language: 'x'), 72 / 300);
      final out = await applyTextLayer(path, [po]);
      await verifySearchable(out, [po]);
      final d = await PdfDocument.openData(out);
      final text = await pageText(d.pages.first);
      await d.dispose();
      for (final w in words) {
        expect(text, contains(w), reason: w);
      }
    }, skip: pdfium.existsSync() ? false : 'host PDFium not built');

    test('verification fails when a script is missing from the layer (Arabic can no longer hide behind Latin)', () async {
      final doc = pw.Document()..addPage(pw.Page(pageFormat: PdfPageFormat.a4, build: (_) => pw.SizedBox()));
      final dir = await Directory.systemTemp.createTemp('ocrlayer2');
      final path = '${dir.path}/blank.pdf';
      await File(path).writeAsBytes(await doc.save());
      final latinOnly = PageOcr(0, OcrPage([line('Invoice payment delivery', const Rect.fromLTWH(100, 100, 300, 40))], engine: 'test', language: 'en'), 72 / 300);
      final out = await applyTextLayer(path, [latinOnly]);
      final claimed = PageOcr(0, OcrPage([...latinOnly.ocr.lines, line('فاتورة المحاسبة', const Rect.fromLTWH(100, 200, 300, 40))], engine: 'test', language: 'ar'), 72 / 300);
      await expectLater(verifySearchable(out, [claimed]), throwsA(isA<Object>()));
    }, skip: pdfium.existsSync() ? false : 'host PDFium not built');
  });
}

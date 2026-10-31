import 'dart:io';
import 'dart:ui' show Rect;

import 'package:flutter_test/flutter_test.dart';
import 'package:pdf_nova/core/errors/pdf_nova_failure.dart';
import 'package:pdf_nova/core/ocr/ocr_service.dart';
import 'package:pdf_nova/core/ocr/searchable_pdf.dart';
import 'package:pdf_nova/core/pdf/pdf_ops.dart';
import 'package:pdf_nova/core/pdf/pdfium_edit.dart';
import 'package:pdf/pdf.dart' show PdfPageFormat;
import 'package:pdf/widgets.dart' as pw;
import 'package:pdfrx/pdfrx.dart';

OcrLine line(String text, Rect box, {double? confidence}) => OcrLine(text, box, [OcrWord(text, box)], rtl: isArabicText(text), confidence: confidence);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('all six PDF NOVA languages plus Automatic; unknown settings fall back to Automatic', () {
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
    expect(visualOrder('فهد 3 7'), '7 3 دهف', reason: 'after Arabic, a space does not join two numbers (bidi W2: Arabic numbers)');
    expect(visualOrder('رقم 1,500.00'), '1,500.00 مقر', reason: 'a number separator does');
    expect(visualOrder('رقم 2026-0147'), '2026-0147 مقر', reason: 'and a hyphen (what PDFium reads back as written)');
    expect(visualOrder('من PDF NOVA'), 'PDF NOVA نم', reason: 'Latin words keep their space');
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
    // Tesseract's low-confidence guesses (handwriting, a stamp, a photo read as Arabic) don't replace ML Kit's text.
    final guesses = OcrPage(
      [line('فاتورة رقم', const Rect.fromLTWH(290, 195, 320, 45), confidence: .38), line('ببب ححح', const Rect.fromLTWH(100, 300, 400, 40), confidence: .45)],
      engine: 'tesseract',
      language: 'ar',
    );
    expect(mergeAuto(latin, guesses), same(latin));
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

    test('words boxed edge to edge (as OCR engines box them) keep their spaces on copy, each word on its own box', () async {
      final doc = pw.Document()..addPage(pw.Page(pageFormat: PdfPageFormat.a4, build: (_) => pw.SizedBox()));
      final dir = await Directory.systemTemp.createTemp('ocrspaces');
      final path = '${dir.path}/blank.pdf';
      await File(path).writeAsBytes(await doc.save());
      // Pixel boxes at 300 DPI that touch or overlap, like ML Kit's for the emulator's Italian page ("dellariunione").
      OcrLine ltr(String text, double top, {double gap = -2, double x0 = 300}) {
        final parts = text.split(' ');
        var x = x0;
        final words = <OcrWord>[];
        for (final w in parts) {
          final width = w.length * 24.0;
          words.add(OcrWord(w, Rect.fromLTWH(x, top, width, 50)));
          x += width + gap; // -2: the next box starts inside this one; > 0: a gap between the words
        }
        return OcrLine(text, Rect.fromLTRB(x0, top, x, top + 50), words);
      }

      OcrLine rtl(String text, double top) {
        final parts = text.split(' ');
        var x = 2200.0;
        final words = <OcrWord>[];
        for (final w in parts) {
          final width = w.length * 26.0;
          words.add(OcrWord(w, Rect.fromLTWH(x - width, top, width, 50)));
          x -= width; // reading order runs leftwards, boxes touching
        }
        return OcrLine(text, Rect.fromLTRB(x, top, 2200, top + 50), words, rtl: true);
      }

      const it = 'Verbale della riunione di condominio';
      const fr = 'Le budget a été approuvé à l’unanimité';
      const ar = 'يرجى الاتصال بقسم المحاسبة';
      // One printed line that OCR cut in two pieces whose ends touch ("withinthirty", build 6 on a phone).
      final cut = ltr('payment is due within', 750);
      final rest = ltr('thirty days of delivery', 750, x0: cut.box.right - 2);
      final ocr = OcrPage([ltr(it, 300), ltr(fr, 450, gap: 14), rtl(ar, 600), cut, rest], engine: 'test', language: 'it');
      final po = PageOcr(0, ocr, 72 / 300);
      final out = await applyTextLayer(path, [po]);
      await verifySearchable(out, [po]);
      final d = await PdfDocument.openData(out);
      final page = d.pages.first;
      final t = (await page.loadText())!;
      expect(t.fullText, contains(it), reason: 'copy keeps the spaces: ${t.fullText}');
      expect(t.fullText, contains(fr));
      expect(t.fullText, contains('within thirty'), reason: 'a line cut in two keeps the space at the cut: ${t.fullText}');
      for (final w in ar.split(' ')) {
        expect(t.fullText.replaceAll('ی', 'ي'), contains(w));
      }
      expect(RegExp('[؀-ۿ]+ [؀-ۿ]+ [؀-ۿ]+ [؀-ۿ]+').hasMatch(t.fullText), isTrue, reason: 'Arabic words separated: ${t.fullText}');
      // The letters of each Latin word stay on that word's box (the space sits in the gap after it).
      var from = 0;
      for (final w in [...ocr.lines[0].words, ...ocr.lines[1].words]) {
        final at = t.fullText.indexOf(w.text, from);
        from = at + w.text.length;
        final box = [for (var i = at; i < at + w.text.length; i++) t.charRects[i].toRect(page: page)].reduce((a, b) => a.expandToInclude(b));
        final want = Rect.fromLTRB(w.box.left * po.pxToPt, w.box.top * po.pxToPt, w.box.right * po.pxToPt, w.box.bottom * po.pxToPt);
        // 1.2 pt: PDFium reports glyph boxes (a narrow "i" ends before its advance); words stretched into the gap after them were off by the whole gap (3.4 pt here).
        expect((box.left - want.left).abs(), lessThan(want.width * .03 + 1.2), reason: '${w.text}: $box vs $want');
        expect((box.right - want.right).abs(), lessThan(want.width * .03 + 1.2), reason: '${w.text}: $box vs $want');
      }
      await d.dispose();
    }, skip: pdfium.existsSync() ? false : 'host PDFium not built');

    test('a page whose layer cannot be verified loses only its own layer, not the other pages\' (Save scan, Searchable PDF)', () async {
      final doc = pw.Document();
      for (var i = 0; i < 3; i++) {
        doc.addPage(pw.Page(pageFormat: PdfPageFormat.a4, build: (_) => pw.SizedBox()));
      }
      final dir = await Directory.systemTemp.createTemp('ocrpartial');
      final path = '${dir.path}/three.pdf';
      await File(path).writeAsBytes(await doc.save());
      PageOcr page(int i, String text, Rect box) => PageOcr(i, OcrPage([line(text, box)], engine: 'test', language: 'en'), 72 / 300);
      final pages = [
        page(0, 'Planning committee minutes', const Rect.fromLTWH(100, 100, 900, 60)),
        // What an engine made of a handwritten page: words it cannot place (zero-width boxes) are never in the layer.
        page(1, 'scribble guess', const Rect.fromLTWH(100, 100, 0, 60)),
        // A page with real text and a guess the layer can't carry (a stamp read as words): the real text stays.
        PageOcr(
          2,
          OcrPage([line('Budget requests deadline', const Rect.fromLTWH(100, 100, 900, 60)), line('zzguess qqword', const Rect.fromLTWH(100, 300, 0, 60))], engine: 'test', language: 'en'),
          72 / 300,
        ),
      ];
      await expectLater(verifySearchable(await applyTextLayer(path, pages), pages), throwsA(isA<PdfNovaFailure>()), reason: 'the whole-document check fails');
      final r = await searchableLayer(path, pages);
      expect(r.pages.map((p) => p.pageIndex), [0, 2]);
      final d = await PdfDocument.openData(r.pdf);
      expect(await pageText(d.pages[0]), contains('committee'));
      expect(await pageText(d.pages[2]), allOf(contains('deadline'), isNot(contains('zzguess'))));
      expect(r.pages[1].ocr.text, 'Budget requests deadline', reason: 'the unverifiable words are dropped, the rest of the page kept');
      expect((await pageText(d.pages[1])).trim(), isEmpty);
      await d.dispose();
      await expectLater(searchableLayer(path, [pages[1]]), throwsA(isA<PdfNovaFailure>().having((f) => f.kind, 'kind', FailureKind.ocrFailed)), reason: 'nothing searchable: an error, nothing saved');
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

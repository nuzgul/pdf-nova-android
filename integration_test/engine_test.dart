// On-device verification of the real PDF / OCR engines (PDFium, Syncfusion, ML Kit, Tesseract).
// Run: flutter test integration_test/engine_test.dart -d <device>
import 'dart:convert';
import 'dart:io';

import 'package:archive/archive.dart';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:integration_test/integration_test.dart';
import 'package:paperly/core/ai/ai_models.dart';
import 'package:paperly/core/ai/ai_service.dart';
import 'package:paperly/core/ai/doc_index.dart';
import 'package:paperly/core/conversion/conversion_provider.dart';
import 'package:paperly/core/conversion/ooxml.dart';
import 'package:paperly/core/conversion/pdf_layout.dart';
import 'package:paperly/core/ocr/ocr_service.dart';
import 'package:paperly/core/ocr/searchable_pdf.dart';
import 'package:paperly/core/pdf/image_pdf.dart';
import 'package:paperly/core/pdf/pdfium_edit.dart';
import 'package:paperly/core/pdf/redaction.dart';
import 'package:paperly/core/pdf/pdf_ops.dart';
import 'package:paperly/core/pdf/pdf_tools.dart';
import 'package:paperly/core/pdf/sf_ops.dart';
import 'package:paperly/features/pdf_editor/edit_items.dart';
import 'package:paperly/features/page_organizer/crop_screen.dart';
import 'package:path_provider/path_provider.dart';
import 'package:pdf/pdf.dart' show PdfPageFormat;
import 'package:pdf/widgets.dart' as pw;
import 'package:pdfrx/pdfrx.dart';
import 'package:syncfusion_flutter_pdf/pdf.dart' as sf;

import 'arabic_sample.dart';

late Directory tmp;

Future<String> write(String name, List<int> bytes) async {
  final f = File('${tmp.path}/$name');
  await f.writeAsBytes(bytes);
  return f.path;
}

/// Text PDF with [pages] pages; page N contains "Page N marker".
Future<String> textPdf(String name, int pages) async {
  final doc = pw.Document();
  for (var i = 1; i <= pages; i++) {
    doc.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        build: (_) => pw.Text('Page $i marker invoice', style: const pw.TextStyle(fontSize: 24)),
      ),
    );
  }
  return write(name, await doc.save());
}

Future<List<String>> texts(Uint8List pdf, {String? password}) async {
  final d = await PdfDocument.openData(pdf, passwordProvider: password == null ? null : () => password, firstAttemptByEmptyPassword: password == null);
  try {
    return [for (final p in d.pages) await pageText(p)];
  } finally {
    await d.dispose();
  }
}

/// Image-only "scan": large black text on white, rendered with the image package's bitmap font.
Future<String> scanPdf() async {
  final im = img.Image(width: 1240, height: 1754);
  img.fill(im, color: img.ColorRgb8(255, 255, 255));
  var y = 120;
  for (final line in ['PAPERLY INVOICE', 'TOTAL 1893.87', 'TERMINATION CLAUSE SEVEN']) {
    img.drawString(im, line, font: img.arial48, x: 100, y: y, color: img.ColorRgb8(0, 0, 0));
    y += 110;
  }
  final big = img.copyResize(im, width: 2480); // ~300 DPI glyph size for the recogniser
  final jpg = await write('scan.jpg', img.encodeJpg(big, quality: 92));
  return write('scan.pdf', await imagesToPdf([ImageInput(jpg)], const ImagePdfOptions(marginPt: 0, paper: PaperSize.fitImage)));
}

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    await pdfrxFlutterInitialize();
    tmp = await Directory('${(await getTemporaryDirectory()).path}/engine_test').create(recursive: true);
  });

  testWidgets('merge, split, reorganize keep text and page order', (t) async {
    final a = await textPdf('a.pdf', 3), b = await textPdf('b.pdf', 2);
    final merged = await mergePdfs([(path: a, password: null), (path: b, password: null)]);
    final mt = await texts(merged);
    expect(mt.length, 5);
    expect(mt[3], contains('Page 1 marker'));

    final m = await write('m.pdf', merged);
    final parts = await splitPdf(m, [
      [1, 2],
      [5],
    ]);
    expect(parts.length, 2);
    expect((await texts(parts[1])).single, contains('Page 2 marker'));

    final re = await reorganizePdf(m, const [PageSpec(3), PageSpec(1, quarterTurns: 1), PageSpec(1)]);
    final rt = await texts(re);
    expect(rt.length, 3);
    expect(rt.first, contains('Page 3 marker'));
    final d = await PdfDocument.openData(re);
    expect(d.pages[1].rotation, PdfPageRotation.clockwise90);
    await d.dispose();
  });

  testWidgets('compression reports real sizes; light keeps text', (t) async {
    final src = await textPdf('c.pdf', 4);
    final light = await recompressPdf(await File(src).readAsBytes());
    expect((await texts(light)).first, contains('Page 1 marker'));
    final raster = await () async {
      final doc = await openForProcessing(src);
      try {
        return await jpegPagesToPdf(doc.pages.length, (i) async {
          final r = await renderPageBgra(doc.pages[i], 100);
          return (jpeg: await encodeBgra(r.bgra, r.width, r.height, quality: 50), widthPt: doc.pages[i].width, heightPt: doc.pages[i].height);
        });
      } finally {
        await doc.dispose();
      }
    }();
    expect((await texts(raster)).length, 4);
  });

  testWidgets('design marks, protection, unlock, metadata, flatten', (t) async {
    final src = await textPdf('d.pdf', 2);
    final fonts = Fonts((await rootBundle.load('assets/fonts/Inter-Regular.ttf')).buffer.asUint8List(), (await rootBundle.load('assets/fonts/NotoNaskhArabic-Regular.ttf')).buffer.asUint8List());
    final wm = await applyDesign(await File(src).readAsBytes(), fonts, const DesignSpec(kind: DesignKind.pageNumbers, numberFormat: NumberFormatKind.nOfTotal));
    final wt = await texts(wm);
    expect(wt[1], contains('2 / 2'));

    final prot = await protectPdf(await File(src).readAsBytes(), userPassword: 'secret-123');
    final protPath = await write('p.pdf', prot);
    await expectLater(PdfDocument.openFile(protPath, passwordProvider: () => null), throwsA(isA<PdfPasswordException>()));
    expect((await texts(prot, password: 'secret-123')).first, contains('Page 1 marker'));
    final unlocked = await resavePdf(protPath, password: 'secret-123', removeSecurity: true);
    expect((await texts(unlocked)).first, contains('Page 1 marker'));

    final meta = await readMetadata(await File(src).readAsBytes());
    final clean = await readMetadata(await removeMetadata(await File(src).readAsBytes()));
    expect(clean.fields.containsKey('producer') && clean.fields['producer']!.isNotEmpty, isFalse, reason: 'producer removed (was ${meta.fields})');

    final flat = await flattenPdf(await File(src).readAsBytes());
    expect((await texts(flat)).length, 2);
  });

  testWidgets('OCR (ML Kit) + invisible text layer makes a scan searchable', (t) async {
    final scan = await scanPdf();
    expect((await texts(await File(scan).readAsBytes())).first.trim(), isEmpty, reason: 'image-only input');
    final r = await ocrPdf(scan, service: OcrService(), language: OcrLanguage.en, workDir: tmp);
    expect(r.pages.single.ocr.text.toUpperCase(), contains('INVOICE'));
    final out = await applyTextLayer(scan, r.pages);
    await verifySearchable(out, r.pages);
    final text = (await texts(out)).first.toUpperCase();
    expect(text, contains('INVOICE'));
    expect(text, contains('TERMINATION'));

    // Tools that need text read a scan with OCR themselves instead of failing with "run OCR first".
    final conv = LocalOfficeConversionProvider(
      scanOcr: (path, pages, {password, onProgress, isCancelled}) async =>
          (await ocrPdf(path, service: OcrService(), language: OcrLanguage.en, workDir: tmp, onlyPages: pages, skipPagesWithText: false)).pages,
    );
    final blocks = readDocx(await conv.convert(File(scan), DocFormat.pdf, DocFormat.docx));
    expect(blocks.whereType<ParaBlock>().map((b) => b.text).join(' ').toUpperCase(), contains('INVOICE'));
  });

  testWidgets('Arabic OCR via Tesseract (ara+eng) returns Arabic words with boxes', (t) async {
    final path = await write('ar.jpg', base64Decode(arabicSampleJpegBase64));
    final page = await TesseractEngine().recognize(path);
    expect(page.lines, isNotEmpty);
    expect(isArabicText(page.text), isTrue, reason: page.text);
    expect(page.lines.expand((l) => l.words).every((w) => w.box.width > 0), isTrue);
  });

  testWidgets('editor: add text, replace existing text (new glyphs), whiteout, markup, ink', (t) async {
    final src = await textPdf('e.pdf', 1);
    final objs = await pdfiumRead(src, (e) => e.withPage(0, (p) => [for (final o in p.textObjects()) (o.index, o.text)]));
    final target = objs.firstWhere((o) => o.$2.contains('marker'));
    final out = await applyEdits(src, [
      TextItem(page: 0, box: const Rect.fromLTWH(50, 300, 300, 20), text: 'Added PAPERLY note', size: 14),
      WhiteoutItem(page: 0, box: const Rect.fromLTWH(40, 500, 100, 40)),
      MarkupItem(page: 0, kind: MarkupKind.highlight, viewRects: const [Rect.fromLTWH(40, 40, 100, 20)], pageRects: const [Rect.fromLTRB(40, 780, 140, 800)]),
      InkItem(
        page: 0,
        strokes: const [
          [Offset(60, 600), Offset(120, 650), Offset(200, 610)],
        ],
      ),
      TextObjectEdit(page: 0, index: target.$1, original: Rect.zero, originalText: target.$2, style: const SourceTextStyle(), text: 'Page 1 shifted by Zhivago'),
    ]);
    final text = (await texts(out)).single;
    expect(text, contains('Added PAPERLY note'));
    expect(text, contains('Zhivago'), reason: text);
    expect(text, isNot(contains('marker')));
  });

  testWidgets('editor: source text style is read; rotated text/image/shapes export', (t) async {
    final src = await textPdf('s.pdf', 1);
    final objs = await readTextObjects(src, 0);
    final marker = objs.firstWhere((o) => o.text.contains('marker'));
    expect(marker.style.font, FontKind.sans, reason: marker.style.fontName); // pdf package default = Helvetica
    expect(marker.style.bold, isFalse);
    expect(marker.style.size, closeTo(24, 1));
    final png = File('${(await getTemporaryDirectory()).path}/px.png')..writeAsBytesSync(img.encodePng(img.Image(width: 8, height: 4)..clear(img.ColorRgb8(200, 30, 30))));
    final out = await applyEdits(src, [
      TextItem(page: 0, box: const Rect.fromLTWH(100, 300, 200, 20), text: 'Rotated PAPERLY', size: 14, rotation: 30),
      ImageItem(page: 0, box: const Rect.fromLTWH(100, 400, 80, 40), path: png.path, rotation: 45),
      for (final k in ShapeKind.values) ShapeItem(page: 0, kind: k, a: const Offset(50, 500), b: const Offset(150, 560), fill: 0xFF3525CD, opacity: .5, rotation: 15),
    ]);
    expect((await texts(out)).single, contains('Rotated PAPERLY'));
    final doc = await PdfDocument.openData(out);
    expect(doc.pages.length, 1);
    await doc.dispose();
  });

  testWidgets('true redaction removes text and verifies; untouched pages keep text', (t) async {
    final src = await textPdf('r.pdf', 2);
    final doc = await PdfDocument.openFile(src);
    final boxes = await findTermRects(doc, 'invoice');
    await doc.dispose();
    expect(boxes.keys.toSet(), {0, 1});
    final out = await redactPdf(src, boxes, mustNotContain: const ['invoice'], dpi: 120);
    final all = await texts(out);
    expect(all.length, 2);
    expect(all.join(' ').toLowerCase(), isNot(contains('invoice')));

    final one = await redactPdf(src, {
      0: const [Rect.fromLTWH(0, 0, 100, 100)],
    }, dpi: 100);
    final ot = await texts(one);
    expect(ot[0].trim(), isEmpty);
    expect(ot[1], contains('Page 2 marker'));
  });

  testWidgets('forms: read AcroForm fields, fill + flatten', (t) async {
    final d = sf.PdfDocument();
    final page = d.pages.add();
    d.form.fields.add(sf.PdfTextBoxField(page, 'full_name', const Rect.fromLTWH(50, 50, 250, 24)));
    d.form.fields.add(sf.PdfCheckBoxField(page, 'agree', const Rect.fromLTWH(50, 100, 18, 18)));
    final bytes = Uint8List.fromList(await d.save());
    d.dispose();
    final fields = await readFormFields(bytes);
    expect(fields.map((f) => f.kind), [FormFieldKind.text, FormFieldKind.checkbox]);
    final filled = await fillFormFields(bytes, {0: 'Alice Example', 1: true});
    final again = await readFormFields(filled);
    expect(again.first.text, 'Alice Example');
    expect(again[1].checked, isTrue);
    final flat = await fillFormFields(bytes, {0: 'Alice Example'}, flatten: true);
    expect((await texts(flat)).single, contains('Alice Example'));
  });

  testWidgets('crop pages, then edits land where placed on a page with an offset box', (t) async {
    final src = await textPdf('crop.pdf', 2);
    final cropped = await cropPdf(src, const Rect.fromLTRB(.1, .05, .9, .5));
    final d = await PdfDocument.openData(cropped);
    expect(d.pages.first.width, closeTo(PdfPageFormat.a4.width * .8, 2));
    expect(d.pages.first.height, closeTo(PdfPageFormat.a4.height * .45, 2));
    await d.dispose();

    final cpath = await write('cropped.pdf', cropped);
    final out = await applyEdits(cpath, [TextItem(page: 0, box: const Rect.fromLTWH(20, 30, 220, 20), text: 'ORIGINTEST', size: 14)]);
    final od = await PdfDocument.openData(out);
    final page = od.pages.first;
    final text = await page.loadStructuredText();
    final i = text.fullText.indexOf('ORIGINTEST');
    expect(i, greaterThanOrEqualTo(0), reason: text.fullText);
    final r = text.charRects[i].toRect(page: page, scaledPageSize: Size(page.width, page.height));
    expect(r.left, closeTo(20, 4), reason: 'x relative to the visible (cropped) page');
    expect(r.bottom, closeTo(30 + 14 * .9, 5), reason: 'baseline relative to the visible page');
    await od.dispose();
  });

  testWidgets('conversion on device: DOCX → PDF keeps text; PDF → DOCX / XLSX / PPTX keep editable text and layout', (t) async {
    const conv = LocalOfficeConversionProvider();
    // DOCX → PDF
    LayoutPage page(List<String> paras) => LayoutPage(
      595,
      842,
      [for (final (i, t) in paras.indexed) LayoutParagraph(Rect.fromLTWH(72, 72.0 + i * 30, 300, 14), [StyledRun(t)])],
      const [],
      left: 72,
      top: 72,
      right: 72,
      bottom: 72,
    );
    final docx = await write(
      'c.docx',
      writeLayoutDocx([
        page(['Quarterly PAPERLY report', 'Revenue grew twelve percent.']),
        page(['Second page conclusion']),
      ]),
    );
    final fromDocx = await conv.convert(File(docx), DocFormat.docx, DocFormat.pdf);
    final docxText = (await texts(fromDocx)).join(' ');
    expect(docxText, contains('PAPERLY'));
    expect(docxText, contains('conclusion'));

    // A PDF with a real table, then PDF → XLSX / DOCX / PPTX.
    final tableDoc = pw.Document();
    tableDoc.addPage(
      pw.Page(
        build: (_) => pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            pw.Text('Order summary PAPERLY', style: const pw.TextStyle(fontSize: 18)),
            pw.SizedBox(height: 20),
            pw.TableHelper.fromTextArray(
              data: const [
                ['Item', 'Qty', 'Price'],
                ['Paper', '10', '4.50'],
                ['Toner', '2', '39.00'],
                ['Stapler', '1', '12.00'],
              ],
            ),
          ],
        ),
      ),
    );
    final pdf = await write('table.pdf', await tableDoc.save());
    final sheets = readXlsx(await conv.convert(File(pdf), DocFormat.pdf, DocFormat.xlsx));
    expect(sheets.expand((s) => s.rows).expand((r) => r), containsAll(['Qty', 'Toner', '39.00']));
    final docxOut = await conv.convert(File(pdf), DocFormat.pdf, DocFormat.docx);
    final blocks = readDocx(docxOut);
    expect(blocks.whereType<ParaBlock>().map((b) => b.text).join(' '), contains('Order summary PAPERLY'));
    expect(blocks.whereType<TableBlock>().expand((b) => b.rows).expand((r) => r), containsAll(['Qty', 'Toner', '39.00']), reason: 'the table stays a table');
    final xml = utf8.decode(ZipDecoder().decodeBytes(docxOut).findFile('word/document.xml')!.content);
    expect(xml, contains('<w:sz w:val="36"/>'), reason: 'the 18 pt title keeps its size');
    expect(xml, contains('<w:pgSz w:w="11906"'), reason: 'A4 page size kept');
    final slides = readPptx(await conv.convert(File(pdf), DocFormat.pdf, DocFormat.pptx));
    expect(slides, hasLength(1));
    expect(slides.single.images.single.length, greaterThan(1000), reason: 'page graphics as the background');
    expect([slides.single.title, ...slides.single.paragraphs].join(' '), contains('Order summary PAPERLY'), reason: 'text is editable');
  });

  testWidgets('AI on device: analyzer and tasks on text extracted from a real PDF', (t) async {
    final doc = pw.Document();
    doc.addPage(
      pw.Page(
        build: (_) => pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            pw.Text('INVOICE'),
            pw.Text('Invoice No: INV-2026-0142'),
            pw.Text('Bill to: Acme Trading Ltd'),
            pw.Text('Total due 1,785.00 EUR'),
            pw.Text('Due date: 03/10/2026'),
            pw.Text('Please pay within 30 days by bank transfer.'),
          ],
        ),
      ),
    );
    final bytes = await doc.save();
    final pd = await PdfDocument.openData(bytes);
    final pages = [for (final p in pd.pages) await pageText(p)];
    await pd.dispose();
    final corpus = AiCorpus(['invoice.pdf'], [pages]);
    final s = await const LocalAnalysisProvider().summarize(corpus, locale: 'en');
    String? f(FieldKey k) => s.fields.firstWhere((x) => x.key == k).value;
    expect(s.type, DocType.invoice);
    expect(f(FieldKey.invoiceNumber), 'INV-2026-0142');
    expect(f(FieldKey.total), '1,785.00');
    expect(f(FieldKey.dueDate), '03/10/2026');
    final tasks = await const LocalAnalysisProvider().extractTasks(corpus, locale: 'en');
    expect(tasks.map((t) => t.deadline), containsAll(['within 30 days', '03/10/2026']), reason: 'the payment request and the invoice due date');
  });

  testWidgets('new PDF tools: insert, blank pages, gray/B&W, resize, images, letterhead, find & replace, PDF/A', (t) async {
    // Insert: 2 blank pages after page 1, then page 2 of another PDF.
    final base = await textPdf('base.pdf', 3), other = await textPdf('other.pdf', 2);
    final inserted = await insertPages(base, 1, [const InsertBlank(2), InsertPdf(other, pages: const [2])]);
    final it = await texts(inserted);
    expect(it, hasLength(6));
    expect(it[0], contains('Page 1'));
    expect(it[1].trim(), isEmpty);
    expect(it[2].trim(), isEmpty);
    expect(it[3], contains('Page 2 marker'), reason: 'page 2 of the other PDF');
    expect(it[4], contains('Page 2'));
    expect(it[5], contains('Page 3'));

    // Blank pages: the two inserted ones.
    final withBlanks = await write('with_blanks.pdf', inserted);
    expect(await findBlankPages(withBlanks), [1, 2]);

    // Gray and B&W keep the text searchable; pixels are gray.
    for (final bw in [false, true]) {
      final out = await recolorPdf(base, blackAndWhite: bw, workDir: tmp);
      expect((await texts(out)).first, contains('Page 1 marker'), reason: 'text layer kept (bw: $bw)');
      final d = await PdfDocument.openData(out);
      final r = await renderPageBgra(d.pages.first, 30);
      await d.dispose();
      var colour = 0;
      for (var i = 0; i < r.bgra.length; i += 4) {
        if ((r.bgra[i] - r.bgra[i + 2]).abs() > 8) colour++;
      }
      expect(colour, 0, reason: 'no colour left (bw: $bw)');
    }

    // Resize: A4 → Letter, text kept.
    final letter = await resizePages(base, PaperFormat.letter, marginPt: 18);
    final ld = await PdfDocument.openData(letter);
    expect(ld.pages.first.width, closeTo(612, 1));
    expect(ld.pages.first.height, closeTo(792, 1));
    expect(await pageText(ld.pages.first), contains('Page 1 marker'));
    await ld.dispose();

    // Extract images: a scan PDF holds one picture.
    final images = await extractImages(await scanPdf());
    expect(images, hasLength(1));
    expect(img.decodeImage(images.single.bytes)!.width, greaterThan(1000), reason: 'own resolution, not a thumbnail');

    // Letterhead behind page 1 only.
    final head = pw.Document()..addPage(pw.Page(pageFormat: PdfPageFormat.a4, build: (_) => pw.Text('ACME LETTERHEAD')));
    final lh = await addLetterhead(base, letterheadPdf: await head.save(), firstPageOnly: true);
    final lt = await texts(lh);
    expect(lt[0], contains('ACME LETTERHEAD'));
    expect(lt[0], contains('Page 1 marker'));
    expect(lt[1], isNot(contains('ACME')));

    // Find and replace.
    final m = await findMatches(base, 'invoice');
    expect(m.found, 3);
    expect(m.replaceable, 3);
    final replaced = await texts(await replaceText(base, 'invoice', 'receipt'));
    expect(replaced.every((p) => p.contains('receipt') && !p.contains('invoice')), isTrue, reason: '$replaced');

    // The rest of the line closes up behind a shorter word; a separate column further right stays put.
    final line = pw.Document()
      ..addPage(
        pw.Page(
          build: (_) => pw.Row(children: [pw.Text('Quarterly '), pw.Text('Report'), pw.SizedBox(width: 200), pw.Text('Total')]),
        ),
      );
    final linePdf = await write('line.pdf', await line.save());
    Future<Map<String, double>> lefts(String path) =>
        pdfiumRead(path, (e) => e.withPage(0, (p) => {for (final o in p.textObjects()) o.text.trim(): o.bounds.left}));
    final before = await lefts(linePdf);
    final after = await lefts(await write('line2.pdf', await replaceText(linePdf, 'Quarterly', 'Annual')));
    expect(after['Report']!, lessThan(before['Report']! - 5), reason: '$before -> $after');
    expect(after['Total'], closeTo(before['Total']!, .5));

    // PDF/A archive copy: identified as PDF/A-2, still searchable.
    final pdfa = await archiveCopy(base, dpi: 100);
    expect(latin1.decode(pdfa, allowInvalid: true), contains('pdfaid:part'));
    expect((await texts(pdfa)).first, contains('marker'));
  });
}

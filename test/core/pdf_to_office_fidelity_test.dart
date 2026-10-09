import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' show Rect;

import 'package:archive/archive.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:pdf_nova/core/conversion/ooxml.dart';
import 'package:pdf_nova/core/conversion/pdf_layout.dart';
import 'package:pdf_nova/core/conversion/pdf_to_office.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:pdfrx/pdfrx.dart' show Pdfrx, pdfrxInitialize;

import 'pdf_layout_test.dart' show expectValidPackage;

String _doc(Uint8List docx) => utf8.decode(ZipDecoder().decodeBytes(docx).findFile('word/document.xml')!.content);

TextPiece _t(String s, double x, double y, {double size = 8, bool bold = false}) => TextPiece(s, Rect.fromLTWH(x, y, s.length * size * .5, size * 1.2), size: size, bold: bold);

/// An invoice-like page: address on the left beside label/value details, a coloured band behind an amounts table,
/// a signature with transparency beside the bank details.
Future<Uint8List> _invoicePdf() async {
  final sig = img.Image(width: 60, height: 30, numChannels: 4)..clear(img.ColorRgba8(0, 0, 0, 0));
  img.drawLine(sig, x1: 2, y1: 25, x2: 58, y2: 4, color: img.ColorRgba8(10, 10, 10, 255), thickness: 3);
  final doc = pw.Document();
  final small = const pw.TextStyle(fontSize: 8);
  doc.addPage(
    pw.Page(
      pageFormat: PdfPageFormat.a4,
      margin: const pw.EdgeInsets.all(60),
      build: (_) => pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Row(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
            children: [
              pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  pw.Text('12 Harbour Road', style: small),
                  pw.Text('Tunis 1000', style: small),
                  pw.Text('Tel 71 000 000', style: small),
                ],
              ),
              pw.SizedBox(
                width: 170,
                child: pw.Column(
                  children: [
                    for (final (k, v) in [('Invoice no.:', '553'), ('Client:', 'Kachouri'), ('Date:', '16/09/2026'), ('Due:', '30/09/2026')])
                      pw.Row(
                        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                        children: [
                          pw.Text(k, style: small),
                          pw.Text(v, style: small),
                        ],
                      ),
                  ],
                ),
              ),
            ],
          ),
          pw.SizedBox(height: 40),
          pw.Container(
            color: PdfColor.fromInt(0xFFEAFAF1),
            padding: const pw.EdgeInsets.all(16),
            child: pw.Column(
              children: [
                for (final (d, q, p) in [('Description', 'Qty', 'Amount'), ('Website maintenance', '1', '315,00'), ('Hosting', '12', '1 200,50')])
                  pw.Row(
                    children: [
                      pw.Expanded(flex: 3, child: pw.Text(d, style: small)),
                      pw.Expanded(
                        child: pw.Text(q, style: small, textAlign: pw.TextAlign.right),
                      ),
                      pw.Expanded(
                        child: pw.Text(p, style: small, textAlign: pw.TextAlign.right),
                      ),
                    ],
                  ),
              ],
            ),
          ),
          pw.SizedBox(height: 30),
          pw.Row(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Expanded(
                child: pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    pw.Text('IBAN TN59 0809', style: small),
                    pw.Text('BIC BIATTNTT', style: small),
                  ],
                ),
              ),
              pw.Image(pw.MemoryImage(Uint8List.fromList(img.encodePng(sig))), width: 90),
            ],
          ),
        ],
      ),
    ),
  );
  return doc.save();
}

/// A report-like document: a title over two columns of prose, dashed and numbered lists (the standard Helvetica draws
/// \u2022 as a path, not a glyph) (page 1); a table with a
/// shaded header row, dates, percentages and amounts, Georgia headings (page 2).
Future<Uint8List> _reportPdf() async {
  final doc = pw.Document();
  const body = pw.TextStyle(fontSize: 9);
  const left =
      'The company grew in every region this year and the board expects another strong year for all the products it sells across Europe and the Middle East, with new offices opening in Tunis and Sfax before the summer.';
  const right =
      'Costs stayed flat as the teams kept their headcount and moved most of the servers to a cheaper provider in the north of the country, which cut the hosting bill by a third over the year.';
  doc.addPage(
    pw.Page(
      pageFormat: PdfPageFormat.a4,
      margin: const pw.EdgeInsets.all(60),
      build: (_) => pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Center(
            child: pw.Text('Quarterly results', style: pw.TextStyle(fontSize: 18, fontWeight: pw.FontWeight.bold)),
          ),
          pw.SizedBox(height: 24),
          pw.Row(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Expanded(child: pw.Text(left, style: body)),
              pw.SizedBox(width: 30),
              pw.Expanded(child: pw.Text(right, style: body)),
            ],
          ),
          pw.SizedBox(height: 30),
          pw.Text('Next steps', style: pw.TextStyle(fontSize: 12, fontWeight: pw.FontWeight.bold)),
          pw.SizedBox(height: 6),
          for (final s in ['-  Hire two engineers', '-  Open the Sfax office', '1.  Sign the lease', '2.  Order the furniture'])
            pw.Padding(
              padding: const pw.EdgeInsets.only(left: 12, bottom: 3),
              child: pw.Text(s, style: body),
            ),
        ],
      ),
    ),
  );
  doc.addPage(
    pw.Page(
      pageFormat: PdfPageFormat.a4,
      margin: const pw.EdgeInsets.all(60),
      build: (_) => pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Text('Payments', style: pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.bold)),
          pw.SizedBox(height: 12),
          pw.Table(
            border: pw.TableBorder.all(color: const PdfColor.fromInt(0xFF888888), width: .6),
            children: [
              pw.TableRow(
                decoration: const pw.BoxDecoration(color: PdfColor.fromInt(0xFFDDEEFF)),
                children: [
                  for (final h in ['Date', 'Share', 'Amount'])
                    pw.Padding(
                      padding: const pw.EdgeInsets.all(4),
                      child: pw.Text(h, style: pw.TextStyle(fontSize: 9, fontWeight: pw.FontWeight.bold)),
                    ),
                ],
              ),
              for (final r in [
                ['16/09/2026', '12%', '(1,250.00)'],
                ['05/03/2026', '3.5%', '1,234'],
              ])
                pw.TableRow(
                  children: [
                    for (final c in r)
                      pw.Padding(
                        padding: const pw.EdgeInsets.all(4),
                        child: pw.Text(c, style: body),
                      ),
                  ],
                ),
            ],
          ),
          pw.SizedBox(height: 20),
          pw.Text('Amounts in parentheses are refunds.', style: body),
        ],
      ),
    ),
  );
  return doc.save();
}

void main() {
  group('layout → Word, without a PDF engine', () {
    test('side-by-side blocks: the table beside a paragraph floats, the paragraph stays in the flow', () {
      final address = LayoutParagraph(const Rect.fromLTWH(80, 100, 120, 30), const [StyledRun('34 rue Khartoum')], lines: 3, lineSpacing: 10);
      const details = LayoutTable(Rect.fromLTWH(330, 90, 170, 50), [
        ['Client :', 'Kachouri'],
        ['Date :', '16/09/2026'],
      ]);
      final out = sideBySide([details, address]);
      expect(out.whereType<LayoutTable>().single.floating, isTrue);
      expect(out.whereType<LayoutParagraph>().single.floating, isFalse);
      // Two paragraphs beside each other: the later one goes into a text box.
      final a = LayoutParagraph(const Rect.fromLTWH(80, 300, 100, 10), const [StyledRun('Left')]);
      final b = LayoutParagraph(const Rect.fromLTWH(350, 302, 100, 10), const [StyledRun('Right')]);
      expect(
        [
          for (final x in sideBySide([a, b])) x.floating,
        ],
        [false, true],
      );
    });

    test('coloured areas and rules become shapes behind the text; tables then draw no borders of their own', () {
      final page = layoutPage(
        595,
        842,
        [
          _t('Description', 80, 250, bold: true),
          _t('Amount', 400, 250, bold: true),
          _t('Maintenance du site', 80, 268),
          _t('315,00 €', 404, 268),
          _t('Hosting', 80, 286),
          _t('1 200,50 €', 396, 286),
          _t('Remarks: pay within 30 days.', 80, 330),
        ],
        shapes: const [(box: Rect.fromLTWH(50, 230, 490, 120), fill: 0xFFEAFAF1, stroke: null, strokeWidth: 0), (box: Rect.fromLTWH(79, 260, 420, .7), fill: 0xFF5D7079, stroke: null, strokeWidth: 0)],
      );
      final table = page.blocks.whereType<LayoutTable>().single;
      expect(table.borders, isFalse);
      expect(table.rightAligned.last, isTrue, reason: 'amounts end together');
      expect(table.styles.first.every((s) => s?.bold ?? true), isTrue, reason: 'header cells keep their weight');
      final docx = writeLayoutDocx([page]);
      expectValidPackage(docx);
      final xml = _doc(docx);
      expect('behindDoc="1"'.allMatches(xml).length, 2);
      expect(xml, contains('<a:srgbClr val="EAFAF1">'));
      expect(xml, contains('<w:jc w:val="right"/>'), reason: 'amount cells right-aligned');
      final names = {for (final f in ZipDecoder().decodeBytes(docx)) f.name};
      expect(names, containsAll(['word/styles.xml', 'word/settings.xml']));
    });

    test('a label and its value far apart keep the gap as a tab stop at the value', () {
      final page = layoutPage(595, 842, [_t('TITULAIRE : GROUP WEB', 80, 425), _t('SIGNATURE :', 335, 425)]);
      final p = page.blocks.whereType<LayoutParagraph>().single;
      expect(p.tabs.single, closeTo(335, .1));
      expect(_doc(writeLayoutDocx([page])), contains('<w:tab w:val="left" w:pos="${((335 - page.left) * 20).round()}"/>'));
    });

    test('European amounts become numbers in Excel; ambiguous forms stay text', () {
      expect(cellNumber('315,00 €'), '315.00');
      expect(cellNumber('1 200,50 €'), '1200.50');
      expect(cellNumber('1.315,00'), '1315.00');
      expect(cellNumber('1,5'), isNull);
      expect(cellNumber('19,00%'), isNull);
    });
  });

  // End to end through PDFium (the engine the app uses). Runs where the host PDFium library is built
  // (flutter test builds it into build/native_assets); skipped otherwise.
  final pdfium = File('build/native_assets/${Platform.operatingSystem}/${Platform.isWindows ? 'pdfium.dll' : (Platform.isMacOS ? 'libpdfium.dylib' : 'libpdfium.so')}');
  group('PDF → Word / Excel with PDFium', () {
    late File input, report;
    final keep = Platform.environment['PDFNOVA_OOXML_OUT']; // optional: drop the outputs for python-docx / openpyxl checks
    setUpAll(() async {
      Pdfrx.pdfiumModulePath = pdfium.absolute.path;
      await pdfrxInitialize();
      final dir = await Directory.systemTemp.createTemp('fidelity');
      input = File('${dir.path}/invoice.pdf')..writeAsBytesSync(await _invoicePdf());
      report = File('${dir.path}/report.pdf')..writeAsBytesSync(await _reportPdf());
      if (Platform.environment['KEEP_PDF'] != null) input.copySync(Platform.environment['KEEP_PDF']!);
      if (keep != null) report.copySync('$keep/report.pdf');
    });

    test('the page keeps its coloured band, its side-by-side blocks, its amounts table and a transparent signature', () async {
      final layout = await readPdfLayout(input);
      final page = layout.pages.single;
      expect(page.shapes.map((s) => s.fill), contains(0xFFEAFAF1));
      final tables = page.blocks.whereType<LayoutTable>().toList();
      expect(tables.any((t) => t.rows.any((r) => r.contains('315,00')) && t.rightAligned.last), isTrue);
      // Address lines level with the details: one borderless grid keeps them side by side, row for row.
      expect(tables.first.rows.first, containsAll(['12 Harbour Road', 'Invoice no.:', '553']));
      expect(page.blocks.whereType<LayoutParagraph>().single.floating, isFalse, reason: 'bank lines stay in the flow');
      final sig = page.blocks.whereType<LayoutImage>().single;
      expect(sig.floating, isTrue, reason: 'the signature beside the bank lines keeps its place');
      final decoded = img.decodePng(sig.png)!;
      expect(decoded.numChannels, 4, reason: 'transparency kept (no black box)');
      expect(decoded.getPixel(0, 0).a, 0);
      final docx = await pdfToDocx(input);
      expectValidPackage(docx);
      expect(_doc(docx), contains('wps:wsp'));
    }, skip: pdfium.existsSync() ? false : 'host PDFium not built');

    test('a report keeps its two text columns, its lists, its real fonts, its shaded table with dates in Word, Excel and PowerPoint', () async {
      final layout = await readPdfLayout(report);
      expect(layout.pages, hasLength(2));
      final p1 = layout.pages.first;
      expect(p1.columns, hasLength(2), reason: 'two columns of prose');
      final paras = p1.blocks.whereType<LayoutParagraph>().toList();
      expect(paras.where((p) => p.column == 0).map((p) => p.runs.first.text.split(' ').first), contains('The'));
      expect(paras.where((p) => p.column == 1).map((p) => p.runs.first.text.split(' ').first), contains('Costs'));
      expect(paras.where((p) => p.listKind == ListKind.bullet).map((p) => p.runs.map((r) => r.text).join()), ['Hire two engineers', 'Open the Sfax office']);
      expect(paras.where((p) => p.listKind == ListKind.decimal).map((p) => p.listStart), [1, 2]);
      expect(paras.first.runs.first.font, 'Arial', reason: 'Helvetica (the PDF standard font) is Arial in Office');
      expect(paras.first.runs.first.bold, isTrue);
      final p2 = layout.pages.last;
      final table = p2.blocks.whereType<LayoutTable>().single;
      expect(table.rows.first, ['Date', 'Share', 'Amount']);
      expect(table.styles.first.every((s) => s!.bold), isTrue);
      final decor = cellDecor(table, p2.shapes).cells;
      expect(decor.first.map((c) => c.fill), everyElement(0xFFDDEEFF), reason: 'the shaded header row');
      expect(decor.last.map((c) => c.bottom), everyElement(isNotNull), reason: 'the grid lines are the cells\' borders');
      // Word.
      final docx = await pdfToDocx(report);
      expectValidPackage(docx);
      final xml = _doc(docx);
      expect(xml, contains('<w:cols w:num="2"'));
      expect('<w:numPr>'.allMatches(xml).length, 4);
      expect(xml, contains('<w:shd w:val="clear" w:color="auto" w:fill="DDEEFF"/>'));
      expect(xml, contains('<w:tcBorders>'));
      final numbering = utf8.decode(ZipDecoder().decodeBytes(docx).findFile('word/numbering.xml')!.content);
      expect(numbering, allOf(contains('w:val="bullet"'), contains('w:val="decimal"')));
      // Excel.
      final xlsx = writeLayoutXlsx(layout.pages);
      expectValidPackage(xlsx);
      final sheets = readXlsx(xlsx);
      expect(sheets.map((s) => s.name), ['Page 2', 'Text']);
      expect(sheets.first.rows[1], ['46281', '0.12', '-1250.00']);
      expect(sheets.first.rows[2], ['46086', '0.0350', '1234']);
      final sheetXml = utf8.decode(ZipDecoder().decodeBytes(xlsx).findFile('xl/worksheets/sheet1.xml')!.content);
      final stylesXml = utf8.decode(ZipDecoder().decodeBytes(xlsx).findFile('xl/styles.xml')!.content);
      final xfs = RegExp(r'<xf [^>]*?/?>').allMatches(stylesXml.substring(stylesXml.indexOf('<cellXfs'))).map((m) => m.group(0)!).toList();
      expect(xfs[int.parse(RegExp(r'<c r="A2" s="(\d+)"').firstMatch(sheetXml)!.group(1)!)], contains('numFmtId="14"'));
      expect(xfs[int.parse(RegExp(r'<c r="A1" s="(\d+)"').firstMatch(sheetXml)!.group(1)!)], allOf(contains('applyFill="1"'), contains('applyBorder="1"')));
      expect(sheets.last.rows.map((r) => r.last), containsAll(['Quarterly results', 'Amounts in parentheses are refunds.']));
      // PowerPoint.
      final pptx = await pdfToPptx(report);
      expectValidPackage(pptx);
      final slide2 = utf8.decode(ZipDecoder().decodeBytes(pptx).findFile('ppt/slides/slide2.xml')!.content);
      expect(slide2, contains('<a:solidFill><a:srgbClr val="DDEEFF">'), reason: 'the header shading is an editable rectangle');
      expect(slide2, contains('<a:prstGeom prst="line">'), reason: 'the grid lines are editable lines');
      expect(
        utf8.decode(ZipDecoder().decodeBytes(pptx).findFile('ppt/presentation.xml')!.content),
        contains('<p:sldSz cx="7560000" cy="10692000"/>'),
        reason: 'A4 (595.3 × 841.9 pt) as the slide size',
      );
      final slide1 = utf8.decode(ZipDecoder().decodeBytes(pptx).findFile('ppt/slides/slide1.xml')!.content);
      final boxes = RegExp(r'<p:sp>.*?</p:sp>').allMatches(slide1).map((m) => m.group(0)!).where((b) => b.contains('txBox="1"'));
      expect(boxes.map((b) => '<a:p>'.allMatches(b).length).reduce(math.max), greaterThanOrEqualTo(3), reason: 'a column of prose is one text box with a paragraph per line');
      if (keep != null) {
        File('$keep/report.docx').writeAsBytesSync(docx);
        File('$keep/report.xlsx').writeAsBytesSync(xlsx);
        File('$keep/report.pptx').writeAsBytesSync(pptx);
      }
    }, skip: pdfium.existsSync() ? false : 'host PDFium not built');

    test('a short line above a longer one ends its paragraph; lines far apart stay apart (round 10 phone smoke)', () async {
      Future<List<String>> paras(List<int> pdf) async {
        final file = File('${(await Directory.systemTemp.createTemp('lines')).path}/lines.pdf')..writeAsBytesSync(pdf);
        return [
          for (final p in readDocx(await pdfToDocx(file)).whereType<ParaBlock>())
            if (p.text.trim().isNotEmpty) p.text.trim(),
        ];
      }

      // The phone's QA file: 14 pt Helvetica lines 22 pt apart. The title stopped 3.8 em short of the line under it
      // (under the 4 em that ends a paragraph) and all three lines became one paragraph. The last two stay one: at an
      // even pitch with the longer line first they are a wrapped paragraph at ~1.5 line spacing.
      final phone = PdfDocument();
      final g = PdfPage(phone, pageFormat: const PdfPageFormat(595, 842)).getGraphics();
      for (final (i, l) in ['PDF NOVA convert test', 'A small text paragraph for Word.', 'Second line of text.'].indexed) {
        g.drawString(PdfFont.helvetica(phone), 14, l, 60, 780 - 22.0 * i);
      }
      expect(await paras(await phone.save()), ['PDF NOVA convert test', 'A small text paragraph for Word. Second line of text.']);
      // The device tests' textPdf: 16 pt lines with 18 pt under each (pitch ~2.3× the size) stay three paragraphs.
      final spaced = pw.Document()
        ..addPage(
          pw.Page(
            pageFormat: PdfPageFormat.a4,
            margin: const pw.EdgeInsets.all(48),
            build: (_) => pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                for (final l in ['PDF NOVA QA text page', 'Second line of text.', 'Third line, the last one.'])
                  pw.Padding(padding: const pw.EdgeInsets.only(bottom: 18), child: pw.Text(l, style: const pw.TextStyle(fontSize: 16))),
              ],
            ),
          ),
        );
      expect(await paras(await spaced.save()), ['PDF NOVA QA text page', 'Second line of text.', 'Third line, the last one.']);
    }, skip: pdfium.existsSync() ? false : 'host PDFium not built');
  });
}

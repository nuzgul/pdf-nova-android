import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' show Rect;

import 'package:archive/archive.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:paperly/core/conversion/ooxml.dart';
import 'package:paperly/core/conversion/pdf_layout.dart';
import 'package:paperly/core/conversion/pdf_to_office.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:pdfrx/pdfrx.dart';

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
    late File input;
    setUpAll(() async {
      Pdfrx.pdfiumModulePath = pdfium.absolute.path;
      await pdfrxInitialize();
      final dir = await Directory.systemTemp.createTemp('fidelity');
      input = File('${dir.path}/invoice.pdf')..writeAsBytesSync(await _invoicePdf());
      if (Platform.environment['KEEP_PDF'] != null) input.copySync(Platform.environment['KEEP_PDF']!);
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
  });
}

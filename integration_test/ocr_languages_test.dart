// Searchable PDF in the six PDF NOVA languages, on a device with the real engines (ML Kit, Tesseract, PDFium).
// Each sample page is rendered as an image-only "scan"; OCR runs, the invisible text layer is written, and the
// words are then read back from the exported PDF (the text that search, selection and copy use).
// Run: flutter test integration_test/ocr_languages_test.dart -d <device>
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:pdf_nova/core/ocr/ocr_service.dart';
import 'package:pdf_nova/core/ocr/searchable_pdf.dart';
import 'package:pdf_nova/core/pdf/image_pdf.dart';
import 'package:pdf_nova/core/pdf/pdf_ops.dart';
import 'package:path_provider/path_provider.dart';
import 'package:pdf/pdf.dart' show PdfPageFormat;
import 'package:pdf/widgets.dart' as pw;
import 'package:pdfrx/pdfrx.dart';

late Directory tmp;

/// One A4 page at 200 DPI with [lines] in a 22 pt face, as an image-only PDF.
Future<String> scanOf(String name, List<String> lines, {bool rtl = false}) async {
  const w = 1654, h = 2339;
  final rec = ui.PictureRecorder();
  final canvas = Canvas(rec)..drawRect(const Rect.fromLTWH(0, 0, 1654, 2339), Paint()..color = Colors.white);
  var y = 160.0;
  for (final line in lines) {
    final tp = TextPainter(
      text: TextSpan(
        text: line,
        style: const TextStyle(fontFamily: 'Inter', fontSize: 60, color: Color(0xFF111111), height: 1.3),
      ),
      textDirection: rtl ? TextDirection.rtl : TextDirection.ltr,
      textAlign: rtl ? TextAlign.right : TextAlign.left,
    )..layout(minWidth: w - 280.0, maxWidth: w - 280.0);
    tp.paint(canvas, Offset(140, y));
    y += tp.height + 40;
  }
  final image = await rec.endRecording().toImage(w, h);
  final png = (await image.toByteData(format: ui.ImageByteFormat.png))!.buffer.asUint8List();
  image.dispose();
  final file = await File('${tmp.path}/$name.png').writeAsBytes(png);
  final pdf = await imagesToPdf([ImageInput(file.path)], const ImagePdfOptions(marginPt: 0, paper: PaperSize.fitImage, jpegQuality: 90));
  return (await File('${tmp.path}/$name.pdf').writeAsBytes(pdf)).path;
}

typedef Sample = ({OcrLanguage lang, List<String> lines, List<String> words, bool rtl});

const samples = <Sample>[
  (
    lang: OcrLanguage.en,
    lines: ['Invoice number 4821', 'The payment is due within thirty days of delivery.', 'Please contact our accounting department.'],
    words: ['Invoice', 'payment', 'delivery', 'accounting', 'department'],
    rtl: false,
  ),
  (
    lang: OcrLanguage.fr,
    lines: ['Facture numéro 4821', 'Le paiement est dû sous trente jours après la livraison.', 'Veuillez contacter notre service comptabilité.'],
    words: ['Facture', 'numéro', 'paiement', 'livraison', 'comptabilité'],
    rtl: false,
  ),
  (
    lang: OcrLanguage.es,
    lines: ['Factura número 4821', 'El pago vence a los treinta días de la entrega.', 'Póngase en contacto con contabilidad.'],
    words: ['Factura', 'número', 'entrega', 'treinta', 'contabilidad'],
    rtl: false,
  ),
  (
    lang: OcrLanguage.de,
    lines: ['Rechnungsnummer 4821', 'Die Zahlung ist innerhalb von dreißig Tagen fällig.', 'Bitte wenden Sie sich an unsere Buchhaltung.'],
    words: ['Rechnungsnummer', 'Zahlung', 'dreißig', 'fällig', 'Buchhaltung'],
    rtl: false,
  ),
  (
    lang: OcrLanguage.it,
    lines: ['Fattura numero 4821', 'Il pagamento è dovuto entro trenta giorni dalla consegna.', 'Contattare il nostro ufficio contabilità.'],
    words: ['Fattura', 'pagamento', 'consegna', 'giorni', 'contabilità'],
    rtl: false,
  ),
  (lang: OcrLanguage.ar, lines: ['فاتورة رقم 4821', 'يجب الدفع خلال ثلاثين يوما من التسليم', 'يرجى الاتصال بقسم المحاسبة'], words: ['فاتورة', 'الدفع', 'ثلاثين', 'التسليم', 'المحاسبة'], rtl: true),
];

/// OCR → text layer → verification → the words read back from the exported file, with selectable boxes.
Future<void> expectSearchable(String pdf, OcrLanguage lang, List<String> words, String tag) async {
  final r = await ocrPdf(pdf, service: OcrService(), language: lang, workDir: tmp);
  expect(r.pages, hasLength(1), reason: '$tag: the image-only page was recognised');
  final ocr = r.pages.single.ocr;
  // ignore: avoid_print
  print('[$tag] ${ocr.engine}/${ocr.language}: ${ocr.text.replaceAll('\n', ' | ')}  conf=${ocr.lines.map((l) => l.confidence?.toStringAsFixed(2)).join(',')}');
  final out = await applyTextLayer(pdf, r.pages);
  await verifySearchable(out, r.pages);
  final doc = await PdfDocument.openData(out);
  try {
    final text = await doc.pages.first.loadText();
    for (final w in words) {
      // Case-insensitive, like the viewer's search (and every PDF reader's default).
      final at = text!.fullText.toLowerCase().indexOf(w.toLowerCase());
      expect(at, greaterThanOrEqualTo(0), reason: '$tag: "$w" is searchable in the exported PDF (text: ${text.fullText})');
      final boxes = text.charRects.sublist(at, at + w.length);
      expect(boxes.every((b) => b.width > 0 && b.height > 0), isTrue, reason: '$tag: "$w" can be selected');
    }
  } finally {
    await doc.dispose();
  }
}

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    await pdfrxFlutterInitialize();
    tmp = await Directory('${(await getTemporaryDirectory()).path}/ocr_languages').create(recursive: true);
  });

  for (final s in samples) {
    testWidgets('searchable PDF: ${s.lang.name} (selected, then Automatic)', (t) async {
      final pdf = await t.runAsync(() => scanOf(s.lang.name, s.lines, rtl: s.rtl));
      await t.runAsync(() => expectSearchable(pdf!, s.lang, s.words, s.lang.name));
      await t.runAsync(() => expectSearchable(pdf!, OcrLanguage.auto, s.words, '${s.lang.name}/auto'));
    });
  }

  testWidgets('bilingual Arabic + French page in Automatic keeps both scripts', (t) async {
    final pdf = await t.runAsync(() => scanOf('bilingual', ['Facture numéro 4821', 'فاتورة رقم 4821', 'Montant total à payer', 'المبلغ الإجمالي']));
    await t.runAsync(() => expectSearchable(pdf!, OcrLanguage.auto, ['Facture', 'Montant', 'فاتورة', 'الإجمالي'], 'bilingual/auto'));
  });

  testWidgets('a scan with a small existing text line is still recognised, without duplicating that line', (t) async {
    await t.runAsync(() async {
      final scan = await scanOf('stamped_src', samples.first.lines);
      final src = await PdfDocument.openFile(scan);
      final r = await renderPageBgra(src.pages.first, 150);
      final jpg = await encodeBgra(r.bgra, r.width, r.height, quality: 90);
      await src.dispose();
      final doc = pw.Document()
        ..addPage(
          pw.Page(
            pageFormat: const PdfPageFormat(595.3, 841.9),
            margin: pw.EdgeInsets.zero,
            build: (_) => pw.Stack(
              children: [
                pw.Positioned.fill(child: pw.Image(pw.MemoryImage(jpg), fit: pw.BoxFit.fill)),
                pw.Positioned(left: 20, bottom: 10, child: pw.Text('Scanned with PhoneScan', style: const pw.TextStyle(fontSize: 8))),
              ],
            ),
          ),
        );
      final path = (await File('${tmp.path}/stamped.pdf').writeAsBytes(await doc.save())).path;
      final res = await ocrPdf(path, service: OcrService(), language: OcrLanguage.en, workDir: tmp);
      expect(res.skipped, 0, reason: 'a 21-character stamp does not make a scan "already searchable"');
      expect(res.pages.single.ocr.text, contains('Invoice'));
      expect(res.pages.single.ocr.text, isNot(contains('PhoneScan')), reason: 'words already in the text layer are not added twice');
      final out = await applyTextLayer(path, res.pages);
      await verifySearchable(out, res.pages);
      final d = await PdfDocument.openData(out);
      final text = await pageText(d.pages.first);
      await d.dispose();
      expect(text, contains('accounting'));
      expect('PhoneScan'.allMatches(text).length, 1);
    });
  });
}

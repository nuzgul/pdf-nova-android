// A realistic 150-page PDF for the large-document tests (round 6 item 14), shared by the device test
// (integration_test/large_pdf_test.dart) and the host tests (test/widget/large_pdf_viewer_test.dart).
// Mix: text pages (chapter heading every 10 pages, justified paragraphs, an amounts table, a footer), a photo on
// every 6th page, and "scanned" pages (a noisy grey photo of printed lines, no text layer) on every 9th page.
// Every text page carries the word MARKER<n>; page 140 alone carries [needle].
import 'dart:isolate';
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:image/image.dart' as img;
import 'package:pdf/pdf.dart' show PdfColors, PdfPageFormat;
import 'package:pdf/widgets.dart' as pw;

const largePdfPages = 150;
const needle = 'Zanzibarite';
const needlePage = 140;

bool isScanPage(int n) => n % 9 == 0;
bool hasPhoto(int n) => n % 6 == 0 && !isScanPage(n);

Uint8List _photo(int seed) {
  final r = math.Random(seed);
  const w = 900, h = 600;
  final im = img.Image(width: w, height: h);
  final sun = (x: 300 + r.nextInt(400), y: 80 + r.nextInt(120));
  for (var y = 0; y < h; y++) {
    for (var x = 0; x < w; x++) {
      im.setPixelRgb(x, y, 40 + 150 * x ~/ w, 90 + 120 * y ~/ h, 220 - 100 * y ~/ h);
    }
  }
  img.fillCircle(im, x: sun.x, y: sun.y, radius: 60, color: img.ColorRgb8(230, 40, 30));
  for (var x = 0; x < w; x++) {
    final top = (h * .65 + math.sin(x / w * math.pi * 2 + seed) * h * .08).round();
    for (var y = top; y < h; y++) {
      im.setPixelRgb(x, y, 20, 110 + (x * 7 % 40), 40);
    }
  }
  return img.encodeJpg(im, quality: 85);
}

/// A phone "scan" of a printed page: off-white paper with noise and a shadow gradient, dark text lines.
Uint8List _scan(int n) {
  final r = math.Random(n);
  const w = 1240, h = 1754; // A4 at 150 dpi
  final im = img.Image(width: w, height: h, numChannels: 1);
  for (var y = 0; y < h; y++) {
    for (var x = 0; x < w; x++) {
      final v = 238 - (x * 30 ~/ w) - r.nextInt(14);
      im.setPixelRgb(x, y, v, v, v);
    }
  }
  img.drawString(im, 'SCANNED PAGE $n', font: img.arial48, x: 120, y: 120, color: img.ColorRgb8(30, 30, 30));
  for (var line = 0; line < 38; line++) {
    final words = [
      for (var i = 0; i < 7; i++) const ['invoice', 'payment', 'delivery', 'contract', 'within', 'notice', 'total', 'client'][r.nextInt(8)],
    ];
    img.drawString(im, words.join(' '), font: img.arial24, x: 120, y: 240 + line * 36, color: img.ColorRgb8(40, 40, 40));
  }
  return img.encodeJpg(im, quality: 60);
}

/// Builds the document (off the calling isolate: ~20 scans and photos are encoded).
Future<Uint8List> buildLargePdf({int pages = largePdfPages}) => Isolate.run(() => _build(pages));

Future<Uint8List> _build(int pages) async {
  final doc = pw.Document(title: 'Large handbook', author: 'PDF NOVA tests');
  final rnd = math.Random(7);
  const vocab = [
    'revenue',
    'grew',
    'twelve',
    'percent',
    'northern',
    'region',
    'operating',
    'costs',
    'stayed',
    'flat',
    'the',
    'invoice',
    'backlog',
    'was',
    'reduced',
    'board',
    'approved',
    'budget',
    'period',
  ];
  String sentence() => '${[for (var i = 0; i < 16; i++) vocab[rnd.nextInt(vocab.length)]].join(' ')}.';
  final photos = <int, pw.MemoryImage>{};
  for (var n = 1; n <= pages; n++) {
    if (isScanPage(n)) {
      final scan = pw.MemoryImage(_scan(n));
      doc.addPage(
        pw.Page(
          pageFormat: PdfPageFormat.a4,
          margin: pw.EdgeInsets.zero,
          build: (_) => pw.Image(scan, fit: pw.BoxFit.fill),
        ),
      );
      continue;
    }
    final photo = hasPhoto(n) ? photos.putIfAbsent(n % 4, () => pw.MemoryImage(_photo(n % 4))) : null;
    doc.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(48),
        build: (_) => pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            if (n % 10 == 1)
              pw.Text(
                'Chapter ${n ~/ 10 + 1}: Operations review',
                style: pw.TextStyle(font: pw.Font.helveticaBold(), fontSize: 24, color: PdfColors.red900),
              )
            else
              pw.Text('Section $n', style: pw.TextStyle(font: pw.Font.helveticaBold(), fontSize: 15)),
            pw.SizedBox(height: 10),
            pw.Text(
              'MARKER$n ${sentence()} ${sentence()}${n == needlePage ? ' The $needle clause applies.' : ''}',
              style: pw.TextStyle(font: pw.Font.times(), fontSize: 11, lineSpacing: 2),
              textAlign: pw.TextAlign.justify,
            ),
            pw.SizedBox(height: 8),
            for (var p = 0; p < (photo == null ? 5 : 2); p++)
              pw.Padding(
                padding: const pw.EdgeInsets.only(bottom: 6),
                child: pw.Text(
                  '${sentence()} ${sentence()} ${sentence()}',
                  style: pw.TextStyle(font: pw.Font.times(), fontSize: 11),
                  textAlign: pw.TextAlign.justify,
                ),
              ),
            if (photo != null) pw.Image(photo, width: 300, height: 200),
            pw.SizedBox(height: 10),
            pw.TableHelper.fromTextArray(
              headerStyle: pw.TextStyle(font: pw.Font.helveticaBold(), fontSize: 9),
              cellStyle: pw.TextStyle(font: pw.Font.helvetica(), fontSize: 9),
              data: [
                ['Item', 'Qty', 'Amount'],
                ['Paper', '${n % 12 + 1}', (n * 4.5).toStringAsFixed(2)],
                ['Toner', '2', '78.00'],
              ],
            ),
            pw.Spacer(),
            pw.Center(
              child: pw.Text('Page $n of $pages', style: pw.TextStyle(font: pw.Font.helvetica(), fontSize: 9)),
            ),
          ],
        ),
      ),
    );
  }
  return doc.save();
}

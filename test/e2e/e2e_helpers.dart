// Shared by the end-to-end tool tests (test/e2e): realistic input files, the engines initialised on the host
// (PDFium = build/native_assets/windows/pdfium.dll, Syncfusion, package:pdf) and INDEPENDENT readers for the outputs:
// PDFium (pdfrx) for text / pages / links / pixels, Syncfusion for text, annotations, form fields and security,
// zlib for the raw content streams. Every tool test follows: real input -> engine call with the screen's options ->
// bytes written to disk -> reopened from disk by another reader -> content verified.
import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' show Rect, Size;

import 'package:flutter_test/flutter_test.dart' show TestWidgetsFlutterBinding;
import 'package:image/image.dart' as img;
import 'package:pdf/pdf.dart' show PdfColors, PdfPageFormat;
import 'package:pdf/widgets.dart' as pw;
import 'package:pdf_nova/core/pdf/pdf_fonts.dart' show PdfFontPack;
import 'package:pdf_nova/core/pdf/pdf_ops.dart';
import 'package:pdf_nova/core/pdf/pdfium_edit.dart' show pdfiumRead;
import 'package:pdf_nova/core/pdf/sf_ops.dart' show Fonts;
import 'package:pdfrx/pdfrx.dart';
import 'package:syncfusion_flutter_pdf/pdf.dart' as sf;

late Directory e2eDir;

/// Host PDFium + the bundled font pack; a fresh temp folder per test file.
Future<void> initEngines(String name) async {
  TestWidgetsFlutterBinding.ensureInitialized(); // rootBundle: the app's fonts are loaded as on the device
  Pdfrx.pdfiumModulePath = File('build/native_assets/windows/pdfium.dll').absolute.path;
  await pdfrxInitialize();
  await PdfFontPack.ready();
  e2eDir = await Directory.systemTemp.createTemp('pdfnova_e2e_$name');
}

Future<void> disposeEngines() async {
  try {
    await e2eDir.delete(recursive: true);
  } on FileSystemException {
    // a reader still holds a file on Windows; the OS temp cleaner takes it
  }
}

Fonts fontsFromFiles() => Fonts(
  File('assets/fonts/Inter-Regular.ttf').readAsBytesSync(),
  File('assets/fonts/NotoNaskhArabic-Regular.ttf').readAsBytesSync(),
  File('assets/fonts/NotoSansArabic-ExtraCondensed.ttf').readAsBytesSync(),
);

/// Writes [bytes] (an engine output) to disk, so the check reopens a real file like the app does after saving.
String save(String name, List<int> bytes) {
  final f = File('${e2eDir.path}/$name')..writeAsBytesSync(bytes, flush: true);
  return f.path;
}

/// A photo-like JPEG: gradient sky, a red sun, a dark green hill (enough detail to survive compression tests).
Uint8List photoJpeg({int w = 1200, int h = 800, int quality = 92}) {
  final im = img.Image(width: w, height: h);
  for (var y = 0; y < h; y++) {
    for (var x = 0; x < w; x++) {
      im.setPixelRgb(x, y, 40 + 150 * x ~/ w, 90 + 120 * y ~/ h, 220 - 100 * y ~/ h);
    }
  }
  img.fillCircle(im, x: w * 3 ~/ 4, y: h ~/ 4, radius: h ~/ 7, color: img.ColorRgb8(230, 40, 30));
  for (var x = 0; x < w; x++) {
    final top = (h * .65 + math.sin(x / w * math.pi * 2) * h * .08).round();
    for (var y = top; y < h; y++) {
      im.setPixelRgb(x, y, 20, 110 + (x * 7 % 40), 40);
    }
  }
  return img.encodeJpg(im, quality: quality);
}

Uint8List pngBytes(int w, int h, int argb, {bool transparentHalf = false}) {
  final im = img.Image(width: w, height: h, numChannels: 4);
  for (var y = 0; y < h; y++) {
    for (var x = 0; x < w; x++) {
      final clear = transparentHalf && x >= w ~/ 2;
      im.setPixelRgba(x, y, argb >> 16 & 0xFF, argb >> 8 & 0xFF, argb & 0xFF, clear ? 0 : 255);
    }
  }
  return img.encodePng(im);
}

/// A realistic multi-page business report (A4): bold heading, two serif paragraphs, an amounts table, a photo,
/// a web link on page 1 and "Page N" footers. Every page carries the unique word `MARKER<n>`.
Future<Uint8List> reportPdf({int pages = 3, bool compress = true, PdfPageFormat format = PdfPageFormat.a4, String title = 'Quarterly Report'}) async {
  final photo = pw.MemoryImage(photoJpeg());
  final doc = pw.Document(compress: compress, title: title, author: 'Jane Analyst', subject: 'Q3 figures', keywords: 'report, finance', creator: 'E2E fixture', producer: 'pdf_nova tests');
  for (var n = 1; n <= pages; n++) {
    doc.addPage(
      pw.Page(
        pageFormat: format,
        margin: const pw.EdgeInsets.all(56),
        build: (_) => pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            pw.Text(
              'Section $n: $title',
              style: pw.TextStyle(font: pw.Font.helveticaBold(), fontSize: 20, color: PdfColors.blue900),
            ),
            pw.SizedBox(height: 10),
            pw.Text(
              'MARKER$n Revenue grew twelve percent compared with the previous quarter, driven by strong demand in the '
              'northern region. Operating costs stayed flat while the invoice backlog was reduced.',
              style: pw.TextStyle(font: pw.Font.times(), fontSize: 11, lineSpacing: 2),
            ),
            pw.SizedBox(height: 8),
            pw.Text('The board approved the budget for the next period. Contact finance@example.com for details.', style: pw.TextStyle(font: pw.Font.times(), fontSize: 11)),
            pw.SizedBox(height: 12),
            pw.TableHelper.fromTextArray(
              headerStyle: pw.TextStyle(font: pw.Font.helveticaBold(), fontSize: 10),
              cellStyle: pw.TextStyle(font: pw.Font.helvetica(), fontSize: 10),
              data: [
                ['Item', 'Qty', 'Amount'],
                ['Paper', '10', '45.00'],
                ['Toner', '2', '78.00'],
                ['Total', '', '123.00'],
              ],
            ),
            pw.SizedBox(height: 12),
            pw.Image(photo, width: 240, height: 160),
            if (n == 1) ...[
              pw.SizedBox(height: 8),
              pw.UrlLink(
                destination: 'https://example.com/pdfnova',
                child: pw.Text(
                  'Visit example.com',
                  style: const pw.TextStyle(color: PdfColors.blue, decoration: pw.TextDecoration.underline),
                ),
              ),
            ],
            pw.Spacer(),
            pw.Center(
              child: pw.Text('Page $n', style: pw.TextStyle(font: pw.Font.helvetica(), fontSize: 9)),
            ),
          ],
        ),
      ),
    );
  }
  return doc.save();
}

/// [jpeg] embedded as-is (DCTDecode, every byte kept, like a camera photo in a scanner app's PDF) on an A4 page;
/// a PNG is embedded with its transparency as a soft mask.
Future<Uint8List> pdfWithJpeg(Uint8List jpeg) {
  final doc = pw.Document()..addPage(pw.Page(build: (_) => pw.Center(child: pw.Image(pw.MemoryImage(jpeg), width: 400))));
  return doc.save();
}

/// An AcroForm made in Syncfusion: name (text), agree (checkbox), plan (radio), country (combo), topics (list).
Uint8List formPdf() {
  final d = sf.PdfDocument();
  final page = d.pages.add();
  page.graphics.drawString('Registration form', sf.PdfStandardFont(sf.PdfFontFamily.helvetica, 16), bounds: const Rect.fromLTWH(0, 0, 300, 24));
  final f = d.form.fields;
  f.add(sf.PdfTextBoxField(page, 'full_name', const Rect.fromLTWH(0, 40, 250, 22)));
  f.add(sf.PdfCheckBoxField(page, 'agree', const Rect.fromLTWH(0, 80, 16, 16)));
  final radio = sf.PdfRadioButtonListField(
    page,
    'plan',
    items: [sf.PdfRadioButtonListItem('basic', const Rect.fromLTWH(0, 120, 14, 14)), sf.PdfRadioButtonListItem('pro', const Rect.fromLTWH(60, 120, 14, 14))],
  );
  f.add(radio);
  f.add(
    sf.PdfComboBoxField(
      page,
      'country',
      const Rect.fromLTWH(0, 160, 150, 22),
      items: [sf.PdfListFieldItem('France', 'fr'), sf.PdfListFieldItem('Tunisia', 'tn'), sf.PdfListFieldItem('Germany', 'de')],
    ),
  );
  f.add(
    sf.PdfListBoxField(
      page,
      'topics',
      const Rect.fromLTWH(0, 200, 150, 60),
      items: [sf.PdfListFieldItem('Tax', 'tax'), sf.PdfListFieldItem('Legal', 'legal'), sf.PdfListFieldItem('HR', 'hr')],
      multiSelect: true,
    ),
  );
  final out = Uint8List.fromList(d.saveSync());
  d.dispose();
  return out;
}

/// [pdf] with a yellow highlight over the first heading and a sticky note on page 1 (Syncfusion annotations).
Uint8List withAnnotations(Uint8List pdf) {
  final d = sf.PdfDocument(inputBytes: pdf);
  final page = d.pages[0];
  page.annotations.add(
    sf.PdfTextMarkupAnnotation(const Rect.fromLTWH(56, 56, 260, 22), 'check this heading', sf.PdfColor(255, 230, 0), textMarkupAnnotationType: sf.PdfTextMarkupAnnotationType.highlight),
  );
  page.annotations.add(sf.PdfPopupAnnotation(const Rect.fromLTWH(400, 60, 20, 20), 'Reviewer note: totals verified', open: false));
  final out = Uint8List.fromList(d.saveSync());
  d.dispose();
  return out;
}

/// Per-page text through PDFium.
Future<List<String>> texts(List<int> pdf, {String? password}) async {
  final d = await PdfDocument.openData(Uint8List.fromList(pdf), passwordProvider: passwordOnce(password), firstAttemptByEmptyPassword: password == null);
  try {
    return [for (final p in d.pages) await pageText(p)];
  } finally {
    await d.dispose();
  }
}

/// Per-page text through Syncfusion's extractor (a second, independent reader), whitespace runs collapsed.
List<String> sfTexts(List<int> pdf, {String? password}) {
  final d = sf.PdfDocument(inputBytes: pdf, password: password);
  try {
    final x = sf.PdfTextExtractor(d);
    return [for (var i = 0; i < d.pages.count; i++) x.extractText(startPageIndex: i, endPageIndex: i).replaceAll(RegExp(r'\s+'), ' ')];
  } finally {
    d.dispose();
  }
}

/// Displayed page sizes (points) and /Rotate (quarter turns) through PDFium.
Future<List<({double w, double h, int rot})>> pageInfo(List<int> pdf, {String? password}) async {
  final d = await PdfDocument.openData(Uint8List.fromList(pdf), passwordProvider: passwordOnce(password), firstAttemptByEmptyPassword: password == null);
  try {
    return [for (final p in d.pages) (w: p.width, h: p.height, rot: p.rotation.index)];
  } finally {
    await d.dispose();
  }
}

/// Rendered page [page] at [dpi] (BGRA), white background, annotations and forms included.
Future<({Uint8List bgra, int width, int height})> render(List<int> pdf, {int page = 0, double dpi = 72, String? password}) async {
  final d = await PdfDocument.openData(Uint8List.fromList(pdf), passwordProvider: passwordOnce(password), firstAttemptByEmptyPassword: password == null);
  try {
    return await renderPageBgra(d.pages[page], dpi);
  } finally {
    await d.dispose();
  }
}

/// Share of pixels inside [r] (view points, top-left origin) darker than [dark] (ink; 245 = anything not white) or
/// matching [color] within [tol].
Future<double> inkShare(List<int> pdf, Rect r, {int page = 0, double dpi = 72, int? color, int tol = 60, int dark = 110, String? password}) async {
  final im = await render(pdf, page: page, dpi: dpi, password: password);
  final k = dpi / 72;
  var hit = 0, all = 0;
  for (var y = math.max(0, (r.top * k).floor()); y < math.min(im.height, (r.bottom * k).ceil()); y++) {
    for (var x = math.max(0, (r.left * k).floor()); x < math.min(im.width, (r.right * k).ceil()); x++) {
      final o = (y * im.width + x) * 4;
      final b = im.bgra[o], g = im.bgra[o + 1], rr = im.bgra[o + 2];
      all++;
      if (color == null) {
        if (rr + g + b < 3 * dark) hit++;
      } else if ((rr - (color >> 16 & 0xFF)).abs() + (g - (color >> 8 & 0xFF)).abs() + (b - (color & 0xFF)).abs() <= tol) {
        hit++;
      }
    }
  }
  return all == 0 ? 0 : hit / all;
}

/// Where [word] is drawn on [page] (view points), through PDFium's character boxes; null when absent.
Future<Rect?> wordRect(List<int> pdf, String word, {int page = 0, String? password}) async {
  final d = await PdfDocument.openData(Uint8List.fromList(pdf), passwordProvider: passwordOnce(password), firstAttemptByEmptyPassword: password == null);
  try {
    final p = d.pages[page];
    final t = await p.loadStructuredText();
    final i = t.fullText.indexOf(word);
    if (i < 0) return null;
    var r = t.charRects[i].toRect(page: p, scaledPageSize: Size(p.width, p.height));
    for (var k = i + 1; k < i + word.length; k++) {
      r = r.expandToInclude(t.charRects[k].toRect(page: p, scaledPageSize: Size(p.width, p.height)));
    }
    return r;
  } finally {
    await d.dispose();
  }
}

/// Links per page through PDFium: url or destination page (1-based), with the first rect in view points.
Future<List<List<({String? url, int? page, Rect rect})>>> links(List<int> pdf) async {
  final d = await PdfDocument.openData(Uint8List.fromList(pdf));
  try {
    return [
      for (final p in d.pages)
        [
          for (final l in await p.loadLinks(enableAutoLinkDetection: false))
            (url: l.url?.toString(), page: l.dest?.pageNumber, rect: l.rects.first.toRect(page: p, scaledPageSize: Size(p.width, p.height))),
        ],
    ];
  } finally {
    await d.dispose();
  }
}

/// Annotations per page through Syncfusion: runtime type name, bounds (top-left origin) and text when it has one.
List<List<({String type, Rect bounds, String text})>> annotations(List<int> pdf, {String? password}) {
  final d = sf.PdfDocument(inputBytes: pdf, password: password);
  try {
    return [
      for (var i = 0; i < d.pages.count; i++)
        [
          for (var j = 0; j < d.pages[i].annotations.count; j++)
            () {
              final a = d.pages[i].annotations[j];
              var t = '';
              try {
                t = a.text;
              } catch (_) {}
              return (type: a.runtimeType.toString(), bounds: a.bounds, text: t);
            }(),
        ],
    ];
  } finally {
    d.dispose();
  }
}

/// Every stream of the file, inflated when it is Flate-compressed (latin1), for raw content-stream checks.
String allStreams(List<int> pdf) {
  final s = latin1.decode(pdf, allowInvalid: true);
  final out = StringBuffer();
  final re = RegExp(r'stream\r?\n');
  var from = 0;
  while (true) {
    final m = re.firstMatch(s.substring(from));
    if (m == null) break;
    final start = from + m.end;
    final end = s.indexOf('endstream', start);
    if (end < 0) break;
    final raw = pdf.sublist(start, end);
    try {
      out.write(latin1.decode(zlib.decode(raw), allowInvalid: true));
    } catch (_) {
      out.write(latin1.decode(raw, allowInvalid: true));
    }
    out.write('\n');
    from = end + 9;
  }
  return out.toString();
}

/// Picture objects on each page through PDFium (nested form XObjects included).
Future<List<int>> imageCounts(String path, {String? password}) =>
    pdfiumRead(path, password: password, (e) => [for (var i = 0; i < e.pageCount; i++) e.withPage(i, (p) => p.imageBounds(minSide: 1).length)]);

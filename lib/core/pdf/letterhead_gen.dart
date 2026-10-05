import 'dart:isolate';
import 'dart:typed_data';

import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import 'sf_ops.dart' show Fonts;

/// Built-in letterheads (Stitch "Letterhead preset"): drawn as a one-page PDF the size of the document's pages,
/// then placed behind each page like a letterhead the user supplies.
enum LetterheadStyle { header, frame }

Future<Uint8List> generateLetterhead(LetterheadStyle style, Fonts fonts, {required double width, required double height, String title = '', String subtitle = '', int color = 0xFF3525CD}) {
  return Isolate.run(() {
    final latin = pw.Font.ttf(fonts.latin.buffer.asByteData());
    final arabic = pw.Font.ttf(fonts.arabic.buffer.asByteData());
    final ink = PdfColor.fromInt(color);
    final doc = pw.Document(compress: true);
    final rtl = RegExp('[؀-ۿ]').hasMatch('$title$subtitle');
    doc.addPage(
      pw.Page(
        pageFormat: PdfPageFormat(width, height),
        margin: pw.EdgeInsets.zero,
        theme: pw.ThemeData.withFont(base: latin, fontFallback: [arabic]),
        build: (_) => switch (style) {
          LetterheadStyle.header => pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.stretch,
            children: [
              pw.Container(height: 6, color: ink),
              pw.Padding(
                padding: const pw.EdgeInsets.fromLTRB(42, 20, 42, 0),
                child: pw.Column(
                  crossAxisAlignment: rtl ? pw.CrossAxisAlignment.end : pw.CrossAxisAlignment.start,
                  children: [
                    if (title.isNotEmpty)
                      pw.Text(
                        title,
                        textDirection: rtl ? pw.TextDirection.rtl : pw.TextDirection.ltr,
                        style: pw.TextStyle(fontSize: 16, color: ink, letterSpacing: .6),
                      ),
                    if (subtitle.isNotEmpty)
                      pw.Padding(
                        padding: const pw.EdgeInsets.only(top: 3),
                        child: pw.Text(
                          subtitle,
                          textDirection: rtl ? pw.TextDirection.rtl : pw.TextDirection.ltr,
                          style: const pw.TextStyle(fontSize: 8.5, color: PdfColor.fromInt(0xFF6B7280)),
                        ),
                      ),
                    pw.SizedBox(height: 10),
                    pw.Container(height: .8, color: ink),
                  ],
                ),
              ),
              pw.Spacer(),
              pw.Padding(
                padding: const pw.EdgeInsets.fromLTRB(42, 0, 42, 22),
                child: pw.Container(height: .5, color: const PdfColor.fromInt(0xFFC7C4D8)),
              ),
            ],
          ),
          LetterheadStyle.frame => pw.Stack(
            children: [
              pw.Positioned.fill(
                child: pw.Padding(
                  padding: const pw.EdgeInsets.all(18),
                  child: pw.Container(
                    decoration: pw.BoxDecoration(border: pw.Border.all(color: ink, width: 1.2)),
                  ),
                ),
              ),
              pw.Positioned.fill(
                child: pw.Padding(
                  padding: const pw.EdgeInsets.all(23),
                  child: pw.Container(
                    decoration: pw.BoxDecoration(border: pw.Border.all(color: ink, width: .4)),
                  ),
                ),
              ),
              for (final (x, y) in [(15.0, 15.0), (width - 21, 15.0), (15.0, height - 21), (width - 21, height - 21)])
                pw.Positioned(
                  left: x,
                  top: y,
                  child: pw.Container(width: 6, height: 6, color: ink),
                ),
            ],
          ),
        },
      ),
    );
    return doc.save();
  });
}

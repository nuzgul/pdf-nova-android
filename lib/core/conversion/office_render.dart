import 'dart:isolate';
import 'dart:typed_data';

import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import 'ooxml.dart';

/// Fonts for rendering Office content (Inter regular/bold + Noto Naskh Arabic fallback). Plain bytes → isolate-safe.
class OfficeFonts {
  const OfficeFonts(this.regular, this.bold, this.arabic);
  final Uint8List regular, bold, arabic;
}

final _rtl = RegExp(r'[֐-ࣿיִ-﷿ﹰ-﻿]');

pw.ThemeData _theme(OfficeFonts f) {
  final arabic = pw.Font.ttf(f.arabic.buffer.asByteData());
  return pw.ThemeData.withFont(base: pw.Font.ttf(f.regular.buffer.asByteData()), bold: pw.Font.ttf(f.bold.buffer.asByteData()), fontFallback: [arabic]);
}

pw.Widget? _image(Uint8List bytes, {double? maxHeight}) {
  try {
    return pw.Container(
      alignment: pw.Alignment.center,
      constraints: maxHeight == null ? null : pw.BoxConstraints(maxHeight: maxHeight),
      child: pw.Image(pw.MemoryImage(bytes), fit: pw.BoxFit.contain),
    );
  } catch (_) {
    return null; // EMF/WMF and other formats the PDF library can't embed are skipped
  }
}

/// DOCX content → A4 PDF: headings, paragraphs (bold/italic runs), bullets, tables, images, page breaks.
Future<Uint8List> blocksToPdf(List<Block> blocks, OfficeFonts fonts) => Isolate.run(() {
  final doc = pw.Document(compress: true, theme: _theme(fonts));
  doc.addPage(
    pw.MultiPage(
      pageFormat: PdfPageFormat.a4,
      margin: const pw.EdgeInsets.all(56),
      build: (_) => [
        for (final b in blocks)
          switch (b) {
            ParaBlock() => pw.Padding(
              padding: pw.EdgeInsets.only(bottom: b.heading > 0 ? 8 : 5, top: b.heading > 0 ? 8 : 0),
              child: pw.RichText(
                textDirection: _rtl.hasMatch(b.text) ? pw.TextDirection.rtl : pw.TextDirection.ltr,
                text: pw.TextSpan(
                  style: pw.TextStyle(
                    fontSize: switch (b.heading) {
                      1 => 20,
                      2 => 16,
                      3 => 13.5,
                      _ => 11,
                    },
                    fontWeight: b.heading > 0 ? pw.FontWeight.bold : null,
                    lineSpacing: 2,
                  ),
                  children: [
                    if (b.bullet) const pw.TextSpan(text: '•  '),
                    for (final r in b.runs)
                      pw.TextSpan(
                        text: r.text,
                        style: pw.TextStyle(fontWeight: r.bold ? pw.FontWeight.bold : null, fontStyle: r.italic ? pw.FontStyle.italic : null),
                      ),
                    if (b.runs.isEmpty) const pw.TextSpan(text: ' '),
                  ],
                ),
              ),
            ),
            TableBlock() => pw.Padding(
              padding: const pw.EdgeInsets.symmetric(vertical: 6),
              child: pw.TableHelper.fromTextArray(
                data: _rectangular(b.rows),
                headerCount: 0,
                cellStyle: const pw.TextStyle(fontSize: 9.5),
                cellAlignment: pw.Alignment.topLeft,
                border: pw.TableBorder.all(color: PdfColors.grey500, width: .5),
              ),
            ),
            ImageBlock() => _image(b.bytes, maxHeight: 520) ?? pw.SizedBox(),
            PageBreakBlock() => pw.NewPage(),
          },
      ],
    ),
  );
  return doc.save();
});

List<List<String>> _rectangular(List<List<String>> rows) {
  final w = rows.fold(0, (m, r) => r.length > m ? r.length : m);
  return [
    for (final r in rows) [...r, for (var i = r.length; i < w; i++) ''],
  ];
}

/// XLSX content → PDF: one titled table per sheet, landscape when it has more than 6 columns, header row repeated.
Future<Uint8List> sheetsToPdf(List<Sheet> sheets, OfficeFonts fonts, {required String truncatedNote}) => Isolate.run(() {
  final doc = pw.Document(compress: true, theme: _theme(fonts));
  for (final s in sheets.where((s) => s.rows.isNotEmpty)) {
    final cols = s.rows.first.length;
    doc.addPage(
      pw.MultiPage(
        pageFormat: cols > 6 ? PdfPageFormat.a4.landscape : PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(32),
        header: (_) => pw.Padding(
          padding: const pw.EdgeInsets.only(bottom: 8),
          child: pw.Text(s.name, style: pw.TextStyle(fontSize: 13, fontWeight: pw.FontWeight.bold)),
        ),
        build: (_) => [
          pw.TableHelper.fromTextArray(
            data: _rectangular(s.rows),
            headerCount: 1,
            headerStyle: pw.TextStyle(fontSize: cols > 12 ? 7 : 8.5, fontWeight: pw.FontWeight.bold),
            cellStyle: pw.TextStyle(fontSize: cols > 12 ? 7 : 8.5),
            cellAlignment: pw.Alignment.centerLeft,
            border: pw.TableBorder.all(color: PdfColors.grey400, width: .4),
            headerDecoration: const pw.BoxDecoration(color: PdfColors.grey200),
          ),
          if (s.truncated)
            pw.Padding(
              padding: const pw.EdgeInsets.only(top: 8),
              child: pw.Text(truncatedNote, style: const pw.TextStyle(fontSize: 8, color: PdfColors.grey700)),
            ),
        ],
      ),
    );
  }
  if (doc.document.pdfPageList.pages.isEmpty) doc.addPage(pw.Page(build: (_) => pw.SizedBox()));
  return doc.save();
});

/// PPTX content → 16:9 PDF, one page per slide: title, text paragraphs, pictures.
Future<Uint8List> slidesToPdf(List<Slide> slides, OfficeFonts fonts) => Isolate.run(() {
  final doc = pw.Document(compress: true, theme: _theme(fonts));
  const format = PdfPageFormat(960, 540);
  for (final (i, s) in slides.indexed) {
    doc.addPage(
      pw.Page(
        pageFormat: format,
        margin: const pw.EdgeInsets.fromLTRB(48, 36, 48, 28),
        build: (_) => pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            if (s.title != null)
              pw.Text(
                s.title!,
                style: pw.TextStyle(fontSize: 28, fontWeight: pw.FontWeight.bold),
                textDirection: _rtl.hasMatch(s.title!) ? pw.TextDirection.rtl : pw.TextDirection.ltr,
              ),
            pw.SizedBox(height: 14),
            pw.Expanded(
              child: pw.Row(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  if (s.paragraphs.isNotEmpty)
                    pw.Expanded(
                      child: pw.Column(
                        crossAxisAlignment: pw.CrossAxisAlignment.start,
                        children: [
                          for (final p in s.paragraphs.take(18))
                            pw.Padding(
                              padding: const pw.EdgeInsets.only(bottom: 6),
                              child: pw.Text('•  $p', style: const pw.TextStyle(fontSize: 16), textDirection: _rtl.hasMatch(p) ? pw.TextDirection.rtl : pw.TextDirection.ltr),
                            ),
                        ],
                      ),
                    ),
                  if (s.images.isNotEmpty) ...[
                    if (s.paragraphs.isNotEmpty) pw.SizedBox(width: 16),
                    pw.Expanded(
                      child: pw.Column(children: [for (final img in s.images.take(2)) pw.Expanded(child: _image(img) ?? pw.SizedBox())]),
                    ),
                  ],
                ],
              ),
            ),
            pw.Align(
              alignment: pw.Alignment.bottomRight,
              child: pw.Text('${i + 1}', style: const pw.TextStyle(fontSize: 10, color: PdfColors.grey600)),
            ),
          ],
        ),
      ),
    );
  }
  if (slides.isEmpty) doc.addPage(pw.Page(pageFormat: format, build: (_) => pw.SizedBox()));
  return doc.save();
});

import 'dart:io';
import 'dart:convert';
import 'dart:typed_data';
import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:pdf/pdf.dart' show PdfPageFormat;
import 'package:pdf/widgets.dart' as pw;
import 'package:pdfrx/pdfrx.dart' show Pdfrx, pdfrxInitialize;
import 'package:pdf_nova/core/pdf/sf_ops.dart';
import 'package:syncfusion_flutter_pdf/pdf.dart' as sf;

Future<Uint8List> threePages() async {
  final d = pw.Document();
  for (var i = 1; i <= 3; i++) {
    d.addPage(pw.Page(pageFormat: PdfPageFormat.a4, build: (_) => pw.Text('Chapter $i text')));
  }
  return d.save();
}

/// Three pages whose outline targets named destinations in a flat /Dests name tree (ReportLab's layout).
Uint8List namedDestOutline() {
  final objs = <String>[
    '<< /Type /Catalog /Pages 2 0 R /Outlines 6 0 R /Names << /Dests << /Names [(d2) [4 0 R /XYZ 0 800 0] (d3) [5 0 R /XYZ 0 800 0]] >> >> >>',
    '<< /Type /Pages /Kids [3 0 R 4 0 R 5 0 R] /Count 3 >>',
    for (var i = 0; i < 3; i++) '<< /Type /Page /Parent 2 0 R /MediaBox [0 0 595 842] >>',
    '<< /Type /Outlines /First 7 0 R /Last 8 0 R /Count 2 >>',
    '<< /Title (Third) /Dest (d3) /Parent 6 0 R /Next 8 0 R >>',
    '<< /Title (Second) /Dest (d2) /Parent 6 0 R /Prev 7 0 R >>',
  ];
  final b = StringBuffer('%PDF-1.4\n');
  final offsets = <int>[];
  for (var i = 0; i < objs.length; i++) {
    offsets.add(b.length);
    b.write('${i + 1} 0 obj\n${objs[i]}\nendobj\n');
  }
  final xref = b.length;
  b.write('xref\n0 ${objs.length + 1}\n0000000000 65535 f \n');
  for (final o in offsets) {
    b.write('${o.toString().padLeft(10, '0')} 00000 n \n');
  }
  b.write('trailer\n<< /Size ${objs.length + 1} /Root 1 0 R >>\nstartxref\n$xref\n%%EOF\n');
  return Uint8List.fromList(latin1.encode(b.toString()));
}

void main() {
  setUpAll(() async {
    Pdfrx.pdfiumModulePath = File('build/native_assets/windows/pdfium.dll').absolute.path;
    await pdfrxInitialize();
  });

  test('table of contents: named destinations in a flat name tree resolve to their pages (device QA-003)', () async {
    final toc = await readToc(namedDestOutline());
    expect([for (final e in toc.entries) (e.title, e.page)], [('Third', 2), ('Second', 1)]);
    expect(toc.pageCount, 3);
  });
  test('table of contents: nested entries written, read back in order with their pages', () async {
    final pdf = await threePages();
    expect((await readToc(pdf)).entries, isEmpty);
    final out = await writeToc(pdf, const [TocEntry('Intro', 0, 0), TocEntry('Part A', 1, 0), TocEntry('A.1', 1, 1), TocEntry('A.2', 2, 1), TocEntry('End', 2, 0)]);
    final toc = await readToc(out);
    expect([for (final e in toc.entries) (e.title, e.page, e.level)], [('Intro', 0, 0), ('Part A', 1, 0), ('A.1', 1, 1), ('A.2', 2, 1), ('End', 2, 0)]);
    expect(toc.pageCount, 3);
    // Editing again replaces rather than appends.
    expect((await readToc(await writeToc(out, const [TocEntry('Only', 1, 0)]))).entries.single.title, 'Only');
  });

  test('create fillable forms: text, multi-line, checkbox and signature fields exist and fill', () async {
    final out = await addFormFields(await threePages(), const [
      NewField(0, Rect.fromLTWH(60, 120, 200, 24), NewFieldKind.text, 'name'),
      NewField(0, Rect.fromLTWH(60, 160, 300, 80), NewFieldKind.multiline, 'notes'),
      NewField(1, Rect.fromLTWH(60, 120, 16, 16), NewFieldKind.checkbox, 'agree'),
      NewField(2, Rect.fromLTWH(60, 600, 200, 60), NewFieldKind.signature, 'signature'),
    ]);
    final fields = await readFormFields(out); // the fill-in list (signature fields are signed, not typed into)
    expect({for (final f in fields) f.name}, {'name', 'notes', 'agree'});
    final doc = sf.PdfDocument(inputBytes: out);
    expect([for (var i = 0; i < doc.form.fields.count; i++) doc.form.fields[i]].whereType<sf.PdfSignatureField>().single.name, 'signature');
    doc.dispose();
    expect(fields.firstWhere((f) => f.name == 'notes').multiline, isTrue);
    expect(fields.firstWhere((f) => f.name == 'agree').page, 1);
    final filled = await fillFormFields(out, {fields.indexWhere((f) => f.name == 'name'): 'Ada Lovelace'});
    expect((await readFormFields(filled)).firstWhere((f) => f.name == 'name').text, 'Ada Lovelace');
  });

  test('links: a web link and a jump to page 3', () async {
    final out = await editLinks(
      await threePages(),
      add: const [
        NewLink(0, Rect.fromLTWH(50, 50, 120, 20), uri: 'https://pdfnova.app'),
        NewLink(0, Rect.fromLTWH(50, 90, 120, 20), toPage: 2),
      ],
    );
    final doc = sf.PdfDocument(inputBytes: out);
    final annots = doc.pages[0].annotations;
    expect(annots.count, 2);
    final kinds = [for (var i = 0; i < annots.count; i++) annots[i]];
    // A saved web link reads back as a PdfTextWebLink.
    expect(kinds.whereType<sf.PdfTextWebLink>().single.url, 'https://pdfnova.app');
    expect(doc.pages.indexOf(kinds.whereType<sf.PdfDocumentLinkAnnotation>().single.destination!.page), 2);
    doc.dispose();
  });

  test('links: existing links are edited (moved, new target) or removed; a highlight is added', () async {
    final first = await editLinks(
      await threePages(),
      add: const [
        NewLink(0, Rect.fromLTWH(50, 50, 120, 20), uri: 'https://old.example'),
        NewLink(0, Rect.fromLTWH(50, 90, 120, 20), toPage: 2),
      ],
    );
    final out = await editLinks(
      first,
      remove: const [(0, Rect.fromLTWH(51, 49, 120, 20)), (0, Rect.fromLTWH(50, 90, 120, 20))], // within 4 pt is the same link
      add: const [NewLink(0, Rect.fromLTWH(60, 200, 100, 20), uri: 'https://new.example')],
      highlights: const [(0, Rect.fromLTWH(40, 300, 200, 14))],
    );
    final doc = sf.PdfDocument(inputBytes: out);
    final annots = [for (var i = 0; i < doc.pages[0].annotations.count; i++) doc.pages[0].annotations[i]];
    expect(annots.whereType<sf.PdfTextWebLink>().map((a) => a.url), ['https://new.example']);
    expect(annots.whereType<sf.PdfDocumentLinkAnnotation>(), isEmpty);
    expect(annots.whereType<sf.PdfTextMarkupAnnotation>().single.textMarkupAnnotationType, sf.PdfTextMarkupAnnotationType.highlight);
    doc.dispose();
  });

  test('PDF/A archive copy: PDF/A-2b identification, the page picture, invisible searchable words', () async {
    final pic = img.Image(width: 200, height: 280)..clear(img.ColorRgb8(255, 255, 255));
    final jpeg = img.encodeJpg(pic);
    final fonts = Fonts(await _asset('assets/fonts/Inter-Regular.ttf'), await _asset('assets/fonts/NotoNaskhArabic-Regular.ttf'));
    final out = await buildPdfA(
      [
        ArchivePage(595, 842, jpeg, const [(text: 'Invoice', box: Rect.fromLTWH(60, 80, 90, 18)), (text: 'Total', box: Rect.fromLTWH(60, 120, 60, 14))]),
      ],
      fonts,
      title: 'Test',
    );
    final raw = latin1.decode(out, allowInvalid: true);
    expect(raw, contains('pdfaid:part'));
    expect(RegExp(r'pdfaid:part(?:>|=")2').hasMatch(raw), isTrue, reason: 'PDF/A-2');
    final doc = sf.PdfDocument(inputBytes: out);
    expect(doc.pages.count, 1);
    final text = sf.PdfTextExtractor(doc).extractText();
    expect(text, contains('Invoice'));
    expect(text, contains('Total'));
    doc.dispose();
  });
}

Future<Uint8List> _asset(String path) async => (await rootBundleLoad(path));

// Test runs from the project root; read the font file directly.
Future<Uint8List> rootBundleLoad(String path) async => Uint8List.fromList(await File(path).readAsBytes());

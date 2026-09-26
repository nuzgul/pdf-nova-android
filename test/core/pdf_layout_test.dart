import 'dart:convert';
import 'dart:typed_data';
import 'dart:ui';

import 'package:archive/archive.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:paperly/core/conversion/ooxml.dart';
import 'package:paperly/core/conversion/pdf_layout.dart';
import 'package:xml/xml.dart';

final _png = Uint8List.fromList(img.encodePng(img.Image(width: 8, height: 6)..clear(img.ColorRgb8(10, 120, 200))));

TextPiece t(String s, double x, double y, {double size = 11, double? w, bool bold = false, String font = 'Arial'}) =>
    TextPiece(s, Rect.fromLTWH(x, y, w ?? s.length * size * .5, size * 1.2), size: size, bold: bold, font: font);

/// Every part is well-formed XML, every relationship target exists, every XML part has a content type.
void expectValidPackage(Uint8List bytes) {
  final a = ZipDecoder().decodeBytes(bytes);
  final names = {for (final f in a) f.name};
  final types = XmlDocument.parse(utf8.decode(a.findFile('[Content_Types].xml')!.content));
  final overrides = {for (final o in types.findAllElements('Override')) o.getAttribute('PartName')!.substring(1)};
  final defaults = {for (final d in types.findAllElements('Default')) d.getAttribute('Extension')!};
  for (final n in names.where((n) => n.endsWith('.xml') || n.endsWith('.rels'))) {
    expect(() => XmlDocument.parse(utf8.decode(a.findFile(n)!.content)), returnsNormally, reason: n);
  }
  for (final part in names.where((n) => n.endsWith('.xml') && !n.contains('_rels') && n != '[Content_Types].xml')) {
    expect(overrides.contains(part) || defaults.contains('xml'), isTrue, reason: 'content type for $part');
  }
  for (final part in names.where((n) => !n.endsWith('.xml') && !n.endsWith('.rels'))) {
    expect(defaults, contains(part.split('.').last), reason: 'content type for $part');
  }
  for (final rels in names.where((n) => n.endsWith('.rels'))) {
    final dir = rels.replaceFirst(RegExp(r'_rels/[^/]*\.rels$'), '');
    for (final r in XmlDocument.parse(utf8.decode(a.findFile(rels)!.content)).findAllElements('Relationship')) {
      final target = Uri.parse(dir).resolve(r.getAttribute('Target')!).toString();
      expect(names, contains(target), reason: '$rels → $target');
    }
  }
}

String part(Uint8List zip, String name) => utf8.decode(ZipDecoder().decodeBytes(zip).findFile(name)!.content);

void main() {
  test('Office font names from PDF font names', () {
    expect(officeFont('ABCDEF+TimesNewRomanPS-BoldMT', 'serif'), 'Times New Roman');
    expect(officeFont('Helvetica-Bold', 'sans'), 'Arial');
    expect(officeFont('CourierNewPSMT', 'mono'), 'Courier New');
    expect(officeFont('XYZABC+Calibri,Bold', 'sans'), 'Calibri');
    expect(officeFont('SomeCustomFace', 'serif'), 'Times New Roman');
    expect(officeFont('F12', 'sans'), 'Arial');
  });

  test('pieces on one baseline make one line, in reading order, with spaces and tabs', () {
    final lines = groupLines([t('world', 60, 100), t('Hello', 20, 101), t('Price', 20, 130), t('12.00', 300, 130)]);
    expect(lines.map((l) => l.text), ['Hello world', 'Price\t12.00']);
    final ar = groupLines([t('مرحبا', 200, 50), t('بالعالم', 158, 50)]).single;
    expect(ar.rtl, isTrue);
    expect(ar.text, 'مرحبا بالعالم', reason: 'right-to-left lines read from the right');
  });

  test('paragraphs: centred bold title, justified body, new paragraph after a gap, hyphenation joined', () {
    final pieces = [
      t('Annual Report', 240, 60, size: 18, bold: true),
      t('The company grew in every region this year and the', 72, 110, w: 450),
      t('board expects another strong year for all the prod-', 72, 124, w: 450),
      t('ucts it sells across Europe.', 72, 138, w: 200),
      t('A second paragraph starts here.', 72, 175, w: 220),
    ];
    final page = layoutPage(595, 842, pieces);
    final paras = page.blocks.whereType<LayoutParagraph>().toList();
    expect(paras, hasLength(3));
    expect(paras[0].align, ParaAlign.center);
    expect(paras[0].runs.single.bold, isTrue);
    expect(paras[0].size, 18);
    expect(paras[1].align, ParaAlign.justify);
    expect(paras[1].runs.map((r) => r.text).join(), 'The company grew in every region this year and the board expects another strong year for all the products it sells across Europe.');
    expect(paras[1].lineSpacing, closeTo(14, .01));
    expect(paras[2].runs.single.text, 'A second paragraph starts here.');
    expect(page.left, 72);
  });

  test('aligned columns become a table, and their words leave the paragraphs', () {
    final pieces = [
      t('Order summary', 72, 60, size: 16),
      for (final (i, row) in const [
        ['Item', 'Qty', 'Price'],
        ['Paper', '10', '4.50'],
        ['Toner', '2', '39.00'],
      ].indexed) ...[t(row[0], 72, 100.0 + i * 16), t(row[1], 250, 100.0 + i * 16), t(row[2], 400, 100.0 + i * 16)],
    ];
    final page = layoutPage(595, 842, pieces);
    final table = page.blocks.whereType<LayoutTable>().single;
    expect(table.rows, [
      ['Item', 'Qty', 'Price'],
      ['Paper', '10', '4.50'],
      ['Toner', '2', '39.00'],
    ]);
    expect(page.blocks.whereType<LayoutParagraph>().map((p) => p.runs.map((r) => r.text).join()), ['Order summary']);
    expect(page.blocks.first, isA<LayoutParagraph>(), reason: 'reading order: title, then table');
  });

  test('repeated header/footer lines are found and their page numbers become fields', () {
    List<LayoutLine> pageLines(int n) => groupLines([t('ACME Ltd — Confidential', 200, 20, size: 9), t('Body text of page $n', 72, 300), t('Page $n of 3', 260, 810, size: 9)]);
    final keys = runningKeys([for (var i = 1; i <= 3; i++) (height: 842.0, lines: pageLines(i))]);
    expect(keys, {'Hacme ltd — confidential', 'Fpage # of #'});
    final footer = runningParagraph(pageLines(2).last, 2, 3, 595);
    expect([for (final r in footer.runs) r.field ?? r.text], ['Page ', 'PAGE', ' of ', 'NUMPAGES']);
    expect(footer.align, ParaAlign.center);
    final body = layoutPage(595, 842, [t('ACME Ltd — Confidential', 200, 20, size: 9), t('Body', 72, 300), t('Page 1 of 3', 260, 810, size: 9)], running: keys);
    expect(body.blocks.whereType<LayoutParagraph>().map((p) => p.runs.first.text), ['Body']);
  });

  test('Word document: valid package, fonts/sizes/alignment/spacing, table, picture, header/footer, page size', () {
    final page = layoutPage(
      595,
      842,
      [
        t('Annual Report', 240, 60, size: 18, bold: true, font: 'Georgia'),
        for (final (i, row) in const [
          ['Item', 'Qty'],
          ['Paper', '10'],
          ['Toner', '2'],
        ].indexed) ...[t(row[0], 72, 120.0 + i * 16), t(row[1], 300, 120.0 + i * 16)],
      ],
      images: [LayoutImage(const Rect.fromLTWH(200, 300, 195, 146), _png, 8, 6)],
    );
    final landscape = layoutPage(842, 595, [t('Wide page', 72, 72)]);
    final footer = runningParagraph(groupLines([t('Page 1 of 2', 260, 810, size: 9)]).single, 1, 2, 595);
    final bytes = writeLayoutDocx([page, landscape], footer: [footer], title: 'Report');
    expectValidPackage(bytes);
    final xml = part(bytes, 'word/document.xml');
    expect(xml, contains('<w:rFonts w:ascii="Georgia"'));
    expect(xml, contains('<w:b/><w:bCs/>'));
    expect(xml, contains('<w:sz w:val="36"/>'), reason: '18 pt');
    expect(xml, contains('<w:jc w:val="center"/>'));
    expect(xml, contains('<w:pgSz w:w="11900" w:h="16840"/>'), reason: 'A4 portrait first section');
    expect(xml, contains('w:orient="landscape"'), reason: 'the landscape page gets its own section');
    expect(xml, contains('<a:blip r:embed="rIdImg1"/>'));
    expect(part(bytes, 'word/footer1.xml'), contains('<w:fldSimple w:instr=" PAGE ">'));
    final blocks = readDocx(bytes);
    expect(blocks.whereType<ParaBlock>().map((b) => b.text), containsAll(['Annual Report', 'Wide page']));
    expect(blocks.whereType<TableBlock>().single.rows, [
      ['Item', 'Qty'],
      ['Paper', '10'],
      ['Toner', '2'],
    ]);
    expect(blocks.whereType<ImageBlock>().single.bytes, _png);
    expect(blocks.whereType<ParaBlock>().firstWhere((b) => b.text == 'Annual Report').runs.single.bold, isTrue);
  });

  test('PowerPoint: page picture behind editable text boxes, fonts and sizes kept', () {
    final page = layoutPage(595, 842, [t('Order summary', 72, 60, size: 18, bold: true), t('Paper 10', 72, 100)]);
    final bytes = writeLayoutPptx([(page: page, background: _png, jpeg: false)]);
    expectValidPackage(bytes);
    final slide = part(bytes, 'ppt/slides/slide1.xml');
    expect(slide, contains('<a:t>Order summary</a:t>'));
    expect(slide, contains('sz="1800" b="1"'));
    expect(slide, contains('txBox="1"'));
    expect(part(bytes, 'ppt/presentation.xml'), contains('<p:sldSz cx="7556500" cy="10693400"/>'));
    final slides = readPptx(bytes);
    expect([slides.single.title, ...slides.single.paragraphs].join(' '), allOf(contains('Order summary'), contains('Paper 10')));
    expect(slides.single.images.single, _png);
  });

  test('spreadsheet cells: amounts become numbers, codes stay text', () {
    expect(cellNumber('1,234.50'), '1234.50');
    expect(cellNumber('\$ 12.00'), '12.00');
    expect(cellNumber('12 €'), '12');
    expect(cellNumber('-5.5'), '-5.5');
    expect(cellNumber('007'), isNull);
    expect(cellNumber('1,5'), isNull);
    expect(cellNumber('INV-2026'), isNull);
  });
}

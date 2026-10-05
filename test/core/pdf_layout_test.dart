import 'dart:convert';
import 'dart:typed_data';
import 'dart:ui';

import 'package:archive/archive.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:pdf_nova/core/conversion/ooxml.dart';
import 'package:pdf_nova/core/conversion/pdf_layout.dart';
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
    expect(officeFont('SomeCustomFace', 'serif'), 'Some Custom Face', reason: 'the real family goes through: Word substitutes if absent');
    expect(officeFont('MinionPro-Regular', 'serif'), 'Minion Pro');
    expect(officeFont('ArialNarrow-Bold', 'sans'), 'Arial Narrow');
    expect(officeFont('Calibri-Light', 'sans'), 'Calibri Light');
    expect(officeFont('F12', 'sans'), 'Arial');
    expect(styleFromName('MinionPro-SemiboldIt'), (bold: true, italic: true));
    expect(styleFromName('MyriadPro-It'), (bold: false, italic: true));
    expect(styleFromName('Digit-Regular'), (bold: false, italic: false));
    expect(styleFromName('Arial-BoldItalicMT'), (bold: true, italic: true));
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

  test('PowerPoint: slide at the page size, editable shapes and pictures over the page picture, lines grouped into paragraphs', () {
    final page = layoutPage(
      595,
      842,
      [t('Order summary', 72, 60, size: 18, bold: true), t('Paper 10', 72, 100), t('Toner 2', 72, 114), t('Total 12', 72, 128)],
      images: [LayoutImage(const Rect.fromLTWH(300, 300, 100, 75), _png, 8, 6)],
      shapes: const [(box: Rect.fromLTWH(60, 50, 400, 30), fill: 0xFFEAFAF1, stroke: null, strokeWidth: 0), (box: Rect.fromLTWH(60, 95, 400, .7), fill: 0xFF333333, stroke: null, strokeWidth: 0)],
    );
    final bytes = writeLayoutPptx([PptxSlide(page, _png, jpeg: false)]);
    expectValidPackage(bytes);
    final slide = part(bytes, 'ppt/slides/slide1.xml');
    expect(slide, contains('<a:t>Order summary</a:t>'));
    expect(slide, contains('sz="1800" b="1"'));
    expect(slide, contains('txBox="1"'));
    expect(slide, contains('<a:prstGeom prst="rect"><a:avLst/></a:prstGeom><a:solidFill><a:srgbClr val="EAFAF1">'), reason: 'the band is an editable rectangle');
    expect(slide, contains('<a:prstGeom prst="line">'), reason: 'the thin rule is an editable line');
    expect('<p:pic>'.allMatches(slide).length, 2, reason: 'the page picture, then the picture as an editable one');
    expect(slide.indexOf('<p:pic>'), lessThan(slide.indexOf('<p:sp>')), reason: 'page picture at the bottom, shapes above it');
    expect('txBox="1"'.allMatches(slide).length, 2, reason: 'the title, then the three lines at one left edge and pitch as one box');
    final box = slide.substring(slide.lastIndexOf('txBox="1"'));
    expect('<a:p>'.allMatches(box).length, 3);
    expect(box, contains('<a:spcPts val="1400"/>'), reason: 'exact line pitch');
    expect(part(bytes, 'ppt/presentation.xml'), contains('<p:sldSz cx="7556500" cy="10693400"/>'));
    final slides = readPptx(bytes);
    expect([slides.single.title, ...slides.single.paragraphs].join(' '), allOf(contains('Order summary'), contains('Paper 10')));
    expect(slides.single.images, hasLength(2));
  });

  test('lists: bullets and numbers become Word numbering with a hanging indent', () {
    final page = layoutPage(595, 842, [
      t('Shopping', 72, 60, size: 14, bold: true),
      t('• Paper for the printer', 72, 100),
      t('• Toner cartridges', 72, 114),
      t('1. Order the paper', 72, 150),
      t('2. Pay the invoice', 72, 164),
      t('a) within 30 days', 90, 178),
    ]);
    final paras = page.blocks.whereType<LayoutParagraph>().toList();
    expect(paras.map((p) => p.listKind), [null, ListKind.bullet, ListKind.bullet, ListKind.decimal, ListKind.decimal, ListKind.lowerLetter]);
    expect(paras.map((p) => p.listStart), [1, 1, 1, 1, 2, 1]);
    expect(paras[1].runs.single.text, 'Paper for the printer', reason: 'the marker leaves the text: Word draws it');
    expect(paras[1].hanging, greaterThan(5));
    final bytes = writeLayoutDocx([page]);
    expectValidPackage(bytes);
    final xml = part(bytes, 'word/document.xml');
    expect('<w:numPr>'.allMatches(xml).length, 5);
    expect(xml, contains('w:hanging="'));
    final numbering = part(bytes, 'word/numbering.xml');
    expect(numbering, contains('<w:numFmt w:val="bullet"/><w:lvlText w:val="•"/>'));
    expect(numbering, contains('<w:numFmt w:val="decimal"/><w:lvlText w:val="%1."/>'));
    expect(numbering, contains('<w:numFmt w:val="lowerLetter"/><w:lvlText w:val="%1)"/>'));
    expect(numbering, contains('<w:startOverride w:val="1"/>'));
    expect(part(bytes, '[Content_Types].xml'), contains('numbering+xml'));
    expect(readDocx(bytes).whereType<ParaBlock>().where((b) => b.bullet), hasLength(5));
  });

  test('two columns of prose become Word columns; a title above them spans the page', () {
    const l = [
      'The company grew in every region',
      'this year and the board expects a',
      'strong year for all the products it',
      'sells across Europe and the Middle',
      'East, with new offices in Tunis.',
    ];
    const r = [
      'Costs stayed flat as the teams kept',
      'their headcount and moved most of',
      'the servers to a cheaper provider',
      'in the north of the country, which',
      'cut the hosting bill by a third.',
    ];
    final page = layoutPage(595, 842, [
      t('Quarterly results', 215, 60, size: 16, bold: true),
      for (final (i, s) in l.indexed) t(s, 72, 110.0 + i * 14, w: 215),
      for (final (i, s) in r.indexed) t(s, 325, 110.0 + i * 14, w: 215),
    ]);
    expect(page.columns, hasLength(2));
    expect(page.columns.first.$1, 72);
    expect(page.columns.last.$1, 325);
    final paras = page.blocks.whereType<LayoutParagraph>().toList();
    expect(paras.map((p) => p.column), [-1, 0, 1]);
    expect(paras[1].runs.map((r) => r.text).join(), l.join(' '));
    expect(paras[2].runs.map((r) => r.text).join(), r.join(' '));
    expect(paras.every((p) => !p.floating), isTrue, reason: 'columns, not text boxes');
    final bytes = writeLayoutDocx([page]);
    expectValidPackage(bytes);
    final xml = part(bytes, 'word/document.xml');
    expect(xml, contains('<w:cols w:num="2" w:equalWidth="0"><w:col w:w="4300" w:space="760"/>'));
    expect(xml, contains('<w:br w:type="column"/>'));
    expect(xml, contains('<w:type w:val="continuous"/>'), reason: 'the title section flows into the columns on the same page');
    expect(xml, isNot(contains('wps:wsp')));
    // Six label/value pairs are not columns of prose.
    final form = layoutPage(595, 842, [
      for (var i = 0; i < 6; i++) ...[t('Field $i:', 72, 100.0 + i * 14), t('value $i', 325, 100.0 + i * 14)],
    ]);
    expect(form.columns, isEmpty);
  });

  test('table cells keep the fills and rules drawn under them; a value over two columns spans them', () {
    final page = layoutPage(
      595,
      842,
      [
        for (final (i, row) in const [
          ['Item', 'Q1', 'Q2'],
          ['Paper', '10', '12'],
          ['Toner', '2', '3'],
        ].indexed) ...[t(row[0], 72, 100.0 + i * 16, bold: i == 0), t(row[1], 250, 100.0 + i * 16, bold: i == 0), t(row[2], 400, 100.0 + i * 16, bold: i == 0)],
        t('Total', 72, 148),
        t('27 units in all', 250, 148, w: 200),
      ],
      shapes: const [
        (box: Rect.fromLTWH(68, 97, 390, 18), fill: 0xFFDDEEFF, stroke: null, strokeWidth: 0),
        (box: Rect.fromLTWH(68, 114.5, 390, .8), fill: 0xFF333333, stroke: null, strokeWidth: 0),
        (box: Rect.fromLTWH(20, 700, 555, 40), fill: 0xFFFAFAFA, stroke: null, strokeWidth: 0),
      ],
    );
    final table = page.blocks.whereType<LayoutTable>().single;
    expect(table.rows.last, ['Total', '27 units in all', '']);
    expect(table.spanOf(3, 1), 2);
    expect(table.spanOf(3, 2), 0);
    final decor = cellDecor(table, page.shapes);
    expect(decor.cells[0].map((c) => c.fill), everyElement(0xFFDDEEFF));
    expect(decor.cells[0].map((c) => c.bottom), everyElement(0xFF333333));
    expect(decor.cells[1].first.fill, isNull);
    expect(decor.consumed, {0, 1}, reason: 'the band far below the table is not the cells\' own');
    final bytes = writeLayoutDocx([page]);
    expectValidPackage(bytes);
    final xml = part(bytes, 'word/document.xml');
    expect('<w:shd w:val="clear" w:color="auto" w:fill="DDEEFF"/>'.allMatches(xml).length, 3);
    expect(xml, contains('<w:tcBorders><w:bottom w:val="single" w:sz="6" w:space="0" w:color="333333"/></w:tcBorders>'));
    expect(xml, contains('<w:gridSpan w:val="2"/>'));
    expect('behindDoc="1"'.allMatches(xml).length, 1, reason: 'only the band far below stays a page shape');
  });

  test('spreadsheet from the layout: dates, percentages, negatives, fonts, fills, merged cells and a Text sheet', () {
    final page = layoutPage(
      595,
      842,
      [
        for (final (i, row) in const [
          ['Date', 'Share', 'Amount'],
          ['16/09/2026', '12%', '(1,250.00)'],
          ['05/03/2026', '3.5%', '1 200,50'],
          ['2026-03-05', '-', '1,234'],
        ].indexed) ...[t(row[0], 72, 100.0 + i * 16, bold: i == 0, font: 'Georgia'), t(row[1], 250, 100.0 + i * 16, bold: i == 0), t(row[2], 400, 100.0 + i * 16, bold: i == 0)],
        t('Total', 72, 164),
        t('spread over two columns', 250, 164, w: 220),
        t('Notes: pay within 30 days.', 72, 300),
      ],
      shapes: const [(box: Rect.fromLTWH(68, 97, 400, 18), fill: 0xFFDDEEFF, stroke: null, strokeWidth: 0)],
    );
    final bytes = writeLayoutXlsx([
      page,
      layoutPage(595, 842, [t('Second page, text only', 72, 100)]),
    ]);
    expectValidPackage(bytes);
    final sheet = part(bytes, 'xl/worksheets/sheet1.xml');
    final styles = part(bytes, 'xl/styles.xml');
    final xfs = RegExp(r'<xf [^>]*?/?>').allMatches(styles.substring(styles.indexOf('<cellXfs'))).map((m) => m.group(0)!).toList();
    String styleOf(String ref) => xfs[int.parse(RegExp('<c r="$ref" s="(\\d+)"').firstMatch(sheet)!.group(1)!)];
    expect(RegExp(r'<c r="A2" s="\d+"><v>46281</v>').hasMatch(sheet), isTrue, reason: '16/09/2026 as a serial day');
    expect(RegExp(r'<c r="A3" s="\d+"><v>46086</v>').hasMatch(sheet), isTrue, reason: '05/03/2026 read day-first like the column\'s other date');
    expect(RegExp(r'<c r="A4" s="\d+"><v>46086</v>').hasMatch(sheet), isTrue);
    expect(styleOf('A2'), contains('numFmtId="14"'));
    expect(RegExp(r'<c r="B2" s="\d+"><v>0.12</v>').hasMatch(sheet), isTrue);
    expect(styleOf('B2'), contains('numFmtId="9"'));
    expect(RegExp(r'<c r="B3" s="\d+"><v>0.0350</v>').hasMatch(sheet), isTrue);
    expect(styleOf('B3'), contains('numFmtId="10"'));
    expect(RegExp(r'<c r="C2" s="\d+"><v>-1250.00</v>').hasMatch(sheet), isTrue, reason: 'parentheses mean negative');
    expect(styleOf('C2'), contains('numFmtId="4"'), reason: 'thousands separator with decimals');
    expect(RegExp(r'<c r="C3" s="\d+"><v>1200.50</v>').hasMatch(sheet), isTrue);
    expect(RegExp(r'<c r="C4" s="\d+"><v>1234</v>').hasMatch(sheet), isTrue);
    expect(styleOf('C4'), contains('numFmtId="3"'));
    expect(sheet, contains('<is><t xml:space="preserve">-</t></is>'));
    expect(sheet, contains('<mergeCells count="1"><mergeCell ref="B5:C5"/></mergeCells>'));
    final a1 = styleOf('A1');
    final fontId = int.parse(RegExp(r'fontId="(\d+)"').firstMatch(a1)!.group(1)!), fillId = int.parse(RegExp(r'fillId="(\d+)"').firstMatch(a1)!.group(1)!);
    final fonts = RegExp(r'<font>.*?</font>').allMatches(styles).map((m) => m.group(0)!).toList();
    expect(fonts[fontId], allOf(contains('<b/>'), contains('<name val="Georgia"/>')));
    final fills = RegExp(r'<fill>.*?</fill>').allMatches(styles).map((m) => m.group(0)!).toList();
    expect(fills[fillId], contains('<fgColor rgb="FFDDEEFF"/>'));
    expect(sheet, contains('<cols><col min="1" max="1" width="12" customWidth="1"/>'));
    expect(readXlsx(bytes).map((s) => s.name), ['Page 1', 'Text']);
    final text = readXlsx(bytes).last.rows;
    expect(text.first, ['Page', 'Text']);
    expect(text.skip(1).map((r) => r.join('|')), ['1|Notes: pay within 30 days.', '2|Second page, text only']);
    // A PDF without tables is still a spreadsheet (its text), not a failure.
    expect(
      readXlsx(
        writeLayoutXlsx([
          layoutPage(595, 842, [t('Just a note', 72, 100)]),
        ]),
      ).map((s) => s.name),
      ['Text'],
    );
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

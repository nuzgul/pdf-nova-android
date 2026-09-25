import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:archive/archive.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:paperly/core/conversion/office_render.dart';
import 'package:paperly/core/conversion/ooxml.dart';
import 'package:xml/xml.dart';

Uint8List zip(Map<String, String> files, {Map<String, List<int>> binary = const {}}) {
  final a = Archive();
  files.forEach((k, v) => a.add(ArchiveFile.string(k, v)));
  binary.forEach((k, v) => a.add(ArchiveFile.bytes(k, v)));
  return ZipEncoder().encodeBytes(a);
}

final png = Uint8List.fromList(img.encodePng(img.Image(width: 4, height: 3)..clear(img.ColorRgb8(10, 120, 200))));
OfficeFonts fonts() =>
    OfficeFonts(File('assets/fonts/Inter-Regular.ttf').readAsBytesSync(), File('assets/fonts/Inter-Bold.ttf').readAsBytesSync(), File('assets/fonts/NotoNaskhArabic-Regular.ttf').readAsBytesSync());

/// Optional: drop samples for external validation (python-docx / openpyxl) when PAPERLY_OOXML_OUT is set.
void dump(String name, Uint8List bytes) {
  final dir = Platform.environment['PAPERLY_OOXML_OUT'];
  if (dir != null) File('$dir/$name').writeAsBytesSync(bytes);
}

void main() {
  test('hand-built DOCX: headings, bold/italic runs, bullets, table, image, page break', () async {
    const w =
        'xmlns:w="http://schemas.openxmlformats.org/wordprocessingml/2006/main" xmlns:r="http://schemas.openxmlformats.org/officeDocument/2006/relationships" xmlns:a="http://schemas.openxmlformats.org/drawingml/2006/main"';
    final docx = zip(
      {
        'word/document.xml':
            '<w:document $w><w:body>'
            '<w:p><w:pPr><w:pStyle w:val="Heading1"/></w:pPr><w:r><w:t>Quarterly report</w:t></w:r></w:p>'
            '<w:p><w:r><w:rPr><w:b/></w:rPr><w:t>Revenue</w:t></w:r><w:r><w:t xml:space="preserve"> grew </w:t></w:r><w:r><w:rPr><w:i/><w:b w:val="0"/></w:rPr><w:t>12%</w:t></w:r></w:p>'
            '<w:p><w:pPr><w:numPr><w:ilvl w:val="0"/><w:numId w:val="1"/></w:numPr></w:pPr><w:r><w:t>First bullet</w:t></w:r></w:p>'
            '<w:tbl><w:tr><w:tc><w:p><w:r><w:t>Region</w:t></w:r></w:p></w:tc><w:tc><w:p><w:r><w:t>Sales</w:t></w:r></w:p></w:tc></w:tr><w:tr><w:tc><w:p><w:r><w:t>North</w:t></w:r></w:p></w:tc><w:tc><w:p><w:r><w:t>1,200</w:t></w:r></w:p></w:tc></w:tr></w:tbl>'
            '<w:p><w:r><w:drawing><a:graphic><a:graphicData><a:blip r:embed="rId9"/></a:graphicData></a:graphic></w:drawing></w:r></w:p>'
            '<w:p><w:r><w:br w:type="page"/></w:r></w:p>'
            '<w:p><w:r><w:t>مرحبا بالعالم</w:t></w:r></w:p>'
            '</w:body></w:document>',
        'word/_rels/document.xml.rels':
            '<Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships"><Relationship Id="rId9" Type="image" Target="media/image1.png"/></Relationships>',
      },
      binary: {'word/media/image1.png': png},
    );
    final blocks = readDocx(docx);
    final paras = blocks.whereType<ParaBlock>().toList();
    expect(paras.first.heading, 1);
    expect(paras.first.text, 'Quarterly report');
    expect(paras[1].runs.map((r) => (r.text, r.bold, r.italic)), [('Revenue', true, false), (' grew ', false, false), ('12%', false, true)]);
    expect(paras[2].bullet, isTrue);
    expect(blocks.whereType<TableBlock>().single.rows, [
      ['Region', 'Sales'],
      ['North', '1,200'],
    ]);
    expect(blocks.whereType<ImageBlock>().single.bytes, png);
    expect(blocks.whereType<PageBreakBlock>(), hasLength(1));
    final pdf = await blocksToPdf(blocks, fonts());
    expect(utf8.decode(pdf.sublist(0, 5)), '%PDF-');
  });

  test('DOCX writer → reader round trip (pages, special characters, RTL marked)', () {
    final bytes = writeDocx([
      ['Invoice <draft> & "notes"', 'Second paragraph'],
      ['مرحبا'],
    ], title: 'Test');
    dump('paperly_test.docx', bytes);
    final blocks = readDocx(bytes);
    expect(blocks.whereType<ParaBlock>().map((p) => p.text), ['Invoice <draft> & "notes"', 'Second paragraph', 'مرحبا']);
    expect(blocks.whereType<PageBreakBlock>(), hasLength(1));
    final doc = XmlDocument.parse(utf8.decode(ZipDecoder().decodeBytes(bytes).findFile('word/document.xml')!.content));
    expect(doc.findAllElements('w:bidi'), hasLength(1));
  });

  test('XLSX writer → reader round trip (sheets, numbers, text, safe unique names)', () async {
    final bytes = writeXlsx(const [
      Sheet('Page 1', [
        ['Item', 'Qty', 'Price'],
        ['Paper A4', '10', '4.50'],
        ['', '', ''],
        ['Total', '', '45'],
      ]),
      Sheet('Page 1', [
        ['x'],
      ]),
      Sheet('bad/name:[]', [
        ['y'],
      ]),
    ]);
    dump('paperly_test.xlsx', bytes);
    final sheets = readXlsx(bytes);
    expect(sheets.map((s) => s.name), ['Page 1', 'Page 1 (2)', 'bad name']);
    expect(sheets.first.rows[1], ['Paper A4', '10', '4.50']);
    expect(sheets.first.rows[3], ['Total', '', '45']);
    final pdf = await sheetsToPdf(sheets, fonts(), truncatedNote: 'truncated');
    expect(utf8.decode(pdf.sublist(0, 5)), '%PDF-');
  });

  test('XLSX reader: shared strings, booleans, sparse cells, limits', () {
    const ns = 'xmlns="http://schemas.openxmlformats.org/spreadsheetml/2006/main" xmlns:r="http://schemas.openxmlformats.org/officeDocument/2006/relationships"';
    final xlsx = zip({
      'xl/workbook.xml': '<workbook $ns><sheets><sheet name="Data" sheetId="1" r:id="rId1"/></sheets></workbook>',
      'xl/_rels/workbook.xml.rels': '<Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships"><Relationship Id="rId1" Target="worksheets/sheet1.xml"/></Relationships>',
      'xl/sharedStrings.xml': '<sst $ns><si><t>Name</t></si><si><r><t>Ali</t></r><r><t>ce</t></r></si></sst>',
      'xl/worksheets/sheet1.xml':
          '<worksheet $ns><sheetData><row r="1"><c r="A1" t="s"><v>0</v></c><c r="C1" t="b"><v>1</v></c></row><row r="3"><c r="B3" t="s"><v>1</v></c></row></sheetData></worksheet>',
    });
    final s = readXlsx(xlsx).single;
    expect(s.rows, [
      ['Name', '', 'TRUE'],
      ['', '', ''],
      ['', 'Alice', ''],
    ]);
    expect(readXlsx(xlsx, maxRows: 1).single.truncated, isTrue);
  });

  test('PPTX writer: complete package (every relationship target and content type exists) and reads back', () async {
    final bytes = writePptx([(png: png, width: 800, height: 600), (png: png, width: 800, height: 600)]);
    dump('paperly_test.pptx', bytes);
    final a = ZipDecoder().decodeBytes(bytes);
    final names = {for (final f in a) f.name};
    final types = XmlDocument.parse(utf8.decode(a.findFile('[Content_Types].xml')!.content));
    final overrides = {for (final o in types.findAllElements('Override')) o.getAttribute('PartName')!.substring(1)};
    for (final part in names.where((n) => n.endsWith('.xml') && !n.contains('_rels') && n != '[Content_Types].xml')) {
      expect(overrides, contains(part), reason: 'content type for $part');
    }
    for (final rels in names.where((n) => n.endsWith('.rels'))) {
      final dir = rels.replaceFirst(RegExp(r'_rels/[^/]*\.rels$'), '');
      for (final r in XmlDocument.parse(utf8.decode(a.findFile(rels)!.content)).findAllElements('Relationship')) {
        final target = Uri.parse(dir).resolve(r.getAttribute('Target')!).toString();
        expect(names, contains(target), reason: '$rels → $target');
      }
      // every XML part must be well-formed
    }
    for (final n in names.where((n) => n.endsWith('.xml') || n.endsWith('.rels'))) {
      expect(() => XmlDocument.parse(utf8.decode(a.findFile(n)!.content)), returnsNormally, reason: n);
    }
    final slides = readPptx(bytes);
    expect(slides, hasLength(2));
    expect(slides.first.images.single, png);
    final pdf = await slidesToPdf(slides, fonts());
    expect(utf8.decode(pdf.sublist(0, 5)), '%PDF-');
  });

  test('PPTX reader: titles, body text, tables', () {
    const ns =
        'xmlns:a="http://schemas.openxmlformats.org/drawingml/2006/main" xmlns:r="http://schemas.openxmlformats.org/officeDocument/2006/relationships" xmlns:p="http://schemas.openxmlformats.org/presentationml/2006/main"';
    final pptx = zip({
      'ppt/presentation.xml': '<p:presentation $ns><p:sldIdLst><p:sldId id="256" r:id="rId2"/></p:sldIdLst></p:presentation>',
      'ppt/_rels/presentation.xml.rels': '<Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships"><Relationship Id="rId2" Target="slides/slide1.xml"/></Relationships>',
      'ppt/slides/slide1.xml':
          '<p:sld $ns><p:cSld><p:spTree>'
          '<p:sp><p:nvSpPr><p:nvPr><p:ph type="title"/></p:nvPr></p:nvSpPr><p:txBody><a:p><a:r><a:t>Roadmap 2027</a:t></a:r></a:p></p:txBody></p:sp>'
          '<p:sp><p:txBody><a:p><a:r><a:t>Launch in Q1</a:t></a:r></a:p><a:p><a:r><a:t>Hire </a:t></a:r><a:r><a:t>two engineers</a:t></a:r></a:p></p:txBody></p:sp>'
          '<p:graphicFrame><a:graphic><a:graphicData><a:tbl><a:tr><a:tc><a:txBody><a:p><a:r><a:t>Q1</a:t></a:r></a:p></a:txBody></a:tc><a:tc><a:txBody><a:p><a:r><a:t>Beta</a:t></a:r></a:p></a:txBody></a:tc></a:tr></a:tbl></a:graphicData></a:graphic></p:graphicFrame>'
          '</p:spTree></p:cSld></p:sld>',
    });
    final s = readPptx(pptx).single;
    expect(s.title, 'Roadmap 2027');
    expect(s.paragraphs, ['Launch in Q1', 'Hire two engineers', 'Q1 | Beta']);
  });

  test('not an Office file → a clear failure, not a crash', () {
    expect(() => readDocx(Uint8List.fromList([1, 2, 3])), throwsA(anything));
  });
}

import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:archive/archive.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:pdf_nova/core/conversion/docx_read.dart';
import 'package:pdf_nova/core/conversion/office_fonts.dart';
import 'package:pdf_nova/core/conversion/office_layout.dart';
import 'package:pdf_nova/core/conversion/office_render.dart';
import 'package:pdf_nova/core/conversion/ooxml.dart';
import 'package:pdf_nova/core/conversion/xlsx_read.dart';
import 'package:pdf_nova/core/errors/pdf_nova_failure.dart';

Uint8List zip(Map<String, String> files, {Map<String, List<int>> binary = const {}}) {
  final a = Archive();
  files.forEach((k, v) => a.add(ArchiveFile.string(k, v)));
  binary.forEach((k, v) => a.add(ArchiveFile.bytes(k, v)));
  return ZipEncoder().encodeBytes(a);
}

final png = Uint8List.fromList(img.encodePng(img.Image(width: 4, height: 3)..clear(img.ColorRgb8(10, 120, 200))));

/// Optional: drop samples for external validation (python-docx / openpyxl) when PDFNOVA_OOXML_OUT is set.
void dump(String name, Uint8List bytes) {
  final dir = Platform.environment['PDFNOVA_OOXML_OUT'];
  if (dir != null) File('$dir/$name').writeAsBytesSync(bytes);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized(); // rootBundle for the bundled Office fonts
  test('hand-built DOCX: headings, bold/italic runs, bullets, table, image, page break', () async {
    const w =
        'xmlns:w="http://schemas.openxmlformats.org/wordprocessingml/2006/main" xmlns:r="http://schemas.openxmlformats.org/officeDocument/2006/relationships" xmlns:a="http://schemas.openxmlformats.org/drawingml/2006/main" xmlns:wp="http://schemas.openxmlformats.org/drawingml/2006/wordprocessingDrawing"';
    final docx = zip(
      {
        'word/document.xml':
            '<w:document $w><w:body>'
            '<w:p><w:pPr><w:pStyle w:val="Heading1"/></w:pPr><w:r><w:t>Quarterly report</w:t></w:r></w:p>'
            '<w:p><w:r><w:rPr><w:b/></w:rPr><w:t>Revenue</w:t></w:r><w:r><w:t xml:space="preserve"> grew </w:t></w:r><w:r><w:rPr><w:i/><w:b w:val="0"/></w:rPr><w:t>12%</w:t></w:r></w:p>'
            '<w:p><w:pPr><w:numPr><w:ilvl w:val="0"/><w:numId w:val="1"/></w:numPr></w:pPr><w:r><w:t>First bullet</w:t></w:r></w:p>'
            '<w:tbl><w:tr><w:tc><w:p><w:r><w:t>Region</w:t></w:r></w:p></w:tc><w:tc><w:p><w:r><w:t>Sales</w:t></w:r></w:p></w:tc></w:tr><w:tr><w:tc><w:p><w:r><w:t>North</w:t></w:r></w:p></w:tc><w:tc><w:p><w:r><w:t>1,200</w:t></w:r></w:p></w:tc></w:tr></w:tbl>'
            '<w:p><w:r><w:drawing><wp:inline><wp:extent cx="381000" cy="285750"/><a:graphic><a:graphicData><a:blip r:embed="rId9"/></a:graphicData></a:graphic></wp:inline></w:drawing></w:r></w:p>'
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
    // Office → PDF path: layout reader + renderer.
    final layout = readDocxLayout(docx);
    final lp = layout.sections.single.blocks.whereType<OfficePara>().toList();
    expect(lp.first.text, 'Quarterly report');
    expect(lp[1].runs.map((r) => (r.text, r.bold, r.italic)), [('Revenue', true, false), (' grew ', false, false), ('12%', false, true)]);
    expect(layout.sections.single.blocks.whereType<OfficeTable>().single.rows, hasLength(2));
    expect(lp.expand((p) => p.inlines).whereType<OfficeImage>().single.bytes, png);
    expect(layout.sections.single.blocks.whereType<OfficePageBreak>(), hasLength(1));
    expect(lp.last.rtl || rtlScript.hasMatch(lp.last.text), isTrue);
    final pdf = await docxToPdfSync(layout, await loadOfficeFontPack(officeFontsOf(layout.allBlocks)));
    expect(utf8.decode(pdf.sublist(0, 5)), '%PDF-');
    expect(RegExp(r'/Type\s*/Page[^s]').allMatches(latin1.decode(pdf)).length, 2, reason: 'page break → two pages');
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
    dump('pdf_nova_test.xlsx', bytes);
    final sheets = readXlsx(bytes);
    expect(sheets.map((s) => s.name), ['Page 1', 'Page 1 (2)', 'bad name']);
    expect(sheets.first.rows[1], ['Paper A4', '10', '4.50']);
    expect(sheets.first.rows[3], ['Total', '', '45']);
    final wb = readXlsxLayout(bytes);
    expect(wb.sheets.map((s) => s.name), ['Page 1', 'Page 1 (2)', 'bad name']);
    expect(wb.sheets.first.cells[1]![0]!.text, 'Paper A4');
    final pdf = await xlsxToPdfSync(wb, await loadOfficeFontPack(xlsxFontsOf(wb)));
    expect(utf8.decode(pdf.sublist(0, 5)), '%PDF-');
    expect(RegExp(r'/Type\s*/Page[^s]').allMatches(latin1.decode(pdf)).length, 3, reason: 'one page per sheet');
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

  test('a zip bomb is refused before anything is inflated (docs/SECURITY.md residual 8)', () {
    // 2 MB of zeros deflate to a few KB: the shape of a bomb, scaled down with small limits.
    final zeros = Uint8List(2 << 20);
    final bomb = Uint8List.fromList(ZipEncoder().encodeBytes(Archive()..add(ArchiveFile.bytes('word/document.xml', zeros))));
    expect(bomb.length, lessThan(64 << 10));
    expect(() => ooxmlUnzip(bomb, maxPart: 1 << 20), throwsA(isA<PdfNovaFailure>()));
    expect(() => ooxmlUnzip(bomb, maxPart: 4 << 20, maxTotal: 1 << 20), throwsA(isA<PdfNovaFailure>()));
    expect(ooxmlUnzip(bomb, maxPart: 4 << 20).findFile('word/document.xml')!.size, zeros.length, reason: 'under the limits: read as before');
  });
}

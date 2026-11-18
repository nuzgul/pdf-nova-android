// Round 23 fuzz corpus: every file input the app accepts (PDF, images, Word / Excel / PowerPoint, plain text) as
// truncated, mutated and hand-made malicious files, each run through the code the app runs when such a file is opened
// or imported. Rule: a case ends with a result or a clean failure (anything the tool screens turn into a message through
// asFailure), within a time limit, without an uncaught error, a stack overflow or out-of-memory, and the input file is
// byte-for-byte unchanged afterwards. The corpus is generated deterministically (fixed seeds) from small valid seed
// files; FUZZ_OUT=<dir> also writes every case there to replay it by hand.
//   flutter test test/fuzz/fuzz_inputs_test.dart
@Tags(['fuzz'])
library;

import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:isolate';
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:archive/archive.dart' show Archive, ArchiveFile, ZipEncoder, getCrc32;
import 'package:crypto/crypto.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:pdf_nova/core/conversion/conversion_provider.dart';
import 'package:pdf_nova/core/files/document_repository.dart';
import 'package:pdf_nova/core/pdf/exact_text_edit.dart';
import 'package:pdf_nova/core/pdf/image_pdf.dart';
import 'package:pdf_nova/core/pdf/pdf_ops.dart';
import 'package:pdf_nova/core/pdf/sf_ops.dart';
import 'package:pdf_nova/features/files/incoming_files.dart';
import 'package:pdf_nova/features/pdf_editor/edit_items.dart' show readTextObjects;
import 'package:pdfrx/pdfrx.dart';

const _limit = Duration(seconds: 25);

/// Largest memory growth one input may cause (RSS sampled every 20 ms): a 2–3 GB phone kills an app far below the
/// host's limits, so a decompression / dimension bomb must be refused, not survived.
const _maxGrowthMb = 300;

typedef _Case = ({String name, String ext, Uint8List bytes});

/// What went wrong with one case (null = handled).
class _Finding {
  _Finding(this.kase, this.op, this.what);
  final String kase, op, what;
  @override
  String toString() => '$kase · $op: $what';
}

// ---------------------------------------------------------------------------------------------------------- mutation

/// Truncations, byte flips, block deletions / duplications and 0xFF smears of [seed] (deterministic).
List<_Case> _mutants(String name, String ext, Uint8List seed, {int flips = 6}) {
  final out = <_Case>[];
  void add(String n, List<int> b) => out.add((name: '$name.$n', ext: ext, bytes: Uint8List.fromList(b)));
  add('empty', const []);
  add('one_byte', seed.sublist(0, 1));
  for (final f in [.01, .1, .5, .9, .99]) {
    add('trunc${(f * 100).round()}', seed.sublist(0, math.max(1, (seed.length * f).floor())));
  }
  add('trunc_last', seed.sublist(0, seed.length - 1));
  for (var s = 0; s < flips; s++) {
    final r = math.Random(1000 + s);
    final b = Uint8List.fromList(seed);
    final n = [1, 8, 64, 512][s % 4];
    for (var i = 0; i < n; i++) {
      b[r.nextInt(b.length)] = r.nextInt(256);
    }
    add('flip${n}_$s', b);
  }
  final r = math.Random(77);
  final a = r.nextInt(seed.length ~/ 2), len = math.max(1, seed.length ~/ 10);
  add('cut_block', [...seed.sublist(0, a), ...seed.sublist(math.min(seed.length, a + len))]);
  add('dup_block', [...seed.sublist(0, a + len), ...seed.sublist(a)]);
  add('ff_smear', [...seed.sublist(0, a), ...List.filled(len, 0xFF), ...seed.sublist(math.min(seed.length, a + len))]);
  add('zero_tail', [...seed.sublist(0, seed.length ~/ 2), ...List.filled(seed.length - seed.length ~/ 2, 0)]);
  return out;
}

// ---------------------------------------------------------------------------------------------------------- seeds

Future<Uint8List> _seedPdf() async {
  final doc = pw.Document(compress: true);
  for (var p = 1; p <= 3; p++) {
    doc.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        build: (_) => pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            pw.Text('Invoice $p', style: pw.TextStyle(fontSize: 22, fontWeight: pw.FontWeight.bold)),
            for (var i = 0; i < 6; i++) pw.Text('Line $i: delivery within thirty days, total ${i * 120}.00'),
            pw.TableHelper.fromTextArray(data: [
              ['Item', 'Qty'],
              ['A', '1'],
            ]),
          ],
        ),
      ),
    );
  }
  return doc.save();
}

/// A PDF written by hand: [objects] are the bodies of objects 1..n; a classic xref table follows.
Uint8List _rawPdf(List<String> objects, {String trailerExtra = '', String? xrefOverride}) {
  final b = BytesBuilder()..add(latin1.encode('%PDF-1.7\n'));
  final offsets = <int>[];
  for (final (i, o) in objects.indexed) {
    offsets.add(b.length);
    b.add(latin1.encode('${i + 1} 0 obj\n$o\nendobj\n'));
  }
  final xref = b.length;
  b.add(latin1.encode(xrefOverride ?? 'xref\n0 ${objects.length + 1}\n0000000000 65535 f \n${offsets.map((o) => '${o.toString().padLeft(10, '0')} 00000 n \n').join()}'));
  b.add(latin1.encode('trailer\n<< /Size ${objects.length + 1} /Root 1 0 R $trailerExtra>>\nstartxref\n$xref\n%%EOF\n'));
  return b.toBytes();
}

String _stream(List<int> data, {String dict = ''}) => '<< /Length ${data.length} $dict>>\nstream\n${latin1.decode(data)}\nendstream';

/// Hand-made hostile PDFs: loops, absurd sizes, deep nesting, a deflate bomb, lies about lengths and counts.
List<_Case> _maliciousPdfs() {
  _Case c(String n, List<int> b) => (name: 'pdf.evil.$n', ext: 'pdf', bytes: Uint8List.fromList(b));
  const page = '<< /Type /Page /Parent 2 0 R /MediaBox [0 0 595 842] /Contents 4 0 R /Resources << /Font << /F1 5 0 R >> >> >>';
  const font = '<< /Type /Font /Subtype /Type1 /BaseFont /Helvetica >>';
  final text = latin1.encode('BT /F1 12 Tf 72 720 Td (Hello) Tj ET');
  final bomb = zlib.encode(Uint8List(200 << 20)); // 200 MB of zeros in ~200 KB
  final deep = '${'[' * 200000}${']' * 200000}';
  final deepDict = '${'<< /A ' * 50000}1${' >>' * 50000}';
  return [
    c('page_tree_loop', _rawPdf(['<< /Type /Catalog /Pages 2 0 R >>', '<< /Type /Pages /Kids [2 0 R 3 0 R] /Count 2 >>', page, _stream(text), font])),
    c('kids_self', _rawPdf(['<< /Type /Catalog /Pages 2 0 R >>', '<< /Type /Pages /Kids [3 0 R] /Count 1 >>', '<< /Type /Pages /Parent 2 0 R /Kids [3 0 R] /Count 1 >>', _stream(text), font])),
    c('count_huge', _rawPdf(['<< /Type /Catalog /Pages 2 0 R >>', '<< /Type /Pages /Kids [3 0 R] /Count 2147483647 >>', page, _stream(text), font])),
    c('mediabox_huge', _rawPdf(['<< /Type /Catalog /Pages 2 0 R >>', '<< /Type /Pages /Kids [3 0 R] /Count 1 >>', page.replaceFirst('[0 0 595 842]', '[0 0 1e9 1e9]'), _stream(text), font])),
    c('mediabox_negative', _rawPdf(['<< /Type /Catalog /Pages 2 0 R >>', '<< /Type /Pages /Kids [3 0 R] /Count 1 >>', page.replaceFirst('[0 0 595 842]', '[0 0 -595 -842]'), _stream(text), font])),
    c('length_lies', _rawPdf(['<< /Type /Catalog /Pages 2 0 R >>', '<< /Type /Pages /Kids [3 0 R] /Count 1 >>', page, '<< /Length 999999999 >>\nstream\n${latin1.decode(text)}\nendstream', font])),
    c('length_negative', _rawPdf(['<< /Type /Catalog /Pages 2 0 R >>', '<< /Type /Pages /Kids [3 0 R] /Count 1 >>', page, '<< /Length -5 >>\nstream\n${latin1.decode(text)}\nendstream', font])),
    c('length_self_ref', _rawPdf(['<< /Type /Catalog /Pages 2 0 R >>', '<< /Type /Pages /Kids [3 0 R] /Count 1 >>', page, '<< /Length 4 0 R >>\nstream\n${latin1.decode(text)}\nendstream', font])),
    c('deflate_bomb', _rawPdf(['<< /Type /Catalog /Pages 2 0 R >>', '<< /Type /Pages /Kids [3 0 R] /Count 1 >>', page, _stream(bomb, dict: '/Filter /FlateDecode '), font])),
    c('deep_array', _rawPdf(['<< /Type /Catalog /Pages 2 0 R >>', '<< /Type /Pages /Kids [3 0 R] /Count 1 >>', page, _stream(latin1.encode('BT /F1 12 Tf 72 720 Td $deep TJ ET')), font])),
    c('deep_dict', _rawPdf(['<< /Type /Catalog /Pages 2 0 R /X $deepDict >>', '<< /Type /Pages /Kids [3 0 R] /Count 1 >>', page, _stream(text), font])),
    c('xref_garbage', _rawPdf(['<< /Type /Catalog /Pages 2 0 R >>', '<< /Type /Pages /Kids [3 0 R] /Count 1 >>', page, _stream(text), font], xrefOverride: 'xref\n0 99999999\n0000000000 65535 f \n')),
    c('prev_loop', _rawPdf(['<< /Type /Catalog /Pages 2 0 R >>', '<< /Type /Pages /Kids [3 0 R] /Count 1 >>', page, _stream(text), font], trailerExtra: '/Prev 9 ')),
    c('objstm_self', _rawPdf(['<< /Type /Catalog /Pages 2 0 R >>', '<< /Type /Pages /Kids [3 0 R] /Count 1 >>', page, _stream(latin1.encode('4 0'), dict: '/Type /ObjStm /N 1000000 /First 3 /Extends 4 0 R '), font])),
    c('bad_encrypt', _rawPdf(['<< /Type /Catalog /Pages 2 0 R >>', '<< /Type /Pages /Kids [3 0 R] /Count 1 >>', page, _stream(text), font, '<< /Filter /Standard /V 99 /R 99 /O (x) /U (y) /P -1 >>'], trailerExtra: '/Encrypt 6 0 R /ID [(a)(b)] ')),
    c('font_widths_huge', _rawPdf(['<< /Type /Catalog /Pages 2 0 R >>', '<< /Type /Pages /Kids [3 0 R] /Count 1 >>', page, _stream(text), '<< /Type /Font /Subtype /TrueType /BaseFont /X /FirstChar 0 /LastChar 2147483647 /Widths [1 2 3] >>'])),
    c('tounicode_garbage', _rawPdf(['<< /Type /Catalog /Pages 2 0 R >>', '<< /Type /Pages /Kids [3 0 R] /Count 1 >>', page, _stream(text), '<< /Type /Font /Subtype /Type1 /BaseFont /Helvetica /ToUnicode 6 0 R >>', _stream(latin1.encode('begincmap 1 beginbfrange <0000> <FFFF> [<0041> <0042>] endbfrange <> <<<<< begincodespacerange'))])),
    c('only_header', latin1.encode('%PDF-1.7\n')),
    c('jpeg_named_pdf', img.encodeJpg(img.Image(width: 8, height: 8))),
    c('zip_named_pdf', ZipEncoder().encode(Archive()..addFile(ArchiveFile('a.txt', 1, [65])))),
    c('nul_bytes', Uint8List(4096)),
  ];
}

Uint8List _zip(Map<String, String> parts) {
  final a = Archive();
  for (final e in parts.entries) {
    final b = utf8.encode(e.value);
    a.addFile(ArchiveFile(e.key, b.length, b));
  }
  return Uint8List.fromList(ZipEncoder().encode(a));
}

/// A zip written by hand from raw-deflated [parts] (name → deflated bytes, DECLARED uncompressed size, crc): the
/// declared size may lie, as a hostile zip's does.
Uint8List _rawZip(Map<String, (List<int>, int, int)> parts) {
  final b = BytesBuilder();
  final central = BytesBuilder();
  ByteData h(int n) => ByteData(n);
  for (final e in parts.entries) {
    final name = utf8.encode(e.key);
    final (data, size, crc) = e.value;
    final offset = b.length;
    final l = h(30)
      ..setUint32(0, 0x04034b50, Endian.little)
      ..setUint16(4, 20, Endian.little)
      ..setUint16(8, 8, Endian.little)
      ..setUint32(14, crc, Endian.little)
      ..setUint32(18, data.length, Endian.little)
      ..setUint32(22, size, Endian.little)
      ..setUint16(26, name.length, Endian.little);
    b
      ..add(l.buffer.asUint8List())
      ..add(name)
      ..add(data);
    final c = h(46)
      ..setUint32(0, 0x02014b50, Endian.little)
      ..setUint16(4, 20, Endian.little)
      ..setUint16(6, 20, Endian.little)
      ..setUint16(10, 8, Endian.little)
      ..setUint32(16, crc, Endian.little)
      ..setUint32(20, data.length, Endian.little)
      ..setUint32(24, size, Endian.little)
      ..setUint16(28, name.length, Endian.little)
      ..setUint32(42, offset, Endian.little);
    central
      ..add(c.buffer.asUint8List())
      ..add(name);
  }
  final cdOffset = b.length;
  b.add(central.toBytes());
  final end = h(22)
    ..setUint32(0, 0x06054b50, Endian.little)
    ..setUint16(8, parts.length, Endian.little)
    ..setUint16(10, parts.length, Endian.little)
    ..setUint32(12, central.length, Endian.little)
    ..setUint32(16, cdOffset, Endian.little);
  b.add(end.buffer.asUint8List());
  return b.toBytes();
}

const _ct = '<?xml version="1.0" encoding="UTF-8"?><Types xmlns="http://schemas.openxmlformats.org/package/2006/content-types"><Default Extension="rels" ContentType="application/vnd.openxmlformats-package.relationships+xml"/><Default Extension="xml" ContentType="application/xml"/></Types>';
String _rels(String target) => '<?xml version="1.0" encoding="UTF-8"?><Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships"><Relationship Id="rId1" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/officeDocument" Target="$target"/></Relationships>';
String _docXml(String body) => '<?xml version="1.0" encoding="UTF-8"?><w:document xmlns:w="http://schemas.openxmlformats.org/wordprocessingml/2006/main"><w:body>$body<w:sectPr><w:pgSz w:w="11906" w:h="16838"/></w:sectPr></w:body></w:document>';

/// Hostile Office packages: a zip bomb, path traversal names, entity expansion, deep nesting, broken references.
List<_Case> _maliciousOffice() {
  _Case c(String n, String ext, List<int> b) => (name: '$ext.evil.$n', ext: ext, bytes: Uint8List.fromList(b));
  final zeros = Uint8List(600 << 20);
  final deflated = ZLibCodec(raw: true).encode(zeros);
  final crc = getCrc32(zeros);
  const laughs = '<?xml version="1.0"?><!DOCTYPE lolz [<!ENTITY lol "lol"><!ENTITY lol2 "&lol;&lol;&lol;&lol;&lol;&lol;&lol;&lol;&lol;&lol;"><!ENTITY lol3 "&lol2;&lol2;&lol2;&lol2;&lol2;&lol2;&lol2;&lol2;&lol2;&lol2;"><!ENTITY lol4 "&lol3;&lol3;&lol3;&lol3;&lol3;&lol3;&lol3;&lol3;&lol3;&lol3;"><!ENTITY lol5 "&lol4;&lol4;&lol4;&lol4;&lol4;&lol4;&lol4;&lol4;&lol4;&lol4;"><!ENTITY lol6 "&lol5;&lol5;&lol5;&lol5;&lol5;&lol5;&lol5;&lol5;&lol5;&lol5;"><!ENTITY lol7 "&lol6;&lol6;&lol6;&lol6;&lol6;&lol6;&lol6;&lol6;&lol6;&lol6;"><!ENTITY lol8 "&lol7;&lol7;&lol7;&lol7;&lol7;&lol7;&lol7;&lol7;&lol7;&lol7;"><!ENTITY lol9 "&lol8;&lol8;&lol8;&lol8;&lol8;&lol8;&lol8;&lol8;&lol8;&lol8;">]><w:document xmlns:w="http://schemas.openxmlformats.org/wordprocessingml/2006/main"><w:body><w:p><w:r><w:t>&lol9;</w:t></w:r></w:p></w:body></w:document>';
  final deepXml = _docXml('${'<w:tbl><w:tr><w:tc>' * 20000}<w:p/>${'</w:tc></w:tr></w:tbl>' * 20000}');
  final xxe = '<?xml version="1.0"?><!DOCTYPE d [<!ENTITY x SYSTEM "file:///etc/passwd">]>${_docXml('<w:p><w:r><w:t>&x;</w:t></w:r></w:p>').substring(38)}';
  const sheetNs = 'xmlns="http://schemas.openxmlformats.org/spreadsheetml/2006/main" xmlns:r="http://schemas.openxmlformats.org/officeDocument/2006/relationships"';
  final wbRels = '<?xml version="1.0"?><Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships"><Relationship Id="rId1" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/worksheet" Target="worksheets/sheet1.xml"/><Relationship Id="rId2" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/sharedStrings" Target="sharedStrings.xml"/></Relationships>';
  Uint8List xlsx(String sheet, {String ss = '<sst xmlns="http://schemas.openxmlformats.org/spreadsheetml/2006/main"><si><t>a</t></si></sst>'}) => _zip({
    '[Content_Types].xml': _ct,
    '_rels/.rels': _rels('xl/workbook.xml'),
    'xl/workbook.xml': '<workbook $sheetNs><sheets><sheet name="S" sheetId="1" r:id="rId1"/></sheets></workbook>',
    'xl/_rels/workbook.xml.rels': wbRels,
    'xl/worksheets/sheet1.xml': '<worksheet $sheetNs><sheetData>$sheet</sheetData></worksheet>',
    'xl/sharedStrings.xml': ss,
  });
  return [
    c('zip_bomb', 'docx', _rawZip({'word/document.xml': (deflated, zeros.length, crc)})),
    c('zip_bomb_lying_size', 'docx', _rawZip({'[Content_Types].xml': (ZLibCodec(raw: true).encode(utf8.encode(_ct)), utf8.encode(_ct).length, getCrc32(utf8.encode(_ct))), 'word/document.xml': (deflated, 1000, crc)})),
    c('path_traversal', 'docx', _zip({'[Content_Types].xml': _ct, '_rels/.rels': _rels('../../../../evil.xml'), '../../../../evil.xml': _docXml('<w:p/>')})),
    c('billion_laughs', 'docx', _zip({'[Content_Types].xml': _ct, '_rels/.rels': _rels('word/document.xml'), 'word/document.xml': laughs})),
    c('xxe', 'docx', _zip({'[Content_Types].xml': _ct, '_rels/.rels': _rels('word/document.xml'), 'word/document.xml': xxe})),
    c('deep_tables', 'docx', _zip({'[Content_Types].xml': _ct, '_rels/.rels': _rels('word/document.xml'), 'word/document.xml': deepXml})),
    c('no_document', 'docx', _zip({'[Content_Types].xml': _ct, '_rels/.rels': _rels('word/document.xml')})),
    c('not_xml', 'docx', _zip({'[Content_Types].xml': _ct, '_rels/.rels': _rels('word/document.xml'), 'word/document.xml': '\u0000\u0001<<<>>>&&&'})),
    c('rels_loop', 'docx', _zip({'[Content_Types].xml': _ct, '_rels/.rels': _rels('_rels/.rels')})),
    c('huge_font_size', 'docx', _zip({'[Content_Types].xml': _ct, '_rels/.rels': _rels('word/document.xml'), 'word/document.xml': _docXml('<w:p><w:r><w:rPr><w:sz w:val="2147483647"/></w:rPr><w:t>big</w:t></w:r></w:p>')})),
    c('page_size_zero', 'docx', _zip({'[Content_Types].xml': _ct, '_rels/.rels': _rels('word/document.xml'), 'word/document.xml': _docXml('<w:p><w:r><w:t>x</w:t></w:r></w:p>').replaceFirst('w:w="11906" w:h="16838"', 'w:w="0" w:h="0"')})),
    c('long_word', 'docx', _zip({'[Content_Types].xml': _ct, '_rels/.rels': _rels('word/document.xml'), 'word/document.xml': _docXml('<w:p><w:r><w:t>${'W' * 200000}</w:t></w:r></w:p>')})),
    c('shared_string_oob', 'xlsx', xlsx('<row r="1"><c r="A1" t="s"><v>999999</v></c></row>')),
    c('cell_ref_huge', 'xlsx', xlsx('<row r="1048576"><c r="XFD1048576" t="s"><v>0</v></c></row>')),
    c('rows_100k', 'xlsx', xlsx([for (var r = 1; r <= 100000; r++) '<row r="$r"><c r="A$r"><v>$r</v></c></row>'].join())),
    c('merged_absurd', 'xlsx', xlsx('<row r="1"><c r="A1" t="s"><v>0</v></c></row></sheetData><mergeCells count="1"><mergeCell ref="A1:XFD1048576"/></mergeCells><sheetData>')),
    c('no_slides', 'pptx', _zip({'[Content_Types].xml': _ct, '_rels/.rels': _rels('ppt/presentation.xml'), 'ppt/presentation.xml': '<p:presentation xmlns:p="http://schemas.openxmlformats.org/presentationml/2006/main"><p:sldSz cx="-1" cy="0"/></p:presentation>'})),
    c('not_a_zip', 'xlsx', latin1.encode('PK\u0003\u0004 this is not really a zip')),
  ];
}

List<_Case> _maliciousImages() {
  _Case c(String n, String ext, List<int> b) => (name: 'img.evil.$n', ext: ext, bytes: Uint8List.fromList(b));
  // A PNG whose header claims 100000 × 100000 (40 GB of pixels) over a tiny real image.
  final png = img.encodePng(img.Image(width: 4, height: 4));
  final huge = Uint8List.fromList(png);
  ByteData.sublistView(huge, 16, 24)
    ..setUint32(0, 100000)
    ..setUint32(4, 100000);
  // A JPEG whose SOF0 claims 65500 × 65500.
  final jpg = Uint8List.fromList(img.encodeJpg(img.Image(width: 8, height: 8)));
  for (var i = 0; i < jpg.length - 8; i++) {
    if (jpg[i] == 0xFF && jpg[i + 1] == 0xC0) {
      ByteData.sublistView(jpg, i + 5, i + 9)
        ..setUint16(0, 65500)
        ..setUint16(2, 65500);
      break;
    }
  }
  final gif = img.encodeGif(img.Image(width: 2, height: 2));
  final gifHuge = Uint8List.fromList(gif);
  ByteData.sublistView(gifHuge, 6, 10)
    ..setUint16(0, 65535, Endian.little)
    ..setUint16(2, 65535, Endian.little);
  return [
    c('png_dimensions_100k', 'png', huge),
    c('jpeg_dimensions_65k', 'jpg', jpg),
    c('gif_dimensions_65k', 'gif', gifHuge),
    c('pdf_named_jpg', 'jpg', latin1.encode('%PDF-1.7\n%%EOF')),
    c('text_named_png', 'png', utf8.encode('not an image')),
  ];
}

List<_Case> _texts() {
  _Case c(String n, List<int> b) => (name: 'txt.$n', ext: 'txt', bytes: Uint8List.fromList(b));
  final r = math.Random(5);
  return [
    c('empty', const []),
    c('whitespace', utf8.encode(' \n\t \r\n')),
    c('invalid_utf8', [for (var i = 0; i < 4000; i++) r.nextInt(256)]),
    c('nul_bytes', Uint8List(5000)),
    c('utf16le_bom', [0xFF, 0xFE, ...utf8.encode('h\u0000i\u0000')]),
    c('bidi_controls', utf8.encode('\u202Eabc\u202D def \u2067مرحبا\u2069 123 \u200F' * 200)),
    c('long_line_no_spaces', utf8.encode('x' * 2000000)),
    c('many_short_lines', utf8.encode('a\n' * 400000)),
    c('combining_marks', utf8.encode('e${'́' * 50000}')),
    c('emoji_and_surrogates', utf8.encode('😀👍🏽 🇫🇷 ${String.fromCharCodes([0xD83D])} end' * 2000)),
    c('arabic_mixed', utf8.encode('Invoice رقم 2026-001 total ١٢٣٫٤٥ د.إ\n' * 3000)),
    c('just_under_cap', utf8.encode(('Line of text with words. ' * 40 + '\n') * ((maxIncomingTextBytes - 4096) ~/ 1001))),
  ];
}

// ---------------------------------------------------------------------------------------------------------- runner

/// Windows refuses to delete a file another process (the antivirus scanning a new file) still holds: retry, then leave
/// it for the temp folder's own cleanup.
Future<void> _delete(File f) async {
  for (var i = 0; i < 10; i++) {
    try {
      return f.deleteSync();
    } on FileSystemException {
      await Future<void>.delayed(const Duration(milliseconds: 200));
    }
  }
}

bool _fatal(Object e) => e is StackOverflowError || e is OutOfMemoryError || e is TimeoutException;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final pdfium = File('build/native_assets/windows/pdfium.dll');
  final outDir = Platform.environment['FUZZ_OUT'];
  late Directory tmp;
  late Fonts fonts;

  setUpAll(() async {
    tmp = Directory.systemTemp.createTempSync('fuzz');
    if (pdfium.existsSync()) {
      Pdfrx.pdfiumModulePath = pdfium.absolute.path;
      await pdfrxInitialize();
    }
    fonts = await Fonts.load();
  });
  tearDownAll(() async {
    try {
      tmp.deleteSync(recursive: true);
    } on FileSystemException {
      // Windows: a scanner may still hold a file; the OS temp folder is cleaned anyway
    }
  });

  /// Runs every op of [ops] on each case; returns the findings and a tally of outcomes.
  Future<List<_Finding>> run(List<_Case> cases, Map<String, Future<Object?> Function(String path, Uint8List bytes)> ops, {bool gated = false}) async {
    final findings = <_Finding>[];
    final tally = <String, int>{};
    for (final k in cases) {
      if (outDir != null) File('$outDir/${k.name}.${k.ext}').createSync(recursive: true);
      if (outDir != null) File('$outDir/${k.name}.${k.ext}').writeAsBytesSync(k.bytes);
      final f = File('${tmp.path}/${k.name}.${k.ext}')..writeAsBytesSync(k.bytes);
      final before = sha256.convert(k.bytes);
      var refused = false; // the first op is the import gate: a file it refuses never reaches the others (as in the app)
      for (final op in ops.entries) {
        if (refused) break;
        final sw = Stopwatch()..start();
        final rssBefore = ProcessInfo.currentRss;
        var rssPeak = rssBefore;
        final sampler = Timer.periodic(const Duration(milliseconds: 20), (_) => rssPeak = math.max(rssPeak, ProcessInfo.currentRss));
        Object? error;
        await runZonedGuarded(
          () async {
            try {
              await op.value(f.path, Uint8List.fromList(k.bytes)).timeout(_limit + Duration(seconds: k.bytes.length ~/ 50000)); // + 20 s per MB: big is not hung
            } catch (e) {
              error = e;
            }
          },
          (e, s) => findings.add(_Finding(k.name, op.key, 'uncaught async error ${e.runtimeType}: $e')),
        );
        sampler.cancel();
        final grew = (math.max(rssPeak, ProcessInfo.currentRss) - rssBefore) >> 20;
        if (grew > _maxGrowthMb) findings.add(_Finding(k.name, op.key, 'memory grew by $grew MB (a phone would be killed)'));
        final outcome = error == null ? 'ok' : error.runtimeType.toString();
        if (gated && op.key == ops.keys.first && error != null) refused = true;
        tally['${op.key}:$outcome'] = (tally['${op.key}:$outcome'] ?? 0) + 1;
        if (error != null && _fatal(error!)) findings.add(_Finding(k.name, op.key, '${error.runtimeType} after ${sw.elapsedMilliseconds} ms'));
      }
      if (sha256.convert(f.readAsBytesSync()) != before) findings.add(_Finding(k.name, '*', 'the input file was modified'));
      await _delete(f);
    }
    // ignore: avoid_print
    print('fuzz: ${cases.length} cases · ${(tally.entries.toList()..sort((a, b) => a.key.compareTo(b.key))).map((e) => '${e.key}=${e.value}').join(' ')}');
    return findings;
  }

  test('PDF inputs: open / probe / render / text / Edit Text / exact engine / Page Numbers', () async {
    final seeds = <String, Uint8List>{
      'pdf.generated': await _seedPdf(),
      'pdf.chrome_arabic': File('test/fixtures/arabic_invoice_chrome.pdf').readAsBytesSync(),
    };
    final cases = [for (final s in seeds.entries) ..._mutants(s.key, 'pdf', s.value, flips: 12), ..._maliciousPdfs()];
    final findings = await run(cases, {
      'import_probe': (path, _) => DocumentRepository.probePdf(path, untrusted: true), // every PDF passes it when it enters the library
      'open_render_text': (path, _) async {
        final doc = await openForProcessing(path);
        try {
          for (final page in doc.pages.take(2)) {
            await renderPageBgra(page, 40);
            await pageText(page);
          }
        } finally {
          await doc.dispose();
        }
        return null;
      },
      'edit_text_objects': (path, _) => readTextObjects(path, 0),
      'exact_engine': (_, bytes) => Isolate.run(() => exactInspect(bytes, 0).length),
      'page_numbers': (_, bytes) => applyDesign(bytes, fonts, const DesignSpec(kind: DesignKind.pageNumbers)),
    }, gated: true);
    expect(findings, isEmpty, reason: findings.join('\n'));
  }, timeout: const Timeout(Duration(minutes: 20)), skip: pdfium.existsSync() ? false : 'host PDFium not built');

  test('Office inputs (Open with … .docx / .xlsx / .pptx): converted on the phone or refused cleanly', () async {
    final seeds = <String, (String, Uint8List)>{};
    if (pdfium.existsSync()) {
      final src = File('${tmp.path}/office_seed.pdf')..writeAsBytesSync(await _seedPdf());
      for (final to in [DocFormat.docx, DocFormat.xlsx, DocFormat.pptx]) {
        seeds['${to.name}.seed'] = (to.name, Uint8List.fromList(await const LocalOfficeConversionProvider().convert(src, DocFormat.pdf, to)));
      }
    }
    final cases = [for (final s in seeds.entries) ..._mutants(s.key, s.value.$1, s.value.$2, flips: 8), ..._maliciousOffice()];
    final findings = await run(cases, {'incoming_to_pdf': (path, _) => incomingToPdf(File(path))});
    expect(findings, isEmpty, reason: findings.join('\n'));
  }, timeout: const Timeout(Duration(minutes: 20)));

  test('Image inputs (Image → PDF): converted or refused cleanly', () async {
    final pic = img.Image(width: 320, height: 200);
    img.fill(pic, color: img.ColorRgb8(240, 240, 230));
    img.drawString(pic, 'Receipt 42', font: img.arial24, x: 20, y: 80, color: img.ColorRgb8(10, 10, 10));
    final cases = [
      ..._mutants('png.seed', 'png', img.encodePng(pic)),
      ..._mutants('jpg.seed', 'jpg', img.encodeJpg(pic, quality: 80)),
      ..._mutants('jpg.camera', 'jpg', File('test/fixtures/scanner/emulator_light_desk_capture.jpg').readAsBytesSync(), flips: 4),
      ..._maliciousImages(),
    ];
    final findings = await run(cases, {'images_to_pdf': (path, _) => imagesToPdf([ImageInput(path)], const ImagePdfOptions())});
    expect(findings, isEmpty, reason: findings.join('\n'));
  }, timeout: const Timeout(Duration(minutes: 20)));

  test('Plain text inputs (Open with … .txt): converted or refused cleanly', () async {
    final findings = await run(_texts(), {'incoming_to_pdf': (path, _) => incomingToPdf(File(path))});
    expect(findings, isEmpty, reason: findings.join('\n'));
  }, timeout: const Timeout(Duration(minutes: 20)));
}

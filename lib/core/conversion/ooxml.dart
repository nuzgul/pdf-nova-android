import 'dart:convert';
import 'dart:typed_data';

import 'package:archive/archive.dart';
import 'package:xml/xml.dart';

import '../errors/paperly_failure.dart';

/// Minimal, dependency-light Office Open XML support for on-device conversion: read the *content* of
/// DOCX / XLSX / PPTX (text, headings, lists, tables, images, slides) and write simple DOCX / XLSX / PPTX.
/// This is content conversion, not layout emulation: fonts, exact positions, charts, SmartArt, formulas and
/// animations are not reproduced (the UI labels results "basic layout"; high fidelity goes to Paperly Cloud).

// ------------------------------------------------------------------------------------------------ model

class Run {
  const Run(this.text, {this.bold = false, this.italic = false});
  final String text;
  final bool bold, italic;
}

sealed class Block {}

class ParaBlock extends Block {
  ParaBlock(this.runs, {this.heading = 0, this.bullet = false});
  final List<Run> runs;
  final int heading; // 0 = body, 1..3 = heading level (Title → 1)
  final bool bullet;
  String get text => runs.map((r) => r.text).join();
}

class TableBlock extends Block {
  TableBlock(this.rows);
  final List<List<String>> rows;
}

class ImageBlock extends Block {
  ImageBlock(this.bytes);
  final Uint8List bytes;
}

class PageBreakBlock extends Block {}

class Sheet {
  const Sheet(this.name, this.rows, {this.truncated = false});
  final String name;
  final List<List<String>> rows;
  final bool truncated;
}

class Slide {
  const Slide({this.title, this.paragraphs = const [], this.images = const []});
  final String? title;
  final List<String> paragraphs;
  final List<Uint8List> images;
}

// ------------------------------------------------------------------------------------------------ helpers

Archive _unzip(Uint8List bytes) {
  try {
    return ZipDecoder().decodeBytes(bytes);
  } catch (_) {
    throw const PaperlyFailure(FailureKind.corruptPdf, detail: 'not an OOXML zip');
  }
}

XmlDocument? _xml(Archive a, String path) {
  final f = a.findFile(path);
  if (f == null) return null;
  try {
    return XmlDocument.parse(utf8.decode(f.content, allowMalformed: true));
  } on XmlException {
    return null;
  }
}

Iterable<XmlElement> _all(XmlNode n, String local) => n.descendants.whereType<XmlElement>().where((e) => e.name.local == local);
Iterable<XmlElement> _kids(XmlNode n, String local) => n.children.whereType<XmlElement>().where((e) => e.name.local == local);
XmlElement? _kid(XmlNode n, String local) => _kids(n, local).firstOrNull;
String? _attr(XmlElement e, String local) => e.attributes.where((a) => a.name.local == local).firstOrNull?.value;

/// The relationship id (`r:id`), not a plain `id` attribute: `<p:sldId id="256" r:id="rId2"/>` has both.
String? _relId(XmlElement e) => e.attributes.where((a) => a.name.local == 'id' && a.name.prefix != null).firstOrNull?.value;

/// Relationship id → target path (resolved relative to [baseDir]).
Map<String, String> _rels(Archive a, String relsPath, String baseDir) {
  final doc = _xml(a, relsPath);
  if (doc == null) return const {};
  String resolve(String target) {
    if (target.startsWith('/')) return target.substring(1);
    final parts = [...baseDir.split('/').where((s) => s.isNotEmpty), ...target.split('/')];
    final out = <String>[];
    for (final p in parts) {
      if (p == '..') {
        if (out.isNotEmpty) out.removeLast();
      } else if (p != '.') {
        out.add(p);
      }
    }
    return out.join('/');
  }

  return {for (final r in _all(doc, 'Relationship')) _attr(r, 'Id')!: resolve(_attr(r, 'Target') ?? '')};
}

bool _on(XmlElement? toggle) {
  if (toggle == null) return false;
  final v = _attr(toggle, 'val');
  return v == null || !(v == '0' || v == 'false' || v == 'none');
}

// ------------------------------------------------------------------------------------------------ DOCX

List<Block> readDocx(Uint8List bytes) {
  final a = _unzip(bytes);
  final doc = _xml(a, 'word/document.xml');
  if (doc == null) throw const PaperlyFailure(FailureKind.unsupportedFile, detail: 'no word/document.xml');
  final rels = _rels(a, 'word/_rels/document.xml.rels', 'word');
  final body = _all(doc, 'body').firstOrNull;
  if (body == null) return const [];
  final out = <Block>[];

  List<Block> para(XmlElement p) {
    final blocks = <Block>[];
    final ppr = _kid(p, 'pPr');
    final ps = ppr == null ? null : _kid(ppr, 'pStyle');
    final style = (ps == null ? '' : _attr(ps, 'val') ?? '').toLowerCase();
    final level = RegExp(r'heading\s*(\d)').firstMatch(style)?.group(1);
    final heading = style == 'title' ? 1 : (level == null ? 0 : int.parse(level).clamp(1, 3));
    final bullet = ppr != null && _kid(ppr, 'numPr') != null;
    final runs = <Run>[];
    for (final r in _all(p, 'r')) {
      if (r.ancestors.whereType<XmlElement>().any((e) => e.name.local == 'tbl' && e != p)) continue;
      final rpr = _kid(r, 'rPr');
      final bold = _on(rpr == null ? null : _kid(rpr, 'b')), italic = _on(rpr == null ? null : _kid(rpr, 'i'));
      for (final c in r.children.whereType<XmlElement>()) {
        switch (c.name.local) {
          case 't':
            runs.add(Run(c.innerText, bold: bold, italic: italic));
          case 'tab':
            runs.add(const Run('\t'));
          case 'br':
            if (_attr(c, 'type') == 'page') {
              if (runs.isNotEmpty) blocks.add(ParaBlock(List.of(runs), heading: heading, bullet: bullet));
              runs.clear();
              blocks.add(PageBreakBlock());
            } else {
              runs.add(const Run('\n'));
            }
          case 'drawing' || 'pict':
            for (final blip in [..._all(c, 'blip'), ..._all(c, 'imagedata')]) {
              final id = _attr(blip, 'embed') ?? _attr(blip, 'id');
              final f = id == null ? null : a.findFile(rels[id] ?? '');
              if (f != null) blocks.add(ImageBlock(f.content));
            }
        }
      }
    }
    if (runs.isNotEmpty || blocks.isEmpty) blocks.insert(blocks.whereType<ImageBlock>().isEmpty ? blocks.length : 0, ParaBlock(runs, heading: heading, bullet: bullet));
    return blocks;
  }

  for (final e in body.children.whereType<XmlElement>()) {
    switch (e.name.local) {
      case 'p':
        out.addAll(para(e));
      case 'tbl':
        final rows = [
          for (final tr in _kids(e, 'tr')) [for (final tc in _kids(tr, 'tc')) _all(tc, 'p').map((p) => _all(p, 't').map((t) => t.innerText).join()).where((s) => s.isNotEmpty).join('\n')],
        ];
        if (rows.isNotEmpty) out.add(TableBlock(rows));
      case 'sdt':
        for (final p in _all(e, 'p')) {
          out.addAll(para(p));
        }
    }
  }
  return out;
}

// ------------------------------------------------------------------------------------------------ XLSX

/// "B12" → 1 (0-based column index).
int _col(String ref) {
  var n = 0;
  for (final ch in ref.codeUnits) {
    if (ch < 65 || ch > 90) break;
    n = n * 26 + (ch - 64);
  }
  return n - 1;
}

List<Sheet> readXlsx(Uint8List bytes, {int maxRows = 2000, int maxCols = 40}) {
  final a = _unzip(bytes);
  final wb = _xml(a, 'xl/workbook.xml');
  if (wb == null) throw const PaperlyFailure(FailureKind.unsupportedFile, detail: 'no xl/workbook.xml');
  final rels = _rels(a, 'xl/_rels/workbook.xml.rels', 'xl');
  final shared = [for (final si in _all(_xml(a, 'xl/sharedStrings.xml') ?? XmlDocument(), 'si')) _all(si, 't').map((t) => t.innerText).join()];
  final sheets = <Sheet>[];
  for (final s in _all(wb, 'sheet')) {
    final doc = _xml(a, rels[_relId(s)] ?? '');
    if (doc == null) continue;
    final grid = <int, Map<int, String>>{};
    var truncated = false;
    var maxC = -1;
    for (final row in _all(doc, 'row')) {
      final r = int.tryParse(_attr(row, 'r') ?? '')?.let((v) => v - 1) ?? grid.length;
      if (r >= maxRows) {
        truncated = true;
        break;
      }
      var nextCol = 0;
      for (final c in _kids(row, 'c')) {
        final ref = _attr(c, 'r');
        final col = ref == null ? nextCol : _col(ref);
        nextCol = col + 1;
        if (col >= maxCols) {
          truncated = true;
          continue;
        }
        final type = _attr(c, 't');
        final v = _kid(c, 'v')?.innerText;
        final text = switch (type) {
          's' => v == null ? '' : shared.elementAtOrNull(int.tryParse(v) ?? -1) ?? '',
          'inlineStr' => _all(c, 't').map((t) => t.innerText).join(),
          'b' => v == '1' ? 'TRUE' : 'FALSE',
          _ => v ?? '',
        };
        if (text.isEmpty) continue;
        (grid[r] ??= {})[col] = text;
        if (col > maxC) maxC = col;
      }
    }
    if (grid.isEmpty) {
      sheets.add(Sheet(_attr(s, 'name') ?? 'Sheet', const []));
      continue;
    }
    final lastRow = grid.keys.reduce((a, b) => a > b ? a : b);
    final rows = [
      for (var r = 0; r <= lastRow; r++) [for (var c = 0; c <= maxC; c++) grid[r]?[c] ?? ''],
    ];
    sheets.add(Sheet(_attr(s, 'name') ?? 'Sheet', rows, truncated: truncated));
  }
  return sheets;
}

extension _Let<T> on T {
  R let<R>(R Function(T) f) => f(this);
}

// ------------------------------------------------------------------------------------------------ PPTX

List<Slide> readPptx(Uint8List bytes) {
  final a = _unzip(bytes);
  final pres = _xml(a, 'ppt/presentation.xml');
  if (pres == null) throw const PaperlyFailure(FailureKind.unsupportedFile, detail: 'no ppt/presentation.xml');
  final rels = _rels(a, 'ppt/_rels/presentation.xml.rels', 'ppt');
  final out = <Slide>[];
  for (final id in _all(pres, 'sldId')) {
    final path = rels[_relId(id)];
    final slide = path == null ? null : _xml(a, path);
    if (slide == null) continue;
    final dir = path!.substring(0, path.lastIndexOf('/'));
    final name = path.substring(path.lastIndexOf('/') + 1);
    final srels = _rels(a, '$dir/_rels/$name.rels', dir);
    String? title;
    final paras = <String>[];
    for (final sp in _all(slide, 'sp')) {
      final ph = _all(sp, 'ph').firstOrNull;
      final isTitle = ph != null && const {'title', 'ctrTitle'}.contains(_attr(ph, 'type'));
      final texts = [for (final p in _all(sp, 'p')) _all(p, 't').map((t) => t.innerText).join()].where((t) => t.trim().isNotEmpty).toList();
      if (texts.isEmpty) continue;
      if (isTitle && title == null) {
        title = texts.join(' ');
      } else {
        paras.addAll(texts);
      }
    }
    // Tables on slides: one line per row.
    for (final tbl in _all(slide, 'tbl')) {
      for (final tr in _all(tbl, 'tr')) {
        paras.add([for (final tc in _kids(tr, 'tc')) _all(tc, 't').map((t) => t.innerText).join()].join(' | '));
      }
    }
    final images = <Uint8List>[
      for (final blip in _all(slide, 'blip'))
        if (a.findFile(srels[_attr(blip, 'embed')] ?? '') case final f?) f.content,
    ];
    out.add(Slide(title: title, paragraphs: paras, images: images));
  }
  return out;
}

// ------------------------------------------------------------------------------------------------ writers

String _esc(String s) => s.replaceAll('&', '&amp;').replaceAll('<', '&lt;').replaceAll('>', '&gt;').replaceAll('"', '&quot;').replaceAll(RegExp(r'[\x00-\x08\x0B\x0C\x0E-\x1F]'), '');

Uint8List _zip(Map<String, Object> files) {
  final a = Archive();
  for (final e in files.entries) {
    a.add(e.value is String ? ArchiveFile.string(e.key, e.value as String) : ArchiveFile.bytes(e.key, e.value as List<int>));
  }
  return ZipEncoder().encodeBytes(a);
}

const _xmlHead = '<?xml version="1.0" encoding="UTF-8" standalone="yes"?>\n';
const _rtlRe = r'[֐-ࣿיִ-﷿ﹰ-﻿]';

/// DOCX from text: one list of paragraphs per source page, separated by page breaks. RTL paragraphs are marked.
Uint8List writeDocx(List<List<String>> pages, {String title = ''}) {
  final rtl = RegExp(_rtlRe);
  final body = StringBuffer();
  for (final (i, page) in pages.indexed) {
    if (i > 0) body.write('<w:p><w:r><w:br w:type="page"/></w:r></w:p>');
    for (final para in page) {
      final isRtl = rtl.hasMatch(para);
      body
        ..write('<w:p>')
        ..write(isRtl ? '<w:pPr><w:bidi/></w:pPr>' : '')
        ..write('<w:r>${isRtl ? '<w:rPr><w:rtl/></w:rPr>' : ''}<w:t xml:space="preserve">${_esc(para)}</w:t></w:r></w:p>');
    }
  }
  return _zip({
    '[Content_Types].xml':
        '$_xmlHead<Types xmlns="http://schemas.openxmlformats.org/package/2006/content-types"><Default Extension="rels" ContentType="application/vnd.openxmlformats-package.relationships+xml"/><Default Extension="xml" ContentType="application/xml"/><Override PartName="/word/document.xml" ContentType="application/vnd.openxmlformats-officedocument.wordprocessingml.document.main+xml"/><Override PartName="/docProps/core.xml" ContentType="application/vnd.openxmlformats-package.core-properties+xml"/></Types>',
    '_rels/.rels':
        '$_xmlHead<Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships"><Relationship Id="rId1" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/officeDocument" Target="word/document.xml"/><Relationship Id="rId2" Type="http://schemas.openxmlformats.org/package/2006/relationships/metadata/core-properties" Target="docProps/core.xml"/></Relationships>',
    'docProps/core.xml':
        '$_xmlHead<cp:coreProperties xmlns:cp="http://schemas.openxmlformats.org/package/2006/metadata/core-properties" xmlns:dc="http://purl.org/dc/elements/1.1/"><dc:title>${_esc(title)}</dc:title><dc:creator>Paperly</dc:creator></cp:coreProperties>',
    'word/document.xml':
        '$_xmlHead<w:document xmlns:w="http://schemas.openxmlformats.org/wordprocessingml/2006/main"><w:body>$body<w:sectPr><w:pgSz w:w="11906" w:h="16838"/><w:pgMar w:top="1134" w:right="1134" w:bottom="1134" w:left="1134" w:header="709" w:footer="709" w:gutter="0"/></w:sectPr></w:body></w:document>',
  });
}

String _colName(int i) {
  var n = i + 1, s = '';
  while (n > 0) {
    final m = (n - 1) % 26;
    s = String.fromCharCode(65 + m) + s;
    n = (n - 1) ~/ 26;
  }
  return s;
}

/// XLSX with one worksheet per [Sheet]. Numbers that look like plain numbers are stored as numbers.
Uint8List writeXlsx(List<Sheet> sheets) {
  final used = <String>{};
  String safeName(String n, int i) {
    var s = n.replaceAll(RegExp(r'[\[\]:*?/\\]'), ' ').trim();
    if (s.isEmpty) s = 'Sheet ${i + 1}';
    if (s.length > 31) s = s.substring(0, 31);
    var candidate = s;
    for (var k = 2; used.contains(candidate.toLowerCase()); k++) {
      candidate = '${s.substring(0, s.length.clamp(0, 27))} ($k)';
    }
    used.add(candidate.toLowerCase());
    return candidate;
  }

  final num = RegExp(r'^-?\d+(\.\d+)?$');
  final files = <String, Object>{};
  final names = [for (final (i, s) in sheets.indexed) safeName(s.name, i)];
  for (final (i, s) in sheets.indexed) {
    final rows = StringBuffer();
    for (final (r, row) in s.rows.indexed) {
      rows.write('<row r="${r + 1}">');
      for (final (c, v) in row.indexed) {
        if (v.isEmpty) continue;
        final ref = '${_colName(c)}${r + 1}';
        rows.write(num.hasMatch(v) ? '<c r="$ref"><v>$v</v></c>' : '<c r="$ref" t="inlineStr"><is><t xml:space="preserve">${_esc(v)}</t></is></c>');
      }
      rows.write('</row>');
    }
    files['xl/worksheets/sheet${i + 1}.xml'] = '$_xmlHead<worksheet xmlns="http://schemas.openxmlformats.org/spreadsheetml/2006/main"><sheetData>$rows</sheetData></worksheet>';
  }
  files['[Content_Types].xml'] =
      '$_xmlHead<Types xmlns="http://schemas.openxmlformats.org/package/2006/content-types"><Default Extension="rels" ContentType="application/vnd.openxmlformats-package.relationships+xml"/><Default Extension="xml" ContentType="application/xml"/><Override PartName="/xl/workbook.xml" ContentType="application/vnd.openxmlformats-officedocument.spreadsheetml.sheet.main+xml"/><Override PartName="/xl/styles.xml" ContentType="application/vnd.openxmlformats-officedocument.spreadsheetml.styles+xml"/>${[for (var i = 0; i < sheets.length; i++) '<Override PartName="/xl/worksheets/sheet${i + 1}.xml" ContentType="application/vnd.openxmlformats-officedocument.spreadsheetml.worksheet+xml"/>'].join()}</Types>';
  files['_rels/.rels'] =
      '$_xmlHead<Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships"><Relationship Id="rId1" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/officeDocument" Target="xl/workbook.xml"/></Relationships>';
  files['xl/workbook.xml'] =
      '$_xmlHead<workbook xmlns="http://schemas.openxmlformats.org/spreadsheetml/2006/main" xmlns:r="http://schemas.openxmlformats.org/officeDocument/2006/relationships"><sheets>${[for (var i = 0; i < sheets.length; i++) '<sheet name="${_esc(names[i])}" sheetId="${i + 1}" r:id="rId${i + 1}"/>'].join()}</sheets></workbook>';
  files['xl/_rels/workbook.xml.rels'] =
      '$_xmlHead<Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships">${[for (var i = 0; i < sheets.length; i++) '<Relationship Id="rId${i + 1}" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/worksheet" Target="worksheets/sheet${i + 1}.xml"/>'].join()}<Relationship Id="rId${sheets.length + 1}" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/styles" Target="styles.xml"/></Relationships>';
  files['xl/styles.xml'] =
      '$_xmlHead<styleSheet xmlns="http://schemas.openxmlformats.org/spreadsheetml/2006/main"><fonts count="1"><font><sz val="11"/><name val="Calibri"/></font></fonts><fills count="2"><fill><patternFill patternType="none"/></fill><fill><patternFill patternType="gray125"/></fill></fills><borders count="1"><border><left/><right/><top/><bottom/><diagonal/></border></borders><cellStyleXfs count="1"><xf numFmtId="0" fontId="0" fillId="0" borderId="0"/></cellStyleXfs><cellXfs count="1"><xf numFmtId="0" fontId="0" fillId="0" borderId="0" xfId="0"/></cellXfs><cellStyles count="1"><cellStyle name="Normal" xfId="0" builtinId="0"/></cellStyles></styleSheet>';
  return _zip(files);
}

/// PPTX with one full-bleed picture slide per image (PNG). Slides aren't editable text: the UI says so.
Uint8List writePptx(List<({Uint8List png, int width, int height})> pages) {
  const emuPerPx = 9525;
  // Slide size from the first page (points → EMU via a 96-dpi pixel basis), clamped to PowerPoint limits.
  final first = pages.first;
  final cx = (first.width * emuPerPx).clamp(914400, 51206400), cy = (first.height * emuPerPx).clamp(914400, 51206400);
  const ns =
      'xmlns:a="http://schemas.openxmlformats.org/drawingml/2006/main" xmlns:r="http://schemas.openxmlformats.org/officeDocument/2006/relationships" xmlns:p="http://schemas.openxmlformats.org/presentationml/2006/main"';
  const relNs = 'xmlns="http://schemas.openxmlformats.org/package/2006/relationships"';
  const rt = 'http://schemas.openxmlformats.org/officeDocument/2006/relationships';
  final files = <String, Object>{};
  final n = pages.length;
  files['[Content_Types].xml'] =
      '$_xmlHead<Types xmlns="http://schemas.openxmlformats.org/package/2006/content-types">'
      '<Default Extension="rels" ContentType="application/vnd.openxmlformats-package.relationships+xml"/><Default Extension="xml" ContentType="application/xml"/><Default Extension="png" ContentType="image/png"/>'
      '<Override PartName="/ppt/presentation.xml" ContentType="application/vnd.openxmlformats-officedocument.presentationml.presentation.main+xml"/>'
      '<Override PartName="/ppt/slideMasters/slideMaster1.xml" ContentType="application/vnd.openxmlformats-officedocument.presentationml.slideMaster+xml"/>'
      '<Override PartName="/ppt/slideLayouts/slideLayout1.xml" ContentType="application/vnd.openxmlformats-officedocument.presentationml.slideLayout+xml"/>'
      '<Override PartName="/ppt/theme/theme1.xml" ContentType="application/vnd.openxmlformats-officedocument.theme+xml"/>'
      '${[for (var i = 1; i <= n; i++) '<Override PartName="/ppt/slides/slide$i.xml" ContentType="application/vnd.openxmlformats-officedocument.presentationml.slide+xml"/>'].join()}</Types>';
  files['_rels/.rels'] = '$_xmlHead<Relationships $relNs><Relationship Id="rId1" Type="$rt/officeDocument" Target="ppt/presentation.xml"/></Relationships>';
  files['ppt/presentation.xml'] =
      '$_xmlHead<p:presentation $ns><p:sldMasterIdLst><p:sldMasterId id="2147483648" r:id="rId1"/></p:sldMasterIdLst>'
      '<p:sldIdLst>${[for (var i = 1; i <= n; i++) '<p:sldId id="${255 + i}" r:id="rId${i + 1}"/>'].join()}</p:sldIdLst>'
      '<p:sldSz cx="$cx" cy="$cy"/><p:notesSz cx="6858000" cy="9144000"/></p:presentation>';
  files['ppt/_rels/presentation.xml.rels'] =
      '$_xmlHead<Relationships $relNs><Relationship Id="rId1" Type="$rt/slideMaster" Target="slideMasters/slideMaster1.xml"/>'
      '${[for (var i = 1; i <= n; i++) '<Relationship Id="rId${i + 1}" Type="$rt/slide" Target="slides/slide$i.xml"/>'].join()}'
      '<Relationship Id="rId${n + 2}" Type="$rt/theme" Target="theme/theme1.xml"/></Relationships>';
  const emptyTree = '<p:cSld><p:spTree><p:nvGrpSpPr><p:cNvPr id="1" name=""/><p:cNvGrpSpPr/><p:nvPr/></p:nvGrpSpPr><p:grpSpPr/></p:spTree></p:cSld>';
  files['ppt/slideMasters/slideMaster1.xml'] =
      '$_xmlHead<p:sldMaster $ns>$emptyTree'
      '<p:clrMap bg1="lt1" tx1="dk1" bg2="lt2" tx2="dk2" accent1="accent1" accent2="accent2" accent3="accent3" accent4="accent4" accent5="accent5" accent6="accent6" hlink="hlink" folHlink="folHlink"/>'
      '<p:sldLayoutIdLst><p:sldLayoutId id="2147483649" r:id="rId1"/></p:sldLayoutIdLst></p:sldMaster>';
  files['ppt/slideMasters/_rels/slideMaster1.xml.rels'] =
      '$_xmlHead<Relationships $relNs><Relationship Id="rId1" Type="$rt/slideLayout" Target="../slideLayouts/slideLayout1.xml"/><Relationship Id="rId2" Type="$rt/theme" Target="../theme/theme1.xml"/></Relationships>';
  files['ppt/slideLayouts/slideLayout1.xml'] = '$_xmlHead<p:sldLayout $ns type="blank" preserve="1">$emptyTree<p:clrMapOvr><a:masterClrMapping/></p:clrMapOvr></p:sldLayout>';
  files['ppt/slideLayouts/_rels/slideLayout1.xml.rels'] = '$_xmlHead<Relationships $relNs><Relationship Id="rId1" Type="$rt/slideMaster" Target="../slideMasters/slideMaster1.xml"/></Relationships>';
  files['ppt/theme/theme1.xml'] =
      '$_xmlHead<a:theme xmlns:a="http://schemas.openxmlformats.org/drawingml/2006/main" name="Paperly"><a:themeElements>'
      '<a:clrScheme name="Paperly"><a:dk1><a:srgbClr val="000000"/></a:dk1><a:lt1><a:srgbClr val="FFFFFF"/></a:lt1><a:dk2><a:srgbClr val="1F2937"/></a:dk2><a:lt2><a:srgbClr val="F3F4F6"/></a:lt2>'
      '<a:accent1><a:srgbClr val="4F46E5"/></a:accent1><a:accent2><a:srgbClr val="7C6EE6"/></a:accent2><a:accent3><a:srgbClr val="0E9F6E"/></a:accent3><a:accent4><a:srgbClr val="EA7A20"/></a:accent4><a:accent5><a:srgbClr val="DC2626"/></a:accent5><a:accent6><a:srgbClr val="0891B2"/></a:accent6>'
      '<a:hlink><a:srgbClr val="2563EB"/></a:hlink><a:folHlink><a:srgbClr val="7C3AED"/></a:folHlink></a:clrScheme>'
      '<a:fontScheme name="Paperly"><a:majorFont><a:latin typeface="Calibri"/><a:ea typeface=""/><a:cs typeface=""/></a:majorFont><a:minorFont><a:latin typeface="Calibri"/><a:ea typeface=""/><a:cs typeface=""/></a:minorFont></a:fontScheme>'
      '<a:fmtScheme name="Paperly"><a:fillStyleLst><a:solidFill><a:schemeClr val="phClr"/></a:solidFill><a:solidFill><a:schemeClr val="phClr"/></a:solidFill><a:solidFill><a:schemeClr val="phClr"/></a:solidFill></a:fillStyleLst>'
      '<a:lnStyleLst><a:ln w="9525"><a:solidFill><a:schemeClr val="phClr"/></a:solidFill></a:ln><a:ln w="25400"><a:solidFill><a:schemeClr val="phClr"/></a:solidFill></a:ln><a:ln w="38100"><a:solidFill><a:schemeClr val="phClr"/></a:solidFill></a:ln></a:lnStyleLst>'
      '<a:effectStyleLst><a:effectStyle><a:effectLst/></a:effectStyle><a:effectStyle><a:effectLst/></a:effectStyle><a:effectStyle><a:effectLst/></a:effectStyle></a:effectStyleLst>'
      '<a:bgFillStyleLst><a:solidFill><a:schemeClr val="phClr"/></a:solidFill><a:solidFill><a:schemeClr val="phClr"/></a:solidFill><a:solidFill><a:schemeClr val="phClr"/></a:solidFill></a:bgFillStyleLst></a:fmtScheme>'
      '</a:themeElements></a:theme>';
  for (var i = 1; i <= n; i++) {
    files['ppt/media/page$i.png'] = pages[i - 1].png;
    files['ppt/slides/slide$i.xml'] =
        '$_xmlHead<p:sld $ns><p:cSld><p:spTree><p:nvGrpSpPr><p:cNvPr id="1" name=""/><p:cNvGrpSpPr/><p:nvPr/></p:nvGrpSpPr><p:grpSpPr/>'
        '<p:pic><p:nvPicPr><p:cNvPr id="2" name="Page $i"/><p:cNvPicPr><a:picLocks noChangeAspect="1"/></p:cNvPicPr><p:nvPr/></p:nvPicPr>'
        '<p:blipFill><a:blip r:embed="rId2"/><a:stretch><a:fillRect/></a:stretch></p:blipFill>'
        '<p:spPr><a:xfrm><a:off x="0" y="0"/><a:ext cx="$cx" cy="$cy"/></a:xfrm><a:prstGeom prst="rect"><a:avLst/></a:prstGeom></p:spPr></p:pic>'
        '</p:spTree></p:cSld><p:clrMapOvr><a:masterClrMapping/></p:clrMapOvr></p:sld>';
    files['ppt/slides/_rels/slide$i.xml.rels'] =
        '$_xmlHead<Relationships $relNs><Relationship Id="rId1" Type="$rt/slideLayout" Target="../slideLayouts/slideLayout1.xml"/><Relationship Id="rId2" Type="$rt/image" Target="../media/page$i.png"/></Relationships>';
  }
  return _zip(files);
}

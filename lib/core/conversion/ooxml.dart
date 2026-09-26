import 'dart:convert';
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:archive/archive.dart';
import 'package:xml/xml.dart';

import '../errors/paperly_failure.dart';
import 'pdf_layout.dart';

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

const _rt = 'http://schemas.openxmlformats.org/officeDocument/2006/relationships';
String _twip(double pt) => (pt * 20).round().toString();
String _hex(int argb) => (argb & 0xFFFFFF).toRadixString(16).padLeft(6, '0').toUpperCase();

/// Editable Word document from a PDF's recovered layout: one Word page per PDF page (page size and margins kept,
/// a new section when the size changes), paragraphs with their fonts, sizes, weight, colour, alignment, indent,
/// spacing and line pitch, tables, pictures in place, and the repeated header/footer lines as a real Word header
/// and footer (page numbers as PAGE / NUMPAGES fields). Text stays text: it can be edited, reflows and is found
/// by search. Element order follows the WordprocessingML schema so Word opens it without repair.
Uint8List writeLayoutDocx(
  List<LayoutPage> pages, {
  List<LayoutParagraph> header = const [],
  List<LayoutParagraph> footer = const [],
  double headerDistance = 24,
  double footerDistance = 24,
  String title = '',
}) {
  final rtl = RegExp(_rtlRe);
  final files = <String, Object>{};
  final rels = StringBuffer();
  var pictures = 0;

  String run(StyledRun r) {
    final f = _esc(r.font);
    final pr =
        '<w:rPr><w:rFonts w:ascii="$f" w:hAnsi="$f" w:cs="$f"/>${r.bold ? '<w:b/><w:bCs/>' : ''}${r.italic ? '<w:i/><w:iCs/>' : ''}'
        '${(r.argb & 0xFFFFFF) != 0 ? '<w:color w:val="${_hex(r.argb)}"/>' : ''}<w:sz w:val="${(r.size * 2).round().clamp(2, 3276)}"/><w:szCs w:val="${(r.size * 2).round().clamp(2, 3276)}"/>'
        '${rtl.hasMatch(r.text) ? '<w:rtl/>' : ''}</w:rPr>';
    if (r.field != null) return '<w:fldSimple w:instr=" ${r.field} "><w:r>$pr<w:t>${_esc(r.text)}</w:t></w:r></w:fldSimple>';
    final parts = r.text.split('\t');
    return '<w:r>$pr${[for (final (i, t) in parts.indexed) '${i > 0 ? '<w:tab/>' : ''}${t.isEmpty ? '' : '<w:t xml:space="preserve">${_esc(t)}</w:t>'}'].join()}</w:r>';
  }

  // Transitional WordprocessingML: in a right-to-left paragraph "left" is its start side.
  String jc(ParaAlign a, bool isRtl) => switch (a) {
    ParaAlign.center => 'center',
    ParaAlign.justify => 'both',
    ParaAlign.right => isRtl ? 'left' : 'right',
    ParaAlign.left => isRtl ? 'right' : 'left',
  };

  String para(LayoutParagraph p, double before) {
    final spacing = '<w:spacing w:before="${_twip(before)}" w:after="0"${p.lineSpacing > 0 ? ' w:line="${_twip(p.lineSpacing)}" w:lineRule="exact"' : ''}/>';
    final ind = p.indent > 0 ? '<w:ind w:${p.rtl ? 'right' : 'left'}="${_twip(p.indent)}"/>' : '';
    return '<w:p><w:pPr>${p.rtl ? '<w:bidi/>' : ''}$spacing$ind<w:jc w:val="${jc(p.align, p.rtl)}"/></w:pPr>${p.runs.map(run).join()}</w:p>';
  }

  String table(LayoutTable t, LayoutPage page) {
    final cols = t.rows.map((r) => r.length).reduce(math.max);
    final lens = [for (var c = 0; c < cols; c++) t.rows.map((r) => c < r.length ? r[c].length : 0).reduce(math.max).clamp(3, 60)];
    final total = lens.reduce((a, b) => a + b);
    final width = t.box.width.clamp(72.0, page.width - page.left - page.right);
    final widths = [for (final l in lens) width * l / total];
    const edges = ['top', 'left', 'bottom', 'right', 'insideH', 'insideV'];
    final borders = t.borders ? '<w:tblBorders>${edges.map((e) => '<w:$e w:val="single" w:sz="4" w:space="0" w:color="8C8C8C"/>').join()}</w:tblBorders>' : '';
    final rows = StringBuffer();
    for (final (ri, r) in t.rows.indexed) {
      rows.write('<w:tr>');
      for (var c = 0; c < cols; c++) {
        final cell = c < r.length ? r[c] : '';
        rows.write(
          '<w:tc><w:tcPr><w:tcW w:w="${_twip(widths[c])}" w:type="dxa"/></w:tcPr><w:p><w:pPr><w:spacing w:before="0" w:after="0"/></w:pPr>'
          '${cell.isEmpty ? '' : run(StyledRun(cell, size: t.size, font: t.font, bold: ri == 0 && t.boldHeader))}</w:p></w:tc>',
        );
      }
      rows.write('</w:tr>');
    }
    // An empty, tiny paragraph after it: Word needs one between two tables and before a section end.
    return '<w:tbl><w:tblPr><w:tblW w:w="${_twip(width)}" w:type="dxa"/><w:tblInd w:w="${_twip(math.max(0, t.box.left - page.left))}" w:type="dxa"/>$borders<w:tblLayout w:type="fixed"/></w:tblPr>'
        '<w:tblGrid>${widths.map((w) => '<w:gridCol w:w="${_twip(w)}"/>').join()}</w:tblGrid>$rows</w:tbl>'
        '<w:p><w:pPr><w:spacing w:before="0" w:after="0" w:line="20" w:lineRule="exact"/></w:pPr></w:p>';
  }

  String picture(LayoutImage im, double before, LayoutPage page) {
    final n = ++pictures;
    files['word/media/image$n.png'] = im.png;
    rels.write('<Relationship Id="rIdImg$n" Type="$_rt/image" Target="media/image$n.png"/>');
    final maxW = page.width - page.left - page.right;
    var w = im.box.width, h = im.box.height;
    if (w > maxW) {
      h *= maxW / w;
      w = maxW;
    }
    final cx = (w * 12700).round(), cy = (h * 12700).round();
    final centred = (im.box.center.dx - page.width / 2).abs() < page.width * .08;
    final ind = centred ? '' : '<w:ind w:left="${_twip(math.max(0, im.box.left - page.left))}"/>';
    return '<w:p><w:pPr><w:spacing w:before="${_twip(before)}" w:after="0"/>$ind<w:jc w:val="${centred ? 'center' : 'left'}"/></w:pPr><w:r><w:drawing>'
        '<wp:inline distT="0" distB="0" distL="0" distR="0"><wp:extent cx="$cx" cy="$cy"/><wp:effectExtent l="0" t="0" r="0" b="0"/><wp:docPr id="$n" name="Picture $n"/>'
        '<wp:cNvGraphicFramePr><a:graphicFrameLocks noChangeAspect="1"/></wp:cNvGraphicFramePr><a:graphic><a:graphicData uri="http://schemas.openxmlformats.org/drawingml/2006/picture">'
        '<pic:pic><pic:nvPicPr><pic:cNvPr id="$n" name="image$n.png"/><pic:cNvPicPr/></pic:nvPicPr><pic:blipFill><a:blip r:embed="rIdImg$n"/><a:stretch><a:fillRect/></a:stretch></pic:blipFill>'
        '<pic:spPr><a:xfrm><a:off x="0" y="0"/><a:ext cx="$cx" cy="$cy"/></a:xfrm><a:prstGeom prst="rect"><a:avLst/></a:prstGeom></pic:spPr></pic:pic>'
        '</a:graphicData></a:graphic></wp:inline></w:drawing></w:r></w:p>';
  }

  String sectPr(LayoutPage p) =>
      '<w:sectPr>${header.isNotEmpty ? '<w:headerReference w:type="default" r:id="rIdHdr"/>' : ''}${footer.isNotEmpty ? '<w:footerReference w:type="default" r:id="rIdFtr"/>' : ''}'
      '<w:pgSz w:w="${_twip(p.width)}" w:h="${_twip(p.height)}"${p.width > p.height ? ' w:orient="landscape"' : ''}/>'
      '<w:pgMar w:top="${_twip(p.top)}" w:right="${_twip(p.right)}" w:bottom="${_twip(p.bottom)}" w:left="${_twip(p.left)}" w:header="${_twip(headerDistance)}" w:footer="${_twip(footerDistance)}" w:gutter="0"/></w:sectPr>';

  bool sameSize(LayoutPage a, LayoutPage b) => (a.width - b.width).abs() < 1 && (a.height - b.height).abs() < 1;
  final sectionOf = <LayoutPage, LayoutPage>{};
  for (var i = 0; i < pages.length;) {
    var j = i + 1;
    while (j < pages.length && sameSize(pages[i], pages[j])) {
      j++;
    }
    final sect = pages.sublist(i, j);
    final top = sect.map((p) => p.top).reduce(math.min);
    final merged = LayoutPage(
      pages[i].width,
      pages[i].height,
      const [],
      const [],
      left: sect.map((p) => p.left).reduce(math.min),
      right: sect.map((p) => p.right).reduce(math.min),
      top: top,
      bottom: math.min(sect.map((p) => p.bottom).reduce(math.min), math.max(top, 72.0)),
    );
    for (final p in sect) {
      sectionOf[p] = merged;
    }
    i = j;
  }
  final body = StringBuffer();
  var sectionStart = pages.isEmpty ? null : pages.first;
  for (final (i, pg) in pages.indexed) {
    if (i > 0) {
      if (sameSize(pages[i - 1], pg)) {
        body.write('<w:p><w:r><w:br w:type="page"/></w:r></w:p>');
      } else {
        body.write('<w:p><w:pPr>${sectPr(sectionOf[sectionStart!]!)}</w:pPr></w:p>'); // section break: the next page has another size
        sectionStart = pg;
      }
    }
    var prevBottom = pg.top;
    for (final b in pg.blocks) {
      // PDF spacing, slightly tightened so Word's own line heights don't push content onto the next page.
      final before = ((b.box.top - prevBottom) * .85 - (b is LayoutParagraph ? b.size * .2 : 0)).clamp(0.0, 72.0);
      body.write(switch (b) {
        LayoutParagraph() => para(b, before),
        LayoutTable() => table(b, pg),
        LayoutImage() => picture(b, before, pg),
      });
      prevBottom = math.max(prevBottom, b.box.bottom);
    }
  }
  if (pages.isEmpty) body.write('<w:p/>');
  const ns =
      'xmlns:w="http://schemas.openxmlformats.org/wordprocessingml/2006/main" xmlns:r="$_rt" '
      'xmlns:wp="http://schemas.openxmlformats.org/drawingml/2006/wordprocessingDrawing" xmlns:a="http://schemas.openxmlformats.org/drawingml/2006/main" '
      'xmlns:pic="http://schemas.openxmlformats.org/drawingml/2006/picture"';
  files['word/document.xml'] = '$_xmlHead<w:document $ns><w:body>$body${pages.isEmpty ? '' : sectPr(sectionOf[sectionStart!]!)}</w:body></w:document>';
  if (header.isNotEmpty) {
    files['word/header1.xml'] = '$_xmlHead<w:hdr $ns>${header.map((p) => para(p, 0)).join()}</w:hdr>';
    rels.write('<Relationship Id="rIdHdr" Type="$_rt/header" Target="header1.xml"/>');
  }
  if (footer.isNotEmpty) {
    files['word/footer1.xml'] = '$_xmlHead<w:ftr $ns>${footer.map((p) => para(p, 0)).join()}</w:ftr>';
    rels.write('<Relationship Id="rIdFtr" Type="$_rt/footer" Target="footer1.xml"/>');
  }
  files['word/_rels/document.xml.rels'] = '$_xmlHead<Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships">$rels</Relationships>';
  files['[Content_Types].xml'] =
      '$_xmlHead<Types xmlns="http://schemas.openxmlformats.org/package/2006/content-types"><Default Extension="rels" ContentType="application/vnd.openxmlformats-package.relationships+xml"/><Default Extension="xml" ContentType="application/xml"/><Default Extension="png" ContentType="image/png"/>'
      '<Override PartName="/word/document.xml" ContentType="application/vnd.openxmlformats-officedocument.wordprocessingml.document.main+xml"/>'
      '${header.isNotEmpty ? '<Override PartName="/word/header1.xml" ContentType="application/vnd.openxmlformats-officedocument.wordprocessingml.header+xml"/>' : ''}'
      '${footer.isNotEmpty ? '<Override PartName="/word/footer1.xml" ContentType="application/vnd.openxmlformats-officedocument.wordprocessingml.footer+xml"/>' : ''}'
      '<Override PartName="/docProps/core.xml" ContentType="application/vnd.openxmlformats-package.core-properties+xml"/></Types>';
  files['_rels/.rels'] =
      '$_xmlHead<Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships"><Relationship Id="rId1" Type="$_rt/officeDocument" Target="word/document.xml"/><Relationship Id="rId2" Type="http://schemas.openxmlformats.org/package/2006/relationships/metadata/core-properties" Target="docProps/core.xml"/></Relationships>';
  files['docProps/core.xml'] =
      '$_xmlHead<cp:coreProperties xmlns:cp="http://schemas.openxmlformats.org/package/2006/metadata/core-properties" xmlns:dc="http://purl.org/dc/elements/1.1/"><dc:title>${_esc(title)}</dc:title><dc:creator>Paperly</dc:creator></cp:coreProperties>';
  return _zip(files);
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

/// A spreadsheet number for a table cell, or null when it's text: "1234", "-5.5", "1,234.50", "\$ 12.00", "12 €".
/// Only unambiguous forms are converted (a comma is a thousands separator only in groups of three before a dot or
/// the end), so codes like "007" or "1,5" stay text.
String? cellNumber(String v) {
  final t = v.trim().replaceAll(RegExp(r'^[\$€£¥]\s?|\s?[\$€£¥]$'), '');
  if (RegExp(r'^0\d').hasMatch(t)) return null;
  if (RegExp(r'^-?\d+(\.\d+)?$').hasMatch(t)) return t;
  if (RegExp(r'^-?\d{1,3}(,\d{3})+(\.\d+)?$').hasMatch(t)) return t.replaceAll(',', '');
  return null;
}

/// XLSX with one worksheet per [Sheet]; amounts are stored as numbers, columns sized to their content.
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


  final files = <String, Object>{};
  final names = [for (final (i, s) in sheets.indexed) safeName(s.name, i)];
  for (final (i, s) in sheets.indexed) {
    final rows = StringBuffer();
    for (final (r, row) in s.rows.indexed) {
      rows.write('<row r="${r + 1}">');
      for (final (c, v) in row.indexed) {
        if (v.isEmpty) continue;
        final ref = '${_colName(c)}${r + 1}';
        final n = cellNumber(v);
        rows.write(n != null ? '<c r="$ref"><v>$n</v></c>' : '<c r="$ref" t="inlineStr"><is><t xml:space="preserve">${_esc(v)}</t></is></c>');
      }
      rows.write('</row>');
    }
    final widths = <int, int>{};
    for (final row in s.rows) {
      for (final (c, v) in row.indexed) {
        widths[c] = math.max(widths[c] ?? 0, v.length);
      }
    }
    final cols = widths.isEmpty ? '' : '<cols>${[for (final e in widths.entries) '<col min="${e.key + 1}" max="${e.key + 1}" width="${(e.value + 2).clamp(6, 60)}" customWidth="1"/>'].join()}</cols>';
    files['xl/worksheets/sheet${i + 1}.xml'] = '$_xmlHead<worksheet xmlns="http://schemas.openxmlformats.org/spreadsheetml/2006/main">$cols<sheetData>$rows</sheetData></worksheet>';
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

/// A PowerPoint slide made from a PDF page: [background] is the page drawn without its text (pictures, shapes and
/// colours stay exactly as they were), and [page]'s lines become editable text boxes at their places, in their fonts,
/// sizes, weight and colour. A scanned page ([page] has no lines) is its picture only.
typedef PptxPage = ({LayoutPage page, Uint8List background, bool jpeg});

/// PPTX with one slide per PDF page. The slide size is the first page's; other pages are scaled to fit.
Uint8List writeLayoutPptx(List<PptxPage> pages) {
  const emu = 12700; // per point
  final first = pages.first.page;
  final cx = (first.width * emu).round().clamp(914400, 51206400), cy = (first.height * emu).round().clamp(914400, 51206400);
  const ns =
      'xmlns:a="http://schemas.openxmlformats.org/drawingml/2006/main" xmlns:r="http://schemas.openxmlformats.org/officeDocument/2006/relationships" xmlns:p="http://schemas.openxmlformats.org/presentationml/2006/main"';
  const relNs = 'xmlns="http://schemas.openxmlformats.org/package/2006/relationships"';
  const rt = 'http://schemas.openxmlformats.org/officeDocument/2006/relationships';
  final files = <String, Object>{};
  final n = pages.length;
  files['[Content_Types].xml'] =
      '$_xmlHead<Types xmlns="http://schemas.openxmlformats.org/package/2006/content-types">'
      '<Default Extension="rels" ContentType="application/vnd.openxmlformats-package.relationships+xml"/><Default Extension="xml" ContentType="application/xml"/><Default Extension="png" ContentType="image/png"/><Default Extension="jpeg" ContentType="image/jpeg"/>'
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
  final rtl = RegExp(_rtlRe);
  for (var i = 1; i <= n; i++) {
    final (:page, :background, :jpeg) = pages[i - 1];
    // Fit this page into the slide (same size for most documents: scale 1, no offset).
    final k = math.min(cx / (page.width * emu), cy / (page.height * emu));
    final ox = (cx - page.width * emu * k) / 2, oy = (cy - page.height * emu * k) / 2;
    int x(double pt) => (ox + pt * emu * k).round();
    int y(double pt) => (oy + pt * emu * k).round();
    int len(double pt) => math.max(emu, (pt * emu * k).round());
    final ext = jpeg ? 'jpeg' : 'png';
    files['ppt/media/page$i.$ext'] = background;
    final shapes = StringBuffer(
      '<p:pic><p:nvPicPr><p:cNvPr id="2" name="Page $i"/><p:cNvPicPr><a:picLocks noChangeAspect="1"/></p:cNvPicPr><p:nvPr/></p:nvPicPr>'
      '<p:blipFill><a:blip r:embed="rId2"/><a:stretch><a:fillRect/></a:stretch></p:blipFill>'
      '<p:spPr><a:xfrm><a:off x="${x(0)}" y="${y(0)}"/><a:ext cx="${len(page.width)}" cy="${len(page.height)}"/></a:xfrm><a:prstGeom prst="rect"><a:avLst/></a:prstGeom></p:spPr></p:pic>',
    );
    for (final (j, l) in page.lines.indexed) {
      final id = j + 3;
      final runs = [
        for (final r in l.runs)
          '<a:r><a:rPr lang="${rtl.hasMatch(r.text) ? 'ar-SA' : 'en-US'}" sz="${(r.size * k * 100).round().clamp(100, 400000)}" b="${r.bold ? 1 : 0}" i="${r.italic ? 1 : 0}" dirty="0">'
              '<a:solidFill><a:srgbClr val="${_hex(r.argb)}"/></a:solidFill><a:latin typeface="${_esc(r.font)}"/><a:cs typeface="${_esc(r.font)}"/></a:rPr>'
              '<a:t>${_esc(r.text.replaceAll('\t', '    '))}</a:t></a:r>',
      ].join();
      shapes.write(
        '<p:sp><p:nvSpPr><p:cNvPr id="$id" name="Text $id"/><p:cNvSpPr txBox="1"/><p:nvPr/></p:nvSpPr>'
        '<p:spPr><a:xfrm><a:off x="${x(l.box.left)}" y="${y(l.box.top)}"/><a:ext cx="${len(l.box.width)}" cy="${len(l.box.height)}"/></a:xfrm><a:prstGeom prst="rect"><a:avLst/></a:prstGeom><a:noFill/></p:spPr>'
        '<p:txBody><a:bodyPr wrap="none" lIns="0" tIns="0" rIns="0" bIns="0" anchor="ctr"><a:noAutofit/></a:bodyPr><a:lstStyle/>'
        '<a:p><a:pPr algn="${l.rtl ? 'r' : 'l'}"${l.rtl ? ' rtl="1"' : ''}/>$runs</a:p></p:txBody></p:sp>',
      );
    }
    files['ppt/slides/slide$i.xml'] =
        '$_xmlHead<p:sld $ns><p:cSld><p:spTree><p:nvGrpSpPr><p:cNvPr id="1" name=""/><p:cNvGrpSpPr/><p:nvPr/></p:nvGrpSpPr><p:grpSpPr/>$shapes'
        '</p:spTree></p:cSld><p:clrMapOvr><a:masterClrMapping/></p:clrMapOvr></p:sld>';
    files['ppt/slides/_rels/slide$i.xml.rels'] =
        '$_xmlHead<Relationships $relNs><Relationship Id="rId1" Type="$rt/slideLayout" Target="../slideLayouts/slideLayout1.xml"/><Relationship Id="rId2" Type="$rt/image" Target="../media/page$i.$ext"/></Relationships>';
  }
  return _zip(files);
}

import 'dart:convert';
import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' show Rect;

import 'package:archive/archive.dart';
import 'package:xml/xml.dart';

import '../errors/pdf_nova_failure.dart';
import 'pdf_layout.dart';

/// Minimal, dependency-light Office Open XML support for on-device conversion: read the *content* of
/// DOCX / XLSX / PPTX (text, headings, lists, tables, images, slides) and write simple DOCX / XLSX / PPTX.
/// This is content conversion, not layout emulation: fonts, exact positions, charts, SmartArt, formulas and
/// animations are not reproduced (the UI labels results "basic layout"; high fidelity goes to PDF NOVA Cloud).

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
  const Sheet(this.name, this.rows, {this.truncated = false, this.bold = const {}});
  final String name;
  final List<List<String>> rows;
  final bool truncated;
  final Set<int> bold; // header rows (0-based), written in bold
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
    throw const PdfNovaFailure(FailureKind.corruptPdf, detail: 'not an OOXML zip');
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
  if (doc == null) throw const PdfNovaFailure(FailureKind.unsupportedFile, detail: 'no word/document.xml');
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
  if (wb == null) throw const PdfNovaFailure(FailureKind.unsupportedFile, detail: 'no xl/workbook.xml');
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
  if (pres == null) throw const PdfNovaFailure(FailureKind.unsupportedFile, detail: 'no ppt/presentation.xml');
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
/// spacing and line pitch, tables on the PDF's own columns, pictures in place, the page's coloured areas, outlines
/// and rules as shapes behind the text, and the repeated header/footer lines as a real Word header and footer (page
/// numbers as PAGE / NUMPAGES fields). Text stays text: it can be edited, reflows and is found by search. Blocks sit
/// at their PDF heights (exact line heights and the gaps between blocks), so what is anchored to the page lines up
/// with the text. Element order follows the WordprocessingML schema so Word opens it without repair.
Uint8List writeLayoutDocx(
  List<LayoutPage> pages, {
  List<LayoutParagraph> header = const [],
  List<LayoutParagraph> footer = const [],
  double headerDistance = 24,
  double footerDistance = 24,
  String title = '',
}) {
  const emu = 12700; // per point
  final rtl = RegExp(_rtlRe);
  final files = <String, Object>{};
  final rels = StringBuffer();
  var pictures = 0, drawings = 0;

  String rPr(StyledRun r, {bool mark = false}) {
    final f = _esc(r.font);
    return '<w:rPr><w:rFonts w:ascii="$f" w:hAnsi="$f" w:cs="$f"/>${r.bold ? '<w:b/><w:bCs/>' : ''}${r.italic ? '<w:i/><w:iCs/>' : ''}'
        '${(r.argb & 0xFFFFFF) != 0 ? '<w:color w:val="${_hex(r.argb)}"/>' : ''}${r.charSpacingPt.abs() >= .15 ? '<w:spacing w:val="${_twip(r.charSpacingPt)}"/>' : ''}'
        '<w:sz w:val="${(r.size * 2).round().clamp(2, 3276)}"/><w:szCs w:val="${(r.size * 2).round().clamp(2, 3276)}"/>'
        '${!mark && rtl.hasMatch(r.text) ? '<w:rtl/>' : ''}</w:rPr>';
  }

  String run(StyledRun r) {
    final pr = rPr(r);
    if (r.field != null) return '<w:fldSimple w:instr=" ${r.field} "><w:r>$pr<w:t>${_esc(r.text)}</w:t></w:r></w:fldSimple>';
    final parts = r.text.split('\t');
    return '<w:r>$pr${[for (final (i, t) in parts.indexed) '${i > 0 ? '<w:tab/>' : ''}${t.isEmpty ? '' : '<w:t xml:space="preserve">${_esc(t)}</w:t>'}'].join()}</w:r>';
  }

  // Lists: one abstract numbering per marker kind (and bullet glyph), one numbering instance per list, so a second
  // numbered list starts again at its own first number.
  final abstractNums = <String, int>{}; // marker key → abstractNumId
  final nums = <String>[]; // <w:num> elements
  String? openList; // key of the list the last paragraph continued
  var expected = 1;
  String numPr(LayoutParagraph p) {
    final kind = p.listKind!;
    final key = kind == ListKind.bullet ? 'bullet${p.listText}' : '${kind.name}${p.listText.replaceAll(RegExp(r'[0-9a-zA-Z]+'), '#')}';
    final abstractId = abstractNums.putIfAbsent(key, () => abstractNums.length);
    if (openList != key || (kind != ListKind.bullet && p.listStart != expected)) {
      nums.add('<w:num w:numId="${nums.length + 1}"><w:abstractNumId w:val="$abstractId"/><w:lvlOverride w:ilvl="0"><w:startOverride w:val="${p.listStart}"/></w:lvlOverride></w:num>');
      openList = key;
    }
    expected = p.listStart + 1;
    return '<w:numPr><w:ilvl w:val="0"/><w:numId w:val="${nums.length}"/></w:numPr>';
  }

  // Transitional WordprocessingML: in a right-to-left paragraph "left" is its start side.
  String jc(ParaAlign a, bool isRtl) => switch (a) {
    ParaAlign.center => 'center',
    ParaAlign.justify => 'both',
    ParaAlign.right => isRtl ? 'left' : 'right',
    ParaAlign.left => isRtl ? 'right' : 'left',
  };

  // A paragraph's exact line height: the PDF's line pitch, or one line with room for its glyphs.
  double lineOf(LayoutParagraph p) => p.lines > 1 && p.lineSpacing > 0 ? math.max(p.lineSpacing, p.size * 1.02) : math.max(p.box.height, p.size * 1.15);

  // [origin]: where the text column starts on the page (tab stops are measured from it).
  String para(LayoutParagraph p, double before, {double shift = 0, bool exact = true, double? origin}) {
    final line = exact ? ' w:line="${_twip(lineOf(p))}" w:lineRule="exact"' : (p.lineSpacing > 0 ? ' w:line="${_twip(p.lineSpacing)}" w:lineRule="exact"' : '');
    final indent = p.indent + (p.rtl ? 0 : shift);
    final list = p.listKind != null && !p.rtl;
    final hanging = list ? ' w:hanging="${_twip(math.min(p.hanging, indent))}"' : '';
    final ind = indent > .5 || list ? '<w:ind w:${p.rtl ? 'right' : 'left'}="${_twip(indent)}"$hanging/>' : '';
    final stops = [
      for (final x in p.tabs)
        if (origin != null && !p.rtl && x - origin > 1) x - origin,
    ];
    final tabs = stops.isEmpty ? '' : '<w:tabs>${(stops.toSet().toList()..sort()).map((x) => '<w:tab w:val="left" w:pos="${_twip(x)}"/>').join()}</w:tabs>';
    // The paragraph mark carries the first run's style: Word draws the list number with it.
    final mark = list && p.runs.isNotEmpty ? rPr(p.runs.first, mark: true) : '';
    if (!list) openList = null;
    return '<w:p><w:pPr><w:widowControl w:val="0"/>${list ? numPr(p) : ''}$tabs${p.rtl ? '<w:bidi/>' : ''}<w:spacing w:before="${_twip(before)}" w:after="0"$line/>$ind'
        '<w:jc w:val="${jc(p.align, p.rtl)}"/>$mark</w:pPr>${p.runs.map(run).join()}</w:p>';
  }

  String spacer(double h) => '<w:p><w:pPr><w:spacing w:before="0" w:after="0" w:line="${_twip(math.max(1, h))}" w:lineRule="exact"/></w:pPr></w:p>';

  // Each row ends where its text ends in the PDF; its cells are bottom-aligned, so the text sits on the same line
  // whatever the spacing between rows.
  ({double top, List<double> heights}) rowsOf(LayoutTable t) {
    final n = t.rows.length, y = t.rowY, h = t.rowH;
    if (y.length != n || h.length != n || n == 0) return (top: t.box.top, heights: [for (final _ in t.rows) t.size * 1.4]);
    final edges = [y.first - h.first / 2, for (var r = 0; r < n; r++) y[r] + h[r] / 2];
    return (top: edges.first, heights: [for (var r = 0; r < n; r++) math.max(1.0, edges[r + 1] - edges[r])]);
  }

  StyledRun? styleOf(LayoutTable t, int r, int c) => r < t.styles.length && c < t.styles[r].length ? t.styles[r][c] : null;

  // The left edge of [t]'s cells on the page.
  double tableLeft(LayoutTable t) => t.cols.isNotEmpty && t.cols.length == t.rows.map((r) => r.length).reduce(math.max) ? t.cols.first.$1 - 2 : t.box.left;

  // [origin]: where the column holding the table starts (the page margin, or a text box's left edge). [decor]: each
  // cell's fill and borders from the shapes under it ([cellDecor]), empty for none.
  String table(LayoutTable t, List<double> heights, LayoutPage sect, {double? origin, List<List<CellDecor>> decor = const []}) {
    final cols = t.rows.map((r) => r.length).reduce(math.max);
    const pad = 2.0; // cell margins, left and right
    final List<double> widths;
    final double left;
    final indents = List<(double, double)>.filled(cols, (0, 0));
    if (t.cols.length == cols && cols > 0) {
      // Column borders half-way between the PDF's columns; each cell's text then starts (or, for amounts, ends)
      // exactly where it did in the PDF.
      // The last column gets some room to spare, so a slightly wider substitute font doesn't wrap its text.
      final last = t.cols.last;
      final edges = [t.cols.first.$1 - pad, for (var c = 1; c < cols; c++) (t.cols[c - 1].$2 + t.cols[c].$1) / 2, last.$2 + pad + math.max(6.0, (last.$2 - last.$1) * .15)];
      for (var c = 1; c < edges.length; c++) {
        edges[c] = math.max(edges[c], edges[c - 1] + 8);
      }
      widths = [for (var c = 0; c < cols; c++) edges[c + 1] - edges[c]];
      left = edges.first;
      for (var c = 0; c < cols; c++) {
        final right = c < t.rightAligned.length && t.rightAligned[c];
        indents[c] = right ? (0, math.max(0, edges[c + 1] - pad - t.cols[c].$2)) : (math.max(0, t.cols[c].$1 - edges[c] - pad), 0);
      }
    } else {
      final lens = [for (var c = 0; c < cols; c++) t.rows.map((r) => c < r.length ? r[c].length : 0).reduce(math.max).clamp(3, 60)];
      final total = lens.reduce((a, b) => a + b);
      final width = t.box.width.clamp(72.0, sect.width - sect.left - sect.right);
      widths = [for (final l in lens) width * l / total];
      left = t.box.left;
    }
    const edgeNames = ['top', 'left', 'bottom', 'right', 'insideH', 'insideV'];
    final borders = t.borders ? '<w:tblBorders>${edgeNames.map((e) => '<w:$e w:val="single" w:sz="4" w:space="0" w:color="8C8C8C"/>').join()}</w:tblBorders>' : '';
    String border(String side, int? color, double rule) => color == null ? '' : '<w:$side w:val="single" w:sz="${(rule * 8).round().clamp(2, 96)}" w:space="0" w:color="${_hex(color)}"/>';
    final rows = StringBuffer();
    for (final (ri, r) in t.rows.indexed) {
      rows.write('<w:tr><w:trPr><w:trHeight w:val="${_twip(heights[ri])}" w:hRule="atLeast"/></w:trPr>');
      for (var c = 0; c < cols; c++) {
        final span = t.spanOf(ri, c);
        if (span == 0) continue; // covered by the spanning cell before it
        final cell = c < r.length ? r[c] : '';
        final right = c < t.rightAligned.length && t.rightAligned[c];
        final (il, ir) = indents[c];
        final ind = il > .5 || ir > .5 ? '<w:ind w:left="${_twip(il)}" w:right="${_twip(ir)}"/>' : '';
        final st = styleOf(t, ri, c) ?? StyledRun('', size: t.size, font: t.font, bold: ri == 0 && t.boldHeader);
        // The paragraph mark gets the cell's size too: an empty cell must not be as tall as Word's default font.
        final mark = '<w:rPr><w:sz w:val="${(st.size * 2).round().clamp(2, 3276)}"/><w:szCs w:val="${(st.size * 2).round().clamp(2, 3276)}"/></w:rPr>';
        // One exact line no taller than the row, so Word keeps the PDF's row pitch.
        final line = math.min(heights[ri], st.size * 1.2);
        final width = widths.sublist(c, math.min(cols, c + span)).reduce((a, b) => a + b);
        final d = ri < decor.length && c < decor[ri].length ? decor[ri][c] : null;
        final borders = d == null || (d.top ?? d.bottom ?? d.left ?? d.right) == null
            ? ''
            : '<w:tcBorders>${border('top', d.top, d.rule)}${border('left', d.left, d.rule)}${border('bottom', d.bottom, d.rule)}${border('right', d.right, d.rule)}</w:tcBorders>';
        final shd = d?.fill == null ? '' : '<w:shd w:val="clear" w:color="auto" w:fill="${_hex(d!.fill!)}"/>';
        rows.write(
          '<w:tc><w:tcPr><w:tcW w:w="${_twip(width)}" w:type="dxa"/>${span > 1 ? '<w:gridSpan w:val="$span"/>' : ''}$borders$shd<w:vAlign w:val="bottom"/></w:tcPr><w:p><w:pPr>'
          '<w:spacing w:before="0" w:after="0" w:line="${_twip(math.max(1, line))}" w:lineRule="exact"/>$ind'
          '${right ? '<w:jc w:val="right"/>' : ''}$mark</w:pPr>${cell.isEmpty ? '' : run(st.withText(cell))}</w:p></w:tc>',
        );
      }
      rows.write('</w:tr>');
    }
    const cellMargins = '<w:tblCellMar><w:top w:w="0" w:type="dxa"/><w:left w:w="40" w:type="dxa"/><w:bottom w:w="0" w:type="dxa"/><w:right w:w="40" w:type="dxa"/></w:tblCellMar>';
    // A 1-point paragraph after it: Word needs one between two tables and before a section end.
    final indent = '<w:tblInd w:w="${_twip(left - (origin ?? sect.left))}" w:type="dxa"/>';
    return '<w:tbl><w:tblPr><w:tblW w:w="${_twip(widths.reduce((a, b) => a + b))}" w:type="dxa"/>$indent$borders<w:tblLayout w:type="fixed"/>$cellMargins</w:tblPr>'
        '<w:tblGrid>${widths.map((w) => '<w:gridCol w:w="${_twip(w)}"/>').join()}</w:tblGrid>$rows</w:tbl>${spacer(1)}';
  }

  // The picture part and its <a:graphic>, shared by pictures in the text and pictures anchored to the page.
  String graphicOf(LayoutImage im, int cx, int cy) {
    final n = ++pictures;
    files['word/media/image$n.png'] = im.png;
    rels.write('<Relationship Id="rIdImg$n" Type="$_rt/image" Target="media/image$n.png"/>');
    return '<a:graphic><a:graphicData uri="http://schemas.openxmlformats.org/drawingml/2006/picture">'
        '<pic:pic><pic:nvPicPr><pic:cNvPr id="$n" name="image$n.png"/><pic:cNvPicPr/></pic:nvPicPr><pic:blipFill><a:blip r:embed="rIdImg$n"/><a:stretch><a:fillRect/></a:stretch></pic:blipFill>'
        '<pic:spPr><a:xfrm><a:off x="0" y="0"/><a:ext cx="$cx" cy="$cy"/></a:xfrm><a:prstGeom prst="rect"><a:avLst/></a:prstGeom></pic:spPr></pic:pic></a:graphicData></a:graphic>';
  }

  (double, double) fitted(LayoutImage im, LayoutPage sect) {
    final maxW = sect.width - sect.left - sect.right;
    return im.box.width > maxW ? (maxW, im.box.height * maxW / im.box.width) : (im.box.width, im.box.height);
  }

  String picture(LayoutImage im, double before, LayoutPage sect) {
    final (w, h) = fitted(im, sect);
    final cx = (w * emu).round(), cy = (h * emu).round();
    final id = ++drawings;
    final centred = (im.box.center.dx - sect.width / 2).abs() < sect.width * .08;
    final ind = centred ? '' : '<w:ind w:left="${_twip(math.max(0, im.box.left - sect.left))}"/>';
    return '<w:p><w:pPr><w:spacing w:before="${_twip(before)}" w:after="0"/>$ind<w:jc w:val="${centred ? 'center' : 'left'}"/></w:pPr><w:r><w:drawing>'
        '<wp:inline distT="0" distB="0" distL="0" distR="0"><wp:extent cx="$cx" cy="$cy"/><wp:effectExtent l="0" t="0" r="0" b="0"/><wp:docPr id="$id" name="Picture $id"/>'
        '<wp:cNvGraphicFramePr><a:graphicFrameLocks noChangeAspect="1"/></wp:cNvGraphicFramePr>${graphicOf(im, cx, cy)}</wp:inline></w:drawing></w:r></w:p>';
  }

  // Something fixed to the page at [r] (points from the page's top-left), behind the text.
  String anchored(Rect r, int z, String name, String Function(int cx, int cy) graphic, {bool lockAspect = false, bool behind = true}) {
    final id = ++drawings;
    final cx = math.max(1, (r.width * emu).round()), cy = math.max(1, (r.height * emu).round());
    return '<w:r><w:drawing><wp:anchor distT="0" distB="0" distL="0" distR="0" simplePos="0" relativeHeight="${251658240 + z}" behindDoc="${behind ? 1 : 0}" locked="0" layoutInCell="1" allowOverlap="1">'
        '<wp:simplePos x="0" y="0"/><wp:positionH relativeFrom="page"><wp:posOffset>${(r.left * emu).round()}</wp:posOffset></wp:positionH>'
        '<wp:positionV relativeFrom="page"><wp:posOffset>${(r.top * emu).round()}</wp:posOffset></wp:positionV><wp:extent cx="$cx" cy="$cy"/><wp:effectExtent l="0" t="0" r="0" b="0"/>'
        '<wp:wrapNone/><wp:docPr id="$id" name="$name $id"/><wp:cNvGraphicFramePr>${lockAspect ? '<a:graphicFrameLocks noChangeAspect="1"/>' : ''}</wp:cNvGraphicFramePr>${graphic(cx, cy)}</wp:anchor></w:drawing></w:r>';
  }

  // A paragraph beside other content: in a borderless text box at its place, a little wider than in the PDF so a
  // substitute font doesn't wrap it.
  String textBox(LayoutParagraph p, int z) {
    final slack = math.max(6.0, p.box.width * .08);
    final l = switch (p.align) {
      ParaAlign.right => p.box.left - slack,
      ParaAlign.center => p.box.left - slack / 2,
      _ => p.box.left,
    };
    final top = p.box.top - math.max(0, lineOf(p) - p.size * .93);
    final r = Rect.fromLTWH(l, top, p.box.width + slack, lineOf(p) * p.lines);
    final inner = LayoutParagraph(p.box, p.runs, align: p.align, rtl: p.rtl, lineSpacing: p.lineSpacing, lines: p.lines, tabs: p.tabs);
    return anchored(
      r,
      z,
      'Text',
      (cx, cy) =>
          '<a:graphic><a:graphicData uri="http://schemas.microsoft.com/office/word/2010/wordprocessingShape"><wps:wsp><wps:cNvSpPr txBox="1"/><wps:spPr>'
          '<a:xfrm><a:off x="0" y="0"/><a:ext cx="$cx" cy="$cy"/></a:xfrm><a:prstGeom prst="rect"><a:avLst/></a:prstGeom><a:noFill/><a:ln><a:noFill/></a:ln></wps:spPr>'
          '<wps:txbx><w:txbxContent>${para(inner, 0, origin: l)}</w:txbxContent></wps:txbx>'
          '<wps:bodyPr rot="0" vert="horz" wrap="square" lIns="0" tIns="0" rIns="0" bIns="0" anchor="t" anchorCtr="0"><a:spAutoFit/></wps:bodyPr></wps:wsp></a:graphicData></a:graphic>',
      behind: false,
    );
  }

  // A table beside other content: in a borderless text box at its place. (A Word floating table would push the
  // text next to it around.)
  String tableBox(LayoutTable t, LayoutPage sect, int z, {List<List<CellDecor>> decor = const []}) {
    final rows = rowsOf(t);
    final left = tableLeft(t);
    final inner = table(t, rows.heights, sect, origin: left, decor: decor);
    final width = RegExp(r'<w:tblW w:w="(\d+)"').firstMatch(inner)!.group(1)!;
    final r = Rect.fromLTWH(left, rows.top, int.parse(width) / 20 + 4, rows.heights.reduce((a, b) => a + b) + 1);
    return anchored(
      r,
      z,
      'Table',
      (cx, cy) =>
          '<a:graphic><a:graphicData uri="http://schemas.microsoft.com/office/word/2010/wordprocessingShape"><wps:wsp><wps:cNvSpPr txBox="1"/><wps:spPr>'
          '<a:xfrm><a:off x="0" y="0"/><a:ext cx="$cx" cy="$cy"/></a:xfrm><a:prstGeom prst="rect"><a:avLst/></a:prstGeom><a:noFill/><a:ln><a:noFill/></a:ln></wps:spPr>'
          '<wps:txbx><w:txbxContent>$inner</w:txbxContent></wps:txbx>'
          '<wps:bodyPr rot="0" vert="horz" wrap="square" lIns="0" tIns="0" rIns="0" bIns="0" anchor="t" anchorCtr="0"><a:spAutoFit/></wps:bodyPr></wps:wsp></a:graphicData></a:graphic>',
      behind: false,
    );
  }

  String color(int argb) {
    final a = (argb >> 24) & 0xff;
    return '<a:srgbClr val="${_hex(argb)}">${a < 255 ? '<a:alpha val="${(a * 100000 / 255).round()}"/>' : ''}</a:srgbClr>';
  }

  String shape(LayoutShape s, int z) => anchored(
    s.box,
    z,
    'Shape',
    (cx, cy) =>
        '<a:graphic><a:graphicData uri="http://schemas.microsoft.com/office/word/2010/wordprocessingShape"><wps:wsp><wps:cNvSpPr/><wps:spPr>'
        '<a:xfrm><a:off x="0" y="0"/><a:ext cx="$cx" cy="$cy"/></a:xfrm><a:prstGeom prst="rect"><a:avLst/></a:prstGeom>'
        '${s.fill == null ? '<a:noFill/>' : '<a:solidFill>${color(s.fill!)}</a:solidFill>'}'
        '${s.stroke == null ? '<a:ln><a:noFill/></a:ln>' : '<a:ln w="${(s.strokeWidth * emu).round()}"><a:solidFill>${color(s.stroke!)}</a:solidFill></a:ln>'}'
        '</wps:spPr><wps:bodyPr/></wps:wsp></a:graphicData></a:graphic>',
  );

  // [type]: how the section starts after the one before it; [columns]: the PDF's text columns (x-ranges) for a
  // multi-column section, laid out as Word columns of those widths.
  String sectPr(LayoutPage p, {String type = 'nextPage', List<(double, double)> columns = const []}) {
    var cols = '';
    if (columns.length > 1) {
      final text = p.width - p.left - p.right;
      final spaces = [for (var k = 1; k < columns.length; k++) math.max(1.0, columns[k].$1 - columns[k - 1].$2)];
      final widths = [for (final c in columns) c.$2 - c.$1];
      widths[widths.length - 1] = math.max(36, text - widths.take(widths.length - 1).fold(0.0, (a, b) => a + b) - spaces.fold(0.0, (a, b) => a + b));
      cols =
          '<w:cols w:num="${columns.length}" w:equalWidth="0">${[for (final (k, w) in widths.indexed) '<w:col w:w="${_twip(w)}"${k < spaces.length ? ' w:space="${_twip(spaces[k])}"' : ''}/>'].join()}</w:cols>';
    }
    return '<w:sectPr>${header.isNotEmpty ? '<w:headerReference w:type="default" r:id="rIdHdr"/>' : ''}${footer.isNotEmpty ? '<w:footerReference w:type="default" r:id="rIdFtr"/>' : ''}'
        '<w:type w:val="$type"/><w:pgSz w:w="${_twip(p.width)}" w:h="${_twip(p.height)}"${p.width > p.height ? ' w:orient="landscape"' : ''}/>'
        '<w:pgMar w:top="${_twip(p.top - 1)}" w:right="${_twip(p.right)}" w:bottom="${_twip(p.bottom)}" w:left="${_twip(p.left)}" w:header="${_twip(headerDistance)}" w:footer="${_twip(footerDistance)}" w:gutter="0"/>$cols</w:sectPr>';
  }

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
  var z = 0;
  // The open section: how it started and its columns. A section ends with a paragraph holding its sectPr; the
  // document's last sectPr closes the last one. A multi-column page is its own section (continuous breaks around
  // it when full-width text sits above or below the columns, so that text spans the page).
  var openType = 'nextPage';
  var openColumns = const <(double, double)>[];
  var pendingPageBreak = false; // the section just opened starts on a new page: no page break needed
  String sectionEnd(LayoutPage sect) => '<w:p><w:pPr><w:spacing w:before="0" w:after="0" w:line="20" w:lineRule="exact"/>${sectPr(sect, type: openType, columns: openColumns)}</w:pPr></w:p>';
  void openSection(String type, List<(double, double)> columns) {
    openType = type;
    openColumns = columns;
    pendingPageBreak = type == 'nextPage';
  }

  LayoutPage? finalSect; // the document ends inside a multi-column page: its own section closes the body
  for (final (i, pg) in pages.indexed) {
    var breakBefore = false;
    var fresh = pendingPageBreak; // a section break already starts this page, nothing written in it yet
    // The section opened by that break is this page's: its size, not the previous section's (a landscape page after a
    // two-column portrait page came out portrait).
    if (fresh) sectionStart = pg;
    if (i > 0 && !pendingPageBreak) {
      if (sameSize(pages[i - 1], pg)) {
        breakBefore = true;
      } else {
        // Section break: the next page has another size.
        body.write(sectionEnd(sectionOf[sectionStart!]!));
        openSection('nextPage', const []);
        sectionStart = pg;
        fresh = true;
      }
    }
    pendingPageBreak = false;
    final sect = sectionOf[pg]!;
    // The cells' fills and rules are the tables' own; the other shapes are anchored to the page.
    final decors = <LayoutTable, List<List<CellDecor>>>{};
    final consumed = <int>{};
    for (final b in pg.blocks.whereType<LayoutTable>()) {
      final d = cellDecor(b, pg.shapes);
      decors[b] = d.cells;
      consumed.addAll(d.consumed);
    }
    // The page's coloured areas, rules and floating pictures, anchored to the page in a 1-point paragraph at its top.
    final anchors = StringBuffer();
    for (final (k, s) in pg.shapes.indexed) {
      if (!consumed.contains(k)) anchors.write(shape(s, ++z));
    }
    for (final b in pg.blocks) {
      if (b is LayoutImage && b.floating) anchors.write(anchored(b.box, ++z, 'Picture', (cx, cy) => graphicOf(b, cx, cy), lockAspect: true));
    }
    for (final b in pg.blocks) {
      if (b is LayoutParagraph && b.floating) anchors.write(textBox(b, ++z));
      if (b is LayoutTable && b.floating) anchors.write(tableBox(b, sect, ++z, decor: decors[b] ?? const []));
    }
    // Word's cursor, in PDF points from the page top: each block starts where it did in the PDF. (The top margin is
    // one point smaller for the anchor paragraph.)
    var cursor = sect.top;
    // [origin]: where the text column holding the blocks starts (a Word column's left edge).
    void flow(Iterable<LayoutBlock> blocks, double left, double origin) {
      for (final b in blocks) {
        switch (b) {
          case LayoutParagraph() when b.floating:
            break;
          case LayoutTable() when b.floating:
            break;
          case LayoutParagraph():
            // Word sets a line's text at its bottom: start the line higher so the glyphs land where they were.
            final top = math.max(cursor, b.box.top - math.max(0, lineOf(b) - b.size * .93));
            body.write(para(b, top - cursor, shift: left - origin, origin: origin));
            cursor = top + lineOf(b) * b.lines;
          case LayoutTable():
            final rows = rowsOf(b);
            final gap = rows.top - cursor;
            if (gap >= 1) body.write(spacer(gap));
            body.write(table(b, rows.heights, sect, origin: origin, decor: decors[b] ?? const []));
            cursor = (gap >= 1 ? rows.top : cursor) + rows.heights.reduce((a, c) => a + c) + 1;
          case LayoutImage() when b.floating:
            break;
          case LayoutImage():
            final top = math.max(cursor, b.box.top);
            body.write(picture(b, top - cursor, sect));
            cursor = top + fitted(b, sect).$2;
        }
      }
    }

    String anchorPara(bool pageBreak) => '<w:p><w:pPr>${pageBreak ? '<w:pageBreakBefore/>' : ''}<w:spacing w:before="0" w:after="0" w:line="20" w:lineRule="exact"/></w:pPr>$anchors</w:p>';
    if (pg.columns.length < 2) {
      body.write(anchorPara(breakBefore));
      flow(pg.blocks, pg.left, sect.left);
      continue;
    }
    final inCols = pg.blocks.where((b) => b.column >= 0 && !b.floating).toList();
    final colTop = inCols.isEmpty ? pg.top : inCols.map((b) => b.box.top).reduce(math.min);
    final above = pg.blocks.where((b) => b.column < 0 && b.box.top < colTop).toList();
    final below = pg.blocks.where((b) => b.column < 0 && b.box.top >= colTop).toList();
    if (above.isNotEmpty) {
      body.write(anchorPara(breakBefore));
      flow(above, pg.left, sect.left);
      body.write(sectionEnd(sect));
      openSection('continuous', pg.columns);
      cursor += 1;
    } else {
      // The columns start at the page top: the page is a section of its own (a fresh one is simply retargeted).
      if (i > 0 && !fresh) body.write(sectionEnd(sect));
      openSection('nextPage', pg.columns);
      body.write(anchorPara(false));
    }
    final start = cursor;
    var end = cursor;
    for (var k = 0; k < pg.columns.length; k++) {
      if (k > 0) {
        body.write('<w:p><w:pPr><w:spacing w:before="0" w:after="0" w:line="20" w:lineRule="exact"/></w:pPr><w:r><w:br w:type="column"/></w:r></w:p>');
        cursor = start;
      }
      flow(pg.blocks.where((b) => b.column == k), pg.columns[k].$1, pg.columns[k].$1);
      end = math.max(end, cursor);
    }
    cursor = end + 1;
    if (below.isEmpty && i == pages.length - 1) {
      finalSect = pg; // nothing follows: the body's own sectPr is this section's
      continue;
    }
    body.write(sectionEnd(pg));
    openSection(below.isNotEmpty ? 'continuous' : 'nextPage', const []);
    sectionStart = pg;
    if (below.isNotEmpty) flow(below, pg.left, sect.left);
  }
  if (pages.isEmpty) body.write('<w:p/>');
  const ns =
      'xmlns:w="http://schemas.openxmlformats.org/wordprocessingml/2006/main" xmlns:r="$_rt" '
      'xmlns:wp="http://schemas.openxmlformats.org/drawingml/2006/wordprocessingDrawing" xmlns:a="http://schemas.openxmlformats.org/drawingml/2006/main" '
      'xmlns:pic="http://schemas.openxmlformats.org/drawingml/2006/picture" xmlns:wps="http://schemas.microsoft.com/office/word/2010/wordprocessingShape"';
  files['word/document.xml'] =
      '$_xmlHead<w:document $ns><w:body>$body${pages.isEmpty ? '' : sectPr(finalSect ?? sectionOf[sectionStart!]!, type: openType, columns: openColumns)}</w:body></w:document>';
  if (nums.isNotEmpty) {
    // Keys: "bullet•" or kind name + marker pattern ("decimal#.", "lowerLetter#)", "decimal(#)").
    ListKind kindOf(String key) => ListKind.values.firstWhere((v) => key.startsWith(v.name));
    String fmt(String key) => kindOf(key).name;
    String lvlText(String key) => key.startsWith('bullet') ? key.substring(6) : key.substring(kindOf(key).name.length).replaceFirst('#', '%1');
    files['word/numbering.xml'] =
        '$_xmlHead<w:numbering xmlns:w="http://schemas.openxmlformats.org/wordprocessingml/2006/main">'
        '${[for (final e in abstractNums.entries) '<w:abstractNum w:abstractNumId="${e.value}"><w:multiLevelType w:val="singleLevel"/><w:lvl w:ilvl="0"><w:start w:val="1"/><w:numFmt w:val="${fmt(e.key)}"/><w:lvlText w:val="${_esc(lvlText(e.key))}"/><w:lvlJc w:val="left"/><w:pPr><w:ind w:left="360" w:hanging="360"/></w:pPr></w:lvl></w:abstractNum>'].join()}'
        '${nums.join()}</w:numbering>';
    rels.write('<Relationship Id="rIdNum" Type="$_rt/numbering" Target="numbering.xml"/>');
  }
  if (header.isNotEmpty) {
    files['word/header1.xml'] = '$_xmlHead<w:hdr $ns>${header.map((p) => para(p, 0, exact: false, origin: sectionOf[pages.first]?.left)).join()}</w:hdr>';
    rels.write('<Relationship Id="rIdHdr" Type="$_rt/header" Target="header1.xml"/>');
  }
  if (footer.isNotEmpty) {
    files['word/footer1.xml'] = '$_xmlHead<w:ftr $ns>${footer.map((p) => para(p, 0, exact: false, origin: sectionOf[pages.first]?.left)).join()}</w:ftr>';
    rels.write('<Relationship Id="rIdFtr" Type="$_rt/footer" Target="footer1.xml"/>');
  }
  // Plain defaults (Arial, no spacing after, single lines) so nothing of Word's own template shifts the layout, and
  // new text typed into the document looks like the rest.
  files['word/styles.xml'] =
      '$_xmlHead<w:styles xmlns:w="http://schemas.openxmlformats.org/wordprocessingml/2006/main"><w:docDefaults><w:rPrDefault><w:rPr>'
      '<w:rFonts w:ascii="Arial" w:eastAsia="Arial" w:hAnsi="Arial" w:cs="Arial"/><w:sz w:val="20"/><w:szCs w:val="20"/></w:rPr></w:rPrDefault>'
      '<w:pPrDefault><w:pPr><w:spacing w:after="0" w:line="240" w:lineRule="auto"/></w:pPr></w:pPrDefault></w:docDefaults>'
      '<w:style w:type="paragraph" w:default="1" w:styleId="Normal"><w:name w:val="Normal"/><w:qFormat/></w:style>'
      '<w:style w:type="table" w:default="1" w:styleId="TableNormal"><w:name w:val="Normal Table"/><w:uiPriority w:val="99"/><w:semiHidden/><w:unhideWhenUsed/>'
      '<w:tblPr><w:tblInd w:w="0" w:type="dxa"/><w:tblCellMar><w:top w:w="0" w:type="dxa"/><w:left w:w="40" w:type="dxa"/><w:bottom w:w="0" w:type="dxa"/><w:right w:w="40" w:type="dxa"/></w:tblCellMar></w:tblPr></w:style>'
      '</w:styles>';
  rels.write('<Relationship Id="rIdStyles" Type="$_rt/styles" Target="styles.xml"/>');
  // Current Word layout rules (no "Compatibility Mode"): tables are placed by their borders, as positioned above.
  files['word/settings.xml'] =
      '$_xmlHead<w:settings xmlns:w="http://schemas.openxmlformats.org/wordprocessingml/2006/main"><w:compat>'
      '<w:compatSetting w:name="compatibilityMode" w:uri="http://schemas.microsoft.com/office/word" w:val="15"/></w:compat></w:settings>';
  rels.write('<Relationship Id="rIdSettings" Type="$_rt/settings" Target="settings.xml"/>');
  files['word/_rels/document.xml.rels'] = '$_xmlHead<Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships">$rels</Relationships>';
  files['[Content_Types].xml'] =
      '$_xmlHead<Types xmlns="http://schemas.openxmlformats.org/package/2006/content-types"><Default Extension="rels" ContentType="application/vnd.openxmlformats-package.relationships+xml"/><Default Extension="xml" ContentType="application/xml"/><Default Extension="png" ContentType="image/png"/>'
      '<Override PartName="/word/document.xml" ContentType="application/vnd.openxmlformats-officedocument.wordprocessingml.document.main+xml"/>'
      '<Override PartName="/word/settings.xml" ContentType="application/vnd.openxmlformats-officedocument.wordprocessingml.settings+xml"/>'
      '<Override PartName="/word/styles.xml" ContentType="application/vnd.openxmlformats-officedocument.wordprocessingml.styles+xml"/>'
      '${nums.isNotEmpty ? '<Override PartName="/word/numbering.xml" ContentType="application/vnd.openxmlformats-officedocument.wordprocessingml.numbering+xml"/>' : ''}'
      '${header.isNotEmpty ? '<Override PartName="/word/header1.xml" ContentType="application/vnd.openxmlformats-officedocument.wordprocessingml.header+xml"/>' : ''}'
      '${footer.isNotEmpty ? '<Override PartName="/word/footer1.xml" ContentType="application/vnd.openxmlformats-officedocument.wordprocessingml.footer+xml"/>' : ''}'
      '<Override PartName="/docProps/core.xml" ContentType="application/vnd.openxmlformats-package.core-properties+xml"/></Types>';
  files['_rels/.rels'] =
      '$_xmlHead<Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships"><Relationship Id="rId1" Type="$_rt/officeDocument" Target="word/document.xml"/><Relationship Id="rId2" Type="http://schemas.openxmlformats.org/package/2006/relationships/metadata/core-properties" Target="docProps/core.xml"/></Relationships>';
  files['docProps/core.xml'] =
      '$_xmlHead<cp:coreProperties xmlns:cp="http://schemas.openxmlformats.org/package/2006/metadata/core-properties" xmlns:dc="http://purl.org/dc/elements/1.1/"><dc:title>${_esc(title)}</dc:title><dc:creator>PDF NOVA</dc:creator></cp:coreProperties>';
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

/// A spreadsheet number for a table cell, or null when it's text: "1234", "-5.5", "1,234.50", "\$ 12.00", "12 €",
/// and European amounts with two decimals after a comma: "315,00 €", "1 315,00", "1.315,00". Only unambiguous forms
/// are converted (a comma is a thousands separator only in groups of three before a dot or the end), so codes like
/// "007" or "1,5" stay text.
String? cellNumber(String v) {
  final t = v.trim().replaceAll(RegExp(r'^[\$€£¥]\s?|\s?[\$€£¥]$'), '').replaceAll(RegExp(r'(?<=\d)[\u00A0\u202F ](?=\d{3}\b)'), ' ');
  if (RegExp(r'^0\d').hasMatch(t)) return null;
  if (RegExp(r'^-?\d+(\.\d+)?$').hasMatch(t)) return t;
  if (RegExp(r'^-?\d{1,3}(,\d{3})+(\.\d+)?$').hasMatch(t)) return t.replaceAll(',', '');
  if (RegExp(r'^-?\d{1,3}([ .]\d{3})*,\d{2}$').hasMatch(t) || RegExp(r'^-?\d+,\d{2}$').hasMatch(t)) return t.replaceAll(RegExp('[ .]'), '').replaceAll(',', '.');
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
        final st = s.bold.contains(r) ? ' s="1"' : '';
        rows.write(n != null ? '<c r="$ref"$st><v>$n</v></c>' : '<c r="$ref"$st t="inlineStr"><is><t xml:space="preserve">${_esc(v)}</t></is></c>');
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
      '$_xmlHead<styleSheet xmlns="http://schemas.openxmlformats.org/spreadsheetml/2006/main"><fonts count="2"><font><sz val="11"/><name val="Calibri"/></font><font><b/><sz val="11"/><name val="Calibri"/></font></fonts><fills count="2"><fill><patternFill patternType="none"/></fill><fill><patternFill patternType="gray125"/></fill></fills><borders count="1"><border><left/><right/><top/><bottom/><diagonal/></border></borders><cellStyleXfs count="1"><xf numFmtId="0" fontId="0" fillId="0" borderId="0"/></cellStyleXfs><cellXfs count="2"><xf numFmtId="0" fontId="0" fillId="0" borderId="0" xfId="0"/><xf numFmtId="0" fontId="1" fillId="0" borderId="0" xfId="0" applyFont="1"/></cellXfs><cellStyles count="1"><cellStyle name="Normal" xfId="0" builtinId="0"/></cellStyles></styleSheet>';
  return _zip(files);
}

const _months = {
  'jan': 1, 'january': 1, 'janv': 1, 'janvier': 1, //
  'feb': 2, 'february': 2, 'fev': 2, 'fév': 2, 'févr': 2, 'février': 2,
  'mar': 3, 'march': 3, 'mars': 3,
  'apr': 4, 'april': 4, 'avr': 4, 'avril': 4,
  'may': 5, 'mai': 5,
  'jun': 6, 'june': 6, 'juin': 6,
  'jul': 7, 'july': 7, 'juil': 7, 'juillet': 7,
  'aug': 8, 'august': 8, 'aout': 8, 'août': 8,
  'sep': 9, 'sept': 9, 'september': 9, 'septembre': 9,
  'oct': 10, 'october': 10, 'octobre': 10,
  'nov': 11, 'november': 11, 'novembre': 11,
  'dec': 12, 'december': 12, 'déc': 12, 'dec.': 12, 'décembre': 12,
};

/// Excel's serial day for a date written as yyyy-mm-dd, dd/mm/yyyy or dd.mm.yyyy, "16 Sep 2026" / "16 septembre 2026"
/// (English and French month names) or "Sep 16, 2026"; null for anything else. A slashed date whose two first
/// numbers could both be the day ("05/03/2026") converts only with [dayFirst] (a column that also holds "16/03/2026"
/// settles it: see [writeLayoutXlsx]).
int? dateSerial(String text, {bool? dayFirst}) {
  final t = text.trim();
  int? y, m, d;
  if (RegExp(r'^\d{4}-\d{1,2}-\d{1,2}$').firstMatch(t) case final _?) {
    final p = t.split('-').map(int.parse).toList();
    (y, m, d) = (p[0], p[1], p[2]);
  } else if (RegExp(r'^(\d{1,2})[/.](\d{1,2})[/.](\d{4})$').firstMatch(t) case final x?) {
    final a = int.parse(x.group(1)!), b = int.parse(x.group(2)!);
    y = int.parse(x.group(3)!);
    if (a > 12) {
      (d, m) = (a, b);
    } else if (b > 12) {
      (m, d) = (a, b);
    } else if (dayFirst == null) {
      return null;
    } else {
      (d, m) = dayFirst ? (a, b) : (b, a);
    }
  } else if (RegExp(r'^(\d{1,2})\s+([\p{L}]+)\.?\s+(\d{4})$', unicode: true).firstMatch(t) case final x?) {
    (d, m, y) = (int.parse(x.group(1)!), _months[x.group(2)!.toLowerCase()], int.parse(x.group(3)!));
  } else if (RegExp(r'^([A-Za-z]+)\.?\s+(\d{1,2}),?\s+(\d{4})$').firstMatch(t) case final x?) {
    (m, d, y) = (_months[x.group(1)!.toLowerCase()], int.parse(x.group(2)!), int.parse(x.group(3)!));
  }
  if (y == null || m == null || d == null || m < 1 || m > 12 || d < 1 || d > 31 || y < 1900 || y > 2200) return null;
  final date = DateTime.utc(y, m, d);
  if (date.month != m) return null; // 31/02
  return date.difference(DateTime.utc(1899, 12, 30)).inDays;
}

/// Spreadsheet value of a table cell: the number, percentage or date it shows, with the Excel number format that
/// shows it the same way (0 General, 2 "0.00", 3 "#,##0", 4 "#,##0.00", 9 "0%", 10 "0.00%", 14 a date); null for
/// text. Amounts in parentheses are negative. Only unambiguous forms convert (see [cellNumber], [dateSerial]).
({String v, int fmt})? cellValue(String text, {bool? dayFirst}) {
  var t = text.trim();
  final date = dateSerial(t, dayFirst: dayFirst);
  if (date != null) return (v: '$date', fmt: 14);
  final pct = RegExp(r'^(-?\d+(?:[.,]\d+)?)\s?%$').firstMatch(t);
  if (pct != null) {
    final n = double.parse(pct.group(1)!.replaceAll(',', '.'));
    return (v: (n / 100).toStringAsFixed(pct.group(1)!.contains(RegExp(r'[.,]')) ? 4 : 2), fmt: pct.group(1)!.contains(RegExp(r'[.,]')) ? 10 : 9);
  }
  final neg = RegExp(r'^\((.+)\)$').firstMatch(t);
  if (neg != null) t = '-${neg.group(1)!.trim()}';
  final n = cellNumber(t);
  if (n == null) return null;
  final grouped = RegExp(r'\d[,.   ]\d{3}(\D|$)').hasMatch(t);
  final decimals = n.contains('.') ? n.split('.').last.length : 0;
  return (v: n, fmt: grouped ? (decimals > 0 ? 4 : 3) : (decimals == 2 ? 2 : 0));
}

/// XLSX from a PDF's recovered layout: one sheet per page holding its tables (a blank row between them), cells as
/// numbers, percentages and dates where they are unambiguous ([cellValue]), each cell's font, size, weight, slant
/// and colour, the fills and rules drawn under it ([cellDecor]) as cell fills and borders, headings over several
/// columns as merged cells, columns sized to their content; and a last sheet, [textSheet], with the paragraphs
/// outside the tables (one per row, with its page number) so nothing is dropped.
Uint8List writeLayoutXlsx(List<LayoutPage> pages, {String textSheet = 'Text'}) {
  // Style tables, built as cells need them (index 0 of each is Excel's default).
  final fonts = <String>['<font><sz val="11"/><name val="Calibri"/></font>'];
  final fills = <String>['<fill><patternFill patternType="none"/></fill>', '<fill><patternFill patternType="gray125"/></fill>'];
  final borders = <String>['<border><left/><right/><top/><bottom/><diagonal/></border>'];
  final xfs = <String>['<xf numFmtId="0" fontId="0" fillId="0" borderId="0" xfId="0"/>'];
  final seen = {fonts: <String, int>{}, fills: <String, int>{}, borders: <String, int>{}, xfs: <String, int>{}};
  int indexOf(List<String> list, String xml) => seen[list]!.putIfAbsent(xml, () => (list..add(xml)).length - 1);
  int xf({int numFmt = 0, StyledRun? font, CellDecor? decor, bool right = false}) {
    var fontId = 0, fillId = 0, borderId = 0;
    if (font != null) {
      fontId = indexOf(
        fonts,
        '<font>${font.bold ? '<b/>' : ''}${font.italic ? '<i/>' : ''}<sz val="${font.size.clamp(1, 409).toStringAsFixed(1)}"/>'
        '${(font.argb & 0xFFFFFF) != 0 ? '<color rgb="FF${_hex(font.argb)}"/>' : ''}<name val="${_esc(font.font)}"/></font>',
      );
    }
    if (decor?.fill != null) fillId = indexOf(fills, '<fill><patternFill patternType="solid"><fgColor rgb="FF${_hex(decor!.fill!)}"/><bgColor indexed="64"/></patternFill></fill>');
    if (decor != null && (decor.top ?? decor.bottom ?? decor.left ?? decor.right) != null) {
      final style = decor.rule >= 1.5 ? 'medium' : 'thin';
      String side(String n, int? c) => c == null ? '<$n/>' : '<$n style="$style"><color rgb="FF${_hex(c)}"/></$n>';
      borderId = indexOf(borders, '<border>${side('left', decor.left)}${side('right', decor.right)}${side('top', decor.top)}${side('bottom', decor.bottom)}<diagonal/></border>');
    }
    final align = right ? '<alignment horizontal="right"/>' : '';
    return indexOf(
      xfs,
      '<xf numFmtId="$numFmt" fontId="$fontId" fillId="$fillId" borderId="$borderId" xfId="0"${numFmt != 0 ? ' applyNumberFormat="1"' : ''}${fontId != 0 ? ' applyFont="1"' : ''}'
      '${fillId != 0 ? ' applyFill="1"' : ''}${borderId != 0 ? ' applyBorder="1"' : ''}${align.isEmpty ? '' : ' applyAlignment="1"'}${align.isEmpty ? '/>' : '>$align</xf>'}',
    );
  }

  final files = <String, Object>{};
  final names = <String>[];
  // One sheet: rows of (text, value, style), merged ranges and column widths.
  void sheet(String name, List<List<({String text, ({String v, int fmt})? value, int style})>> rows, {List<String> merges = const [], Map<int, int> widths = const {}}) {
    final n = names.length + 1;
    names.add(name);
    final data = StringBuffer();
    for (final (r, row) in rows.indexed) {
      data.write('<row r="${r + 1}">');
      for (final (c, cell) in row.indexed) {
        if (cell.text.isEmpty && cell.style == 0) continue;
        final ref = '${_colName(c)}${r + 1}', st = cell.style == 0 ? '' : ' s="${cell.style}"';
        data.write(
          cell.text.isEmpty
              ? '<c r="$ref"$st/>'
              : cell.value != null
              ? '<c r="$ref"$st><v>${cell.value!.v}</v></c>'
              : '<c r="$ref"$st t="inlineStr"><is><t xml:space="preserve">${_esc(cell.text)}</t></is></c>',
        );
      }
      data.write('</row>');
    }
    final w = <int, int>{...widths};
    for (final row in rows) {
      for (final (c, cell) in row.indexed) {
        w[c] = math.max(w[c] ?? 0, cell.text.length);
      }
    }
    final cols = w.isEmpty ? '' : '<cols>${[for (final e in w.entries) '<col min="${e.key + 1}" max="${e.key + 1}" width="${(e.value + 2).clamp(6, 60)}" customWidth="1"/>'].join()}</cols>';
    final merged = merges.isEmpty ? '' : '<mergeCells count="${merges.length}">${merges.map((m) => '<mergeCell ref="$m"/>').join()}</mergeCells>';
    files['xl/worksheets/sheet$n.xml'] = '$_xmlHead<worksheet xmlns="http://schemas.openxmlformats.org/spreadsheetml/2006/main">$cols<sheetData>$data</sheetData>$merged</worksheet>';
  }

  final text = <List<({String text, ({String v, int fmt})? value, int style})>>[
    [(text: 'Page', value: null, style: xf(font: const StyledRun('', bold: true, font: 'Calibri'))), (text: textSheet, value: null, style: xf(font: const StyledRun('', bold: true, font: 'Calibri')))],
  ];
  for (final (i, page) in pages.indexed) {
    final rows = <List<({String text, ({String v, int fmt})? value, int style})>>[];
    final merges = <String>[];
    for (final t in [...page.blocks.whereType<LayoutTable>()]..sort((a, b) => a.box.top.compareTo(b.box.top))) {
      if (rows.isNotEmpty) rows.add(const []);
      final decor = cellDecor(t, page.shapes).cells;
      final cols = t.rows.map((r) => r.length).fold(0, math.max);
      // "05/03/2026" is read the way the column's other dates must be read.
      final dayFirst = <int, bool?>{};
      for (var c = 0; c < cols; c++) {
        final slashed = [
          for (final r in t.rows)
            if (c < r.length) RegExp(r'^(\d{1,2})[/.](\d{1,2})[/.]\d{4}$').firstMatch(r[c].trim()),
        ].whereType<RegExpMatch>().toList();
        dayFirst[c] = slashed.any((m) => int.parse(m.group(1)!) > 12)
            ? true
            : slashed.any((m) => int.parse(m.group(2)!) > 12)
            ? false
            : null;
      }
      for (final (r, row) in t.rows.indexed) {
        final out = <({String text, ({String v, int fmt})? value, int style})>[];
        for (var c = 0; c < row.length; c++) {
          final span = t.spanOf(r, c);
          if (span > 1) merges.add('${_colName(c)}${rows.length + 1}:${_colName(c + span - 1)}${rows.length + 1}');
          final value = span == 0 ? null : cellValue(row[c], dayFirst: dayFirst[c]);
          final font = (r < t.styles.length && c < t.styles[r].length ? t.styles[r][c] : null) ?? StyledRun('', size: t.size, font: t.font, bold: r == 0 && t.boldHeader);
          final d = r < decor.length && c < decor[r].length ? decor[r][c] : null;
          final styled = font.bold || font.italic || (font.argb & 0xFFFFFF) != 0 || (font.size - 11).abs() > .6 || font.font != 'Calibri';
          final style = value == null && !styled && d == null
              ? 0
              : xf(numFmt: value?.fmt ?? 0, font: styled ? font : null, decor: d, right: c < t.rightAligned.length && t.rightAligned[c] && value == null);
          out.add((text: span == 0 ? '' : row[c], value: value, style: style));
        }
        rows.add(out);
      }
    }
    if (rows.isNotEmpty) sheet('Page ${i + 1}', rows, merges: merges);
    for (final p in page.blocks.whereType<LayoutParagraph>()) {
      final s = '${p.listKind == null ? '' : '${p.listText} '}${p.runs.map((r) => r.text).join()}'.replaceAll('\t', ' ').trim();
      if (s.isNotEmpty) text.add([(text: '${i + 1}', value: (v: '${i + 1}', fmt: 0), style: 0), (text: s, value: null, style: 0)]);
    }
  }
  if (text.length > 1) sheet(textSheet, text, widths: {1: 80});
  if (names.isEmpty) throw const PdfNovaFailure(FailureKind.noTextFound, detail: 'no tables or text');
  final n = names.length;
  files['[Content_Types].xml'] =
      '$_xmlHead<Types xmlns="http://schemas.openxmlformats.org/package/2006/content-types"><Default Extension="rels" ContentType="application/vnd.openxmlformats-package.relationships+xml"/><Default Extension="xml" ContentType="application/xml"/><Override PartName="/xl/workbook.xml" ContentType="application/vnd.openxmlformats-officedocument.spreadsheetml.sheet.main+xml"/><Override PartName="/xl/styles.xml" ContentType="application/vnd.openxmlformats-officedocument.spreadsheetml.styles+xml"/>${[for (var i = 1; i <= n; i++) '<Override PartName="/xl/worksheets/sheet$i.xml" ContentType="application/vnd.openxmlformats-officedocument.spreadsheetml.worksheet+xml"/>'].join()}</Types>';
  files['_rels/.rels'] =
      '$_xmlHead<Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships"><Relationship Id="rId1" Type="$_rt/officeDocument" Target="xl/workbook.xml"/></Relationships>';
  files['xl/workbook.xml'] =
      '$_xmlHead<workbook xmlns="http://schemas.openxmlformats.org/spreadsheetml/2006/main" xmlns:r="$_rt"><sheets>${[for (final (i, name) in names.indexed) '<sheet name="${_esc(name)}" sheetId="${i + 1}" r:id="rId${i + 1}"/>'].join()}</sheets></workbook>';
  files['xl/_rels/workbook.xml.rels'] =
      '$_xmlHead<Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships">${[for (var i = 1; i <= n; i++) '<Relationship Id="rId$i" Type="$_rt/worksheet" Target="worksheets/sheet$i.xml"/>'].join()}<Relationship Id="rId${n + 1}" Type="$_rt/styles" Target="styles.xml"/></Relationships>';
  files['xl/styles.xml'] =
      '$_xmlHead<styleSheet xmlns="http://schemas.openxmlformats.org/spreadsheetml/2006/main"><fonts count="${fonts.length}">${fonts.join()}</fonts><fills count="${fills.length}">${fills.join()}</fills>'
      '<borders count="${borders.length}">${borders.join()}</borders><cellStyleXfs count="1"><xf numFmtId="0" fontId="0" fillId="0" borderId="0"/></cellStyleXfs>'
      '<cellXfs count="${xfs.length}">${xfs.join()}</cellXfs><cellStyles count="1"><cellStyle name="Normal" xfId="0" builtinId="0"/></cellStyles></styleSheet>';
  return _zip(files);
}

/// A PowerPoint slide made from a PDF page: [background] is the page drawn without its text (pictures, shapes and
/// colours stay exactly as they were, curves included); over it, the page's rectangles and rules as editable shapes
/// and its pictures as editable pictures ([withGraphics]), then [page]'s lines as editable text boxes at their
/// places, in their fonts, sizes, weight and colour. A [scanned] page is its picture with the text read from it in
/// white boxes over the picture's own (no text when it wasn't read).
class PptxSlide {
  const PptxSlide(this.page, this.background, {this.jpeg = true, this.scanned = false, this.withGraphics = true});
  final LayoutPage page;
  final Uint8List background;
  final bool jpeg, scanned, withGraphics;
}

/// PPTX with one slide per PDF page. The slide size is the first page's; other pages are scaled to fit.
Uint8List writeLayoutPptx(List<PptxSlide> pages) {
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
      '$_xmlHead<a:theme xmlns:a="http://schemas.openxmlformats.org/drawingml/2006/main" name="PDF NOVA"><a:themeElements>'
      '<a:clrScheme name="PDF NOVA"><a:dk1><a:srgbClr val="000000"/></a:dk1><a:lt1><a:srgbClr val="FFFFFF"/></a:lt1><a:dk2><a:srgbClr val="1F2937"/></a:dk2><a:lt2><a:srgbClr val="F3F4F6"/></a:lt2>'
      '<a:accent1><a:srgbClr val="4F46E5"/></a:accent1><a:accent2><a:srgbClr val="7C6EE6"/></a:accent2><a:accent3><a:srgbClr val="0E9F6E"/></a:accent3><a:accent4><a:srgbClr val="EA7A20"/></a:accent4><a:accent5><a:srgbClr val="DC2626"/></a:accent5><a:accent6><a:srgbClr val="0891B2"/></a:accent6>'
      '<a:hlink><a:srgbClr val="2563EB"/></a:hlink><a:folHlink><a:srgbClr val="7C3AED"/></a:folHlink></a:clrScheme>'
      '<a:fontScheme name="PDF NOVA"><a:majorFont><a:latin typeface="Calibri"/><a:ea typeface=""/><a:cs typeface=""/></a:majorFont><a:minorFont><a:latin typeface="Calibri"/><a:ea typeface=""/><a:cs typeface=""/></a:minorFont></a:fontScheme>'
      '<a:fmtScheme name="PDF NOVA"><a:fillStyleLst><a:solidFill><a:schemeClr val="phClr"/></a:solidFill><a:solidFill><a:schemeClr val="phClr"/></a:solidFill><a:solidFill><a:schemeClr val="phClr"/></a:solidFill></a:fillStyleLst>'
      '<a:lnStyleLst><a:ln w="9525"><a:solidFill><a:schemeClr val="phClr"/></a:solidFill></a:ln><a:ln w="25400"><a:solidFill><a:schemeClr val="phClr"/></a:solidFill></a:ln><a:ln w="38100"><a:solidFill><a:schemeClr val="phClr"/></a:solidFill></a:ln></a:lnStyleLst>'
      '<a:effectStyleLst><a:effectStyle><a:effectLst/></a:effectStyle><a:effectStyle><a:effectLst/></a:effectStyle><a:effectStyle><a:effectLst/></a:effectStyle></a:effectStyleLst>'
      '<a:bgFillStyleLst><a:solidFill><a:schemeClr val="phClr"/></a:solidFill><a:solidFill><a:schemeClr val="phClr"/></a:solidFill><a:solidFill><a:schemeClr val="phClr"/></a:solidFill></a:bgFillStyleLst></a:fmtScheme>'
      '</a:themeElements></a:theme>';
  final rtl = RegExp(_rtlRe);
  String color(int argb) {
    final a = (argb >> 24) & 0xff;
    return '<a:srgbClr val="${_hex(argb)}">${a < 255 ? '<a:alpha val="${(a * 100000 / 255).round()}"/>' : ''}</a:srgbClr>';
  }

  for (var i = 1; i <= n; i++) {
    final PptxSlide(:page, :background, :jpeg, :scanned, :withGraphics) = pages[i - 1];
    // Fit this page into the slide (same size for most documents: scale 1, no offset).
    final k = math.min(cx / (page.width * emu), cy / (page.height * emu));
    final ox = (cx - page.width * emu * k) / 2, oy = (cy - page.height * emu * k) / 2;
    int x(double pt) => (ox + pt * emu * k).round();
    int y(double pt) => (oy + pt * emu * k).round();
    int len(double pt) => math.max(emu, (pt * emu * k).round());
    final ext = jpeg ? 'jpeg' : 'png';
    files['ppt/media/page$i.$ext'] = background;
    final srels = StringBuffer('<Relationship Id="rId1" Type="$rt/slideLayout" Target="../slideLayouts/slideLayout1.xml"/><Relationship Id="rId2" Type="$rt/image" Target="../media/page$i.$ext"/>');
    final shapes = StringBuffer(
      '<p:pic><p:nvPicPr><p:cNvPr id="2" name="Page $i"/><p:cNvPicPr><a:picLocks noChangeAspect="1"/></p:cNvPicPr><p:nvPr/></p:nvPicPr>'
      '<p:blipFill><a:blip r:embed="rId2"/><a:stretch><a:fillRect/></a:stretch></p:blipFill>'
      '<p:spPr><a:xfrm><a:off x="${x(0)}" y="${y(0)}"/><a:ext cx="${len(page.width)}" cy="${len(page.height)}"/></a:xfrm><a:prstGeom prst="rect"><a:avLst/></a:prstGeom></p:spPr></p:pic>',
    );
    var id = 2;
    if (withGraphics && !scanned) {
      // The page's rectangles, rules and outlines as shapes (a thin fill is a line), then its pictures, each above the
      // picture of the page, in the page's drawing order.
      for (final s in page.shapes) {
        final b = s.box;
        id++;
        final thin = s.stroke == null && s.fill != null && math.min(b.width, b.height) <= 2.5 && math.max(b.width, b.height) > 4;
        final String geom, xfrm;
        if (thin) {
          final h = b.width > b.height;
          xfrm = '<a:xfrm><a:off x="${x(h ? b.left : b.center.dx)}" y="${y(h ? b.center.dy : b.top)}"/><a:ext cx="${h ? len(b.width) : 0}" cy="${h ? 0 : len(b.height)}"/></a:xfrm>';
          geom = '<a:prstGeom prst="line"><a:avLst/></a:prstGeom><a:ln w="${math.max(3175, (math.min(b.width, b.height) * emu * k).round())}"><a:solidFill>${color(s.fill!)}</a:solidFill></a:ln>';
        } else {
          xfrm = '<a:xfrm><a:off x="${x(b.left)}" y="${y(b.top)}"/><a:ext cx="${len(b.width)}" cy="${len(b.height)}"/></a:xfrm>';
          geom =
              '<a:prstGeom prst="rect"><a:avLst/></a:prstGeom>${s.fill == null ? '<a:noFill/>' : '<a:solidFill>${color(s.fill!)}</a:solidFill>'}'
              '${s.stroke == null ? '<a:ln><a:noFill/></a:ln>' : '<a:ln w="${math.max(3175, (s.strokeWidth * emu * k).round())}"><a:solidFill>${color(s.stroke!)}</a:solidFill></a:ln>'}';
        }
        shapes.write('<p:sp><p:nvSpPr><p:cNvPr id="$id" name="Shape $id"/><p:cNvSpPr/><p:nvPr/></p:nvSpPr><p:spPr>$xfrm$geom</p:spPr></p:sp>');
      }
      var pics = 0;
      for (final im in page.blocks.whereType<LayoutImage>()) {
        if (im.box.width * im.box.height > page.width * page.height * .8) continue; // a page background: the slide's picture already is it
        id++;
        pics++;
        files['ppt/media/image${i}_$pics.png'] = im.png;
        srels.write('<Relationship Id="rIdPic$pics" Type="$rt/image" Target="../media/image${i}_$pics.png"/>');
        shapes.write(
          '<p:pic><p:nvPicPr><p:cNvPr id="$id" name="Picture $id"/><p:cNvPicPr><a:picLocks noChangeAspect="1"/></p:cNvPicPr><p:nvPr/></p:nvPicPr>'
          '<p:blipFill><a:blip r:embed="rIdPic$pics"/><a:stretch><a:fillRect/></a:stretch></p:blipFill>'
          '<p:spPr><a:xfrm><a:off x="${x(im.box.left)}" y="${y(im.box.top)}"/><a:ext cx="${len(im.box.width)}" cy="${len(im.box.height)}"/></a:xfrm><a:prstGeom prst="rect"><a:avLst/></a:prstGeom></p:spPr></p:pic>',
        );
      }
    }
    String run(StyledRun r) =>
        '<a:r><a:rPr lang="${rtl.hasMatch(r.text) ? 'ar-SA' : 'en-US'}" sz="${(r.size * k * 100).round().clamp(100, 400000)}" b="${r.bold ? 1 : 0}" i="${r.italic ? 1 : 0}" dirty="0">'
        '<a:solidFill><a:srgbClr val="${_hex(r.argb)}"/></a:solidFill><a:latin typeface="${_esc(r.font)}"/><a:cs typeface="${_esc(r.font)}"/></a:rPr>'
        '<a:t>${_esc(r.text.replaceAll('\t', '    '))}</a:t></a:r>';
    // Text parts: a line with wide gaps (label ⟶ value, columns) is one part per gap, each where the PDF drew it.
    final parts = <({double left, double right, double top, double height, bool rtl, List<StyledRun> runs})>[];
    for (final l in page.lines) {
      final starts = <(double, List<StyledRun>)>[(l.box.left, [])];
      for (final r in l.runs) {
        final pieces = l.rtl || l.tabs.isEmpty ? [r.text] : r.text.split('\t');
        for (final (n, t) in pieces.indexed) {
          if (n > 0 && starts.length - 1 < l.tabs.length) starts.add((l.tabs[starts.length - 1], []));
          if (t.isNotEmpty) starts.last.$2.add(r.withText(t));
        }
      }
      for (final (n, (left, runs)) in starts.indexed) {
        if (runs.isEmpty) continue;
        parts.add((left: left, right: n + 1 < starts.length ? starts[n + 1].$1 : l.box.right, top: l.box.top, height: l.box.height, rtl: l.rtl, runs: runs));
      }
    }
    // Consecutive lines at the same left edge (right edge for Arabic) and a steady pitch make one text box with a
    // paragraph per line, so a paragraph is edited as one.
    final boxes = <List<({double left, double right, double top, double height, bool rtl, List<StyledRun> runs})>>[];
    for (final p in parts) {
      final g = boxes.isEmpty ? null : boxes.last;
      final prev = g?.last;
      final size = prev == null ? 0.0 : prev.runs.map((r) => r.size).reduce(math.max);
      final pitch = prev == null ? 0.0 : p.top - prev.top;
      final edge = prev == null ? 0.0 : (p.rtl ? (p.right - prev.right).abs() : (p.left - prev.left).abs());
      final steady = g == null || g.length < 2 || (pitch - (g.last.top - g[g.length - 2].top)).abs() < 1;
      if (prev != null && p.rtl == prev.rtl && edge < 1.5 && pitch > size * .8 && pitch < size * 2.2 && steady) {
        g!.add(p);
      } else {
        boxes.add([p]);
      }
    }
    final fill = scanned ? '<a:solidFill><a:srgbClr val="FFFFFF"/></a:solidFill>' : '<a:noFill/>';
    for (final g in boxes) {
      id++;
      final left = g.map((p) => p.left).reduce(math.min), right = g.map((p) => p.right).reduce(math.max);
      final height = g.last.top + g.last.height - g.first.top;
      final paras = StringBuffer();
      for (final (n, p) in g.indexed) {
        // Exact line pitch: each line sits where it did in the PDF.
        final line = n == 0 ? p.height : p.top - g[n - 1].top;
        paras.write(
          '<a:p><a:pPr algn="${p.rtl ? 'r' : 'l'}"${p.rtl ? ' rtl="1"' : ''}><a:lnSpc><a:spcPts val="${(line * k * 100).round().clamp(100, 158400)}"/></a:lnSpc><a:spcBef><a:spcPts val="0"/></a:spcBef></a:pPr>${p.runs.map(run).join()}</a:p>',
        );
      }
      shapes.write(
        '<p:sp><p:nvSpPr><p:cNvPr id="$id" name="Text $id"/><p:cNvSpPr txBox="1"/><p:nvPr/></p:nvSpPr>'
        '<p:spPr><a:xfrm><a:off x="${x(left)}" y="${y(g.first.top)}"/><a:ext cx="${len(right - left)}" cy="${len(height)}"/></a:xfrm><a:prstGeom prst="rect"><a:avLst/></a:prstGeom>$fill</p:spPr>'
        '<p:txBody><a:bodyPr wrap="none" lIns="0" tIns="0" rIns="0" bIns="0" anchor="${g.length > 1 ? 't' : 'ctr'}"><a:noAutofit/></a:bodyPr><a:lstStyle/>$paras</p:txBody></p:sp>',
      );
    }
    files['ppt/slides/slide$i.xml'] =
        '$_xmlHead<p:sld $ns><p:cSld><p:spTree><p:nvGrpSpPr><p:cNvPr id="1" name=""/><p:cNvGrpSpPr/><p:nvPr/></p:nvGrpSpPr><p:grpSpPr/>$shapes'
        '</p:spTree></p:cSld><p:clrMapOvr><a:masterClrMapping/></p:clrMapOvr></p:sld>';
    files['ppt/slides/_rels/slide$i.xml.rels'] = '$_xmlHead<Relationships $relNs>$srels</Relationships>';
  }
  return _zip(files);
}

// Layout-aware DOCX reader for Office → PDF: styles.xml inheritance (docDefaults → table style → numbering → paragraph
// style → character style → direct), numbering.xml (bullets and counters), sections (page size, margins, columns,
// headers/footers with PAGE / NUMPAGES fields), paragraph and run formatting, tables (grid, spans, vertical merges,
// shading, borders), inline and anchored pictures, text boxes, charts and SmartArt (through pptx_read's DrawingML
// reader), footnotes (marks + notes for the page bottom) and endnotes (at the document end), page breaks, bidi.
// Output: [DocxDocument] built from the shared model in office_layout.dart. Not reproduced: comments, fields other
// than PAGE/NUMPAGES (their cached result text is kept), EMF/WMF pictures, custom tab stops.
import 'dart:typed_data';

import 'package:archive/archive.dart';
import 'package:xml/xml.dart';

import '../errors/pdf_nova_failure.dart';
import 'office_layout.dart';
import 'pptx_read.dart';

class DocxSection {
  DocxSection({
    required this.width,
    required this.height,
    required this.margins,
    required this.headerDist,
    required this.footerDist,
    required this.blocks,
    this.header,
    this.footer,
    this.firstHeader,
    this.firstFooter,
    this.titlePage = false,
    this.pageStart,
  });
  final double width, height; // pt
  final List<double> margins; // left, top, right, bottom
  final double headerDist, footerDist; // header / footer distance from the page edge
  final List<OfficeBlock> blocks;
  final List<OfficeBlock>? header, footer, firstHeader, firstFooter;
  final bool titlePage;
  final int? pageStart; // w:pgNumType w:start
  double get textWidth => width - margins[0] - margins[2];
}

class DocxDocument {
  const DocxDocument(this.sections, {this.footnoteSeparator = const []});
  final List<DocxSection> sections;
  final List<OfficeBlock> footnoteSeparator; // drawn above the footnotes of a page
  Iterable<OfficeBlock> get allBlocks => sections.expand((s) => [...s.blocks, ...?s.header, ...?s.footer, ...?s.firstHeader, ...?s.firstFooter]);
}

// ------------------------------------------------------------------------------------------------ property sets

class _RPr {
  String? font, csFont;
  double? size, sizeCs, spacing;
  bool? bold, italic, underline, strike, caps, vanish, rtl;
  int? color, highlight, vertAlign;

  _RPr merge(_RPr? o) {
    if (o == null) return this;
    return _RPr()
      ..font = o.font ?? font
      ..csFont = o.csFont ?? csFont
      ..size = o.size ?? size
      ..sizeCs = o.sizeCs ?? sizeCs
      ..spacing = o.spacing ?? spacing
      ..bold = o.bold ?? bold
      ..italic = o.italic ?? italic
      ..underline = o.underline ?? underline
      ..strike = o.strike ?? strike
      ..caps = o.caps ?? caps
      ..vanish = o.vanish ?? vanish
      ..rtl = o.rtl ?? rtl
      ..color = o.color ?? color
      ..highlight = o.highlight ?? highlight
      ..vertAlign = o.vertAlign ?? vertAlign;
  }

  OfficeRun run(String text) {
    final isRtl = rtl == true || rtlScript.hasMatch(text);
    return OfficeRun(
      caps == true ? text.toUpperCase() : text,
      font: isRtl ? (csFont ?? font) : font,
      size: (isRtl ? (sizeCs ?? size) : size) ?? 11,
      bold: bold ?? false,
      italic: italic ?? false,
      underline: underline ?? false,
      strike: strike ?? false,
      color: color ?? 0xFF000000,
      highlight: highlight,
      vertAlign: vertAlign ?? 0,
      spacing: spacing ?? 0,
    );
  }
}

class _PPr {
  OfficeAlign? align;
  double? left, right, firstLine, hanging, before, after, line;
  String? lineRule, numId;
  int? ilvl;
  bool? keepNext, pageBreakBefore, bidi, contextualSpacing;
  int? fill;
  _RPr? markRPr; // paragraph-mark run properties (pPr/rPr): the style of an empty paragraph / list marker

  _PPr merge(_PPr? o) {
    if (o == null) return this;
    return _PPr()
      ..align = o.align ?? align
      ..left = o.left ?? left
      ..right = o.right ?? right
      ..firstLine = o.firstLine ?? firstLine
      ..hanging = o.hanging ?? hanging
      ..before = o.before ?? before
      ..after = o.after ?? after
      ..line = o.line ?? line
      ..lineRule = o.lineRule ?? lineRule
      ..numId = o.numId ?? numId
      ..ilvl = o.ilvl ?? ilvl
      ..keepNext = o.keepNext ?? keepNext
      ..pageBreakBefore = o.pageBreakBefore ?? pageBreakBefore
      ..bidi = o.bidi ?? bidi
      ..contextualSpacing = o.contextualSpacing ?? contextualSpacing
      ..fill = o.fill ?? fill
      ..markRPr = markRPr == null ? o.markRPr : markRPr!.merge(o.markRPr);
  }
}

class _Style {
  _Style(this.id, this.type, this.basedOn, this.rpr, this.ppr, this.tblPr);
  final String id, type;
  final String? basedOn;
  final _RPr rpr;
  final _PPr ppr;
  final XmlElement? tblPr;
}

class _Lvl {
  _Lvl(this.numFmt, this.lvlText, this.start, this.ppr, this.rpr);
  final String numFmt, lvlText;
  final int start;
  final _PPr ppr;
  final _RPr rpr;
}

const _highlights = {
  'yellow': 0xFFFFFF00,
  'green': 0xFF00FF00,
  'cyan': 0xFF00FFFF,
  'magenta': 0xFFFF00FF,
  'blue': 0xFF0000FF,
  'red': 0xFFFF0000,
  'darkBlue': 0xFF000080,
  'darkCyan': 0xFF008080,
  'darkGreen': 0xFF008000,
  'darkMagenta': 0xFF800080,
  'darkRed': 0xFF800000,
  'darkYellow': 0xFF808000,
  'darkGray': 0xFF808080,
  'lightGray': 0xFFC0C0C0,
  'black': 0xFF000000,
};

// ------------------------------------------------------------------------------------------------ reader

class _Docx {
  _Docx(this.a) : theme = _findTheme(a) {
    colors = themeColors(theme);
    fonts = themeFonts(theme);
    _readStyles();
    _readNumbering();
  }

  final Archive a;
  final XmlDocument? theme;
  late final Map<String, int> colors;
  late final Map<String, String> fonts;
  final styles = <String, _Style>{};
  final _resolved = <String, (_RPr, _PPr)>{};
  _RPr defaultRPr = _RPr();
  _PPr defaultPPr = _PPr();
  String? defaultParaStyle, defaultTableStyle;
  final abstractNums = <String, Map<int, _Lvl>>{};
  // Footnotes / endnotes: id → note element, numbering format (settings.xml), running numbers, the part's rels.
  late final Map<String, XmlElement> footnotes = _notes('footnotes', 'footnote'), endnotes = _notes('endnotes', 'endnote');
  late final Map<String, String> footnoteRels = _noteRels('footnotes'), endnoteRels = _noteRels('endnotes');
  late final XmlDocument? _settings = xmlPart(a, _partOf('settings') ?? 'word/settings.xml');
  late final String footnoteFmt = attr(kid(descendants(_settings, 'footnotePr').firstOrNull, 'numFmt'), 'val') ?? 'decimal';
  late final String endnoteFmt = attr(kid(descendants(_settings, 'endnotePr').firstOrNull, 'numFmt'), 'val') ?? 'lowerRoman';
  int footnoteCount = 0, endnoteCount = 0;
  final endnoteBlocks = <OfficeBlock>[]; // in reference order, set after the last section's text
  final _separators = <String, XmlElement>{}; // 'footnotes' / 'endnotes' → separator note
  final nums = <String, (String, Map<int, int>)>{}; // numId → (abstractNumId, start overrides)
  final counters = <String, List<int>>{};

  String? _partOf(String type) {
    final types = relTypesOf(a, 'word/document.xml');
    final id = types.entries.where((e) => e.value == type).firstOrNull?.key;
    return id == null ? null : relsOf(a, 'word/document.xml')[id];
  }

  Map<String, XmlElement> _notes(String type, String tag) {
    final doc = xmlPart(a, _partOf(type));
    final out = <String, XmlElement>{};
    for (final n in descendants(doc, tag)) {
      final t = attr(n, 'type');
      if (t == 'separator') _separators[type] = n;
      if (t == null || t == 'normal') out[attr(n, 'id') ?? ''] = n;
    }
    return out;
  }

  Map<String, String> _noteRels(String type) => _partOf(type)?.let((p) => relsOf(a, p)) ?? const {};

  /// Blocks of the footnote / endnote separator (an empty paragraph whose rule the renderer draws).
  List<OfficeBlock> separator(String type, double width) {
    final n = _separators[type];
    final blocks = n == null ? <OfficeBlock>[] : _Part(this, type == 'footnotes' ? footnoteRels : endnoteRels, width).blocks(n);
    return blocks.isEmpty
        ? [
            OfficePara([OfficeInlineRun(defaultRPr.run(''))], noteSeparator: true),
          ]
        : blocks;
  }

  static XmlDocument? _findTheme(Archive a) {
    final rels = relTypesOf(a, 'word/document.xml');
    final paths = relsOf(a, 'word/document.xml');
    final id = rels.entries.where((e) => e.value == 'theme').firstOrNull?.key;
    return xmlPart(a, id == null ? 'word/theme/theme1.xml' : paths[id]);
  }

  String themeFont(String? attrValue) {
    final v = attrValue ?? '';
    return (v.startsWith('major') ? fonts['major'] : fonts['minor']) ?? (v.startsWith('major') ? 'Calibri Light' : 'Calibri');
  }

  int? color(XmlElement? e) {
    if (e == null) return null;
    final tc = attr(e, 'themeColor');
    if (tc != null) {
      final key = switch (tc) {
        'text1' => 'dk1',
        'text2' => 'dk2',
        'background1' => 'lt1',
        'background2' => 'lt2',
        _ => tc,
      };
      final base = colors[key];
      if (base != null) return applyWordTintShade(base, attr(e, 'themeTint'), attr(e, 'themeShade'));
    }
    final v = attr(e, 'val') ?? attr(e, 'fill');
    if (v == null || v == 'auto') return null;
    return hexArgb(v);
  }

  _RPr rpr(XmlElement? e) {
    final r = _RPr();
    if (e == null) return r;
    for (final c in e.children.whereType<XmlElement>()) {
      switch (c.name.local) {
        case 'rFonts':
          final ascii = attr(c, 'ascii') ?? attr(c, 'hAnsi');
          final asciiTheme = attr(c, 'asciiTheme') ?? attr(c, 'hAnsiTheme');
          r.font = asciiTheme != null ? themeFont(asciiTheme) : ascii;
          final csTheme = attr(c, 'cstheme');
          r.csFont = csTheme != null ? themeFont(csTheme) : attr(c, 'cs');
        case 'sz':
          r.size = (attrNum(c, 'val') ?? 22) / 2;
        case 'szCs':
          r.sizeCs = (attrNum(c, 'val') ?? 22) / 2;
        case 'b':
          r.bold = toggleOn(c);
        case 'i':
          r.italic = toggleOn(c);
        case 'u':
          r.underline = toggleOn(c);
        case 'strike' || 'dstrike':
          r.strike = toggleOn(c);
        case 'caps' || 'smallCaps':
          r.caps = toggleOn(c);
        case 'vanish':
          r.vanish = toggleOn(c);
        case 'rtl':
          r.rtl = toggleOn(c);
        case 'color':
          r.color = color(c) ?? 0xFF000000;
        case 'highlight':
          r.highlight = _highlights[attr(c, 'val')];
        case 'shd':
          final f = attr(c, 'fill');
          if (f != null && f != 'auto') r.highlight = hexArgb(f);
        case 'vertAlign':
          r.vertAlign = switch (attr(c, 'val')) {
            'superscript' => 1,
            'subscript' => -1,
            _ => 0,
          };
        case 'spacing':
          r.spacing = twipsPt(attrNum(c, 'val') ?? 0);
      }
    }
    return r;
  }

  _PPr ppr(XmlElement? e) {
    final p = _PPr();
    if (e == null) return p;
    for (final c in e.children.whereType<XmlElement>()) {
      switch (c.name.local) {
        case 'jc':
          final v = attr(c, 'val');
          p.align = switch (v) {
            'center' => OfficeAlign.center,
            'right' || 'end' => OfficeAlign.right,
            'both' || 'distribute' => OfficeAlign.justify,
            _ => OfficeAlign.left,
          };
        case 'ind':
          final l = attrNum(c, 'left') ?? attrNum(c, 'start'), r = attrNum(c, 'right') ?? attrNum(c, 'end');
          if (l != null) p.left = twipsPt(l);
          if (r != null) p.right = twipsPt(r);
          final fl = attrNum(c, 'firstLine'), h = attrNum(c, 'hanging');
          if (fl != null) {
            p.firstLine = twipsPt(fl);
            p.hanging = 0;
          }
          if (h != null) {
            p.hanging = twipsPt(h);
            p.firstLine = 0;
          }
        case 'spacing':
          final b = attrNum(c, 'before'), af = attrNum(c, 'after'), l = attrNum(c, 'line');
          if (b != null) p.before = twipsPt(b);
          if (af != null) p.after = twipsPt(af);
          if (l != null) {
            p.line = l;
            p.lineRule = attr(c, 'lineRule') ?? 'auto';
          }
        case 'numPr':
          p.numId = attr(kid(c, 'numId'), 'val');
          p.ilvl = attrInt(kid(c, 'ilvl'), 'val') ?? 0;
        case 'keepNext':
          p.keepNext = toggleOn(c);
        case 'pageBreakBefore':
          p.pageBreakBefore = toggleOn(c);
        case 'bidi':
          p.bidi = toggleOn(c);
        case 'contextualSpacing':
          p.contextualSpacing = toggleOn(c);
        case 'shd':
          p.fill = color(c);
        case 'rPr':
          p.markRPr = rpr(c);
      }
    }
    return p;
  }

  void _readStyles() {
    final doc = xmlPart(a, 'word/styles.xml');
    if (doc == null) return;
    final dd = descendants(doc, 'docDefaults').firstOrNull;
    if (dd != null) {
      defaultRPr = rpr(kid(kid(dd, 'rPrDefault') ?? dd, 'rPr'));
      defaultPPr = ppr(kid(kid(dd, 'pPrDefault') ?? dd, 'pPr'));
    }
    defaultRPr.font ??= fonts['minor'] ?? 'Calibri';
    for (final s in descendants(doc, 'style')) {
      final id = attr(s, 'styleId');
      if (id == null) continue;
      final type = attr(s, 'type') ?? 'paragraph';
      styles[id] = _Style(id, type, attr(kid(s, 'basedOn'), 'val'), rpr(kid(s, 'rPr')), ppr(kid(s, 'pPr')), kid(s, 'tblPr'));
      if (const {'1', 'true', 'on'}.contains(attr(s, 'default'))) {
        if (type == 'paragraph') defaultParaStyle = id;
        if (type == 'table') defaultTableStyle = id;
      }
    }
  }

  /// Fully inherited (rPr, pPr) of a style, through its basedOn chain.
  (_RPr, _PPr) style(String? id, [int depth = 0]) {
    if (id == null || depth > 12) return (_RPr(), _PPr());
    final s = styles[id];
    if (s == null) return (_RPr(), _PPr());
    return _resolved[id] ??= style(s.basedOn, depth + 1).let((b) => (b.$1.merge(s.rpr), b.$2.merge(s.ppr)));
  }

  void _readNumbering() {
    final doc = xmlPart(a, 'word/numbering.xml');
    if (doc == null) return;
    for (final an in descendants(doc, 'abstractNum')) {
      final id = attr(an, 'abstractNumId');
      if (id == null) continue;
      abstractNums[id] = {
        for (final lvl in kids(an, 'lvl'))
          attrInt(lvl, 'ilvl') ?? 0: _Lvl(
            attr(kid(lvl, 'numFmt'), 'val') ?? 'decimal',
            attr(kid(lvl, 'lvlText'), 'val') ?? '',
            attrInt(kid(lvl, 'start'), 'val') ?? 1,
            ppr(kid(lvl, 'pPr')),
            rpr(kid(lvl, 'rPr')),
          ),
      };
    }
    for (final n in descendants(doc, 'num')) {
      final id = attr(n, 'numId'), aid = attr(kid(n, 'abstractNumId'), 'val');
      if (id == null || aid == null) continue;
      nums[id] = (aid, {for (final o in kids(n, 'lvlOverride')) attrInt(o, 'ilvl') ?? 0: attrInt(kid(o, 'startOverride'), 'val') ?? 1});
    }
  }

  _Lvl? level(String? numId, int ilvl) {
    final n = nums[numId];
    if (n == null) return null;
    return abstractNums[n.$1]?[ilvl];
  }

  /// Advances the counter for (numId, ilvl) and returns the marker text ("•", "1.", "a)").
  String marker(String numId, int ilvl, _Lvl lvl) {
    final n = nums[numId]!;
    final c = counters.putIfAbsent(numId, () => List.filled(9, 0));
    if (c[ilvl] == 0) c[ilvl] = (n.$2[ilvl] ?? abstractNums[n.$1]?[ilvl]?.start ?? 1) - 1;
    c[ilvl]++;
    for (var i = ilvl + 1; i < 9; i++) {
      c[i] = 0;
    }
    if (lvl.numFmt == 'bullet') return mapSymbolChars(lvl.lvlText.isEmpty ? '•' : lvl.lvlText);
    if (lvl.numFmt == 'none') return '';
    return lvl.lvlText.replaceAllMapped(RegExp(r'%(\d)'), (m) {
      final l = int.parse(m.group(1)!) - 1;
      final fmt = abstractNums[n.$1]?[l]?.numFmt ?? 'decimal';
      final v = c[l] == 0 ? 1 : c[l];
      return formatListNumber(v, fmt);
    });
  }
}

/// Parses one part (document body, header, footer, text box) with its own relationships.
class _Part {
  _Part(this.d, this.rels, this.textWidth, {this.noteMark});
  final _Docx d;
  final Map<String, String> rels;
  final double textWidth;
  final String? noteMark; // number of the footnote / endnote this part is (its w:footnoteRef / w:endnoteRef)

  // ---- paragraphs

  List<OfficeBlock> paragraph(XmlElement p, {_RPr? baseR, _PPr? baseP}) {
    final ppr = kid(p, 'pPr');
    final styleId = attr(kid(ppr, 'pStyle'), 'val') ?? d.defaultParaStyle;
    final (sR, sP) = d.style(styleId);
    final direct = d.ppr(ppr);
    var pp = d.defaultPPr.merge(baseP).merge(sP);
    final numId = direct.numId ?? pp.numId;
    final ilvl = direct.ilvl ?? pp.ilvl ?? 0;
    final lvl = numId == null || numId == '0' ? null : d.level(numId, ilvl);
    if (lvl != null) pp = pp.merge(lvl.ppr);
    pp = pp.merge(direct);
    final runBase = d.defaultRPr.merge(baseR).merge(sR);
    final rtl = pp.bidi == true;
    final blocks = <OfficeBlock>[];
    var inlines = <OfficeInline>[];
    String? marker;
    OfficeRun? markerRun;
    if (lvl != null) {
      marker = d.marker(numId!, ilvl, lvl);
      markerRun = runBase.merge(pp.markRPr).merge(lvl.rpr).run('');
      // Symbol / Wingdings glyphs are mapped to Unicode and drawn with the symbol face; the name is kept for the line
      // pitch (Word's bullet lines take the Symbol font's taller metrics).
      if (lvl.numFmt == 'bullet' && !RegExp('^(symbol|wingdings)', caseSensitive: false).hasMatch(markerRun.font ?? '')) markerRun = markerRun.copyWith(font: 'Liberation Sans');
    }
    // Fields: fldSimple, or fldChar begin / instrText / separate / result runs / end.
    var fieldDepth = 0;
    var instr = StringBuffer();
    var inResult = false;
    final result = <OfficeInline>[];
    OfficeRun? fieldStyle;
    var separator = false; // a note separator paragraph

    // In a bidi paragraph Word reads jc as logical, left/right included (jc="right" lands on the left edge, as in Word's
    // own PDF of docx_text_styles); the model is visual.
    final align = pp.align == null
        ? (rtl ? OfficeAlign.right : OfficeAlign.left)
        : (rtl ? (pp.align == OfficeAlign.left ? OfficeAlign.right : (pp.align == OfficeAlign.right ? OfficeAlign.left : pp.align!)) : pp.align!);
    OfficePara para(List<OfficeInline> ins, {bool first = true}) => OfficePara(
      ins,
      align: align,
      indentLeft: pp.left ?? 0,
      indentRight: pp.right ?? 0,
      firstLine: pp.firstLine ?? 0,
      hanging: pp.hanging ?? 0,
      before: first ? (pp.before ?? 0) : 0,
      after: pp.after ?? 0,
      lineMultiple: pp.lineRule == 'auto' || pp.lineRule == null ? (pp.line ?? 240) / 240 : 1,
      lineExact: pp.lineRule == 'exact' || pp.lineRule == 'atLeast' ? twipsPt(pp.line ?? 240) : null,
      marker: first ? marker : null,
      markerRun: markerRun,
      keepNext: pp.keepNext ?? false,
      pageBreakBefore: first && (pp.pageBreakBefore ?? false),
      rtl: rtl,
      fill: pp.fill,
      contextualSpacing: pp.contextualSpacing ?? false,
      styleId: styleId,
      noteSeparator: separator,
    );

    void endField() {
      final i = instr.toString().trim().toUpperCase();
      final field = i.startsWith('PAGE') && !i.startsWith('PAGEREF') ? 'PAGE' : (i.startsWith('NUMPAGES') || i.startsWith('SECTIONPAGES') ? 'NUMPAGES' : null);
      if (field != null) {
        final cached = result.whereType<OfficeInlineRun>().map((r) => r.run.text).join();
        inlines.add(OfficeInlineRun((result.whereType<OfficeInlineRun>().firstOrNull?.run ?? fieldStyle ?? runBase.run('')).copyWith(text: cached, field: field)));
      } else {
        inlines.addAll(result);
      }
      result.clear();
      instr = StringBuffer();
      inResult = false;
      fieldStyle = null;
    }

    void emit(OfficeInline i) => (inResult ? result : inlines).add(i);

    void run(XmlElement r, {_RPr? extra}) {
      final rp = runBase.merge(extra).merge(d.style(attr(kid(kid(r, 'rPr'), 'rStyle'), 'val')).$1).merge(d.rpr(kid(r, 'rPr')));
      if (rp.vanish == true) return;
      for (final c in r.children.whereType<XmlElement>()) {
        switch (c.name.local) {
          case 't':
            if (fieldDepth > 0 && !inResult) break;
            emit(OfficeInlineRun(rp.run(c.innerText)));
          case 'tab':
            emit(OfficeInlineRun(rp.run('\t')));
          case 'cr':
            emit(OfficeInlineRun(rp.run('\n')));
          case 'noBreakHyphen':
            emit(OfficeInlineRun(rp.run('‑')));
          case 'sym':
            final code = int.tryParse(attr(c, 'char') ?? '', radix: 16);
            if (code != null) emit(OfficeInlineRun(rp.run(mapSymbolChars(String.fromCharCode(code | 0xF000)))));
          case 'br':
            if (attr(c, 'type') == 'page') {
              final first = blocks.isEmpty;
              if (inlines.isNotEmpty || first) blocks.add(para(inlines, first: first));
              blocks.add(OfficePageBreak());
              inlines = [];
            } else {
              emit(OfficeInlineRun(rp.run('\n')));
            }
          case 'fldChar':
            switch (attr(c, 'fldCharType')) {
              case 'begin':
                fieldDepth++;
                fieldStyle = rp.run('');
              case 'separate':
                if (fieldDepth == 1) inResult = true;
              case 'end':
                if (fieldDepth > 0) fieldDepth--;
                if (fieldDepth == 0) endField();
            }
          case 'instrText':
            if (fieldDepth > 0) instr.write(c.innerText);
          case 'footnoteReference' || 'endnoteReference':
            final foot = c.name.local == 'footnoteReference';
            final note = (foot ? d.footnotes : d.endnotes)[attr(c, 'id') ?? ''];
            if (note == null) break;
            final n = foot ? ++d.footnoteCount : ++d.endnoteCount;
            final mark = formatListNumber(n, foot ? d.footnoteFmt : d.endnoteFmt);
            final blocks = _Part(d, foot ? d.footnoteRels : d.endnoteRels, textWidth, noteMark: mark).blocks(note);
            final custom = const {'1', 'true', 'on'}.contains(attr(c, 'customMarkFollows')); // the mark is the next run's text
            if (foot) {
              emit(OfficeInlineRun(rp.run(custom ? '' : mark).copyWith(note: blocks)));
            } else {
              d.endnoteBlocks.addAll(blocks);
              if (!custom) emit(OfficeInlineRun(rp.run(mark)));
            }
          case 'footnoteRef' || 'endnoteRef':
            emit(OfficeInlineRun(rp.run(noteMark ?? '')));
          case 'separator' || 'continuationSeparator':
            separator = true;
          case 'drawing' || 'pict' || 'object':
            for (final i in drawing(c)) {
              emit(i);
            }
          case 'AlternateContent':
            final choice = kid(c, 'Choice');
            if (choice != null) {
              for (final x in choice.children.whereType<XmlElement>()) {
                if (x.name.local == 'drawing') {
                  for (final i in drawing(x)) {
                    emit(i);
                  }
                }
              }
            }
        }
      }
    }

    void walk(XmlElement e) {
      for (final c in e.children.whereType<XmlElement>()) {
        switch (c.name.local) {
          case 'r':
            run(c);
          case 'fldSimple':
            final i = (attr(c, 'instr') ?? '').trim().toUpperCase();
            final field = i.startsWith('PAGE') && !i.startsWith('PAGEREF') ? 'PAGE' : (i.startsWith('NUMPAGES') ? 'NUMPAGES' : null);
            final before = inlines.length;
            walk(c);
            if (field != null) {
              final cached = inlines.sublist(before).whereType<OfficeInlineRun>().map((r) => r.run.text).join();
              final style = inlines.sublist(before).whereType<OfficeInlineRun>().firstOrNull?.run ?? runBase.run('');
              inlines.removeRange(before, inlines.length);
              inlines.add(OfficeInlineRun(style.copyWith(text: cached, field: field)));
            }
          case 'hyperlink' || 'ins' || 'smartTag' || 'sdt' || 'sdtContent' || 'customXml' || 'bdo' || 'dir':
            walk(c);
          default:
            break; // del, bookmarks, proofErr, pPr, …
        }
      }
    }

    walk(p);
    if (fieldDepth > 0) endField();
    if (inlines.isNotEmpty || blocks.isEmpty) {
      // An empty paragraph still takes a line: give it the paragraph mark's size.
      if (inlines.isEmpty) inlines.add(OfficeInlineRun(runBase.merge(pp.markRPr).run('')));
      blocks.add(para(inlines, first: blocks.isEmpty));
    }
    return blocks;
  }

  // ---- drawings (DrawingML inline / anchor, VML pict)

  List<OfficeInline> drawing(XmlElement c) {
    final out = <OfficeInline>[];
    for (final holder in [...kids(c, 'inline'), ...kids(c, 'anchor')]) {
      final anchored = holder.name.local == 'anchor';
      final ext = kid(holder, 'extent');
      final w = emuPt(attrNum(ext, 'cx') ?? 0), h = emuPt(attrNum(ext, 'cy') ?? 0);
      var wrap = OfficeWrap.inline;
      var x = 0.0, y = 0.0;
      var align = OfficeAlign.left;
      if (anchored) {
        final wrapKind = holder.children.whereType<XmlElement>().map((e) => e.name.local).firstWhere((n) => n.startsWith('wrap'), orElse: () => 'wrapNone');
        final behind = attr(holder, 'behindDoc') == '1';
        wrap = wrapKind == 'wrapNone' || behind ? OfficeWrap.overlay : OfficeWrap.block;
        final ph = kid(holder, 'positionH'), pv = kid(holder, 'positionV');
        x = emuPt(attrNum(kid(ph, 'posOffset'), '') ?? double.tryParse(kid(ph, 'posOffset')?.innerText ?? '') ?? 0);
        y = emuPt(double.tryParse(kid(pv, 'posOffset')?.innerText ?? '') ?? 0);
        if (attr(ph, 'relativeFrom') == 'page') x -= 0; // page-relative: approximated as column-relative
        align = switch (kid(ph, 'align')?.innerText) {
          'center' => OfficeAlign.center,
          'right' => OfficeAlign.right,
          _ => x > textWidth * .6 ? OfficeAlign.right : (x > textWidth * .25 ? OfficeAlign.center : OfficeAlign.left),
        };
        if (wrap == OfficeWrap.overlay && (x > textWidth || y > 2000)) wrap = OfficeWrap.block;
      }
      final data = descendants(holder, 'graphicData').firstOrNull;
      final uri = attr(data, 'uri') ?? '';
      if (data != null && (uri.endsWith('/chart') || uri.endsWith('/diagram')) && w > 0 && h > 0) {
        final items = readOfficeGraphic(d.a, rels, data, w, h, d.theme);
        if (items.isNotEmpty) {
          out.add(OfficeGraphic(items, w, h, pptxItemFonts(items), wrap: wrap, x: x, y: y, align: align));
          continue;
        }
      }
      final blip = descendants(holder, 'blip').firstOrNull;
      final bytes = blip == null ? null : binPart(d.a, rels[relAttr(blip, 'embed') ?? '']);
      if (bytes != null && w > 0 && h > 0) {
        out.add(OfficeImage(bytes, w, h, wrap: wrap, x: x, y: y, align: align));
        continue;
      }
      final txbx = descendants(holder, 'txbxContent').firstOrNull;
      if (txbx != null) {
        final spPr = descendants(holder, 'spPr').firstOrNull;
        final fill = spPr == null ? null : hexArgb(attr(kid(kid(spPr, 'solidFill'), 'srgbClr'), 'val'));
        final ln = spPr == null ? null : kid(spPr, 'ln');
        final lnColor = ln == null || kid(ln, 'noFill') != null ? null : hexArgb(attr(kid(kid(ln, 'solidFill'), 'srgbClr'), 'val'));
        out.add(
          OfficeTextBox(
            _Part(d, rels, w > 0 ? w - 14.4 : textWidth).blocks(txbx),
            w > 0 ? w : textWidth,
            h,
            wrap: wrap == OfficeWrap.inline ? OfficeWrap.block : wrap,
            x: x,
            y: y,
            fill: fill,
            border: lnColor == null ? null : OfficeSide(emuPt(attrNum(ln, 'w') ?? 9525), lnColor),
          ),
        );
      }
    }
    // VML (w:pict): v:shape with v:imagedata or v:textbox.
    for (final shape in [...descendants(c, 'shape'), ...descendants(c, 'rect')]) {
      final style = attr(shape, 'style') ?? '';
      double dim(String k) =>
          RegExp('$k:([\\d.]+)(pt|in|cm|px)?').firstMatch(style)?.let((m) {
            final v = double.parse(m.group(1)!);
            return switch (m.group(2)) {
              'in' => v * 72,
              'cm' => v * 28.35,
              'px' => v * .75,
              _ => v,
            };
          }) ??
          0;
      final w = dim('width'), h = dim('height');
      final absolute = style.contains('position:absolute');
      final img = descendants(shape, 'imagedata').firstOrNull;
      final bytes = img == null ? null : binPart(d.a, rels[relAttr(img, 'id') ?? ''] ?? rels[relAttr(img, 'href') ?? '']);
      if (bytes != null && w > 0 && h > 0) {
        out.add(OfficeImage(bytes, w, h, wrap: absolute ? OfficeWrap.block : OfficeWrap.inline, x: dim('margin-left'), y: dim('margin-top')));
        continue;
      }
      final txbx = descendants(shape, 'txbxContent').firstOrNull;
      if (txbx != null) {
        final fill = attr(shape, 'fillcolor')?.let((v) => hexArgb(v.split(' ').first));
        out.add(
          OfficeTextBox(
            _Part(d, rels, w > 0 ? w - 14.4 : textWidth).blocks(txbx),
            w > 0 ? w : textWidth,
            h,
            wrap: OfficeWrap.block,
            x: dim('margin-left'),
            y: dim('margin-top'),
            fill: fill,
            border: attr(shape, 'stroked') == 'f' ? null : const OfficeSide(.75, 0xFF000000),
          ),
        );
      }
    }
    return out;
  }

  // ---- tables

  OfficeSide? side(XmlElement? b) {
    if (b == null) return null;
    final v = attr(b, 'val');
    if (v == null || v == 'nil' || v == 'none') return null;
    final sz = (attrNum(b, 'sz') ?? 4) / 8;
    final color = d.color(b) ?? 0xFF000000;
    return OfficeSide(v == 'double' ? sz * 2.5 : (sz < .5 ? .5 : sz), color, dashed: v.contains('dash') || v == 'dotted');
  }

  OfficeTable? table(XmlElement t, {_RPr? baseR, _PPr? baseP}) {
    final tblPr = kid(t, 'tblPr');
    final styleId = attr(kid(tblPr, 'tblStyle'), 'val') ?? d.defaultTableStyle;
    final st = d.styles[styleId];
    final (sR, sP) = d.style(styleId);
    final cellR = (baseR ?? _RPr()).merge(sR), cellP = (baseP ?? _PPr()).merge(sP);
    XmlElement? borders(XmlElement? pr) => pr == null ? null : kid(pr, 'tblBorders');
    final tb = borders(tblPr) ?? borders(st?.tblPr);
    final tblSides = {
      for (final k in ['top', 'left', 'bottom', 'right', 'insideH', 'insideV']) k: side(kid(tb, k) ?? (tb == null ? null : kid(tb, k == 'left' ? 'start' : (k == 'right' ? 'end' : k)))),
    };
    final mar = kid(tblPr, 'tblCellMar') ?? (st?.tblPr == null ? null : kid(st!.tblPr!, 'tblCellMar'));
    double marOf(String k, double def) => twipsPt(attrNum(kid(mar, k) ?? kid(mar, k == 'left' ? 'start' : (k == 'right' ? 'end' : k)), 'w') ?? def * 20);
    final padding = [marOf('left', 5.4), marOf('top', 0), marOf('right', 5.4), marOf('bottom', 0)];
    final rowsXml = kids(t, 'tr').toList();
    if (rowsXml.isEmpty) return null;
    // Grid: tblGrid, else the first row's tcW, else equal columns.
    var grid = [for (final g in kids(kid(t, 'tblGrid') ?? t, 'gridCol')) twipsPt(attrNum(g, 'w') ?? 0)];
    final span0 = [for (final tc in kids(rowsXml.first, 'tc')) attrInt(kid(kid(tc, 'tcPr'), 'gridSpan'), 'val') ?? 1];
    final ncols = grid.isNotEmpty ? grid.length : span0.fold(0, (a, b) => a + b);
    if (grid.isEmpty || grid.every((w) => w == 0)) {
      final widths = <double>[];
      for (final tc in kids(rowsXml.first, 'tc')) {
        final tcW = kid(kid(tc, 'tcPr'), 'tcW');
        final w = attr(tcW, 'type') == 'dxa' ? twipsPt(attrNum(tcW, 'w') ?? 0) : 0.0;
        final n = attrInt(kid(kid(tc, 'tcPr'), 'gridSpan'), 'val') ?? 1;
        for (var i = 0; i < n; i++) {
          widths.add(w / n);
        }
      }
      grid = widths.length == ncols && widths.every((w) => w > 0) ? widths : List.filled(ncols == 0 ? 1 : ncols, textWidth / (ncols == 0 ? 1 : ncols));
    }
    final tblW = kid(tblPr, 'tblW');
    if (attr(tblW, 'type') == 'pct') {
      final pct = (attrNum(tblW, 'w') ?? 5000) / 5000;
      final total = grid.fold(0.0, (a, b) => a + b);
      if (total > 0) grid = [for (final w in grid) w / total * textWidth * pct];
    }
    final total = grid.fold(0.0, (a, b) => a + b);
    if (total > textWidth + 1) grid = [for (final w in grid) w / total * textWidth];
    final rows = <OfficeRow>[];
    for (final (ri, tr) in rowsXml.indexed) {
      final trPr = kid(tr, 'trPr');
      final hEl = kid(trPr, 'trHeight');
      final h = twipsPt(attrNum(hEl, 'val') ?? 0);
      final cells = <OfficeCell>[];
      var col = 0;
      final tcs = kids(tr, 'tc').toList();
      for (final (ci, tc) in tcs.indexed) {
        final tcPr = kid(tc, 'tcPr');
        final span = attrInt(kid(tcPr, 'gridSpan'), 'val') ?? 1;
        final vm = kid(tcPr, 'vMerge');
        final vMerge = vm == null ? OfficeVMerge.none : (attr(vm, 'val') == 'restart' ? OfficeVMerge.restart : OfficeVMerge.cont);
        final tcb = kid(tcPr, 'tcBorders');
        final first = ci == 0, last = ci == tcs.length - 1, top = ri == 0, bottom = ri == rowsXml.length - 1;
        OfficeSide? sideOf(String own, String edge, String inner, bool isEdge) {
          final o = kid(tcb, own) ?? kid(tcb, own == 'left' ? 'start' : (own == 'right' ? 'end' : own));
          if (o != null) return side(o);
          return isEdge ? tblSides[edge] : tblSides[inner];
        }

        final shd = kid(tcPr, 'shd');
        final fill = shd == null ? null : (attr(shd, 'fill') == 'auto' || attr(shd, 'fill') == null ? null : hexArgb(attr(shd, 'fill')));
        final cm = kid(tcPr, 'tcMar');
        final pad = cm == null
            ? padding
            : [
                for (final (i, k) in ['left', 'top', 'right', 'bottom'].indexed) kid(cm, k)?.let((e) => twipsPt(attrNum(e, 'w') ?? 0)) ?? padding[i],
              ];
        cells.add(
          OfficeCell(
            blocks(tc, baseR: cellR, baseP: cellP),
            colSpan: span,
            vMerge: vMerge,
            fill: fill,
            borders: OfficeBorders(
              left: sideOf('left', 'left', 'insideV', first),
              top: sideOf('top', 'top', 'insideH', top),
              right: sideOf('right', 'right', 'insideV', last),
              bottom: sideOf('bottom', 'bottom', 'insideH', bottom),
            ),
            padding: pad,
            vAlign: switch (attr(kid(tcPr, 'vAlign'), 'val')) {
              'center' => OfficeVAlign.center,
              'bottom' => OfficeVAlign.bottom,
              _ => OfficeVAlign.top,
            },
          ),
        );
        col += span;
      }
      if (col < grid.length) cells.add(OfficeCell([], colSpan: grid.length - col));
      rows.add(OfficeRow(cells, minHeight: attr(hEl, 'hRule') == 'exact' ? 0 : h, exactHeight: attr(hEl, 'hRule') == 'exact' ? h : null, header: toggleOn(kid(trPr, 'tblHeader'))));
    }
    final jc = attr(kid(tblPr, 'jc'), 'val');
    return OfficeTable(
      grid,
      rows,
      indent: twipsPt(attrNum(kid(tblPr, 'tblInd'), 'w') ?? 0),
      align: jc == 'center' ? OfficeAlign.center : (jc == 'right' || jc == 'end' ? OfficeAlign.right : OfficeAlign.left),
    );
  }

  // ---- block containers (body, cell, text box, sdtContent)

  List<OfficeBlock> blocks(XmlElement container, {_RPr? baseR, _PPr? baseP}) => blocksOf(container.children.whereType<XmlElement>(), baseR: baseR, baseP: baseP);

  List<OfficeBlock> blocksOf(Iterable<XmlElement> elements, {_RPr? baseR, _PPr? baseP}) {
    final out = <OfficeBlock>[];
    for (final e in elements) {
      switch (e.name.local) {
        case 'p':
          out.addAll(paragraph(e, baseR: baseR, baseP: baseP));
        case 'tbl':
          final t = table(e, baseR: baseR, baseP: baseP);
          if (t != null) out.add(t);
        case 'sdt' || 'sdtContent' || 'customXml' || 'AlternateContent' || 'Choice':
          out.addAll(blocks(e, baseR: baseR, baseP: baseP));
      }
    }
    return out;
  }
}

// ------------------------------------------------------------------------------------------------ sections

DocxDocument readDocxLayout(Uint8List bytes) {
  final a = ooxmlUnzip(bytes);
  final doc = xmlPart(a, 'word/document.xml');
  if (doc == null) throw const PdfNovaFailure(FailureKind.unsupportedFile, detail: 'no word/document.xml');
  final d = _Docx(a);
  final rels = relsOf(a, 'word/document.xml');
  final body = descendants(doc, 'body').firstOrNull;
  if (body == null) return const DocxDocument([]);
  final sections = <DocxSection>[];
  var pending = <XmlElement>[]; // body elements of the section being collected
  List<OfficeBlock>? prevHeader, prevFooter, prevFirstHeader, prevFirstFooter;

  void flush(XmlElement? sectPr) {
    // A duplicated w:cols (python-docx does that) is resolved like Word: the last one wins.
    final pgSz = kid(sectPr, 'pgSz'), pgMar = kid(sectPr, 'pgMar'), cols = kids(sectPr, 'cols').lastOrNull;
    final w = twipsPt(attrNum(pgSz, 'w') ?? 12240), h = twipsPt(attrNum(pgSz, 'h') ?? 15840);
    final margins = [
      for (final k in ['left', 'top', 'right', 'bottom']) twipsPt(attrNum(pgMar, k) ?? 1440),
    ];
    final headerDist = twipsPt(attrNum(pgMar, 'header') ?? 720), footerDist = twipsPt(attrNum(pgMar, 'footer') ?? 720);
    final textWidth = w - margins[0] - margins[2];
    final n = attrInt(cols, 'num') ?? 1;
    final space = twipsPt(attrNum(cols, 'space') ?? 720);
    final part = _Part(d, rels, n > 1 ? (textWidth - space * (n - 1)) / n : textWidth);
    var blocks = part.blocksOf(pending);
    if (n > 1) blocks = [OfficeColumns(blocks, n, space)];
    List<OfficeBlock>? hf(String kind, String type) {
      for (final ref in kids(sectPr, '${kind}Reference')) {
        if (attr(ref, 'type') != type) continue;
        final path = rels[relAttr(ref, 'id') ?? ''];
        final x = xmlPart(a, path);
        if (x == null || path == null) continue;
        return _Part(d, relsOf(a, path), textWidth).blocks(x.rootElement);
      }
      return null;
    }

    final continuous = attr(kid(sectPr, 'type'), 'val') == 'continuous';
    final header = hf('header', 'default') ?? prevHeader, footer = hf('footer', 'default') ?? prevFooter;
    final firstHeader = hf('header', 'first') ?? prevFirstHeader, firstFooter = hf('footer', 'first') ?? prevFirstFooter;
    prevHeader = header;
    prevFooter = footer;
    prevFirstHeader = firstHeader;
    prevFirstFooter = firstFooter;
    final last = sections.lastOrNull;
    if (continuous && last != null && last.width == w && last.height == h) {
      last.blocks.addAll(blocks); // same page: columns change mid-page
    } else {
      sections.add(
        DocxSection(
          width: w,
          height: h,
          margins: margins,
          headerDist: headerDist,
          footerDist: footerDist,
          blocks: blocks,
          header: header,
          footer: footer,
          firstHeader: firstHeader,
          firstFooter: firstFooter,
          titlePage: toggleOn(kid(sectPr, 'titlePg')),
          pageStart: attrInt(kid(sectPr, 'pgNumType'), 'start'),
        ),
      );
    }
    pending = [];
  }

  XmlElement? sectOf(XmlElement e) => e.name.local == 'p' ? kid(kid(e, 'pPr'), 'sectPr') : null;
  for (final e in body.children.whereType<XmlElement>()) {
    if (e.name.local == 'sectPr') {
      flush(e);
      continue;
    }
    final s = sectOf(e);
    // An empty paragraph that only carries the section break takes no space in Word's layout.
    if (s == null || descendants(e, 'r').isNotEmpty) pending.add(e);
    if (s != null) flush(s);
  }
  if (pending.isNotEmpty) flush(null);
  if (sections.isEmpty) flush(null);
  // Endnotes follow the last paragraph of the document, under their separator.
  if (d.endnoteBlocks.isNotEmpty) sections.last.blocks.addAll([...d.separator('endnotes', sections.last.textWidth), ...d.endnoteBlocks]);
  return DocxDocument(sections, footnoteSeparator: d.footnoteCount == 0 ? const [] : d.separator('footnotes', sections.first.textWidth));
}

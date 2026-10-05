// Layout-aware PPTX reader for Office → PDF: slide size, slide → layout → master inheritance (placeholder positions,
// text styles, backgrounds, decorative shapes), theme colours through the colour map, per-shape transforms (groups
// included), text bodies with paragraph / run formatting, bullets and auto-numbering, pictures (with crop), tables
// (spans, cell fills / borders, the built-in "Medium Style 2" family), preset geometry (rect, roundRect, ellipse,
// lines), charts (bar / column, line, pie, doughnut from the cached values; other types become a labelled placeholder)
// and SmartArt (its drawing part: dsp:sp shapes with their text). [readOfficeGraphic] serves the DOCX reader too.
import 'dart:typed_data';

import 'package:archive/archive.dart';
import 'package:xml/xml.dart';

import '../errors/pdf_nova_failure.dart';
import 'office_layout.dart';

class PptxFill {
  const PptxFill({this.color, this.gradient, this.image});
  final int? color; // ARGB solid
  final List<(int, double)>? gradient; // (ARGB, position 0..1), painted top → bottom
  final Uint8List? image;
}

sealed class PptxItem extends OfficeDrawable {
  PptxItem(this.x, this.y, this.w, this.h, {this.rot = 0, this.flipH = false, this.flipV = false});
  final double x, y, w, h; // pt
  final double rot; // degrees, clockwise
  final bool flipH, flipV;
}

class PptxShape extends PptxItem {
  PptxShape(
    super.x,
    super.y,
    super.w,
    super.h, {
    super.rot,
    super.flipH,
    super.flipV,
    this.geom = 'rect',
    this.fill,
    this.line,
    this.paras = const [],
    this.insets = const [7.2, 3.6, 7.2, 3.6],
    this.anchor = OfficeVAlign.top,
    this.fontScale = 1,
    this.adj = .16667,
    this.textBox,
  });
  final String geom; // rect | roundRect | ellipse | line | none (text only)
  final PptxFill? fill;
  final OfficeSide? line;
  final List<OfficePara> paras;
  final List<double> insets; // left, top, right, bottom
  final OfficeVAlign anchor;
  final double fontScale; // normAutofit fontScale
  final double adj; // roundRect corner radius as a fraction of the shorter side
  final List<double>? textBox; // x, y, w, h of the text when it differs from the shape (SmartArt dsp:txXfrm)
}

class PptxChart extends PptxItem {
  PptxChart(super.x, super.y, super.w, super.h, this.chart);
  final OfficeChart chart;
}

class PptxPicture extends PptxItem {
  PptxPicture(super.x, super.y, super.w, super.h, this.bytes, {super.rot, super.flipH, super.flipV, this.crop = const [0, 0, 0, 0]});
  final Uint8List bytes;
  final List<double> crop; // left, top, right, bottom fractions cut from the source
}

class PptxTable extends PptxItem {
  PptxTable(super.x, super.y, super.w, super.h, this.table);
  final OfficeTable table;
}

class PptxSlide {
  const PptxSlide(this.number, this.background, this.items);
  final int number;
  final PptxFill? background;
  final List<PptxItem> items; // z-order
}

class PptxDeck {
  const PptxDeck(this.width, this.height, this.slides);
  final double width, height;
  final List<PptxSlide> slides;
}

/// Faces the deck's text uses.
Set<OfficeFontKey> pptxFontsOf(PptxDeck deck) => pptxItemFonts(deck.slides.expand((s) => s.items));

Set<OfficeFontKey> pptxItemFonts(Iterable<PptxItem> items) => {
  for (final it in items)
    ...switch (it) {
      PptxShape() => officeFontsOf(it.paras),
      PptxTable() => officeFontsOf([it.table]),
      PptxPicture() => const <OfficeFontKey>{},
      PptxChart() => {(family: it.chart.font, bold: false, italic: false)},
    },
};

/// A DOCX graphic frame (a:graphicData of a wp:inline / wp:anchor) holding a chart or a SmartArt diagram, read with
/// the slides' DrawingML code: items relative to the frame's top-left in a [w] × [h] pt frame; empty for other content.
List<PptxItem> readOfficeGraphic(Archive a, Map<String, String> rels, XmlElement graphicData, double w, double h, XmlDocument? theme) {
  final ctx = _SlideCtx(_Pptx(a), '', null, null, theme, const {}, null, 0);
  return _SlideReader(ctx).graphic(graphicData, rels, 0, 0, w, h);
}

// ------------------------------------------------------------------------------------------------ text properties

class _R {
  String? font, csFont;
  double? size;
  bool? bold, italic, underline, strike;
  int? color, highlight, baseline;

  _R merge(_R? o) {
    if (o == null) return this;
    return _R()
      ..font = o.font ?? font
      ..csFont = o.csFont ?? csFont
      ..size = o.size ?? size
      ..bold = o.bold ?? bold
      ..italic = o.italic ?? italic
      ..underline = o.underline ?? underline
      ..strike = o.strike ?? strike
      ..color = o.color ?? color
      ..highlight = o.highlight ?? highlight
      ..baseline = o.baseline ?? baseline;
  }

  OfficeRun run(String text, {int? defaultColor, double scale = 1}) => OfficeRun(
    text,
    font: rtlScript.hasMatch(text) ? (csFont ?? font) : font,
    size: (size ?? 18) * scale,
    bold: bold ?? false,
    italic: italic ?? false,
    underline: underline ?? false,
    strike: strike ?? false,
    color: color ?? defaultColor ?? 0xFF000000,
    highlight: highlight,
    vertAlign: (baseline ?? 0) > 0 ? 1 : ((baseline ?? 0) < 0 ? -1 : 0),
  );
}

class _P {
  double? marL, indent, lnPct, lnPts, befPts, befPct, aftPts, aftPct;
  OfficeAlign? align;
  bool? rtl, jcLogical;
  String? bullet; // 'none' | 'char' | 'auto'
  String? buChar, buFont, autoType;
  int? buClr, autoStart;
  double? buSzPct, buSzPts;
  _R? defR;

  _P merge(_P? o) {
    if (o == null) return this;
    return _P()
      ..marL = o.marL ?? marL
      ..indent = o.indent ?? indent
      ..lnPct = o.lnPts != null ? null : (o.lnPct ?? (o.lnPts == null ? lnPct : null))
      ..lnPts = o.lnPts ?? (o.lnPct != null ? null : lnPts)
      ..befPts = o.befPts ?? (o.befPct != null ? null : befPts)
      ..befPct = o.befPct ?? (o.befPts != null ? null : befPct)
      ..aftPts = o.aftPts ?? (o.aftPct != null ? null : aftPts)
      ..aftPct = o.aftPct ?? (o.aftPts != null ? null : aftPct)
      ..align = o.align ?? align
      ..rtl = o.rtl ?? rtl
      ..jcLogical = o.align == null ? jcLogical : o.jcLogical
      ..bullet = o.bullet ?? bullet
      ..buChar = o.buChar ?? buChar
      ..buFont = o.buFont ?? buFont
      ..autoType = o.autoType ?? autoType
      ..autoStart = o.autoStart ?? autoStart
      ..buClr = o.buClr ?? buClr
      ..buSzPct = o.buSzPct ?? buSzPct
      ..buSzPts = o.buSzPts ?? buSzPts
      ..defR = defR == null ? o.defR : defR!.merge(o.defR);
  }
}

// Built-in table styles: (accent key or null, bordered, banded). Medium Style 2 - Accent 1..6, No Style No Grid,
// No Style Table Grid. Any other style id gets the Medium Style 2 - Accent 1 look (documented approximation).
const _tableStyles = {
  '{5C22544A-7EE6-4342-B048-85BDC9FD1C3A}': ('accent1', false, true),
  '{21E4AEA4-8DFA-4A89-87EB-49C32662AFE0}': ('accent2', false, true),
  '{F5AB1C69-6EDB-4FF4-983F-18BD219EF322}': ('accent3', false, true),
  '{00A15C55-8517-42AA-B614-E9B94910E393}': ('accent4', false, true),
  '{7DF18680-E054-41AD-8BC1-D1AEF772440D}': ('accent5', false, true),
  '{93296810-A885-4BE3-A3E7-6D5BEEA58F35}': ('accent6', false, true),
  '{2D5ABB26-0587-4C30-8999-92F81FD0307C}': (null, false, false),
  '{5940675A-B579-460E-94D1-54222C63F5DA}': (null, true, false),
};

// ------------------------------------------------------------------------------------------------ reader

class _Pptx {
  _Pptx(this.a);
  final Archive a;
  final _parts = <String, XmlDocument?>{};
  final _rels = <String, Map<String, String>>{};

  XmlDocument? part(String? p) => p == null ? null : (_parts[p] ??= xmlPart(a, p));
  Map<String, String> rels(String p) => _rels[p] ??= relsOf(a, p);
  String? relTarget(String part, String kind) => relTypesOf(a, part).entries.where((e) => e.value == kind).firstOrNull?.key.let((id) => rels(part)[id]);
}

/// Everything a slide inherits: theme, colour map, master + layout parts.
class _SlideCtx {
  _SlideCtx(this.p, this.slidePath, this.layoutPath, this.masterPath, this.theme, this.clrMap, this.defaultText, this.number);
  final _Pptx p;
  final String slidePath;
  final String? layoutPath, masterPath;
  final XmlDocument? theme;
  final Map<String, String> clrMap; // bg1 → lt1 …
  final XmlElement? defaultText; // presentation defaultTextStyle
  final int number;
  late final Map<String, int> colors = themeColors(theme);
  late final Map<String, String> fonts = themeFonts(theme);
  late final XmlDocument? layout = p.part(layoutPath);
  late final XmlDocument? master = p.part(masterPath);
  final autoCounters = <int, int>{};

  String fontName(String? typeface) {
    if (typeface == null || typeface.isEmpty) return fonts['minor'] ?? 'Calibri';
    if (typeface.startsWith('+mj')) return fonts['major'] ?? 'Calibri Light';
    if (typeface.startsWith('+mn')) return fonts['minor'] ?? 'Calibri';
    return typeface;
  }

  /// A DrawingML colour element (srgbClr / schemeClr / sysClr / prstClr) with its modifiers.
  int? colorOf(XmlElement? c) {
    if (c == null) return null;
    int? base;
    switch (c.name.local) {
      case 'srgbClr':
        base = hexArgb(attr(c, 'val'));
      case 'sysClr':
        base = hexArgb(attr(c, 'lastClr')) ?? 0xFF000000;
      case 'schemeClr':
        var key = attr(c, 'val') ?? '';
        key = clrMap[key] ?? key;
        if (key == 'tx1') key = clrMap['tx1'] ?? 'dk1';
        if (key == 'bg1') key = clrMap['bg1'] ?? 'lt1';
        if (key == 'tx2') key = clrMap['tx2'] ?? 'dk2';
        if (key == 'bg2') key = clrMap['bg2'] ?? 'lt2';
        base = colors[key] ?? (key.startsWith('dk') || key == 'tx1' ? 0xFF000000 : (key.startsWith('lt') || key == 'bg1' ? 0xFFFFFFFF : 0xFF4472C4));
      case 'prstClr':
        base =
            const {'black': 0xFF000000, 'white': 0xFFFFFFFF, 'red': 0xFFFF0000, 'green': 0xFF008000, 'blue': 0xFF0000FF, 'yellow': 0xFFFFFF00, 'gray': 0xFF808080, 'grey': 0xFF808080}[attr(
              c,
              'val',
            )] ??
            0xFF000000;
      case 'scrgbClr':
        int ch(String k) => (((attrNum(c, k) ?? 0) / 100000) * 255).round().clamp(0, 255);
        base = 0xFF000000 | ch('r') << 16 | ch('g') << 8 | ch('b');
      default:
        return null;
    }
    if (base == null) return null;
    var out = applyColorMods(base, c);
    final alpha = attrNum(kid(c, 'alpha'), 'val');
    if (alpha != null && alpha < 100000) {
      // Flattened on white: the renderer has no transparency.
      final t = alpha / 100000;
      int ch(int s) => (((out >> s) & 255) * t + 255 * (1 - t)).round();
      out = 0xFF000000 | ch(16) << 16 | ch(8) << 8 | ch(0);
    }
    return out;
  }

  /// First colour child of a fill-like element (solidFill, buClr, …).
  int? fillColor(XmlElement? e) => e == null ? null : colorOf(e.children.whereType<XmlElement>().firstOrNull);

  /// A fill from spPr / bgPr / tcPr children: noFill → null, solidFill, gradFill (stops), blipFill (picture).
  PptxFill? fill(XmlElement? holder, Map<String, String> rels) {
    if (holder == null) return null;
    for (final c in holder.children.whereType<XmlElement>()) {
      switch (c.name.local) {
        case 'noFill':
          return null;
        case 'solidFill':
          final col = fillColor(c);
          return col == null ? null : PptxFill(color: col);
        case 'gradFill':
          final stops = [for (final gs in kids(kid(c, 'gsLst'), 'gs')) (fillColor(gs) ?? 0xFFFFFFFF, (attrNum(gs, 'pos') ?? 0) / 100000)]..sort((x, y) => x.$2.compareTo(y.$2));
          if (stops.isEmpty) return null;
          return PptxFill(color: stops.first.$1, gradient: stops);
        case 'blipFill':
          final bytes = binPart(p.a, rels[relAttr(kid(c, 'blip') ?? c, 'embed') ?? '']);
          return bytes == null ? null : PptxFill(image: bytes);
        case 'pattFill':
          final col = fillColor(kid(c, 'fgClr')) ?? fillColor(kid(c, 'bgClr'));
          return col == null ? null : PptxFill(color: col);
      }
    }
    return null;
  }

  OfficeSide? line(XmlElement? ln, {int? styleColor, double? styleWidth}) {
    if (ln == null) return styleColor == null ? null : OfficeSide(styleWidth ?? .75, styleColor);
    if (kid(ln, 'noFill') != null) return null;
    final w = emuPt(attrNum(ln, 'w') ?? (styleWidth == null ? 9525 : styleWidth * 12700));
    final col = fillColor(kid(ln, 'solidFill')) ?? styleColor;
    if (col == null && kid(ln, 'solidFill') == null && kid(ln, 'gradFill') == null && styleColor == null) return null;
    final dash = attr(kid(ln, 'prstDash'), 'val');
    return OfficeSide(w, col ?? 0xFF000000, dashed: dash != null && dash != 'solid');
  }

  _R rpr(XmlElement? e) {
    final r = _R();
    if (e == null) return r;
    final sz = attrNum(e, 'sz');
    if (sz != null) r.size = sz / 100;
    final b = attr(e, 'b'), i = attr(e, 'i'), u = attr(e, 'u'), st = attr(e, 'strike'), bl = attr(e, 'baseline');
    if (b != null) r.bold = b == '1' || b == 'true';
    if (i != null) r.italic = i == '1' || i == 'true';
    if (u != null) r.underline = u != 'none';
    if (st != null) r.strike = st != 'noStrike';
    if (bl != null) r.baseline = int.tryParse(bl);
    final sf = kid(e, 'solidFill');
    if (sf != null) r.color = fillColor(sf);
    final hl = kid(e, 'highlight');
    if (hl != null) r.highlight = fillColor(hl);
    final latin = attr(kid(e, 'latin'), 'typeface');
    if (latin != null) r.font = fontName(latin);
    final cs = attr(kid(e, 'cs'), 'typeface');
    if (cs != null && cs.isNotEmpty) r.csFont = fontName(cs);
    return r;
  }

  _P ppr(XmlElement? e) {
    final p = _P();
    if (e == null) return p;
    final marL = attrNum(e, 'marL'), ind = attrNum(e, 'indent');
    if (marL != null) p.marL = emuPt(marL);
    if (ind != null) p.indent = emuPt(ind);
    final algn = attr(e, 'algn');
    if (algn != null) {
      p.align = switch (algn) {
        'ctr' => OfficeAlign.center,
        'r' => OfficeAlign.right,
        'just' || 'justLow' || 'dist' || 'thaiDist' => OfficeAlign.justify,
        _ => OfficeAlign.left,
      };
      p.jcLogical = false;
    }
    final rtl = attr(e, 'rtl');
    if (rtl != null) p.rtl = rtl == '1' || rtl == 'true';
    for (final c in e.children.whereType<XmlElement>()) {
      switch (c.name.local) {
        case 'lnSpc':
          final pct = attrNum(kid(c, 'spcPct'), 'val'), pts = attrNum(kid(c, 'spcPts'), 'val');
          if (pct != null) p.lnPct = pct / 100000;
          if (pts != null) p.lnPts = pts / 100;
        case 'spcBef':
          final pct = attrNum(kid(c, 'spcPct'), 'val'), pts = attrNum(kid(c, 'spcPts'), 'val');
          if (pct != null) p.befPct = pct / 100000;
          if (pts != null) p.befPts = pts / 100;
        case 'spcAft':
          final pct = attrNum(kid(c, 'spcPct'), 'val'), pts = attrNum(kid(c, 'spcPts'), 'val');
          if (pct != null) p.aftPct = pct / 100000;
          if (pts != null) p.aftPts = pts / 100;
        case 'buNone':
          p.bullet = 'none';
        case 'buChar':
          p.bullet = 'char';
          p.buChar = mapSymbolChars(attr(c, 'char') ?? '•');
        case 'buAutoNum':
          p.bullet = 'auto';
          p.autoType = attr(c, 'type') ?? 'arabicPeriod';
          p.autoStart = attrInt(c, 'startAt') ?? 1;
        case 'buFont':
          p.buFont = fontName(attr(c, 'typeface'));
        case 'buClr':
          p.buClr = fillColor(c);
        case 'buSzPct':
          p.buSzPct = (attrNum(c, 'val') ?? 100000) / 100000;
        case 'buSzPts':
          p.buSzPts = (attrNum(c, 'val') ?? 1800) / 100;
        case 'defRPr':
          p.defR = rpr(c);
      }
    }
    return p;
  }

  /// Level properties from a chain of list styles, least specific first (each: an element holding lvlNpPr children).
  _P levelProps(Iterable<XmlElement?> chain, int lvl) {
    var out = _P();
    for (final ls in chain) {
      if (ls == null) continue;
      final e = kid(ls, 'lvl${lvl + 1}pPr') ?? (lvl > 0 ? null : kid(ls, 'defPPr'));
      if (e != null) out = out.merge(ppr(e));
    }
    return out;
  }
}

/// Transform of a group's children: x' = ox + (x − chx) · sx.
class _Xf {
  const _Xf(this.ox, this.oy, this.chx, this.chy, this.sx, this.sy);
  static const identity = _Xf(0, 0, 0, 0, 1, 1);
  final double ox, oy, chx, chy, sx, sy;
  (double, double, double, double) apply(double x, double y, double w, double h) => (ox + (x - chx) * sx, oy + (y - chy) * sy, w * sx, h * sy);
  _Xf compose(_Xf inner) => _Xf(ox + (inner.ox - chx) * sx, oy + (inner.oy - chy) * sy, inner.chx, inner.chy, sx * inner.sx, sy * inner.sy);
}

/// Placeholder lookup key: idx when present, else the type (title/ctrTitle merged).
String _phKey(XmlElement? ph) {
  if (ph == null) return '';
  final t = attr(ph, 'type') ?? 'body', idx = attr(ph, 'idx');
  return idx != null && t != 'title' && t != 'ctrTitle' ? 'idx:$idx' : 'type:${t == 'ctrTitle' ? 'title' : t}';
}

String _phType(XmlElement? ph) {
  final t = attr(ph, 'type') ?? (attr(ph, 'idx') != null ? 'body' : 'body');
  return t == 'ctrTitle' ? 'title' : t;
}

Map<String, XmlElement> _placeholders(XmlDocument? d) {
  final out = <String, XmlElement>{};
  for (final sp in descendants(d, 'sp')) {
    final ph = descendants(kid(sp, 'nvSpPr'), 'ph').firstOrNull;
    if (ph == null) continue;
    final k = _phKey(ph);
    out.putIfAbsent(k, () => sp);
    final idx = attr(ph, 'idx');
    if (idx != null) out.putIfAbsent('idx:$idx', () => sp);
    out.putIfAbsent('type:${_phType(ph)}', () => sp);
  }
  return out;
}

class _SlideReader {
  _SlideReader(this.c) : slideRels = c.p.rels(c.slidePath);
  final _SlideCtx c;
  final Map<String, String> slideRels;
  late final layoutPh = _placeholders(c.layout);
  late final masterPh = _placeholders(c.master);
  late final layoutRels = c.layoutPath == null ? const <String, String>{} : c.p.rels(c.layoutPath!);
  late final masterRels = c.masterPath == null ? const <String, String>{} : c.p.rels(c.masterPath!);

  PptxFill? background(XmlDocument slide) {
    for (final (doc, rels) in [(slide, slideRels), (c.layout, layoutRels), (c.master, masterRels)]) {
      final bg = kid(kid(descendants(doc, 'cSld').firstOrNull, 'bg'), 'bgPr') ?? kid(kid(descendants(doc, 'cSld').firstOrNull, 'bg'), 'bgRef');
      if (bg == null) continue;
      if (bg.name.local == 'bgRef') return c.fillColor(bg)?.let((col) => PptxFill(color: col));
      return c.fill(bg, rels);
    }
    return null;
  }

  List<PptxItem> items(XmlDocument slide, bool showMasterSp) {
    final out = <PptxItem>[];
    // Decorative (non-placeholder) master / layout shapes behind the slide's own.
    if (showMasterSp) {
      final layoutShows = attr(c.layout?.rootElement, 'showMasterSp') != '0';
      if (layoutShows && c.master != null) tree(kids(descendants(c.master, 'cSld').firstOrNull, 'spTree').firstOrNull, masterRels, _Xf.identity, out, skipPlaceholders: true, inherit: false);
      if (c.layout != null) tree(kids(descendants(c.layout, 'cSld').firstOrNull, 'spTree').firstOrNull, layoutRels, _Xf.identity, out, skipPlaceholders: true, inherit: false);
    }
    tree(kids(descendants(slide, 'cSld').firstOrNull, 'spTree').firstOrNull, slideRels, _Xf.identity, out, skipPlaceholders: false, inherit: true);
    return out;
  }

  void tree(XmlElement? spTree, Map<String, String> rels, _Xf xf, List<PptxItem> out, {required bool skipPlaceholders, required bool inherit}) {
    if (spTree == null) return;
    for (final e in spTree.children.whereType<XmlElement>()) {
      final nv = e.children.whereType<XmlElement>().firstOrNull;
      if (attr(kid(nv, 'cNvPr'), 'hidden') == '1') continue;
      final ph = nv == null ? null : descendants(nv, 'ph').firstOrNull;
      if (skipPlaceholders && ph != null) continue;
      switch (e.name.local) {
        case 'sp':
          final s = shape(e, rels, xf, inherit ? ph : null);
          if (s != null) out.add(s);
        case 'cxnSp':
          final s = shape(e, rels, xf, null, connector: true);
          if (s != null) out.add(s);
        case 'pic':
          final p = picture(e, rels, xf);
          if (p != null) out.add(p);
        case 'graphicFrame':
          out.addAll(frame(e, rels, xf));
        case 'grpSp':
          final g = kid(kid(e, 'grpSpPr'), 'xfrm');
          var inner = _Xf.identity;
          if (g != null) {
            final off = kid(g, 'off'), ext = kid(g, 'ext'), chOff = kid(g, 'chOff'), chExt = kid(g, 'chExt');
            final cw = attrNum(chExt, 'cx') ?? 0, ch = attrNum(chExt, 'cy') ?? 0;
            inner = _Xf(
              emuPt(attrNum(off, 'x') ?? 0),
              emuPt(attrNum(off, 'y') ?? 0),
              emuPt(attrNum(chOff, 'x') ?? 0),
              emuPt(attrNum(chOff, 'y') ?? 0),
              cw == 0 ? 1 : (attrNum(ext, 'cx') ?? cw) / cw,
              ch == 0 ? 1 : (attrNum(ext, 'cy') ?? ch) / ch,
            );
          }
          tree(e, rels, xf.compose(inner), out, skipPlaceholders: skipPlaceholders, inherit: inherit);
        case 'AlternateContent':
          tree(kid(e, 'Choice'), rels, xf, out, skipPlaceholders: skipPlaceholders, inherit: inherit);
      }
    }
  }

  (double, double, double, double, double, bool, bool)? xfrm(XmlElement? x, _Xf xf) {
    final off = kid(x, 'off'), ext = kid(x, 'ext');
    if (x == null || off == null || ext == null) return null;
    final (px, py, w, h) = xf.apply(emuPt(attrNum(off, 'x') ?? 0), emuPt(attrNum(off, 'y') ?? 0), emuPt(attrNum(ext, 'cx') ?? 0), emuPt(attrNum(ext, 'cy') ?? 0));
    return (px, py, w, h, (attrNum(x, 'rot') ?? 0) / 60000, attr(x, 'flipH') == '1', attr(x, 'flipV') == '1');
  }

  PptxShape? shape(XmlElement sp, Map<String, String> rels, _Xf xf, XmlElement? ph, {bool connector = false}) {
    final spPr = kid(sp, 'spPr');
    final key = _phKey(ph);
    final lp = ph == null ? null : (layoutPh[key] ?? layoutPh['type:${_phType(ph)}']);
    final lpPh = descendants(kid(lp, 'nvSpPr'), 'ph').firstOrNull;
    final mp = ph == null ? null : (masterPh[lpPh == null ? key : _phKey(lpPh)] ?? masterPh['type:${_phType(ph)}']);
    var geo = xfrm(kid(spPr, 'xfrm'), xf) ?? xfrm(kid(kid(lp, 'spPr'), 'xfrm'), _Xf.identity) ?? xfrm(kid(kid(mp, 'spPr'), 'xfrm'), _Xf.identity);
    if (geo == null) {
      if (ph == null) return null;
      geo = (0, 0, 0, 0, 0, false, false);
    }
    final (x, y, w, h, rot, flipH, flipV) = geo;
    final prst = attr(kid(spPr, 'prstGeom') ?? kid(kid(lp, 'spPr'), 'prstGeom'), 'prst') ?? (kid(spPr, 'custGeom') != null ? 'custom' : 'rect');
    final geom = switch (prst) {
      'rect' || 'snip1Rect' || 'snip2SameRect' || 'snip2DiagRect' || 'snipRoundRect' || 'flowChartProcess' || 'plaque' || 'frame' => 'rect',
      'roundRect' || 'round1Rect' || 'round2SameRect' || 'round2DiagRect' || 'flowChartAlternateProcess' => 'roundRect',
      'ellipse' || 'flowChartConnector' => 'ellipse',
      'line' || 'straightConnector1' || 'bentConnector2' || 'bentConnector3' || 'curvedConnector2' || 'curvedConnector3' => 'line',
      'rightArrow' || 'leftArrow' || 'upArrow' || 'downArrow' || 'chevron' || 'homePlate' || 'triangle' || 'diamond' => prst,
      _ => 'other',
    };
    final style = kid(sp, 'style');
    final fillRef = kid(style, 'fillRef'), lnRef = kid(style, 'lnRef'), fontRef = kid(style, 'fontRef');
    final styleFill = (attrInt(fillRef, 'idx') ?? 0) > 0 ? c.fillColor(fillRef) : null;
    final styleLine = (attrInt(lnRef, 'idx') ?? 0) > 0 ? c.fillColor(lnRef) : null;
    final fillEl = spPr?.children.whereType<XmlElement>().where((e) => const {'noFill', 'solidFill', 'gradFill', 'blipFill', 'pattFill'}.contains(e.name.local)).firstOrNull;
    final fill = fillEl != null ? c.fill(spPr, rels) : (styleFill == null || connector ? null : PptxFill(color: styleFill));
    final ln = kid(spPr, 'ln');
    final line = ln != null
        ? c.line(ln, styleColor: styleLine, styleWidth: ((attrInt(lnRef, 'idx') ?? 1) * .75))
        : (styleLine == null ? null : OfficeSide((attrInt(lnRef, 'idx') ?? 1) * .75, styleLine));
    final adj =
        attrNum(kids(kid(kid(spPr, 'prstGeom'), 'avLst'), 'gd').firstOrNull, 'fmla')?.let((v) => v / 100000) ??
        RegExp(r'val (\d+)').firstMatch(attr(kids(kid(kid(spPr, 'prstGeom'), 'avLst'), 'gd').firstOrNull, 'fmla') ?? '')?.let((m) => int.parse(m.group(1)!) / 100000) ??
        .16667;
    // Text.
    final tx = kid(sp, 'txBody');
    final bodies = [tx, kid(lp, 'txBody'), kid(mp, 'txBody')];
    final bodyPr = bodies.map((b) => kid(b, 'bodyPr')).toList();
    String? bAttr(String k) => bodyPr.map((b) => attr(b, k)).where((v) => v != null).firstOrNull;
    final insets = [
      for (final (k, d) in [('lIns', 91440.0), ('tIns', 45720.0), ('rIns', 45720.0 * 2), ('bIns', 45720.0)]) emuPt(double.tryParse(bAttr(k) ?? '') ?? d),
    ];
    final anchor = switch (bAttr('anchor')) {
      'ctr' => OfficeVAlign.center,
      'b' => OfficeVAlign.bottom,
      _ => OfficeVAlign.top,
    };
    final wrap = bAttr('wrap') != 'none';
    final autofit = bodyPr.map((b) => kid(b, 'normAutofit')).where((e) => e != null).firstOrNull;
    final fontScale = (attrNum(autofit, 'fontScale') ?? 100000) / 100000;
    final lnReduction = (attrNum(autofit, 'lnSpcReduction') ?? 0) / 100000;
    final kind = ph == null ? 'other' : (_phType(ph) == 'title' ? 'title' : 'body');
    final txStyles = descendants(c.master, 'txStyles').firstOrNull;
    final chain = <XmlElement?>[c.defaultText, kid(txStyles, '${kind}Style'), kid(kid(mp, 'txBody'), 'lstStyle'), kid(kid(lp, 'txBody'), 'lstStyle'), kid(tx, 'lstStyle')];
    final defaultColor = fontRef == null ? null : c.fillColor(fontRef);
    final paras = tx == null ? <OfficePara>[] : paragraphs(tx, chain, defaultColor: defaultColor, fontScale: fontScale, lnReduction: lnReduction, wrap: wrap);
    if (ph != null && w == 0 && h == 0) return null;
    final tb = xfrm(kid(sp, 'txXfrm'), xf);
    return PptxShape(
      x,
      y,
      w,
      h,
      rot: rot,
      flipH: flipH,
      flipV: flipV,
      geom: connector ? 'line' : geom,
      fill: fill,
      line: line,
      paras: paras,
      insets: insets,
      anchor: anchor,
      fontScale: fontScale,
      adj: adj,
      textBox: tb == null ? null : [tb.$1, tb.$2, tb.$3, tb.$4],
    );
  }

  List<OfficePara> paragraphs(XmlElement txBody, List<XmlElement?> chain, {int? defaultColor, double fontScale = 1, double lnReduction = 0, bool wrap = true, double defaultSize = 18}) {
    final out = <OfficePara>[];
    final counters = <int, int>{};
    for (final p in kids(txBody, 'p')) {
      final pPrEl = kid(p, 'pPr');
      final lvl = attrInt(pPrEl, 'lvl') ?? 0;
      final pp = c.levelProps(chain, lvl).merge(c.ppr(pPrEl));
      final baseR = (_R()..size = defaultSize).merge(pp.defR);
      // A shape style's text colour (fontRef) beats the presentation / master defaults, not the shape's own styles.
      if (defaultColor != null && c.levelProps(chain.skip(2), lvl).merge(c.ppr(pPrEl)).defR?.color == null) baseR.color = null;
      final inlines = <OfficeInline>[];
      var text = '';
      _R? firstR;
      for (final e in p.children.whereType<XmlElement>()) {
        switch (e.name.local) {
          case 'r' || 'fld':
            final rp = baseR.merge(c.rpr(kid(e, 'rPr')));
            firstR ??= rp;
            var t = kid(e, 't')?.innerText ?? '';
            if (e.name.local == 'fld' && attr(e, 'type') == 'slidenum') t = '${c.number}';
            text += t;
            inlines.add(OfficeInlineRun(rp.run(t, defaultColor: defaultColor, scale: fontScale)));
          case 'br':
            final rp = baseR.merge(c.rpr(kid(e, 'rPr')));
            inlines.add(OfficeInlineRun(rp.run('\n', defaultColor: defaultColor, scale: fontScale)));
        }
      }
      final endR = baseR.merge(c.rpr(kid(p, 'endParaRPr')));
      if (inlines.isEmpty) inlines.add(OfficeInlineRun(endR.run('', defaultColor: defaultColor, scale: fontScale)));
      final lead = (firstR ?? endR).run('', defaultColor: defaultColor, scale: fontScale);
      // Bullets: only when the paragraph has text; auto-numbers count per level.
      String? marker;
      OfficeRun? markerRun;
      if (text.trim().isNotEmpty && pp.bullet != null && pp.bullet != 'none') {
        if (pp.bullet == 'auto') {
          final n = (counters[lvl] ?? (pp.autoStart ?? 1) - 1) + 1;
          counters[lvl] = n;
          for (final k in counters.keys.where((k) => k > lvl).toList()) {
            counters.remove(k);
          }
          marker = _autoNumber(n, pp.autoType ?? 'arabicPeriod');
        } else {
          marker = pp.buChar ?? '•';
        }
        final msize = pp.buSzPts ?? lead.size * (pp.buSzPct ?? 1);
        markerRun = lead.copyWith(
          text: marker,
          font: pp.bullet == 'auto' ? lead.font : (pp.buFont ?? lead.font),
          size: msize,
          color: pp.buClr ?? lead.color,
          bold: pp.bullet == 'auto' ? lead.bold : false,
          italic: false,
          underline: false,
        );
      } else {
        counters.remove(lvl);
      }
      // Masters set rtl="0" on every level; a paragraph of Arabic text is still laid out right-to-left.
      final rtl = pp.rtl == true || (text.isNotEmpty && rtlScript.hasMatch(text) && !RegExp(r'[A-Za-z]{3,}').hasMatch(text));
      var align = pp.align ?? (rtl ? OfficeAlign.right : OfficeAlign.left);
      if (rtl && pp.align == OfficeAlign.left && pp.jcLogical != false) align = OfficeAlign.right;
      final indent = pp.indent ?? 0;
      final lineMul = (pp.lnPct ?? 1) - lnReduction;
      out.add(
        OfficePara(
          inlines,
          align: align,
          indentLeft: pp.marL ?? 0,
          hanging: indent < 0 ? -indent : 0,
          firstLine: indent > 0 ? indent : 0,
          before: pp.befPts ?? (pp.befPct ?? 0) * lead.size * 1.2,
          after: pp.aftPts ?? (pp.aftPct ?? 0) * lead.size * 1.2,
          lineMultiple: pp.lnPts != null ? 1 : (lineMul < .5 ? .5 : lineMul),
          lineExact: pp.lnPts,
          marker: marker,
          markerRun: markerRun,
          rtl: rtl,
          wrap: wrap,
        ),
      );
    }
    return out;
  }

  static String _autoNumber(int n, String type) {
    final lower = type.toLowerCase();
    final v = lower.startsWith('alphalc')
        ? formatListNumber(n, 'lowerLetter')
        : lower.startsWith('alphauc')
        ? formatListNumber(n, 'upperLetter')
        : lower.startsWith('romanlc')
        ? formatListNumber(n, 'lowerRoman')
        : lower.startsWith('romanuc')
        ? formatListNumber(n, 'upperRoman')
        : '$n';
    if (lower.endsWith('parenboth')) return '($v)';
    if (lower.endsWith('parenr')) return '$v)';
    if (lower.endsWith('period')) return '$v.';
    return v;
  }

  PptxPicture? picture(XmlElement pic, Map<String, String> rels, _Xf xf) {
    final bf = kid(pic, 'blipFill');
    final bytes = binPart(c.p.a, rels[relAttr(kid(bf, 'blip') ?? pic, 'embed') ?? '']);
    final geo = xfrm(kid(kid(pic, 'spPr'), 'xfrm'), xf);
    if (bytes == null || geo == null) return null;
    final (x, y, w, h, rot, flipH, flipV) = geo;
    final src = kid(bf, 'srcRect');
    return PptxPicture(
      x,
      y,
      w,
      h,
      bytes,
      rot: rot,
      flipH: flipH,
      flipV: flipV,
      crop: [
        for (final k in ['l', 't', 'r', 'b']) (attrNum(src, k) ?? 0) / 100000,
      ],
    );
  }

  List<PptxItem> frame(XmlElement gf, Map<String, String> rels, _Xf xf) {
    final geo = xfrm(kid(gf, 'xfrm'), xf);
    if (geo == null) return const [];
    final (x, y, w, h, _, _, _) = geo;
    final data = kid(kid(gf, 'graphic'), 'graphicData');
    final tbl = kid(data, 'tbl');
    if (tbl != null) return [PptxTable(x, y, w, h, table(tbl, w))];
    return data == null ? const [] : graphic(data, rels, x, y, w, h);
  }

  /// Chart, SmartArt (its drawing part; else the diagram's text) or OLE object of a graphic frame at (x, y, w, h).
  List<PptxItem> graphic(XmlElement data, Map<String, String> rels, double x, double y, double w, double h) {
    final uri = attr(data, 'uri') ?? '';
    final texts = <String>[];
    if (uri.endsWith('/chart')) {
      final chartEl = kid(data, 'chart');
      final chart = c.p.part(rels[(chartEl == null ? null : relAttr(chartEl, 'id')) ?? '']);
      if (chart != null) return [PptxChart(x, y, w, h, readChart(chart))];
    } else if (uri.endsWith('/diagram')) {
      final rel = descendants(data, 'relIds').firstOrNull;
      final dm = c.p.part(rels[rel?.attributes.where((a) => a.name.local == 'dm').firstOrNull?.value ?? '']);
      // The drawing part Office saves with the diagram (dsp:spTree): shapes in frame coordinates.
      final drawingPath = rels[attr(descendants(dm, 'dataModelExt').firstOrNull, 'relId') ?? ''];
      final spTree = descendants(c.p.part(drawingPath), 'spTree').firstOrNull;
      if (spTree != null && drawingPath != null) {
        final out = <PptxItem>[];
        tree(spTree, c.p.rels(drawingPath), _Xf(x, y, 0, 0, 1, 1), out, skipPlaceholders: false, inherit: false);
        if (out.isNotEmpty) return out;
      }
      for (final pt in descendants(dm, 'pt')) {
        final t = descendants(kid(pt, 't'), 't').map((e) => e.innerText).join().trim();
        if (t.isNotEmpty) texts.add(t);
      }
    } else if (uri.endsWith('/ole') || uri.endsWith('/oleObject')) {
      texts.add(attr(kid(data, 'oleObj'), 'name') ?? 'Object');
    }
    if (texts.isEmpty) return const [];
    final fontName = c.fontName('+mn-lt');
    return [
      PptxShape(
        x,
        y,
        w,
        h,
        geom: 'none',
        insets: const [0, 0, 0, 0],
        paras: [
          for (final t in texts) OfficePara([OfficeInlineRun(OfficeRun(t, font: fontName, size: 12, color: 0xFF404040))], after: 2),
        ],
      ),
    ];
  }

  // ---- charts (c:chartSpace)

  /// Text of a c:tx / c:title: its rich runs or the cached string.
  static String _chartText(XmlElement? tx) {
    final rich = descendants(tx, 't').map((t) => t.innerText).join();
    return rich.isNotEmpty ? rich : descendants(tx, 'v').map((v) => v.innerText).join();
  }

  /// Cached points of a c:cat / c:val / c:tx holder (strCache, numCache or literals), by index.
  static List<String?> _points(XmlElement? holder) {
    XmlElement? cache;
    for (final k in const ['strCache', 'numCache', 'strLit', 'numLit']) {
      cache ??= descendants(holder, k).firstOrNull;
    }
    if (cache == null) return const [];
    final pts = kids(cache, 'pt').toList();
    var n = attrInt(kid(cache, 'ptCount'), 'val') ?? 0;
    for (final p in pts) {
      if ((attrInt(p, 'idx') ?? 0) >= n) n = (attrInt(p, 'idx') ?? 0) + 1;
    }
    final out = List<String?>.filled(n, null);
    for (final p in pts) {
      final i = attrInt(p, 'idx') ?? -1;
      if (i >= 0) out[i] = kid(p, 'v')?.innerText;
    }
    return out;
  }

  /// Size (pt) of the first defRPr / rPr under [e].
  static double? _size(XmlElement? e) {
    final v = attrNum(descendants(e, 'defRPr').firstOrNull, 'sz') ?? attrNum(descendants(e, 'rPr').firstOrNull, 'sz');
    return v == null ? null : v / 100;
  }

  OfficeChart readChart(XmlDocument doc) {
    final space = doc.rootElement;
    final chartEl = kid(space, 'chart');
    final plot = kid(chartEl, 'plotArea');
    final type = plot?.children.whereType<XmlElement>().where((e) => e.name.local.endsWith('Chart')).firstOrNull;
    final name = type?.name.local ?? 'chart';
    final kind = switch (name) {
      'barChart' || 'bar3DChart' => 'bar',
      'lineChart' || 'line3DChart' => 'line',
      'pieChart' || 'pie3DChart' || 'ofPieChart' => 'pie',
      'doughnutChart' => 'doughnut',
      _ => name,
    };
    const office = [0xFF4472C4, 0xFFED7D31, 0xFFA5A5A5, 0xFFFFC000, 0xFF5B9BD5, 0xFF70AD47];
    final accents = [for (var i = 0; i < 6; i++) c.colors['accent${i + 1}'] ?? office[i]];
    final vary = attr(kid(type, 'varyColors'), 'val') != '0' && kid(type, 'varyColors') != null && (kind == 'pie' || kind == 'doughnut');
    final series = <OfficeChartSeries>[];
    var categories = <String>[];
    for (final (si, ser) in kids(type, 'ser').indexed) {
      final idx = attrInt(kid(ser, 'idx'), 'val') ?? si;
      final spPr = kid(ser, 'spPr');
      final ln = kid(spPr, 'ln');
      final color = c.fillColor(kid(spPr, 'solidFill')) ?? c.fillColor(kid(ln, 'solidFill')) ?? accents[idx % 6];
      if (categories.isEmpty) categories = [for (final v in _points(kid(ser, 'cat'))) v ?? ''];
      final vals = [for (final v in _points(kid(ser, 'val'))) v == null ? null : double.tryParse(v)];
      final pointColors = [for (var i = 0; i < vals.length; i++) vary ? accents[i % 6] : null];
      for (final dPt in kids(ser, 'dPt')) {
        final i = attrInt(kid(dPt, 'idx'), 'val') ?? -1;
        if (i >= 0 && i < pointColors.length) pointColors[i] = c.fillColor(kid(kid(dPt, 'spPr'), 'solidFill')) ?? pointColors[i];
      }
      series.add(OfficeChartSeries(_chartText(kid(ser, 'tx')), vals, color, pointColors: pointColors, lineWidth: emuPt(attrNum(ln, 'w') ?? 28575)));
    }
    if (categories.isEmpty && series.isNotEmpty) categories = [for (var i = 0; i < series.first.values.length; i++) '${i + 1}'];
    // Title: its own text; an automatic title (empty c:title, or none with autoTitleDeleted="0") of a single-series
    // chart is the series name, as Office shows it.
    final titleEl = kid(chartEl, 'title');
    var title = titleEl == null ? '' : _chartText(kid(titleEl, 'tx'));
    final auto = titleEl != null || attr(kid(chartEl, 'autoTitleDeleted'), 'val') == '0';
    if (title.isEmpty && auto && series.length == 1) title = series.single.name;
    final txPr = kid(space, 'txPr');
    final base = _size(txPr) ?? 10;
    final valAx = kid(plot, 'valAx');
    final grouping = attr(kid(type, 'grouping'), 'val') ?? (kind == 'bar' ? 'clustered' : 'standard');
    final spPr = kid(space, 'spPr');
    final legend = kid(chartEl, 'legend');
    final grid = kid(valAx, 'majorGridlines');
    return OfficeChart(
      kind,
      title: title.isEmpty ? null : title,
      categories: categories,
      series: series,
      horizontal: attr(kid(type, 'barDir'), 'val') == 'bar',
      grouping: grouping,
      gapWidth: attrNum(kid(type, 'gapWidth'), 'val') ?? 150,
      overlap: attrNum(kid(type, 'overlap'), 'val') ?? (grouping.contains('tacked') ? 100 : 0),
      holeSize: attrNum(kid(type, 'holeSize'), 'val') ?? 50,
      firstSliceAngle: attrNum(kid(type, 'firstSliceAng'), 'val') ?? 0,
      legend: legend == null ? null : (attr(kid(legend, 'legendPos'), 'val') ?? 'r'),
      font: c.fontName(attr(descendants(txPr, 'latin').firstOrNull, 'typeface') ?? '+mn-lt'),
      fontSize: _size(kid(valAx, 'txPr')) ?? _size(kid(legend, 'txPr')) ?? base,
      titleSize: _size(kid(titleEl, 'tx')) ?? _size(kid(titleEl, 'txPr')) ?? base * 1.2,
      textColor: c.fillColor(descendants(kid(valAx, 'txPr') ?? kid(legend, 'txPr'), 'solidFill').firstOrNull) ?? 0xFF595959,
      gridColor: grid == null ? null : (c.line(kid(kid(grid, 'spPr'), 'ln'))?.color ?? 0xFFD9D9D9),
      axisColor: c.line(kid(kid(kid(plot, kind == 'bar' && attr(kid(type, 'barDir'), 'val') == 'bar' ? 'valAx' : 'catAx'), 'spPr'), 'ln'))?.color,
      fill: c.fill(spPr, const {})?.color,
      border: c.line(kid(spPr, 'ln')),
      min: attrNum(kid(kid(valAx, 'scaling'), 'min'), 'val'),
      max: attrNum(kid(kid(valAx, 'scaling'), 'max'), 'val'),
    );
  }

  OfficeTable table(XmlElement tbl, double frameWidth) {
    final tblPr = kid(tbl, 'tblPr');
    final styleId = kid(tblPr, 'tableStyleId')?.innerText.trim();
    final firstRow = attr(tblPr, 'firstRow') == '1', bandRow = attr(tblPr, 'bandRow') == '1';
    final (accent, gridOnly, banded) = styleId == null ? (null, false, false) : (_tableStyles[styleId] ?? ('accent1', false, true));
    final accentColor = accent == null ? null : (c.colors[accent] ?? 0xFF4472C4);
    final txStyles = descendants(c.master, 'txStyles').firstOrNull;
    final chain = <XmlElement?>[c.defaultText, kid(txStyles, 'otherStyle')];
    var grid = [for (final g in kids(kid(tbl, 'tblGrid'), 'gridCol')) emuPt(attrNum(g, 'w') ?? 0)];
    final total = grid.fold(0.0, (a, b) => a + b);
    if (grid.isEmpty || total == 0) grid = [frameWidth];
    final rowsXml = kids(tbl, 'tr').toList();
    final rows = <OfficeRow>[];
    for (final (ri, tr) in rowsXml.indexed) {
      final cells = <OfficeCell>[];
      final isHeader = firstRow && ri == 0;
      final band = banded && bandRow && (firstRow ? ri > 0 : true) ? ((firstRow ? ri - 1 : ri) % 2 == 0) : false;
      for (final tc in kids(tr, 'tc')) {
        if (attr(tc, 'hMerge') == '1') continue;
        final tcPr = kid(tc, 'tcPr');
        final span = attrInt(tc, 'gridSpan') ?? 1;
        final rowSpan = attrInt(tc, 'rowSpan') ?? 1;
        final vMerge = attr(tc, 'vMerge') == '1' ? OfficeVMerge.cont : (rowSpan > 1 ? OfficeVMerge.restart : OfficeVMerge.none);
        final explicitFill = tcPr == null ? null : c.fill(tcPr, slideRels)?.color;
        int? styleFill;
        if (accentColor != null) styleFill = isHeader ? accentColor : (band ? _tint(accentColor, .4) : _tint(accentColor, .2));
        OfficeSide? side(String k) {
          final ln = kid(tcPr, k);
          if (ln != null) return c.line(ln);
          if (gridOnly) return const OfficeSide(.75, 0xFF000000);
          if (accentColor != null) return const OfficeSide(1, 0xFFFFFFFF);
          return null;
        }

        final pad = [
          for (final (k, d) in [('marL', 91440.0), ('marT', 45720.0), ('marR', 91440.0), ('marB', 45720.0)]) emuPt(attrNum(tcPr, k) ?? d),
        ];
        final textColor = isHeader && accentColor != null ? 0xFFFFFFFF : null;
        final txBody = kid(tc, 'txBody');
        var paras = txBody == null ? <OfficePara>[] : paragraphs(txBody, chain, defaultColor: textColor, defaultSize: 18);
        if (isHeader && accentColor != null) {
          paras = [
            for (final p in paras)
              OfficePara(
                [for (final i in p.inlines) i is OfficeInlineRun ? OfficeInlineRun(i.run.copyWith(bold: true, color: textColor)) : i],
                align: p.align,
                indentLeft: p.indentLeft,
                hanging: p.hanging,
                firstLine: p.firstLine,
                before: p.before,
                after: p.after,
                lineMultiple: p.lineMultiple,
                lineExact: p.lineExact,
                marker: p.marker,
                markerRun: p.markerRun,
                rtl: p.rtl,
              ),
          ];
        }
        cells.add(
          OfficeCell(
            paras,
            colSpan: span,
            vMerge: vMerge,
            fill: explicitFill ?? styleFill,
            borders: OfficeBorders(left: side('lnL'), top: side('lnT'), right: side('lnR'), bottom: side('lnB')),
            padding: pad,
            vAlign: switch (attr(tcPr, 'anchor')) {
              'ctr' => OfficeVAlign.center,
              'b' => OfficeVAlign.bottom,
              _ => OfficeVAlign.top,
            },
          ),
        );
      }
      rows.add(OfficeRow(cells, minHeight: emuPt(attrNum(tr, 'h') ?? 0), header: isHeader));
    }
    return OfficeTable(grid, rows);
  }

  static int _tint(int argb, double t) {
    int ch(int s) => (255 - (255 - ((argb >> s) & 255)) * t).round();
    return 0xFF000000 | ch(16) << 16 | ch(8) << 8 | ch(0);
  }
}

PptxDeck readPptxLayout(Uint8List bytes) {
  final a = ooxmlUnzip(bytes);
  final p = _Pptx(a);
  final pres = p.part('ppt/presentation.xml');
  if (pres == null) throw const PdfNovaFailure(FailureKind.unsupportedFile, detail: 'no ppt/presentation.xml');
  final sz = descendants(pres, 'sldSz').firstOrNull;
  final width = emuPt(attrNum(sz, 'cx') ?? 9144000), height = emuPt(attrNum(sz, 'cy') ?? 6858000);
  final rels = p.rels('ppt/presentation.xml');
  final defaultText = descendants(pres, 'defaultTextStyle').firstOrNull;
  final slides = <PptxSlide>[];
  var number = 0;
  for (final id in descendants(pres, 'sldId')) {
    final path = rels[relAttr(id, 'id') ?? ''];
    final slide = p.part(path);
    if (slide == null || path == null) continue;
    number++;
    if (attr(slide.rootElement, 'show') == '0') continue; // hidden slide: Office's export skips it
    final layoutPath = p.relTarget(path, 'slideLayout');
    final masterPath = layoutPath == null ? null : p.relTarget(layoutPath, 'slideMaster');
    final themePath = masterPath == null ? null : p.relTarget(masterPath, 'theme');
    final master = p.part(masterPath);
    final clrMapEl = descendants(master, 'clrMap').firstOrNull;
    final clrMap = {for (final at in clrMapEl?.attributes ?? const <XmlAttribute>[]) at.name.local: at.value};
    final ctx = _SlideCtx(p, path, layoutPath, masterPath, p.part(themePath ?? 'ppt/theme/theme1.xml'), clrMap, defaultText, number);
    final r = _SlideReader(ctx);
    slides.add(PptxSlide(number, r.background(slide), r.items(slide, attr(slide.rootElement, 'showMasterSp') != '0')));
  }
  return PptxDeck(width, height, slides);
}

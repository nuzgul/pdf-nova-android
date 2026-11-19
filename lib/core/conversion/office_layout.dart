// Shared layout model + OOXML helpers for the Office → PDF path: docx_read / xlsx_read / pptx_read build these
// objects, office_render paints them with package:pdf. Plain final fields only, so instances cross isolates
// (Isolate.run) unchanged. Units: points everywhere (readers convert twips, EMU and half-points).
import 'dart:convert';
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:archive/archive.dart';
import 'package:xml/xml.dart';

import '../errors/pdf_nova_failure.dart';

// ------------------------------------------------------------------------------------------------ text model

enum OfficeAlign { left, center, right, justify }

/// A run of text with its resolved character formatting. [field] marks a PAGE / NUMPAGES field (text is the cached
/// value; the renderer substitutes the real page number).
class OfficeRun {
  const OfficeRun(
    this.text, {
    this.font,
    this.size = 11,
    this.bold = false,
    this.italic = false,
    this.underline = false,
    this.strike = false,
    this.color = 0xFF000000,
    this.highlight,
    this.vertAlign = 0,
    this.spacing = 0,
    this.field,
    this.note,
  });
  final String text;
  final String? font; // document font family name ("Calibri"); null = the document default
  final double size; // pt
  final bool bold, italic, underline, strike;
  final int color; // ARGB
  final int? highlight; // ARGB background behind the glyphs
  final int vertAlign; // 1 superscript, -1 subscript
  final double spacing; // extra letter spacing, pt
  final String? field; // 'PAGE' | 'NUMPAGES'
  final List<OfficeBlock>? note; // footnote reference: the note's blocks, set at the bottom of the page this run lands on

  OfficeRun copyWith({
    String? text,
    String? font,
    double? size,
    bool? bold,
    bool? italic,
    bool? underline,
    bool? strike,
    int? color,
    int? highlight,
    int? vertAlign,
    double? spacing,
    String? field,
    List<OfficeBlock>? note,
  }) => OfficeRun(
    text ?? this.text,
    font: font ?? this.font,
    size: size ?? this.size,
    bold: bold ?? this.bold,
    italic: italic ?? this.italic,
    underline: underline ?? this.underline,
    strike: strike ?? this.strike,
    color: color ?? this.color,
    highlight: highlight ?? this.highlight,
    vertAlign: vertAlign ?? this.vertAlign,
    spacing: spacing ?? this.spacing,
    field: field ?? this.field,
    note: note ?? this.note,
  );
}

/// Where an anchored drawing sits relative to the paragraph it is anchored to.
enum OfficeWrap { inline, block, overlay }

sealed class OfficeInline {}

class OfficeInlineRun extends OfficeInline {
  OfficeInlineRun(this.run);
  final OfficeRun run;
}

/// A picture: inline in the text, a block of its own (text above/below) or floating over the text at ([x], [y]).
class OfficeImage extends OfficeInline {
  OfficeImage(this.bytes, this.width, this.height, {this.wrap = OfficeWrap.inline, this.x = 0, this.y = 0, this.align = OfficeAlign.left});
  final Uint8List bytes;
  final double width, height; // pt
  final OfficeWrap wrap;
  final double x, y; // offset from the column's left / the paragraph's top (overlay and block)
  final OfficeAlign align; // block: horizontal position when x is not meaningful
}

/// Something the renderer draws as vector graphics: a PPTX item (shape, picture, table, chart) from pptx_read.dart.
abstract class OfficeDrawable {}

/// A chart or a SmartArt drawing in a DOCX: [items] in pt relative to the frame's top-left, placed like a picture.
class OfficeGraphic extends OfficeInline {
  OfficeGraphic(this.items, this.width, this.height, this.fonts, {this.wrap = OfficeWrap.inline, this.x = 0, this.y = 0, this.align = OfficeAlign.left});
  final List<OfficeDrawable> items;
  final double width, height;
  final Set<OfficeFontKey> fonts; // faces the items' text uses
  final OfficeWrap wrap;
  final double x, y;
  final OfficeAlign align;
}

/// One chart series from the cached values: [values] by category index (null = blank), its colour and per-point
/// colours (pie slices, varyColors).
class OfficeChartSeries {
  const OfficeChartSeries(this.name, this.values, this.color, {this.pointColors = const [], this.lineWidth = 2.25});
  final String name;
  final List<double?> values;
  final int color; // ARGB
  final List<int?> pointColors;
  final double lineWidth; // pt, line charts
}

/// A chart read from its c:chartSpace part. [kind]: bar | line | pie | doughnut, or the chart element's name for the
/// types the renderer does not draw (a labelled placeholder then).
class OfficeChart {
  const OfficeChart(
    this.kind, {
    this.title,
    this.categories = const [],
    this.series = const [],
    this.horizontal = false,
    this.grouping = 'clustered',
    this.gapWidth = 150,
    this.overlap = 0,
    this.holeSize = 50,
    this.firstSliceAngle = 0,
    this.legend,
    this.font,
    this.fontSize = 10,
    this.titleSize = 14,
    this.textColor = 0xFF595959,
    this.gridColor,
    this.axisColor,
    this.fill,
    this.border,
    this.min,
    this.max,
  });
  final String kind;
  final String? title;
  final List<String> categories;
  final List<OfficeChartSeries> series;
  final bool horizontal; // barDir="bar"
  final String grouping; // clustered | stacked | percentStacked | standard
  final double gapWidth, overlap; // % of a bar's width
  final double holeSize; // doughnut, %
  final double firstSliceAngle; // degrees clockwise from 12 o'clock
  final String? legend; // b | t | l | r | tr, null = none
  final String? font;
  final double fontSize, titleSize;
  final int textColor;
  final int? gridColor, axisColor, fill;
  final OfficeSide? border;
  final double? min, max; // value axis scaling, when fixed
}

/// A text box (DOCX txbxContent / VML textbox): its own blocks in a sized frame.
class OfficeTextBox extends OfficeInline {
  OfficeTextBox(this.blocks, this.width, this.height, {this.wrap = OfficeWrap.block, this.x = 0, this.y = 0, this.fill, this.border});
  final List<OfficeBlock> blocks;
  final double width, height;
  final OfficeWrap wrap;
  final double x, y;
  final int? fill; // ARGB
  final OfficeSide? border;
}

sealed class OfficeBlock {}

class OfficePara extends OfficeBlock {
  OfficePara(
    this.inlines, {
    this.align = OfficeAlign.left,
    this.indentLeft = 0,
    this.indentRight = 0,
    this.firstLine = 0,
    this.hanging = 0,
    this.before = 0,
    this.after = 0,
    this.lineMultiple = 1,
    this.lineExact,
    this.marker,
    this.markerRun,
    this.keepNext = false,
    this.pageBreakBefore = false,
    this.rtl = false,
    this.fill,
    this.wrap = true,
    this.contextualSpacing = false,
    this.styleId,
    this.noteSeparator = false,
  });
  final List<OfficeInline> inlines;
  final OfficeAlign align;
  final double indentLeft, indentRight, firstLine, hanging; // pt; hanging > 0 outdents the first line / marker
  final double before, after; // paragraph spacing, pt
  final double lineMultiple; // 1 = single, 1.15, 2 …
  final double? lineExact; // exact line pitch in pt (overrides lineMultiple)
  final String? marker; // list bullet / number text, drawn in the hanging area
  final OfficeRun? markerRun; // style of the marker (null: first run)
  final bool keepNext, pageBreakBefore, rtl;
  final int? fill; // paragraph shading ARGB
  final bool wrap; // false: single line, no wrapping (PPTX wrap="none")
  final bool contextualSpacing; // no before/after spacing between paragraphs of the same [styleId]
  final String? styleId;
  final bool noteSeparator; // the footnote / endnote separator: a 2 in rule on its line

  Iterable<OfficeRun> get runs => inlines.whereType<OfficeInlineRun>().map((i) => i.run);
  String get text => runs.map((r) => r.text).join();

  OfficePara copyWith({List<OfficeInline>? inlines, double? before, double? after, bool? pageBreakBefore}) => OfficePara(
    inlines ?? this.inlines,
    align: align,
    indentLeft: indentLeft,
    indentRight: indentRight,
    firstLine: firstLine,
    hanging: hanging,
    before: before ?? this.before,
    after: after ?? this.after,
    lineMultiple: lineMultiple,
    lineExact: lineExact,
    marker: marker,
    markerRun: markerRun,
    keepNext: keepNext,
    pageBreakBefore: pageBreakBefore ?? this.pageBreakBefore,
    rtl: rtl,
    fill: fill,
    wrap: wrap,
    contextualSpacing: contextualSpacing,
    styleId: styleId,
    noteSeparator: noteSeparator,
  );
}

class OfficeSide {
  const OfficeSide(this.width, this.color, {this.dashed = false});
  final double width; // pt
  final int color; // ARGB
  final bool dashed;
}

class OfficeBorders {
  const OfficeBorders({this.left, this.top, this.right, this.bottom});
  static const none = OfficeBorders();
  final OfficeSide? left, top, right, bottom;
}

enum OfficeVMerge { none, restart, cont }

enum OfficeVAlign { top, center, bottom }

class OfficeCell {
  OfficeCell(this.blocks, {this.colSpan = 1, this.vMerge = OfficeVMerge.none, this.fill, this.borders = OfficeBorders.none, this.padding = const [5.4, 0, 5.4, 0], this.vAlign = OfficeVAlign.top});
  final List<OfficeBlock> blocks;
  final int colSpan;
  final OfficeVMerge vMerge;
  final int? fill;
  final OfficeBorders borders;
  final List<double> padding; // left, top, right, bottom (pt)
  final OfficeVAlign vAlign;
}

class OfficeRow {
  OfficeRow(this.cells, {this.minHeight = 0, this.exactHeight, this.header = false});
  final List<OfficeCell> cells;
  final double minHeight;
  final double? exactHeight;
  final bool header;
}

class OfficeTable extends OfficeBlock {
  OfficeTable(this.colWidths, this.rows, {this.indent = 0, this.align = OfficeAlign.left});
  final List<double> colWidths; // pt, one per grid column
  final List<OfficeRow> rows;
  final double indent;
  final OfficeAlign align;
  double get width => colWidths.fold(0.0, (a, b) => a + b);
}

class OfficePageBreak extends OfficeBlock {}

/// Column layout: [count] columns separated by [space] pt (DOCX w:cols).
class OfficeColumns extends OfficeBlock {
  OfficeColumns(this.blocks, this.count, this.space);
  final List<OfficeBlock> blocks;
  final int count;
  final double space;
}

/// (family, bold, italic) triples a document needs; the provider loads these faces before rendering.
typedef OfficeFontKey = ({String? family, bool bold, bool italic});

Set<OfficeFontKey> officeFontsOf(Iterable<OfficeBlock> blocks) {
  final out = <OfficeFontKey>{};
  void run(OfficeRun r) => out.add((family: r.font, bold: r.bold, italic: r.italic));
  void walk(Iterable<OfficeBlock> bs) {
    for (final b in bs) {
      switch (b) {
        case OfficePara():
          b.runs.forEach(run);
          if (b.markerRun != null) run(b.markerRun!);
          for (final i in b.inlines.whereType<OfficeTextBox>()) {
            walk(i.blocks);
          }
          for (final g in b.inlines.whereType<OfficeGraphic>()) {
            out.addAll(g.fonts);
          }
          for (final r in b.runs) {
            if (r.note != null) walk(r.note!);
          }
        case OfficeTable():
          for (final r in b.rows) {
            for (final c in r.cells) {
              walk(c.blocks);
            }
          }
        case OfficeColumns():
          walk(b.blocks);
        case OfficePageBreak():
          break;
      }
    }
  }

  walk(blocks);
  return out;
}

// ------------------------------------------------------------------------------------------------ OOXML helpers

/// Office files are zips. A "zip bomb" (a few KB that inflate to gigabytes) exhausted memory (docs/SECURITY.md
/// residual 8). The parts the converters read (XML, relationships, pictures) are inflated here into buffers that refuse
/// to grow past [maxPart] each / [maxTotal] in all, whatever sizes the zip declares — one that lies (declares 1 KB,
/// inflates to 600 MB) took 1.1 GB before (round 23 fuzz corpus). Other parts (video, audio, fonts) are never read by
/// a converter and stay compressed. A real Office file stays far below both limits (a 64 MB document.xml would already
/// be thousands of pages).
Archive ooxmlUnzip(Uint8List bytes, {int maxPart = 64 << 20, int maxTotal = 192 << 20}) {
  const tooLarge = PdfNovaFailure(FailureKind.corruptPdf, detail: 'OOXML part too large');
  final Archive a;
  try {
    a = ZipDecoder().decodeBytes(bytes);
  } catch (_) {
    throw const PdfNovaFailure(FailureKind.corruptPdf, detail: 'not an OOXML zip');
  }
  bool read(ArchiveFile f) => f.isFile && _readParts.hasMatch(f.name);
  var total = 0;
  for (final f in a.where(read)) {
    total += f.size;
    if (f.size > maxPart || total > maxTotal) throw tooLarge;
  }
  final out = Archive();
  total = 0;
  for (final f in a) {
    if (!read(f)) {
      if (f.isFile) out.addFile(f); // left compressed: no converter reads it
      continue;
    }
    final sink = _CappedOutput(math.min(maxPart, maxTotal - total), tooLarge);
    try {
      f.decompress(sink);
    } on PdfNovaFailure {
      rethrow;
    } catch (_) {
      out.addFile(f); // damaged: left as it was, so reading it fails where it did before (only if a reader needs it)
      continue;
    }
    final data = sink.getBytes();
    total += data.length;
    out.addFile(ArchiveFile(f.name, data.length, data));
  }
  return out;
}

final _readParts = RegExp(r'\.(xml|rels|vml|png|jpe?g|gif|bmp|tiff?|emf|wmf|svg|webp)$', caseSensitive: false);

/// An inflate target that throws [error] instead of growing past [limit] bytes.
class _CappedOutput extends OutputMemoryStream {
  _CappedOutput(this.limit, this.error);
  final int limit;
  final PdfNovaFailure error;

  void _grow(int n) {
    if (length + n > limit) throw error;
  }

  @override
  void writeByte(int value) {
    _grow(1);
    super.writeByte(value);
  }

  @override
  void writeBytes(List<int> bytes, {int? length}) {
    _grow(length ?? bytes.length);
    super.writeBytes(bytes, length: length);
  }

  @override
  void writeStream(InputStream stream) {
    _grow(stream.length);
    super.writeStream(stream);
  }

  @override
  void writeBackReference(int distance, int count) {
    _grow(count);
    super.writeBackReference(distance, count);
  }
}

XmlDocument? xmlPart(Archive a, String? path) {
  if (path == null) return null;
  final f = a.findFile(path);
  if (f == null || f.isCompressed) return null; // only parts ooxmlUnzip inflated within its limits
  try {
    return XmlDocument.parse(utf8.decode(f.content, allowMalformed: true));
  } on XmlException {
    return null;
  }
}

/// A picture's bytes; null when missing or not one of the parts [ooxmlUnzip] inflated within its limits (a part still
/// compressed would inflate here without a bound).
Uint8List? binPart(Archive a, String? path) => switch (path == null ? null : a.findFile(path)) {
  final f? when !f.isCompressed => f.content,
  _ => null,
};

Iterable<XmlElement> kids(XmlNode? n, String local) => n == null ? const [] : n.children.whereType<XmlElement>().where((e) => e.name.local == local);
XmlElement? kid(XmlNode? n, String local) => kids(n, local).firstOrNull;
Iterable<XmlElement> descendants(XmlNode? n, String local) => n == null ? const [] : n.descendants.whereType<XmlElement>().where((e) => e.name.local == local);
String? attr(XmlElement? e, String local) => e?.attributes.where((a) => a.name.local == local).firstOrNull?.value;
int? attrInt(XmlElement? e, String local) => int.tryParse(attr(e, local) ?? '');
double? attrNum(XmlElement? e, String local) => double.tryParse(attr(e, local) ?? '');

/// `r:id` / `r:embed` style relationship attributes (the prefixed one, not a plain `id`).
String? relAttr(XmlElement e, String local) => e.attributes.where((a) => a.name.local == local && a.name.prefix != null).firstOrNull?.value ?? attr(e, local);

/// Relationship id → part path (resolved against [baseDir]) and the relationship type's last path segment.
Map<String, String> relsOf(Archive a, String partPath) {
  final dir = partPath.contains('/') ? partPath.substring(0, partPath.lastIndexOf('/')) : '';
  final name = partPath.substring(partPath.lastIndexOf('/') + 1);
  final doc = xmlPart(a, '${dir.isEmpty ? '' : '$dir/'}_rels/$name.rels');
  if (doc == null) return const {};
  return {for (final r in descendants(doc, 'Relationship')) attr(r, 'Id')!: resolvePath(dir, attr(r, 'Target') ?? '')};
}

Map<String, String> relTypesOf(Archive a, String partPath) {
  final dir = partPath.contains('/') ? partPath.substring(0, partPath.lastIndexOf('/')) : '';
  final name = partPath.substring(partPath.lastIndexOf('/') + 1);
  final doc = xmlPart(a, '${dir.isEmpty ? '' : '$dir/'}_rels/$name.rels');
  if (doc == null) return const {};
  return {for (final r in descendants(doc, 'Relationship')) attr(r, 'Id')!: (attr(r, 'Type') ?? '').split('/').last};
}

String resolvePath(String baseDir, String target) {
  if (target.startsWith('/')) return target.substring(1);
  final out = <String>[...baseDir.split('/').where((s) => s.isNotEmpty)];
  for (final p in target.split('/')) {
    if (p == '..') {
      if (out.isNotEmpty) out.removeLast();
    } else if (p != '.' && p.isNotEmpty) {
      out.add(p);
    }
  }
  return out.join('/');
}

/// `<w:b/>`, `<w:b w:val="0"/>`, `<a:… val="false"/>` style toggles.
bool toggleOn(XmlElement? e) {
  if (e == null) return false;
  final v = attr(e, 'val');
  return v == null || !(v == '0' || v == 'false' || v == 'none' || v == 'off');
}

double twipsPt(num twips) => twips / 20;
double emuPt(num emu) => emu / 12700;

// ------------------------------------------------------------------------------------------------ colours

int? hexArgb(String? hex) {
  if (hex == null) return null;
  final h = hex.replaceFirst('#', '');
  if (h.length == 6) return 0xFF000000 | (int.tryParse(h, radix: 16) ?? 0);
  if (h.length == 8) return (int.tryParse(h.substring(2), radix: 16) ?? 0) | 0xFF000000; // ARGB, alpha forced opaque
  return null;
}

/// Theme colour scheme (dk1, lt1, accent1 …) read from theme1.xml.
Map<String, int> themeColors(XmlDocument? theme) {
  final out = <String, int>{};
  final scheme = theme == null ? null : descendants(theme, 'clrScheme').firstOrNull;
  if (scheme == null) return out;
  for (final e in scheme.children.whereType<XmlElement>()) {
    final c = e.children.whereType<XmlElement>().firstOrNull;
    final v = c == null ? null : (c.name.local == 'sysClr' ? attr(c, 'lastClr') : attr(c, 'val'));
    final argb = hexArgb(v);
    if (argb != null) out[e.name.local] = argb;
  }
  return out;
}

/// Theme latin fonts: {'major': 'Calibri Light', 'minor': 'Calibri'}.
Map<String, String> themeFonts(XmlDocument? theme) {
  final out = <String, String>{};
  if (theme == null) return out;
  for (final k in ['majorFont', 'minorFont']) {
    final latin = descendants(theme, k).firstOrNull?.let((e) => kid(e, 'latin'));
    final face = attr(latin, 'typeface');
    if (face != null && face.isNotEmpty) out[k.substring(0, 5)] = face;
  }
  return out;
}

/// DrawingML colour modifiers, in document order: lumMod / lumOff on HSL luminance; tint / shade in linear RGB (as Office
/// does: accent1 156082 tint 60 % → AAB6C1); alpha is ignored here (flattened on white later).
int applyColorMods(int argb, XmlElement colorElement) {
  var c = argb;
  for (final m in colorElement.children.whereType<XmlElement>()) {
    final v = (attrNum(m, 'val') ?? 0) / 100000;
    switch (m.name.local) {
      case 'lumMod' || 'lumOff':
        final (h, s, l) = _rgbToHsl(c);
        c = _hslToRgb(h, s, (m.name.local == 'lumMod' ? l * v : l + v).clamp(0.0, 1.0));
      case 'tint' || 'shade':
        final tint = m.name.local == 'tint';
        int ch(int x) {
          final s = x / 255, lin = s <= .04045 ? s / 12.92 : math.pow((s + .055) / 1.055, 2.4).toDouble();
          final o = tint ? lin * v + (1 - v) : lin * v;
          final e = o <= .0031308 ? o * 12.92 : 1.055 * math.pow(o, 1 / 2.4) - .055;
          return (e * 255).round().clamp(0, 255);
        }

        c = 0xFF000000 | ch(c >> 16 & 255) << 16 | ch(c >> 8 & 255) << 8 | ch(c & 255);
    }
  }
  return c;
}

/// WordprocessingML themeTint / themeShade ("99" = 60 %).
int applyWordTintShade(int argb, String? tint, String? shade) {
  var c = argb;
  final t = tint == null ? null : int.tryParse(tint, radix: 16);
  final sh = shade == null ? null : int.tryParse(shade, radix: 16);
  if (t != null) {
    int ch(int x) => (x + (255 - x) * (1 - t / 255)).round().clamp(0, 255);
    c = 0xFF000000 | ch(c >> 16 & 255) << 16 | ch(c >> 8 & 255) << 8 | ch(c & 255);
  }
  if (sh != null) {
    int ch(int x) => (x * sh / 255).round().clamp(0, 255);
    c = 0xFF000000 | ch(c >> 16 & 255) << 16 | ch(c >> 8 & 255) << 8 | ch(c & 255);
  }
  return c;
}

(double, double, double) _rgbToHsl(int argb) {
  final r = (argb >> 16 & 255) / 255, g = (argb >> 8 & 255) / 255, b = (argb & 255) / 255;
  final mx = [r, g, b].reduce((a, c) => a > c ? a : c), mn = [r, g, b].reduce((a, c) => a < c ? a : c);
  final l = (mx + mn) / 2;
  if (mx == mn) return (0, 0, l);
  final d = mx - mn;
  final s = l > .5 ? d / (2 - mx - mn) : d / (mx + mn);
  double h;
  if (mx == r) {
    h = (g - b) / d + (g < b ? 6 : 0);
  } else if (mx == g) {
    h = (b - r) / d + 2;
  } else {
    h = (r - g) / d + 4;
  }
  return (h / 6, s, l);
}

int _hslToRgb(double h, double s, double l) {
  double hue(double p, double q, double t) {
    if (t < 0) t += 1;
    if (t > 1) t -= 1;
    if (t < 1 / 6) return p + (q - p) * 6 * t;
    if (t < 1 / 2) return q;
    if (t < 2 / 3) return p + (q - p) * (2 / 3 - t) * 6;
    return p;
  }

  double r, g, b;
  if (s == 0) {
    r = g = b = l;
  } else {
    final q = l < .5 ? l * (1 + s) : l + s - l * s, p = 2 * l - q;
    r = hue(p, q, h + 1 / 3);
    g = hue(p, q, h);
    b = hue(p, q, h - 1 / 3);
  }
  int c(double v) => (v * 255).round().clamp(0, 255);
  return 0xFF000000 | c(r) << 16 | c(g) << 8 | c(b);
}

// ------------------------------------------------------------------------------------------------ lists / symbols

/// List counter text: 'decimal' | 'decimalZero' | 'lowerLetter' | 'upperLetter' | 'lowerRoman' | 'upperRoman'.
String formatListNumber(int v, String fmt) => switch (fmt) {
  'lowerLetter' => _letters(v).toLowerCase(),
  'upperLetter' => _letters(v),
  'lowerRoman' => _roman(v).toLowerCase(),
  'upperRoman' => _roman(v),
  'decimalZero' => v.toString().padLeft(2, '0'),
  _ => v.toString(),
};

String _letters(int v) => String.fromCharCode(64 + ((v - 1) % 26) + 1) * (((v - 1) ~/ 26) + 1);

String _roman(int v) {
  const t = [(1000, 'M'), (900, 'CM'), (500, 'D'), (400, 'CD'), (100, 'C'), (90, 'XC'), (50, 'L'), (40, 'XL'), (10, 'X'), (9, 'IX'), (5, 'V'), (4, 'IV'), (1, 'I')];
  final b = StringBuffer();
  var n = v;
  for (final (d, s) in t) {
    while (n >= d) {
      b.write(s);
      n -= d;
    }
  }
  return b.toString();
}

// Symbol / Wingdings private-use bullets → Unicode.
const _symbolBullets = {
  0xF0B7: '•',
  0xF0A7: '▪',
  0xF0A8: '■',
  0xF0D8: '➢',
  0xF0FC: '✓',
  0xF076: '❖',
  0xF06C: '●',
  0xF06E: '■',
  0xF0A0: '',
  0xF0B0: '°',
  0xF0E0: '⇒',
  0xF0D2: '✓',
  0xF0F0: '⇨',
  0xF0A2: '–',
  0xF0B6: '¶',
  0xF071: '❑',
  0xF077: '◆',
  0xF0FE: '☑',
  0xF0A4: '◦',
  0xF09F: '•',
  0xF0D5: '◆',
};

String mapSymbolChars(String s) => s.replaceAllMapped(RegExp(r'[-]'), (m) => _symbolBullets[m.group(0)!.codeUnitAt(0)] ?? '•');

extension LetExt<T> on T {
  R let<R>(R Function(T) f) => f(this);
}

final RegExp rtlScript = RegExp(r'[֐-ࣿיִ-﷿ﹰ-﻿]');

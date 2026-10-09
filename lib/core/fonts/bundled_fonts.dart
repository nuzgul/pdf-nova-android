// Bundled font registry shared by the PDF editor (metric-compatible fallback when re-setting existing text) and the
// Office→PDF renderer. Assets and manifest are produced by tool/fonts/build_fonts.py; licences in assets/fonts/nova/LICENSES.txt.
// Dependency-free apart from flutter/services (asset bundle + FontLoader): `BundledFonts.fromJson` + `psRename` +
// `normalizeFontName` work on plain bytes/strings and can run in isolates.
import 'dart:convert';

import 'package:flutter/services.dart';

const String bundledFontsManifest = 'assets/fonts/nova/manifest.json';

/// One face of the registry (one TTF asset).
class BundledFont {
  const BundledFont({
    required this.family,
    required this.style,
    required this.aliases,
    required this.psName,
    required this.weight,
    required this.italic,
    required this.mono,
    required this.serif,
    required this.unitsPerEm,
    required this.ascender,
    required this.descender,
    required this.capHeight,
    required this.xHeight,
    required this.avgCharWidth,
    required this.usWeightClass,
    required this.usWidthClass,
    required this.glyphCount,
    required this.asset,
    required this.bytes,
  });

  factory BundledFont.fromJson(Map<String, dynamic> j) => BundledFont(
    family: j['family'] as String,
    style: j['style'] as String,
    aliases: List<String>.from(j['aliases'] as List),
    psName: j['psName'] as String,
    weight: j['weight'] as int,
    italic: j['italic'] as bool,
    mono: j['mono'] as bool,
    serif: j['serif'] as bool,
    unitsPerEm: j['unitsPerEm'] as int,
    ascender: j['ascender'] as int,
    descender: j['descender'] as int,
    capHeight: j['capHeight'] as int,
    xHeight: j['xHeight'] as int,
    avgCharWidth: j['avgCharWidth'] as int,
    usWeightClass: j['usWeightClass'] as int,
    usWidthClass: j['usWidthClass'] as int,
    glyphCount: j['glyphCount'] as int,
    asset: j['asset'] as String,
    bytes: j['bytes'] as int,
  );

  /// Display family ("Liberation Sans") and style ("Regular" | "Bold" | "Italic" | "BoldItalic").
  final String family, style;

  /// Names this face stands in for (metric-compatible): Liberation Sans → Arial, Helvetica, ArialMT …
  final List<String> aliases;

  /// The font's own PostScript name (name id 6), e.g. "LiberationSans-Bold".
  final String psName;
  final int weight; // 400 | 700
  final bool italic, mono, serif;
  final int unitsPerEm, ascender, descender, capHeight, xHeight, avgCharWidth, usWeightClass, usWidthClass, glyphCount;

  /// Asset path ("assets/fonts/nova/LiberationSans-Bold.ttf") and file size.
  final String asset;
  final int bytes;

  bool get bold => weight >= 600;
  double get xHeightRatio => xHeight / unitsPerEm;
  double get avgWidthRatio => avgCharWidth / unitsPerEm;

  /// Family string the face is registered under with Flutter's FontLoader ("Nova LiberationSans"); all four styles of a
  /// family share it, so TextStyle(fontWeight/fontStyle) selects the face.
  String get flutterFamily => 'Nova ${family.replaceAll(' ', '')}';

  @override
  String toString() => '$family $style ($psName)';
}

/// Result of [normalizeFontName]: canonical family plus the style the name encoded. [weightHint] is the CSS weight of an
/// explicit weight token (Light 300, Medium 500, SemiBold 600, Bold 700, Black 900 …) or null when the name had none.
typedef NormalizedFontName = ({String family, bool bold, bool italic, int? weightHint});

class BundledFonts {
  BundledFonts(this.fonts, {AssetBundle? bundle}) : _bundle = bundle ?? rootBundle;

  /// Parses the manifest text (usable in isolates: no asset bundle access).
  factory BundledFonts.fromJson(String json, {AssetBundle? bundle}) =>
      BundledFonts([for (final f in (jsonDecode(json) as Map<String, dynamic>)['fonts'] as List) BundledFont.fromJson(f as Map<String, dynamic>)], bundle: bundle);

  static Future<BundledFonts>? _loading;

  /// Loads the manifest from the asset bundle once per process.
  static Future<BundledFonts> load({AssetBundle? bundle}) => _loading ??= (bundle ?? rootBundle).loadString(bundledFontsManifest).then((s) => BundledFonts.fromJson(s, bundle: bundle));

  final List<BundledFont> fonts;
  final AssetBundle _bundle;
  final _bytes = <String, Future<Uint8List>>{};
  final _flutterFamilies = <String, Future<void>>{};

  /// Family names (display) available in the registry, in manifest order.
  List<String> get families => {for (final f in fonts) f.family}.toList();

  /// Exact family/alias match (case, space and hyphen insensitive) honouring bold/italic; the raw PDF BaseFont ("ABCDEE+Arial-BoldMT")
  /// is accepted too — its style tokens are OR-ed with [bold]/[italic]. Null when the family is not bundled (use [nearest]).
  BundledFont? resolve({required String family, bool bold = false, bool italic = false}) {
    var key = _norm(family);
    var faces = fonts.where((f) => _norm(f.family) == key || f.aliases.any((a) => _norm(a) == key)).toList();
    if (faces.isEmpty) {
      final n = normalizeFontName(family);
      key = _norm(n.family);
      bold = bold || n.bold;
      italic = italic || n.italic;
      faces = fonts.where((f) => _norm(f.family) == key || f.aliases.any((a) => _norm(a) == key)).toList();
    }
    if (faces.isEmpty) return null;
    // Prefer the exact style; otherwise the closest (bold over italic, since weight changes widths more than slant).
    faces.sort((a, b) => _styleDistance(a, bold, italic).compareTo(_styleDistance(b, bold, italic)));
    return faces.first;
  }

  /// Metric-distance fallback for families that are not bundled. Serif/mono are hard classes when given; the rest is a weighted
  /// distance over weight, width class, x-height and average width ratios (both as fractions of unitsPerEm).
  BundledFont nearest({bool? serif, bool? mono, int weight = 400, int widthClass = 5, double? xHeightRatio, double? avgWidthRatio, bool italic = false}) {
    assert(fonts.isNotEmpty);
    var pool = fonts.where((f) => (mono == null || f.mono == mono) && (serif == null || f.serif == serif)).toList();
    if (pool.isEmpty) pool = fonts;
    double dist(BundledFont f) =>
        (f.weight - weight).abs() / 150 + // a wrong weight is more visible than a few percent of width/x-height
        (f.usWidthClass - widthClass).abs() / 2 +
        (f.italic == italic ? 0 : 1) +
        (mono == null && f.mono ? 1 : 0) + // monospace is a class of its own: never a generic fallback unless asked for
        (xHeightRatio == null ? 0 : (f.xHeightRatio - xHeightRatio).abs() * 20) +
        (avgWidthRatio == null ? 0 : (f.avgWidthRatio - avgWidthRatio).abs() * 20) +
        // Tie-break towards the metric-compatible core families, which are the safest generic fallbacks.
        (f.family.startsWith('Liberation') ? 0 : 0.05);
    pool.sort((a, b) => dist(a).compareTo(dist(b)));
    return pool.first;
  }

  /// Raw TTF bytes of [font], read from the asset bundle once.
  Future<Uint8List> bytes(BundledFont font) => _bytes[font.asset] ??= _bundle.load(font.asset).then((d) => d.buffer.asUint8List(d.offsetInBytes, d.lengthInBytes));

  /// Registers every face of [font]'s family with Flutter's FontLoader (once) and returns the family string to use in a
  /// TextStyle so canvases preview text in the bundled face.
  Future<String> ensureFlutterFamily(BundledFont font) async {
    final fam = font.flutterFamily;
    await (_flutterFamilies[fam] ??= () async {
      final loader = FontLoader(fam);
      for (final f in fonts.where((f) => f.family == font.family)) {
        loader.addFont(bytes(f).then((b) => ByteData.sublistView(b)));
      }
      await loader.load();
    }());
    return fam;
  }

  static int _styleDistance(BundledFont f, bool bold, bool italic) => (f.bold == bold ? 0 : 2) + (f.italic == italic ? 0 : 1);
}

String _norm(String s) => s.toLowerCase().replaceAll(RegExp(r'[^a-z0-9]'), '');

/// Rewrites name-table id 6 (PostScript name; Macintosh and Windows platforms) IN PLACE with [newPsName] fitted to the same
/// byte length (truncated, or padded with alphanumerics) and returns the modified copy. Needed because PDFium merges font
/// resources by BaseFont: a fallback whose PS name equals a font already subset into the document would be written with that
/// subset's resource and render as garbage. Fonts without a name table (or id 6) come back unchanged.
Uint8List psRename(Uint8List ttf, String newPsName) {
  final out = Uint8List.fromList(ttf);
  final d = ByteData.sublistView(out);
  if (out.length < 12) return out;
  final numTables = d.getUint16(4);
  for (var i = 0; i < numTables; i++) {
    final o = 12 + i * 16;
    if (o + 16 > out.length || String.fromCharCodes(out, o, o + 4) != 'name') continue;
    final off = d.getUint32(o + 8);
    final count = d.getUint16(off + 2), strOff = off + d.getUint16(off + 4);
    for (var r = 0; r < count; r++) {
      final rec = off + 6 + r * 12;
      final plat = d.getUint16(rec), nameId = d.getUint16(rec + 6), len = d.getUint16(rec + 8), so = strOff + d.getUint16(rec + 10);
      if (nameId != 6 || (plat != 1 && plat != 3)) continue;
      final chars = plat == 3 ? len ~/ 2 : len;
      final name = _fitPsName(newPsName, chars);
      final bytes = plat == 3
          ? [
              for (final c in name.codeUnits) ...[0, c],
            ]
          : name.codeUnits;
      out.setRange(so, so + bytes.length, bytes);
    }
  }
  return out;
}

/// ASCII PostScript name of exactly [length] chars: strips characters PostScript names cannot contain, truncates, pads.
String _fitPsName(String name, int length) {
  final clean = name.replaceAll(RegExp(r'[^A-Za-z0-9\-]'), '');
  if (clean.length >= length) return clean.substring(0, length);
  const pad = 'NovaFont0123456789';
  final b = StringBuffer(clean);
  for (var i = 0; b.length < length; i++) {
    b.write(pad[i % pad.length]);
  }
  return b.toString();
}

/// Reads a PostScript name (and Windows/Mac name-table id 6) back out of a TTF; null when absent. Mainly for tests/diagnostics.
String? readPsName(Uint8List ttf) {
  final d = ByteData.sublistView(ttf);
  if (ttf.length < 12) return null;
  final numTables = d.getUint16(4);
  for (var i = 0; i < numTables; i++) {
    final o = 12 + i * 16;
    if (String.fromCharCodes(ttf, o, o + 4) != 'name') continue;
    final off = d.getUint32(o + 8);
    final count = d.getUint16(off + 2), strOff = off + d.getUint16(off + 4);
    for (var r = 0; r < count; r++) {
      final rec = off + 6 + r * 12;
      final plat = d.getUint16(rec), nameId = d.getUint16(rec + 6), len = d.getUint16(rec + 8), so = strOff + d.getUint16(rec + 10);
      if (nameId != 6) continue;
      return plat == 3 ? String.fromCharCodes([for (var k = 1; k < len; k += 2) ttf[so + k]]) : String.fromCharCodes(ttf, so, so + len);
    }
  }
  return null;
}

// PostScript / Office font names → canonical family. Keys are normalised (lowercase alphanumerics).
const Map<String, String> _knownFamilies = {
  'arial': 'Arial',
  'arialmt': 'Arial',
  'arialunicodems': 'Arial',
  'helvetica': 'Helvetica',
  'helveticaneue': 'Helvetica Neue',
  'timesnewroman': 'Times New Roman',
  'timesnewromanps': 'Times New Roman',
  'timesnewromanpsmt': 'Times New Roman',
  'times': 'Times',
  'timesroman': 'Times',
  'couriernew': 'Courier New',
  'couriernewps': 'Courier New',
  'couriernewpsmt': 'Courier New',
  'courier': 'Courier',
  'calibri': 'Calibri',
  'cambria': 'Cambria',
  'cambriamath': 'Cambria',
  'georgia': 'Georgia',
  'verdana': 'Verdana',
  'tahoma': 'Tahoma',
  'segoeui': 'Segoe UI',
  'trebuchetms': 'Trebuchet MS',
  'roboto': 'Roboto',
  'opensans': 'Open Sans',
  'montserrat': 'Montserrat',
  'lato': 'Lato',
  'inter': 'Inter',
  'notonaskharabic': 'Noto Naskh Arabic',
  'notonaskharabicui': 'Noto Naskh Arabic',
  'notosans': 'Noto Sans',
  'notoserif': 'Noto Serif',
  'liberationsans': 'Liberation Sans',
  'liberationserif': 'Liberation Serif',
  'liberationmono': 'Liberation Mono',
  'arimo': 'Arimo',
  'tinos': 'Tinos',
  'cousine': 'Cousine',
  'carlito': 'Carlito',
  'caladea': 'Caladea',
  'gelasio': 'Gelasio',
  'symbol': 'Symbol',
  'zapfdingbats': 'ZapfDingbats',
  'wingdings': 'Wingdings',
};

// Style/weight tokens that may trail a family name (as "-Bold", ",Bold", " Bold", "Bold" glued on, "BoldMT", "BoldItalicMT"…).
const Map<String, int> _weightTokens = {
  'thin': 100,
  'hairline': 100,
  'extralight': 200,
  'ultralight': 200,
  'light': 300,
  'book': 400,
  'regular': 400,
  'normal': 400,
  'roman': 400,
  'medium': 500,
  'semibold': 600,
  'demibold': 600,
  'demi': 600,
  'bold': 700,
  'extrabold': 800,
  'ultrabold': 800,
  'heavy': 800,
  'black': 900,
  'extrablack': 900,
  'ultrablack': 900,
};
const Set<String> _italicTokens = {'italic', 'oblique', 'it', 'ital', 'slanted'};
// Tokens that carry no family information (foundry/format suffixes, widths, misc).
const Set<String> _noiseTokens = {
  'mt',
  'ps',
  'psmt',
  'std',
  'pro',
  'lt',
  'ltstd',
  'ltpro',
  'com',
  'web',
  'win',
  'condensed',
  'cond',
  'cn',
  'narrow',
  'extended',
  'ext',
  'expanded',
  'wide',
  'compressed',
  'display',
  'text',
  'caption',
  'ui',
  'identityh',
  'identityv',
  'unicode',
};

final RegExp _subsetPrefix = RegExp(r'^[A-Z]{6}\+');
// Splits camel-case / glued style suffixes: "BoldItalicMT" → Bold Italic MT, "TimesNewRomanPS" stays for the alias lookup first.
final RegExp _tokenSplit = RegExp(r'[\s,_\-]+|(?<=[a-z0-9])(?=[A-Z])');

/// Normalises a PDF BaseFont / embedded font name: strips the subset prefix ("ABCDEE+"), style and foundry suffixes, maps
/// common PostScript names to a canonical family and reports bold/italic (and an explicit weight when the name had one).
///
///   "ABCDEE+Arial-BoldMT"        → (family: Arial, bold: true, italic: false, weightHint: 700)
///   "TimesNewRomanPS-ItalicMT"   → (family: Times New Roman, bold: false, italic: true, weightHint: null)
///   "Calibri-Light"              → (family: Calibri, bold: false, italic: false, weightHint: 300)
///   "Helvetica-BoldOblique"      → (family: Helvetica, bold: true, italic: true, weightHint: 700)
NormalizedFontName normalizeFontName(String pdfBaseFont) {
  var name = pdfBaseFont.trim().replaceFirst(_subsetPrefix, '');
  if (name.startsWith('/')) name = name.substring(1);
  final tokens = [
    for (final t in name.split(_tokenSplit))
      if (t.isNotEmpty) t,
  ];
  // A face PDF NOVA embedded under its renamed PostScript name ("NvInterBol", see novaPsName): the family after "Nv",
  // so a document edited twice still resolves to the same bundled family.
  final nova = tokens.length > 1 && tokens.first == 'Nv';
  if (nova) {
    tokens.removeAt(0);
    name = name.substring(2);
  }
  // Longest token prefix that is a known family ("Times New Roman PS MT" → Times New Roman; "Segoe UI"; "Noto Naskh Arabic UI").
  String? family;
  var rest = 0;
  for (var n = tokens.length; n > 0 && family == null; n--) {
    family = _knownFamilies[_norm(tokens.take(n).join())];
    if (family != null) rest = n;
  }
  // A Nova name is cut to the original PostScript name's length ("NvLiberationSa" for "LiberationSans"): a family whose
  // key starts with what is left ("liberationsa") is that family (round 11).
  if (family == null && nova) {
    final key = _norm(name);
    final hit = _knownFamilies.keys.where((k) => k.length >= 6 && key.length >= 6 && (k.startsWith(key) || key.startsWith(k))).toList()..sort((a, b) => b.length.compareTo(a.length));
    if (hit.isNotEmpty) {
      family = _knownFamilies[hit.first];
      rest = tokens.length;
    }
  }
  var bold = false, italic = false;
  int? weightHint;
  final familyWords = <String>[];
  final styleTokens = tokens.skip(rest).toList();
  for (var i = 0; i < styleTokens.length; i++) {
    final raw = styleTokens[i];
    var t = raw.toLowerCase();
    // "SemiBold" / "ExtraLight" split by the camel-case rule into two tokens: read them as one weight (round 11).
    if (const {'semi', 'demi', 'extra', 'ultra'}.contains(t) && i + 1 < styleTokens.length && _weightTokens.containsKey(t + styleTokens[i + 1].toLowerCase())) {
      t += styleTokens[++i].toLowerCase();
    }
    if (_italicTokens.contains(t)) {
      italic = true;
    } else if (_weightTokens.containsKey(t)) {
      weightHint = _weightTokens[t];
      if (weightHint! >= 600) bold = true;
    } else if (!_noiseTokens.contains(t)) {
      familyWords.add(raw);
    }
  }
  family ??= familyWords.isEmpty ? name : familyWords.join(' ');
  return (family: family, bold: bold, italic: italic, weightHint: weightHint);
}

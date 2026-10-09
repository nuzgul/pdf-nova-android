// Font resolution for Office → PDF: a document font name (Arial, Calibri, Georgia, "+mn-lt" …) → a bundled TTF face
// from the registry (lib/core/fonts/bundled_fonts.dart) with real Bold / Italic / BoldItalic faces (never a Type1
// Helvetica-Oblique), Noto Sans Arabic ExtraCondensed for RTL scripts and Liberation Sans as the symbol fallback.
// [loadOfficeFontPack] runs on the UI isolate (asset bundle); [OfficeFontSet] is built from the pack inside the render
// isolate and owns the package:pdf font objects of one document plus their line metrics.
import 'dart:typed_data';

import 'package:flutter/services.dart' show AssetBundle, rootBundle;
import 'package:pdf/pdf.dart';

import '../fonts/bundled_fonts.dart';
import 'office_layout.dart';

const officeArabicAsset = 'assets/fonts/NotoSansArabic-ExtraCondensed.ttf';
const officeDefaultFamily = 'Calibri';
const officeSymbolFamily = 'Liberation Sans'; // widest symbol coverage of the bundle (bullets, arrows, box drawing)

/// The faces a document needs, as plain bytes (isolate-safe).
class OfficeFontPack {
  const OfficeFontPack(this.manifest, this.ttf);
  final String manifest; // bundled-fonts manifest JSON
  final Map<String, Uint8List> ttf; // asset path → TTF bytes
}

final _serifRe = RegExp(
  r'serif|times|georgia|garamond|book antiqua|bookman|cambria|minion|palatino|century|baskerville|didot|bodoni|constantia|caslon|caladea|gelasio|tinos|aptos serif|sitka|charter',
);
final _monoRe = RegExp(r'mono|courier|consolas|lucida console|menlo|cousine|code');

/// Document font family → bundled face: alias table first (Arial → Liberation Sans, Calibri → Carlito, Cambria → Caladea,
/// Georgia → Gelasio …), otherwise the metrically nearest face of the same class (serif / sans / mono).
BundledFont resolveOfficeFace(BundledFonts reg, String? family, {bool bold = false, bool italic = false}) {
  var f = (family == null || family.trim().isEmpty) ? officeDefaultFamily : family.trim();
  if (RegExp('^(symbol|wingdings)', caseSensitive: false).hasMatch(f)) f = officeSymbolFamily; // glyphs mapped to Unicode
  final direct = reg.resolve(family: f, bold: bold, italic: italic);
  if (direct != null) return direct;
  final n = f.toLowerCase();
  final mono = _monoRe.hasMatch(n);
  return reg.nearest(serif: mono ? null : _serifRe.hasMatch(n) && !n.contains('sans'), mono: mono, weight: bold ? 700 : 400, italic: italic);
}

/// Loads the manifest and the TTF bytes for [keys] (plus the default face, the symbol face and the Arabic fallback).
Future<OfficeFontPack> loadOfficeFontPack(Iterable<OfficeFontKey> keys, {AssetBundle? bundle}) async {
  final b = bundle ?? rootBundle;
  final manifest = await b.loadString(bundledFontsManifest);
  final reg = BundledFonts.fromJson(manifest, bundle: b);
  final ttf = <String, Uint8List>{};
  for (final k in {...keys, (family: officeDefaultFamily, bold: false, italic: false), (family: officeSymbolFamily, bold: false, italic: false)}) {
    final face = resolveOfficeFace(reg, k.family, bold: k.bold, italic: k.italic);
    ttf[face.asset] ??= await reg.bytes(face);
  }
  ttf[officeArabicAsset] = (await b.load(officeArabicAsset)).let((d) => d.buffer.asUint8List(d.offsetInBytes, d.lengthInBytes));
  return OfficeFontPack(manifest, ttf);
}

/// hhea metrics of a TTF as fractions of the em. Word's and PowerPoint's single line pitch is
/// ascender − descender + lineGap (Calibri 11 pt → 13.4 pt, Arial 11 pt → 12.65 pt).
class FontLineMetrics {
  const FontLineMetrics(this.ascent, this.descent, this.lineGap);
  final double ascent, descent, lineGap; // descent negative
  double get natural => ascent - descent;
  double get single => ascent - descent + lineGap;
}

FontLineMetrics ttfLineMetrics(Uint8List ttf) {
  const fallback = FontLineMetrics(.9, -.2, .05);
  final d = ByteData.sublistView(ttf);
  if (ttf.length < 12) return fallback;
  final n = d.getUint16(4);
  int? head, hhea;
  for (var i = 0; i < n; i++) {
    final o = 12 + i * 16;
    if (o + 16 > ttf.length) break;
    final tag = String.fromCharCodes(ttf, o, o + 4);
    if (tag == 'head') head = d.getUint32(o + 8);
    if (tag == 'hhea') hhea = d.getUint32(o + 8);
  }
  if (head == null || hhea == null || head + 20 > ttf.length || hhea + 10 > ttf.length) return fallback;
  final upm = d.getUint16(head + 18);
  if (upm == 0) return fallback;
  return FontLineMetrics(d.getInt16(hhea + 4) / upm, d.getInt16(hhea + 6) / upm, d.getInt16(hhea + 8) / upm);
}

/// hhea metrics of the Office fonts themselves (per em). A bundled stand-in shares the advance widths but not always
/// the vertical metrics (Caladea 1.15 vs Cambria 1.17 em, Gelasio 1.27 vs Georgia 1.14 em), so line pitch comes from
/// this table when the document names one of these families. Calibri uses Carlito's (identical pitch, win ascent).
const officeLineMetrics = {
  'calibri': FontLineMetrics(.9521, -.2686, 0),
  'calibri light': FontLineMetrics(.9521, -.2686, 0),
  'cambria': FontLineMetrics(.9502, -.2222, 0),
  'georgia': FontLineMetrics(.9170, -.2192, 0),
  'arial': FontLineMetrics(.9053, -.2119, .0327),
  'times new roman': FontLineMetrics(.8911, -.2163, .0425),
  'courier new': FontLineMetrics(.8325, -.3003, 0),
  'verdana': FontLineMetrics(1.0054, -.2100, 0),
  'tahoma': FontLineMetrics(1.0005, -.2065, 0),
  'segoe ui': FontLineMetrics(1.0791, -.2510, 0),
  'trebuchet ms': FontLineMetrics(.9390, -.2222, 0),
  'garamond': FontLineMetrics(.8618, -.2632, 0),
  'century gothic': FontLineMetrics(1.0059, -.2202, 0),
  'consolas': FontLineMetrics(.7427, -.2573, .1709),
  'book antiqua': FontLineMetrics(.9233, -.2822, 0),
  'arial narrow': FontLineMetrics(.9355, -.2119, 0),
  'symbol': FontLineMetrics(1.0054, -.2197, 0),
  'wingdings': FontLineMetrics(.8989, -.2109, 0),
};

/// Fonts of one PDF being rendered (built inside the render isolate from an [OfficeFontPack]).
class OfficeFontSet {
  OfficeFontSet(this.pack, this.doc) : reg = BundledFonts.fromJson(pack.manifest);
  final OfficeFontPack pack;
  final PdfDocument doc;
  final BundledFonts reg;
  final _fonts = <String, PdfTtfFont>{};
  final _assets = <String, String>{}; // "family|b|i" → asset
  final _metrics = <String, FontLineMetrics>{};

  Uint8List _bytes(String asset) => pack.ttf[asset] ?? pack.ttf.values.first;

  PdfTtfFont fontFor(String asset) => _fonts[asset] ??= PdfTtfFont(doc, ByteData.sublistView(_bytes(asset)));

  BundledFont face(String? family, {bool bold = false, bool italic = false}) => resolveOfficeFace(reg, family, bold: bold, italic: italic);

  String assetOf(String? family, {bool bold = false, bool italic = false}) {
    final key = '${family ?? ''}|$bold|$italic';
    return _assets[key] ??= face(family, bold: bold, italic: italic).asset;
  }

  PdfTtfFont font(String? family, {bool bold = false, bool italic = false}) => fontFor(assetOf(family, bold: bold, italic: italic));

  PdfTtfFont get arabic => fontFor(officeArabicAsset);
  PdfTtfFont get symbol => font(officeSymbolFamily);

  FontLineMetrics metrics(String asset) => _metrics[asset] ??= ttfLineMetrics(_bytes(asset));

  /// Line metrics of a loaded font (from its hhea table).
  FontLineMetrics metricsOf(PdfTtfFont f) {
    final upm = f.font.unitsPerEm;
    return _metrics[f.fontName] ??= FontLineMetrics(f.font.ascent / upm, f.font.descent / upm, f.font.lineGap / upm);
  }

  /// Line metrics for text of [family] set in [f]: the Office font's own metrics when [f] is that family's stand-in,
  /// else [f]'s (fallback pieces: Arabic, symbols).
  FontLineMetrics lineMetrics(String? family, PdfTtfFont f, {bool bold = false, bool italic = false}) {
    final own = officeLineMetrics[(family ?? officeDefaultFamily).trim().toLowerCase()];
    final base = font(family, bold: bold, italic: italic);
    // Arabic pieces take the pitch of the document's font (Word sets Arabic in Arial's line height), not the Arabic face's own.
    if (identical(f, arabic)) return own ?? metricsOf(base);
    return own != null && identical(f, base) ? own : metricsOf(f);
  }

  /// The asset a run is set in: the Arabic face for RTL text, else its resolved family face.
  String runAsset(OfficeRun r) => rtlScript.hasMatch(r.text) ? officeArabicAsset : assetOf(r.font, bold: r.bold, italic: r.italic);

  /// Glyph-complete pieces of [text]: every rune is drawn by the first font that has it — [primary], then the Arabic
  /// face, the symbol face and the default face. Runes no bundled font covers are dropped (never a .notdef box).
  List<(String, PdfTtfFont)> pieces(String text, PdfTtfFont primary) {
    final out = <(String, PdfTtfFont)>[];
    final chain = [primary, arabic, symbol, font(officeDefaultFamily)];
    PdfTtfFont? cur;
    final buf = StringBuffer();
    void flush() {
      if (buf.isNotEmpty && cur != null) out.add((buf.toString(), cur));
      buf.clear();
    }

    for (final rune in text.runes) {
      PdfTtfFont? f;
      if (rune == 0x20 || rune == 0x09 || rune == 0xA0) {
        f = cur ?? primary; // whitespace stays with the current piece
      } else {
        for (final c in chain) {
          if (c.isRuneSupported(rune)) {
            f = c;
            break;
          }
        }
      }
      if (f == null) continue;
      if (f != cur) {
        flush();
        cur = f;
      }
      buf.writeCharCode(rune);
    }
    flush();
    return out;
  }
}

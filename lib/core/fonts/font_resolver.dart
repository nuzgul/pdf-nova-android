// Which face a replacement for EXISTING PDF text is written in (owner, round 11 items 3 and 6): the font's identity
// normalised from its PDF name and its embedded program, then an ordered plan — the object's own program when it
// has the glyphs, a full local face of the same family, the metric-compatible twin (Arial → Liberation Sans,
// Calibri → Carlito, Cambria → Caladea, Georgia → Gelasio, Times → Liberation Serif), the nearest bundled face, and
// only then the app's Inter / Noto Naskh, each step tagged EXACT / MATCHED / FALLBACK with its reason. Pure Dart: the
// editor (pdfium_edit.dart) loads the faces and verifies each by reading the text back through PDFium.
import 'dart:typed_data';

import '../pdf/pdf_fonts.dart';
import 'bundled_fonts.dart';

/// What an embedded sfnt program (TrueType / OpenType) says about itself. [glyphs] = unicodes with a real outline,
/// null when the program is CFF-based or has no usable cmap (then only the page's own characters are trusted).
class SfntFacts {
  SfntFacts({this.fsType = -1, this.weightClass, this.italic, this.glyphs, this.arabicGids});
  final int fsType; // OS/2 fsType, -1 when there is no OS/2 table
  final int? weightClass; // OS/2 usWeightClass (100–900)
  final bool? italic; // OS/2 fsSelection bit 0, else head.macStyle bit 1
  final Set<int>? glyphs;

  /// Glyph index of every Arabic code point (U+0600–06FF, U+FB50–FEFF) the cmap maps, for [reachableForms].
  final Map<int, int>? arabicGids;

  bool hasGlyph(int rune) => glyphs?.contains(rune) ?? false;

  Map<int, int>? _lowestByGid;

  /// [shaped] (presentation forms from arabic_shape.dart) with every form whose glyph the font also maps from a lower
  /// code point replaced by that code point — the same outline, but reachable: PDFium's `FPDFText_LoadFont` keeps ONE
  /// unicode per glyph (the lowest), so the isolated forms Noto Naskh shares with the base letters (FEED = 0648 …)
  /// would otherwise be set as glyph 0 and drawn as a box (owner, round 11; measured on "جدول").
  String reachableForms(String shaped) {
    final gids = arabicGids;
    if (gids == null) return shaped;
    final lowest = _lowestByGid ??= () {
      final m = <int, int>{};
      for (final e in gids.entries) {
        final cur = m[e.value];
        if (cur == null || e.key < cur) m[e.value] = e.key;
      }
      return m;
    }();
    return String.fromCharCodes([
      for (final r in shaped.runes)
        if (r >= 0xFB50 && r <= 0xFEFF && gids[r] != null) lowest[gids[r]!] ?? r else r,
    ]);
  }

  /// Parses [b]; null when it is not an sfnt (bare CFF / Type 1 programs).
  static SfntFacts? parse(Uint8List b) {
    if (b.length < 12) return null;
    final d = ByteData.sublistView(b);
    final tag = d.getUint32(0);
    if (tag != 0x00010000 && tag != 0x74727565 && tag != 0x4F54544F) return null; // 1.0, 'true', 'OTTO'
    final tables = <String, (int, int)>{};
    final n = d.getUint16(4);
    for (var i = 0; i < n; i++) {
      final o = 12 + i * 16;
      if (o + 16 > b.length) break;
      final off = d.getUint32(o + 8), len = d.getUint32(o + 12);
      if (off < b.length) tables[String.fromCharCodes(b, o, o + 4)] = (off, len);
    }
    var fsType = -1;
    int? weight;
    bool? italic;
    if (tables['OS/2'] case (final off, final len) when len >= 64 && off + 64 <= b.length) {
      weight = d.getUint16(off + 4);
      fsType = d.getUint16(off + 8);
      italic = d.getUint16(off + 62) & 1 != 0;
    } else if (tables['head'] case (final off, _) when off + 46 <= b.length) {
      italic = d.getUint16(off + 44) & 2 != 0;
    }
    final arabic = <int, int>{};
    final glyphs = _glyphs(b, d, tables, arabic);
    return SfntFacts(fsType: fsType, weightClass: weight, italic: italic, glyphs: tag == 0x4F54544F ? null : glyphs, arabicGids: arabic.isEmpty ? null : arabic);
  }

  /// Unicodes the cmap (3,1 / 3,10 / 0,x; formats 4 and 12) maps to a glyph with outline data in glyf. Null for a
  /// synthetic cmap (a subsetter's Identity-H program that numbers its glyphs from 0 in order of use — package:pdf,
  /// PDF NOVA's own outputs): its "unicodes" are glyph indices, and PDFium can only set the characters such a font's
  /// ToUnicode knows, which is what the page's own characters tell.
  static Set<int>? _glyphs(Uint8List b, ByteData d, Map<String, (int, int)> t, Map<int, int> arabic) {
    final cmap = t['cmap'], head = t['head'], loca = t['loca'], maxp = t['maxp'];
    if (cmap == null) return null;
    final cff = head == null || loca == null || maxp == null; // OpenType CFF: no glyf / loca, outlines not checked
    // Every read inside the font (audit 2026-11-21: a truncated head / maxp / cmap threw, and the editor could neither
    // read nor save that page); a cmap describing more than ~1M characters is a crafted one: unknown, not walked.
    if (!cff && (head.$1 + 52 > b.length || maxp.$1 + 6 > b.length)) return null;
    final long = cff ? false : d.getUint16(head.$1 + 50) != 0, numGlyphs = cff ? 0 : d.getUint16(maxp.$1 + 4);
    var budget = 1 << 20;
    bool drawn(int gid) {
      if (cff) return gid > 0;
      if (gid <= 0 || gid >= numGlyphs) return false;
      final o = loca.$1 + gid * (long ? 4 : 2);
      if (o + (long ? 8 : 4) > b.length) return false;
      return long ? d.getUint32(o + 4) > d.getUint32(o) : d.getUint16(o + 2) > d.getUint16(o);
    }

    void seen(int c, int gid) {
      if (gid > 0 && ((c >= 0x600 && c <= 0x6FF) || (c >= 0xFB50 && c <= 0xFEFF))) arabic[c] = gid;
    }

    final out = <int>{};
    final base = cmap.$1;
    if (base + 4 > b.length) return null;
    final n = d.getUint16(base + 2);
    var found = false;
    for (var i = 0; i < n; i++) {
      final rec = base + 4 + i * 8;
      if (rec + 8 > b.length) break;
      final plat = d.getUint16(rec), enc = d.getUint16(rec + 2), off = base + d.getUint32(rec + 4);
      if (!(plat == 0 || (plat == 3 && (enc == 1 || enc == 10))) || off + 4 > b.length) continue;
      final format = d.getUint16(off);
      if (format == 4) {
        if (off + 14 > b.length) continue;
        final segs = d.getUint16(off + 6) ~/ 2;
        final ends = off + 14, starts = ends + segs * 2 + 2, deltas = starts + segs * 2, ranges = deltas + segs * 2;
        if (ranges + segs * 2 > b.length) continue;
        for (var s = 0; s < segs; s++) {
          final end = d.getUint16(ends + s * 2), start = d.getUint16(starts + s * 2), delta = d.getUint16(deltas + s * 2), ro = d.getUint16(ranges + s * 2);
          if (start == 0xFFFF) continue;
          for (var c = start; c <= end && c != 0xFFFF; c++) {
            if (--budget < 0) return null;
            int gid;
            if (ro == 0) {
              gid = (c + delta) & 0xFFFF;
            } else {
              final a = ranges + s * 2 + ro + (c - start) * 2;
              if (a + 2 > b.length) continue;
              gid = d.getUint16(a);
              if (gid != 0) gid = (gid + delta) & 0xFFFF;
            }
            seen(c, gid);
            if (drawn(gid)) out.add(c);
          }
        }
        found = true;
      } else if (format == 12) {
        if (off + 16 > b.length) continue;
        final groups = d.getUint32(off + 12);
        for (var g = 0; g < groups; g++) {
          final a = off + 16 + g * 12;
          if (a + 12 > b.length) break;
          final start = d.getUint32(a), end = d.getUint32(a + 4), gid0 = d.getUint32(a + 8);
          if (gid0 == 0) return null; // a character mapped to .notdef: synthetic
          for (var c = start; c <= end && c - start < 0x10000; c++) {
            if (--budget < 0) return null;
            seen(c, gid0 + c - start);
            if (drawn(gid0 + c - start)) out.add(c);
          }
        }
        found = true;
      }
    }
    return found && !cff ? out : null;
  }
}

/// CSS weight of an existing PDF font. The name's own token ("-Bold", "Light", "SemiBold") wins, then the embedded
/// program's OS/2 usWeightClass, then the descriptor's ForceBold flag; PDFium's StemV-based [stemWeight] only tells
/// bold from regular (Word writes StemV 40–52 for regular Arial / Calibri, which it reports as 200–300 — not Light).
int resolveWeight(String baseFont, {int? weightClass, int flags = 0, int stemWeight = -1}) {
  final hint = normalizeFontName(baseFont).weightHint;
  if (hint != null) return hint;
  if (weightClass != null && weightClass >= 100 && weightClass <= 900) return ((weightClass / 100).round() * 100).clamp(100, 900);
  if (flags & (1 << 18) != 0) return 700;
  return stemWeight >= 500 ? 700 : 400;
}

/// Where a candidate face comes from.
enum FaceSource { own, standard, library, bundled, nearest, script }

/// One step of the plan: the editor loads the face named here and verifies it. [match] / [notice] / [reason] are
/// reported to the user (notice) and to the QA diagnostics (reason).
class FaceChoice {
  const FaceChoice(this.source, this.match, this.notice, {required this.family, required this.reason, this.weight = 400, this.italic = false, this.key, this.standardName, this.fakeItalic = false, this.shape = false});
  final FaceSource source;
  final FontMatch match;
  final FontNotice notice;
  final String family, reason;
  final int weight;
  final bool italic;

  /// Asset path / library key of the face bytes in the [PdfFontPack] (bundled, library); the standard-14 name.
  final String? key, standardName;
  final bool fakeItalic, shape;

  @override
  String toString() => '$source ${match.name} $family $weight${italic ? ' italic' : ''}: $reason';
}

/// Characters the standard-14 faces encode (Latin-1 plus the WinAnsi extras in 0x80–0x9F).
final _winAnsiExtras = '€‚ƒ„…†‡ˆ‰Š‹ŒŽ‘’“”•–—˜™š›œžŸ'.runes.toSet();
bool winAnsiText(String s) => s.runes.every((r) => r < 0x80 || (r >= 0xA0 && r <= 0xFF) || _winAnsiExtras.contains(r));

/// The character set the registry faces are subset to (tool/fonts/build_fonts.py UNICODES).
bool latinSubsetText(String s) => s.runes.every(
  (r) =>
      r < 0x180 ||
      (r >= 0x2C6 && r <= 0x2C7) ||
      (r >= 0x2D8 && r <= 0x2DD) ||
      (r >= 0x2000 && r <= 0x206F) ||
      (r >= 0x20A0 && r <= 0x20CF) ||
      r == 0x2116 ||
      r == 0x2122 ||
      r == 0x2126 ||
      r == 0x2212 ||
      r == 0x25AA ||
      r == 0x25E6 ||
      r == 0xFB01 ||
      r == 0xFB02,
);

final _rtlText = RegExp(r'[֐-ࣿיִ-﷿ﹰ-﻿]');
final _arabicText = RegExp('[؀-ۿݐ-ݿﭐ-﷿ﹰ-﻿]');

/// Standard-14 face for [family] (normalised, or a raw BaseFont) in the Helvetica / Arial, Times / Times New Roman
/// and Courier / Courier New classes with the wanted style; null for other families.
String? standardFontFor(String family, {bool bold = false, bool italic = false}) {
  final key = normalizeFontName(family).family.toLowerCase().replaceAll(RegExp(r'[^a-z]'), '');
  final base = switch (key) {
    'helvetica' || 'arial' => 'Helvetica',
    'times' || 'timesnewroman' => 'Times',
    'courier' || 'couriernew' => 'Courier',
    _ => null,
  };
  if (base == null) return null;
  final v = (bold ? 1 : 0) + (italic ? 2 : 0);
  return base == 'Times' ? const ['Times-Roman', 'Times-Bold', 'Times-Italic', 'Times-BoldItalic'][v] : [base, '$base-Bold', '$base-Oblique', '$base-BoldOblique'][v];
}

/// The faces to try for [text] replacing an object in style [st], best first.
/// [ownCovers]: the object's own program can draw every character (checked by the editor against the embedded
/// program's cmap / glyf, else the page's own characters, else WinAnsi for a non-embedded font). [allowOwn] is false
/// when another weight / slant is wanted. [library]: full faces the font library holds (agent "fonts"); [registry]:
/// the bundled metric-compatible faces. The editor verifies every step by reading the written text back.
List<FaceChoice> planFaces(
  PdfFontDescriptor st,
  String text, {
  required bool bold,
  required bool italic,
  required bool allowOwn,
  required bool ownCovers,
  BundledFonts? registry,
  List<LibraryFace> library = const [],
  bool interAvailable = true,
  bool naskhAvailable = true,
}) {
  final out = <FaceChoice>[];
  final rtl = _rtlText.hasMatch(text);
  final wantWeight = bold ? (st.weight >= 600 ? st.weight : 700) : (st.weight >= 600 ? 400 : st.weight);
  final family = st.family;
  final interSame = family == 'Inter' && !italic;
  final inter = FaceChoice(
    FaceSource.script,
    interSame ? FontMatch.exact : FontMatch.fallback,
    interSame ? FontNotice.none : FontNotice.scriptFallback,
    family: 'Inter',
    weight: bold ? 700 : 400,
    italic: italic,
    fakeItalic: italic,
    reason: interSame ? 'the full Inter the app ships' : 'characters outside the bundled Latin subsets: the app\'s full Inter',
  );
  final naskhSame = family == 'Noto Naskh Arabic';
  final naskh = FaceChoice(
    FaceSource.script,
    naskhSame ? FontMatch.exact : FontMatch.fallback,
    naskhSame ? FontNotice.none : FontNotice.scriptFallback,
    family: 'Noto Naskh Arabic',
    shape: true,
    reason: naskhSame ? 'the full Noto Naskh Arabic the app ships' : 'Arabic script: PDFium has no shaper, the text is shaped and written in the app\'s Noto Naskh',
  );
  if (!rtl) {
    if (allowOwn && st.fontHandle != 0 && !st.restrictedLicense && ownCovers) {
      out.add(
        FaceChoice(
          FaceSource.own,
          FontMatch.exact,
          st.embedded ? FontNotice.reusedEmbedded : FontNotice.none,
          family: family,
          weight: st.weight,
          italic: st.italic,
          reason: st.embedded ? 'embedded program ${st.baseFont} has every glyph: re-set in place' : 'non-embedded ${st.baseFont}: same font resource',
        ),
      );
    }
    final std = standardFontFor(family, bold: bold, italic: italic);
    final stdSame = std != null && std.split('-').first == st.baseFont.split('-').first;
    if (std != null && !st.embedded && stdSame && winAnsiText(text)) {
      // Another style of the same non-embedded standard family is no substitution (Helvetica → Helvetica-Bold).
      out.add(FaceChoice(FaceSource.standard, FontMatch.exact, FontNotice.none, family: std.split('-').first, weight: bold ? 700 : 400, italic: italic, standardName: std, reason: 'same standard-14 family as the original, not embedded'));
    }
    // A full face of the same family: upright Inter is shipped whole outside the registry (the app's UI font), then
    // the library (fonts agent), then the bundled registry under its own name.
    if (interSame && interAvailable) out.add(inter);
    // Digits / punctuation typed into a line set in Noto Naskh keep its family (a subset lacks them).
    if (naskhSame && naskhAvailable) out.add(naskh);
    for (final f in library.where((f) => _sameFamily(f.family, family))) {
      if (f.italic == italic && (f.weight - wantWeight).abs() <= 50) {
        out.add(FaceChoice(FaceSource.library, FontMatch.exact, FontNotice.sameFamily, family: f.family, weight: f.weight, italic: f.italic, key: f.key, reason: 'full ${f.family} ${f.weight}${f.italic ? ' italic' : ''} from the font library'));
      }
    }
    if (registry != null && latinSubsetText(text)) {
      final face = registry.resolve(family: family, bold: bold, italic: italic);
      if (face != null && face.bold == bold && (italic || !face.italic)) {
        final same = _sameFamily(face.family, family);
        out.add(
          FaceChoice(
            FaceSource.bundled,
            same ? FontMatch.exact : FontMatch.metricCompatible,
            same ? FontNotice.sameFamily : FontNotice.metricCompatible,
            family: face.family,
            weight: face.weight,
            italic: face.italic,
            key: face.asset,
            fakeItalic: italic && !face.italic,
            reason: same ? 'bundled ${face.family} ${face.style}' : 'metric-compatible twin of $family: ${face.family} ${face.style} (same advance widths)',
          ),
        );
      }
      // Nearest library face of another family before a generic bundled fallback: closer in weight than 400 / 700.
      for (final f in library.where((f) => f.italic == italic && !_sameFamily(f.family, family))) {
        if (f.weight == wantWeight && wantWeight != 400 && wantWeight != 700 && st.genericClass != 'serif' && st.genericClass != 'mono') {
          out.add(FaceChoice(FaceSource.library, FontMatch.fallback, FontNotice.nearestFallback, family: f.family, weight: f.weight, italic: f.italic, key: f.key, reason: '${f.family} $wantWeight: the weight $family has, which no bundled face offers'));
          break;
        }
      }
      final mono = st.genericClass == 'mono';
      final near = registry.nearest(serif: mono ? null : st.genericClass == 'serif', mono: mono, weight: bold ? (st.weight >= 600 ? st.weight : 700) : (st.weight >= 600 ? 400 : st.weight), italic: italic);
      if (near != face) {
        out.add(
          FaceChoice(
            FaceSource.nearest,
            FontMatch.fallback,
            FontNotice.nearestFallback,
            family: near.family,
            weight: near.weight,
            italic: near.italic,
            key: near.asset,
            fakeItalic: italic && !near.italic,
            reason: 'nothing bundled for $family: nearest ${st.genericClass} face by weight / slant is ${near.family} ${near.style}',
          ),
        );
      }
    }
    if (std != null && winAnsiText(text) && !(stdSame && !st.embedded)) {
      // Last resort for the Helvetica / Times / Courier classes: the reader's own substitute (not embedded, so it
      // depends on the viewer); after the bundled twins, which are embedded and look the same everywhere.
      out.add(FaceChoice(FaceSource.standard, FontMatch.fallback, FontNotice.standardFont, family: std.split('-').first, weight: bold ? 700 : 400, italic: italic, standardName: std, reason: 'standard-14 $std, not embedded: the viewer substitutes it'));
    }
  }
  if (rtl || _arabicText.hasMatch(text)) {
    if (naskhAvailable && !out.contains(naskh)) out.add(naskh);
  } else if (interAvailable && !out.contains(inter)) {
    out.add(inter);
  }
  return out;
}

bool _sameFamily(String a, String b) => _key(a) == _key(b);
String _key(String s) => s.toLowerCase().replaceAll(RegExp(r'[^a-z0-9]'), '');

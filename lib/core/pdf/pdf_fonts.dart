// Font identity of existing PDF text and the data the editor needs to re-set it in the same face (SPEC §24–27):
// [PdfFontDescriptor] is what PDFium reports about a text object (plus inferred spacing), [FontResolution] says
// which face a replacement ended up in, and [PdfFontPack] carries bundled font bytes to the PDFium worker isolate
// (which has no asset access). The resolution order itself lives in PdfiumPage.replaceText (pdfium_edit.dart).
import 'dart:typed_data';

import 'package:flutter/services.dart' show AssetBundle, rootBundle;

import '../fonts/bundled_fonts.dart';

/// Style of one existing text object as PDFium reports it. Plain data: crosses isolates and can be kept in edit items.
/// Points everywhere; the matrix is the PDF text matrix (x' = a·x + c·y + e, y' = b·x + d·y + f).
class PdfFontDescriptor {
  const PdfFontDescriptor({
    this.baseFont = '',
    this.subset = false,
    this.family = '',
    this.genericClass = 'sans',
    this.bold = false,
    this.italic = false,
    this.weight = 400,
    this.italicAngle = 0,
    this.flags = 0,
    this.embedded = false,
    this.fontHandle = 0,
    this.fontDataLength = 0,
    this.fsType = -1,
    this.size = 12,
    this.effectiveSize = 12,
    this.ascent = 0,
    this.descent = 0,
    this.renderMode = 0,
    this.fillArgb = 0xFF000000,
    this.strokeArgb,
    this.strokeWidth = 1,
    this.a = 1,
    this.b = 0,
    this.c = 0,
    this.d = 1,
    this.e = 0,
    this.f = 0,
    this.baselineX = 0,
    this.baselineY = 0,
    this.charSpacing = 0,
    this.wordSpacing = 0,
    this.horizontalScaling = 1,
    this.spacingKnown = false,
  });

  /// BaseFont without the subset prefix ("Arial-BoldMT"); [subset] when it had one ("ABCDEE+").
  final String baseFont;
  final bool subset;

  /// Normalised identity ([normalizeFontName]): "Arial", "Times New Roman", "Calibri" …; [genericClass] sans | serif | mono.
  final String family, genericClass;
  final bool bold, italic;

  /// CSS-like weight 100–900: the name's weight token when it has one, else PDFium's FontWeight/StemV estimate.
  final int weight;
  final int italicAngle, flags;
  final bool embedded;

  /// FPDF_FONT address of the object's own font — valid only inside the editor run that read it (0 when none).
  final int fontHandle;

  /// Bytes of the embedded font program (0 when not embedded) and its OS/2 fsType (-1 unknown / no OS/2 table).
  final int fontDataLength, fsType;

  /// Tf size and what the reader sees (size × vertical matrix scale).
  final double size, effectiveSize;
  final double ascent, descent; // at [size]
  final int renderMode; // FPDF_TEXTRENDERMODE_* index: 0 fill, 1 stroke, 2 fill+stroke, 3 invisible, 4–7 + clip
  final int fillArgb;
  final int? strokeArgb; // only read when the render mode strokes
  final double strokeWidth;
  final double a, b, c, d, e, f;

  /// Page-space origin of the first glyph (= e, f unless the object starts with a pen move).
  final double baselineX, baselineY;

  /// Inferred Tc / Tw as drawn (page points: the PDF value × the matrix's horizontal scale) and Tz (horizontal /
  /// vertical scale of the matrix, 1 = none; PDFium folds Tz into the text matrix, so it survives edits by itself).
  /// Zeros with [spacingKnown] false when the advances were too irregular to tell (kerned text, RTL, missing widths).
  final double charSpacing, wordSpacing, horizontalScaling;
  final bool spacingKnown;

  /// Letter / word spacing that FPDFPage_GenerateContent would drop and that is worth keeping (see PdfiumPage.editText
  /// for how): below 0.15 pt per glyph the loss is invisible and not worth one object per glyph.
  bool get hasSpacing => spacingKnown && (charSpacing.abs() >= .15 || wordSpacing.abs() >= .15);

  /// OS/2 fsType bit 1 (Restricted License embedding) with neither Preview & Print (bit 2) nor Editable (bit 3): the
  /// font program may not be used to set new text. Fonts without an OS/2 table are treated as installable.
  bool get restrictedLicense => fsType > 0 && (fsType & 0x0002) != 0 && (fsType & 0x000C) == 0;

  /// This style with letter / word spacing [charSpacing] / [wordSpacing] (page points) known.
  PdfFontDescriptor withSpacing(double charSpacing, double wordSpacing) => PdfFontDescriptor(
    baseFont: baseFont,
    subset: subset,
    family: family,
    genericClass: genericClass,
    bold: bold,
    italic: italic,
    weight: weight,
    italicAngle: italicAngle,
    flags: flags,
    embedded: embedded,
    fontHandle: fontHandle,
    fontDataLength: fontDataLength,
    fsType: fsType,
    size: size,
    effectiveSize: effectiveSize,
    ascent: ascent,
    descent: descent,
    renderMode: renderMode,
    fillArgb: fillArgb,
    strokeArgb: strokeArgb,
    strokeWidth: strokeWidth,
    a: a,
    b: b,
    c: c,
    d: d,
    e: e,
    f: f,
    baselineX: baselineX,
    baselineY: baselineY,
    charSpacing: charSpacing,
    wordSpacing: wordSpacing,
    horizontalScaling: horizontalScaling,
    spacingKnown: true,
  );

  bool get rotated => b.abs() > 1e-3 || a < 0;
  bool get stroked => renderMode == 1 || renderMode == 2 || renderMode == 5 || renderMode == 6;
}

enum FontMatch { exact, metricCompatible, fallback, failed }

/// What the UI should tell the user (it localises; [FontResolution.requested] / [familyUsed] fill the placeholders).
enum FontNotice {
  none, // same font program as the original
  reusedEmbedded, // the original's embedded font was reused
  standardFont, // non-embedded original re-set in the matching standard-14 face (Arial → Helvetica …)
  metricCompatible, // bundled face with the same widths (Arial → Liberation Sans, Calibri → Carlito …)
  nearestFallback, // nothing compatible bundled: closest by class/weight/slant
  scriptFallback, // text outside the bundled Latin subsets: full Inter / Noto Naskh Arabic
  failed, // no font could write the text; the original object is untouched
}

class FontResolution {
  const FontResolution(this.match, this.notice, {required this.requested, required this.familyUsed, required this.psName});
  final FontMatch match;
  final FontNotice notice;

  /// Normalised family of the original and the display family of the face used ("Liberation Sans"); [psName] is the
  /// BaseFont written into the PDF for the new object.
  final String requested, familyUsed, psName;

  static const failed = FontResolution(FontMatch.failed, FontNotice.failed, requested: '', familyUsed: '', psName: '');

  @override
  String toString() => '$match/$notice $requested → $familyUsed ($psName)';
}

/// Metric-compatible / nearest bundled faces with their bytes, ready to send to the PDFium worker. The worker
/// recreates the registry from [manifest] (no asset bundle there) and loads [bytes] as needed.
class PdfFontPack {
  PdfFontPack(this.manifest, this.bytes);
  final String manifest;

  /// Asset path → TTF bytes (as shipped; the editor renames the PostScript name when loading).
  final Map<String, Uint8List> bytes;

  /// Parsed each call: the pack itself must stay plain data (a registry holds an AssetBundle, which cannot cross the
  /// isolate boundary); the editor caches the result per run.
  BundledFonts get registry => BundledFonts.fromJson(manifest);

  /// Shared pack: every [load]/[warm] merges into it and `pdfiumEdit` uses it when no pack is passed.
  static PdfFontPack? cached;
  static Future<PdfFontPack>? _loading;

  static const interRegular = 'assets/fonts/Inter-Regular.ttf', interBold = 'assets/fonts/Inter-Bold.ttf', notoNaskh = 'assets/fonts/NotoNaskhArabic-Regular.ttf';

  /// Loads the registry faces for [families] (normalised names, e.g. from [PdfFontDescriptor.family]; null = every
  /// face), always with the Liberation fallbacks and the full Inter / Noto Naskh script fallbacks, into [cached].
  static Future<PdfFontPack> load({Iterable<String>? families, AssetBundle? bundle}) async {
    // ponytail: one load at a time; concurrent warm() calls for different pages just wait for the first.
    while (_loading != null) {
      await _loading;
    }
    final run = _load(families, bundle);
    _loading = run;
    try {
      return await run;
    } finally {
      _loading = null;
    }
  }

  static Future<PdfFontPack> _load(Iterable<String>? families, AssetBundle? bundle) async {
    final reg = await BundledFonts.load(bundle: bundle);
    final pack = cached ??= PdfFontPack(await (bundle ?? rootBundle).loadString(bundledFontsManifest), {});
    final wanted = <BundledFont>{};
    if (families == null) {
      wanted.addAll(reg.fonts);
    } else {
      for (final fam in {...families, 'Liberation Sans', 'Liberation Serif', 'Liberation Mono'}) {
        final face = reg.resolve(family: fam) ?? reg.nearest(serif: null);
        wanted.addAll(reg.fonts.where((f) => f.family == face.family));
      }
    }
    for (final f in wanted) {
      if (!pack.bytes.containsKey(f.asset)) pack.bytes[f.asset] = await reg.bytes(f);
    }
    for (final asset in [interRegular, interBold, notoNaskh]) {
      if (!pack.bytes.containsKey(asset)) {
        final d = await (bundle ?? rootBundle).load(asset);
        pack.bytes[asset] = d.buffer.asUint8List(d.offsetInBytes, d.lengthInBytes);
      }
    }
    return pack;
  }

  /// The pack for an edit that may re-set text: what is [cached], else the core faces (Liberation Sans / Serif / Mono
  /// plus full Inter and Noto Naskh, ~1.5 MB once per process). Null when the assets cannot be read (host tests
  /// without a bundle): the editor then falls back to the standard-14 faces and the bytes it was given directly.
  static Future<PdfFontPack?> ready() async {
    if (cached != null) return cached;
    try {
      return await load(families: const []);
    } catch (_) {
      return null;
    }
  }

  /// Fire-and-forget preload for the families of the text objects just read, so the pack is ready by the time the
  /// user applies an edit. Failures are swallowed: the editor then falls back to the standard / Inter faces.
  static void warm(Iterable<PdfFontDescriptor> styles) {
    final fams = {for (final s in styles) s.family};
    load(families: fams).catchError((Object _) => cached ?? PdfFontPack('{"fonts":[]}', {}));
  }
}

/// PostScript name a fallback font is loaded under: "Nv" + the original name without hyphens, cut to the original
/// length by [psRename]. PDFium merges font resources by BaseFont, so a fallback whose name equals a font already
/// subset into the document (every PDF NOVA-made PDF embeds "Inter-Regular") would be written with that subset's
/// glyph ids and render as garbage. Deterministic so that re-editing a document reuses the face it already carries.
String novaPsName(String psName) {
  if (psName.startsWith('Nv')) return psName;
  final n = 'Nv${psName.replaceAll('-', '')}';
  return n.length > psName.length ? n.substring(0, psName.length) : n;
}

import 'dart:async';
import 'dart:io';
import 'dart:isolate';
import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui';

import 'package:flutter/foundation.dart' show ChangeNotifier, debugPrint;
import 'package:flutter/painting.dart' as painting show TextPainter, TextSpan, TextStyle;
import 'package:flutter/services.dart' show rootBundle;
import 'package:image/image.dart' as img;
import 'package:pdfium_dart/pdfium_dart.dart' as pd;
import 'package:pdfrx/pdfrx.dart' show PdfDocument;
import 'package:uuid/uuid.dart';

import '../../core/errors/pdf_nova_failure.dart';
import '../../core/fonts/bundled_fonts.dart';
import '../../core/fonts/font_library.dart';
import '../../core/pdf/arabic_shape.dart';
import '../../core/pdf/exact_text_edit.dart';
import '../../core/pdf/pdf_fonts.dart';
import '../../core/pdf/pdfium_edit.dart';
import '../../core/pdf/image_pdf.dart' show imageHeaderSize, maxDecodePixels;

/// All geometry is in *view points* of a page: the page as displayed (rotation applied), top-left origin.
/// Boxed items store their unrotated frame in [bounds] and turn about its centre by [rotation] degrees (clockwise).
sealed class EditItem {
  EditItem({String? id, required this.page}) : id = id ?? const Uuid().v4();
  final String id;
  final int page; // 0-based
  Rect get bounds;
  double get rotation => 0;
  EditItem moved(Offset d);

  /// Direct-manipulation capabilities (drives which handles the canvas shows).
  bool get canResize => false;
  bool get canRotate => false;
  bool get keepAspect => false;
  EditItem resized(Rect r) => this;
  EditItem rotatedTo(double degrees) => this;

  /// Same content, new id, offset so the copy is visible.
  EditItem cloned();
}

enum FontKind { sans, serif, mono }

enum TextAlignKind { left, center, right }

class TextItem extends EditItem {
  TextItem({
    super.id,
    required super.page,
    required this.box,
    required this.text,
    this.size = 14,
    this.color = 0xFF171B26,
    this.font = FontKind.sans,
    this.bold = false,
    this.italic = false,
    this.underline = false,
    this.strike = false,
    this.align = TextAlignKind.left,
    this.border = false,
    this.rotation = 0,
    this.family,
    this.weight,
  });
  final Rect box;
  final String text;
  final double size;
  final int color;
  final FontKind font;
  final bool bold, italic, underline, strike;

  /// Font-library family (FontLibrary; round 11): the preview and the exported PDF use its real face closest to
  /// [fontWeight] / [italic]. Null: the original three classes ([font]: Inter / Times / Courier).
  final String? family;

  /// CSS weight asked for with a library [family] (300 Light … 800 ExtraBold); null follows [bold].
  final int? weight;
  int get fontWeight => weight ?? (bold ? 700 : 400);
  final TextAlignKind align;
  final bool border; // stamps
  @override
  final double rotation;

  @override
  Rect get bounds => box;
  @override
  bool get canResize => true;
  @override
  bool get canRotate => true;
  @override
  TextItem moved(Offset d) => copy(box: box.shift(d));
  @override
  TextItem resized(Rect r) => copy(box: r);
  @override
  TextItem rotatedTo(double degrees) => copy(rotation: degrees);
  @override
  TextItem cloned() => TextItem(
    page: page,
    box: box.shift(_cloneShift),
    text: text,
    size: size,
    color: color,
    font: font,
    bold: bold,
    italic: italic,
    underline: underline,
    strike: strike,
    align: align,
    border: border,
    rotation: rotation,
    family: family,
    weight: weight,
  );

  TextItem copy({
    Rect? box,
    String? text,
    double? size,
    int? color,
    FontKind? font,
    bool? bold,
    bool? italic,
    bool? underline,
    bool? strike,
    TextAlignKind? align,
    double? rotation,
    String? family,
    int? weight,
  }) => TextItem(
    id: id,
    page: page,
    box: box ?? this.box,
    text: text ?? this.text,
    size: size ?? this.size,
    color: color ?? this.color,
    font: font ?? this.font,
    bold: bold ?? this.bold,
    italic: italic ?? this.italic,
    underline: underline ?? this.underline,
    strike: strike ?? this.strike,
    align: align ?? this.align,
    border: border,
    rotation: rotation ?? this.rotation,
    family: family ?? this.family,
    weight: weight ?? this.weight,
  );
}

/// The library face an Add Text item asks for (null: no library family, or the family is unknown).
FontFaceInfo? libraryFaceOf(TextItem t, {FontLibrary? library}) {
  final lib = library ?? FontLibrary.instance;
  return t.family == null || !lib.loaded ? null : lib.family(t.family!)?.face(weight: t.fontWeight, italic: t.italic);
}

/// What the canvas previews an Add Text item in: the Flutter family FontLibrary registered for its face (the bytes the
/// export embeds) with that face's own weight and slant; null until the face is registered (or without a family).
({String family, FontWeight weight, FontStyle style})? libraryPreviewStyle(TextItem t) {
  final face = libraryFaceOf(t);
  final fam = face == null ? null : FontLibrary.instance.registeredFamily(face);
  if (face == null || fam == null) return null;
  return (family: fam, weight: FontWeight.values[(face.weight ~/ 100 - 1).clamp(0, 8)], style: face.italic ? FontStyle.italic : FontStyle.normal);
}

/// Width of [line] set like [t] (view points): measured in its library face once registered (plus an italic's overhang:
/// the last slanted glyph reaches past its advance), else [approxTextWidth].
double textItemLineWidth(TextItem t, String line, double size) {
  final st = libraryPreviewStyle(t);
  if (st == null) return approxTextWidth(line, size, t.font);
  final tp = painting.TextPainter(
    text: painting.TextSpan(
      text: line,
      style: painting.TextStyle(fontFamily: st.family, fontSize: size, fontWeight: st.weight, fontStyle: st.style),
    ),
    textDirection: _rtlText.hasMatch(line) ? TextDirection.rtl : TextDirection.ltr,
  )..layout();
  final w = tp.width + (st.style == FontStyle.italic ? size * .2 : 0);
  tp.dispose();
  return w;
}

/// The bytes Add Text item [t] is exported in: its library face when it draws every character of the text (Arabic
/// shaped to presentation forms first, as the PDF stores it); null keeps the default faces (Inter / Noto Naskh).
Future<({String key, Uint8List bytes, double ascent, double descent})?> libraryFaceBytes(TextItem t, {FontLibrary? library}) async {
  if (t.family == null) return null;
  final lib = library ?? FontLibrary.instance;
  await lib.load();
  final face = libraryFaceOf(t, library: lib);
  if (face == null) return null;
  try {
    final bytes = await lib.loadFace(face);
    final text = _rtlText.hasMatch(t.text) ? shapeArabic(t.text) : t.text;
    if (!fontCoversText(bytes, text)) {
      debugPrint('Add Text: ${face.key} lacks glyphs of the text; default face used');
      return null;
    }
    final v = fontVerticalMetrics(bytes) ?? (ascent: .9, descent: .25);
    return (key: face.key, bytes: bytes, ascent: v.ascent, descent: v.descent);
  } on FontLoadException catch (e) {
    debugPrint('Add Text: $e; default face used');
    return null;
  }
}

/// PDF blend modes offered for pictures (Add Image → Blend mode).
enum ImageBlend {
  normal('Normal'),
  multiply('Multiply'),
  darken('Darken'),
  screen('Screen'),
  overlay('Overlay');

  const ImageBlend(this.pdfName);
  final String pdfName;
}

const fullCrop = Rect.fromLTRB(0, 0, 1, 1);

class ImageItem extends EditItem {
  ImageItem({
    super.id,
    required super.page,
    required this.box,
    required this.path,
    this.rotation = 0,
    this.isSignature = false,
    this.opacity = 1,
    this.radius = 0,
    this.circle = false,
    this.borderColor = 0,
    this.borderWidth = 2,
    this.blend = ImageBlend.normal,
    this.crop = fullCrop,
  });
  final Rect box;
  final String path; // PNG/JPEG in the private work dir
  final double opacity; // 0.1–1, written into the picture's alpha
  final double radius; // corner rounding in points (Add Image → Corner rounding)
  final bool circle; // clipped to the ellipse of its frame
  final int borderColor; // ARGB; 0 = no border
  final double borderWidth;
  final ImageBlend blend;
  final Rect crop; // part of the picture shown, as fractions of its width / height
  @override
  final double rotation;
  final bool isSignature;
  @override
  Rect get bounds => box;
  @override
  bool get canResize => true;
  @override
  bool get canRotate => true;
  @override
  bool get keepAspect => true; // corners keep the aspect; edge handles may still stretch
  ImageItem _with({
    Rect? box,
    double? rotation,
    String? id,
    double? opacity,
    String? path,
    double? radius,
    bool? circle,
    int? borderColor,
    double? borderWidth,
    ImageBlend? blend,
    Rect? crop,
    bool newId = false,
  }) => ImageItem(
    id: newId ? null : id ?? this.id,
    page: page,
    box: box ?? this.box,
    path: path ?? this.path,
    rotation: rotation ?? this.rotation,
    isSignature: isSignature,
    opacity: opacity ?? this.opacity,
    radius: radius ?? this.radius,
    circle: circle ?? this.circle,
    borderColor: borderColor ?? this.borderColor,
    borderWidth: borderWidth ?? this.borderWidth,
    blend: blend ?? this.blend,
    crop: crop ?? this.crop,
  );
  ImageItem withOpacity(double v) => _with(opacity: v);
  ImageItem styled({double? radius, bool? circle, int? borderColor, double? borderWidth, ImageBlend? blend}) =>
      _with(radius: radius, circle: circle, borderColor: borderColor, borderWidth: borderWidth, blend: blend);

  /// Cropped to [c] (fractions of the whole picture); the frame keeps its width and follows the new proportions.
  ImageItem cropped(Rect c, double imageAspect) {
    final aspect = imageAspect * c.width / c.height;
    return _with(crop: c, box: Rect.fromLTWH(box.left, box.top, box.width, box.width / aspect));
  }

  /// Another picture in the same place, as wide as this one and as tall as its own proportions need.
  ImageItem swapped(String newPath, double aspect) => _with(path: newPath, crop: fullCrop, box: Rect.fromLTWH(box.left, box.top, box.width, box.width / aspect));
  @override
  ImageItem moved(Offset d) => _with(box: box.shift(d));
  @override
  ImageItem resized(Rect r) => _with(box: r);
  @override
  ImageItem rotatedTo(double degrees) => _with(rotation: degrees);
  @override
  ImageItem cloned() => _with(box: box.shift(_cloneShift), newId: true);
  ImageItem rotated() => rotatedTo(normalizeDegrees(rotation + 90));
}

class InkItem extends EditItem {
  InkItem({super.id, required super.page, required this.strokes, this.color = 0xFF3525CD, this.width = 3, this.highlighter = false});
  final List<List<Offset>> strokes;
  final int color;
  final double width;
  final bool highlighter;
  @override
  Rect get bounds {
    var r = Rect.fromPoints(strokes.first.first, strokes.first.first);
    for (final s in strokes) {
      for (final p in s) {
        r = r.expandToInclude(Rect.fromPoints(p, p));
      }
    }
    return r.inflate(width);
  }

  @override
  bool get canResize => true;
  InkItem _with({List<List<Offset>>? strokes, int? color, double? width, String? id}) =>
      InkItem(id: id ?? this.id, page: page, strokes: strokes ?? this.strokes, color: color ?? this.color, width: width ?? this.width, highlighter: highlighter);
  @override
  InkItem moved(Offset d) => _with(
    strokes: [
      for (final s in strokes) [for (final p in s) p + d],
    ],
  );
  @override
  InkItem resized(Rect r) {
    final b = bounds.deflate(width), nb = r.deflate(width);
    if (b.width <= 0 || b.height <= 0 || nb.width <= 0 || nb.height <= 0) return this;
    Offset map(Offset p) => Offset(nb.left + (p.dx - b.left) / b.width * nb.width, nb.top + (p.dy - b.top) / b.height * nb.height);
    return _with(
      strokes: [
        for (final s in strokes) [for (final p in s) map(p)],
      ],
    );
  }

  InkItem styled({int? color, double? width}) => _with(color: color, width: width);
  @override
  InkItem cloned() => InkItem(
    page: page,
    strokes: [
      for (final s in strokes) [for (final p in s) p + _cloneShift],
    ],
    color: color,
    width: width,
    highlighter: highlighter,
  );
}

enum ShapeKind { rect, roundRect, ellipse, triangle, line, arrow, check, cross }

class ShapeItem extends EditItem {
  ShapeItem({super.id, required super.page, required this.kind, required this.a, required this.b, this.color = 0xFFDC2626, this.fill = 0, this.width = 2.5, this.opacity = 1, this.rotation = 0});
  final ShapeKind kind;
  final Offset a, b; // drag start/end: segment ends for line/arrow, frame corners otherwise
  final int color; // stroke
  final int fill; // 0 = no fill (only closed shapes are filled)
  final double width;
  final double opacity;
  @override
  final double rotation;

  bool get isSegment => kind == ShapeKind.line || kind == ShapeKind.arrow;
  bool get isClosed => const {ShapeKind.rect, ShapeKind.roundRect, ShapeKind.ellipse, ShapeKind.triangle}.contains(kind);

  @override
  Rect get bounds => Rect.fromPoints(a, b);
  @override
  bool get canResize => !isSegment;
  @override
  bool get canRotate => !isSegment;
  @override
  ShapeItem moved(Offset d) => copy(a: a + d, b: b + d);
  @override
  ShapeItem resized(Rect r) => copy(a: r.topLeft, b: r.bottomRight);
  @override
  ShapeItem rotatedTo(double degrees) => copy(rotation: degrees);
  @override
  ShapeItem cloned() => ShapeItem(page: page, kind: kind, a: a + _cloneShift, b: b + _cloneShift, color: color, fill: fill, width: width, opacity: opacity, rotation: rotation);

  ShapeItem copy({Offset? a, Offset? b, int? color, int? fill, double? width, double? opacity, double? rotation}) => ShapeItem(
    id: id,
    page: page,
    kind: kind,
    a: a ?? this.a,
    b: b ?? this.b,
    color: color ?? this.color,
    fill: fill ?? this.fill,
    width: width ?? this.width,
    opacity: opacity ?? this.opacity,
    rotation: rotation ?? this.rotation,
  );

  int get strokeArgb => withOpacity(color, opacity);
  int? get fillArgb => fill == 0 || !isClosed ? null : withOpacity(fill, opacity);
}

enum MarkupKind { highlight, underline, strikeout }

/// Text markup; [pageRects] are PDF page-space rects (y up) of the selected text lines.
class MarkupItem extends EditItem {
  MarkupItem({super.id, required super.page, required this.kind, required this.viewRects, required this.pageRects, this.color = 0xFFFDE047});
  final MarkupKind kind;
  final List<Rect> viewRects;
  final List<Rect> pageRects;
  final int color;
  @override
  Rect get bounds => viewRects.reduce((a, b) => a.expandToInclude(b));
  @override
  EditItem moved(Offset d) => this; // anchored to text
  @override
  MarkupItem cloned() => this; // anchored to text: duplicating would stack an identical mark
}

class NoteItem extends EditItem {
  NoteItem({super.id, required super.page, required this.at, required this.text, this.color = 0xFFF59E0B});
  final Offset at;
  final String text;
  final int color;
  @override
  Rect get bounds => Rect.fromCenter(center: at, width: 22, height: 22);
  @override
  NoteItem moved(Offset d) => NoteItem(id: id, page: page, at: at + d, text: text, color: color);
  @override
  NoteItem cloned() => NoteItem(page: page, at: at + _cloneShift, text: text, color: color);
}

/// Opaque cover (visual only — NOT redaction; the text underneath still exists).
/// Opaque cover. [grain] adds scan-like luminance noise and [feather] (points) a soft edge fading out *beyond* the
/// box, so the box itself always stays fully covered; either one writes the mask as an image instead of a vector
/// rectangle. [strip] marks masks snapped to text lines (Whiteout → Text strip).
/// Round 24: a picture already in the PDF (an image object, [index] on its page as PDFium lists it): moved / resized to
/// [box], [deleted], or its pixels replaced by the picture at [replacement] (same place and size). Saved by the splice:
/// the picture's own Do is taken out of the page's content and the picture drawn again from the SAME image data —
/// nothing is decoded or encoded again unless it is replaced; nothing else on the page is written again.
class ImageObjectEdit extends EditItem {
  ImageObjectEdit({super.id, required super.page, required this.index, required this.original, Rect? box, this.deleted = false, this.replacement}) : box = box ?? original;
  final int index;
  final Rect original, box;
  final bool deleted;
  final String? replacement;
  bool get changed => deleted || replacement != null || box != original;

  /// What its preview shows (the place is the canvas's business).
  String get previewKey => 'picture|$index|${replacement ?? ''}';

  @override
  Rect get bounds => box;
  @override
  bool get canResize => true;
  @override
  bool get keepAspect => true;
  ImageObjectEdit copy({Rect? box, bool? deleted, String? replacement}) =>
      ImageObjectEdit(id: id, page: page, index: index, original: original, box: box ?? this.box, deleted: deleted ?? this.deleted, replacement: replacement ?? this.replacement);
  @override
  ImageObjectEdit moved(Offset d) => copy(box: box.shift(d));
  @override
  ImageObjectEdit resized(Rect r) => copy(box: r);

  /// A picture of the document is not duplicated: the same edit.
  @override
  ImageObjectEdit cloned() => this;
}

/// Whether [i] changes the document: an added item always does; an edit of existing content once it changes it.
bool editChanges(EditItem i) => switch (i) {
  TextObjectEdit() => i.changed,
  ImageObjectEdit() => i.changed,
  _ => true,
};

class WhiteoutItem extends EditItem {
  WhiteoutItem({super.id, required super.page, required this.box, this.color = 0xFFFFFFFF, this.grain = false, this.feather = 0, this.strip = false});
  final Rect box;
  final int color;
  final bool grain;
  final double feather;
  final bool strip;
  @override
  Rect get bounds => box;
  @override
  bool get canResize => true;
  bool get textured => grain || feather > 0;
  WhiteoutItem copy({Rect? box, int? color, bool? grain, double? feather, bool keepId = true}) =>
      WhiteoutItem(id: keepId ? id : null, page: page, box: box ?? this.box, color: color ?? this.color, grain: grain ?? this.grain, feather: feather ?? this.feather, strip: strip);
  @override
  WhiteoutItem moved(Offset d) => copy(box: box.shift(d));
  @override
  WhiteoutItem resized(Rect r) => copy(box: r);
  @override
  WhiteoutItem cloned() => copy(box: box.shift(_cloneShift), keepId: false);
  WhiteoutItem recolored(int c) => copy(color: c);
}

/// Pixels of a textured / feathered whiteout: its box grown by the feather, 2 px per point (≤ 1600 px a side).
/// Fully opaque inside the box; alpha ramps to 0 across the feather band; grain is ±6 luminance noise.
({Uint8List bgra, int w, int h}) whiteoutBitmap(WhiteoutItem m) {
  final outer = m.box.inflate(m.feather);
  final s = math.min(2.0, 1600 / math.max(1, math.max(outer.width, outer.height)));
  final w = math.max(1, (outer.width * s).round()), h = math.max(1, (outer.height * s).round());
  final f = m.feather * s;
  final rnd = math.Random(m.id.hashCode);
  final r0 = (m.color >> 16) & 0xFF, g0 = (m.color >> 8) & 0xFF, b0 = m.color & 0xFF;
  final out = Uint8List(w * h * 4);
  for (var y = 0; y < h; y++) {
    for (var x = 0; x < w; x++) {
      final n = m.grain ? rnd.nextInt(13) - 6 : 0;
      final edge = math.min(math.min(x + .5, w - x - .5), math.min(y + .5, h - y - .5)); // px from the outer edge
      final o = (y * w + x) * 4;
      out[o] = (b0 + n).clamp(0, 255);
      out[o + 1] = (g0 + n).clamp(0, 255);
      out[o + 2] = (r0 + n).clamp(0, 255);
      out[o + 3] = f <= 0 ? 255 : (255 * (edge / f).clamp(0.0, 1.0)).round();
    }
  }
  return (bgra: out, w: w, h: h);
}

/// Style of a text object already in the PDF (read through PDFium), reused when its text is replaced.
class SourceTextStyle {
  const SourceTextStyle({
    this.size = 12,
    this.color = 0xFF000000,
    this.font = FontKind.sans,
    this.bold = false,
    this.italic = false,
    this.fontName = '',
    this.source,
    this.baseline,
    this.align = LineAlign.left,
    this.linePitch,
  });
  final double size; // effective size in points (font size × matrix scale)
  final int color;
  final FontKind font;
  final bool bold, italic;
  final String fontName; // e.g. "TimesNewRomanPS-BoldMT" (subset prefix removed)

  /// View point where the first glyph sits on its baseline, when the text runs left to right across the displayed page
  /// (null otherwise: such text is never joined into a line, see [groupTextLines]).
  final Offset? baseline;

  /// Everything PDFium reported about the object (SPEC §24): normalised family, weight, slant, embedding, letter / word
  /// spacing, matrix, baseline … for the inspector; null for styles made by hand.
  final PdfFontDescriptor? source;

  /// The line's alignment in its paragraph and the paragraph's baseline distance (view points; null for a lone line),
  /// found by [withParagraphStyle]: a replacement keeps them (round 8 #38).
  final LineAlign align;
  final double? linePitch;

  SourceTextStyle withParagraph(LineAlign align, double? linePitch) =>
      SourceTextStyle(size: size, color: color, font: font, bold: bold, italic: italic, fontName: fontName, source: source, baseline: baseline, align: align, linePitch: linePitch);

  /// Normalised family ("Arial", "Times New Roman", "Calibri" …), the raw name when nothing better is known.
  String get family => source?.family ?? fontName;
  int get weight => source?.weight ?? (bold ? 700 : 400);
  bool get embedded => source?.embedded ?? false;

  /// Letter / word spacing as drawn (points), 0 when none or not inferable.
  double get charSpacing => source?.charSpacing ?? 0;
  double get wordSpacing => source?.wordSpacing ?? 0;
}

/// Edit of a text object that already exists in the PDF (Edit Text tab): move, replace text, or delete.
/// Kept in the same history as new items so undo/redo covers it.
class TextObjectEdit extends EditItem {
  TextObjectEdit({
    super.id,
    required super.page,
    required this.index,
    required this.original,
    required this.originalText,
    required this.style,
    this.delta = Offset.zero,
    this.text,
    this.deleted = false,
    this.fit = TextFit.expand,
    this.previewFamily,
    this.overrides = const TextOverrides(),
    this.ocr,
    this.members = const [],
  });
  final int index; // PDFium object index on the page; negative for a recognised (OCR) line: -(order + 1)

  /// The other objects of a line drawn one object per word or glyph ([groupTextLines]); [index] is its leftmost one.
  /// Saving moves, rewrites (at [index]'s place, in its style) and removes them all together.
  final List<int> members;
  final Rect original; // view rect before editing
  final String originalText;
  final SourceTextStyle style;
  final Offset delta;
  final String? text; // null = unchanged
  final bool deleted;

  /// How a replacement wider than the original box is written (the inspector's Fit size · Expand · Wrap). Expand by
  /// default: the exact original size, a longer line runs on (owner, round 11 item 5 — Fit shrank it to 85 %).
  final TextFit fit;

  /// Flutter family of the face the replacement resolves to (see [previewFamilyFor]); null = the generic class.
  final String? previewFamily;

  /// Inspector style overrides (size / colour / bold / italic); empty = the original style kept exactly.
  final TextOverrides overrides;

  /// Set when the "object" is a line recognised by OCR on a scanned page: there is no PDF object; saving takes the
  /// line's letters out of the scan, grows the paper back, and puts the scanned letters at their new place (a move) or
  /// the new words in the scan's style (an edit), with an invisible text layer for search ([PdfiumPage.applyRecognized]).
  final RecognizedLine? ocr;

  /// Saving rewrites this text (moved, retyped, restyled or deleted); an inspector closed unchanged is no change.
  bool get changed => text != null || delta != Offset.zero || deleted || !overrides.isEmpty;

  /// Everything that changes what Save draws for this edit ([TextEditPreview.key]).
  String get previewKey => '$page/$index|$text|$delta|$fit|${overrides.size},${overrides.argb},${overrides.bold},${overrides.italic},${overrides.serif}|$deleted';

  /// What the editor keeps a [TextEditPreview] under: a recognised line's preview belongs to the line (every touch of
  /// it makes a fresh edit object until a change lands in the history), an existing object's to the edit.
  String get previewId => ocr == null ? id : 'ocr:$page/$index';

  @override
  Rect get bounds => original.shift(delta);
  @override
  TextObjectEdit moved(Offset d) => copy(delta: delta + d);
  @override
  TextObjectEdit cloned() => this; // an existing PDF object can't be duplicated by index

  TextObjectEdit copy({Offset? delta, String? Function()? text, bool? deleted, TextFit? fit, String? Function()? previewFamily, TextOverrides? overrides}) => TextObjectEdit(
    id: id,
    page: page,
    index: index,
    original: original,
    originalText: originalText,
    style: style,
    delta: delta ?? this.delta,
    text: text == null ? this.text : text(),
    deleted: deleted ?? this.deleted,
    fit: fit ?? this.fit,
    previewFamily: previewFamily == null ? this.previewFamily : previewFamily(),
    overrides: overrides ?? this.overrides,
    ocr: ocr,
    members: members,
  );
}

/// Flutter family to preview a replacement set in [r]'s face: the bundled face of that family (Helvetica → "Nova
/// LiberationSans", registered on first use), the app's Inter, or null (generic class) when nothing is bundled.
Future<String?> previewFamilyFor(FontResolution r) async {
  if (r.familyUsed.isEmpty) return null;
  if (r.familyUsed == 'Inter') return 'Inter';
  try {
    final reg = await BundledFonts.load();
    final face = reg.resolve(family: r.familyUsed);
    return face == null ? null : await reg.ensureFlutterFamily(face);
  } catch (_) {
    return null; // assets unavailable: the generic class still previews size, weight and colour
  }
}

const _cloneShift = Offset(12, 12);

int withOpacity(int argb, double opacity) => (argb & 0x00FFFFFF) | (((argb >>> 24) * opacity.clamp(0, 1)).round() << 24);

double normalizeDegrees(double d) => ((d % 360) + 360) % 360;

/// Undo/redo over immutable item lists. A drag, resize, rotate or slider scrub is one step:
/// [beginGesture] snapshots once, [live] updates without recording, [endGesture] commits if anything changed.
/// Notifies on every live gesture step (a drag moving / resizing / turning an object), so only what shows the
/// live geometry rebuilds; everything else changes through the host's setState at the gesture's end (round 8 #68).
class EditHistory with ChangeNotifier {
  final _undo = <List<EditItem>>[];
  final _redo = <List<EditItem>>[];
  List<EditItem> items = const [];
  List<EditItem>? _gestureBase;

  bool get canUndo => _undo.isNotEmpty;
  bool get canRedo => _redo.isNotEmpty;

  void set(List<EditItem> next) {
    _commit(items);
    items = next;
  }

  void _commit(List<EditItem> snapshot) {
    _undo.add(snapshot);
    if (_undo.length > 100) _undo.removeAt(0);
    _redo.clear();
  }

  void beginGesture() => _gestureBase ??= items;
  void live(List<EditItem> next) {
    _gestureBase == null ? set(next) : items = next;
    notifyListeners();
  }

  void liveReplace(EditItem i) => live(_replaced(i));
  void endGesture() {
    final base = _gestureBase;
    _gestureBase = null;
    // A tap on a line of the page records nothing (round 18, phone: undo lit up after a tap): an existing-text edit the
    // gesture made that changes nothing is dropped.
    items = [
      for (final x in items)
        if (x is! TextObjectEdit || x.changed || (base?.any((b) => b.id == x.id) ?? false)) x,
    ];
    if (base != null && !(base.length == items.length && [for (var i = 0; i < base.length; i++) identical(base[i], items[i])].every((s) => s))) _commit(base);
  }

  void undo() {
    if (!canUndo) return;
    _redo.add(items);
    items = _undo.removeLast();
  }

  void redo() {
    if (!canRedo) return;
    _undo.add(items);
    items = _redo.removeLast();
  }

  List<EditItem> _replaced(EditItem i) => items.any((x) => x.id == i.id) ? [for (final x in items) x.id == i.id ? i : x] : [...items, i];

  void add(EditItem i) => set([...items, i]);
  void replace(EditItem i) => set(_replaced(i));
  void remove(String id) => set(items.where((x) => x.id != id).toList());

  /// Removes every item of a multi-selection in one undo step.
  void removeAll(Set<String> ids) => set(items.where((x) => !ids.contains(x.id)).toList());

  /// Adds a copy right above the original; returns it.
  EditItem duplicate(String id) {
    final i = items.indexWhere((x) => x.id == id);
    final copy = items[i].cloned();
    set([...items]..insert(i + 1, copy));
    return copy;
  }

  /// Moves an item one step up (+1) or down (-1) in the z-order of its page.
  void reorder(String id, int dir) {
    final i = items.indexWhere((x) => x.id == id);
    if (i < 0) return;
    var j = i + dir;
    while (j >= 0 && j < items.length && (items[j].page != items[i].page || items[j] is TextObjectEdit)) {
      j += dir;
    }
    if (j < 0 || j >= items.length) return;
    final next = [...items];
    final t = next[i];
    next[i] = next[j];
    next[j] = t;
    set(next);
  }
}

// ---------------------------------------------------------------------------------------------------------------
// Geometry shared by the canvas (preview) and the exporter, so what you see is what gets written.

Offset rotateAround(Offset p, Offset c, double degrees) {
  if (degrees == 0) return p;
  final r = degrees * math.pi / 180, cs = math.cos(r), sn = math.sin(r);
  final d = p - c;
  return c + Offset(d.dx * cs - d.dy * sn, d.dx * sn + d.dy * cs);
}

/// Is [p] on [item] (rotation and thin lines accounted for)?
bool itemContains(EditItem item, Offset p, {double tolerance = 8}) {
  if (item is ShapeItem && item.isSegment) return distanceToSegment(p, item.a, item.b) <= tolerance + item.width / 2;
  final local = rotateAround(p, item.bounds.center, -item.rotation);
  return item.bounds.inflate(tolerance).contains(local);
}

double distanceToSegment(Offset p, Offset a, Offset b) {
  final ab = b - a;
  final len2 = ab.dx * ab.dx + ab.dy * ab.dy;
  if (len2 == 0) return (p - a).distance;
  final t = (((p - a).dx * ab.dx + (p - a).dy * ab.dy) / len2).clamp(0.0, 1.0);
  return (p - (a + ab * t)).distance;
}

/// Resize handles, as unit positions on the frame: (-1,-1) top-left … (1,1) bottom-right, (0,-1) top edge, …
enum Handle {
  topLeft(-1, -1),
  top(0, -1),
  topRight(1, -1),
  right(1, 0),
  bottomRight(1, 1),
  bottom(0, 1),
  bottomLeft(-1, 1),
  left(-1, 0);

  const Handle(this.x, this.y);
  final int x, y;
  bool get isCorner => x != 0 && y != 0;
}

/// Handle position in view space for a frame rotated by [degrees].
Offset handlePoint(Rect box, double degrees, Handle h) => rotateAround(box.center + Offset(h.x * box.width / 2, h.y * box.height / 2), box.center, degrees);

/// New frame after dragging [h] to [p]. The opposite handle stays put on screen, even when rotated.
/// Corner drags keep the aspect ratio when [keepAspect]; edges always stretch one dimension.
Rect resizeFrame(Rect box, double degrees, Handle h, Offset p, {bool keepAspect = false, double min = 8}) {
  final c = box.center;
  final q = rotateAround(p, c, -degrees); // into the item's frame
  var l = box.left, t = box.top, r = box.right, b = box.bottom;
  if (h.x < 0) l = math.min(q.dx, r - min);
  if (h.x > 0) r = math.max(q.dx, l + min);
  if (h.y < 0) t = math.min(q.dy, b - min);
  if (h.y > 0) b = math.max(q.dy, t + min);
  if (keepAspect && h.isCorner && box.height > 0) {
    final ratio = box.width / box.height;
    final w = r - l, hgt = w / ratio;
    if (h.y < 0) {
      t = b - hgt;
    } else {
      b = t + hgt;
    }
  }
  final local = Rect.fromLTRB(l, t, r, b);
  final centre = c + (rotateAround(local.center, c, degrees) - c);
  return Rect.fromCenter(center: centre, width: local.width, height: local.height);
}

/// Angle (degrees, clockwise from "up") of [p] around [c], snapped to 45° steps within 4°.
double rotationFor(Offset c, Offset p) {
  final d = p - c;
  final deg = normalizeDegrees(math.atan2(d.dy, d.dx) * 180 / math.pi + 90);
  final snap = (deg / 45).round() * 45.0;
  return (deg - snap).abs() <= 4 ? normalizeDegrees(snap) : deg;
}

/// Outline of a shape in view space, rotation applied. Cubic ops carry (c1, c2, end).
List<PathOp> shapeOutline(ShapeItem s) {
  final r = s.bounds;
  final ops = <PathOp>[];
  void m(Offset p) => ops.add((PathVerb.move, [p]));
  void l(Offset p) => ops.add((PathVerb.line, [p]));
  void c(Offset c1, Offset c2, Offset p) => ops.add((PathVerb.cubic, [c1, c2, p]));
  void close() => ops.add((PathVerb.close, const []));
  const k = 0.5522847498; // circle → cubic
  switch (s.kind) {
    case ShapeKind.rect:
      m(r.topLeft);
      l(r.topRight);
      l(r.bottomRight);
      l(r.bottomLeft);
      close();
    case ShapeKind.roundRect:
      final rad = math.min(r.width, r.height) * .18, o = rad * (1 - k);
      m(Offset(r.left + rad, r.top));
      l(Offset(r.right - rad, r.top));
      c(Offset(r.right - o, r.top), Offset(r.right, r.top + o), Offset(r.right, r.top + rad));
      l(Offset(r.right, r.bottom - rad));
      c(Offset(r.right, r.bottom - o), Offset(r.right - o, r.bottom), Offset(r.right - rad, r.bottom));
      l(Offset(r.left + rad, r.bottom));
      c(Offset(r.left + o, r.bottom), Offset(r.left, r.bottom - o), Offset(r.left, r.bottom - rad));
      l(Offset(r.left, r.top + rad));
      c(Offset(r.left, r.top + o), Offset(r.left + o, r.top), Offset(r.left + rad, r.top));
      close();
    case ShapeKind.ellipse:
      final cx = r.center.dx, cy = r.center.dy, rx = r.width / 2, ry = r.height / 2;
      m(Offset(cx, r.top));
      c(Offset(cx + rx * k, r.top), Offset(r.right, cy - ry * k), Offset(r.right, cy));
      c(Offset(r.right, cy + ry * k), Offset(cx + rx * k, r.bottom), Offset(cx, r.bottom));
      c(Offset(cx - rx * k, r.bottom), Offset(r.left, cy + ry * k), Offset(r.left, cy));
      c(Offset(r.left, cy - ry * k), Offset(cx - rx * k, r.top), Offset(cx, r.top));
      close();
    case ShapeKind.triangle:
      m(Offset(r.center.dx, r.top));
      l(r.bottomRight);
      l(r.bottomLeft);
      close();
    case ShapeKind.check:
      m(Offset(r.left + r.width * .08, r.top + r.height * .55));
      l(Offset(r.left + r.width * .38, r.bottom - r.height * .08));
      l(Offset(r.right - r.width * .06, r.top + r.height * .1));
    case ShapeKind.cross:
      m(r.topLeft);
      l(r.bottomRight);
      m(r.topRight);
      l(r.bottomLeft);
    case ShapeKind.line:
      m(s.a);
      l(s.b);
    case ShapeKind.arrow:
      m(s.a);
      l(s.b);
      final head = arrowHead(s.a, s.b, 14 + s.width * 2);
      m(head[0]);
      l(head[1]);
      l(head[2]);
  }
  if (s.rotation == 0 || s.isSegment) return ops;
  return [
    for (final (v, pts) in ops) (v, [for (final p in pts) rotateAround(p, r.center, s.rotation)]),
  ];
}

/// Two short segments forming an arrow head at [b] (view points).
List<Offset> arrowHead(Offset a, Offset b, double len) {
  final d = b - a;
  final l = d.distance == 0 ? 1.0 : d.distance;
  final u = Offset(d.dx / l, d.dy / l);
  final n = Offset(-u.dy, u.dx);
  return [b - u * len + n * (len * .55), b, b - u * len - n * (len * .55)];
}

/// Rotated rectangle as a closed outline (underline/strike bars on rotated text).
List<PathOp> rectOutline(Rect r, Offset pivot, double degrees) => [
  (PathVerb.move, [rotateAround(r.topLeft, pivot, degrees)]),
  (PathVerb.line, [rotateAround(r.topRight, pivot, degrees)]),
  (PathVerb.line, [rotateAround(r.bottomRight, pivot, degrees)]),
  (PathVerb.line, [rotateAround(r.bottomLeft, pivot, degrees)]),
  (PathVerb.close, const []),
];

// ---------------------------------------------------------------------------------------------------------------
// Export

/// [path] decoded straight at the size it is needed (the codec downsamples while decoding, so a 50 MP photo never
/// exists at full size in memory), EXIF turn applied, cropped by [crop] (fractions), longest side ≤ [maxEdge], as BGRA.
/// The size [bytes] state, refused over [maxDecodePixels] before any pixel is allocated. The bytes' own header first:
/// the image package's header read (startDecode) already allocates for the size it finds, and it ran first here
/// (audit 2026-11-21); it is asked only for formats [imageHeaderSize] doesn't read.
(int, int)? _statedSize(Uint8List bytes) {
  const tooLarge = PdfNovaFailure(FailureKind.fileTooLarge, detail: 'image dimensions');
  final header = imageHeaderSize(bytes);
  if (header != null && header.$1 * header.$2 > maxDecodePixels) throw tooLarge;
  if (header != null) return header;
  final info = img.findDecoderForData(bytes)?.startDecode(bytes);
  if (info != null && info.width * info.height > maxDecodePixels) throw tooLarge;
  return info == null ? null : (info.width, info.height);
}

/// Width / height of the picture at [path] as it is drawn (EXIF turn applied), decoded at 256 px only: adding or
/// swapping a 200 MP photo decoded ~800 MB just to read its shape, and a header claiming 30000 x 30000 was not refused
/// (audit 2026-11-21). Same dimension check as [decodeBgra].
Future<({int w, int h})> pictureSize(String path) async {
  final bytes = await File(path).readAsBytes();
  final stated = _statedSize(bytes);
  final wide = stated == null || stated.$1 >= stated.$2;
  final codec = await instantiateImageCodec(bytes, targetWidth: wide ? 256 : null, targetHeight: wide ? null : 256);
  final image = (await codec.getNextFrame()).image;
  codec.dispose();
  final w = image.width, h = image.height;
  image.dispose();
  if (stated == null) return (w: w, h: h);
  // The codec turned the picture by its EXIF orientation: the stated size is turned the same way.
  final turned = w != h && stated.$1 != stated.$2 && (w > h) != (stated.$1 > stated.$2);
  return turned ? (w: stated.$2, h: stated.$1) : (w: stated.$1, h: stated.$2);
}

Future<({Uint8List bgra, int w, int h})> decodeBgra(String path, int maxEdge, {Rect crop = fullCrop}) async {
  final bytes = await File(path).readAsBytes();
  // A crop is taken from the decoded picture, so decode large enough that the cropped part still has [maxEdge] pixels.
  final frac = crop == fullCrop ? 1.0 : math.max(.05, math.max(crop.width, crop.height));
  final edge = math.min(8192, (maxEdge / frac).ceil());
  final stated = _statedSize(bytes);
  final big = stated == null || stated.$1 >= stated.$2;
  final over = stated == null || (big ? stated.$1 : stated.$2) > edge;
  final codec = await instantiateImageCodec(bytes, targetWidth: over && big ? edge : null, targetHeight: over && !big ? edge : null);
  final image = (await codec.getNextFrame()).image;
  codec.dispose();
  final data = (await image.toByteData())!; // straight RGBA
  final w = image.width, h = image.height;
  image.dispose();
  final rgba = data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes);
  return Isolate.run(() {
    var cx = 0, cy = 0, cw = w, ch = h;
    if (crop != fullCrop) {
      cx = (crop.left * w).round().clamp(0, w - 1);
      cy = (crop.top * h).round().clamp(0, h - 1);
      cw = math.max(1, math.min(w - cx, (crop.width * w).round()));
      ch = math.max(1, math.min(h - cy, (crop.height * h).round()));
    }
    var out = Uint8List(cw * ch * 4);
    for (var y = 0; y < ch; y++) {
      for (var x = 0; x < cw; x++) {
        final si = ((cy + y) * w + cx + x) * 4, o = (y * cw + x) * 4;
        out[o] = rgba[si + 2];
        out[o + 1] = rgba[si + 1];
        out[o + 2] = rgba[si];
        out[o + 3] = rgba[si + 3];
      }
    }
    var ow = cw, oh = ch;
    if (cw > maxEdge || ch > maxEdge) {
      final im = img.Image.fromBytes(width: cw, height: ch, bytes: out.buffer, numChannels: 4, order: img.ChannelOrder.bgra);
      final r = cw >= ch ? img.copyResize(im, width: maxEdge) : img.copyResize(im, height: maxEdge);
      out = Uint8List.fromList(r.getBytes(order: img.ChannelOrder.bgra));
      ow = r.width;
      oh = r.height;
    }
    return (bgra: out, w: ow, h: oh);
  });
}

/// Writes every item (new content and edits of existing text objects) into a copy of the PDF in one PDFium session.
/// Rounded corners ([radiusPx]) or, with a null radius, the inscribed ellipse: pixels outside get alpha 0, the edge
/// is anti-aliased over one pixel.
void maskPictureCorners(Uint8List bgra, int w, int h, double? radiusPx) {
  final rx = radiusPx == null ? w / 2 : math.min(radiusPx, w / 2), ry = radiusPx == null ? h / 2 : math.min(radiusPx, h / 2);
  if (rx <= 0 || ry <= 0) return;
  for (var y = 0; y < h; y++) {
    for (var x = 0; x < w; x++) {
      final px = x + .5, py = y + .5;
      // Distance into the corner zone: the whole picture for an ellipse, the four corner squares otherwise.
      final cx = px < rx ? rx : (px > w - rx ? w - rx : px), cy = py < ry ? ry : (py > h - ry ? h - ry : py);
      if (cx == px && cy == py) continue;
      final dx = (px - cx) / rx, dy = (py - cy) / ry;
      final d = (math.sqrt(dx * dx + dy * dy) - 1) * math.min(rx, ry); // px beyond the curve
      if (d <= -.5) continue;
      final o = (y * w + x) * 4 + 3;
      bgra[o] = d >= .5 ? 0 : (bgra[o] * (.5 - d)).round();
    }
  }
}

/// Border path of a picture's frame (rounded / elliptical like its clip), turned with the picture.
List<PathOp> imageFrameOps(ImageItem i) {
  final r = i.box;
  const k = 0.5522847498;
  final ops = <PathOp>[];
  void m(Offset p) => ops.add((PathVerb.move, [p]));
  void l(Offset p) => ops.add((PathVerb.line, [p]));
  void c(Offset c1, Offset c2, Offset p) => ops.add((PathVerb.cubic, [c1, c2, p]));
  final rx = i.circle ? r.width / 2 : math.min(i.radius, r.width / 2), ry = i.circle ? r.height / 2 : math.min(i.radius, r.height / 2);
  final ox = rx * (1 - k), oy = ry * (1 - k);
  m(Offset(r.left + rx, r.top));
  l(Offset(r.right - rx, r.top));
  if (rx > 0) c(Offset(r.right - ox, r.top), Offset(r.right, r.top + oy), Offset(r.right, r.top + ry));
  l(Offset(r.right, r.bottom - ry));
  if (rx > 0) c(Offset(r.right, r.bottom - oy), Offset(r.right - ox, r.bottom), Offset(r.right - rx, r.bottom));
  l(Offset(r.left + rx, r.bottom));
  if (rx > 0) c(Offset(r.left + ox, r.bottom), Offset(r.left, r.bottom - oy), Offset(r.left, r.bottom - ry));
  l(Offset(r.left, r.top + ry));
  if (rx > 0) c(Offset(r.left, r.top + oy), Offset(r.left + ox, r.top), Offset(r.left + rx, r.top));
  ops.add((PathVerb.close, const []));
  if (i.rotation == 0) return ops;
  return [
    for (final (v, pts) in ops) (v, [for (final pt in pts) rotateAround(pt, r.center, i.rotation)]),
  ];
}

/// Auto-straighten: a hand-drawn stroke that is nearly a line, box or ellipse, as that shape (null otherwise).
({ShapeKind kind, Offset a, Offset b})? straightenStroke(List<Offset> s) {
  if (s.length < 3) return null;
  final r = s.skip(1).fold(Rect.fromPoints(s.first, s.first), (Rect r, p) => r.expandToInclude(Rect.fromPoints(p, p)));
  final diag = math.sqrt(r.width * r.width + r.height * r.height);
  if (diag < 12) return null;
  if ((s.first - s.last).distance > diag * .2) {
    // Open stroke: a line when no point strays more than 8 % of its length from the chord.
    final a = s.first, b = s.last, ab = b - a, len = ab.distance;
    if (len < diag * .8) return null;
    double dev(Offset p) => ((p.dx - a.dx) * ab.dy - (p.dy - a.dy) * ab.dx).abs() / len;
    return s.map(dev).reduce(math.max) < len * .08 ? (kind: ShapeKind.line, a: a, b: b) : null;
  }
  final m = math.min(r.width, r.height);
  if (m < 8) return null;
  double rectErr(Offset p) => math.min(math.min((p.dx - r.left).abs(), (p.dx - r.right).abs()), math.min((p.dy - r.top).abs(), (p.dy - r.bottom).abs()));
  double ellErr(Offset p) {
    final c = r.center, rx = r.width / 2, ry = r.height / 2;
    final dx = (p.dx - c.dx) / rx, dy = (p.dy - c.dy) / ry;
    return (math.sqrt(dx * dx + dy * dy) - 1).abs() * math.min(rx, ry);
  }

  double mean(double Function(Offset) f) => s.map(f).reduce((x, y) => x + y) / s.length;
  final er = mean(rectErr), ee = mean(ellErr);
  if (math.min(er, ee) > m * .12) return null;
  return (kind: er <= ee ? ShapeKind.rect : ShapeKind.ellipse, a: r.topLeft, b: r.bottomRight);
}

/// An existing-text edit as plain data for the PDFium worker.
typedef _ObjectEdit = ({
  String id,
  int page,
  int index,
  List<int> members,
  Offset delta,
  String? text,
  bool delete,
  TextFit fit,
  TextOverrides ov,
  RecognizedLine? ocr,
  LineAlign align,
  double? pitch,
});

_ObjectEdit _objectEditOf(TextObjectEdit e) => (
  id: e.id,
  page: e.page,
  index: e.index,
  members: e.members,
  delta: e.delta,
  text: e.text,
  delete: e.deleted,
  fit: e.fit,
  ov: e.overrides,
  ocr: e.ocr,
  align: e.style.align,
  // The paragraph's line distance, grown or shrunk with a size override.
  pitch: e.style.linePitch == null || e.style.size <= 0 ? null : e.style.linePitch! * (e.overrides.size ?? e.style.size) / e.style.size,
);

/// The faces new text falls back to (Inter regular / bold, Noto Naskh) and the Arabic search layer's, loaded once.
Future<(Uint8List, Uint8List, Uint8List, Uint8List)>? _fallbackFontsLoaded;
Future<(Uint8List, Uint8List, Uint8List, Uint8List)> _fallbackFonts() => _fallbackFontsLoaded ??= () async {
  Future<Uint8List> load(String a) async => (await rootBundle.load(a)).buffer.asUint8List();
  return (
    await load('assets/fonts/Inter-Regular.ttf'),
    await load('assets/fonts/Inter-Bold.ttf'),
    await load('assets/fonts/NotoNaskhArabic-Regular.ttf'),
    await load('assets/fonts/ArabicTextLayer.ttf'),
  );
}();

/// Existing true-text edits of one page ([applyEdits] step 1, and the editor's preview): move, then replace (new
/// objects are appended so indices stay valid), removals last in descending order. Returns each replacement's outcome.
List<(String, TextEdit)> _applyExistingEdits(PdfiumPage p, List<_ObjectEdit> edits) {
  // Twins (the same words drawn again in the same place: fake bold, shadow, a duplicated layer) follow the edit,
  // or the untouched copy stays visible under the new text (owner, round 8 #42).
  final all = edits.isEmpty ? const <TextTwinKey>[] : [for (final t in p.textObjects()) (index: t.index, text: t.text, bounds: t.bounds)];
  final edited = {
    for (final o in edits) ...[o.index, ...o.members],
  };
  List<int> twinsOf(int index) {
    final self = all.where((t) => t.index == index).firstOrNull;
    return self == null ? const [] : [for (final i in textTwinsOf(self, all)) if (!edited.contains(i)) i];
  }

  // A grouped line (#41) is its lead object [o.index] plus its members, each with its own twins.
  List<int> others(int lead, List<int> members) => [...members, for (final i in [lead, ...members]) ...twinsOf(i)];
  final remove = <int>{
    for (final o in edits.where((o) => o.delete)) ...[o.index, ...others(o.index, o.members)],
  };
  final results = <(String, TextEdit)>[];
  for (final o in edits.where((o) => !o.delete)) {
    final rest = others(o.index, o.members);
    if (o.delta != Offset.zero) {
      final a = p.fromView(0, 0), b = p.fromView(o.delta.dx, o.delta.dy);
      for (final i in [o.index, ...rest]) {
        p.moveObject(i, b.dx - a.dx, b.dy - a.dy);
      }
    }
    if (o.text == null) continue;
    // The new words are written at the lead's place in its style; every other object of the line (and every
    // twin) goes, the lead too when the words were appended as new objects.
    final r = p.editText(o.index, o.text!, fit: o.fit, overrides: o.ov, members: o.members, align: o.align, linePitch: o.pitch);
    results.add((o.id, r));
    if (r.ok) remove.addAll([...rest, if (r.appended) o.index]);
  }
  for (final i in remove.toList()..sort((a, b) => b.compareTo(a))) {
    p.removeObject(i);
  }
  return results;
}

/// What Save writes for the existing-text edit [e], drawn by PDFium — the renderer of the page view and of the exported
/// file — from the same code as [applyEdits] ([_applyExistingEdits]), so the editor shows the real result instead of
/// approximating the PDF's font with a Flutter one (round 12: a Helvetica line was previewed in Inter, visibly larger
/// and bolder than its neighbours). [scale]: pixels per view point. Null for rotated pages (the approximate preview
/// stays). A recognised line on a scan (round 16) gets the pieces Save composes ([PdfiumPage.patchRecognized]) on the
/// scan's own pixel grid: the paper with its letters taken out, and the [TextEditPreview.letters] the canvas lays over
/// it at the edit's current place — even unchanged or deleted, so a drag shows the scanned letters moving from its
/// first frame and a deletion the paper grown back.
// ponytail: renders this edit alone; another pending edit overlapping the same box shows its original under it.
Future<TextEditPreview?> renderTextEditPreview(String path, TextObjectEdit e, {String? password, double scale = 4}) async {
  if (e.ocr == null && (e.deleted || !e.changed)) return null;
  // Round 22: a plain retype is shown as the exact engine writes it — the very bytes Save produces, drawn by PDFium.
  if (exactCandidate(e)) {
    final x = await exactAttempt(path, e, password: password);
    final outcome = x.report.exact[e.id], data = x.pdf;
    if (outcome != null && data != null) {
      final rect = e.original.inflate(outcome.growth.abs() + 2);
      final px = await _renderRegion(data, e.page, rect, scale);
      if (px != null) {
        final done = Completer<Image>();
        decodeImageFromPixels(px.bgra, px.w, px.h, PixelFormat.bgra8888, done.complete);
        return TextEditPreview(e.previewKey, rect, await done.future, exact: outcome);
      }
    }
  }
  final fonts = await PdfFontPack.ready();
  final (latin, latinBold, arabic, _) = await _fallbackFonts();
  final o = _objectEditOf(e), from = e.original.expandToInclude(e.original.shift(e.delta));
  final r = await pdfiumRead(path, password: password, fonts: fonts, (ed) {
    ed
      ..latinFontBytes = latin
      ..latinBoldFontBytes = latinBold
      ..arabicFontBytes = arabic;
    return ed.withPage(o.page, (p) {
      if (o.ocr != null) {
        final s = p.patchRecognized(o.ocr!, text: o.text, delta: o.delta, delete: o.delete, fit: o.fit, overrides: o.ov);
        return s == null ? null : (rect: s.region, bgra: s.paper, w: s.w, h: s.h, letters: s.letters, still: s.still, target: s.target, upright: s.uprightTarget);
      }
      if (p.rotation != 0) return null;
      var rect = from;
      for (final (_, t) in _applyExistingEdits(p, [o])) {
        if (t.ok) rect = rect.expandToInclude(p.rectToView(t.bounds));
      }
      rect = rect.inflate(2);
      final px = p.renderView(rect, scale);
      return (rect: rect, bgra: px.bgra, w: px.w, h: px.h, letters: null, still: null, target: null, upright: null);
    });
  });
  if (r == null) return null;
  Future<Image> image(Uint8List bgra) {
    final done = Completer<Image>();
    decodeImageFromPixels(bgra, r.w, r.h, PixelFormat.bgra8888, done.complete);
    return done.future;
  }

  final letters = r.letters;
  if (letters != null) {
    // Flutter takes raw pixels premultiplied; the layer's alpha is straight.
    for (var i = 0; i < letters.length; i += 4) {
      final a = letters[i + 3];
      if (a == 255) continue;
      for (var c = 0; c < 3; c++) {
        letters[i + c] = (letters[i + c] * a + 127) ~/ 255;
      }
    }
  }
  final still = r.still;
  return TextEditPreview(e.previewKey, r.rect, await image(r.bgra), letters: letters == null ? null : await image(letters), still: still == null ? null : await image(still), target: r.target, upright: r.upright);
}

/// A PDFium rendering of one existing-text edit ([renderTextEditPreview]): [image] covers [rect] (view points); [key]
/// is the [TextObjectEdit.previewKey] it shows, so a later change never displays a stale image. For a recognised line
/// on a scan, [image] is the paper with the line's letters taken out and [letters] the letters at the line's original
/// place in [rect], drawn shifted by the edit's delta (the key then only says which words / style they show); [still]
/// (round 17) is exactly what Save writes for words changed in place — shown while the line is not moved. [target] /
/// [upright]: a recognised line's words afterwards at its original place ([ScanPatch.target] / [ScanPatch.uprightTarget]),
/// so the outline fits the new words (round 19 phone test: "Lumia 6100" kept the box of "Lumia 610").
class TextEditPreview {
  const TextEditPreview(this.key, this.rect, this.image, {this.letters, this.still, this.target, this.upright, this.exact});

  /// Set when the image is the exact engine's result (round 22): how Save will write this edit.
  final ExactOutcome? exact;
  final String key;
  final Rect rect;
  final Image image;
  final Image? letters, still;
  final Rect? target, upright;
}

/// Round 24: the pictures (image objects) of [page] of the PDF at [path]: object index and view rect.
Future<List<({int index, Rect view})>> readPictures(String path, int page, {String? password}) => pdfiumRead(path, password: password, (e) => e.withPage(page, (p) => p.pictures()));

/// One layer of a picture edit's preview, on a copy PDFium never saves: the page region [r] without picture [index]
/// ([alone] false), or the picture alone over white ([alone] true). Null on a rotated page.
({Uint8List bgra, int w, int h})? _pictureLayer(PdfiumEditor ed, int page, int index, Rect r, double scale, bool alone) => ed.withPage(page, (p) {
  if (p.rotation != 0) return null;
  if (alone) {
    for (var i = p.objectCount - 1; i >= 0; i--) {
      if (i != index) p.removeObject(i);
    }
  } else {
    p.removeObject(index);
  }
  final px = p.renderView(r, scale);
  p.dirty = false; // a preview: nothing is generated or saved
  return px;
});

/// Round 24: the editor's view of an edit of a picture already in the PDF, drawn by PDFium — [TextEditPreview.image]:
/// the page at the picture's original place without it; [TextEditPreview.letters]: the picture alone (its own pixels,
/// or the replacement), which the canvas lays over [ImageObjectEdit.box]. Null on a rotated page.
Future<TextEditPreview?> renderPicturePreview(String path, ImageObjectEdit e, {String? password, double scale = 3}) async {
  final page = e.page, index = e.index, r = e.original;
  final paper = await pdfiumRead(path, password: password, (ed) => _pictureLayer(ed, page, index, r, scale, false));
  if (paper == null) return null;
  final rep = e.replacement;
  final pic = rep == null ? await pdfiumRead(path, password: password, (ed) => _pictureLayer(ed, page, index, r, scale, true)) : await decodeBgra(rep, 1200);
  if (pic == null) return null;
  if (rep != null) {
    // Flutter takes raw pixels premultiplied; a decoded picture's alpha is straight.
    final b = pic.bgra;
    for (var i = 0; i < b.length; i += 4) {
      final a = b[i + 3];
      if (a == 255) continue;
      for (var c = 0; c < 3; c++) {
        b[i + c] = (b[i + c] * a + 127) ~/ 255;
      }
    }
  }
  Future<Image> image(({Uint8List bgra, int w, int h}) px) {
    final done = Completer<Image>();
    decodeImageFromPixels(px.bgra, px.w, px.h, PixelFormat.bgra8888, done.complete);
    return done.future;
  }

  return TextEditPreview(e.previewKey, r, await image(paper), letters: await image(pic));
}

/// [multiplyMarkers]: marker strokes are written into the page with the Multiply blend mode (text beneath stays
/// crisp) instead of as semi-transparent ink annotations.
/// [inkAsContent]: pen and marker strokes become page content instead of ink annotations (Annotate → Flatten on save:
/// Syncfusion's flattening, which burns in the markups and notes, has no ink annotation type).
/// [ocrLayer]: per page Edit Text read, the recognised (OCR) lines the user did not change — written as the page's
/// invisible text layer (replacing the one it had), one object per word along its line, so the saved PDF reopens
/// searchable and editable without OCR (round 18, owner: "the new exported PDF should immediately remain editable").
Future<Uint8List> applyEdits(String path, List<EditItem> items, {String? password, bool multiplyMarkers = false, bool inkAsContent = false, Map<int, List<RecognizedLine>> ocrLayer = const {}}) async =>
    (await applyEditsReport(path, items, password: password, multiplyMarkers: multiplyMarkers, inkAsContent: inkAsContent, ocrLayer: ocrLayer)).pdf;

/// How Save wrote the existing-text edits (round 22): [exact] — by [TextObjectEdit.id], the edits the exact engine
/// wrote into the page's own content (only the changed letters; nothing else on the page or in the file rewritten);
/// [declined] — why a plain retype could not be written that way (the PDFium engine wrote it); [regenerated] — the
/// pages PDFium wrote again for the other edits and for new content (its known losses on such a page: TJ kerning,
/// clips, CMYK colours); [signed] — the source carries a digital signature, which the change invalidates.
class EditReport {
  const EditReport({this.exact = const {}, this.declined = const {}, this.regenerated = const {}, this.spliced = const {}, this.spliceDeclined = const {}, this.signed = false});
  final Map<String, ExactOutcome> exact;
  final Map<String, String> declined;
  final Set<int> regenerated;

  /// Round 24: pages whose other edits were written without regenerating the page — the edited objects' operators
  /// taken out of the page's own content stream, the new / changed objects appended in a stream of their own.
  final Set<int> spliced;

  /// Why a page with other edits could not be spliced (it was regenerated instead), by page.
  final Map<int, String> spliceDeclined;
  final bool signed;
}

/// Whether [e] is a plain retype of a line — the only change the exact engine writes ([exactTextEdit]): no move,
/// deletion, style override, Fit / Wrap, recognised (OCR) line or right-to-left text.
/// Round 24: whether [e] only moves a line (no change of its words or style) — the exact engine then draws the line's
/// own operators at the new place, so its kerning, spacing and font stay exactly as they were.
bool exactMoveCandidate(TextObjectEdit e) =>
    e.ocr == null && e.index >= 0 && !e.deleted && e.delta != Offset.zero && e.overrides.isEmpty && (e.text == null || e.text == e.originalText);

/// [d] (view points) as a shift in page space on a page turned [rotation] quarter turns ([PdfiumPage.fromView]).
(double, double) _pageShift(Offset d, int rotation) => switch (rotation % 4) {
  1 => (d.dy, d.dx),
  2 => (-d.dx, d.dy),
  3 => (-d.dy, -d.dx),
  _ => (d.dx, -d.dy),
};

bool exactCandidate(TextObjectEdit e) =>
    e.ocr == null &&
    e.index >= 0 &&
    e.text != null &&
    e.text != e.originalText &&
    e.text!.trim().isNotEmpty &&
    !e.deleted &&
    e.delta == Offset.zero &&
    e.overrides.isEmpty &&
    e.fit == TextFit.expand &&
    !_rtlText.hasMatch(e.originalText) &&
    !_rtlText.hasMatch(e.text!);

/// The exact engine on the file at [path], in its own isolate (the file is read there: no copy crosses over).
Future<ExactResult> _runExact(String path, List<ExactEdit> edits) => Isolate.run(() => exactTextEdit(File(path).readAsBytesSync(), edits));

/// Off: every existing-text edit is written by the PDFium engine, as before round 22 (the tests measure that
/// baseline with it).
bool exactEditsEnabled = true;

/// View rect [rect] of [page] of the PDF in [data] as PDFium draws it (null on a rotated page, as the legacy preview).
Future<({Uint8List bgra, int w, int h})?> _renderRegion(Uint8List data, int page, Rect rect, double scale) =>
    pdfiumRead('', data: data, (ed) => ed.withPage(page, (p) => p.rotation != 0 ? null : p.renderView(rect, scale)));

String? _attemptKey;
Future<({Uint8List? pdf, EditReport report})>? _attempt;

/// The exact engine's attempt at [e] alone, for the live preview and the inspector's note: one run per state of the
/// edit, shared by both. Whether Save will write the edit exactly is `report.exact[e.id]`.
// Same limit as Save (exactEditMaxBytes): with 16 MB here the preview showed the substitute font, or refused the
// edit, for 16-48 MB files that Save writes exactly (audit 2026-11-21). Each attempt holds a copy of the file.
Future<({Uint8List? pdf, EditReport report})> exactAttempt(String path, TextObjectEdit e, {String? password}) {
  final key = '$path|${e.id}|${e.originalText}|${e.previewKey}';
  if (_attemptKey == key && _attempt != null) return _attempt!;
  _attemptKey = key;
  return _attempt = exactEdits(path, [e], password: password, maxBytes: exactEditMaxBytes);
}

/// Forgets the last [exactAttempt] (its result holds a copy of the file): the editor calls it when it closes.
void clearExactAttempt() => _attemptKey = _attempt = null;

Future<int> _signatureCount(String path, String? password) => pdfiumRead(path, password: password, (e) => e.signatureCount);

/// Whether the PDF at [path] carries a digital signature (any saved change invalidates it).
Future<bool> pdfIsSigned(String path, {String? password}) async => await _signatureCount(path, password) > 0;

Future<List<TextObj>> _readObjectsOpen(PdfDocument doc, int page) => pdfiumReadOpen(doc, (e) => e.withPage(page, pageTextObjects));

String _noSpace(String s) => s.replaceAll(RegExp(r'\s+'), '');

/// Round 22: writes the [edits] the exact engine can make ([exactCandidate]) into a copy of [path] — each one checked
/// by reading the result back through PDFium (the line must read as typed). [pdf] is null when none could be written;
/// the edits not in [EditReport.exact] are left for the PDFium engine ([EditReport.declined] says why).
Future<({Uint8List? pdf, EditReport report})> exactEdits(String path, List<TextObjectEdit> edits, {String? password, int maxBytes = exactEditMaxBytes}) async {
  final wanted = edits.where((e) => exactCandidate(e) || exactMoveCandidate(e)).toList();
  final declined = <String, String>{};
  ({Uint8List? pdf, EditReport report}) none(String why) => (pdf: null, report: EditReport(declined: {...declined, for (final e in wanted) e.id: declined[e.id] ?? why}));
  if (wanted.isEmpty) return none('');
  if (!exactEditsEnabled) return none('switched off');
  if (password != null) return none('encrypted');
  final file = File(path);
  if (await file.length() > maxBytes) return none('file too large');
  final byPage = <int, List<TextObj>>{};
  final rotations = <int, int>{};
  final jobs = <(TextObjectEdit, ExactEdit)>[];
  for (final e in wanted) {
    final objs = byPage[e.page] ??= await readTextObjects(path, e.page);
    final at = {for (final o in objs) o.index: o};
    final line = [at[e.index], for (final i in e.members) at[i]];
    if (line.any((o) => o?.style.source == null)) {
      declined[e.id] = 'text object not found';
      continue;
    }
    ExactObject obj(TextObj o) => (text: o.text, x: o.style.source!.e, y: o.style.source!.f);
    final all = [for (final o in objs) (index: o.index, text: o.text, bounds: o.viewRect)];
    final own = {e.index, ...e.members};
    final twins = [
      for (final o in line)
        for (final i in textTwinsOf((index: o!.index, text: o.text, bounds: o.viewRect), all))
          if (!own.contains(i)) obj(at[i]!),
    ];
    final page = e.page;
    final move = exactMoveCandidate(e) ? _pageShift(e.delta, rotations[page] ??= await pdfiumRead(path, (ed) => ed.withPage(page, (p) => p.rotation))) : null;
    jobs.add((e, ExactEdit(page: e.page, objects: [for (final o in line) obj(o!)], oldText: e.originalText, newText: e.text ?? e.originalText, align: e.style.align.index, twins: twins, move: move)));
  }
  if (jobs.isEmpty) return none('text object not found');
  var todo = jobs;
  for (var pass = 0; pass < 2; pass++) {
    final ExactResult r;
    try {
      r = await _runExact(path, [for (final j in todo) j.$2]);
    } catch (e) {
      return none('engine error'); // never the reason a Save fails: the PDFium engine takes the edits
    }
    for (final (i, j) in todo.indexed) {
      if (!r.outcomes[i].ok) declined[j.$1.id] = r.outcomes[i].reason ?? 'unsupported';
    }
    final pdf = r.pdf;
    if (pdf == null) return none('unsupported');
    final written = [for (final (i, j) in todo.indexed) if (r.outcomes[i].ok) (j, r.outcomes[i])];
    // The proof: PDFium, the reader of the page view and of every other tool, reads each line as typed.
    final good = <((TextObjectEdit, ExactEdit), ExactOutcome)>[];
    final doc = await PdfDocument.openData(pdf);
    try {
      final units = <int, List<TextUnit>>{};
      for (final w in written) {
        final e = w.$1.$1;
        final us = units[e.page] ??= editableTextUnits(await _readObjectsOpen(doc, e.page));
        // A moved line must also be where it was dragged to (within a point).
        bool placed(TextUnit u) => !exactMoveCandidate(e) || (u.viewRect.topLeft - (e.original.topLeft + e.delta)).distance < 1;
        us.any((u) => u.index == e.index && _noSpace(u.text) == _noSpace(e.text ?? e.originalText) && placed(u)) ? good.add(w) : declined[e.id] = 'the result did not read back as typed';
      }
    } finally {
      await doc.dispose();
    }
    if (good.length == written.length) {
      return (pdf: pdf, report: EditReport(exact: {for (final (j, o) in good) j.$1.id: o}, declined: declined, signed: r.signed));
    }
    if (good.isEmpty) break;
    todo = [for (final g in good) g.$1]; // once more with only the edits that read back right
  }
  return none('the result did not read back as typed');
}

Future<({Uint8List pdf, EditReport report})> applyEditsReport(String path, List<EditItem> allItems, {String? password, bool multiplyMarkers = false, bool inkAsContent = false, Map<int, List<RecognizedLine>> ocrLayer = const {}}) async {
  // Round 22: plain retypes of existing lines are written by the exact engine first; what is left (other edits, new
  // content) goes through PDFium on top of that result.
  final exact = await exactEdits(path, allItems.whereType<TextObjectEdit>().toList(), password: password);
  final done = exact.report.exact;
  final items = [for (final i in allItems) if (!done.containsKey(i.id) && (i is! ImageObjectEdit || i.changed)) i];
  final data = exact.pdf;
  if (data != null && ocrLayer.isEmpty && items.every((i) => i is TextObjectEdit && !i.changed)) return (pdf: data, report: exact.report);

  // Round 24: the rest is spliced — PDFium draws only the new / changed objects, their originals' operators are taken
  // out of the page's own content stream, nothing else on the page is written again (exact_splice.dart).
  // Annotations (markup, notes, ink) never touch the page content: they are added afterwards.
  bool annotation(EditItem i) => i is MarkupItem || i is NoteItem || (i is InkItem && !(inkAsContent || (i.highlighter && multiplyMarkers)));
  final content = [for (final i in items) if (!annotation(i)) i];
  final annots = [for (final i in items) if (annotation(i)) i];
  var spliceDeclined = const <int, String>{};
  if (password == null && exactEditsEnabled && spliceEnabled && (ocrLayer.isNotEmpty || content.any(editChanges))) {
    final s = await _spliceSave(path, data, content, ocrLayer: ocrLayer, multiplyMarkers: multiplyMarkers, inkAsContent: inkAsContent);
    if (s.pdf != null) {
      var out = s.pdf!;
      if (annots.isNotEmpty) out = (await _pdfiumPass(path, data: out, items: annots, ocrLayer: const {}, multiplyMarkers: multiplyMarkers, inkAsContent: inkAsContent)).pdf;
      return (pdf: out, report: EditReport(exact: done, declined: exact.report.declined, spliced: s.pages, signed: exact.report.signed));
    }
    spliceDeclined = s.declined;
  }

  // The pages PDFium writes again: those with new content or an existing-text edit the exact engine did not take.
  final regenerated = {
    for (final i in content)
      if (i is! TextObjectEdit) i.page else if (i.changed) i.page,
    ...ocrLayer.keys,
  };
  final r = await _pdfiumPass(path, password: password, data: data, items: items, ocrLayer: ocrLayer, multiplyMarkers: multiplyMarkers, inkAsContent: inkAsContent);
  // A retyped line no face could write used to be dropped without a word while Save reported success: refuse instead
  // (the editor's Apply is disabled for such text, so this is the backstop). Nothing is saved; the edits stay.
  if (r.failed.isNotEmpty) {
    throw PdfNovaFailure(FailureKind.processingFailed, detail: 'text edit could not be written: ${r.failed.length}');
  }
  return (pdf: r.pdf, report: EditReport(exact: done, declined: exact.report.declined, regenerated: regenerated, spliceDeclined: spliceDeclined, signed: exact.report.signed));
}

/// Off: edits other than plain retypes are written by regenerating their pages, as before round 24 (the tests measure
/// that baseline with it).
bool spliceEnabled = true;

/// Round 24: [items] written by the PDFium engine in splice mode on [data] (else the file at [path]), then spliced into
/// it ([exactSplice]) and checked through PDFium ([_spliceCheck]). [pdf] is null when that could not be done for every
/// page ([declined] says why; -1: not page-specific) — the caller then regenerates the pages, as before round 24.
Future<({Uint8List? pdf, Set<int> pages, Map<int, String> declined})> _spliceSave(
  String path,
  Uint8List? data,
  List<EditItem> items, {
  required Map<int, List<RecognizedLine>> ocrLayer,
  required bool multiplyMarkers,
  required bool inkAsContent,
}) async {
  ({Uint8List? pdf, Set<int> pages, Map<int, String> declined}) no(Map<int, String> why) => (pdf: null, pages: const {}, declined: why);
  if ((data?.length ?? await File(path).length()) > exactEditMaxBytes) return no(const {-1: 'file too large'});
  final pass = await _pdfiumPass(path, data: data, items: items, ocrLayer: ocrLayer, multiplyMarkers: multiplyMarkers, inkAsContent: inkAsContent, splice: true);
  if (pass.failed.isNotEmpty) throw PdfNovaFailure(FailureKind.processingFailed, detail: 'text edit could not be written: ${pass.failed.length}');
  final pages = pass.spliced.values.toList()..sort((a, b) => a.page - b.page);
  if (pages.isEmpty) return no(const {-1: 'nothing to splice'});
  final overlay = pass.pdf;
  final SpliceResult r;
  try {
    r = await Isolate.run(() => exactSplice(data ?? File(path).readAsBytesSync(), overlay, pages));
  } catch (e) {
    return no(const {-1: 'engine error'});
  }
  if (!r.ok) return no(r.declined);
  final bad = await _spliceCheck(path, data, overlay, r.pdf!, pages);
  if (bad != null) return no({bad.$1: bad.$2});
  return (pdf: r.pdf, pages: {for (final p in pages) p.page}, declined: const <int, String>{});
}

/// The proof of a splice: on every spliced page PDFium reads exactly the page's own objects, less the ones taken out,
/// plus the overlay's (by kind and text). The first page that does not, and why; null when all do.
Future<(int, String)?> _spliceCheck(String path, Uint8List? data, Uint8List overlay, Uint8List result, List<SplicePage> pages) async {
  final idx = [for (final p in pages) p.page];
  List<List<String>> read(PdfiumEditor e) => [for (final i in idx) e.withPage(i, (p) => p.spliceSignatures())];
  final List<List<String>> base, over, out;
  try {
    base = await pdfiumRead(path, data: data, read);
    over = await pdfiumRead('', data: overlay, read);
    out = await pdfiumRead('', data: result, read);
  } catch (e) {
    return (idx.first, 'the spliced file does not open');
  }
  for (final (i, p) in pages.indexed) {
    final count = <String, int>{};
    void add(Iterable<String> sigs, int d) {
      for (final s in sigs) {
        if (s != 't:') count[s] = (count[s] ?? 0) + d;
      }
    }

    add(base[i], 1);
    add(p.remove.map((o) => o.sig), -1);
    if (p.overlay) add(over[i], 1);
    add(out[i], -1);
    final off = count.entries.where((e) => e.value != 0).toList();
    if (off.isNotEmpty) {
      debugPrint('splice check, page ${p.page}: ${off.take(6).map((e) => '${e.key} ${e.value > 0 ? 'missing' : 'extra'} ${e.value.abs()}').join('; ')}');
      return (p.page, 'the spliced page does not read back as expected');
    }
  }
  return null;
}

/// The PDFium engine's pass over [items] (existing-text edits, recognised lines, new content) on [data] (else the file
/// at [path]); [splice]: in splice mode ([PdfiumEditor.spliceMode]). [failed]: retypes no face could write.
Future<({Uint8List pdf, List<String> failed, Map<int, SplicePage> spliced})> _pdfiumPass(
  String path, {
  String? password,
  Uint8List? data,
  required List<EditItem> items,
  required Map<int, List<RecognizedLine>> ocrLayer,
  required bool multiplyMarkers,
  required bool inkAsContent,
  bool splice = false,
}) async {
  // Decode images up front (off the UI isolate); PDFium work then runs synchronously.
  final images = <String, ({Uint8List bgra, int w, int h})>{};
  for (final i in items.whereType<ImageItem>()) {
    final im = await decodeBgra(i.path, 2000, crop: i.crop);
    if (i.circle || i.radius > 0) maskPictureCorners(im.bgra, im.w, im.h, i.circle ? null : i.radius * im.w / math.max(1, i.box.width));
    if (i.opacity < 1) {
      final a = i.opacity.clamp(0.0, 1.0);
      for (var k = 3; k < im.bgra.length; k += 4) {
        im.bgra[k] = (im.bgra[k] * a).round();
      }
    }
    images[i.id] = im;
  }
  for (final i in items.whereType<ImageObjectEdit>().where((i) => i.replacement != null && !i.deleted)) {
    images[i.id] = await decodeBgra(i.replacement!, 2000);
  }
  for (final i in items.whereType<WhiteoutItem>().where((i) => i.textured)) {
    images[i.id] = whiteoutBitmap(i);
  }
  // Add Text in a font-library family: the chosen real face, embedded (round 11 #15).
  final faces = {
    for (final t in items.whereType<TextItem>().where((t) => t.family != null)) t.id: await libraryFaceBytes(t),
  };
  final (latin, latinBold, arabic, arabicLayer) = await _fallbackFonts();
  final objectEdits = [for (final e in items.whereType<TextObjectEdit>()) _objectEditOf(e)];
  final newItems = items.where((i) => i is! TextObjectEdit).toList();
  final pages = {...newItems.map((i) => i.page), ...objectEdits.map((e) => e.page), ...ocrLayer.keys};

  final (:pdf, :result) = await pdfiumEditResult(path, password: password, data: data, (e) {
    final failed = <String>[];
    e
      ..spliceMode = splice
      ..latinFontBytes = latin
      ..latinBoldFontBytes = latinBold
      ..arabicFontBytes = arabic
      ..arabicLayerFontBytes = arabicLayer;
    for (final pageIndex in pages) {
      e.withPage(pageIndex, (p) {
        // -1. The page's own pictures (round 24): replaced / moved first, while the indices are the ones the editor read;
        //     a deleted one is taken off last, found by its handle.
        final pictures = [for (final i in newItems) if (i is ImageObjectEdit && i.page == pageIndex && i.changed) i];
        final goneAt = [for (final i in pictures) if (i.deleted) p.objectAddress(i.index)];
        for (final i in pictures.where((i) => !i.deleted)) {
          final im = images[i.id];
          if (im != null) p.replacePicture(i.index, im.bgra, im.w, im.h);
          if (i.box != i.original) p.transformPicture(i.index, i.original, i.box);
        }
        // 0. A page Edit Text read (its lines in [ocrLayer]): its old invisible layer goes; the editor's reading — the
        //    newest, e.g. after "Run OCR again" on a sideways scan whose layer an older build wrote across the lines —
        //    is written again below (round 18, phone: the old layer came back on reopening).
        if (ocrLayer.containsKey(pageIndex)) {
          for (final o in p.textObjects().where((o) => o.style.renderMode == 3).toList().reversed) {
            p.removeObject(o.index);
          }
        }
        // 1. Existing objects: move, then replace, removals last.
        for (final (id, r) in _applyExistingEdits(p, objectEdits.where((o) => o.page == pageIndex && o.ocr == null).toList())) {
          if (!r.ok) failed.add(id);
        }
        for (final a in goneAt) {
          p.removeObjectAt(a);
        }
        // 1b. Lines recognised by OCR on a scan: the scan's letters taken out / moved / replaced in its own style.
        for (final o in objectEdits.where((o) => o.page == pageIndex && o.ocr != null)) {
          final r = p.applyRecognized(o.ocr!, text: o.text, delta: o.delta, delete: o.delete, fit: o.fit, overrides: o.ov);
          // A changed line that could not be written (no face has the typed characters) is refused like a native
          // one, never dropped while Save reports success (audit 2026-11-21). A deletion writes no words.
          if (identical(r, TextEdit.failed) && !o.delete && (o.text != null || o.delta != Offset.zero || !o.ov.isEmpty)) failed.add(o.id);
        }
        // 1c. The page's other recognised lines as its invisible OCR layer.
        for (final l in ocrLayer[pageIndex] ?? const <RecognizedLine>[]) {
          for (final w in l.words.isEmpty ? [l] : l.words) {
            p.addInvisibleTextTurned(w.text, w.upright ?? w.box, arabic: l.rtl, turns: l.turns, angle: w.upright == null ? null : l.angle);
          }
        }
        // 2. New content, in z-order.
        for (final item in newItems.where((i) => i.page == pageIndex)) {
          switch (item) {
            case WhiteoutItem() when images[item.id] != null:
              final im = images[item.id]!;
              p.addViewImage(im.bgra, im.w, im.h, item.box.inflate(item.feather));
            case WhiteoutItem():
              p.addRect(p.rectFromView(item.box), item.color);
            case TextItem():
              _writeText(p, item, faces[item.id]);
            case ImageItem():
              final im = images[item.id]!;
              p.addViewImage(im.bgra, im.w, im.h, item.box, rotation: item.rotation, blendMode: item.blend == ImageBlend.normal ? null : item.blend.pdfName);
              if (item.borderColor != 0) p.addViewPath(imageFrameOps(item), strokeArgb: item.borderColor, strokeWidth: item.borderWidth);
            case InkItem() when inkAsContent || (item.highlighter && multiplyMarkers):
              final multiply = item.highlighter && multiplyMarkers;
              for (final st in item.strokes.where((st) => st.length > 1)) {
                p.addViewPath(
                  [
                    (PathVerb.move, [st.first]),
                    for (final pt in st.skip(1)) (PathVerb.line, [pt]),
                  ],
                  // The same colour as the annotation would have (markers semi-transparent), or opaque with Multiply.
                  strokeArgb: multiply ? item.color | 0xFF000000 : (item.highlighter ? (item.color & 0x00FFFFFF) | 0x66000000 : item.color),
                  strokeWidth: item.width,
                  blendMode: multiply ? 'Multiply' : null,
                );
              }
            case InkItem():
              p.addInk(
                [
                  for (final s in item.strokes) [for (final pt in s) p.fromView(pt.dx, pt.dy)],
                ],
                item.highlighter ? (item.color & 0x00FFFFFF) | 0x66000000 : item.color,
                item.width,
              );
            case ShapeItem():
              p.addViewPath(shapeOutline(item), strokeArgb: item.strokeArgb, strokeWidth: item.width, fillArgb: item.fillArgb);
            case MarkupItem():
              p.addMarkup(
                switch (item.kind) {
                  MarkupKind.highlight => pd.FPDF_ANNOT_HIGHLIGHT,
                  MarkupKind.underline => pd.FPDF_ANNOT_UNDERLINE,
                  MarkupKind.strikeout => pd.FPDF_ANNOT_STRIKEOUT,
                },
                [for (final r in item.pageRects) r.shift(p.origin)],
                item.color,
              ); // pdfrx rects are relative to the page box
            case NoteItem():
              p.addShape(pd.FPDF_ANNOT_TEXT, p.rectFromView(item.bounds), item.color, 1, contents: item.text);
            case TextObjectEdit() || ImageObjectEdit():
              break; // handled above
          }
        }
      });
    }
    return (failed: failed, spliced: e.spliced);
  });
  return (pdf: pdf, failed: result.failed, spliced: result.spliced);
}

/// Approximate advance width of [line] at [size] (preview and export use the same estimate for alignment).
double approxTextWidth(String line, double size, FontKind font) => line.length * size * (font == FontKind.mono ? .6 : .52);

void _writeText(PdfiumPage p, TextItem item, ({String key, Uint8List bytes, double ascent, double descent})? face) {
  final lines = item.text.split('\n');
  final lineH = item.size * 1.25;
  final pad = item.border ? item.size * .5 : 0.0;
  final pivot = item.box.center;
  // A library face sits where Flutter's 1.25 line puts it in the preview: the extra leading split in the ratio of the
  // face's own ascent and descent.
  final firstBaseline = face == null ? item.size * .9 : lineH * face.ascent / (face.ascent + face.descent);
  for (final (n, line) in lines.indexed) {
    final (x, anchor) = switch (item.align) {
      TextAlignKind.left => (item.box.left + pad, 0.0),
      TextAlignKind.center => (item.box.center.dx, .5),
      TextAlignKind.right => (item.box.right - pad, 1.0),
    };
    final baseline = item.box.top + pad + firstBaseline + n * lineH;
    final w = p.addViewText(
      line,
      x,
      baseline,
      item.size,
      item.color,
      font: item.font.name,
      bold: item.bold,
      italic: item.italic,
      rotation: item.rotation,
      pivot: pivot,
      fontBytes: face?.bytes,
      fontKey: face?.key,
      anchor: anchor,
    );
    if (item.underline || item.strike) {
      final y = item.underline ? baseline + item.size * .12 : baseline - item.size * .3;
      p.addViewPath(rectOutline(Rect.fromLTWH(x - w * anchor, y, w, item.size * .07), pivot, item.rotation), fillArgb: item.color);
    }
  }
  if (item.border) p.addViewPath(rectOutline(item.box, pivot, item.rotation), strokeArgb: item.color, strokeWidth: 2.4);
}

/// Existing text objects on [page] with view-space rects and style. Top-level on purpose: the closure sent to
/// the PDFium worker must capture only sendable values (a closure built inside a State method drags `this`).
typedef TextTwinKey = ({int index, String text, Rect bounds});

/// Other text objects drawing the same words in (almost) the same place as [self]: same trimmed text, and the overlap
/// covers at least 70 % of the smaller box. Some generators write text twice (fake bold, shadow, duplicated layer);
/// an edit must apply to every copy.
List<int> textTwinsOf(TextTwinKey self, Iterable<TextTwinKey> all) {
  final text = self.text.trim();
  if (text.isEmpty) return const [];
  return [
    for (final o in all)
      if (o.index != self.index && o.text.trim() == text && _overlapShare(o.bounds, self.bounds) >= .7) o.index,
  ];
}

double _overlapShare(Rect a, Rect b) {
  final i = a.intersect(b);
  if (i.width <= 0 || i.height <= 0) return 0;
  final smaller = math.min(a.width * a.height, b.width * b.height);
  return smaller <= 0 ? 0 : i.width * i.height / smaller;
}

/// One editable box per visible text: of each set of twins only the copy drawn last (on top) is listed; saving
/// edits the others with it ([textTwinsOf]).
List<T> withoutTextTwins<T>(List<T> objs, TextTwinKey Function(T) key) {
  final byText = <String, List<TextTwinKey>>{};
  for (final o in objs) {
    final k = key(o);
    if (k.text.trim().isNotEmpty) (byText[k.text.trim()] ??= []).add(k);
  }
  return [
    for (final o in objs)
      if (!textTwinsOf(key(o), byText[key(o).text.trim()] ?? const []).any((i) => i > key(o).index)) o,
  ];
}

typedef TextObj = ({int index, String text, Rect viewRect, SourceTextStyle style});

/// One editable box of Edit Text: an object, or a line drawn one object per word / glyph ([members] besides [index]).
typedef TextUnit = ({int index, List<int> members, String text, Rect viewRect, SourceTextStyle style});

/// What Edit Text lists on a page: visible text only (the invisible OCR layer of a Searchable PDF is not what the reader
/// sees), one box per set of twins ([withoutTextTwins]), words / glyphs drawn separately joined into their line, and
/// each line's paragraph alignment and line distance ([withParagraphStyle]; [pageWidth]: the displayed page's, view points).
List<TextUnit> editableTextUnits(List<TextObj> objs, {double? pageWidth}) => withParagraphStyle(
  groupTextLines(
    withoutTextTwins([for (final o in objs) if (o.style.source?.renderMode != 3) o], (o) => (index: o.index, text: o.text, bounds: o.viewRect)),
  ),
  pageWidth: pageWidth,
);

/// Each line's paragraph style (round 8 #38 / #39): lines running left to right that follow each other at most a line
/// apart in about the same size, overlapping horizontally ([continuesParagraph]), are one paragraph; its alignment is the
/// edge its lines share ([paragraphAlign], as for recognised lines; a lone line only with [pageWidth]: centred on the
/// page or at the right margin) and its line pitch the median baseline distance. Other text stays left / unknown.
List<TextUnit> withParagraphStyle(List<TextUnit> units, {double? pageWidth}) {
  final styles = <int, SourceTextStyle>{};
  for (final p in paragraphsOf(units)) {
    final rtl = _rtlText.hasMatch(p.first.text); // a right-to-left line hangs from its right edge (owner, round 11)
    final align = p.length == 1 && pageWidth == null ? (rtl ? LineAlign.right : LineAlign.left) : paragraphAlign([for (final u in p) u.viewRect], p.first.style.size, pageWidth ?? 0, rtl: rtl);
    final steps = [for (var i = 1; i < p.length; i++) p[i].style.baseline!.dy - p[i - 1].style.baseline!.dy]..sort();
    final pitch = steps.isEmpty ? null : steps[steps.length ~/ 2];
    for (final u in p) {
      styles[u.index] = u.style.withParagraph(align, pitch);
    }
  }
  return [
    for (final u in units)
      if (styles[u.index] case final st?)
        (index: u.index, members: u.members, text: u.text, viewRect: u.viewRect, style: st)
      // A right-to-left line (never joined, no view baseline) hangs from its right edge: a shorter or longer replacement
      // keeps that edge, as the reader expects (owner, round 11).
      else if (u.style.baseline == null && _rtlText.hasMatch(u.text))
        (index: u.index, members: u.members, text: u.text, viewRect: u.viewRect, style: u.style.withParagraph(LineAlign.right, null))
      else
        u,
  ];
}

/// The paragraphs of [withParagraphStyle]: lines running left to right ([TextUnit] with a view baseline), top to
/// bottom, each following the last line of a paragraph it [continuesParagraph]. Other units are in none.
List<List<TextUnit>> paragraphsOf(List<TextUnit> units) {
  final lines = [for (final u in units) if (u.style.baseline != null) u]..sort((a, b) => a.viewRect.top.compareTo(b.viewRect.top));
  final paras = <List<TextUnit>>[];
  for (final u in lines) {
    final para = paras.lastWhere((p) => continuesParagraph(p.last.viewRect, p.last.style.size, u.viewRect, u.style.size), orElse: () => <TextUnit>[]);
    para.isEmpty ? paras.add([u]) : para.add(u);
  }
  return paras;
}

final _whitespace = RegExp(r'\s'), _rtlText = RegExp('[֐-ࣿיִ-﷿ﹰ-﻿]');

/// One right-to-left glyph drawn as its own object: a letter or a lam-alef ligature (two letters, one glyph), with the
/// marks (harakat, tanween) that ride on it.
final _rtlGlyph = RegExp('^(.|\u0644[\u0627\u0623\u0625\u0622])[\u064b-\u065f\u0670]*\$');

/// A glyph object's text in reading order. PDFium reads a glyph carrying an Arabic mark (Chrome draws "\u0645\u064b" so) mark
/// first, and a lam-alef ligature glyph alef first ("\u0627\u0644"): the mark goes back after its letter, the lam before its alef.
String _glyphReadingOrder(String s) => s
    .replaceAllMapped(RegExp('^([\u064b-\u065f\u0670]+)(.)'), (m) => '${m[2]}${m[1]}')
    .replaceAllMapped(RegExp('^([\u0627\u0623\u0625\u0622])\u0644(?=[\u064b-\u065f\u0670]*\\s*\$)'), (m) => '\u0644${m[1]}');

/// Some PDFs (the pdf package, PDF NOVA's own letter-spaced rewrites …) draw a line one object per word or glyph, which
/// made Edit Text one tiny box per word (#41). Objects that continue each other on one baseline in the same look (font,
/// size, colour, weight, slant, render mode), at most 0.9 em apart, become one unit led by the leftmost; the others are
/// its members. Right-to-left text joins only glyph by glyph (Chrome / Skia "Save as PDF" draws Arabic so: one box per
/// letter before, 2026-10-31); right-to-left word objects, native multi-word runs and text not running left to right
/// stay as they are.
// ponytail: lines only, a paragraph stays one unit per line; join lines when a clear structure signal is worth it.
List<TextUnit> groupTextLines(List<TextObj> objs) {
  bool joinable(TextObj o) => o.style.baseline != null && !_whitespace.hasMatch(o.text.trim()) && (!_rtlText.hasMatch(o.text) || _rtlGlyph.hasMatch(o.text.trim()));
  bool continues(TextObj last, TextObj o) {
    final a = last.style, b = o.style, gap = o.viewRect.left - last.viewRect.right;
    // Arabic set glyph by glyph: digits and punctuation come from another (fallback) font, and the two halves of a
    // lam-alef ligature are two objects drawn over each other.
    final rtl = _rtlText.hasMatch(last.text) || _rtlText.hasMatch(o.text);
    return (rtl || a.fontName == b.fontName) &&
        a.color == b.color &&
        a.bold == b.bold &&
        a.italic == b.italic &&
        a.source?.renderMode == b.source?.renderMode &&
        (a.size - b.size).abs() <= b.size * .02 &&
        (a.baseline!.dy - b.baseline!.dy).abs() <= b.size * .05 &&
        gap >= -b.size * (rtl ? .6 : .3) &&
        gap <= b.size * .9;
  }

  final lines = <List<TextObj>>[];
  for (final o in objs.where(joinable).toList()..sort((a, b) => a.style.baseline!.dx.compareTo(b.style.baseline!.dx))) {
    final line = lines.where((l) => continues(l.last, o)).firstOrNull;
    line == null ? lines.add([o]) : line.add(o);
  }
  final byLead = {for (final l in lines) l.first.index: l};
  final members = {for (final l in lines) ...l.skip(1).map((o) => o.index)};
  return [
    for (final o in objs)
      if (byLead[o.index] case final l? when l.length > 1)
        _lineUnit(l)
      else if (!members.contains(o.index))
        (index: o.index, members: const <int>[], text: o.text, viewRect: o.viewRect, style: o.style),
  ];
}

/// The text of a grouped line: a space where the gap is a word space. Letter-by-letter objects (a spaced heading) sit
/// as far apart as their tracking, so there a space is a gap well beyond the usual (median) one. Arabic letters drawn
/// one by one touch, except after the letters that never join the next (alef, dal, ra, waw …: up to ~0.2 em of ink
/// gap), so there a word space is a gap of more than a quarter em.
TextUnit _lineUnit(List<TextObj> l) {
  final size = l.first.style.size;
  final gaps = [for (var i = 1; i < l.length; i++) l[i].viewRect.left - l[i - 1].viewRect.right];
  final rtl = l.any((o) => _rtlText.hasMatch(o.text));
  final base = rtl ? size * .1 : (l.length > 2 && l.every((o) => o.text.trim().runes.length == 1) ? ([...gaps]..sort())[gaps.length ~/ 2] : 0.0);
  final visual = [l.first.text.trim()];
  for (var i = 1; i < l.length; i++) {
    if (gaps[i - 1] - base > size * .15) visual.add(' ');
    visual.add(l[i].text.trim());
  }
  return (
    index: l.first.index,
    members: [for (final o in l.skip(1)) o.index],
    text: logicalOrder(visual).join(),
    viewRect: l.map((o) => o.viewRect).reduce((a, b) => a.expandToInclude(b)),
    style: l.first.style,
  );
}

/// The pieces of a line in reading order from their left-to-right [visual] order (each piece already reads in its own
/// order, as PDFium extracts it). A line with right-to-left letters is a right-to-left paragraph unless more of its
/// pieces are Latin words (digits do not vote: "2,520.00 د.إ" is an Arabic amount); numbers and Latin keep their
/// left-to-right order inside it. In a right-to-left line a
/// neutral piece stays inside a left-to-right run only between Latin words, or as a number separator (, . : /) between
/// digits — digits after Arabic letters are Arabic numbers (bidi rule W2), which a hyphen does not join: "2026-0147"
/// shows as "0147-2026". In a left-to-right line a neutral between right-to-left pieces goes with them. The Unicode
/// bidi algorithm's levels, simplified, then its rule L2 (reverse every run at or above each level, highest first).
// ponytail: Arabic-script rules (AL); Hebrew numbers (EN) would also join over "-" and "+", not modelled.
List<String> logicalOrder(List<String> visual) {
  final rtl = visual.where(_rtlLetter.hasMatch).length, ltr = visual.where(_latinLetter.hasMatch).length;
  if (rtl == 0) return visual;
  final base = rtl >= ltr ? 1 : 0;
  final strong = [for (final p in visual) _rtlLetter.hasMatch(p) ? 1 : (_ltrPiece.hasMatch(p) ? base + 1 & ~1 : null)];
  int? before(int i) => strong.take(i).lastWhere((v) => v != null, orElse: () => null);
  int? after(int i) => strong.skip(i + 1).firstWhere((v) => v != null, orElse: () => null);
  int neutral(int i) {
    if (base == 0) return before(i) == 1 && after(i) == 1 ? 1 : 0;
    if (i == 0 || i == visual.length - 1 || strong[i - 1] != 2 || strong[i + 1] != 2) return 1;
    final latin = _latinLetter.hasMatch(visual[i - 1]) && _latinLetter.hasMatch(visual[i + 1]);
    return latin || _numberSeparator.hasMatch(visual[i]) ? 2 : 1;
  }

  final level = [for (var i = 0; i < visual.length; i++) strong[i] ?? neutral(i)];
  final order = List.generate(visual.length, (i) => i);
  for (var lv = level.reduce(math.max); lv >= 1; lv--) {
    for (var i = 0; i < order.length;) {
      var j = i;
      while (j < order.length && level[order[j]] >= lv) {
        j++;
      }
      if (j > i) order.setRange(i, j, order.sublist(i, j).reversed.toList());
      i = j + 1;
    }
  }
  return [for (final i in order) visual[i]];
}

final _rtlLetter = RegExp('[֐-ٟ٪-ۯۺ-ࣿיִ-﷿ﹰ-﻿]'), _ltrPiece = RegExp('[0-9A-Za-zÀ-ɏ٠-٩۰-۹]');
final _latinLetter = RegExp('[A-Za-zÀ-ɏ]'), _numberSeparator = RegExp(r'^[,.:/]$');

/// [readTextObjects]'s baseline origin: in view points when the text runs left to right across the displayed page.
Offset? _viewBaseline(PdfiumPage p, PdfFontDescriptor s) {
  final o = p.toView(s.baselineX, s.baselineY), d = p.toView(s.baselineX + s.a, s.baselineY + s.b) - o;
  return d.dx > 0 && d.dy.abs() <= d.dx * .01 ? o : null;
}

/// The text objects of page [p] as Edit Text reads them (view points).
List<TextObj> pageTextObjects(PdfiumPage p) => [
  for (final o in p.textObjects())
    (
      index: o.index,
      text: _glyphReadingOrder(o.text),
      viewRect: p.rectToView(o.bounds),
      style: SourceTextStyle(
        size: o.effectiveSize,
        color: o.argb,
        font: FontKind.values.byName(o.traits.family),
        bold: o.traits.bold,
        italic: o.traits.italic,
        fontName: o.fontName,
        source: o.style,
        baseline: _viewBaseline(p, o.style),
      ),
    ),
];

Future<List<TextObj>> readTextObjects(String path, int page, {String? password}) async {
  final list = await pdfiumRead(path, password: password, (e) => e.withPage(page, pageTextObjects));
  // The bundled faces these families resolve to are loaded now, so applying an edit does not wait for them.
  PdfFontPack.warm([for (final o in list) o.style.source!]);
  return list;
}

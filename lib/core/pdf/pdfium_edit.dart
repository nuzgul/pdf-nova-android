import 'dart:ffi' as ffi;
import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' show Rect, Offset;

import 'package:ffi/ffi.dart';
import 'package:pdfium_dart/pdfium_dart.dart' as pd;
import 'package:pdfrx/pdfrx.dart';

import '../errors/paperly_failure.dart';
import 'pdf_ops.dart';

/// Direct PDFium edits on a copy of [path], saved as a new PDF (the source file is never written).
///
/// PDFium is single-threaded and pdfrx registers its font-mapper / file callbacks on its own worker
/// isolate, so [edits] is executed *on that worker* via [PdfrxEntryFunctions.compute] — calling PDFium
/// from any other isolate can hit those callbacks and abort the process. [edits] must therefore be a
/// sendable closure that only captures plain data (strings, numbers, typed data, simple objects).
Future<Uint8List> pdfiumEdit(String path, void Function(PdfiumEditor e) edits, {String? password, bool removeSecurity = false}) async {
  final doc = await openForProcessing(path, password: password);
  try {
    final handle = await doc.useNativeDocumentHandle((h) => h);
    await PdfrxEntryFunctions.instance.compute(_runOnWorker, (handle: handle, module: Pdfrx.pdfiumModulePath, edits: edits));
    await doc.reloadPages();
    return await doc.encodePdf(removeSecurity: removeSecurity);
  } finally {
    await doc.dispose();
  }
}

/// Read-only PDFium access on the worker (e.g. list existing text objects). [read] must return sendable data.
Future<T> pdfiumRead<T>(String path, T Function(PdfiumEditor e) read, {String? password}) async {
  final doc = await openForProcessing(path, password: password);
  try {
    final handle = await doc.useNativeDocumentHandle((h) => h);
    return await PdfrxEntryFunctions.instance.compute(_readOnWorker<T>, (handle: handle, module: Pdfrx.pdfiumModulePath, read: read));
  } finally {
    await doc.dispose();
  }
}

void _runOnWorker(({int handle, String? module, void Function(PdfiumEditor) edits}) m) {
  final arena = Arena();
  final editor = PdfiumEditor._(pd.getPdfium(modulePath: m.module), pd.FPDF_DOCUMENT.fromAddress(m.handle), arena);
  try {
    m.edits(editor);
  } finally {
    editor._closeFonts();
    arena.releaseAll();
  }
}

T _readOnWorker<T>(({int handle, String? module, T Function(PdfiumEditor) read}) m) {
  final arena = Arena();
  final editor = PdfiumEditor._(pd.getPdfium(modulePath: m.module), pd.FPDF_DOCUMENT.fromAddress(m.handle), arena);
  try {
    return m.read(editor);
  } finally {
    editor._closeFonts();
    arena.releaseAll();
  }
}

/// Another document's page, importable into this one (a PDFium XObject handle, valid while the editor runs).
class PdfTemplate {
  const PdfTemplate(this.handle, this.width, this.height);
  final int handle;
  final double width, height;
}

final _rtlChar = RegExp(r'[֐-ࣿיִ-﷿ﹰ-﻿]');

/// [text] (reading order) in the visual order a PDF stores right-to-left script: the runs swap places and each
/// right-to-left run is reversed; digits and Latin inside keep their left-to-right order (Unicode bidi, simplified
/// to one level, which is what a single OCR word needs).
String visualOrder(String text) {
  final runs = <(bool, String)>[];
  for (final ch in text.runes.map(String.fromCharCode)) {
    final rtl = _rtlChar.hasMatch(ch) || (runs.isNotEmpty && runs.last.$1 && !RegExp(r'[0-9A-Za-z]').hasMatch(ch));
    if (runs.isNotEmpty && runs.last.$1 == rtl) {
      runs.last = (rtl, runs.last.$2 + ch);
    } else {
      runs.add((rtl, ch));
    }
  }
  return [for (final (rtl, s) in runs.reversed) rtl ? _clusters(s).reversed.map((c) => c.$2 + c.$1).join() : s].join();
}

/// Letters with the vowel marks that follow them. Reversed for the PDF, a letter's marks go just before it (in
/// their own order), which is how PDFium hands them back after the letter when it restores reading order.
List<(String, String)> _clusters(String s) {
  final out = <(String, String)>[];
  for (final r in s.runes) {
    final mark = (r >= 0x064B && r <= 0x065F) || r == 0x0670 || (r >= 0x06D6 && r <= 0x06ED);
    if (mark && out.isNotEmpty) {
      out.last = (out.last.$1, out.last.$2 + String.fromCharCode(r));
    } else {
      out.add((String.fromCharCode(r), ''));
    }
  }
  return out;
}

/// Page-space geometry: PDF user space, origin bottom-left, points, *unrotated* page.
class PdfiumPage {
  PdfiumPage._(this._e, this.handle, this.width, this.height, this.rotation, this.origin);
  final PdfiumEditor _e;
  final pd.FPDF_PAGE handle;
  final double width; // unrotated
  final double height;
  final int rotation; // 0..3 quarter turns clockwise (/Rotate)
  /// Lower-left corner of the visible box (CropBox, else MediaBox) in user space. Many scanned/cropped PDFs
  /// don't start at (0,0); view coordinates are relative to this corner.
  final Offset origin;
  bool dirty = false;

  /// Converts a point in the *displayed* page (top-left origin, y down, rotated view, points) to page space.
  Offset fromView(double x, double y) =>
      origin +
      switch (rotation) {
        1 => Offset(y, x),
        2 => Offset(width - x, y),
        3 => Offset(width - y, height - x),
        _ => Offset(x, height - y),
      };

  /// Displayed-view rect (top-left origin) → page-space rect (normalised).
  Rect rectFromView(Rect r) {
    final a = fromView(r.left, r.top), b = fromView(r.right, r.bottom);
    return Rect.fromPoints(a, b);
  }

  /// Page space → displayed view (inverse of [fromView]).
  Offset toView(double px, double py) {
    final x = px - origin.dx, y = py - origin.dy;
    return switch (rotation) {
      1 => Offset(y, x),
      2 => Offset(width - x, y),
      3 => Offset(height - y, width - x),
      _ => Offset(x, height - y),
    };
  }

  Rect rectToView(Rect r) => Rect.fromPoints(toView(r.left, r.top), toView(r.right, r.bottom));

  /// View space (top-left origin, y down, displayed page) → page space, as an affine map.
  Affine get viewToPage {
    final (ox, oy) = (origin.dx, origin.dy);
    return switch (rotation) {
      1 => Affine(0, 1, 1, 0, ox, oy),
      2 => Affine(-1, 0, 0, 1, width + ox, oy),
      3 => Affine(0, -1, -1, 0, width + ox, height + oy),
      _ => Affine(1, 0, 0, -1, ox, height + oy),
    };
  }

  /// Text written left-to-right in the *displayed* page with its baseline at view point ([x], [baseline]),
  /// turned [rotation] degrees clockwise about [pivot] (view space).
  /// [font]: 'sans' (Inter, embedded) | 'serif' (Times) | 'mono' (Courier). Arabic text always uses the embedded
  /// Noto Naskh; text the standard fonts can't encode falls back to Inter.
  void addViewText(String text, double x, double baseline, double size, int argb, {String font = 'sans', bool bold = false, bool italic = false, double rotation = 0, Offset? pivot}) {
    if (text.isEmpty) return;
    final lib = _e._lib;
    final pick = _e._pickFont(text, family: font, bold: bold, italic: italic);
    final obj = lib.FPDFPageObj_CreateTextObj(_e.doc, pick.font, size);
    lib.FPDFText_SetText(obj, _e._wide(text));
    lib.FPDFPageObj_SetFillColor(obj, (argb >> 16) & 0xff, (argb >> 8) & 0xff, argb & 0xff, (argb >> 24) & 0xff);
    // glyph space (y up) → view (y down) at the baseline → rotated about the pivot → page
    var m = pick.fakeItalic ? Affine.skewX(.21) : Affine.identity;
    m = m.then(Affine(1, 0, 0, -1, x, baseline));
    if (rotation != 0) m = m.then(Affine.rotationAbout(pivot ?? Offset(x, baseline), rotation));
    _transform(obj, m.then(viewToPage));
    lib.FPDFPage_InsertObject(handle, obj);
    dirty = true;
  }

  /// BGRA image filling the view-space [box], turned [rotation] degrees clockwise about its centre.
  void addViewImage(Uint8List bgra, int w, int h, Rect box, {double rotation = 0}) {
    // Image space is the unit square with its top row at y = 1.
    var m = Affine(box.width, 0, 0, -box.height, box.left, box.top + box.height);
    if (rotation != 0) m = m.then(Affine.rotationAbout(box.center, rotation));
    _insertImage(bgra, w, h, m.then(viewToPage));
  }

  /// Vector path given in view space (shapes, rotated bars). Null colours mean no stroke / no fill.
  void addViewPath(List<(PathVerb, List<Offset>)> ops, {int? strokeArgb, double strokeWidth = 1, int? fillArgb}) {
    if (ops.isEmpty || (strokeArgb == null && fillArgb == null)) return;
    final lib = _e._lib;
    final v = viewToPage;
    final first = v.apply(ops.first.$2.first);
    final obj = lib.FPDFPageObj_CreateNewPath(first.dx, first.dy);
    for (final (verb, pts) in ops.skip(1)) {
      final q = [for (final pt in pts) v.apply(pt)];
      switch (verb) {
        case PathVerb.move:
          lib.FPDFPath_MoveTo(obj, q[0].dx, q[0].dy);
        case PathVerb.line:
          lib.FPDFPath_LineTo(obj, q[0].dx, q[0].dy);
        case PathVerb.cubic:
          lib.FPDFPath_BezierTo(obj, q[0].dx, q[0].dy, q[1].dx, q[1].dy, q[2].dx, q[2].dy);
        case PathVerb.close:
          lib.FPDFPath_Close(obj);
      }
    }
    if (fillArgb != null) lib.FPDFPageObj_SetFillColor(obj, (fillArgb >> 16) & 0xff, (fillArgb >> 8) & 0xff, fillArgb & 0xff, (fillArgb >> 24) & 0xff);
    if (strokeArgb != null) {
      lib.FPDFPageObj_SetStrokeColor(obj, (strokeArgb >> 16) & 0xff, (strokeArgb >> 8) & 0xff, strokeArgb & 0xff, (strokeArgb >> 24) & 0xff);
      lib.FPDFPageObj_SetStrokeWidth(obj, strokeWidth);
      lib.FPDFPageObj_SetLineCap(obj, pd.FPDF_LINECAP_ROUND);
      lib.FPDFPageObj_SetLineJoin(obj, pd.FPDF_LINEJOIN_ROUND);
    }
    lib.FPDFPath_SetDrawMode(obj, fillArgb != null ? pd.FPDF_FILLMODE_WINDING : pd.FPDF_FILLMODE_NONE, strokeArgb != null ? 1 : 0);
    lib.FPDFPage_InsertObject(handle, obj);
    dirty = true;
  }

  void _transform(pd.FPDF_PAGEOBJECT obj, Affine m) => _e._lib.FPDFPageObj_Transform(obj, m.a, m.b, m.c, m.d, m.e, m.f);

  /// Resize pages: the page becomes [w]×[h] points (portrait/landscape follows the page as displayed) and its
  /// content is scaled to fit inside [margin], centred, proportions kept. Annotations (links, form fields) keep
  /// their old positions.
  void fitInto(double w, double h, double margin) {
    final lib = _e._lib;
    final landscape = (rotation.isOdd ? height : width) > (rotation.isOdd ? width : height);
    var (tw, th) = landscape == (w > h) ? (w, h) : (h, w); // target as displayed
    if (rotation.isOdd) (tw, th) = (th, tw); // the page's own (unrotated) axes
    final s = math.min((tw - 2 * margin) / width, (th - 2 * margin) / height);
    final dx = (tw - width * s) / 2 - origin.dx * s, dy = (th - height * s) / 2 - origin.dy * s;
    for (var i = 0; i < lib.FPDFPage_CountObjects(handle); i++) {
      lib.FPDFPageObj_Transform(lib.FPDFPage_GetObject(handle, i), s, 0, 0, s, dx, dy);
    }
    lib.FPDFPage_SetMediaBox(handle, 0, 0, tw, th);
    lib.FPDFPage_SetCropBox(handle, 0, 0, tw, th);
    dirty = true;
  }

  /// Letterhead / background: [template] (a page of another PDF, see [PdfiumEditor.pageTemplate]) placed *behind*
  /// everything on this page, scaled to the page's width and aligned to its top (stretched when the proportions
  /// already match within 3 %).
  void insertTemplateBehind(PdfTemplate template) {
    final lib = _e._lib;
    final obj = lib.FPDF_NewFormObjectFromXObject(pd.FPDF_XOBJECT.fromAddress(template.handle));
    if (obj == ffi.nullptr) return;
    final sx = width / template.width, sy = ((height / template.height) / sx - 1).abs() < .03 ? height / template.height : sx;
    lib.FPDFPageObj_Transform(obj, sx, 0, 0, sy, origin.dx, origin.dy + height - template.height * sy);
    lib.FPDFPage_InsertObjectAtIndex(handle, obj, 0);
    dirty = true;
  }

  /// A BGRA image filling the page *behind* its content (letterhead from a picture).
  void insertImageBehind(Uint8List bgra, int w, int h) {
    final lib = _e._lib;
    final buf = _e._arenaAlloc<ffi.Uint8>(bgra.length);
    buf.asTypedList(bgra.length).setAll(0, bgra);
    final bmp = lib.FPDFBitmap_CreateEx(w, h, pd.FPDFBitmap_BGRA, buf.cast(), w * 4);
    final obj = lib.FPDFPageObj_NewImageObj(_e.doc);
    final pages = _e._arenaAlloc<pd.FPDF_PAGE>(1)..value = handle;
    lib.FPDFImageObj_SetBitmap(pages, 1, obj, bmp);
    lib.FPDFBitmap_Destroy(bmp);
    final ih = width * h / w; // keep the picture's proportions, full width, from the top
    _e._setMatrix(obj, Affine(width, 0, 0, ih, origin.dx, origin.dy + height - ih));
    lib.FPDFPage_InsertObjectAtIndex(handle, obj, 0);
    dirty = true;
  }

  /// Pictures drawn on this page at their own resolution, as BGRA (smaller than [minSide] px on a side skipped).
  List<({Uint8List bgra, int w, int h})> images({int minSide = 24}) {
    final lib = _e._lib;
    final out = <({Uint8List bgra, int w, int h})>[];
    void visit(pd.FPDF_PAGEOBJECT obj, int depth) {
      final type = lib.FPDFPageObj_GetType(obj);
      if (type == pd.FPDF_PAGEOBJ_FORM && depth < 4) {
        for (var i = 0; i < lib.FPDFFormObj_CountObjects(obj); i++) {
          visit(lib.FPDFFormObj_GetObject(obj, i), depth + 1);
        }
      }
      if (type != pd.FPDF_PAGEOBJ_IMAGE) return;
      final bmp = lib.FPDFImageObj_GetBitmap(obj);
      if (bmp == ffi.nullptr) return;
      try {
        final w = lib.FPDFBitmap_GetWidth(bmp), h = lib.FPDFBitmap_GetHeight(bmp), stride = lib.FPDFBitmap_GetStride(bmp);
        final format = lib.FPDFBitmap_GetFormat(bmp);
        if (w < minSide || h < minSide) return;
        final src = lib.FPDFBitmap_GetBuffer(bmp).cast<ffi.Uint8>().asTypedList(stride * h);
        final bgra = Uint8List(w * h * 4);
        final bpp = switch (format) {
          pd.FPDFBitmap_Gray => 1,
          pd.FPDFBitmap_BGR => 3,
          _ => 4,
        };
        for (var y = 0; y < h; y++) {
          for (var x = 0; x < w; x++) {
            final i = y * stride + x * bpp, o = (y * w + x) * 4;
            if (bpp == 1) {
              bgra[o] = bgra[o + 1] = bgra[o + 2] = src[i];
            } else {
              bgra[o] = src[i];
              bgra[o + 1] = src[i + 1];
              bgra[o + 2] = src[i + 2];
            }
            bgra[o + 3] = format == pd.FPDFBitmap_BGRA ? src[i + 3] : 255;
          }
        }
        out.add((bgra: bgra, w: w, h: h));
      } finally {
        lib.FPDFBitmap_Destroy(bmp);
      }
    }

    for (var i = 0; i < lib.FPDFPage_CountObjects(handle); i++) {
      visit(lib.FPDFPage_GetObject(handle, i), 0);
    }
    return out;
  }

  /// Top-level pictures with where they're drawn (view points) and their pixels as BGRA (for converters).
  /// Pictures with a transparency mask (signatures, stamps, logos) keep it in the alpha channel.
  List<({Rect box, Uint8List bgra, int w, int h})> placedImages({double minSide = 8, int maxPixels = 4000000}) {
    final lib = _e._lib;
    final out = <({Rect box, Uint8List bgra, int w, int h})>[];
    for (var i = 0; i < lib.FPDFPage_CountObjects(handle); i++) {
      final obj = lib.FPDFPage_GetObject(handle, i);
      if (lib.FPDFPageObj_GetType(obj) != pd.FPDF_PAGEOBJ_IMAGE) continue;
      final box = rectToView(_e._bounds(obj));
      if (box.width < minSide || box.height < minSide) continue;
      final bmp = _maskedBitmap(obj, maxPixels) ?? lib.FPDFImageObj_GetBitmap(obj);
      if (bmp == ffi.nullptr) continue;
      try {
        final w = lib.FPDFBitmap_GetWidth(bmp), h = lib.FPDFBitmap_GetHeight(bmp), stride = lib.FPDFBitmap_GetStride(bmp);
        if (w * h > maxPixels || w < 2 || h < 2) continue;
        final format = lib.FPDFBitmap_GetFormat(bmp);
        final bpp = switch (format) {
          pd.FPDFBitmap_Gray => 1,
          pd.FPDFBitmap_BGR => 3,
          _ => 4,
        };
        final src = lib.FPDFBitmap_GetBuffer(bmp).cast<ffi.Uint8>().asTypedList(stride * h);
        final bgra = Uint8List(w * h * 4);
        for (var y = 0; y < h; y++) {
          for (var x = 0; x < w; x++) {
            final s = y * stride + x * bpp, o = (y * w + x) * 4;
            if (bpp == 1) {
              bgra[o] = bgra[o + 1] = bgra[o + 2] = src[s];
            } else {
              bgra[o] = src[s];
              bgra[o + 1] = src[s + 1];
              bgra[o + 2] = src[s + 2];
            }
            bgra[o + 3] = format == pd.FPDFBitmap_BGRA ? src[s + 3] : 255;
          }
        }
        out.add((box: box, bgra: bgra, w: w, h: h));
      } finally {
        lib.FPDFBitmap_Destroy(bmp);
      }
    }
    return out;
  }

  /// The picture [obj] as drawn: its /SMask or /Mask applied (FPDFPageObj_HasTransparency doesn't see those, so every
  /// picture goes this way), at about its own resolution; null when it is rotated. FPDFImageObj_GetRenderedBitmap
  /// renders one pixel per point of the image matrix, so the matrix is scaled up while rendering (this is a
  /// read-only copy of the document) and put back afterwards.
  pd.FPDF_BITMAP? _maskedBitmap(pd.FPDF_PAGEOBJECT obj, int maxPixels) {
    final lib = _e._lib;
    final m = _e._matrix(obj);
    if (m.b.abs() > 1e-3 || m.c.abs() > 1e-3 || m.a <= 0 || m.d <= 0) return null;
    final px = _e._arenaAlloc<ffi.UnsignedInt>(2);
    if (lib.FPDFImageObj_GetImagePixelSize(obj, px, px + 1) == 0 || px[0] < 2 || px[1] < 2) return null;
    var k = math.max(1.0, px[0] / m.a);
    k = math.min(k, math.sqrt(maxPixels / (m.a * m.d))); // stay within the pixel budget
    _e._setMatrix(obj, Affine(m.a * k, 0, 0, m.d * k, m.e, m.f));
    try {
      final bmp = lib.FPDFImageObj_GetRenderedBitmap(_e.doc, handle, obj);
      return bmp == ffi.nullptr ? null : bmp;
    } finally {
      _e._setMatrix(obj, m);
    }
  }

  /// Rectangles and straight lines drawn on this page (backgrounds, coloured bands, rules, table borders) in view
  /// points and drawing order, for a converter to redraw as editable shapes. A straight line becomes a thin filled
  /// rectangle. Curved or many-sided paths (logos, charts) are only reported by their area in `complex`. Near-white
  /// fills (paper-coloured page backgrounds) are skipped.
  ({List<({Rect box, int? fill, int? stroke, double strokeWidth})> shapes, List<Rect> complex}) vectorShapes({int max = 600}) {
    final lib = _e._lib;
    final shapes = <({Rect box, int? fill, int? stroke, double strokeWidth})>[];
    final complex = <Rect>[];
    final rgba = _e._arenaAlloc<ffi.UnsignedInt>(4);
    final mode = _e._arenaAlloc<ffi.Int>(2);
    final strokeBuf = _e._arenaAlloc<ffi.Float>(1);
    final xy = _e._arenaAlloc<ffi.Float>(2);
    final page = Rect.fromLTWH(0, 0, rotation.isOdd ? height : width, rotation.isOdd ? width : height);
    int? color(bool Function() read) {
      if (!read()) return null;
      final a = rgba[3];
      if (a == 0) return null;
      return a << 24 | rgba[0] << 16 | rgba[1] << 8 | rgba[2];
    }

    void visit(pd.FPDF_PAGEOBJECT obj, Affine outer, int depth) {
      final type = lib.FPDFPageObj_GetType(obj);
      if (type == pd.FPDF_PAGEOBJ_FORM && depth < 4) {
        final m = _e._matrix(obj).then(outer);
        for (var i = 0; i < lib.FPDFFormObj_CountObjects(obj); i++) {
          visit(lib.FPDFFormObj_GetObject(obj, i), m, depth + 1);
        }
        return;
      }
      if (type != pd.FPDF_PAGEOBJ_PATH || shapes.length >= max) return;
      final total = _e._matrix(obj).then(outer);
      Offset view(double x, double y) {
        final p = total.apply(Offset(x, y));
        return toView(p.dx, p.dy);
      }

      final n = lib.FPDFPath_CountSegments(obj);
      if (n <= 0 || lib.FPDFPath_GetDrawMode(obj, mode, mode + 1) == 0) return;
      final fill = mode[0] == pd.FPDF_FILLMODE_NONE ? null : color(() => lib.FPDFPageObj_GetFillColor(obj, rgba, rgba + 1, rgba + 2, rgba + 3) != 0);
      final stroke = mode[1] == 0 ? null : color(() => lib.FPDFPageObj_GetStrokeColor(obj, rgba, rgba + 1, rgba + 2, rgba + 3) != 0);
      if (fill == null && stroke == null) return;
      final scale = math.sqrt((total.a * total.d - total.b * total.c).abs());
      final sw = lib.FPDFPageObj_GetStrokeWidth(obj, strokeBuf) != 0 ? math.max(.25, strokeBuf.value * scale) : 1.0;
      final subpaths = <List<Offset>>[];
      Rect? bounds;
      var curved = false;
      for (var i = 0; i < n; i++) {
        final seg = lib.FPDFPath_GetPathSegment(obj, i);
        final t = lib.FPDFPathSegment_GetType(seg);
        if (lib.FPDFPathSegment_GetPoint(seg, xy, xy + 1) == 0) continue;
        final p = view(xy[0], xy[1]);
        bounds = bounds == null ? Rect.fromPoints(p, p) : bounds.expandToInclude(Rect.fromPoints(p, p));
        curved |= t == pd.FPDF_SEGMENT_BEZIERTO;
        if (t == pd.FPDF_SEGMENT_MOVETO || subpaths.isEmpty) subpaths.add([]);
        subpaths.last.add(p);
      }
      if (curved) {
        if (bounds != null) complex.add(bounds);
        return;
      }
      bool flat(Offset a, Offset b) => (a.dx - b.dx).abs() < .5 || (a.dy - b.dy).abs() < .5;
      for (var pts in subpaths) {
        pts = [
          for (final (i, p) in pts.indexed)
            if (i == 0 || (p - pts[i - 1]).distance > .05) p,
        ];
        if (pts.length > 2 && (pts.last - pts.first).distance < .05) pts.removeLast();
        final box = pts.isEmpty ? null : pts.skip(1).fold(Rect.fromPoints(pts.first, pts.first), (r, p) => r.expandToInclude(Rect.fromPoints(p, p)));
        if (box == null || !box.overlaps(page.inflate(1))) continue;
        if (pts.length == 2 && flat(pts[0], pts[1])) {
          // A rule or a table border: a thin rectangle as thick as the stroke.
          if (stroke != null) shapes.add((box: box.inflate(sw / 2).intersect(page), fill: stroke, stroke: null, strokeWidth: 0));
        } else if (pts.length == 4 && [for (var i = 0; i < 4; i++) flat(pts[i], pts[(i + 1) % 4])].every((f) => f)) {
          final white = fill != null && ((fill >> 16) & 0xff) > 247 && ((fill >> 8) & 0xff) > 247 && (fill & 0xff) > 247;
          if (box.width < .3 && box.height < .3) continue;
          final f = white ? null : fill;
          if (f != null || stroke != null) shapes.add((box: box.intersect(page), fill: f, stroke: stroke, strokeWidth: stroke == null ? 0 : sw));
        } else if (pts.length > 1) {
          complex.add(box);
        }
      }
    }

    for (var i = 0; i < lib.FPDFPage_CountObjects(handle); i++) {
      visit(lib.FPDFPage_GetObject(handle, i), Affine.identity, 0);
    }
    return (shapes: shapes, complex: complex);
  }

  /// Removes every text object (a converter draws the text itself on top of what's left).
  void removeAllText() {
    final lib = _e._lib;
    for (var i = lib.FPDFPage_CountObjects(handle) - 1; i >= 0; i--) {
      final obj = lib.FPDFPage_GetObject(handle, i);
      if (lib.FPDFPageObj_GetType(obj) == pd.FPDF_PAGEOBJ_TEXT && lib.FPDFPage_RemoveObject(handle, obj) != 0) {
        lib.FPDFPageObj_Destroy(obj);
        dirty = true;
      }
    }
  }

  /// Where pictures are drawn on this page, in view points. A form XObject holding pictures counts as one area
  /// (the bounds of objects inside a form are in the form's own space).
  List<Rect> imageBounds({double minSide = 12}) {
    final lib = _e._lib;
    bool holdsImage(pd.FPDF_PAGEOBJECT obj, int depth) => switch (lib.FPDFPageObj_GetType(obj)) {
      pd.FPDF_PAGEOBJ_IMAGE => true,
      pd.FPDF_PAGEOBJ_FORM when depth < 4 => [for (var i = 0; i < lib.FPDFFormObj_CountObjects(obj); i++) i].any((i) => holdsImage(lib.FPDFFormObj_GetObject(obj, i), depth + 1)),
      _ => false,
    };
    return [
      for (var i = 0; i < lib.FPDFPage_CountObjects(handle); i++)
        if (holdsImage(lib.FPDFPage_GetObject(handle, i), 0)) rectToView(_e._bounds(lib.FPDFPage_GetObject(handle, i))),
    ].where((r) => r.width >= minSide && r.height >= minSide).toList();
  }

  void _insertImage(Uint8List bgra, int w, int h, Affine m) {
    final lib = _e._lib;
    final buf = _e._arenaAlloc<ffi.Uint8>(bgra.length);
    buf.asTypedList(bgra.length).setAll(0, bgra);
    final bmp = lib.FPDFBitmap_CreateEx(w, h, pd.FPDFBitmap_BGRA, buf.cast(), w * 4);
    final obj = lib.FPDFPageObj_NewImageObj(_e.doc);
    final pages = _e._arenaAlloc<pd.FPDF_PAGE>(1)..value = handle;
    lib.FPDFImageObj_SetBitmap(pages, 1, obj, bmp);
    lib.FPDFBitmap_Destroy(bmp);
    _e._setMatrix(obj, m);
    lib.FPDFPage_InsertObject(handle, obj);
    dirty = true;
  }

  /// Invisible text stretched to exactly cover [box] (page space). Used for OCR text layers.
  void addInvisibleText(String text, Rect box, {required bool arabic}) {
    if (text.trim().isEmpty || box.width <= 0 || box.height <= 0) return;
    final lib = _e._lib;
    // PDF text is stored in visual order; readers (PDFium, Acrobat) turn right-to-left runs back into reading order
    // when extracting. Written in reading order, an Arabic word comes back reversed and can't be found by search.
    if (arabic) text = visualOrder(text);
    final font = arabic ? _e._arabicFont : _e._helvetica;
    if (font == ffi.nullptr) return;
    final obj = lib.FPDFPageObj_CreateTextObj(_e.doc, font, 10);
    if (obj == ffi.nullptr) return;
    if (lib.FPDFText_SetText(obj, _e._wide(text)) == 0) {
      lib.FPDFPageObj_Destroy(obj);
      return;
    }
    lib.FPDFTextObj_SetTextRenderMode(obj, pd.FPDF_TEXT_RENDERMODE.FPDF_TEXTRENDERMODE_INVISIBLE);
    final b = _e._bounds(obj);
    final w = b.width <= 0 ? 1.0 : b.width, h = b.height <= 0 ? 1.0 : b.height;
    // Normalise the object's natural bounds to the origin, then map its reading direction onto the
    // page so the word reads left-to-right in the *displayed* (rotated) page and exactly covers [box].
    // PDFium transform: x' = a*x + c*y + e, y' = b*x + d*y + f.  (box.top = min y, box.bottom = max y)
    lib.FPDFPageObj_Transform(obj, 1, 0, 0, 1, -b.left, -b.top);
    switch (rotation) {
      case 1: // reading along +Y, text "up" along -X
        lib.FPDFPageObj_Transform(obj, 0, box.height / w, -box.width / h, 0, box.right, box.top);
      case 2: // reading along -X, up along -Y
        lib.FPDFPageObj_Transform(obj, -box.width / w, 0, 0, -box.height / h, box.right, box.bottom);
      case 3: // reading along -Y, up along +X
        lib.FPDFPageObj_Transform(obj, 0, -box.height / w, box.width / h, 0, box.left, box.bottom);
      default:
        lib.FPDFPageObj_Transform(obj, box.width / w, 0, 0, box.height / h, box.left, box.top);
    }
    lib.FPDFPage_InsertObject(handle, obj);
    dirty = true;
  }

  /// Opaque filled rectangle (page space). Used for whiteout and redaction masks.
  void addRect(Rect r, int argb, {int? strokeArgb, double strokeWidth = 0}) {
    final lib = _e._lib;
    final obj = lib.FPDFPageObj_CreateNewRect(r.left, r.top, r.width, r.height);
    lib.FPDFPageObj_SetFillColor(obj, (argb >> 16) & 0xff, (argb >> 8) & 0xff, argb & 0xff, (argb >> 24) & 0xff);
    if (strokeArgb != null) {
      lib.FPDFPageObj_SetStrokeColor(obj, (strokeArgb >> 16) & 0xff, (strokeArgb >> 8) & 0xff, strokeArgb & 0xff, (strokeArgb >> 24) & 0xff);
      lib.FPDFPageObj_SetStrokeWidth(obj, strokeWidth);
    }
    lib.FPDFPath_SetDrawMode(obj, pd.FPDF_FILLMODE_WINDING, strokeArgb != null ? 1 : 0);
    lib.FPDFPage_InsertObject(handle, obj);
    dirty = true;
  }

  /// Visible text at a baseline position (page space). Latin → embedded Inter, Arabic → Noto Naskh.
  void addText(String text, double x, double baselineY, double size, int argb, {required bool arabic}) {
    if (text.isEmpty) return;
    final lib = _e._lib;
    final font = arabic ? _e._arabicFont : _e._latinFont;
    if (font == ffi.nullptr) throw const PaperlyFailure(FailureKind.processingFailed, detail: 'font');
    final obj = lib.FPDFPageObj_CreateTextObj(_e.doc, font, size);
    lib.FPDFText_SetText(obj, _e._wide(text));
    lib.FPDFPageObj_SetFillColor(obj, (argb >> 16) & 0xff, (argb >> 8) & 0xff, argb & 0xff, (argb >> 24) & 0xff);
    lib.FPDFPageObj_Transform(obj, 1, 0, 0, 1, x, baselineY);
    lib.FPDFPage_InsertObject(handle, obj);
    dirty = true;
  }

  /// BGRA image drawn into [r] (page space).
  void addImage(Uint8List bgra, int w, int h, Rect r) => _insertImage(bgra, w, h, Affine(r.width, 0, 0, r.height, r.left, r.top));

  /// Ink annotation (freehand) with page-space strokes.
  void addInk(List<List<Offset>> strokes, int argb, double width) {
    final lib = _e._lib;
    final annot = lib.FPDFPage_CreateAnnot(handle, pd.FPDF_ANNOT_INK);
    if (annot == ffi.nullptr) return;
    lib.FPDFAnnot_SetColor(annot, pd.FPDFANNOT_COLORTYPE.FPDFANNOT_COLORTYPE_Color, (argb >> 16) & 0xff, (argb >> 8) & 0xff, argb & 0xff, (argb >> 24) & 0xff);
    _e._setBorderWidth(annot, width);
    var bounds = Rect.zero;
    for (final s in strokes) {
      if (s.length < 2) continue;
      final pts = _e._arenaAlloc<pd.FS_POINTF>(s.length);
      for (var i = 0; i < s.length; i++) {
        pts[i].x = s[i].dx;
        pts[i].y = s[i].dy;
        bounds = bounds == Rect.zero ? Rect.fromPoints(s[i], s[i]) : bounds.expandToInclude(Rect.fromPoints(s[i], s[i]));
      }
      lib.FPDFAnnot_AddInkStroke(annot, pts, s.length);
    }
    _e._setRect(annot, bounds.inflate(width));
    lib.FPDFPage_CloseAnnot(annot);
    dirty = true;
  }

  /// Markup annotation over text quads (highlight / underline / strikeout).
  void addMarkup(int subtype, List<Rect> rects, int argb) {
    final lib = _e._lib;
    final annot = lib.FPDFPage_CreateAnnot(handle, subtype);
    if (annot == ffi.nullptr) return;
    lib.FPDFAnnot_SetColor(annot, pd.FPDFANNOT_COLORTYPE.FPDFANNOT_COLORTYPE_Color, (argb >> 16) & 0xff, (argb >> 8) & 0xff, argb & 0xff, (argb >> 24) & 0xff);
    var bounds = rects.first;
    for (final r in rects) {
      final q = _e._arenaAlloc<pd.FS_QUADPOINTSF>(1);
      q.ref
        ..x1 = r.left
        ..y1 = r.bottom
        ..x2 = r.right
        ..y2 = r.bottom
        ..x3 = r.left
        ..y3 = r.top
        ..x4 = r.right
        ..y4 = r.top;
      lib.FPDFAnnot_AppendAttachmentPoints(annot, q);
      bounds = bounds.expandToInclude(r);
    }
    _e._setRect(annot, bounds);
    lib.FPDFPage_CloseAnnot(annot);
    dirty = true;
  }

  /// Square/circle/line annotations and sticky notes.
  void addShape(int subtype, Rect r, int argb, double width, {String? contents}) {
    final lib = _e._lib;
    final annot = lib.FPDFPage_CreateAnnot(handle, subtype);
    if (annot == ffi.nullptr) return;
    lib.FPDFAnnot_SetColor(annot, pd.FPDFANNOT_COLORTYPE.FPDFANNOT_COLORTYPE_Color, (argb >> 16) & 0xff, (argb >> 8) & 0xff, argb & 0xff, (argb >> 24) & 0xff);
    _e._setBorderWidth(annot, width);
    _e._setRect(annot, r);
    if (contents != null) lib.FPDFAnnot_SetStringValue(annot, _e._bytes('Contents'), _e._wide(contents));
    lib.FPDFPage_CloseAnnot(annot);
    dirty = true;
  }

  void setCropBox(Rect r) {
    _e._lib.FPDFPage_SetCropBox(handle, r.left, r.top, r.right, r.bottom);
    dirty = true;
  }

  /// Bakes annotations and form widgets into page content.
  void flatten() {
    _e._lib.FPDFPage_Flatten(handle, pd.FLAT_PRINT);
    dirty = true;
  }

  /// Text objects on the page with their page-space bounds and style (for the text editor).
  List<PdfTextObject> textObjects() {
    final lib = _e._lib;
    final textPage = lib.FPDFText_LoadPage(handle);
    try {
      final n = lib.FPDFPage_CountObjects(handle);
      final out = <PdfTextObject>[];
      for (var i = 0; i < n; i++) {
        final obj = lib.FPDFPage_GetObject(handle, i);
        if (lib.FPDFPageObj_GetType(obj) != pd.FPDF_PAGEOBJ_TEXT) continue;
        final text = _e._objText(obj, textPage);
        if (text.isEmpty) continue;
        final st = _e._textStyle(obj);
        final m = _e._matrix(obj);
        out.add(PdfTextObject(i, text, _e._bounds(obj), st.size, fontName: st.name, traits: st.traits, argb: st.argb, effectiveSize: st.size * math.sqrt(m.c * m.c + m.d * m.d)));
      }
      return out;
    } finally {
      lib.FPDFText_ClosePage(textPage);
    }
  }

  /// The page's text as runs of characters drawn next to each other in one style, with page-space bounds. Unlike
  /// [textObjects], a run ends at a wide gap: many PDFs write text from several columns as one object and only move
  /// the pen ("58 912 279 ⟶ Échéance :"); converters need each part where it is drawn.
  List<PdfTextObject> textRuns() {
    final lib = _e._lib;
    final tp = lib.FPDFText_LoadPage(handle);
    try {
      final n = lib.FPDFText_CountChars(tp);
      final r = _e._arenaAlloc<pd.FS_RECTF>(1);
      final styles = <int, ({double size, int argb, String name, FontTraits traits})>{};
      final out = <PdfTextObject>[];
      final buf = StringBuffer();
      Rect? box, last;
      int? style;
      var size = 0.0;
      void flush() {
        final t = buf.toString().trimRight();
        if (t.trim().isNotEmpty && box != null && style != null) {
          final st = styles[style]!;
          out.add(PdfTextObject(-1, t, box!, st.size, fontName: st.name, traits: st.traits, argb: st.argb, effectiveSize: size));
        }
        buf.clear();
        box = last = null;
        style = null;
      }

      for (var i = 0; i < n; i++) {
        final code = lib.FPDFText_GetUnicode(tp, i);
        if (code == 10 || code == 13) {
          flush();
          continue;
        }
        if (code < 32 || code == 0xFFFE || code == 0xFFFF) continue;
        if (code == 32 || code == 0xA0 || code == 9) {
          if (buf.isNotEmpty) buf.write(' ');
          continue;
        }
        if (lib.FPDFText_GetLooseCharBox(tp, i, r) == 0) continue;
        final c = Rect.fromLTRB(r.ref.left, r.ref.bottom, r.ref.right, r.ref.top); // y up, like [_bounds]
        if (c.width <= 0 && c.height <= 0) continue;
        final obj = lib.FPDFText_GetTextObject(tp, i);
        final key = obj == ffi.nullptr ? (style ?? 0) : obj.address;
        styles.putIfAbsent(key, () => obj == ffi.nullptr ? (size: 11, argb: 0xFF000000, name: '', traits: const FontTraits('sans', false, false)) : _e._textStyle(obj));
        final s = lib.FPDFText_GetFontSize(tp, i);
        if (last != null) {
          final st = styles[key]!, prev = styles[style]!;
          final gap = math.max(c.left - last!.right, last!.left - c.right); // either direction: Arabic runs right to left
          final sameLine = (c.center.dy - last!.center.dy).abs() < math.max(c.height, last!.height) * .5;
          final sameStyle = key == style || (st.name == prev.name && st.argb == prev.argb && (s - size).abs() < .6);
          if (!sameLine || gap > math.max(s, size) * .9 || !sameStyle) flush();
        }
        if (buf.isEmpty) size = s;
        buf.writeCharCode(code);
        box = box == null ? c : box!.expandToInclude(c);
        last = c;
        style = key;
      }
      flush();
      return out;
    } finally {
      lib.FPDFText_ClosePage(tp);
    }
  }

  /// Replaces the text of object #[index] (edit existing text).
  /// If [newText] only reuses characters the object already shows, the original (often subset) font is kept
  /// untouched. Otherwise those glyphs may be missing from the subset, so the text is redrawn with the closest
  /// available font (same family class sans/serif/mono, weight and slant) at the same size, colour, render mode
  /// and matrix, appended as a new object, and this returns true: the caller must then remove the original
  /// object (after all index-based edits on the page).
  bool replaceText(int index, String newText) {
    final lib = _e._lib;
    final obj = lib.FPDFPage_GetObject(handle, index);
    if (obj == ffi.nullptr || lib.FPDFPageObj_GetType(obj) != pd.FPDF_PAGEOBJ_TEXT) return false;
    final textPage = lib.FPDFText_LoadPage(handle);
    final old = _e._objText(obj, textPage).runes.toSet();
    lib.FPDFText_ClosePage(textPage);
    dirty = true;
    if (newText.runes.every((r) => r == 0x20 || old.contains(r)) && lib.FPDFText_SetText(obj, _e._wide(newText)) != 0) return false;
    final st = _e._textStyle(obj);
    final pick = _e._pickFont(newText, family: st.traits.family, bold: st.traits.bold, italic: st.traits.italic);
    final n = lib.FPDFPageObj_CreateTextObj(_e.doc, pick.font, st.size);
    lib.FPDFText_SetText(n, _e._wide(newText));
    final a = st.argb;
    lib.FPDFPageObj_SetFillColor(n, (a >> 16) & 0xff, (a >> 8) & 0xff, a & 0xff, (a >> 24) & 0xff);
    lib.FPDFTextObj_SetTextRenderMode(n, lib.FPDFTextObj_GetTextRenderMode(obj)); // invisible OCR layers stay invisible
    final m = _e._matrix(obj);
    _e._setMatrix(n, pick.fakeItalic ? Affine.skewX(.21).then(m) : m);
    lib.FPDFPage_InsertObject(handle, n);
    return true;
  }

  int get objectCount => _e._lib.FPDFPage_CountObjects(handle);

  /// Page-space bounds of object #[index], as it is now.
  Rect objectBounds(int index) => _e._bounds(_e._lib.FPDFPage_GetObject(handle, index));

  void moveObject(int index, double dx, double dy) {
    final lib = _e._lib;
    final obj = lib.FPDFPage_GetObject(handle, index);
    if (obj == ffi.nullptr) return;
    lib.FPDFPageObj_Transform(obj, 1, 0, 0, 1, dx, dy);
    dirty = true;
  }

  void removeObject(int index) {
    final lib = _e._lib;
    final obj = lib.FPDFPage_GetObject(handle, index);
    if (obj == ffi.nullptr) return;
    if (lib.FPDFPage_RemoveObject(handle, obj) != 0) {
      lib.FPDFPageObj_Destroy(obj);
      dirty = true;
    }
  }
}

class PdfTextObject {
  const PdfTextObject(this.index, this.text, this.bounds, this.fontSize, {this.fontName = '', this.traits = const FontTraits('sans', false, false), this.argb = 0xFF000000, double? effectiveSize})
    : effectiveSize = effectiveSize ?? fontSize;
  final int index;
  final String text;
  final Rect bounds; // page space
  final double fontSize;
  final double effectiveSize; // font size x vertical matrix scale = what the reader sees, in points
  final String fontName;
  final FontTraits traits;
  final int argb;
}

/// Font class used to pick a replacement when a subset font can't render edited text.
class FontTraits {
  const FontTraits(this.family, this.bold, this.italic);
  final String family; // sans | serif | mono
  final bool bold, italic;
}

final _subsetPrefix = RegExp(r'^[A-Z]{6}\+');

/// Derives [FontTraits] from what PDFium reports: base font name (subset prefix allowed), weight (-1 unknown),
/// italic angle and the PDF font-descriptor flags. Names win over flags because many producers set flags badly.
FontTraits fontTraits(String name, {int weight = -1, int italicAngle = 0, int flags = 0}) {
  final n = name.replaceFirst(_subsetPrefix, '').toLowerCase();
  final sansName = RegExp(r'sans|arial|helvetica|calibri|verdana|tahoma|segoe|roboto|inter|dejavu|liberation ?sans|gotham|futura|avenir').hasMatch(n);
  final mono = RegExp(r'courier|mono|consol|menlo|inconsolata|lucida ?console|typewriter|fixed').hasMatch(n) || (flags & 1) != 0;
  final serifName = RegExp(r'times|georgia|garamond|cambria|minion|palatino|book ?antiqua|baskerville|bodoni|caslon|century|bookman|didot|charter|constantia|serif').hasMatch(n);
  final serif = !mono && !sansName && (serifName || (flags & 2) != 0);
  final bold = RegExp(r'bold|black|heavy|semibold|demi').hasMatch(n) || weight >= 600 || (flags & (1 << 18)) != 0;
  final italic = RegExp(r'italic|oblique|slanted').hasMatch(n) || italicAngle != 0 || (flags & (1 << 6)) != 0;
  return FontTraits(mono ? 'mono' : (serif ? 'serif' : 'sans'), bold, italic);
}

/// 2-D affine map in PDF convention: x' = a*x + c*y + e, y' = b*x + d*y + f.
class Affine {
  const Affine(this.a, this.b, this.c, this.d, this.e, this.f);
  final double a, b, c, d, e, f;
  static const identity = Affine(1, 0, 0, 1, 0, 0);
  factory Affine.skewX(double k) => Affine(1, 0, k, 1, 0, 0);

  /// Clockwise in view space (y down).
  factory Affine.rotationAbout(Offset p, double degrees) {
    final r = degrees * math.pi / 180, cs = math.cos(r), sn = math.sin(r);
    return Affine(cs, sn, -sn, cs, p.dx - (cs * p.dx - sn * p.dy), p.dy - (sn * p.dx + cs * p.dy));
  }

  Offset apply(Offset p) => Offset(a * p.dx + c * p.dy + e, b * p.dx + d * p.dy + f);

  /// This map first, then [o].
  Affine then(Affine o) => Affine(o.a * a + o.c * b, o.b * a + o.d * b, o.a * c + o.c * d, o.b * c + o.d * d, o.a * e + o.c * f + o.e, o.b * e + o.d * f + o.f);
}

enum PathVerb { move, line, cubic, close }

typedef PathOp = (PathVerb, List<Offset>);

class PdfiumEditor {
  PdfiumEditor._(this._lib, this.doc, this._arenaAlloc);
  final pd.PDFium _lib;
  final pd.FPDF_DOCUMENT doc;
  final Arena _arenaAlloc;

  Uint8List? latinFontBytes;
  Uint8List? latinBoldFontBytes;
  Uint8List? arabicFontBytes;
  pd.FPDF_FONT? _latin, _latinBold, _arabicF, _helv;
  final _std = <String, pd.FPDF_FONT>{};

  /// Chooses the font for [text]: Arabic -> embedded Noto Naskh; serif/mono -> the standard Times/Courier faces
  /// (real bold/italic variants) when every character is WinAnsi-encodable; otherwise embedded Inter, with a
  /// synthetic slant for italics.
  ({pd.FPDF_FONT font, bool fakeItalic}) _pickFont(String text, {required String family, required bool bold, required bool italic}) {
    if (_arabicRe.hasMatch(text)) return (font: _check(_arabicFont), fakeItalic: false);
    if ((family == 'serif' || family == 'mono') && _winAnsi(text)) {
      final v = (bold ? 1 : 0) + (italic ? 2 : 0);
      final name = family == 'serif' ? const ['Times-Roman', 'Times-Bold', 'Times-Italic', 'Times-BoldItalic'][v] : const ['Courier', 'Courier-Bold', 'Courier-Oblique', 'Courier-BoldOblique'][v];
      return (font: _check(_std.putIfAbsent(name, () => _lib.FPDFText_LoadStandardFont(doc, _bytes(name)))), fakeItalic: false);
    }
    return (font: _check(bold ? (_latinBold ??= _loadTtf(latinBoldFontBytes ?? latinFontBytes)) : _latinFont), fakeItalic: italic);
  }

  static final _arabicRe = RegExp('[؀-ۿݐ-ݿﭐ-﷿ﹰ-﻿]');

  static pd.FPDF_FONT _check(pd.FPDF_FONT f) => f == ffi.nullptr ? throw const PaperlyFailure(FailureKind.processingFailed, detail: 'font') : f;

  /// Latin-1 plus the WinAnsi extras in 0x80-0x9F (euro, quotes, dashes, bullet, trademark, ...).
  static final _winAnsiExtras = '€‚ƒ„…†‡ˆ‰Š‹ŒŽ‘’“”•–—˜™š›œžŸ'.runes.toSet();
  static bool _winAnsi(String s) => s.runes.every((r) => r < 0x80 || (r >= 0xA0 && r <= 0xFF) || _winAnsiExtras.contains(r));

  ({double size, int argb, String name, FontTraits traits}) _textStyle(pd.FPDF_PAGEOBJECT obj) {
    final size = _arenaAlloc<ffi.Float>(1);
    _lib.FPDFTextObj_GetFontSize(obj, size);
    final rgba = _arenaAlloc<ffi.UnsignedInt>(4);
    _lib.FPDFPageObj_GetFillColor(obj, rgba, rgba + 1, rgba + 2, rgba + 3);
    final argb = (rgba[3] << 24) | (rgba[0] << 16) | (rgba[1] << 8) | rgba[2];
    final font = _lib.FPDFTextObj_GetFont(obj);
    if (font == ffi.nullptr) return (size: size.value, argb: argb, name: '', traits: const FontTraits('sans', false, false));
    var name = '';
    final len = _lib.FPDFFont_GetBaseFontName(font, ffi.nullptr, 0);
    if (len > 1) {
      final buf = _arenaAlloc<ffi.Char>(len);
      _lib.FPDFFont_GetBaseFontName(font, buf, len);
      name = buf.cast<Utf8>().toDartString();
    }
    final angle = _arenaAlloc<ffi.Int>(1)..value = 0;
    _lib.FPDFFont_GetItalicAngle(font, angle);
    final traits = fontTraits(name, weight: _lib.FPDFFont_GetWeight(font), italicAngle: angle.value, flags: _lib.FPDFFont_GetFlags(font));
    return (size: size.value, argb: argb, name: name.replaceFirst(_subsetPrefix, ''), traits: traits);
  }

  Affine _matrix(pd.FPDF_PAGEOBJECT obj) {
    final m = _arenaAlloc<pd.FS_MATRIX>(1);
    _lib.FPDFPageObj_GetMatrix(obj, m);
    return Affine(m.ref.a, m.ref.b, m.ref.c, m.ref.d, m.ref.e, m.ref.f);
  }

  void _setMatrix(pd.FPDF_PAGEOBJECT obj, Affine a) {
    final m = _arenaAlloc<pd.FS_MATRIX>(1);
    m.ref
      ..a = a.a
      ..b = a.b
      ..c = a.c
      ..d = a.d
      ..e = a.e
      ..f = a.f;
    _lib.FPDFPageObj_SetMatrix(obj, m);
  }

  int get pageCount => _lib.FPDF_GetPageCount(doc);

  pd.FPDF_WIDESTRING _wide(String s) {
    final units = s.codeUnits;
    final p = _arenaAlloc<pd.FPDF_WCHAR>(units.length + 1);
    final l = p.cast<ffi.Uint16>().asTypedList(units.length + 1);
    l.setAll(0, units);
    l[units.length] = 0;
    return p;
  }

  String _objText(pd.FPDF_PAGEOBJECT obj, pd.FPDF_TEXTPAGE textPage) {
    final len = _lib.FPDFTextObj_GetText(obj, textPage, ffi.nullptr, 0);
    if (len <= 2) return '';
    final buf = _arenaAlloc<pd.FPDF_WCHAR>(len ~/ 2);
    _lib.FPDFTextObj_GetText(obj, textPage, buf, len);
    return String.fromCharCodes(buf.cast<ffi.Uint16>().asTypedList(len ~/ 2 - 1));
  }

  pd.FPDF_BYTESTRING _bytes(String s) => s.toNativeUtf8(allocator: _arenaAlloc).cast();

  pd.FPDF_FONT _loadTtf(Uint8List? bytes) {
    if (bytes == null) return ffi.nullptr;
    final p = _arenaAlloc<ffi.Uint8>(bytes.length);
    p.asTypedList(bytes.length).setAll(0, bytes);
    return _lib.FPDFText_LoadFont(doc, p, bytes.length, pd.FPDF_FONT_TRUETYPE, 1);
  }

  pd.FPDF_FONT get _latinFont => _latin ??= _loadTtf(latinFontBytes);
  pd.FPDF_FONT get _arabicFont => _arabicF ??= _loadTtf(arabicFontBytes);
  pd.FPDF_FONT get _helvetica => _helv ??= _lib.FPDFText_LoadStandardFont(doc, _bytes('Helvetica'));

  void _closeFonts() {
    for (final f in [_latin, _latinBold, _arabicF, _helv, ..._std.values]) {
      if (f != null && f != ffi.nullptr) _lib.FPDFFont_Close(f);
    }
    for (final x in _templates) {
      _lib.FPDF_CloseXObject(x);
    }
    for (final d in _extraDocs) {
      _lib.FPDF_CloseDocument(d);
    }
  }

  final _templates = <pd.FPDF_XOBJECT>[];
  final _extraDocs = <pd.FPDF_DOCUMENT>[];

  /// Page [page] of another PDF ([pdf] bytes) as a reusable template for [PdfiumPage.insertTemplateBehind].
  PdfTemplate? pageTemplate(Uint8List pdf, {int page = 0, String? password}) {
    final buf = _arenaAlloc<ffi.Uint8>(pdf.length);
    buf.asTypedList(pdf.length).setAll(0, pdf);
    final src = _lib.FPDF_LoadMemDocument(buf.cast(), pdf.length, password == null ? ffi.nullptr : password.toNativeUtf8(allocator: _arenaAlloc).cast());
    if (src == ffi.nullptr) return null;
    _extraDocs.add(src);
    final p = _lib.FPDF_LoadPage(src, page);
    if (p == ffi.nullptr) return null;
    final w = _lib.FPDF_GetPageWidthF(p), h = _lib.FPDF_GetPageHeightF(p);
    _lib.FPDF_ClosePage(p);
    final x = _lib.FPDF_NewXObjectFromPage(doc, src, page);
    if (x == ffi.nullptr) return null;
    _templates.add(x);
    return PdfTemplate(x.address, w, h);
  }

  Rect _bounds(pd.FPDF_PAGEOBJECT obj) {
    final l = _arenaAlloc<ffi.Float>(4);
    _lib.FPDFPageObj_GetBounds(obj, l, l + 1, l + 2, l + 3);
    return Rect.fromLTRB(l[0], l[1], l[2], l[3]); // note: top < bottom in PDF space (y up)
  }

  void _setRect(pd.FPDF_ANNOTATION a, Rect r) {
    final p = _arenaAlloc<pd.FS_RECTF>(1);
    p.ref
      ..left = r.left
      ..bottom = r.top
      ..right = r.right
      ..top = r.bottom;
    _lib.FPDFAnnot_SetRect(a, p);
  }

  void _setBorderWidth(pd.FPDF_ANNOTATION a, double w) {
    _lib.FPDFAnnot_SetBorder(a, 0, 0, w);
  }

  /// Loads page [index] (0-based), runs [f], regenerates the content stream if changed, closes the page.
  T withPage<T>(int index, T Function(PdfiumPage page) f) {
    final page = _lib.FPDF_LoadPage(doc, index);
    if (page == ffi.nullptr) throw const PaperlyFailure(FailureKind.corruptPdf, detail: 'page');
    try {
      final w = _lib.FPDF_GetPageWidthF(page), h = _lib.FPDF_GetPageHeightF(page);
      final rot = _lib.FPDFPage_GetRotation(page) % 4;
      // FPDF_GetPageWidthF reports the rotated size; convert back to unrotated.
      final (uw, uh) = rot.isOdd ? (h, w) : (w, h);
      final box = _arenaAlloc<ffi.Float>(4);
      final hasBox = _lib.FPDFPage_GetCropBox(page, box, box + 1, box + 2, box + 3) != 0 || _lib.FPDFPage_GetMediaBox(page, box, box + 1, box + 2, box + 3) != 0;
      final origin = hasBox ? Offset(box[0] < box[2] ? box[0] : box[2], box[1] < box[3] ? box[1] : box[3]) : Offset.zero;
      final p = PdfiumPage._(this, page, uw, uh, rot, origin);
      final r = f(p);
      if (p.dirty) _lib.FPDFPage_GenerateContent(page);
      return r;
    } finally {
      _lib.FPDF_ClosePage(page);
    }
  }
}

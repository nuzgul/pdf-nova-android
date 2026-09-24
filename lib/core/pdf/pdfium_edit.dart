import 'dart:ffi' as ffi;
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

  /// Text written left-to-right in the *displayed* page with its baseline at view point ([x], [baseline]).
  /// [font]: 'sans' (Inter, embedded) | 'serif' (Times) | 'mono' (Courier) | 'arabic' (Noto Naskh, embedded).
  void addViewText(String text, double x, double baseline, double size, int argb, {String font = 'sans', bool bold = false, bool italic = false}) {
    if (text.isEmpty) return;
    final lib = _e._lib;
    final f = _e._fontFor(font, bold);
    if (f == ffi.nullptr) throw const PaperlyFailure(FailureKind.processingFailed, detail: 'font');
    final obj = lib.FPDFPageObj_CreateTextObj(_e.doc, f, size);
    lib.FPDFText_SetText(obj, _e._wide(text));
    lib.FPDFPageObj_SetFillColor(obj, (argb >> 16) & 0xff, (argb >> 8) & 0xff, argb & 0xff, (argb >> 24) & 0xff);
    if (italic) lib.FPDFPageObj_Transform(obj, 1, 0, .21, 1, 0, 0); // synthetic oblique
    final o = fromView(x, baseline);
    switch (rotation) {
      case 1:
        lib.FPDFPageObj_Transform(obj, 0, 1, -1, 0, o.dx, o.dy);
      case 2:
        lib.FPDFPageObj_Transform(obj, -1, 0, 0, -1, o.dx, o.dy);
      case 3:
        lib.FPDFPageObj_Transform(obj, 0, -1, 1, 0, o.dx, o.dy);
      default:
        lib.FPDFPageObj_Transform(obj, 1, 0, 0, 1, o.dx, o.dy);
    }
    lib.FPDFPage_InsertObject(handle, obj);
    dirty = true;
  }

  /// Invisible text stretched to exactly cover [box] (page space). Used for OCR text layers.
  void addInvisibleText(String text, Rect box, {required bool arabic}) {
    if (text.trim().isEmpty || box.width <= 0 || box.height <= 0) return;
    final lib = _e._lib;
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
  void addImage(Uint8List bgra, int w, int h, Rect r) {
    final lib = _e._lib;
    final buf = _e._arenaAlloc<ffi.Uint8>(bgra.length);
    buf.asTypedList(bgra.length).setAll(0, bgra);
    final bmp = lib.FPDFBitmap_CreateEx(w, h, pd.FPDFBitmap_BGRA, buf.cast(), w * 4);
    final obj = lib.FPDFPageObj_NewImageObj(_e.doc);
    final pages = _e._arenaAlloc<pd.FPDF_PAGE>(1)..value = handle;
    lib.FPDFImageObj_SetBitmap(pages, 1, obj, bmp);
    lib.FPDFBitmap_Destroy(bmp);
    final m = _e._arenaAlloc<pd.FS_MATRIX>(1);
    m.ref
      ..a = r.width
      ..b = 0
      ..c = 0
      ..d = r.height
      ..e = r.left
      ..f = r.top;
    lib.FPDFPageObj_SetMatrix(obj, m);
    lib.FPDFPage_InsertObject(handle, obj);
    dirty = true;
  }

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

  /// Text objects on the page with their page-space bounds (for the text editor).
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
        final size = _e._arenaAlloc<ffi.Float>(1);
        lib.FPDFTextObj_GetFontSize(obj, size);
        out.add(PdfTextObject(i, text, _e._bounds(obj), size.value));
      }
      return out;
    } finally {
      lib.FPDFText_ClosePage(textPage);
    }
  }

  /// Replaces the text of object #[index] (edit existing text).
  /// If [newText] only reuses characters the object already shows, the original (often subset) font is
  /// kept. Otherwise those glyphs may be missing from the subset, so the text is redrawn in an embedded
  /// full font with the same matrix, size and colour, appended as a new object — and this returns true:
  /// the caller must then remove the original object (after all index-based edits on the page).
  bool replaceText(int index, String newText) {
    final lib = _e._lib;
    final obj = lib.FPDFPage_GetObject(handle, index);
    if (obj == ffi.nullptr || lib.FPDFPageObj_GetType(obj) != pd.FPDF_PAGEOBJ_TEXT) return false;
    final textPage = lib.FPDFText_LoadPage(handle);
    final old = _e._objText(obj, textPage).runes.toSet();
    lib.FPDFText_ClosePage(textPage);
    dirty = true;
    if (newText.runes.every((r) => r == 0x20 || old.contains(r)) && lib.FPDFText_SetText(obj, _e._wide(newText)) != 0) return false;
    final m = _e._arenaAlloc<pd.FS_MATRIX>(1);
    lib.FPDFPageObj_GetMatrix(obj, m);
    final size = _e._arenaAlloc<ffi.Float>(1);
    lib.FPDFTextObj_GetFontSize(obj, size);
    final rgba = _e._arenaAlloc<ffi.UnsignedInt>(4);
    lib.FPDFPageObj_GetFillColor(obj, rgba, rgba + 1, rgba + 2, rgba + 3);
    final font = _e._fontFor(RegExp('[؀-ۿ]').hasMatch(newText) ? 'arabic' : 'sans', false);
    if (font == ffi.nullptr) throw const PaperlyFailure(FailureKind.processingFailed, detail: 'font');
    final n = lib.FPDFPageObj_CreateTextObj(_e.doc, font, size.value);
    lib.FPDFText_SetText(n, _e._wide(newText));
    lib.FPDFPageObj_SetFillColor(n, rgba[0], rgba[1], rgba[2], rgba[3]);
    lib.FPDFPageObj_SetMatrix(n, m);
    lib.FPDFPage_InsertObject(handle, n);
    return true;
  }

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
  const PdfTextObject(this.index, this.text, this.bounds, this.fontSize);
  final int index;
  final String text;
  final Rect bounds; // page space
  final double fontSize;
}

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

  pd.FPDF_FONT _fontFor(String kind, bool bold) => switch (kind) {
        'serif' => _std.putIfAbsent(bold ? 'Times-Bold' : 'Times-Roman', () => _lib.FPDFText_LoadStandardFont(doc, _bytes(bold ? 'Times-Bold' : 'Times-Roman'))),
        'mono' => _std.putIfAbsent(bold ? 'Courier-Bold' : 'Courier', () => _lib.FPDFText_LoadStandardFont(doc, _bytes(bold ? 'Courier-Bold' : 'Courier'))),
        'arabic' => _arabicFont,
        _ => bold ? (_latinBold ??= _loadTtf(latinBoldFontBytes ?? latinFontBytes)) : _latinFont,
      };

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

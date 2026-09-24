import 'dart:io';
import 'dart:isolate';
import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui';

import 'package:flutter/services.dart' show rootBundle;
import 'package:image/image.dart' as img;
import 'package:pdfium_dart/pdfium_dart.dart' as pd;
import 'package:uuid/uuid.dart';

import '../../core/pdf/pdfium_edit.dart';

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
  });
  final Rect box;
  final String text;
  final double size;
  final int color;
  final FontKind font;
  final bool bold, italic, underline, strike;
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
  );

  TextItem copy({Rect? box, String? text, double? size, int? color, FontKind? font, bool? bold, bool? italic, bool? underline, bool? strike, TextAlignKind? align, double? rotation}) => TextItem(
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
  );
}

class ImageItem extends EditItem {
  ImageItem({super.id, required super.page, required this.box, required this.path, this.rotation = 0, this.isSignature = false});
  final Rect box;
  final String path; // PNG/JPEG in the private work dir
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
  ImageItem _with({Rect? box, double? rotation, String? id}) =>
      ImageItem(id: id ?? this.id, page: page, box: box ?? this.box, path: path, rotation: rotation ?? this.rotation, isSignature: isSignature);
  @override
  ImageItem moved(Offset d) => _with(box: box.shift(d));
  @override
  ImageItem resized(Rect r) => _with(box: r);
  @override
  ImageItem rotatedTo(double degrees) => _with(rotation: degrees);
  @override
  ImageItem cloned() => ImageItem(page: page, box: box.shift(_cloneShift), path: path, rotation: rotation, isSignature: isSignature);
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
class WhiteoutItem extends EditItem {
  WhiteoutItem({super.id, required super.page, required this.box, this.color = 0xFFFFFFFF});
  final Rect box;
  final int color;
  @override
  Rect get bounds => box;
  @override
  bool get canResize => true;
  @override
  WhiteoutItem moved(Offset d) => WhiteoutItem(id: id, page: page, box: box.shift(d), color: color);
  @override
  WhiteoutItem resized(Rect r) => WhiteoutItem(id: id, page: page, box: r, color: color);
  @override
  WhiteoutItem cloned() => WhiteoutItem(page: page, box: box.shift(_cloneShift), color: color);
}

/// Style of a text object already in the PDF (read through PDFium), reused when its text is replaced.
class SourceTextStyle {
  const SourceTextStyle({this.size = 12, this.color = 0xFF000000, this.font = FontKind.sans, this.bold = false, this.italic = false, this.fontName = ''});
  final double size; // effective size in points (font size × matrix scale)
  final int color;
  final FontKind font;
  final bool bold, italic;
  final String fontName; // e.g. "TimesNewRomanPS-BoldMT" (subset prefix removed)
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
  });
  final int index; // PDFium object index on the page
  final Rect original; // view rect before editing
  final String originalText;
  final SourceTextStyle style;
  final Offset delta;
  final String? text; // null = unchanged
  final bool deleted;

  @override
  Rect get bounds => original.shift(delta);
  @override
  TextObjectEdit moved(Offset d) => copy(delta: delta + d);
  @override
  TextObjectEdit cloned() => this; // an existing PDF object can't be duplicated by index

  TextObjectEdit copy({Offset? delta, String? Function()? text, bool? deleted}) => TextObjectEdit(
    id: id,
    page: page,
    index: index,
    original: original,
    originalText: originalText,
    style: style,
    delta: delta ?? this.delta,
    text: text == null ? this.text : text(),
    deleted: deleted ?? this.deleted,
  );
}

const _cloneShift = Offset(12, 12);

int withOpacity(int argb, double opacity) => (argb & 0x00FFFFFF) | (((argb >>> 24) * opacity.clamp(0, 1)).round() << 24);

double normalizeDegrees(double d) => ((d % 360) + 360) % 360;

/// Undo/redo over immutable item lists. A drag, resize, rotate or slider scrub is one step:
/// [beginGesture] snapshots once, [live] updates without recording, [endGesture] commits if anything changed.
class EditHistory {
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
  void live(List<EditItem> next) => _gestureBase == null ? set(next) : items = next;
  void liveReplace(EditItem i) => live(_replaced(i));
  void endGesture() {
    final base = _gestureBase;
    _gestureBase = null;
    if (base != null && !identical(base, items)) _commit(base);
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

/// The rotation handle sits [gap] above the top edge (in the item's own frame).
Offset rotateHandlePoint(Rect box, double degrees, double gap) => rotateAround(Offset(box.center.dx, box.top - gap), box.center, degrees);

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

Future<({Uint8List bgra, int w, int h})> _decodeBgra(String path, int maxEdge) async {
  final bytes = await File(path).readAsBytes();
  return Isolate.run(() {
    var im = img.decodeImage(bytes)!;
    im = img.bakeOrientation(im);
    if (im.width > maxEdge || im.height > maxEdge) {
      im = im.width >= im.height ? img.copyResize(im, width: maxEdge) : img.copyResize(im, height: maxEdge);
    }
    final rgba = im.convert(numChannels: 4);
    return (bgra: Uint8List.fromList(rgba.getBytes(order: img.ChannelOrder.bgra)), w: rgba.width, h: rgba.height);
  });
}

/// Writes every item (new content and edits of existing text objects) into a copy of the PDF in one PDFium session.
Future<Uint8List> applyEdits(String path, List<EditItem> items, {String? password}) async {
  // Decode images up front (off the UI isolate); PDFium work then runs synchronously.
  final images = <String, ({Uint8List bgra, int w, int h})>{};
  for (final i in items.whereType<ImageItem>()) {
    images[i.id] = await _decodeBgra(i.path, 2000);
  }
  final latin = (await rootBundle.load('assets/fonts/Inter-Regular.ttf')).buffer.asUint8List();
  final latinBold = (await rootBundle.load('assets/fonts/Inter-Bold.ttf')).buffer.asUint8List();
  final arabic = (await rootBundle.load('assets/fonts/NotoNaskhArabic-Regular.ttf')).buffer.asUint8List();
  final objectEdits = [for (final e in items.whereType<TextObjectEdit>()) (page: e.page, index: e.index, delta: e.delta, text: e.text, delete: e.deleted)];
  final newItems = items.where((i) => i is! TextObjectEdit).toList();
  final pages = {...newItems.map((i) => i.page), ...objectEdits.map((e) => e.page)};

  return pdfiumEdit(path, password: password, (e) {
    e
      ..latinFontBytes = latin
      ..latinBoldFontBytes = latinBold
      ..arabicFontBytes = arabic;
    for (final pageIndex in pages) {
      e.withPage(pageIndex, (p) {
        // 1. Existing objects: move, then replace (new objects are appended so indices stay valid),
        //    removals last in descending order.
        final edits = objectEdits.where((o) => o.page == pageIndex).toList();
        final remove = <int>{for (final o in edits.where((o) => o.delete)) o.index};
        for (final o in edits.where((o) => !o.delete)) {
          if (o.delta != Offset.zero) {
            final a = p.fromView(0, 0), b = p.fromView(o.delta.dx, o.delta.dy);
            p.moveObject(o.index, b.dx - a.dx, b.dy - a.dy);
          }
          if (o.text != null && p.replaceText(o.index, o.text!)) remove.add(o.index);
        }
        for (final i in remove.toList()..sort((a, b) => b.compareTo(a))) {
          p.removeObject(i);
        }
        // 2. New content, in z-order.
        for (final item in newItems.where((i) => i.page == pageIndex)) {
          switch (item) {
            case WhiteoutItem():
              p.addRect(p.rectFromView(item.box), item.color);
            case TextItem():
              _writeText(p, item);
            case ImageItem():
              final im = images[item.id]!;
              p.addViewImage(im.bgra, im.w, im.h, item.box, rotation: item.rotation);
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
            case TextObjectEdit():
              break; // handled above
          }
        }
      });
    }
  });
}

/// Approximate advance width of [line] at [size] (preview and export use the same estimate for alignment).
double approxTextWidth(String line, double size, FontKind font) => line.length * size * (font == FontKind.mono ? .6 : .52);

void _writeText(PdfiumPage p, TextItem item) {
  final lines = item.text.split('\n');
  final lineH = item.size * 1.25;
  final pad = item.border ? item.size * .5 : 0.0;
  final pivot = item.box.center;
  for (final (n, line) in lines.indexed) {
    final w = approxTextWidth(line, item.size, item.font);
    final x = switch (item.align) {
      TextAlignKind.left => item.box.left + pad,
      TextAlignKind.center => item.box.center.dx - w / 2,
      TextAlignKind.right => item.box.right - w - pad,
    };
    final baseline = item.box.top + pad + item.size * .9 + n * lineH;
    p.addViewText(line, x, baseline, item.size, item.color, font: item.font.name, bold: item.bold, italic: item.italic, rotation: item.rotation, pivot: pivot);
    if (item.underline || item.strike) {
      final y = item.underline ? baseline + item.size * .12 : baseline - item.size * .3;
      p.addViewPath(rectOutline(Rect.fromLTWH(x, y, w, item.size * .07), pivot, item.rotation), fillArgb: item.color);
    }
  }
  if (item.border) p.addViewPath(rectOutline(item.box, pivot, item.rotation), strokeArgb: item.color, strokeWidth: 2.4);
}

/// Existing text objects on [page] with view-space rects and style. Top-level on purpose: the closure sent to
/// the PDFium worker must capture only sendable values (a closure built inside a State method drags `this`).
Future<List<({int index, String text, Rect viewRect, SourceTextStyle style})>> readTextObjects(String path, int page, {String? password}) {
  return pdfiumRead(
    path,
    password: password,
    (e) => e.withPage(
      page,
      (p) => [
        for (final o in p.textObjects())
          (
            index: o.index,
            text: o.text,
            viewRect: p.rectToView(o.bounds),
            style: SourceTextStyle(size: o.effectiveSize, color: o.argb, font: FontKind.values.byName(o.traits.family), bold: o.traits.bold, italic: o.traits.italic, fontName: o.fontName),
          ),
      ],
    ),
  );
}

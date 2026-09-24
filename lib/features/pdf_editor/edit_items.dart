import 'dart:io';
import 'dart:isolate';
import 'dart:typed_data';
import 'dart:ui';

import 'package:flutter/services.dart' show rootBundle;
import 'package:image/image.dart' as img;
import 'package:pdfium_dart/pdfium_dart.dart' as pd;
import 'package:uuid/uuid.dart';

import '../../core/pdf/pdfium_edit.dart';

/// All geometry is in *view points* of a page: the page as displayed (rotation applied), top-left origin.
sealed class EditItem {
  EditItem({String? id, required this.page}) : id = id ?? const Uuid().v4();
  final String id;
  final int page; // 0-based
  Rect get bounds;
  EditItem moved(Offset d);
  EditItem resized(Rect r) => this;
}

enum FontKind { sans, serif, mono }

enum TextAlignKind { left, center, right }

class TextItem extends EditItem {
  TextItem({super.id, required super.page, required this.box, required this.text, this.size = 14, this.color = 0xFF171B26, this.font = FontKind.sans, this.bold = false, this.italic = false, this.underline = false, this.strike = false, this.align = TextAlignKind.left, this.border = false, this.replacesObject});
  final Rect box;
  final String text;
  final double size;
  final int color;
  final FontKind font;
  final bool bold, italic, underline, strike;
  final TextAlignKind align;
  final bool border; // stamps
  final int? replacesObject; // index of an existing text object this item replaces (Edit Text)

  @override
  Rect get bounds => box;
  @override
  TextItem moved(Offset d) => copy(box: box.shift(d));
  @override
  TextItem resized(Rect r) => copy(box: r);

  TextItem copy({Rect? box, String? text, double? size, int? color, FontKind? font, bool? bold, bool? italic, bool? underline, bool? strike, TextAlignKind? align}) => TextItem(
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
        replacesObject: replacesObject,
      );
}

class ImageItem extends EditItem {
  ImageItem({super.id, required super.page, required this.box, required this.path, this.turns = 0, this.isSignature = false});
  final Rect box;
  final String path; // PNG/JPEG in the private work dir
  final int turns;
  final bool isSignature;
  @override
  Rect get bounds => box;
  @override
  ImageItem moved(Offset d) => ImageItem(id: id, page: page, box: box.shift(d), path: path, turns: turns, isSignature: isSignature);
  @override
  ImageItem resized(Rect r) => ImageItem(id: id, page: page, box: r, path: path, turns: turns, isSignature: isSignature);
  ImageItem rotated() => ImageItem(id: id, page: page, box: Rect.fromCenter(center: box.center, width: box.height, height: box.width), path: path, turns: (turns + 1) % 4, isSignature: isSignature);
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
  InkItem moved(Offset d) => InkItem(id: id, page: page, strokes: [for (final s in strokes) [for (final p in s) p + d]], color: color, width: width, highlighter: highlighter);
}

enum ShapeKind { rect, circle, line, arrow }

class ShapeItem extends EditItem {
  ShapeItem({super.id, required super.page, required this.kind, required this.a, required this.b, this.color = 0xFFDC2626, this.width = 2.5});
  final ShapeKind kind;
  final Offset a, b; // drag start/end
  final int color;
  final double width;
  @override
  Rect get bounds => Rect.fromPoints(a, b);
  @override
  ShapeItem moved(Offset d) => ShapeItem(id: id, page: page, kind: kind, a: a + d, b: b + d, color: color, width: width);
  @override
  ShapeItem resized(Rect r) => ShapeItem(id: id, page: page, kind: kind, a: r.topLeft, b: r.bottomRight, color: color, width: width);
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
}

/// Opaque cover (visual only — NOT redaction; the text underneath still exists).
class WhiteoutItem extends EditItem {
  WhiteoutItem({super.id, required super.page, required this.box, this.color = 0xFFFFFFFF});
  final Rect box;
  final int color;
  @override
  Rect get bounds => box;
  @override
  WhiteoutItem moved(Offset d) => WhiteoutItem(id: id, page: page, box: box.shift(d), color: color);
  @override
  WhiteoutItem resized(Rect r) => WhiteoutItem(id: id, page: page, box: r, color: color);
}

/// Existing PDF text object operations (Edit Text tab).
class ObjectEdit {
  const ObjectEdit({required this.page, required this.index, this.newText, this.delta = Offset.zero, this.delete = false});
  final int page;
  final int index;
  final String? newText;
  final Offset delta; // view points
  final bool delete;
}

/// Undo/redo over immutable item lists.
class EditHistory {
  final _undo = <List<EditItem>>[];
  final _redo = <List<EditItem>>[];
  List<EditItem> items = const [];

  bool get canUndo => _undo.isNotEmpty;
  bool get canRedo => _redo.isNotEmpty;

  void set(List<EditItem> next) {
    _undo.add(items);
    if (_undo.length > 100) _undo.removeAt(0);
    _redo.clear();
    items = next;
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

  void add(EditItem i) => set([...items, i]);
  void replace(EditItem i) => set([for (final x in items) x.id == i.id ? i : x]);
  void remove(String id) => set(items.where((x) => x.id != id).toList());
}

Future<({Uint8List bgra, int w, int h})> _decodeBgra(String path, int turns, int maxEdge) async {
  final bytes = await File(path).readAsBytes();
  return Isolate.run(() {
    var im = img.decodeImage(bytes)!;
    im = img.bakeOrientation(im);
    if (turns % 4 != 0) im = img.copyRotate(im, angle: 90 * (turns % 4));
    if (im.width > maxEdge || im.height > maxEdge) {
      im = im.width >= im.height ? img.copyResize(im, width: maxEdge) : img.copyResize(im, height: maxEdge);
    }
    final rgba = im.convert(numChannels: 4);
    return (bgra: Uint8List.fromList(rgba.getBytes(order: img.ChannelOrder.bgra)), w: rgba.width, h: rgba.height);
  });
}

/// Writes every item (and existing-object edits) into a copy of the PDF in one PDFium session.
Future<Uint8List> applyEdits(String path, List<EditItem> items, {List<ObjectEdit> objectEdits = const [], String? password}) async {
  // Decode images up front (off the UI isolate); PDFium work then runs synchronously.
  final images = <String, ({Uint8List bgra, int w, int h})>{};
  for (final i in items.whereType<ImageItem>()) {
    images[i.id] = await _decodeBgra(i.path, i.turns, 2000);
  }
  final latin = (await rootBundle.load('assets/fonts/Inter-Regular.ttf')).buffer.asUint8List();
  final latinBold = (await rootBundle.load('assets/fonts/Inter-Bold.ttf')).buffer.asUint8List();
  final arabic = (await rootBundle.load('assets/fonts/NotoNaskhArabic-Regular.ttf')).buffer.asUint8List();
  final pages = {...items.map((i) => i.page), ...objectEdits.map((e) => e.page)};

  return pdfiumEdit(path, password: password, (e) {
    final arabicRe = RegExp('[؀-ۿ]');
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
          if (o.newText != null && p.replaceText(o.index, o.newText!)) remove.add(o.index);
        }
        for (final i in remove.toList()..sort((a, b) => b.compareTo(a))) {
          p.removeObject(i);
        }
        // 2. New content, in z-order of creation.
        for (final item in items.where((i) => i.page == pageIndex)) {
          switch (item) {
            case WhiteoutItem():
              p.addRect(p.rectFromView(item.box), item.color);
            case TextItem():
              final lines = item.text.split('\n');
              final lineH = item.size * 1.25;
              for (final (n, line) in lines.indexed) {
                final isAr = arabicRe.hasMatch(line);
                final approxW = line.length * item.size * (item.font == FontKind.mono ? .6 : .52);
                final x = switch (item.align) {
                  TextAlignKind.left => item.box.left + (item.border ? item.size * .5 : 0),
                  TextAlignKind.center => item.box.center.dx - approxW / 2,
                  TextAlignKind.right => item.box.right - approxW - (item.border ? item.size * .5 : 0),
                };
                final baseline = item.box.top + (item.border ? item.size * .5 : 0) + item.size * .9 + n * lineH;
                p.addViewText(line, x, baseline, item.size, item.color, font: isAr ? 'arabic' : item.font.name, bold: item.bold, italic: item.italic);
                if (item.underline || item.strike) {
                  final y = item.underline ? baseline + item.size * .12 : baseline - item.size * .3;
                  p.addRect(p.rectFromView(Rect.fromLTWH(x, y, approxW, item.size * .07)), item.color);
                }
              }
              if (item.border) p.addShape(pd.FPDF_ANNOT_SQUARE, p.rectFromView(item.box), item.color, 2.4);
            case ImageItem():
              final im = images[item.id]!;
              // Page-space rect; rotated pages need the bitmap rotated opposite to the page rotation.
              p.addImage(im.bgra, im.w, im.h, p.rectFromView(item.box));
            case InkItem():
              p.addInk([for (final s in item.strokes) [for (final pt in s) p.fromView(pt.dx, pt.dy)]], item.highlighter ? (item.color & 0x00FFFFFF) | 0x66000000 : item.color, item.width);
            case ShapeItem():
              switch (item.kind) {
                case ShapeKind.rect:
                  p.addShape(pd.FPDF_ANNOT_SQUARE, p.rectFromView(Rect.fromPoints(item.a, item.b)), item.color, item.width);
                case ShapeKind.circle:
                  p.addShape(pd.FPDF_ANNOT_CIRCLE, p.rectFromView(Rect.fromPoints(item.a, item.b)), item.color, item.width);
                case ShapeKind.line:
                  p.addInk([
                    [p.fromView(item.a.dx, item.a.dy), p.fromView(item.b.dx, item.b.dy)],
                  ], item.color, item.width);
                case ShapeKind.arrow:
                  final head = arrowHead(item.a, item.b, 14 + item.width * 2);
                  p.addInk([
                    [p.fromView(item.a.dx, item.a.dy), p.fromView(item.b.dx, item.b.dy)],
                    [for (final pt in head) p.fromView(pt.dx, pt.dy)],
                  ], item.color, item.width);
              }
            case MarkupItem():
              p.addMarkup(switch (item.kind) {
                MarkupKind.highlight => pd.FPDF_ANNOT_HIGHLIGHT,
                MarkupKind.underline => pd.FPDF_ANNOT_UNDERLINE,
                MarkupKind.strikeout => pd.FPDF_ANNOT_STRIKEOUT,
              }, [for (final r in item.pageRects) r.shift(p.origin)], item.color); // pdfrx rects are relative to the page box
            case NoteItem():
              p.addShape(pd.FPDF_ANNOT_TEXT, p.rectFromView(item.bounds), item.color, 1, contents: item.text);
          }
        }
      });
    }
  });
}

/// Existing text objects on [page] with view-space rects. Top-level on purpose: the closure sent to the
/// PDFium worker must capture only sendable values (a closure built inside a State method drags `this`).
Future<List<({int index, String text, Rect viewRect, double fontSize})>> readTextObjects(String path, int page, {String? password}) {
  return pdfiumRead(path, password: password, (e) => e.withPage(page, (p) => [for (final o in p.textObjects()) (index: o.index, text: o.text, viewRect: p.rectToView(o.bounds), fontSize: o.fontSize)]));
}

/// Two short segments forming an arrow head at [b] (view points).
List<Offset> arrowHead(Offset a, Offset b, double len) {
  final d = b - a;
  final l = d.distance == 0 ? 1.0 : d.distance;
  final u = Offset(d.dx / l, d.dy / l);
  final n = Offset(-u.dy, u.dx);
  return [b - u * len + n * (len * .55), b, b - u * len - n * (len * .55)];
}

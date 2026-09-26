import 'dart:io';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:pdfrx/pdfrx.dart';

import '../../core/design_system/design_system.dart';
import '../../core/pdf/pdfium_edit.dart' show PathVerb, PathOp;
import '../../core/utilities/l10n_x.dart';
import 'edit_items.dart';

enum CanvasTool { select, text, pen, highlighterPen, highlight, underline, strikeout, note, shape, whiteout, stamp, editText }

/// Live style for new items.
class ToolStyle {
  const ToolStyle({this.color = 0xFF3525CD, this.fill = 0, this.width = 3, this.opacity = 1, this.fontSize = 14, this.font = FontKind.sans, this.stampText = 'APPROVED', this.shape = ShapeKind.rect});
  final int color;
  final int fill; // 0 = none
  final double width;
  final double opacity;
  final double fontSize;
  final FontKind font;
  final String stampText;
  final ShapeKind shape;
  ToolStyle copyWith({int? color, int? fill, double? width, double? opacity, double? fontSize, FontKind? font, String? stampText, ShapeKind? shape}) => ToolStyle(
    color: color ?? this.color,
    fill: fill ?? this.fill,
    width: width ?? this.width,
    opacity: opacity ?? this.opacity,
    fontSize: fontSize ?? this.fontSize,
    font: font ?? this.font,
    stampText: stampText ?? this.stampText,
    shape: shape ?? this.shape,
  );
}

/// A text object that already exists in the PDF, shown for "Edit existing text".
class ExistingText {
  const ExistingText(this.index, this.text, this.viewRect, this.style);
  final int index;
  final String text;
  final Rect viewRect;
  final SourceTextStyle style;
}

/// View-points rect → PDF page-space rect (y up, unrotated) for a pdfrx page.
Rect viewRectToPage(Rect r, PdfPage page) {
  final rot = page.rotation.index;
  final uw = rot.isOdd ? page.height : page.width, uh = rot.isOdd ? page.width : page.height;
  Offset f(double x, double y) => switch (rot) {
    1 => Offset(y, x),
    2 => Offset(uw - x, y),
    3 => Offset(uw - y, uh - x),
    _ => Offset(x, uh - y),
  };
  return Rect.fromPoints(f(r.left, r.top), f(r.right, r.bottom));
}

String fontFamilyFor(FontKind f) => switch (f) {
  FontKind.sans => 'Inter',
  FontKind.serif => 'serif',
  FontKind.mono => 'monospace',
};

/// What a drag on the canvas is doing.
enum _DragKind { move, resize, rotate, endA, endB, existing }

class _Drag {
  _Drag(this.kind, this.start, this.item, {this.handle});
  final _DragKind kind;
  final Offset start; // view point where the drag began
  final EditItem item; // item as it was when the drag began (absolute updates → no drift)
  final Handle? handle;
}

/// One page of the editor. Reads and writes [history] directly; every drag/resize/rotate is one undo step.
class PageEditCanvas extends StatefulWidget {
  const PageEditCanvas({
    super.key,
    required this.doc,
    required this.pageIndex,
    required this.history,
    required this.onChanged,
    required this.tool,
    required this.style,
    required this.onSelect,
    this.selectedId,
    this.onRequestText,
    this.existingText = const [],
    this.onTapExisting,
  });

  final PdfDocument doc;
  final int pageIndex;
  final EditHistory history;
  final VoidCallback onChanged; // host setState
  final CanvasTool tool;
  final ToolStyle style;
  final String? selectedId;
  final void Function(String?) onSelect;

  /// Asks the host for text (new text box / sticky note); returns null when cancelled.
  final Future<String?> Function({String? initial, bool note})? onRequestText;

  final List<ExistingText> existingText;
  final void Function(ExistingText)? onTapExisting;

  @override
  State<PageEditCanvas> createState() => _PageEditCanvasState();
}

class _PageEditCanvasState extends State<PageEditCanvas> {
  PdfPageText? _text;
  List<Offset>? _stroke;
  Offset? _dragStart, _dragNow;
  _Drag? _drag;
  double _k = 1; // screen px per view point (set in build)

  PdfPage get _page => widget.doc.pages[widget.pageIndex];
  EditHistory get _h => widget.history;

  /// This page's new content (text-object edits are drawn by the Edit Text overlay instead).
  List<EditItem> get _items => [
    for (final i in _h.items)
      if (i.page == widget.pageIndex && i is! TextObjectEdit) i,
  ];
  EditItem? get _selected => _items.where((i) => i.id == widget.selectedId).firstOrNull;
  Map<int, TextObjectEdit> get _objectEdits => {
    for (final e in _h.items.whereType<TextObjectEdit>())
      if (e.page == widget.pageIndex) e.index: e,
  };

  double get _touch => 22 / _k; // handle hit radius in view points
  double get _rotateGap => 30 / _k;

  @override
  void initState() {
    super.initState();
    _loadText();
  }

  @override
  void didUpdateWidget(PageEditCanvas old) {
    super.didUpdateWidget(old);
    if (old.pageIndex != widget.pageIndex) {
      _text = null;
      _loadText();
    }
  }

  Future<void> _loadText() async {
    try {
      final t = await _page.loadStructuredText();
      if (mounted) setState(() => _text = t);
    } catch (_) {
      // no text layer
    }
  }

  EditItem? _hit(Offset p) {
    for (final i in _items.reversed) {
      if (itemContains(i, p, tolerance: 6 / _k + 2)) return i;
    }
    return null;
  }

  ExistingText? _hitExisting(Offset p) => widget.tool == CanvasTool.editText
      ? widget.existingText.where((e) => !(_objectEdits[e.index]?.deleted ?? false) && e.viewRect.shift(_objectEdits[e.index]?.delta ?? Offset.zero).inflate(4).contains(p)).lastOrNull
      : null;

  void _add(EditItem item, {bool select = true}) {
    _h.add(item);
    widget.onChanged();
    if (select) widget.onSelect(item.id);
  }

  /// Character boxes under a drag rectangle, grouped into line rects (view + page space).
  (List<Rect>, List<Rect>) _textLinesIn(Rect sel) {
    final t = _text;
    if (t == null || t.charRects.isEmpty) return (const [], const []);
    final size = Size(_page.width, _page.height);
    final view = <Rect>[], pageR = <Rect>[];
    Rect? curV, curP;
    double? lineY;
    for (final pr in t.charRects) {
      if (pr.isEmpty) continue;
      final vr = pr.toRect(page: _page, scaledPageSize: size);
      if (!vr.overlaps(sel)) continue;
      final pageRect = Rect.fromLTRB(pr.left, pr.bottom, pr.right, pr.top);
      if (lineY != null && (vr.center.dy - lineY).abs() < vr.height * .6 && curV != null) {
        curV = curV.expandToInclude(vr);
        curP = curP!.expandToInclude(pageRect);
      } else {
        if (curV != null) {
          view.add(curV);
          pageR.add(curP!);
        }
        curV = vr;
        curP = pageRect;
        lineY = vr.center.dy;
      }
    }
    if (curV != null) {
      view.add(curV);
      pageR.add(curP!);
    }
    return (view, pageR);
  }

  Future<void> _tap(Offset p) async {
    final s = widget.style;
    // Objects win over tools: tapping an item selects it in every tool.
    final hit = _hit(p);
    if (hit != null) {
      widget.onSelect(hit.id);
      return;
    }
    final existing = _hitExisting(p);
    if (existing != null) {
      widget.onSelect(null);
      widget.onTapExisting?.call(existing);
      return;
    }
    if (widget.selectedId != null) {
      widget.onSelect(null); // first tap on empty page just deselects
      return;
    }
    switch (widget.tool) {
      case CanvasTool.text:
        final text = await widget.onRequestText?.call();
        if (text == null || text.trim().isEmpty) return;
        final lines = text.split('\n');
        final w = lines.map((l) => approxTextWidth(l, s.fontSize, s.font)).reduce(math.max) + 8;
        _add(
          TextItem(
            page: widget.pageIndex,
            box: Rect.fromLTWH(p.dx, p.dy, w.clamp(40, math.max(40, _page.width - p.dx)).toDouble(), lines.length * s.fontSize * 1.25 + 4),
            text: text,
            size: s.fontSize,
            color: s.color,
            font: s.font,
          ),
        );
      case CanvasTool.note:
        final text = await widget.onRequestText?.call(note: true);
        if (text == null || text.trim().isEmpty) return;
        _add(NoteItem(page: widget.pageIndex, at: p, text: text, color: s.color));
      case CanvasTool.stamp:
        final size = s.fontSize.clamp(14, 40).toDouble();
        final w = s.stampText.length * size * .68 + size;
        _add(
          TextItem(
            page: widget.pageIndex,
            box: Rect.fromCenter(center: p, width: w, height: size * 2),
            text: s.stampText,
            size: size,
            color: s.color,
            bold: true,
            border: true,
          ),
        );
      default:
        break;
    }
  }

  /// Handle under [p] for the selected item, if any.
  _Drag? _grabSelected(EditItem sel, Offset p) {
    if (sel is ShapeItem && sel.isSegment) {
      if ((p - sel.a).distance <= _touch) return _Drag(_DragKind.endA, p, sel);
      if ((p - sel.b).distance <= _touch) return _Drag(_DragKind.endB, p, sel);
    } else {
      if (sel.canRotate && (p - rotateHandlePoint(sel.bounds, sel.rotation, _rotateGap)).distance <= _touch) return _Drag(_DragKind.rotate, p, sel);
      final b = sel.bounds;
      // The middle of the item always moves it: on a phone a small item's handle areas overlap its whole body.
      final inMiddle = b.deflate(math.min(b.width, b.height) * .25).contains(rotateAround(p, b.center, -sel.rotation));
      if (sel.canResize && !inMiddle) {
        // The nearest handle wins (corners slightly preferred), never simply the first one in reach.
        Handle? best;
        var bestD = _touch;
        for (final h in Handle.values) {
          final d = (p - handlePoint(b, sel.rotation, h)).distance * (h.isCorner ? 1 : 1.15);
          if (d <= bestD) {
            best = h;
            bestD = d;
          }
        }
        if (best != null) return _Drag(_DragKind.resize, p, sel, handle: best);
      }
    }
    if (sel is! MarkupItem && itemContains(sel, p, tolerance: 6 / _k + 2)) return _Drag(_DragKind.move, p, sel);
    return null;
  }

  void _panStart(Offset p) {
    final sel = _selected;
    var drag = sel == null ? null : _grabSelected(sel, p);
    if (drag == null && widget.tool == CanvasTool.select) {
      final hit = _hit(p);
      if (hit != null && hit is! MarkupItem) {
        widget.onSelect(hit.id);
        drag = _Drag(_DragKind.move, p, hit);
      }
    }
    if (drag == null && widget.tool == CanvasTool.editText) {
      final e = _hitExisting(p);
      if (e != null) {
        final edit = _objectEdits[e.index] ?? TextObjectEdit(page: widget.pageIndex, index: e.index, original: e.viewRect, originalText: e.text, style: e.style);
        drag = _Drag(_DragKind.existing, p, edit);
      }
    }
    if (drag != null) {
      _drag = drag;
      _h.beginGesture();
      return;
    }
    if (sel != null) widget.onSelect(null);
    switch (widget.tool) {
      case CanvasTool.pen || CanvasTool.highlighterPen:
        setState(() => _stroke = [p]);
      case CanvasTool.select || CanvasTool.editText || CanvasTool.text || CanvasTool.note || CanvasTool.stamp:
        break;
      default:
        setState(() {
          _dragStart = p;
          _dragNow = p;
        });
    }
  }

  void _panUpdate(Offset p) {
    final d = _drag;
    if (d != null) {
      final it = d.item;
      final EditItem next = switch (d.kind) {
        _DragKind.move || _DragKind.existing => it.moved(p - d.start),
        _DragKind.rotate => it.rotatedTo(rotationFor(it.bounds.center, p)),
        _DragKind.endA => (it as ShapeItem).copy(a: p),
        _DragKind.endB => (it as ShapeItem).copy(b: p),
        _DragKind.resize => _resized(it, d.handle!, p),
      };
      _h.liveReplace(next);
      widget.onChanged();
      return;
    }
    if (_stroke != null) {
      setState(() => _stroke!.add(p));
    } else if (_dragStart != null) {
      setState(() => _dragNow = p);
    }
  }

  EditItem _resized(EditItem it, Handle h, Offset p) {
    final nb = resizeFrame(it.bounds, it.rotation, h, p, keepAspect: it.keepAspect, min: 8);
    // Text scales its font with corner drags; edge drags only change the frame.
    if (it is TextItem && h.isCorner && it.bounds.height > 0) return it.copy(box: nb, size: (it.size * nb.height / it.bounds.height).clamp(4, 200).toDouble());
    return it.resized(nb);
  }

  void _panEnd() {
    final s = widget.style;
    if (_drag != null) {
      _drag = null;
      _h.endGesture();
      widget.onChanged();
      return;
    }
    if (_stroke != null) {
      if (_stroke!.length > 1) {
        final hl = widget.tool == CanvasTool.highlighterPen;
        // Ink isn't auto-selected: the next stroke often starts on the previous one.
        _add(InkItem(page: widget.pageIndex, strokes: [_stroke!], color: s.color, width: hl ? math.max(s.width, 12) : s.width, highlighter: hl), select: false);
      }
      setState(() => _stroke = null);
      return;
    }
    final a = _dragStart, b = _dragNow;
    setState(() => _dragStart = _dragNow = null);
    if (a == null || b == null || (a - b).distance < 6) return;
    final r = Rect.fromPoints(a, b);
    switch (widget.tool) {
      case CanvasTool.highlight || CanvasTool.underline || CanvasTool.strikeout:
        final (view, pageR) = _textLinesIn(r);
        final kind = switch (widget.tool) {
          CanvasTool.underline => MarkupKind.underline,
          CanvasTool.strikeout => MarkupKind.strikeout,
          _ => MarkupKind.highlight,
        };
        // Scanned pages have no text boxes: fall back to the dragged area.
        _add(MarkupItem(page: widget.pageIndex, kind: kind, viewRects: view.isEmpty ? [r] : view, pageRects: pageR.isEmpty ? [viewRectToPage(r, _page)] : pageR, color: s.color), select: false);
      case CanvasTool.shape:
        final seg = s.shape == ShapeKind.line || s.shape == ShapeKind.arrow;
        _add(ShapeItem(page: widget.pageIndex, kind: s.shape, a: seg ? a : r.topLeft, b: seg ? b : r.bottomRight, color: s.color, fill: s.fill, width: s.width, opacity: s.opacity));
      case CanvasTool.whiteout:
        _add(WhiteoutItem(page: widget.pageIndex, box: r));
      default:
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.pc;
    final page = _page;
    final items = _items;
    final edits = _objectEdits;
    return Semantics(
      container: true,
      label: context.l10n.commonPageOf(widget.pageIndex + 1, widget.doc.pages.length),
      child: AspectRatio(
        aspectRatio: page.width / page.height,
        child: LayoutBuilder(
          builder: (context, box) {
            final k = _k = box.maxWidth / page.width;
            Offset toPt(Offset px) => px / k;
            Rect px(Rect r) => Rect.fromLTRB(r.left * k, r.top * k, r.right * k, r.bottom * k);
            return Stack(
              clipBehavior: Clip.none,
              children: [
                Positioned.fill(
                  child: DecoratedBox(
                    decoration: BoxDecoration(color: Colors.white, boxShadow: PShadow.modal(c)),
                    child: PdfPageView(document: widget.doc, pageNumber: widget.pageIndex + 1, maximumDpi: 220),
                  ),
                ),
                // existing text objects (Edit Text)
                if (widget.tool == CanvasTool.editText)
                  for (final e in widget.existingText)
                    if (!(edits[e.index]?.deleted ?? false)) _existingOverlay(e, edits[e.index], k, c),
                // new content, in z-order (what the export writes)
                for (final i in items) _itemWidget(i, k, px),
                for (final i in items.where((i) => i.id == widget.selectedId)) _selectionChrome(i, k, c),
                Positioned.fill(
                  child: IgnorePointer(
                    child: CustomPaint(
                      painter: _DraftPainter(
                        k: k,
                        brand: c.brand,
                        stroke: _stroke,
                        rect: _dragStart == null || _dragNow == null ? null : (_dragStart!, _dragNow!),
                        tool: widget.tool,
                        style: widget.style,
                      ),
                    ),
                  ),
                ),
                Positioned.fill(
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTapUp: (d) => _tap(toPt(d.localPosition)),
                    onPanStart: (d) => _panStart(toPt(d.localPosition)),
                    onPanUpdate: (d) => _panUpdate(toPt(d.localPosition)),
                    onPanEnd: (_) => _panEnd(),
                    onPanCancel: _panEnd,
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _existingOverlay(ExistingText e, TextObjectEdit? ed, double k, PaperlyColors c) {
    final r = e.viewRect.shift(ed?.delta ?? Offset.zero);
    final st = e.style;
    return Positioned(
      left: r.left * k - 2,
      top: r.top * k - 2,
      child: IgnorePointer(
        child: Container(
          constraints: BoxConstraints(minWidth: r.width * k + 4, minHeight: r.height * k + 4),
          decoration: BoxDecoration(
            color: ed?.text != null ? Colors.white : c.brand.withValues(alpha: .06),
            border: Border.all(
              color: c.brand.withValues(alpha: ed != null ? .9 : .35),
              width: ed != null ? 2 : 1,
            ),
            borderRadius: BorderRadius.circular(3),
          ),
          padding: const EdgeInsets.all(2),
          // Replaced text previews in the source style (family class, weight, slant, colour, effective size).
          child: ed?.text == null
              ? null
              : Text(
                  ed!.text!,
                  softWrap: false,
                  style: TextStyle(
                    fontFamily: fontFamilyFor(st.font),
                    fontSize: st.size * k,
                    height: 1.0,
                    color: Color(st.color | 0xFF000000),
                    fontWeight: st.bold ? FontWeight.w700 : FontWeight.w400,
                    fontStyle: st.italic ? FontStyle.italic : FontStyle.normal,
                  ),
                ),
        ),
      ),
    );
  }

  Widget _itemWidget(EditItem i, double k, Rect Function(Rect) px) {
    Widget rotated(Rect b, double deg, Widget child) {
      final r = px(b);
      return Positioned(
        left: r.left,
        top: r.top,
        width: r.width,
        height: r.height,
        child: IgnorePointer(
          child: Transform.rotate(angle: deg * math.pi / 180, child: child),
        ),
      );
    }

    return switch (i) {
      TextItem() => rotated(
        i.box,
        i.rotation,
        Container(
          padding: i.border ? EdgeInsets.all(i.size * .5 * k) : EdgeInsets.zero,
          decoration: i.border
              ? BoxDecoration(
                  border: Border.all(color: Color(i.color), width: 2.4 * k),
                )
              : null,
          child: Text(
            i.text,
            softWrap: false,
            overflow: TextOverflow.visible,
            textAlign: switch (i.align) {
              TextAlignKind.left => TextAlign.left,
              TextAlignKind.center => TextAlign.center,
              TextAlignKind.right => TextAlign.right,
            },
            style: TextStyle(
              fontFamily: fontFamilyFor(i.font),
              fontSize: i.size * k,
              height: 1.25,
              color: Color(i.color),
              fontWeight: i.bold ? FontWeight.w700 : FontWeight.w400,
              fontStyle: i.italic ? FontStyle.italic : FontStyle.normal,
              decoration: TextDecoration.combine([if (i.underline) TextDecoration.underline, if (i.strike) TextDecoration.lineThrough]),
              decorationColor: Color(i.color),
            ),
          ),
        ),
      ),
      ImageItem() => rotated(i.box, i.rotation, Image.file(File(i.path), fit: BoxFit.fill, gaplessPlayback: true)),
      _ => Positioned.fill(
        child: IgnorePointer(
          child: RepaintBoundary(child: CustomPaint(painter: _ItemPainter(i, k))),
        ),
      ),
    };
  }

  Widget _selectionChrome(EditItem i, double k, PaperlyColors c) {
    Widget dot(Offset view, {double size = 14, IconData? icon}) => Positioned(
      left: view.dx * k - size / 2,
      top: view.dy * k - size / 2,
      width: size,
      height: size,
      child: IgnorePointer(
        child: Container(
          decoration: BoxDecoration(
            color: icon == null ? Colors.white : c.brand,
            shape: BoxShape.circle,
            border: Border.all(color: c.brand, width: 2),
            boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: .15), blurRadius: 3)],
          ),
          child: icon == null ? null : Icon(icon, size: size * .6, color: Colors.white),
        ),
      ),
    );

    if (i is ShapeItem && i.isSegment) {
      return Positioned.fill(
        child: Stack(clipBehavior: Clip.none, children: [dot(i.a, size: 18), dot(i.b, size: 18)]),
      );
    }
    final b = i.bounds;
    final frame = Rect.fromLTRB(b.left * k - 3, b.top * k - 3, b.right * k + 3, b.bottom * k + 3);
    return Positioned.fill(
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned.fromRect(
            rect: frame,
            child: IgnorePointer(
              child: Transform.rotate(
                angle: i.rotation * math.pi / 180,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    border: Border.all(color: c.brand, width: 1.5),
                    borderRadius: BorderRadius.circular(3),
                  ),
                ),
              ),
            ),
          ),
          if (i.canRotate) ...[
            Positioned.fill(
              child: IgnorePointer(child: CustomPaint(painter: _StemPainter(handlePoint(b, i.rotation, Handle.top) * k, rotateHandlePoint(b, i.rotation, _rotateGap) * k, c.brand))),
            ),
            dot(rotateHandlePoint(b, i.rotation, _rotateGap), size: 24, icon: Icons.rotate_right_rounded),
          ],
          if (i.canResize)
            for (final h in Handle.values) dot(handlePoint(b, i.rotation, h), size: h.isCorner ? 16 : 12),
        ],
      ),
    );
  }
}

class _StemPainter extends CustomPainter {
  _StemPainter(this.a, this.b, this.color);
  final Offset a, b;
  final Color color;
  @override
  void paint(Canvas canvas, Size size) => canvas.drawLine(
    a,
    b,
    Paint()
      ..color = color
      ..strokeWidth = 1.5,
  );
  @override
  bool shouldRepaint(_StemPainter o) => o.a != a || o.b != b;
}

Path pathFromOps(List<PathOp> ops, double k) {
  final path = Path();
  for (final (verb, pts) in ops) {
    switch (verb) {
      case PathVerb.move:
        path.moveTo(pts[0].dx * k, pts[0].dy * k);
      case PathVerb.line:
        path.lineTo(pts[0].dx * k, pts[0].dy * k);
      case PathVerb.cubic:
        path.cubicTo(pts[0].dx * k, pts[0].dy * k, pts[1].dx * k, pts[1].dy * k, pts[2].dx * k, pts[2].dy * k);
      case PathVerb.close:
        path.close();
    }
  }
  return path;
}

void _polyline(Canvas canvas, List<Offset> pts, double k, Paint p) {
  if (pts.length < 2) return;
  final path = Path()..moveTo(pts.first.dx * k, pts.first.dy * k);
  for (final q in pts.skip(1)) {
    path.lineTo(q.dx * k, q.dy * k);
  }
  canvas.drawPath(path, p);
}

/// Paints one non-widget item; repaints only when that item changes.
class _ItemPainter extends CustomPainter {
  _ItemPainter(this.item, this.k);
  final EditItem item;
  final double k;

  @override
  void paint(Canvas canvas, Size size) {
    final i = item;
    switch (i) {
      case WhiteoutItem():
        canvas.drawRect(Rect.fromLTRB(i.box.left * k, i.box.top * k, i.box.right * k, i.box.bottom * k), Paint()..color = Color(i.color));
      case InkItem():
        final p = Paint()
          ..color = i.highlighter ? Color(i.color).withValues(alpha: .4) : Color(i.color)
          ..strokeWidth = i.width * k
          ..style = PaintingStyle.stroke
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round;
        for (final s in i.strokes) {
          _polyline(canvas, s, k, p);
        }
      case ShapeItem():
        paintShape(canvas, i, k);
      case MarkupItem():
        for (final r in i.viewRects) {
          final s = Rect.fromLTRB(r.left * k, r.top * k, r.right * k, r.bottom * k);
          switch (i.kind) {
            case MarkupKind.highlight:
              canvas.drawRect(s, Paint()..color = Color(i.color).withValues(alpha: .38));
            case MarkupKind.underline:
              canvas.drawRect(Rect.fromLTWH(s.left, s.bottom - 1.5 * k, s.width, 1.5 * k), Paint()..color = Color(i.color));
            case MarkupKind.strikeout:
              canvas.drawRect(Rect.fromLTWH(s.left, s.center.dy - .75 * k, s.width, 1.5 * k), Paint()..color = Color(i.color));
          }
        }
      case NoteItem():
        final c = Offset(i.at.dx * k, i.at.dy * k);
        canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromCenter(center: c, width: 22 * k, height: 22 * k), Radius.circular(4 * k)), Paint()..color = Color(i.color));
        canvas.drawRect(Rect.fromCenter(center: c, width: 12 * k, height: 2 * k), Paint()..color = Colors.white);
      case TextItem() || ImageItem() || TextObjectEdit():
        break;
    }
  }

  @override
  bool shouldRepaint(_ItemPainter old) => !identical(old.item, item) || old.k != k;
}

void paintShape(Canvas canvas, ShapeItem s, double k) {
  final path = pathFromOps(shapeOutline(s), k);
  final fill = s.fillArgb;
  if (fill != null) canvas.drawPath(path, Paint()..color = Color(fill));
  canvas.drawPath(
    path,
    Paint()
      ..color = Color(s.strokeArgb)
      ..strokeWidth = s.width * k
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round,
  );
}

/// In-progress stroke or drag rectangle.
class _DraftPainter extends CustomPainter {
  _DraftPainter({required this.k, required this.brand, this.stroke, this.rect, required this.tool, required this.style});
  final double k;
  final Color brand;
  final List<Offset>? stroke;
  final (Offset, Offset)? rect;
  final CanvasTool tool;
  final ToolStyle style;

  @override
  void paint(Canvas canvas, Size size) {
    final ds = stroke;
    if (ds != null) {
      final hl = tool == CanvasTool.highlighterPen;
      _polyline(
        canvas,
        ds,
        k,
        Paint()
          ..color = hl ? Color(style.color).withValues(alpha: .4) : Color(style.color)
          ..strokeWidth = (hl ? math.max(style.width, 12) : style.width) * k
          ..style = PaintingStyle.stroke
          ..strokeCap = StrokeCap.round,
      );
    }
    final dr = rect;
    if (dr == null) return;
    final (a, b) = dr;
    final s = Rect.fromPoints(a * k, b * k);
    final outline = Paint()
      ..color = brand
      ..style = PaintingStyle.stroke;
    switch (tool) {
      case CanvasTool.shape:
        final seg = style.shape == ShapeKind.line || style.shape == ShapeKind.arrow;
        final r = Rect.fromPoints(a, b);
        paintShape(
          canvas,
          ShapeItem(id: 'draft', page: 0, kind: style.shape, a: seg ? a : r.topLeft, b: seg ? b : r.bottomRight, color: style.color, fill: style.fill, width: style.width, opacity: style.opacity),
          k,
        );
      case CanvasTool.whiteout:
        canvas.drawRect(s, Paint()..color = Colors.white);
        canvas.drawRect(s, outline);
      case CanvasTool.highlight || CanvasTool.underline || CanvasTool.strikeout:
        canvas.drawRect(s, Paint()..color = brand.withValues(alpha: .12));
        canvas.drawRect(s, outline);
      default:
        break;
    }
  }

  @override
  bool shouldRepaint(_DraftPainter old) => true;
}

import 'dart:math' as math;

import 'package:flutter/gestures.dart' show DeviceGestureSettings, DragStartBehavior;
import 'package:flutter/material.dart';

import '../../core/design_system/design_system.dart';
import '../../core/pdf/table_extract.dart' show PositionedWord;
import '../pdf_editor/edit_items.dart' show Handle, resizeFrame;
import '../pdf_editor/object_controls.dart';
import '../tools/workspace_ui.dart';

/// A rectangle on a page: [rect] in page points as displayed (top-left origin).
class EditableBox {
  const EditableBox(this.id, this.rect, {this.label = '', this.color, this.preview = false});
  final String id;
  final Rect rect;
  final String label;
  final Color? color; // outline/tint; null = brand (a redaction preview: its fill, null = black)
  final bool preview; // redaction preview: a filled box in the redaction colour (nothing is removed yet)
}

/// A button shown by the selected box or by the text selection.
typedef BoxAction = ({IconData icon, String label, VoidCallback onTap, bool destructive});

/// [r] moved by [d], kept on the page.
Rect moveWithin(Rect r, Offset d, Size page) {
  final dx = (r.left + d.dx).clamp(0.0, math.max(0.0, page.width - r.width)) - r.left;
  final dy = (r.top + d.dy).clamp(0.0, math.max(0.0, page.height - r.height)) - r.top;
  return r.shift(Offset(dx, dy));
}

/// [r] with handle [h] dragged to [p], at least [min] points on a side and kept on the page.
Rect resizeWithin(Rect r, Handle h, Offset p, Size page, {double min = 6}) => resizeFrame(r, 0, h, Offset(p.dx.clamp(0.0, page.width), p.dy.clamp(0.0, page.height)), min: min);

/// Words grouped into lines, one rectangle per line (a phrase over two lines → two link areas / highlights).
List<Rect> lineRects(List<PositionedWord> words) {
  final out = <Rect>[];
  for (final w in words) {
    final last = out.lastOrNull;
    final sameLine = last != null && (w.box.center.dy - last.center.dy).abs() < math.max(last.height, w.box.height) * .5 && w.box.left >= last.left - 2;
    if (sameLine) {
      out[out.length - 1] = last.expandToInclude(w.box);
    } else {
      out.add(w.box);
    }
  }
  return out;
}

/// The word under [p], or the nearest one within [slop] points; -1 when none.
int wordAt(List<PositionedWord> words, Offset p, {double slop = 10}) {
  var best = -1;
  var bestD = slop;
  for (var i = 0; i < words.length; i++) {
    final b = words[i].box;
    if (b.contains(p)) return i;
    final d = (Offset(p.dx.clamp(b.left, b.right), p.dy.clamp(b.top, b.bottom)) - p).distance;
    if (d < bestD) {
      bestD = d;
      best = i;
    }
  }
  return best;
}

enum _DragKind { draw, move, resize }

/// One page with editable boxes. Drag on the page to draw a box; tap a box to select it; drag it to move it; the
/// shared [ObjectControls] resize it (bottom-right corner) and delete it (X, [onDelete]); [actionsFor] adds buttons.
/// With [words], long-press selects text (keep holding and slide to select more) and double-tap selects a word;
/// a long-press on a picture ([images]) selects it. [textActions] then offers what to do with the selection.
/// The page fits the available space (no outer scrolling), so a gesture always belongs to the page. Two fingers
/// pinch-zoom and pan the page (boxes, handles and selections stay on their words at every zoom).
class PageBoxEditor extends StatefulWidget {
  const PageBoxEditor({
    super.key,
    required this.pageSize,
    required this.page,
    this.pageKey,
    required this.boxes,
    required this.selectedId,
    required this.onSelect,
    required this.onCreate,
    required this.onUpdate,
    this.actionsFor,
    this.onDelete,
    this.words,
    this.images = const [],
    this.textActions,
    this.minSize = 6,
    this.drawColor,
    this.previewDraw = false,
  });

  final Size pageSize; // page points
  final Widget page; // the rendered page (e.g. a PdfPageView)
  final Object? pageKey; // changes when another page is shown (clears the text selection)
  final List<EditableBox> boxes; // this page's boxes
  final String? selectedId;
  final ValueChanged<String?> onSelect;
  final ValueChanged<Rect> onCreate;
  final void Function(String id, Rect rect) onUpdate;
  final List<BoxAction> Function(EditableBox box)? actionsFor;
  final ValueChanged<String>? onDelete; // the selected box's delete corner
  final List<PositionedWord>? words;
  final List<Rect> images;
  final List<BoxAction> Function(List<Rect> areas, String text, VoidCallback clear)? textActions;
  final double minSize;
  final Color? drawColor;
  final bool previewDraw; // draw new boxes filled with [drawColor] (redaction; null = black)

  @override
  State<PageBoxEditor> createState() => _PageBoxEditorState();
}

class _PageBoxEditorState extends State<PageBoxEditor> {
  _DragKind? _kind;
  String? _dragId;
  Handle? _handle;
  Offset? _start;
  Rect? _startRect, _live;
  int _a = -1, _b = -1; // selected words (inclusive, either order)
  Rect? _imageSel;
  Offset? _doubleTapAt;
  double _k = 1; // screen px per page point at zoom 1
  final _view = TransformationController();
  bool _touched = false; // the pinch hint fades at the first touch
  bool _viewing = false; // the current gesture zooms / pans the view
  Offset? _down; // where the last finger went down (local)
  Matrix4? _m0;
  Offset? _f0;

  double get _kz => _k * _view.value.getMaxScaleOnAxis(); // screen px per page point, zoom included

  @override
  void dispose() {
    _view.dispose();
    super.dispose();
  }

  @override
  void didUpdateWidget(PageBoxEditor old) {
    super.didUpdateWidget(old);
    if (old.pageKey != widget.pageKey || old.words != widget.words) _clearText();
    if (old.pageKey != widget.pageKey) _view.value = Matrix4.identity();
  }

  /// Scale [s] at translation [t], kept so the zoomed page always covers its area.
  Matrix4 _clamped(double s, Offset t, Size size) {
    final tx = t.dx.clamp(size.width * (1 - s), 0.0), ty = t.dy.clamp(size.height * (1 - s), 0.0);
    return Matrix4.diagonal3Values(s, s, 1)..setTranslationRaw(tx, ty, 0);
  }

  void _viewStart(Offset focal) {
    _viewing = true;
    _m0 = _view.value.clone();
    _f0 = focal;
  }

  void _viewUpdate(ScaleUpdateDetails d, Size size) {
    final m0 = _m0, f0 = _f0;
    if (m0 == null || f0 == null) return;
    final s = (m0.getMaxScaleOnAxis() * d.scale).clamp(1.0, 5.0);
    if (d.pointerCount >= 2 && (d.scale - 1).abs() > .04) markPinchLearned(context);
    final under = MatrixUtils.transformPoint(Matrix4.inverted(m0), f0);
    _view.value = _clamped(s, d.localFocalPoint - under * s, size);
  }

  /// A drag that a second finger turned into a pinch: dropped, nothing is created or moved.
  void _cancelDrag() => setState(() {
    _kind = null;
    _dragId = null;
    _handle = null;
    _start = null;
    _live = null;
  });

  void _clearText() {
    _a = _b = -1;
    _imageSel = null;
  }

  bool get _hasText => _imageSel != null || (_a >= 0 && widget.words != null);

  List<PositionedWord> get _selectedWords {
    if (_a < 0 || widget.words == null) return const [];
    final lo = math.min(_a, _b), hi = math.max(_a, _b);
    return widget.words!.sublist(lo, hi + 1);
  }

  Size get _page => widget.pageSize;

  EditableBox? get _selected => widget.boxes.where((b) => b.id == widget.selectedId).firstOrNull;

  Rect _rectOf(EditableBox b) => b.id == _dragId && _live != null ? _live! : b.rect;

  EditableBox? _boxAt(Offset p) => widget.boxes.reversed.where((b) => b.rect.inflate(math.max(3, 8 / _kz)).contains(p)).firstOrNull;

  /// The selected box's resize corner ([ObjectControls]) started a drag.
  void _resizeStart(EditableBox box) => setState(() {
    _clearText();
    _kind = _DragKind.resize;
    _handle = Handle.bottomRight;
    _dragId = box.id;
    _start = Offset.zero; // resize updates are absolute
    _startRect = _live = box.rect;
  });

  void _panStart(Offset p) {
    final box = _boxAt(p);
    setState(() {
      _clearText();
      _start = p;
      if (box != null) {
        _kind = _DragKind.move;
        _dragId = box.id;
        _startRect = _live = box.rect;
        if (box.id != widget.selectedId) widget.onSelect(box.id);
      } else {
        _kind = _DragKind.draw;
        _dragId = null;
        _live = Rect.fromPoints(p, p);
        if (widget.selectedId != null) widget.onSelect(null);
      }
    });
  }

  void _panUpdate(Offset p) {
    final start = _start;
    if (start == null || _kind == null) return;
    setState(() {
      _live = switch (_kind!) {
        _DragKind.draw => Rect.fromPoints(start, Offset(p.dx.clamp(0.0, _page.width), p.dy.clamp(0.0, _page.height))),
        _DragKind.move => moveWithin(_startRect!, p - start, _page),
        _DragKind.resize => resizeWithin(_startRect!, _handle!, p, _page, min: widget.minSize),
      };
    });
  }

  void _panEnd() {
    final kind = _kind, live = _live, id = _dragId;
    setState(() {
      _kind = null;
      _dragId = null;
      _handle = null;
      _start = null;
      _live = null;
    });
    if (kind == null || live == null) return;
    switch (kind) {
      case _DragKind.draw:
        if (live.width >= widget.minSize / 2 || live.height >= widget.minSize / 2) widget.onCreate(live);
      case _DragKind.move || _DragKind.resize:
        if (id != null) widget.onUpdate(id, live);
    }
  }

  void _longPressAt(Offset p, {required bool extend}) {
    final words = widget.words;
    if (words == null) return;
    final i = wordAt(words, p);
    setState(() {
      if (i >= 0) {
        _imageSel = null;
        if (!extend || _a < 0) _a = i;
        _b = i;
      } else if (!extend) {
        _a = _b = -1;
        _imageSel = widget.images.reversed.where((r) => r.contains(p)).firstOrNull;
      }
    });
    if (!extend && widget.selectedId != null) widget.onSelect(null);
  }

  @override
  Widget build(BuildContext context) {
    final c = context.pc;
    final page = _page;
    final selectable = widget.words != null;
    return LayoutBuilder(
      builder: (context, box) {
        // Fit the page into the space given, keeping its proportions.
        final k = math.min(box.maxWidth / page.width, box.maxHeight.isFinite ? box.maxHeight / page.height : double.infinity);
        _k = k;
        final size = Size(page.width * k, page.height * k);
        Rect s(Rect r) => Rect.fromLTRB(r.left * k, r.top * k, r.right * k, r.bottom * k);
        Offset pt(Offset local) => MatrixUtils.transformPoint(Matrix4.inverted(_view.value), local) / k;
        Rect onScreen(Rect r) => MatrixUtils.transformRect(_view.value, r);
        final sel = _selected;
        final actions = sel == null ? const <BoxAction>[] : widget.actionsFor?.call(sel) ?? const <BoxAction>[];
        final selRect = sel == null ? null : s(_rectOf(sel));
        final textAreas = _imageSel != null ? [_imageSel!] : lineRects(_selectedWords);
        final text = _selectedWords.map((w) => w.text).join(' ');

        Widget toolbar(Rect anchor, List<BoxAction> actions) {
          // Clear of the delete / resize corners' touch targets (36 dp beyond the box).
          final top = anchor.top - 84 >= 0 ? anchor.top - 84 : math.min(anchor.bottom + 36, size.height - 48);
          return Positioned(
            left: 0,
            right: 0,
            top: math.max(0, top),
            child: Center(
              child: Material(
                elevation: 3,
                color: c.card,
                borderRadius: BorderRadius.circular(PRadius.pill),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    for (final a in actions)
                      TextButton.icon(
                        style: TextButton.styleFrom(minimumSize: const Size(48, 48), foregroundColor: a.destructive ? c.error : c.brand, padding: const EdgeInsets.symmetric(horizontal: 12)),
                        onPressed: a.onTap,
                        icon: Icon(a.icon, size: 18),
                        label: Text(a.label),
                      ),
                  ],
                ),
              ),
            ),
          );
        }

        final mq = MediaQuery.of(context);
        return Center(
          child: SizedBox.fromSize(
            size: size,
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                Positioned.fill(
                  child: MediaQuery(
                    data: mq.copyWith(gestureSettings: const DeviceGestureSettings(touchSlop: 6)),
                    child: Listener(
                      onPointerDown: (e) => _down = e.localPosition,
                      child: GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        // A drawing surface: a screen-reader tap in its middle means nothing (round 8 #69); the boxes
                        // keep their own labels.
                        excludeFromSemantics: true,
                        dragStartBehavior: DragStartBehavior.down, // boxes start where the finger went down
                        onTapUp: (d) {
                          final hit = _boxAt(pt(d.localPosition));
                          if (_hasText) setState(_clearText);
                          widget.onSelect(hit?.id);
                        },
                        onDoubleTapDown: selectable ? (d) => _doubleTapAt = pt(d.localPosition) : null,
                        onDoubleTap: selectable
                            ? () {
                                final at = _doubleTapAt;
                                if (at != null) _longPressAt(at, extend: false);
                              }
                            : null,
                        onLongPressStart: selectable ? (d) => _longPressAt(pt(d.localPosition), extend: false) : null,
                        onLongPressMoveUpdate: selectable ? (d) => _longPressAt(pt(d.localPosition), extend: true) : null,
                        onScaleStart: (d) {
                          if (!_touched) setState(() => _touched = true);
                          if (d.pointerCount >= 2) return _viewStart(d.localFocalPoint);
                          _viewing = false;
                          // From where the finger went down (the recognizer starts after its slop).
                          _panStart(pt(_down ?? d.localFocalPoint));
                        },
                        onScaleUpdate: (d) {
                          if (d.pointerCount >= 2 && !_viewing) {
                            _cancelDrag();
                            _viewStart(d.localFocalPoint);
                            return;
                          }
                          if (_viewing) return _viewUpdate(d, size);
                          _panUpdate(pt(d.localFocalPoint));
                        },
                        onScaleEnd: (_) {
                          if (_viewing) {
                            _viewing = false;
                            return;
                          }
                          _panEnd();
                        },
                        child: ClipRect(
                          child: AnimatedBuilder(
                            animation: _view,
                            builder: (context, child) => Transform(transform: _view.value, child: child),
                            child: Stack(
                              clipBehavior: Clip.none,
                              children: [
                                Positioned.fill(
                                  child: DecoratedBox(
                                    decoration: BoxDecoration(color: Colors.white, boxShadow: PShadow.modal(c)),
                                    child: widget.page,
                                  ),
                                ),
                                for (final r in textAreas)
                                  Positioned.fromRect(
                                    rect: s(r).inflate(1),
                                    child: IgnorePointer(child: ColoredBox(color: c.brand.withValues(alpha: .28))),
                                  ),
                                for (final b in widget.boxes) _box(context, b, s(_rectOf(b)), b.id == widget.selectedId),
                                if (_kind == _DragKind.draw && _live != null)
                                  Positioned.fromRect(
                                    rect: s(_live!),
                                    child: IgnorePointer(
                                      child: DecoratedBox(
                                        decoration: BoxDecoration(
                                          color: widget.previewDraw ? (widget.drawColor ?? Colors.black).withValues(alpha: .6) : (widget.drawColor ?? c.brand).withValues(alpha: .14),
                                          border: Border.all(color: widget.previewDraw ? c.error : (widget.drawColor ?? c.brand), width: 2),
                                        ),
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                // The shared object controls, in screen space: one size at every zoom; zoomed in, those of a box
                // partly off the page area stay inside it.
                if (sel != null)
                  Positioned.fill(
                    child: AnimatedBuilder(
                      animation: _view,
                      builder: (context, _) => ClipRect(
                        clipBehavior: _view.value.getMaxScaleOnAxis() > 1.01 ? Clip.hardEdge : Clip.none,
                        child: ObjectControls(
                          frame: _rectOf(sel),
                          toScreen: (v) => MatrixUtils.transformPoint(_view.value, v * k),
                          toDoc: pt,
                          resize: true,
                          onDelete: widget.onDelete == null ? null : () => widget.onDelete!(sel.id),
                          onStart: (_) => _resizeStart(sel),
                          onDrag: (_, p) => _panUpdate(p),
                          onEnd: _panEnd,
                        ),
                      ),
                    ),
                  ),
                // Outside the page's gesture detector: taps on these never wait for a double-tap.
                if (sel != null && _kind == null && actions.isNotEmpty) toolbar(onScreen(selRect!), actions),
                if (_hasText && _kind == null && widget.textActions != null && textAreas.isNotEmpty)
                  toolbar(onScreen(s(textAreas.reduce((a, b) => a.expandToInclude(b)))), widget.textActions!(textAreas, text, () => setState(_clearText))),
                Positioned.fill(child: PinchZoomHint(dismissed: _touched)),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _box(BuildContext context, EditableBox b, Rect r, bool selected) {
    final c = context.pc;
    final color = b.color ?? (b.preview ? Colors.black : c.brand);
    final light = b.preview && color.computeLuminance() > .5; // a white / pale redaction box: dark label
    return Positioned.fromRect(
      rect: r,
      child: IgnorePointer(
        child: Semantics(
          label: b.label,
          selected: selected,
          child: Container(
            decoration: BoxDecoration(
              color: b.preview ? color.withValues(alpha: .82) : color.withValues(alpha: selected ? .22 : .14),
              border: Border.all(color: selected ? c.brand : (b.preview ? c.error : color), width: selected ? 2 : 1.5),
            ),
            alignment: AlignmentDirectional.topStart,
            child: b.label.isEmpty || r.height < 12
                ? null
                : Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 2),
                    child: Text(
                      b.label,
                      maxLines: 1,
                      overflow: TextOverflow.clip,
                      style: PType.micro.copyWith(color: b.preview ? (light ? Colors.black54 : Colors.white70) : color),
                    ),
                  ),
          ),
        ),
      ),
    );
  }
}

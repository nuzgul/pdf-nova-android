import 'dart:math' as math;

import 'package:flutter/gestures.dart' show DeviceGestureSettings, DragStartBehavior;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart' show BoxHitTestResult, RenderProxyBox;

import '../../core/design_system/design_system.dart';
import '../../core/utilities/l10n_x.dart';
import 'edit_items.dart' show rotateAround;

/// The controls of a selected object.
enum ObjectHandle { delete, resize, stretch, rotate, endA, endB }

/// The selected object's controls, the same in every tool that places objects (owner, round 8 #6/#7): delete (X) on
/// the top-right corner, resize on the bottom-right corner, rotate above the top edge where the object turns, a
/// stretch handle on the right edge of proportional objects (pictures), the two ends of a line. Dragging the object's
/// body moves it; that is the canvas's gesture, not this widget's (no separate Move mode).
///
/// Everything is placed in screen space through the canvas transform ([toScreen] / [toDoc]: page fit, pinch zoom,
/// pan), so the handles keep one size at every zoom and land on the same page coordinates; every touch target is
/// 48 dp, and where targets overlap the handle nearest to the finger wins.
class ObjectControls extends StatefulWidget {
  const ObjectControls({
    super.key,
    required this.frame,
    required this.toScreen,
    required this.toDoc,
    this.rotation = 0,
    this.segment,
    this.resize = false,
    this.stretch = false,
    this.rotate = false,
    this.onDelete,
    this.onStart,
    this.onDrag,
    this.onEnd,
  });

  /// The object's unrotated frame, in document units (page view points).
  final Rect frame;

  /// Degrees clockwise about the frame's centre.
  final double rotation;

  /// A line or arrow: its two ends get the handles instead of the frame.
  final (Offset, Offset)? segment;

  /// Document point → this widget's local point, and back (the canvas transform).
  final Offset Function(Offset doc) toScreen;
  final Offset Function(Offset local) toDoc;

  final bool resize, stretch, rotate;
  final VoidCallback? onDelete;
  final ValueChanged<ObjectHandle>? onStart;

  /// Where the dragged handle is now, in document units (the finger's offset from the handle is kept).
  final void Function(ObjectHandle handle, Offset doc)? onDrag;
  final VoidCallback? onEnd;

  /// Touch target of every handle (dp).
  static const target = 48.0;

  @override
  State<ObjectControls> createState() => _ObjectControlsState();
}

typedef _Spot = ({ObjectHandle h, Offset dot, Offset hit});

class _ObjectControlsState extends State<ObjectControls> {
  ObjectHandle? _active;
  Offset _grab = Offset.zero; // handle − finger, document units

  /// Unit vectors of the object's own x / y axes on screen (the page transform only scales and moves).
  (Offset, Offset) get _axes {
    final a = widget.rotation * math.pi / 180;
    return (Offset(math.cos(a), math.sin(a)), Offset(-math.sin(a), math.cos(a)));
  }

  Offset _corner(double x, double y) {
    final r = widget.frame, c = r.center;
    return widget.toScreen(rotateAround(c + Offset(x * r.width / 2, y * r.height / 2), c, widget.rotation));
  }

  /// Every handle: where it is drawn and where its 48 dp target is centred (corners: pushed out of the object, so a
  /// small object's body stays draggable).
  List<_Spot> _spots() {
    final w = widget;
    if (w.segment case (final a, final b)) {
      final sa = w.toScreen(a), sb = w.toScreen(b), d = sb - sa;
      var n = d.distance < 1 ? const Offset(0, -1) : Offset(d.dy, -d.dx) / d.distance;
      if (n.dy > 0) n = -n;
      final del = (sa + sb) / 2 + n * 28;
      return [if (w.onDelete != null) (h: ObjectHandle.delete, dot: del, hit: del), (h: ObjectHandle.endA, dot: sa, hit: sa), (h: ObjectHandle.endB, dot: sb, hit: sb)];
    }
    final (ux, uy) = _axes;
    const out = 12.0;
    final tr = _corner(1, -1), br = _corner(1, 1), right = _corner(1, 0), rot = _corner(0, -1) - uy * 28;
    return [
      if (w.onDelete != null) (h: ObjectHandle.delete, dot: tr, hit: tr + (ux - uy) * out),
      if (w.resize) (h: ObjectHandle.resize, dot: br, hit: br + (ux + uy) * out),
      if (w.stretch) (h: ObjectHandle.stretch, dot: right, hit: right + ux * out),
      if (w.rotate) (h: ObjectHandle.rotate, dot: rot, hit: rot),
    ];
  }

  ObjectHandle? _nearest(Offset local) {
    ObjectHandle? best;
    var bestD = double.infinity;
    for (final s in _spots()) {
      final d = (s.dot - local).distance;
      if (d < bestD) {
        best = s.h;
        bestD = d;
      }
    }
    return best;
  }

  Offset _local(Offset global) => (context.findRenderObject()! as RenderBox).globalToLocal(global);

  /// A touch on the object's own body (its middle, or anywhere inside it away from a handle) belongs to the canvas
  /// (drag = move, tap = the object's tap): even a small object moves from its middle, a tap inside never deletes it.
  bool _onBody(Offset local) {
    if (widget.segment != null) return false;
    final r = widget.frame, q = rotateAround(widget.toDoc(local), r.center, -widget.rotation);
    if (!r.contains(q)) return false;
    return r.deflate(math.min(r.width, r.height) * .25).contains(q) || _spots().every((s) => (s.dot - local).distance > 12);
  }

  void _start(Offset global) {
    final local = _local(global);
    final h = _nearest(local);
    if (h == null || h == ObjectHandle.delete) return;
    final dot = _spots().firstWhere((s) => s.h == h).dot;
    _active = h;
    _grab = widget.toDoc(dot) - widget.toDoc(local);
    widget.onStart?.call(h);
  }

  void _update(Offset global) {
    final h = _active;
    if (h != null) widget.onDrag?.call(h, widget.toDoc(_local(global)) + _grab);
  }

  void _end() {
    if (_active == null) return;
    _active = null;
    widget.onEnd?.call();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.pc;
    final l = context.l10n;
    final spots = _spots();
    final seg = widget.segment != null;
    final corners = seg ? const <Offset>[] : [_corner(-1, -1), _corner(1, -1), _corner(1, 1), _corner(-1, 1)];
    Widget dot(_Spot s) {
      final (size, fill, icon, iconSize) = switch (s.h) {
        ObjectHandle.delete => (22.0, const Color(0xFF283044), Icons.close_rounded, 14.0),
        ObjectHandle.rotate => (22.0, c.brand, Icons.rotate_right_rounded, 14.0),
        ObjectHandle.resize => (18.0, Colors.white, Icons.south_east_rounded, 11.0),
        _ => (14.0, Colors.white, null, 0.0),
      };
      return Positioned(
        left: s.dot.dx - size / 2,
        top: s.dot.dy - size / 2,
        width: size,
        height: size,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: fill,
            shape: BoxShape.circle,
            border: Border.all(color: fill == Colors.white ? c.brand : Colors.white, width: fill == Colors.white ? 2 : 1.5),
            boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: .18), blurRadius: 3)],
          ),
          child: icon == null ? null : Icon(icon, size: iconSize, color: fill == Colors.white ? c.brand : Colors.white),
        ),
      );
    }

    Widget target(_Spot s) {
      final label = switch (s.h) {
        ObjectHandle.delete => l.commonDelete,
        ObjectHandle.rotate => l.scanRotate,
        _ => l.resizeAction,
      };
      Widget child = GestureDetector(
        behavior: HitTestBehavior.opaque,
        dragStartBehavior: DragStartBehavior.down, // from where the finger went down: no jump by the touch slop
        onTapUp: widget.onDelete == null
            ? null
            : (d) {
                if (_nearest(_local(d.globalPosition)) == ObjectHandle.delete) widget.onDelete!();
              },
        onPanStart: (d) => _start(d.globalPosition),
        onPanUpdate: (d) => _update(d.globalPosition),
        onPanEnd: (_) => _end(),
        onPanCancel: _end,
      );
      child = s.h == ObjectHandle.delete ? Tooltip(message: label, child: child) : Semantics(label: label, child: child);
      final topLeft = s.hit - const Offset(ObjectControls.target / 2, ObjectControls.target / 2);
      return Positioned(
        key: Key('object-${s.h.name}'),
        left: topLeft.dx,
        top: topLeft.dy,
        width: ObjectControls.target,
        height: ObjectControls.target,
        child: _Target(reject: (p) => _onBody(topLeft + p), child: child),
      );
    }

    final rotate = spots.where((s) => s.h == ObjectHandle.rotate).firstOrNull;
    // A handle follows small, precise moves (the page editors use the same slop for their own drags).
    return MediaQuery(
      data: MediaQuery.of(context).copyWith(gestureSettings: const DeviceGestureSettings(touchSlop: 6)),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned.fill(
            child: IgnorePointer(child: CustomPaint(painter: _FramePainter(corners, rotate == null ? null : (_corner(0, -1), rotate.dot), c.brand))),
          ),
          IgnorePointer(
            child: Stack(clipBehavior: Clip.none, children: [for (final s in spots) dot(s)]),
          ),
          for (final s in spots) target(s),
        ],
      ),
    );
  }
}

/// A touch target that lets touches on the object's body through to the canvas below.
class _Target extends SingleChildRenderObjectWidget {
  const _Target({required this.reject, super.child});
  final bool Function(Offset local) reject;
  @override
  RenderObject createRenderObject(BuildContext context) => _RenderTarget(reject);
  @override
  void updateRenderObject(BuildContext context, _RenderTarget renderObject) => renderObject.reject = reject;
}

class _RenderTarget extends RenderProxyBox {
  _RenderTarget(this.reject);
  bool Function(Offset local) reject;
  @override
  bool hitTest(BoxHitTestResult result, {required Offset position}) => !reject(position) && super.hitTest(result, position: position);
}

class _FramePainter extends CustomPainter {
  _FramePainter(this.corners, this.stem, this.color);
  final List<Offset> corners;
  final (Offset, Offset)? stem;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()
      ..color = color
      ..strokeWidth = 1.5
      ..style = PaintingStyle.stroke;
    if (corners.isNotEmpty) canvas.drawPath(Path()..addPolygon(corners, true), p);
    if (stem case (final a, final b)) canvas.drawLine(a, b, p);
  }

  @override
  bool shouldRepaint(_FramePainter o) => o.color != color || o.stem != stem || !_same(o.corners, corners);

  static bool _same(List<Offset> a, List<Offset> b) {
    if (a.length != b.length) return false;
    for (var i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }
}

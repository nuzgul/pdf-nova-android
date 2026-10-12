import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart' show RenderAbstractViewport, SliverMultiBoxAdaptorParentData;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/design_system/design_system.dart';
import '../../core/providers.dart';
import '../../core/utilities/l10n_x.dart';
import 'document_canvas.dart';
import 'tool_scaffold.dart' show DocumentFocus;

// Shared pieces of every page-editing workspace: two-finger zoom (+ the first-use hint), the "more options
// below" cue, the unsaved-changes question and the post-save actions.

/// The tool a workspace belongs to (set by [ToolScaffold]): hints remember what each tool already taught.
class ToolIdScope extends InheritedWidget {
  const ToolIdScope({super.key, required this.toolId, required super.child});
  final String toolId;

  static String? of(BuildContext context) => context.dependOnInheritedWidgetOfExactType<ToolIdScope>()?.toolId;

  @override
  bool updateShouldNotify(ToolIdScope old) => old.toolId != toolId;
}

ProviderContainer? _settingsOf(BuildContext context) {
  try {
    return ProviderScope.containerOf(context, listen: false);
  } on StateError {
    return null;
  }
}

/// Whether the one-time hint [key] (e.g. `zoom:whiteout`, `more:watermark`, `liveText`) was learned. Null
/// without the app's settings (a bare widget).
bool? hintLearned(BuildContext context, String key) => _settingsOf(context)?.read(settingsProvider).learnedHints.contains(key);

/// Remembers that the hint [key] did its job: it is not taught again.
void learnHint(BuildContext context, String key) {
  final container = _settingsOf(context);
  if (container == null || container.read(settingsProvider).learnedHints.contains(key)) return;
  // After the current frame's work: this may be called while widgets build.
  Future.microtask(() => container.read(settingsProvider.notifier).update((s) => s.copyWith(learnedHints: {...s.learnedHints, key})));
}

/// Call when the user zoomed a canvas with two fingers: this tool's pinch hint has done its job.
void markPinchLearned(BuildContext context) => learnHint(context, 'zoom:${ToolIdScope.of(context) ?? 'canvas'}');

/// Non-blocking cue over an editing canvas, taught once per tool (owner, round 8 #8, round 9 #11 / #12): centred on
/// the page at first — a pulsing hand and "Pinch with two fingers to zoom", the text wrapped to the canvas width (never
/// wider than the page, never shrunk below its normal size) — then, at the first touch, the text goes and the hand
/// glides to the page's top-right corner, under the page counter / full-screen control, small and faint, still
/// pulsing slowly; a tap there removes it. The tool then counts as learned. Place it with [Positioned.fill] over the page so it follows the real page bounds; it reserves no
/// layout space and never takes the page's touches. Without the app's settings (a bare widget) it stays hidden.
class PinchZoomHint extends StatefulWidget {
  const PinchZoomHint({super.key, required this.dismissed, this.tool});

  /// True as soon as the user touched the canvas.
  final bool dismissed;

  /// The tool it is taught for; by default the enclosing [ToolScaffold]'s.
  final String? tool;

  @override
  State<PinchZoomHint> createState() => _PinchZoomHintState();
}

class _PinchZoomHintState extends State<PinchZoomHint> with SingleTickerProviderStateMixin {
  bool? _show;
  bool _gone = false;
  // Untouched for a few seconds, the hint parks in its corner anyway: tools that place objects from buttons (Sign's
  // signature and date) dropped them under the full-size hint, which never moved (QA-009).
  bool _parked = false;
  Timer? _park;
  late final _pulse = AnimationController(vsync: this, duration: const Duration(milliseconds: 1400));

  String get _key => 'zoom:${widget.tool ?? ToolIdScope.of(context) ?? 'canvas'}';

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_show != null) return;
    _show = hintLearned(context, _key) == false;
    if (_show == true && !MediaQuery.disableAnimationsOf(context)) _pulse.repeat(reverse: true, count: 8);
    if (_show == true) {
      _park = Timer(const Duration(seconds: 4), () {
        if (mounted && !widget.dismissed) setState(() => _parked = true);
      });
    }
  }

  Timer? _again; // the corner hand's next slow pulse (a timer between pulses: no frames while it rests)

  void _cornerPulse() {
    if (!mounted || _gone) return;
    _pulse.repeat(reverse: true, count: 2).then((_) {
      if (mounted && !_gone) _again = Timer(const Duration(seconds: 4), _cornerPulse);
    });
  }

  void _dismiss() {
    _again?.cancel();
    _pulse.stop();
    setState(() => _gone = true);
  }

  @override
  void didUpdateWidget(PinchZoomHint old) {
    super.didUpdateWidget(old);
    if (widget.dismissed && !old.dismissed && _show == true) {
      // A slower, gentler pulse in the corner (one tiny repaint boundary) every few seconds until it is tapped away.
      if (!MediaQuery.disableAnimationsOf(context)) {
        _pulse.duration = const Duration(milliseconds: 1800);
        _cornerPulse();
      }
      learnHint(context, _key); // seen and understood: not taught again in this tool
    }
  }

  @override
  void dispose() {
    _again?.cancel();
    _park?.cancel();
    _pulse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_show != true || _gone) return const SizedBox.shrink();
    final l = context.l10n;
    final reduce = MediaQuery.disableAnimationsOf(context);
    final small = widget.dismissed || _parked;
    final pill = AnimatedContainer(
      duration: const Duration(milliseconds: 350),
      padding: small ? const EdgeInsets.all(5) : const EdgeInsets.fromLTRB(10, 8, 14, 8),
      decoration: BoxDecoration(
        // A dark scrim in both themes (textPrimary is near-white in dark mode: white text on it was unreadable).
        color: const Color(0xFF1B1E26).withValues(alpha: small ? .55 : .82),
        borderRadius: BorderRadius.circular(PRadius.pill),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          AnimatedBuilder(
            animation: _pulse,
            builder: (_, child) => Transform.scale(
              scale: reduce ? 1 : (small ? .94 + .08 * Curves.easeInOut.transform(_pulse.value) : .88 + .2 * Curves.easeInOut.transform(_pulse.value)),
              child: child,
            ),
            child: Icon(Icons.pinch_outlined, size: small ? 14 : 22, color: Colors.white),
          ),
          Flexible(
            child: AnimatedSize(
              duration: const Duration(milliseconds: 300),
              child: small
                  ? const SizedBox.shrink()
                  : Padding(
                      padding: const EdgeInsetsDirectional.only(start: 6),
                      child: Text(
                        l.zoomHint,
                        maxLines: 3,
                        overflow: TextOverflow.ellipsis,
                        textAlign: TextAlign.center,
                        style: PType.labelMd.copyWith(color: Colors.white),
                      ),
                    ),
            ),
          ),
        ],
      ),
    );
    // Below the canvas's top-right controls (page counter + full screen, 44 dp) so the hand never covers them.
    return LayoutBuilder(
      builder: (context, box) => Padding(
        padding: EdgeInsets.only(top: small ? 44 : 0),
        child: AnimatedAlign(
      alignment: small ? AlignmentDirectional.topEnd : Alignment.center,
      duration: const Duration(milliseconds: 450),
      curve: Curves.easeInOutCubic,
      child: ConstrainedBox(
      key: const ValueKey('zoom-hint'),
      // As wide as the page allows (minus a margin), at most 240 dp: narrow pages wrap the text instead of overflowing.
      constraints: BoxConstraints(maxWidth: box.maxWidth.isFinite ? math.max(0.0, math.min(240.0, box.maxWidth - 24)) : 240),
      child: AnimatedOpacity(
        opacity: small ? .4 : 1,
        duration: const Duration(milliseconds: 450),
        child: small
            // The faint icon stays in its corner until tapped away.
            ? Semantics(
                button: true,
                label: l.zoomHint,
                onTap: _dismiss,
                excludeSemantics: true,
                child: GestureDetector(
                  key: const ValueKey('zoom-hint-dismiss'),
                  behavior: HitTestBehavior.opaque,
                  onTap: _dismiss,
                  child: Padding(padding: const EdgeInsets.all(12), child: RepaintBoundary(child: pill)), // 24 dp hand in a 48 dp target (#69)
                ),
              )
            : IgnorePointer(
                child: Padding(padding: const EdgeInsets.all(6), child: RepaintBoundary(child: pill)),
              ),
      ),
      ),
        ),
      ),
    );
  }
}

/// A page workspace with two-finger pinch zoom (1×–[maxScale]) and pan. One finger stays the tool's: tap,
/// drag to move / place. Points given to the callbacks are in [child]'s own (unzoomed) coordinates, so objects
/// stay aligned with the page at every zoom. Inside a scrolling list the area claims a gesture as soon as a
/// second finger lands (and, when it has a drag, as soon as the first one does), so a pinch never scrolls the list.
class PinchZoomArea extends StatefulWidget {
  const PinchZoomArea({super.key, required this.child, this.onTapUp, this.onDragStart, this.onDragUpdate, this.onDragEnd, this.maxScale = 5, this.hint = true, this.overlay});
  final Widget child;

  /// Controls drawn over the content in screen space (one size at every zoom), given the current view; they get
  /// their touches before the area's own gestures (the Stamps tool's ObjectControls).
  final Widget Function(Matrix4 view)? overlay;
  final ValueChanged<Offset>? onTapUp;
  final ValueChanged<Offset>? onDragStart;
  final ValueChanged<Offset>? onDragUpdate;
  final VoidCallback? onDragEnd;
  final double maxScale;
  final bool hint;

  @override
  State<PinchZoomArea> createState() => _PinchZoomAreaState();
}

/// A scale recognizer that wins the gesture arena early: with the second pointer (a pinch), or with the first
/// one when [eager] (the area owns one-finger drags).
class _PinchRecognizer extends ScaleGestureRecognizer {
  _PinchRecognizer({required this.eager});
  bool eager;
  int _pointers = 0;

  @override
  void addAllowedPointer(PointerDownEvent event) {
    super.addAllowedPointer(event);
    _pointers++;
    if (eager || _pointers >= 2) resolve(GestureDisposition.accepted);
  }

  @override
  void didStopTrackingLastPointer(int pointer) {
    _pointers = 0;
    super.didStopTrackingLastPointer(pointer);
  }
}

class _PinchZoomAreaState extends State<PinchZoomArea> {
  final _view = TransformationController();
  Size _box = Size.zero;
  bool _touched = false;
  bool _zooming = false, _dragging = false;
  Matrix4? _m0;
  Offset? _f0;
  Offset? _downAt; // one-finger tap detection
  DateTime _downTime = DateTime.now();
  bool _moved = false;

  @override
  void dispose() {
    _view.dispose();
    super.dispose();
  }

  Offset _local(Offset outer) => MatrixUtils.transformPoint(Matrix4.inverted(_view.value), outer);

  /// Scale [s] at translation [t], kept so the zoomed content always covers the area.
  Matrix4 _clamped(double s, Offset t) {
    final tx = t.dx.clamp(_box.width * (1 - s), 0.0), ty = t.dy.clamp(_box.height * (1 - s), 0.0);
    return Matrix4.diagonal3Values(s, s, 1)..setTranslationRaw(tx, ty, 0);
  }

  void _beginZoom(Offset focal) {
    _zooming = true;
    _m0 = _view.value.clone();
    _f0 = focal;
  }

  void _start(ScaleStartDetails d) {
    if (!_touched) setState(() => _touched = true);
    _downAt = d.localFocalPoint;
    _downTime = DateTime.now();
    _moved = false;
    if (d.pointerCount >= 2 || widget.onDragStart == null) return _beginZoom(d.localFocalPoint);
    _dragging = true;
    widget.onDragStart!(_local(d.localFocalPoint));
  }

  void _update(ScaleUpdateDetails d) {
    if (_downAt != null && (d.localFocalPoint - _downAt!).distance > 8) _moved = true;
    if (d.pointerCount >= 2 && !_zooming) {
      // A second finger joined a drag: the drag ends where it was and the view takes over.
      if (_dragging) widget.onDragEnd?.call();
      _dragging = false;
      _moved = true;
      return _beginZoom(d.localFocalPoint);
    }
    if (_dragging) return widget.onDragUpdate?.call(_local(d.localFocalPoint));
    final m0 = _m0, f0 = _f0;
    if (!_zooming || m0 == null || f0 == null) return;
    if (d.pointerCount >= 2) _moved = true;
    final s = (m0.getMaxScaleOnAxis() * d.scale).clamp(1.0, widget.maxScale);
    if (d.pointerCount >= 2 && (d.scale - 1).abs() > .04) markPinchLearned(context);
    final under = MatrixUtils.transformPoint(Matrix4.inverted(m0), f0);
    _view.value = _clamped(s, d.localFocalPoint - under * s);
  }

  void _end(ScaleEndDetails d) {
    if (_dragging) widget.onDragEnd?.call();
    final tap = !_moved && _downAt != null && DateTime.now().difference(_downTime) < const Duration(milliseconds: 400);
    if (tap) widget.onTapUp?.call(_local(_downAt!));
    _dragging = _zooming = false;
    _downAt = null;
  }

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      _box = box.biggest.isFinite ? box.biggest : Size.zero;
      final eager = widget.onDragStart != null;
      final area = RawGestureDetector(
        behavior: HitTestBehavior.opaque,
        gestures: {
          _PinchRecognizer: GestureRecognizerFactoryWithHandlers<_PinchRecognizer>(
            () => _PinchRecognizer(eager: eager),
            (r) => r
              ..eager = eager
              ..onStart = _start
              ..onUpdate = _update
              ..onEnd = _end,
          ),
        },
        child: Stack(
          children: [
            ClipRect(
              child: AnimatedBuilder(
                animation: _view,
                builder: (context, child) => Transform(transform: _view.value, child: child),
                child: widget.child,
              ),
            ),
            if (widget.hint) Positioned.fill(child: PinchZoomHint(dismissed: _touched)),
          ],
        ),
      );
      final overlay = widget.overlay;
      if (overlay == null) return area;
      return Stack(
        fit: StackFit.expand,
        children: [
          area,
          Positioned.fill(
            child: ClipRect(
              child: AnimatedBuilder(animation: _view, builder: (context, _) => overlay(_view.value)),
            ),
          ),
        ],
      );
    },
  );
}

/// "More options below" at the bottom edge while the main vertical scroll view of [child] has content below
/// the screen: a small floating primary control (red, white arrow). Taught once per tool ([hintKey]) (owner, round 8
/// #10): the first time it is a pill with the text, centred; a tap or a manual scroll folds it into the arrow-only
/// disc, which glides to the end side (right in LTR) for good. Every tap scrolls the next hidden section (the next
/// child of the scroll view's content that is not fully in view) to the top; the disc stays while more is below
/// and fades out at the bottom.
/// Motion: as it appears a soft radial glow opens once behind the arrow and the arrow drops through its disc (fade +
/// slide + scale), twice for the pill; the resting disc repeats the arrow drop alone every few seconds (a timer
/// between cues, so no frame is drawn while it rests). No bounce; none at all with reduced motion.
class MoreBelowHint extends StatefulWidget {
  const MoreBelowHint({super.key, required this.child, this.hintKey});
  final Widget child;

  /// Which tool learned it (e.g. the tool id); without one it is remembered for this screen only.
  final String? hintKey;

  /// Pause between two cues of the resting arrow.
  static const rest = Duration(seconds: 3);

  @override
  State<MoreBelowHint> createState() => _MoreBelowHintState();
}

class _MoreBelowHintState extends State<MoreBelowHint> with SingleTickerProviderStateMixin {
  late final _cue = AnimationController(vsync: this, duration: const Duration(milliseconds: 1500));
  bool _more = false; // content continues below the viewport
  bool? _learned; // the text was already understood: only the arrow
  bool _soft = false; // the resting disc's repeat: the arrow alone, no glow
  Timer? _again; // the next resting cue
  ScrollPosition? _position;

  String? get _key => widget.hintKey == null ? null : 'more:${widget.hintKey}';

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _learned ??= _key != null && hintLearned(context, _key!) == true;
  }

  @override
  void dispose() {
    _again?.cancel();
    _cue.dispose();
    super.dispose();
  }

  bool _onMetrics(ScrollMetrics m, BuildContext? from) {
    if (m.axis != Axis.vertical) return false;
    if (from != null && from.mounted) _position = Scrollable.maybeOf(from)?.position ?? _position;
    final more = m.extentAfter > 56;
    if (more != _more) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted || more == _more) return;
        setState(() => _more = more);
        if (more && !MediaQuery.disableAnimationsOf(context)) {
          _soft = false;
          _cue.repeat(count: _learned == true ? 1 : 2).then((_) => _rest()); // a short cue as it appears
        } else if (!more) {
          _again?.cancel();
          _cue.reset();
        }
      });
    }
    return false;
  }

  /// The disc keeps a subtle motion while it waits: the arrow drops through it again after [rest].
  void _rest() {
    _again?.cancel();
    if (!mounted || !_more || _learned != true || MediaQuery.disableAnimationsOf(context)) return;
    _again = Timer(MoreBelowHint.rest, () {
      if (!mounted || !_more) return;
      setState(() => _soft = true);
      _cue.forward(from: 0).then((_) => _rest());
    });
  }

  /// The text has done its job: from now on only the arrow.
  void _learn() {
    if (_learned == true) return;
    setState(() => _learned = true);
    if (_key != null) learnHint(context, _key!);
    if (!_cue.isAnimating) _rest();
  }

  void _tap() {
    _learn();
    final p = _position;
    if (p == null || !p.hasContentDimensions) return;
    final next = _nextSection(p);
    final to = next != null && next > p.pixels + 24 ? next : p.pixels + p.viewportDimension * .7;
    p.animateTo(math.min(to, p.maxScrollExtent), duration: const Duration(milliseconds: 520), curve: Curves.easeInOutCubic);
  }

  /// The scroll offset that brings the next section to the top of the view (8 dp of the one before stay visible):
  /// the first child of the scroll view's content that starts below the top and is not fully in view. Null when
  /// the content has no such child (one tall block: the caller scrolls by most of a screen instead).
  static double? _nextSection(ScrollPosition p) {
    RenderObject? viewport = p.context.notificationContext?.findRenderObject();
    while (viewport != null && viewport is! RenderAbstractViewport) {
      final kids = <RenderObject>[];
      viewport.visitChildren(kids.add);
      viewport = kids.firstOrNull;
    }
    if (viewport is! RenderAbstractViewport) return null;
    // The content's sections: the first level below the viewport with more than one child.
    var sections = <RenderObject>[viewport];
    while (sections.length == 1) {
      final kids = <RenderObject>[];
      sections.single.visitChildren(kids.add);
      sections = [
        for (final k in kids)
          if (!(k.parentData is SliverMultiBoxAdaptorParentData && (k.parentData! as SliverMultiBoxAdaptorParentData).keptAlive)) k,
      ];
    }
    for (final s in sections) {
      if (s is RenderBox && !s.hasSize) continue;
      final top = viewport.getOffsetToReveal(s, 0).offset;
      if (top > p.pixels + 1 && viewport.getOffsetToReveal(s, 1).offset > p.pixels + 1) return top - 8;
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final c = context.pc;
    final small = _learned == true;
    const disc = 40.0;
    // The arrow inside its disc, driven by the cue: drops out (fade + slide), comes back in from above (scale).
    final arrow = AnimatedBuilder(
      animation: _cue,
      builder: (_, child) {
        final t = _cue.value;
        var (dy, alpha, scale) = (0.0, 1.0, 1.0);
        if (t > 0 && t < .4) {
          final u = Curves.easeInCubic.transform(t / .4);
          (dy, alpha) = (10 * u, 1 - u);
        } else if (t >= .4 && t < .85) {
          final u = Curves.easeOutCubic.transform((t - .4) / .45);
          (dy, alpha, scale) = (-10 * (1 - u), u, .8 + .2 * u);
        }
        return Transform.translate(
          offset: Offset(0, dy),
          child: Transform.scale(
            scale: scale,
            child: Opacity(opacity: alpha, child: child),
          ),
        );
      },
      child: Icon(Icons.keyboard_arrow_down_rounded, size: 24, color: c.brandOn),
    );
    // Soft radial emphasis: opens once behind the disc as the cue starts, then is gone.
    final halo = AnimatedBuilder(
      animation: _cue,
      builder: (_, _) {
        final u = (_cue.value / .6).clamp(0.0, 1.0);
        if (_soft || u == 0 || u == 1) return const SizedBox.shrink();
        final d = disc * (1.1 + 1.1 * Curves.easeOutCubic.transform(u));
        return SizedBox.square(
          dimension: d,
          child: DecoratedBox(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(
                colors: [
                  c.brandStrong.withValues(alpha: .30 * (1 - u)),
                  c.brandStrong.withValues(alpha: 0),
                ],
              ),
            ),
          ),
        );
      },
    );
    final control = Material(
        key: const ValueKey('more-below'),
        color: c.brandStrong,
        shape: const StadiumBorder(),
        elevation: 0,
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          customBorder: const StadiumBorder(),
          splashColor: Colors.white.withValues(alpha: .18),
          highlightColor: Colors.white.withValues(alpha: .08),
          onTap: _tap,
          child: AnimatedSize(
            duration: const Duration(milliseconds: 320),
            curve: Curves.easeOutCubic,
            alignment: AlignmentDirectional.centerStart,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                SizedBox.square(
                  dimension: disc,
                  child: ClipOval(child: Center(child: arrow)),
                ),
                if (!small)
                  Flexible(
                    child: Padding(
                      padding: const EdgeInsetsDirectional.only(end: 16),
                      child: Text(
                        context.l10n.moreBelow,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: PType.labelMd.copyWith(color: c.brandOn, fontWeight: FontWeight.w600),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
    );
    return NotificationListener<ScrollNotification>(
      onNotification: (n) {
        if (n.depth != 0) return false;
        if (n is ScrollUpdateNotification && n.dragDetails != null && n.metrics.axis == Axis.vertical) _learn();
        return _onMetrics(n.metrics, n.context);
      },
      child: NotificationListener<ScrollMetricsNotification>(
        onNotification: (n) => n.depth == 0 && _onMetrics(n.metrics, n.context),
        // The whole body's width even when the content is narrower, so the pill is centred on the screen.
        child: SizedBox.expand(
          child: Stack(
          children: [
            widget.child,
            // Centred with its text; the arrow-only disc glides to the end side (only the control takes touches).
            // The 40 dp control sits in a 48 dp touch target (round 8 #69).
            Positioned(
              left: PSpace.margin - 4,
              right: PSpace.margin - 4,
              bottom: 6,
              child: AnimatedAlign(
                alignment: small ? AlignmentDirectional.centerEnd : AlignmentDirectional.center,
                duration: const Duration(milliseconds: 320),
                curve: Curves.easeOutCubic,
                child: IgnorePointer(
                ignoring: !_more,
                child: AnimatedOpacity(
                  opacity: _more ? 1 : 0,
                  duration: const Duration(milliseconds: 260),
                  child: AnimatedScale(
                    scale: _more ? 1 : .85,
                    duration: const Duration(milliseconds: 320),
                    curve: Curves.easeOutCubic,
                    child: Semantics(
                    container: true,
                    button: true,
                    label: context.l10n.moreBelow,
                    excludeSemantics: true,
                    onTap: _tap,
                    child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: _tap,
                    child: Padding(
                    padding: const EdgeInsets.all(4),
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(PRadius.pill),
                        boxShadow: [BoxShadow(color: c.brandStrong.withValues(alpha: .32), blurRadius: 16, offset: const Offset(0, 5), spreadRadius: -4)],
                      ),
                      child: Stack(
                        clipBehavior: Clip.none,
                        alignment: AlignmentDirectional.centerStart,
                        children: [
                          PositionedDirectional(
                            start: disc / 2 - disc * 1.1,
                            top: disc / 2 - disc * 1.1,
                            width: disc * 2.2,
                            height: disc * 2.2,
                            child: IgnorePointer(child: Center(child: halo)),
                          ),
                          control,
                        ],
                      ),
                    ),
                    ),
                    ),
                    ),
                  ),
                ),
                ),
              ),
            ),
          ],
          ),
        ),
      ),
    );
  }
}

/// Page tools' layout (owner, round 8 #48 / #2, round 9 #2–5): the live page preview first and as large as the screen
/// allows, in a [DocumentCanvas] (side page navigation, counter and full-screen control float over it; no row under
/// the page), the settings scrolling right below it. In full-screen document focus ([DocumentFocus]) the settings step aside and the preview takes the
/// whole screen; the preview keeps its place in the tree, so zoom and edits survive the switch.
class PreviewFirstLayout extends StatelessWidget {
  const PreviewFirstLayout({super.key, required this.preview, required this.settings, this.page = 0, this.count = 1, this.onPage, this.share = .68});
  final Widget preview;
  final List<Widget> settings;
  final int page;
  final int count;
  final ValueChanged<int>? onPage;

  /// The preview's part of the body height; the settings get the rest.
  final double share;

  @override
  Widget build(BuildContext context) {
    final focus = DocumentFocus.activeOf(context);
    final flex = (share * 100).round();
    // Flex shares, not a LayoutBuilder: a LayoutBuilder above the page would lay out and repaint the whole body on
    // every rebuild of the page canvas (a drag, a stroke: perf, owner #36).
    return Column(
      children: [
        Expanded(
          flex: flex,
          child: Padding(
            // Focus: ToolScaffold's SafeArea already keeps the body off the system bars.
            padding: focus ? const EdgeInsets.all(4) : const EdgeInsets.fromLTRB(8, 4, 8, 2),
            child: DocumentCanvas(key: const ValueKey('page-preview'), page: page, count: count, onPage: onPage, child: preview),
          ),
        ),
        if (!focus)
          Expanded(
            flex: 100 - flex,
            child: ListView(padding: const EdgeInsets.fromLTRB(PSpace.margin, 4, PSpace.margin, 24), children: settings),
          ),
      ],
    );
  }
}

enum UnsavedChoice { save, discard, cancel }

/// The one unsaved-changes question of the app: Save & Continue / Discard Changes / Cancel.
Future<UnsavedChoice> askUnsavedChanges(BuildContext context) async {
  final l = context.l10n;
  final c = context.pc;
  final r = await showPdfNovaSheet<UnsavedChoice>(
    context,
    builder: (ctx) => PdfNovaSheetBody(
      icon: Icons.edit_note_rounded,
      iconColor: c.brand,
      title: l.unsavedTitle,
      message: l.unsavedBody,
      primary: PdfNovaPrimaryButton(label: l.unsavedSave, icon: Icons.save_outlined, onPressed: () => Navigator.pop(ctx, UnsavedChoice.save)),
      secondary: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          PdfNovaSecondaryButton(label: l.unsavedDiscard, foreground: c.error, onPressed: () => Navigator.pop(ctx, UnsavedChoice.discard)),
          const SizedBox(height: 8),
          PdfNovaSecondaryButton(label: l.commonCancel, onPressed: () => Navigator.pop(ctx, UnsavedChoice.cancel)),
        ],
      ),
    ),
  );
  return r ?? UnsavedChoice.cancel;
}

/// Pops the route after asking about unsaved changes. [save] returns true when the changes were saved.
/// Used by screens that are not a [ToolScaffold] (the guard of ToolScaffold works the same way).
Future<void> leaveWithUnsavedChanges(BuildContext context, Future<bool> Function() save) async {
  final choice = await askUnsavedChanges(context);
  if (!context.mounted) return;
  switch (choice) {
    case UnsavedChoice.cancel:
      return;
    case UnsavedChoice.discard:
      Navigator.of(context).pop();
    case UnsavedChoice.save:
      if (await save() && context.mounted) Navigator.of(context).pop();
  }
}

/// "✓ Saved successfully  [Share] [View file]": a small card anchored above the button it points to, shown
/// right after a successful save.
class SavedActionsPopup extends StatefulWidget {
  const SavedActionsPopup({super.key, required this.onShare, required this.onView});
  final VoidCallback onShare;
  final VoidCallback? onView;

  @override
  State<SavedActionsPopup> createState() => _SavedActionsPopupState();
}

class _SavedActionsPopupState extends State<SavedActionsPopup> {
  bool _in = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) setState(() => _in = true);
    });
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final c = context.pc;
    return AnimatedSlide(
      offset: _in ? Offset.zero : const Offset(0, .25),
      duration: PMotion.base,
      curve: PMotion.curve,
      child: AnimatedOpacity(
        opacity: _in ? 1 : 0,
        duration: PMotion.base,
        child: Semantics(
          liveRegion: true,
          container: true,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.fromLTRB(12, 8, 6, 8),
                decoration: BoxDecoration(
                  color: c.card,
                  borderRadius: BorderRadius.circular(PRadius.card),
                  boxShadow: PShadow.md(c),
                  border: Border.all(color: c.border),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.check_circle_rounded, size: 20, color: c.success),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            l.savedOk,
                            maxLines: 2,
                            style: PType.labelMd.copyWith(color: c.textPrimary, fontWeight: FontWeight.w600),
                          ),
                        ),
                      ],
                    ),
                    Row(
                      children: [
                        Expanded(
                          child: TextButton.icon(
                            onPressed: widget.onShare,
                            icon: const Icon(Icons.ios_share_rounded, size: 18),
                            label: Text(l.commonShare, maxLines: 1, overflow: TextOverflow.ellipsis),
                          ),
                        ),
                        if (widget.onView != null)
                          Expanded(
                            child: TextButton.icon(
                              onPressed: widget.onView,
                              icon: const Icon(Icons.visibility_outlined, size: 18),
                              label: Text(l.viewFile, maxLines: 1, overflow: TextOverflow.ellipsis),
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
              // The pointer towards the button below.
              CustomPaint(size: const Size(18, 8), painter: _Nub(c.card, c.border)),
            ],
          ),
        ),
      ),
    );
  }
}

class _Nub extends CustomPainter {
  _Nub(this.fill, this.edge);
  final Color fill, edge;

  @override
  void paint(Canvas canvas, Size size) {
    final path = Path()
      ..moveTo(0, -1)
      ..lineTo(size.width / 2, size.height)
      ..lineTo(size.width, -1);
    canvas.drawPath(path, Paint()..color = fill);
    canvas.drawPath(
      path,
      Paint()
        ..color = edge
        ..style = PaintingStyle.stroke,
    );
    canvas.drawRect(Rect.fromLTWH(1, -2, size.width - 2, 2), Paint()..color = fill);
  }

  @override
  bool shouldRepaint(_Nub old) => old.fill != fill || old.edge != edge;
}

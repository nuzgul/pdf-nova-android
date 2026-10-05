import 'dart:async';

import 'package:flutter/material.dart';

import 'decor.dart' show AmbientMotion;
import 'tokens.dart';

/// Discovery cues for any horizontally scrolling row (chips, toolbars, thumbnails, cards). Wrap the row's
/// scroll view (SingleChildScrollView, ListView…) in it:
/// - a right arrow while there is more to the right, a left arrow once there is more to the left (at an end the
///   arrow goes); tapping an arrow scrolls most of a screen that way, swiping works as always;
/// - the content fades out under an arrow, so the arrow never sits on top of readable text;
/// - one tiny peek (the row slides [peek] pixels and settles) the first time the row is on screen, so it reads as
///   scrollable. Skipped with reduced motion, when everything fits, or once the user has scrolled.
/// - [autoScroll] (discovery rows only, never editing controls): after [autoScrollEvery] without interaction the
///   row slides a small step (about 60 % of its width, never a full page) to reveal the next items; a touch, a
///   swipe or an arrow pauses it, and it resumes after [autoScrollResume] of quiet; at the end it eases back to the
///   start. Off with reduced motion, while the row is not on screen, and whenever ambient motion is off
///   ([AmbientMotion]: battery saver, jank, app in background).
/// Right-to-left layouts mirror everything.
class PdfNovaScrollCue extends StatefulWidget {
  const PdfNovaScrollCue({
    super.key,
    required this.child,
    this.peek = 6,
    this.autoScroll = false,
    this.autoScrollEvery = const Duration(seconds: 4),
    this.autoScrollResume = const Duration(seconds: 6),
  });
  final Widget child;
  final double peek;
  final bool autoScroll;
  final Duration autoScrollEvery;
  final Duration autoScrollResume;

  @override
  State<PdfNovaScrollCue> createState() => _PdfNovaScrollCueState();
}

class _PdfNovaScrollCueState extends State<PdfNovaScrollCue> {
  ScrollPosition? _pos;
  bool _back = false, _forward = false;
  bool _peeked = false;
  bool _userMoved = false; // an arrow or a swipe moved the row: the peek never pulls it back
  bool _peeking = false; // the left arrow stays hidden during the peek
  ScrollPosition? _outer;
  Timer? _auto;
  bool _autoMoving = false; // our own step is running

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _attach());
    AmbientMotion.changes.addListener(_autoSync);
  }

  bool get _autoAllowed => widget.autoScroll && mounted && AmbientMotion.running && !MediaQuery.disableAnimationsOf(context) && !MediaQuery.accessibleNavigationOf(context);

  /// (Re)starts the auto-scroll wait: [after] from now the row takes one step, then one every [autoScrollEvery].
  void _autoArm([Duration? after]) {
    _auto?.cancel();
    _auto = null;
    if (_autoAllowed) _auto = Timer(after ?? widget.autoScrollEvery, _autoStep);
  }

  void _autoSync() {
    if (!_autoAllowed) {
      _auto?.cancel();
      _auto = null;
    } else if (_auto == null && !_autoMoving) {
      _autoArm();
    }
  }

  /// The user touched, swiped or used an arrow: pause, and resume after a quiet [autoScrollResume].
  void _autoPause() {
    if (widget.autoScroll) _autoArm(widget.autoScrollResume);
  }

  Future<void> _autoStep() async {
    _auto = null;
    if (!mounted) return;
    // The row's scroll view may have been rebuilt since the last step (its old position is disposed): use the live one.
    final p = _find();
    if (p != _pos) {
      _pos?.removeListener(_update);
      _pos = p?..addListener(_update);
    }
    if (!_autoAllowed || p == null || !p.hasContentDimensions || p.maxScrollExtent <= 0) return _autoArm();
    // Only a row that is visible (its tab / route on screen, the row inside the screen) moves.
    final box = context.findRenderObject() as RenderBox?;
    final onScreen = TickerMode.valuesOf(context).enabled && box != null && box.attached && box.hasSize && _visible(box);
    if (!onScreen || p.isScrollingNotifier.value || _peeking) return _autoArm();
    final atEnd = p.pixels >= p.maxScrollExtent - 1;
    final to = atEnd ? p.minScrollExtent : (p.pixels + p.viewportDimension * .6).clamp(p.minScrollExtent, p.maxScrollExtent);
    _autoMoving = true;
    try {
      await p.animateTo(
        to,
        duration: Duration(milliseconds: atEnd ? 1400 : 900),
        curve: Curves.easeInOutCubic,
      );
    } finally {
      _autoMoving = false;
      if (mounted && _auto == null) _autoArm();
    }
  }

  bool _visible(RenderBox box) {
    final top = box.localToGlobal(Offset.zero).dy;
    return top + box.size.height > 0 && top < MediaQuery.sizeOf(context).height;
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final outer = Scrollable.maybeOf(context, axis: Axis.vertical)?.position;
    if (outer != _outer) {
      _outer?.removeListener(_maybePeek);
      _outer = _peeked ? null : outer
        ?..addListener(_maybePeek);
    }
  }

  @override
  void didUpdateWidget(PdfNovaScrollCue old) {
    super.didUpdateWidget(old);
    if (old.autoScroll != widget.autoScroll) _autoSync();
  }

  @override
  void dispose() {
    _auto?.cancel();
    AmbientMotion.changes.removeListener(_autoSync);
    _outer?.removeListener(_maybePeek);
    _pos?.removeListener(_update);
    super.dispose();
  }

  /// The first horizontal scrollable below this widget.
  ScrollPosition? _find() {
    ScrollPosition? found;
    void visit(Element e) {
      if (found != null) return;
      if (e is StatefulElement && e.state is ScrollableState) {
        final s = e.state as ScrollableState;
        if (s.position.axis == Axis.horizontal) {
          found = s.position;
          return;
        }
      }
      e.visitChildElements(visit);
    }

    if (mounted) context.visitChildElements(visit);
    return found;
  }

  void _attach() {
    if (!mounted) return;
    final p = _find();
    if (p != _pos) {
      _pos?.removeListener(_update);
      _pos = p?..addListener(_update);
    }
    _update();
    _maybePeek();
    if (_auto == null && !_autoMoving) _autoArm();
  }

  void _update() {
    final p = _pos;
    if (!mounted || p == null || !p.hasContentDimensions) return;
    final back = !_peeking && p.pixels > p.minScrollExtent + 1, forward = p.pixels < p.maxScrollExtent - 1;
    if (back != _back || forward != _forward) {
      setState(() {
        _back = back;
        _forward = forward;
      });
    }
  }

  /// Peeks once, when at least part of the row is on screen (in a visible route or tab).
  void _maybePeek() {
    final pos = _pos;
    if (_peeked || !mounted || pos == null || !pos.hasContentDimensions) return;
    if (pos.maxScrollExtent <= 0 || MediaQuery.disableAnimationsOf(context) || widget.peek <= 0) return;
    if (!TickerMode.valuesOf(context).enabled) return; // an offstage tab or a covered route
    final box = context.findRenderObject() as RenderBox?;
    if (box == null || !box.attached || !box.hasSize) return;
    final top = box.localToGlobal(Offset.zero).dy;
    if (top + box.size.height <= 0 || top >= MediaQuery.sizeOf(context).height * .92) return;
    _peeked = true;
    _outer?.removeListener(_maybePeek);
    _outer = null;
    // The row may have been rebuilt or left meanwhile: only the scroll view that is still on screen is moved.
    bool live(ScrollPosition p) => mounted && _find() == p;
    Future.delayed(const Duration(milliseconds: 450), () async {
      final p = _pos;
      if (p == null || !live(p) || !p.hasContentDimensions) return;
      if (_userMoved || p.pixels != p.minScrollExtent || p.isScrollingNotifier.value) return; // the user got there first
      _peeking = true;
      try {
        await p.animateTo(p.minScrollExtent + widget.peek.clamp(0, p.maxScrollExtent), duration: const Duration(milliseconds: 260), curve: Curves.easeOutCubic);
        if (live(p) && !_userMoved) await p.animateTo(p.minScrollExtent, duration: const Duration(milliseconds: 320), curve: Curves.easeInOutCubic);
      } finally {
        _peeking = false;
        if (mounted) _update();
      }
    });
  }

  void _page(bool forward) {
    final p = _find() ?? _pos;
    if (p == null || !p.hasContentDimensions) return;
    _userMoved = true;
    _peeking = false;
    _autoPause();
    final to = (p.pixels + (forward ? 1 : -1) * p.viewportDimension * .75).clamp(p.minScrollExtent, p.maxScrollExtent);
    p.animateTo(to, duration: MediaQuery.disableAnimationsOf(context) ? const Duration(milliseconds: 1) : PMotion.slow, curve: PMotion.curve);
  }

  @override
  Widget build(BuildContext context) => NotificationListener<ScrollStartNotification>(
    onNotification: (n) {
      if (n.metrics.axis == Axis.horizontal && n.dragDetails != null) {
        _userMoved = true;
        _autoPause();
      }
      return false;
    },
    child: NotificationListener<ScrollMetricsNotification>(
      onNotification: (n) {
        if (n.metrics.axis == Axis.horizontal) WidgetsBinding.instance.addPostFrameCallback((_) => _attach());
        return false;
      },
      child: Listener(
        onPointerDown: (_) {
          if (!widget.autoScroll) return;
          _autoPause();
          final p = _pos;
          if (_autoMoving && p != null) p.jumpTo(p.pixels); // a finger on the row stops our step where it is
        },
        child: Stack(
          alignment: AlignmentDirectional.centerStart, // a short row starts at the leading edge, like any list
          children: [
            ShaderMask(
              blendMode: BlendMode.dstIn,
              shaderCallback: (rect) {
                final rtl = Directionality.of(context) == TextDirection.rtl;
                final (left, right) = rtl ? (_forward, _back) : (_back, _forward);
                final f = rect.width <= 0 ? 0.0 : (40 / rect.width).clamp(0.0, .3);
                return LinearGradient(
                  colors: [left ? Colors.transparent : Colors.black, Colors.black, Colors.black, right ? Colors.transparent : Colors.black],
                  stops: [0, f, 1 - f, 1],
                ).createShader(rect);
              },
              child: widget.child,
            ),
            PositionedDirectional(
              start: 2,
              child: _Arrow(key: const ValueKey('hscroll-back'), visible: _back, forward: false, onTap: () => _page(false)),
            ),
            PositionedDirectional(
              end: 2,
              child: _Arrow(key: const ValueKey('hscroll-forward'), visible: _forward, forward: true, onTap: () => _page(true)),
            ),
          ],
        ),
      ),
    ),
  );
}

/// A horizontally scrolling row of [children] with the [PdfNovaScrollCue] arrows and peek.
/// [rows] > 1 lays the children out in that many rows (in order, filled row by row) that scroll together.
class PdfNovaHScroll extends StatelessWidget {
  const PdfNovaHScroll({super.key, required this.children, this.rows = 1, this.spacing = 8, this.runSpacing = 8, this.padding = EdgeInsets.zero, this.peek = 6, this.autoScroll = false});

  /// Discovery rows only: see [PdfNovaScrollCue.autoScroll].
  final bool autoScroll;
  final List<Widget> children;
  final int rows;
  final double spacing;
  final double runSpacing;
  final EdgeInsetsGeometry padding;
  final double peek; // how far the first-view peek slides, in logical pixels

  @override
  Widget build(BuildContext context) {
    final perRow = (children.length / rows).ceil();
    Widget row(List<Widget> items) => Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (final (i, w) in items.indexed) ...[if (i > 0) SizedBox(width: spacing), w],
      ],
    );
    final lines = [for (var r = 0; r < rows && r * perRow < children.length; r++) children.sublist(r * perRow, ((r + 1) * perRow).clamp(0, children.length))];
    return PdfNovaScrollCue(
      peek: peek,
      autoScroll: autoScroll,
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        padding: padding,
        child: lines.length == 1
            ? row(lines.single)
            : Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (final (i, items) in lines.indexed) ...[if (i > 0) SizedBox(height: runSpacing), row(items)],
                ],
              ),
      ),
    );
  }
}

class _Arrow extends StatelessWidget {
  const _Arrow({super.key, required this.visible, required this.forward, required this.onTap});
  final bool visible;
  final bool forward;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.pc;
    // Decorative for screen readers: the row itself scrolls with the standard accessibility actions.
    return ExcludeSemantics(
      child: IgnorePointer(
        ignoring: !visible,
        child: AnimatedOpacity(
          opacity: visible ? 1 : 0,
          duration: PMotion.base,
          child: GestureDetector(
            onTap: onTap,
            behavior: HitTestBehavior.opaque,
            child: Padding(
              padding: const EdgeInsets.all(4),
              // A primary control: red disc, white chevron, a soft red lift.
              child: Container(
                width: 28,
                height: 28,
                decoration: BoxDecoration(
                  color: c.brandStrong,
                  shape: BoxShape.circle,
                  boxShadow: [BoxShadow(color: c.brandStrong.withValues(alpha: .30), blurRadius: 10, offset: const Offset(0, 3), spreadRadius: -2)],
                ),
                child: Icon(forward ? Icons.chevron_right_rounded : Icons.chevron_left_rounded, size: 20, color: c.brandOn),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

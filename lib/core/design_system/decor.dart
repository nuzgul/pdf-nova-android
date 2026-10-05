import 'dart:async';
import 'dart:io' show Platform;
import 'dart:math' as math;
import 'dart:ui' show FramePhase, FrameTiming;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';

import 'tokens.dart';

/// Where the background decoration is drawn. One family of shapes; each place has its own composition.
/// [workflow] sits behind every tool screen (ToolScaffold, Read Aloud…) and is the quietest.
enum DecorStyle { home, tools, files, settings, workflow, banner }

/// Session switch for ambient (purely decorative) motion: the slowly turning / breathing / drifting background
/// shapes. Motion stops — and the background stays static — when:
/// - the user asked for reduced motion ([MediaQuery.disableAnimationsOf] / [MediaQuery.accessibleNavigationOf]),
///   checked per widget;
/// - Android battery saver is on (queried at start and on every resume);
/// - frame timings show jank while a decoration animates: more than 10 % of the frames of a 2 s window over the
///   60 Hz budget (build or raster) — then it stays static for the rest of the session;
/// - the app is not in the foreground, or the screen is not visible (TickerMode).
abstract final class AmbientMotion {
  /// False once the session turned decorative motion off ([offReason] says why).
  static final allowed = ValueNotifier<bool>(true);

  /// 'jank' or 'powerSave' once [allowed] went false.
  static String? offReason;

  /// Tests and the perf run: true / false forces motion on / off whatever the session guards say (reduced motion
  /// still wins). Null: normal behaviour.
  static bool? get debugForce => _force;
  static set debugForce(bool? v) {
    _force = v;
    _forced.value++; // decorations and carousels re-check at once
  }

  static bool? _force;
  static final _forced = ValueNotifier<int>(0);

  /// Widget tests run static unless they opt in ([debugForce] or this), so pumpAndSettle and frame-exact tests
  /// are not disturbed by an endless background animation.
  static bool enabledByDefault = !Platform.environment.containsKey('FLUTTER_TEST');

  static const frameBudget = Duration(microseconds: 16667);
  static const _window = 2000000; // µs
  static final _foreground = ValueNotifier<bool>(true);
  static int _active = 0;
  static int _frames = 0, _slow = 0;
  static int? _windowStart;
  static bool _started = false;

  /// Notifies when [running] may have changed.
  static Listenable get changes => _changes;
  static final _changes = Listenable.merge([allowed, _foreground, _forced]);

  /// Whether ambient motion may run now (each decoration also checks reduced motion and its visibility).
  static bool get running => (debugForce ?? (enabledByDefault && allowed.value)) && _foreground.value;

  /// Number of decorations animating right now.
  static int get activeCount => _active;

  /// Turns motion off for the session.
  static void stop(String reason) {
    if (!allowed.value) return;
    offReason = reason;
    allowed.value = false;
  }

  @visibleForTesting
  static void debugReset() {
    allowed.value = true;
    offReason = null;
    debugForce = null;
    _frames = _slow = 0;
    _windowStart = null;
  }

  static void _ensureStarted() {
    if (_started) return;
    _started = true;
    SchedulerBinding.instance.addTimingsCallback(reportTimings);
    AppLifecycleListener(
      onStateChange: (s) {
        _foreground.value = s == AppLifecycleState.resumed;
        if (s == AppLifecycleState.resumed) _checkPowerSave();
      },
    );
    _checkPowerSave();
  }

  static Future<void> _checkPowerSave() async {
    if (kIsWeb || !Platform.isAndroid) return;
    try {
      final saver = await const MethodChannel('pdfnova/intent').invokeMethod<bool>('powerSave') ?? false;
      if (saver) {
        stop('powerSave');
      } else if (offReason == 'powerSave') {
        offReason = null; // battery saver switched off again: motion may come back (jank stays final)
        allowed.value = true;
      }
    } on Object {
      // no answer (older build): leave motion as it is
    }
  }

  /// Fed by [SchedulerBinding.addTimingsCallback]; public so tests can replay frame timings.
  @visibleForTesting
  static void reportTimings(List<FrameTiming> timings) {
    if (_active == 0 || !allowed.value) return;
    for (final t in timings) {
      final at = t.timestampInMicroseconds(FramePhase.vsyncStart);
      _windowStart ??= at;
      _frames++;
      if (t.buildDuration > frameBudget || t.rasterDuration > frameBudget) _slow++;
      if (at - _windowStart! >= _window) {
        if (_frames >= 6 && _slow * 10 > _frames) stop('jank'); // a slow device delivers few frames: 6 are enough
        _frames = _slow = 0;
        _windowStart = null;
      }
    }
  }
}

/// Quiet geometric background behind a screen's content: soft glows, cropped discs, arcs, a long curve and a small
/// dot grid in the primary red with the supporting iris and a warm accent, at low opacity and cut by the screen
/// edges. Two or three of the shapes move very slowly (a 60 s turn, a 26 s breath, a 34 s drift): each sits on its
/// own cached layer and only its transform changes (≈20 updates a second), so the background is never repainted
/// while it moves. Purely decorative: it never takes taps and is hidden from accessibility.
class PdfNovaDecor extends StatefulWidget {
  const PdfNovaDecor({super.key, required this.style, this.onDark = false});
  final DecorStyle style;

  /// Drawn over a dark / brand surface (the CTA banner): white shapes, never animated.
  final bool onDark;

  @override
  State<PdfNovaDecor> createState() => _PdfNovaDecorState();
}

class _PdfNovaDecorState extends State<PdfNovaDecor> {
  static const _tick = Duration(milliseconds: 50);
  final _phase = ValueNotifier<double>(0); // seconds of motion so far
  final _clock = Stopwatch();
  Timer? _timer;
  bool _wanted = false;

  @override
  void initState() {
    super.initState();
    AmbientMotion._ensureStarted();
    AmbientMotion.changes.addListener(_sync);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _wanted = !widget.onDark && widget.style != DecorStyle.banner && !MediaQuery.disableAnimationsOf(context) && !MediaQuery.accessibleNavigationOf(context) && TickerMode.valuesOf(context).enabled;
    _sync();
  }

  void _sync() {
    final on = _wanted && AmbientMotion.running;
    if (on == (_timer != null)) return;
    if (on) {
      _clock.start();
      _timer = Timer.periodic(_tick, (_) => _phase.value = _clock.elapsedMicroseconds / 1e6);
      AmbientMotion._active++;
    } else {
      _timer!.cancel();
      _timer = null;
      _clock.stop();
      AmbientMotion._active--;
    }
  }

  @override
  void dispose() {
    AmbientMotion.changes.removeListener(_sync);
    if (_timer != null) {
      _timer!.cancel();
      AmbientMotion._active--;
    }
    _phase.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.pc;
    final dark = Theme.of(context).brightness == Brightness.dark;
    final ink = _Ink(c.brand, c.iris, onDark: widget.onDark, dark: dark);
    final shapes = _families[widget.style]!;
    return IgnorePointer(
      child: ExcludeSemantics(
        child: RepaintBoundary(
          child: LayoutBuilder(
            builder: (context, box) {
              final size = box.biggest;
              if (!size.isFinite || size.isEmpty) return const SizedBox.shrink();
              return Stack(
                fit: StackFit.expand,
                children: [
                  // Own layer: a moving shape's transform repaints this Stack, not the static picture.
                  RepaintBoundary(
                    child: CustomPaint(
                      painter: _ShapesPainter([
                        for (final s in shapes)
                          if (s.motion == _Motion.none) s,
                      ], ink),
                    ),
                  ),
                  for (final s in shapes)
                    if (s.motion != _Motion.none)
                      _Moving(
                        phase: _phase,
                        shape: s,
                        size: size,
                        child: RepaintBoundary(child: CustomPaint(painter: _ShapesPainter([s], ink))),
                      ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

/// One moving shape: the transform follows the phase; its picture is cached below in a RepaintBoundary.
class _Moving extends StatelessWidget {
  const _Moving({required this.phase, required this.shape, required this.size, required this.child});
  final ValueListenable<double> phase;
  final _Shape shape;
  final Size size;
  final Widget child;

  @override
  Widget build(BuildContext context) => ValueListenableBuilder<double>(
    valueListenable: phase,
    builder: (_, t, child) {
      final p = shape.pivot(size);
      final a = 2 * math.pi * t / shape.period;
      final m = switch (shape.motion) {
        _Motion.spin =>
          Matrix4.identity()
            ..translateByDouble(p.dx, p.dy, 0, 1)
            ..rotateZ(a)
            ..translateByDouble(-p.dx, -p.dy, 0, 1),
        _Motion.breathe =>
          Matrix4.identity()
            ..translateByDouble(p.dx, p.dy, 0, 1)
            ..scaleByDouble(1 + .06 * math.sin(a), 1 + .06 * math.sin(a), 1, 1)
            ..translateByDouble(-p.dx, -p.dy, 0, 1),
        _Motion.drift => Matrix4.translationValues(12 * math.sin(a), 8 * math.cos(a * .77), 0),
        _Motion.none => Matrix4.identity(),
      };
      return Transform(transform: m, child: child);
    },
    child: child,
  );
}

enum _Motion { none, spin, breathe, drift }

/// The decoration's colours: primary red, supporting iris and a warm accent; alpha lifted on dark, white on a
/// brand surface.
class _Ink {
  _Ink(this.brand, this.iris, {required this.onDark, required this.dark});
  final Color brand, iris;
  final bool onDark, dark;
  static const warm = Color(0xFFF59E0B);

  Color of(Color col, double alpha) => (onDark ? Colors.white : col).withValues(alpha: (alpha * (onDark ? 1.6 : (dark ? 1.5 : 1))).clamp(0, 1));
}

typedef _Paint = void Function(Canvas canvas, Size s, _Ink ink);

class _Shape {
  const _Shape(this.paint, {this.motion = _Motion.none, this.period = 40, this.at});
  final _Paint paint;
  final _Motion motion;
  final double period; // seconds per cycle
  final Offset Function(Size s)? at; // the pivot of a spin / breath

  Offset pivot(Size s) => at?.call(s) ?? Offset.zero;
}

class _ShapesPainter extends CustomPainter {
  _ShapesPainter(this.shapes, this.ink);
  final List<_Shape> shapes;
  final _Ink ink;

  @override
  void paint(Canvas canvas, Size size) {
    for (final s in shapes) {
      s.paint(canvas, size, ink);
    }
  }

  @override
  bool shouldRepaint(_ShapesPainter old) => old.ink.brand != ink.brand || old.ink.iris != ink.iris || old.ink.dark != ink.dark || old.ink.onDark != ink.onDark || !listEquals(old.shapes, shapes);
}

// ── Primitives ─────────────────────────────────────────────────────────────────────────────────────────────────

/// A soft glow: the colour at [alpha] in the middle, fading to nothing at the rim.
void _glow(Canvas c, Offset o, double r, Color col) =>
    c.drawCircle(o, r, Paint()..shader = RadialGradient(colors: [col, col.withValues(alpha: 0)], stops: const [0, 1]).createShader(Rect.fromCircle(center: o, radius: r)));

void _disc(Canvas c, Offset o, double r, Color col) => c.drawCircle(o, r, Paint()..color = col);

Paint _stroke(Color col, double w) => Paint()
  ..style = PaintingStyle.stroke
  ..strokeWidth = w
  ..strokeCap = StrokeCap.round
  ..color = col;

void _ring(Canvas c, Offset o, double r, Color col, [double w = 1.2]) => c.drawCircle(o, r, _stroke(col, w));

void _arc(Canvas c, Offset o, double r, double start, double sweep, Color col, [double w = 1.6]) =>
    c.drawArc(Rect.fromCircle(center: o, radius: r), start * math.pi, sweep * math.pi, false, _stroke(col, w));

/// A small dot at angle [turn] (in π) on the circle (o, r): marks the end of an arc.
void _bead(Canvas c, Offset o, double r, double turn, double size, Color col) => _disc(c, o + Offset(math.cos(turn * math.pi), math.sin(turn * math.pi)) * r, size, col);

void _dots(Canvas c, Offset o, int cols, int rows, Color col, {double gap = 11, double r = 1.5}) {
  final p = Paint()..color = col;
  for (var y = 0; y < rows; y++) {
    for (var x = 0; x < cols; x++) {
      c.drawCircle(o + Offset(x * gap, y * gap), r, p);
    }
  }
}

void _curve(Canvas c, List<Offset> pts, Color col, [double w = 1.2]) => c.drawPath(
  Path()
    ..moveTo(pts[0].dx, pts[0].dy)
    ..cubicTo(pts[1].dx, pts[1].dy, pts[2].dx, pts[2].dy, pts[3].dx, pts[3].dy),
  _stroke(col, w),
);

// ── Compositions ───────────────────────────────────────────────────────────────────────────────────────────────

/// An orbit: two arcs of one circle in red and iris with a bead at the red arc's end; turns around its centre.
_Shape _orbit(Offset Function(Size s) at, double Function(Size s) radius, {double alpha = 1, double period = 60}) => _Shape(
  (c, s, ink) {
    final o = at(s), r = radius(s);
    _arc(c, o, r, .9, .55, ink.of(ink.brand, .20 * alpha));
    _arc(c, o, r, 1.62, .26, ink.of(ink.iris, .18 * alpha));
    _bead(c, o, r, 1.45, 3.2, ink.of(ink.brand, .34 * alpha));
    _arc(c, o, r * .78, .1, .34, ink.of(ink.iris, .12 * alpha), 1.1);
  },
  motion: _Motion.spin,
  period: period,
  at: at,
);

/// A breathing disc with a fine outer ring.
_Shape _breath(Offset Function(Size s) at, double Function(Size s) radius, {double alpha = 1, Color Function(_Ink ink)? color}) => _Shape(
  (c, s, ink) {
    final o = at(s), r = radius(s), col = color?.call(ink) ?? ink.iris;
    _disc(c, o, r, ink.of(col, .055 * alpha));
    _ring(c, o, r * 1.24, ink.of(col, .11 * alpha), 1);
  },
  motion: _Motion.breathe,
  period: 26,
  at: at,
);

/// A small drifting ring with a dot inside.
_Shape _float(Offset Function(Size s) at, {double alpha = 1}) => _Shape(
  (c, s, ink) {
    final o = at(s);
    _ring(c, o, 17, ink.of(ink.brand, .20 * alpha), 1.8);
    _disc(c, o, 3, ink.of(ink.brand, .26 * alpha));
  },
  motion: _Motion.drift,
  period: 34,
);

final _families = {for (final s in DecorStyle.values) s: _compose(s)};

List<_Shape> _compose(DecorStyle style) => switch (style) {
  DecorStyle.home => [
    _Shape((c, s, ink) {
      final w = s.width, h = s.height;
      _glow(c, Offset(w * 1.02, -h * .02), w * .7, ink.of(ink.brand, .11));
      _disc(c, Offset(-w * .2, h * .84), w * .44, ink.of(ink.iris, .045));
      _curve(c, [Offset(-10, h * .34), Offset(w * .36, h * .25), Offset(w * .6, h * .63), Offset(w + 10, h * .5)], ink.of(ink.brand, .075));
      _dots(c, Offset(w - 12, h * .25), 4, 4, ink.of(ink.iris, .24));
      _arc(c, Offset(w + 12, h + 12), w * .4, 1, .5, ink.of(_Ink.warm, .16), 1.3);
    }),
    _orbit((s) => Offset(s.width * .93, s.height * .055), (s) => s.width * .36),
    _breath((s) => Offset(-s.width * .04, s.height * .52), (s) => s.width * .22),
    _float((s) => Offset(s.width * .86, s.height * .72)),
  ],
  DecorStyle.tools => [
    _Shape((c, s, ink) {
      final w = s.width, h = s.height;
      _glow(c, Offset(-w * .05, -h * .02), w * .62, ink.of(ink.brand, .09));
      _disc(c, Offset(w * 1.18, h * .62), w * .38, ink.of(ink.iris, .045));
      _curve(c, [Offset(w + 10, h * .28), Offset(w * .62, h * .2), Offset(w * .4, h * .58), Offset(-10, h * .47)], ink.of(ink.brand, .065));
      _dots(c, Offset(w * .08, h * .3), 4, 3, ink.of(ink.iris, .2));
    }),
    _orbit((s) => Offset(s.width * .06, s.height * .05), (s) => s.width * .32),
    _breath((s) => Offset(s.width * 1.03, s.height * .42), (s) => s.width * .2, color: (ink) => ink.brand),
    _float((s) => Offset(s.width * .12, s.height * .8)),
  ],
  DecorStyle.files => [
    _Shape((c, s, ink) {
      final w = s.width, h = s.height;
      _glow(c, Offset(w * 1.05, h * .98), w * .66, ink.of(ink.brand, .09));
      _disc(c, Offset(-w * .16, -h * .03), w * .36, ink.of(ink.iris, .05));
      _dots(c, Offset(w * .82, h * .06), 4, 3, ink.of(ink.iris, .2));
      _arc(c, Offset(-w * .1, h * .7), w * .3, 1.55, .6, ink.of(_Ink.warm, .15), 1.3);
    }),
    _orbit((s) => Offset(s.width * 1.0, s.height * .42), (s) => s.width * .3),
    _breath((s) => Offset(s.width * .02, s.height * .3), (s) => s.width * .18),
  ],
  DecorStyle.settings => [
    _Shape((c, s, ink) {
      final w = s.width, h = s.height;
      _glow(c, Offset(w * 1.04, -h * .02), w * .6, ink.of(ink.iris, .08));
      _disc(c, Offset(-w * .22, h * .9), w * .4, ink.of(ink.brand, .04));
      _dots(c, Offset(w * .06, h * .52), 3, 3, ink.of(ink.iris, .18));
    }),
    _orbit((s) => Offset(s.width * .95, s.height * .06), (s) => s.width * .3, alpha: .8),
  ],
  // Behind tool controls: the quietest member, shapes kept to the edges.
  DecorStyle.workflow => [
    _Shape((c, s, ink) {
      final w = s.width, h = s.height;
      _glow(c, Offset(w * 1.04, -h * .03), w * .58, ink.of(ink.brand, .075));
      _disc(c, Offset(-w * .24, h * .96), w * .42, ink.of(ink.iris, .04));
      _dots(c, Offset(w * .9, h * .58), 2, 4, ink.of(ink.iris, .16));
    }),
    _orbit((s) => Offset(s.width * .97, s.height * .04), (s) => s.width * .28, alpha: .75),
    _breath((s) => Offset(-s.width * .02, s.height * .66), (s) => s.width * .16, alpha: .8),
  ],
  DecorStyle.banner => [
    _Shape((c, s, ink) {
      final w = s.width, h = s.height;
      _disc(c, Offset(w + 10, -20), 90, ink.of(Colors.white, .10));
      _ring(c, Offset(w - 30, h + 30), 64, ink.of(Colors.white, .12), 1.4);
      _arc(c, Offset(w * .2, h + 60), 110, 1.1, .6, ink.of(Colors.white, .14), 2);
      _dots(c, Offset(w - 70, 18), 3, 3, ink.of(Colors.white, .22));
    }),
  ],
};

/// [child] with the [style] background family behind it (tool screens, Read Aloud…).
class PdfNovaBackdrop extends StatelessWidget {
  const PdfNovaBackdrop({super.key, required this.style, required this.child});
  final DecorStyle style;
  final Widget child;

  @override
  Widget build(BuildContext context) => Stack(
    children: [
      Positioned.fill(child: PdfNovaDecor(style: style)),
      child,
    ],
  );
}

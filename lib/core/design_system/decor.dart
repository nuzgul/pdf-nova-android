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

/// Session switch for ambient (purely decorative) motion: the slowly turning / drifting background shapes (a ring and
/// a pair of lines on the main tabs only, owner round 9 #31: tool, editor and scanner screens never move). Motion
/// stops — and the background stays static — when:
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

/// Quiet geometric background behind a screen's content (owner, round 9 #30): soft glows, cropped discs and layered
/// lenses, concentric and split rings with dial ticks, arcs, bundles of long curves, fans of hairlines and small dot
/// grids, in the primary red (an occasional bead or arc at higher strength) with the supporting iris, a warm accent
/// and a neutral grey for the line work, all at low opacity and cut by the screen edges. The main tabs carry the
/// most; [DecorStyle.workflow] (behind every tool) is the quietest and fully static, so the PDF stays the focus.
/// On the main tabs one ring turns (a 60 s turn) and one pair of lines drifts (34 s) (owner, round 9 #31): each
/// sits on its own cached layer and only its transform changes (≈20 updates a second), so the picture is never
/// re-recorded while it moves and the screen content above never repaints. Purely decorative: it never takes taps
/// and is hidden from accessibility.
class PdfNovaDecor extends StatefulWidget {
  const PdfNovaDecor({super.key, required this.style, this.onDark = false});
  final DecorStyle style;

  /// Drawn over a dark / brand surface (the CTA banner): white shapes, never animated.
  final bool onDark;

  /// How many times a decoration picture was recorded: the static layers and the moving layers (round 9 #36 test:
  /// a turning ring must not record anything again after its first frame).
  @visibleForTesting
  static int debugStaticPaints = 0, debugMovingPaints = 0;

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
    _wanted = !widget.onDark && _families[widget.style]!.any((s) => s.motion != _Motion.none) && !MediaQuery.disableAnimationsOf(context) && !MediaQuery.accessibleNavigationOf(context) && TickerMode.valuesOf(context).enabled;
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
    final ink = _Ink(c.brand, c.iris, c.textTertiary, onDark: widget.onDark, dark: dark);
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
                      isComplex: true, // many strokes and gradients, painted once: let the raster cache keep the result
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
                        child: RepaintBoundary(child: CustomPaint(isComplex: true, painter: _ShapesPainter([s], ink))),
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
        _Motion.drift => Matrix4.translationValues(12 * math.sin(a), 8 * math.cos(a * .77), 0),
        _Motion.none => Matrix4.identity(),
      };
      return Transform(transform: m, child: child);
    },
    child: child,
  );
}

enum _Motion { none, spin, drift }

/// The decoration's colours: primary red, supporting iris, a warm accent and the neutral grey of the line work; alpha
/// lifted on dark, white on a brand surface.
class _Ink {
  _Ink(this.brand, this.iris, this.neutral, {required this.onDark, required this.dark});
  final Color brand, iris, neutral;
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
  final Offset Function(Size s)? at; // the pivot of a spin

  Offset pivot(Size s) => at?.call(s) ?? Offset.zero;
}

class _ShapesPainter extends CustomPainter {
  _ShapesPainter(this.shapes, this.ink) : moving = shapes.any((s) => s.motion != _Motion.none);
  final List<_Shape> shapes;
  final _Ink ink;
  final bool moving;

  @override
  void paint(Canvas canvas, Size size) {
    moving ? PdfNovaDecor.debugMovingPaints++ : PdfNovaDecor.debugStaticPaints++;
    for (final s in shapes) {
      s.paint(canvas, size, ink);
    }
  }

  @override
  bool shouldRepaint(_ShapesPainter old) => old.ink.brand != ink.brand || old.ink.iris != ink.iris || old.ink.neutral != ink.neutral || old.ink.dark != ink.dark || old.ink.onDark != ink.onDark || !listEquals(old.shapes, shapes);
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

Color _fade(Color col, double k) => col.withValues(alpha: col.a * k);

/// Concentric rings round [o]; each ring is [fade] times as strong as the one inside it.
void _rings(Canvas c, Offset o, List<double> radii, Color col, {double w = 1, double fade = .8}) {
  var k = 1.0;
  for (final r in radii) {
    _ring(c, o, r, _fade(col, k), w);
    k *= fade;
  }
}

/// A ring drawn as [parts] arcs with a gap of [gap] (in π) between them, the first one starting at [turn] (in π).
void _split(Canvas c, Offset o, double r, Color col, {int parts = 3, double gap = .14, double turn = 0, double w = 1}) {
  final span = 2 / parts;
  for (var i = 0; i < parts; i++) {
    _arc(c, o, r, turn + i * span, span - gap, col, w);
  }
}

/// Fine radial ticks along an arc of the circle (o, r), like a dial: [n] + 1 of them, every fifth one longer.
void _ticks(Canvas c, Offset o, double r, double start, double sweep, int n, Color col, {double len = 4, double w = 1}) {
  final p = Path();
  for (var i = 0; i <= n; i++) {
    final a = (start + sweep * i / n) * math.pi, d = Offset(math.cos(a), math.sin(a)), l = i % 5 == 0 ? len * 1.8 : len;
    p
      ..moveTo(o.dx + d.dx * r, o.dy + d.dy * r)
      ..lineTo(o.dx + d.dx * (r + l), o.dy + d.dy * (r + l));
  }
  c.drawPath(p, _stroke(col, w));
}

/// A fan of [n] parallel hairlines pointing along [angle] (in π), starting on a line through [o] that steps [gap]
/// sideways; the lengths swell and ebb up to [len], so the block reads as a soft lens, not a stripe pattern.
void _fan(Canvas c, Offset o, double angle, int n, double gap, double len, Color col, [double w = 1]) {
  final d = Offset(math.cos(angle * math.pi), math.sin(angle * math.pi)), side = Offset(-d.dy, d.dx);
  final p = Path();
  for (var i = 0; i < n; i++) {
    final l = len * (.4 + .6 * math.sin(math.pi * (i + .5) / n)), a = o + side * (i * gap);
    p
      ..moveTo(a.dx, a.dy)
      ..lineTo(a.dx + d.dx * l, a.dy + d.dy * l);
  }
  c.drawPath(p, _stroke(col, w));
}

/// [n] copies of one long curve, [gap] apart and a little fainter each: layered flowing lines.
void _flow(Canvas c, List<Offset> pts, int n, double gap, Color col, [double w = 1]) {
  for (var i = 0; i < n; i++) {
    _curve(c, [for (final p in pts) p + Offset(0, i * gap)], _fade(col, 1 - i * .25), w);
  }
}

// ── Compositions ───────────────────────────────────────────────────────────────────────────────────────────────

/// An orbit: two arcs of one circle in red and iris with a bead at the red arc's end, a short dial of ticks and an
/// inner hairline arc. Turns around its centre when [turns] (the one ring that moves on the main tabs).
_Shape _orbit(Offset Function(Size s) at, double Function(Size s) radius, {double alpha = 1, double period = 60, bool turns = true}) => _Shape(
  (c, s, ink) {
    final o = at(s), r = radius(s);
    _arc(c, o, r, .9, .55, ink.of(ink.brand, .20 * alpha));
    _arc(c, o, r, 1.62, .26, ink.of(ink.iris, .18 * alpha));
    _bead(c, o, r, 1.45, 3.2, ink.of(ink.brand, .34 * alpha));
    _arc(c, o, r * .78, .1, .34, ink.of(ink.iris, .12 * alpha), 1.1);
    _ticks(c, o, r * 1.07, .76, .32, 16, ink.of(ink.neutral, .13 * alpha));
  },
  motion: turns ? _Motion.spin : _Motion.none,
  period: period,
  at: at,
);

/// Two long hairline curves that run past both edges and slide slowly (the one line that moves on the main tabs).
_Shape _drifting(List<Offset> Function(Size s) points, Color Function(_Ink ink) color, {double alpha = 1}) => _Shape(
  (c, s, ink) => _flow(c, points(s), 2, 11, ink.of(color(ink), .11 * alpha), 1.1),
  motion: _Motion.drift,
  period: 34,
);

final _families = {for (final s in DecorStyle.values) s: _compose(s)};

List<_Shape> _compose(DecorStyle style) => switch (style) {
  // The richest: the first screen. A lens and rings bottom-left, an orbit system top-right, flowing lines through
  // the middle, a fan and a split ring with a red bead bottom-right.
  DecorStyle.home => [
    _Shape((c, s, ink) {
      final w = s.width, h = s.height, left = Offset(-w * .2, h * .84), top = Offset(w * .93, h * .055), corner = Offset(w + 12, h + 12);
      _glow(c, Offset(w * 1.02, -h * .02), w * .7, ink.of(ink.brand, .11));
      _disc(c, left, w * .44, ink.of(ink.iris, .045));
      _disc(c, Offset(w * .02, h * .97), w * .3, ink.of(ink.brand, .03));
      _rings(c, left, [w * .55, w * .66, w * .78], ink.of(ink.iris, .1), fade: .72);
      _rings(c, top, [w * .5, w * .62], ink.of(ink.iris, .08), fade: .65);
      _split(c, top, w * .74, ink.of(ink.neutral, .06), parts: 4, gap: .3, turn: .3);
      _flow(c, [Offset(-10, h * .34), Offset(w * .36, h * .25), Offset(w * .6, h * .63), Offset(w + 10, h * .5)], 3, 9, ink.of(ink.brand, .075));
      _dots(c, Offset(w - 12, h * .25), 4, 4, ink.of(ink.iris, .24));
      _fan(c, Offset(w * .6, h * .81), -.22, 9, 11, w * .36, ink.of(ink.neutral, .075));
      _arc(c, corner, w * .4, 1, .5, ink.of(_Ink.warm, .16), 1.3);
      _split(c, corner, w * .52, ink.of(ink.brand, .1), parts: 3, gap: .25, turn: .95);
      _arc(c, left, w * .55, -.36, .1, ink.of(ink.brand, .3), 2.2);
      _bead(c, left, w * .55, -.26, 3.4, ink.of(ink.brand, .4));
      _dots(c, Offset(w * .05, h * .1), 3, 2, ink.of(ink.neutral, .12), gap: 10, r: 1.3);
    }),
    _orbit((s) => Offset(s.width * .93, s.height * .055), (s) => s.width * .36),
    _drifting((s) => [Offset(-s.width * .1, s.height * .47), Offset(s.width * .3, s.height * .38), Offset(s.width * .72, s.height * .58), Offset(s.width * 1.1, s.height * .43)], (ink) => ink.iris),
  ],
  // The mirror image: orbit system top-left, a red-edged disc on the right edge, the fan bottom-left.
  DecorStyle.tools => [
    _Shape((c, s, ink) {
      final w = s.width, h = s.height, top = Offset(s.width * .06, s.height * .05), right = Offset(w * 1.03, h * .42), iris = Offset(w * 1.18, h * .62);
      _glow(c, Offset(-w * .05, -h * .02), w * .62, ink.of(ink.brand, .09));
      _disc(c, iris, w * .38, ink.of(ink.iris, .045));
      _disc(c, right, w * .2, ink.of(ink.brand, .05));
      _rings(c, right, [w * .25, w * .31, w * .38], ink.of(ink.brand, .11), fade: .72);
      _rings(c, top, [w * .46, w * .58], ink.of(ink.iris, .08), fade: .65);
      _split(c, top, w * .7, ink.of(ink.neutral, .06), parts: 4, gap: .3, turn: 1.1);
      _flow(c, [Offset(w + 10, h * .28), Offset(w * .62, h * .2), Offset(w * .4, h * .58), Offset(-10, h * .47)], 3, 9, ink.of(ink.brand, .065));
      _dots(c, Offset(w * .08, h * .3), 4, 3, ink.of(ink.iris, .2));
      _fan(c, Offset(w * .02, h * .84), -.3, 9, 11, w * .38, ink.of(ink.neutral, .075));
      _arc(c, Offset(w * .3, h * 1.04), w * .34, 1.15, .45, ink.of(_Ink.warm, .15), 1.3);
      _arc(c, right, w * .31, .62, .18, ink.of(ink.brand, .3), 2.2);
      _bead(c, right, w * .31, .8, 3.4, ink.of(ink.brand, .4));
    }),
    _orbit((s) => Offset(s.width * .06, s.height * .05), (s) => s.width * .32),
    _drifting((s) => [Offset(s.width * 1.1, s.height * .7), Offset(s.width * .7, s.height * .62), Offset(s.width * .3, s.height * .8), Offset(-s.width * .1, s.height * .68)], (ink) => ink.brand, alpha: .8),
  ],
  // Document lists sit on top: shapes stay at the edges; only the orbit turns.
  DecorStyle.files => [
    _Shape((c, s, ink) {
      final w = s.width, h = s.height, tl = Offset(-w * .16, -h * .03), left = Offset(w * .02, h * .3), orbit = Offset(w, h * .42);
      _glow(c, Offset(w * 1.05, h * .98), w * .66, ink.of(ink.brand, .09));
      _disc(c, tl, w * .36, ink.of(ink.iris, .05));
      _disc(c, Offset(w * .06, h * .02), w * .24, ink.of(ink.brand, .03));
      _rings(c, tl, [w * .44, w * .53], ink.of(ink.iris, .09), fade: .7);
      _dots(c, Offset(w * .82, h * .06), 4, 3, ink.of(ink.iris, .2));
      _arc(c, Offset(-w * .1, h * .7), w * .3, 1.55, .6, ink.of(_Ink.warm, .15), 1.3);
      _disc(c, left, w * .18, ink.of(ink.iris, .055));
      _rings(c, left, [w * .22, w * .27], ink.of(ink.iris, .1), fade: .7);
      _rings(c, orbit, [w * .42, w * .52], ink.of(ink.iris, .07), fade: .65);
      _flow(c, [Offset(-10, h * .86), Offset(w * .3, h * .78), Offset(w * .66, h * .98), Offset(w + 10, h * .88)], 3, 9, ink.of(ink.brand, .07));
      _fan(c, Offset(w * .84, h * .62), -.2, 7, 10, w * .3, ink.of(ink.neutral, .07));
      _arc(c, Offset(w * 1.05, h * .98), w * .5, 1.05, .14, ink.of(ink.brand, .26), 2);
      _bead(c, Offset(w * 1.05, h * .98), w * .5, 1.05, 3.2, ink.of(ink.brand, .36));
    }),
    _orbit((s) => Offset(s.width * 1.0, s.height * .42), (s) => s.width * .3),
  ],
  // Dense rows of text: calm, edges only.
  DecorStyle.settings => [
    _Shape((c, s, ink) {
      final w = s.width, h = s.height, top = Offset(w * .95, h * .06), bl = Offset(-w * .22, h * .9);
      _glow(c, Offset(w * 1.04, -h * .02), w * .6, ink.of(ink.iris, .08));
      _disc(c, bl, w * .4, ink.of(ink.brand, .04));
      _rings(c, bl, [w * .5, w * .6], ink.of(ink.brand, .08), fade: .7);
      _rings(c, top, [w * .4, w * .5], ink.of(ink.iris, .07), fade: .65);
      _dots(c, Offset(w * .06, h * .52), 3, 3, ink.of(ink.iris, .18));
      _fan(c, Offset(w * .8, h * .94), -.25, 7, 10, w * .26, ink.of(ink.neutral, .06));
      _bead(c, bl, w * .6, -.12, 3.2, ink.of(ink.brand, .32));
    }),
    _orbit((s) => Offset(s.width * .95, s.height * .06), (s) => s.width * .3, alpha: .8),
  ],
  // Behind tool controls and the PDF: the quietest member, shapes kept to the corners, nothing moves.
  DecorStyle.workflow => [
    _Shape((c, s, ink) {
      final w = s.width, h = s.height, top = Offset(w * .97, h * .04), bl = Offset(-w * .24, h * .96);
      _glow(c, Offset(w * 1.04, -h * .03), w * .58, ink.of(ink.brand, .075));
      _disc(c, bl, w * .42, ink.of(ink.iris, .04));
      _rings(c, bl, [w * .52, w * .62], ink.of(ink.iris, .075), fade: .65);
      _dots(c, Offset(w * .9, h * .58), 2, 4, ink.of(ink.iris, .16));
      _arc(c, top, w * .28, .9, .55, ink.of(ink.brand, .15));
      _arc(c, top, w * .28, 1.62, .26, ink.of(ink.iris, .13));
      _bead(c, top, w * .28, 1.45, 3, ink.of(ink.brand, .26));
      _rings(c, top, [w * .4, w * .5], ink.of(ink.iris, .06), fade: .65);
      _arc(c, Offset(-w * .02, h * .66), w * .2, -.45, .9, ink.of(ink.iris, .09), 1);
      _fan(c, Offset(w * .78, h * .97), -.27, 6, 10, w * .22, ink.of(ink.neutral, .05));
    }),
  ],
  DecorStyle.banner => [
    _Shape((c, s, ink) {
      final w = s.width, h = s.height;
      _disc(c, Offset(w + 10, -20), 90, ink.of(Colors.white, .10));
      _ring(c, Offset(w - 30, h + 30), 64, ink.of(Colors.white, .12), 1.4);
      _ring(c, Offset(w - 30, h + 30), 84, ink.of(Colors.white, .07), 1);
      _arc(c, Offset(w * .2, h + 60), 110, 1.1, .6, ink.of(Colors.white, .14), 2);
      _arc(c, Offset(w * .2, h + 60), 128, 1.15, .45, ink.of(Colors.white, .07), 1);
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

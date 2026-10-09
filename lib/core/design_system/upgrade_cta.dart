import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';

import 'brand_mark.dart' show sparklePath;
import 'tokens.dart';

/// Top-bar "✦ UPGRADE" pill: every 6–9 s the stars around it twinkle once while a burst of stars flies out, a light
/// shimmer sweeps across the pill and the ✦ spins; between bursts nothing is drawn (a timer rests, no frames: the
/// endless twinkle kept Home redrawing at 120 fps on a phone, round 10). The layout never moves. Nothing animates with
/// reduced motion, and offstage shell tabs (muted tickers) skip their bursts.
class PdfNovaUpgradeCta extends StatefulWidget {
  const PdfNovaUpgradeCta({super.key, required this.label, required this.semanticLabel, required this.onPressed});
  final String label;
  final String semanticLabel;
  final VoidCallback onPressed;

  @override
  State<PdfNovaUpgradeCta> createState() => _PdfNovaUpgradeCtaState();
}

class _PdfNovaUpgradeCtaState extends State<PdfNovaUpgradeCta> with TickerProviderStateMixin {
  late final _twinkle = AnimationController(vsync: this, duration: const Duration(milliseconds: 2400));
  late final _burst = AnimationController(vsync: this, duration: const Duration(milliseconds: 1200));
  final _rng = Random();
  Timer? _timer;
  List<_Sparkle> _sparkles = const [];
  bool _still = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _timer?.cancel();
    _still = MediaQuery.disableAnimationsOf(context);
    if (_still) {
      _twinkle.stop();
      _burst.value = 0;
      _sparkles = const [];
    } else {
      _schedule(first: true);
    }
  }

  void _schedule({bool first = false}) {
    _timer = Timer(Duration(milliseconds: first ? 900 : 6000 + _rng.nextInt(3000)), () {
      if (!mounted) return;
      if (TickerMode.valuesOf(context).enabled) {
        setState(() => _sparkles = [for (var i = 0; i < 8 + _rng.nextInt(4); i++) _Sparkle.random(_rng)]);
        _burst.forward(from: 0);
        _twinkle.forward(from: 0); // one twinkle per burst, then still
      }
      _schedule();
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _twinkle.dispose();
    _burst.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.pc;
    final pill = DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(colors: [c.brandStrong, c.brandDeep]),
        borderRadius: BorderRadius.circular(999),
        boxShadow: [BoxShadow(color: c.brand.withValues(alpha: .3), blurRadius: 12, offset: const Offset(0, 3))],
      ),
      child: CustomPaint(
        foregroundPainter: _ShimmerPainter(_burst),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              // ✦ spins a quarter turn and pops at every burst.
              AnimatedBuilder(
                animation: _burst,
                builder: (context, _) {
                  final t = _burst.value;
                  final pop = t < .5 ? 1 + .45 * sin(t / .5 * pi) : 1.0;
                  return Transform.rotate(
                    angle: Curves.easeOutBack.transform((t / .5).clamp(0.0, 1.0)) * pi / 2,
                    child: Transform.scale(
                      scale: pop,
                      child: CustomPaint(size: const Size.square(12), painter: _StarIcon()),
                    ),
                  );
                },
              ),
              const SizedBox(width: 6),
              Text(
                widget.label,
                style: PType.labelMd.copyWith(color: Colors.white, fontWeight: FontWeight.w700, letterSpacing: .8, height: 1),
              ),
            ],
          ),
        ),
      ),
    );
    return Semantics(
      button: true,
      label: widget.semanticLabel,
      excludeSemantics: true,
      onTap: widget.onPressed,
      child: GestureDetector(
        onTap: widget.onPressed,
        behavior: HitTestBehavior.opaque,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 48), // touch target
          child: Center(
            child: RepaintBoundary(
              // Indigo stars on the light top bar, white on the dark one; a violet glow either way.
              child: CustomPaint(
                foregroundPainter: _still ? null : _SparklePainter(_burst, _twinkle, _sparkles, Theme.of(context).brightness == Brightness.light ? c.brand : Colors.white, c.iris),
                child: pill,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _StarIcon extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    canvas.translate(size.width / 2, size.height / 2);
    canvas.drawPath(sparklePath(size.width / 2), Paint()..color = Colors.white);
  }

  @override
  bool shouldRepaint(_StarIcon old) => false;
}

/// A soft white band crossing the pill during the first half of a burst.
class _ShimmerPainter extends CustomPainter {
  _ShimmerPainter(this.t) : super(repaint: t);
  final Animation<double> t;

  @override
  void paint(Canvas canvas, Size size) {
    final p = (t.value / .55).clamp(0.0, 1.0);
    if (p == 0 || p == 1) return;
    final x = -size.width * .4 + p * size.width * 1.8;
    final rect = Offset.zero & size;
    canvas.save();
    canvas.clipRRect(RRect.fromRectAndRadius(rect, Radius.circular(size.height / 2)));
    canvas.drawRect(
      rect,
      Paint()
        // Diagonal band: the gradient runs corner to corner of a square box sliding across the pill.
        ..shader = LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Colors.white.withValues(alpha: 0), Colors.white.withValues(alpha: .5), Colors.white.withValues(alpha: 0)],
        ).createShader(Rect.fromLTWH(x - size.height, 0, size.height * 2, size.height * 2)),
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(_ShimmerPainter old) => false;
}

class _Sparkle {
  const _Sparkle(this.angle, this.distance, this.size, this.delay, this.spin);
  factory _Sparkle.random(Random r) => _Sparkle(r.nextDouble() * 2 * pi, 12 + r.nextDouble() * 16, 3 + r.nextDouble() * 3.5, r.nextDouble() * .3, (r.nextDouble() - .5) * 3);
  final double angle, distance, size, delay, spin; // flies from the pill's edge outwards
}

class _SparklePainter extends CustomPainter {
  _SparklePainter(this.burst, this.twinkle, this.sparkles, this.core, this.glow) : super(repaint: Listenable.merge([burst, twinkle]));
  final Animation<double> burst, twinkle;
  final List<_Sparkle> sparkles;
  final Color core, glow;

  // Resting stars around the pill: (x, y) relative to the pill, radius, phase.
  static const _resting = [(-.06, .1, 3.2, 0.0), (1.05, .05, 3.8, .35), (.82, 1.12, 2.8, .6), (.18, 1.1, 2.6, .8), (1.1, .78, 2.4, .15)];

  void _star(Canvas canvas, Offset o, double r, double alpha, double rotation) {
    canvas.save();
    canvas.translate(o.dx, o.dy);
    canvas.rotate(rotation);
    final path = sparklePath(r);
    canvas.drawPath(
      path,
      Paint()
        ..color = glow.withValues(alpha: .55 * alpha)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 2),
    );
    canvas.drawPath(path, Paint()..color = core.withValues(alpha: alpha));
    canvas.restore();
  }

  @override
  void paint(Canvas canvas, Size size) {
    for (final (x, y, r, phase) in _resting) {
      final a = (twinkle.value + phase) % 1.0;
      final k = sin(a * pi); // 0 → 1 → 0
      _star(canvas, Offset(x * size.width, y * size.height), r * (.55 + .45 * k), .15 + .85 * k * k, a * pi / 2);
    }
    final t = burst.value;
    if (t == 0 || t == 1) return;
    final centre = size.center(Offset.zero);
    for (final s in sparkles) {
      final local = ((t - s.delay) / (1 - s.delay)).clamp(0.0, 1.0);
      if (local == 0 || local == 1) continue;
      final alpha = sin(local * pi);
      final dir = Offset(cos(s.angle), sin(s.angle));
      // Start on the pill's outline (an ellipse around it), then fly outwards and slow down.
      final start = centre + Offset(dir.dx * size.width / 2, dir.dy * size.height / 2);
      final travel = Curves.easeOutCubic.transform(local) * s.distance;
      _star(canvas, start + dir * travel, s.size * (.6 + .4 * alpha), alpha, s.spin * local);
    }
  }

  @override
  bool shouldRepaint(_SparklePainter old) => old.sparkles != sparkles;
}

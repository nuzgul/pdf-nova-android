import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';

import 'tokens.dart';

/// Top-bar "✦ UPGRADE" pill. Every 3–6 s a few small sparkles drift off it; nothing moves when the system asks
/// for reduced motion, and the pill itself never pulses or shifts layout.
class PaperlyUpgradeCta extends StatefulWidget {
  const PaperlyUpgradeCta({super.key, required this.label, required this.semanticLabel, required this.onPressed});
  final String label;
  final String semanticLabel;
  final VoidCallback onPressed;

  @override
  State<PaperlyUpgradeCta> createState() => _PaperlyUpgradeCtaState();
}

class _PaperlyUpgradeCtaState extends State<PaperlyUpgradeCta> with SingleTickerProviderStateMixin {
  late final _burst = AnimationController(vsync: this, duration: const Duration(milliseconds: 1100));
  final _rng = Random();
  Timer? _timer;
  List<_Sparkle> _sparkles = const [];

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _timer?.cancel();
    if (MediaQuery.disableAnimationsOf(context)) {
      _burst.value = 0;
      _sparkles = const [];
    } else {
      _schedule();
    }
  }

  void _schedule() {
    _timer = Timer(Duration(milliseconds: 3000 + _rng.nextInt(3000)), () {
      if (!mounted) return;
      // Offstage shell tabs have tickers muted; skip their bursts entirely.
      if (TickerMode.valuesOf(context).enabled) {
        setState(() => _sparkles = [for (var i = 0; i < 4 + _rng.nextInt(2); i++) _Sparkle.random(_rng)]);
        _burst.forward(from: 0);
      }
      _schedule();
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _burst.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.pc;
    final pill = DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(colors: [c.brandStrong, c.iris]),
        borderRadius: BorderRadius.circular(999),
        boxShadow: [BoxShadow(color: c.brand.withValues(alpha: .25), blurRadius: 10, offset: const Offset(0, 3))],
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('✦', style: TextStyle(color: Colors.white, fontSize: 12, height: 1)),
            const SizedBox(width: 5),
            Text(
              widget.label,
              style: PType.labelMd.copyWith(color: Colors.white, fontWeight: FontWeight.w700, letterSpacing: .8, height: 1),
            ),
          ],
        ),
      ),
    );
    return Semantics(
      button: true,
      label: widget.semanticLabel,
      excludeSemantics: true,
      child: GestureDetector(
        onTap: widget.onPressed,
        behavior: HitTestBehavior.opaque,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 48), // touch target
          child: Center(
            child: CustomPaint(foregroundPainter: _SparklePainter(_burst, _sparkles, Colors.white, c.iris), child: pill),
          ),
        ),
      ),
    );
  }
}

class _Sparkle {
  const _Sparkle(this.x, this.y, this.dx, this.dy, this.size, this.delay);
  factory _Sparkle.random(Random r) =>
      _Sparkle(.1 + r.nextDouble() * .8, .2 + r.nextDouble() * .6, (r.nextDouble() - .5) * 18, -6 - r.nextDouble() * 12, 2.5 + r.nextDouble() * 2.5, r.nextDouble() * .35);
  final double x, y, dx, dy, size, delay; // x/y relative to the pill; dx/dy drift in px; delay in [0, .35]
}

class _SparklePainter extends CustomPainter {
  _SparklePainter(this.t, this.sparkles, this.core, this.glow) : super(repaint: t);
  final Animation<double> t;
  final List<_Sparkle> sparkles;
  final Color core, glow;

  @override
  void paint(Canvas canvas, Size size) {
    if (t.value == 0 || t.value == 1) return;
    for (final s in sparkles) {
      final local = ((t.value - s.delay) / (1 - s.delay)).clamp(0.0, 1.0);
      if (local == 0 || local == 1) continue;
      final alpha = sin(local * pi); // fade in, fade out
      final o = Offset(s.x * size.width + s.dx * local, s.y * size.height + s.dy * local);
      final r = s.size * (.6 + .4 * alpha);
      final path = Path()
        ..moveTo(o.dx, o.dy - r)
        ..quadraticBezierTo(o.dx, o.dy, o.dx + r, o.dy)
        ..quadraticBezierTo(o.dx, o.dy, o.dx, o.dy + r)
        ..quadraticBezierTo(o.dx, o.dy, o.dx - r, o.dy)
        ..quadraticBezierTo(o.dx, o.dy, o.dx, o.dy - r)
        ..close();
      canvas.drawPath(
        path,
        Paint()
          ..color = glow.withValues(alpha: .5 * alpha)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 2),
      );
      canvas.drawPath(path, Paint()..color = core.withValues(alpha: alpha));
    }
  }

  @override
  bool shouldRepaint(_SparklePainter old) => old.sparkles != sparkles;
}

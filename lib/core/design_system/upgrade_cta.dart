import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';

import 'brand_mark.dart' show sparklePath;
import 'tokens.dart';

/// Top-bar "✦ UPGRADE" pill, restrained (owner, round 11 P2: noticeable only in peripheral vision): every 9–12 s one
/// soft highlight sweeps across the pill while it breathes 1.00 → 1.015 → 1.00; nothing else moves (no flying stars,
/// no spin, no glow pulse) and between sweeps no frame is drawn (a timer rests). Nothing animates with reduced motion,
/// and offstage shell tabs (muted tickers) skip their sweeps.
class PdfNovaUpgradeCta extends StatefulWidget {
  const PdfNovaUpgradeCta({super.key, required this.label, required this.semanticLabel, required this.onPressed});
  final String label;
  final String semanticLabel;
  final VoidCallback onPressed;

  /// Largest scale of the breath, and the strongest alpha of the highlight band (tests pin these).
  static const maxScale = 1.015;
  static const sweepAlpha = .22;

  /// Pause between two sweeps: [sweepEvery] plus up to [sweepJitter].
  static const sweepEvery = Duration(seconds: 9);
  static const sweepJitter = Duration(seconds: 3);

  @override
  State<PdfNovaUpgradeCta> createState() => _PdfNovaUpgradeCtaState();
}

class _PdfNovaUpgradeCtaState extends State<PdfNovaUpgradeCta> with SingleTickerProviderStateMixin {
  late final _sweep = AnimationController(vsync: this, duration: const Duration(milliseconds: 1800));
  final _rng = Random();
  Timer? _timer;
  bool _still = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _timer?.cancel();
    _still = MediaQuery.disableAnimationsOf(context);
    if (_still) {
      _sweep.value = 0;
    } else {
      _schedule(first: true);
    }
  }

  void _schedule({bool first = false}) {
    final wait = first ? const Duration(milliseconds: 2500) : PdfNovaUpgradeCta.sweepEvery + Duration(milliseconds: _rng.nextInt(PdfNovaUpgradeCta.sweepJitter.inMilliseconds));
    _timer = Timer(wait, () {
      if (!mounted) return;
      if (TickerMode.valuesOf(context).enabled) _sweep.forward(from: 0);
      _schedule();
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _sweep.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.pc;
    final pill = DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(colors: [c.brandStrong, c.brandDeep]),
        borderRadius: BorderRadius.circular(999),
        boxShadow: [BoxShadow(color: c.brand.withValues(alpha: .18), blurRadius: 8, offset: const Offset(0, 2))],
      ),
      child: CustomPaint(
        foregroundPainter: _ShimmerPainter(_sweep),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              CustomPaint(size: const Size.square(12), painter: _StarIcon()),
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
              child: AnimatedBuilder(
                animation: _sweep,
                builder: (context, child) => Transform.scale(
                  key: const ValueKey('upgrade-breath'),
                  scale: 1 + (PdfNovaUpgradeCta.maxScale - 1) * sin(_sweep.value * pi),
                  child: child,
                ),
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

/// A soft, faint white band crossing the pill once per sweep.
class _ShimmerPainter extends CustomPainter {
  _ShimmerPainter(this.t) : super(repaint: t);
  final Animation<double> t;

  @override
  void paint(Canvas canvas, Size size) {
    final p = Curves.easeInOut.transform(t.value);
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
          colors: [Colors.white.withValues(alpha: 0), Colors.white.withValues(alpha: PdfNovaUpgradeCta.sweepAlpha), Colors.white.withValues(alpha: 0)],
        ).createShader(Rect.fromLTWH(x - size.height, 0, size.height * 2, size.height * 2)),
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(_ShimmerPainter old) => false;
}

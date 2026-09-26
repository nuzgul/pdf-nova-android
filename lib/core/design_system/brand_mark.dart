import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../config/app_config.dart';
import 'tokens.dart';

/// The Paperly mark: a folded-paper "P" (indigo → violet) on a light brand-tint tile. The tile is painted here;
/// the P and its soft shadow are one image (assets/branding/logo_layer.png) made from the approved artwork by
/// tool/branding/make_logo.py, which also writes the launcher icons and splash from the same source.
/// [progress] below 1 paints a frame of the opening animation: the tile pops in, the P rolls in from its lower-left
/// corner behind a diagonal wipe (a page turning over), then a light sheen crosses it.
class PaperlyBrandMark extends StatelessWidget {
  const PaperlyBrandMark({super.key, this.size = 40, this.progress = 1});

  final double size;
  final double progress;

  static const _layer = AssetImage('assets/branding/logo_layer.png');

  double _stage(double a, double b, [Curve curve = Curves.easeOutCubic]) => curve.transform(((progress - a) / (b - a)).clamp(0.0, 1.0));

  @override
  Widget build(BuildContext context) {
    final px = (size * (MediaQuery.maybeDevicePixelRatioOf(context) ?? 2)).round().clamp(32, 768);
    Widget p = Image(
      image: ResizeImage(_layer, width: px),
      filterQuality: FilterQuality.medium,
      gaplessPlayback: true,
    );
    Widget tile = const CustomPaint(painter: _TilePainter());
    if (progress < 1) {
      final pop = _stage(0, .32, Curves.easeOutBack);
      tile = Opacity(
        opacity: _stage(0, .16),
        child: Transform.scale(scale: .55 + .45 * pop, child: tile),
      );
      final unfold = _stage(.22, .72);
      final sheen = _stage(.68, .96, Curves.easeInOut);
      if (sheen > 0 && sheen < 1) {
        final at = -.2 + 1.4 * sheen;
        p = ShaderMask(
          blendMode: BlendMode.srcATop, // only where the P is
          shaderCallback: (r) => LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Colors.white.withValues(alpha: 0), Colors.white.withValues(alpha: .55), Colors.white.withValues(alpha: 0)],
            stops: [(at - .12).clamp(0.0, 1.0), at.clamp(0.0, 1.0), (at + .12).clamp(0.0, 1.0)],
          ).createShader(r),
          child: p,
        );
      }
      p = Opacity(
        opacity: _stage(.22, .4),
        child: Transform.rotate(
          angle: -.28 * (1 - unfold),
          alignment: const Alignment(-.4, .55),
          child: Transform.scale(
            scale: .6 + .4 * unfold,
            alignment: const Alignment(-.4, .55),
            child: ClipPath(clipper: _Wipe(_stage(.22, .62, Curves.easeInOutCubic)), child: p),
          ),
        ),
      );
    }
    return Semantics(
      label: AppConfig.appName,
      image: true,
      child: SizedBox.square(
        dimension: size,
        child: Stack(fit: StackFit.expand, children: [tile, p]),
      ),
    );
  }
}

/// The tile, as in tool/branding/make_logo.py: #F6F4FF → #E2DFFF diagonal, a hairline #D0CBFA edge.
class _TilePainter extends CustomPainter {
  const _TilePainter();

  @override
  void paint(Canvas canvas, Size size) {
    final r = RRect.fromRectAndRadius(Offset.zero & size, Radius.circular(size.width * .235));
    canvas.drawRRect(r, Paint()..shader = const LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [Color(0xFFF6F4FF), Color(0xFFE2DFFF)]).createShader(Offset.zero & size));
    canvas.drawRRect(
      r.deflate(.5),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = (size.width / 256).clamp(.75, 4.0)
        ..color = const Color(0xFFD0CBFA),
    );
  }

  @override
  bool shouldRepaint(_TilePainter old) => false;
}

/// Diagonal reveal from the lower-left corner to the upper-right one ([t] 0 → 1).
class _Wipe extends CustomClipper<Path> {
  const _Wipe(this.t);
  final double t;

  @override
  Path getClip(Size s) {
    if (t >= 1) return Path()..addRect(Offset.zero & s);
    // The line x/w - y/h = d - 1 sweeps the P's box (the P fills the middle ~60 % of the layer): from its lower-left
    // corner (d ≈ .35) past its upper-right one (d ≈ 1.65).
    final d = .35 + 1.3 * t, w = s.width, h = s.height;
    final a = Offset(d * w, h), b = Offset(0, h - d * h);
    final v = Offset(w, h) * 10, n = Offset(-h, w) * 10; // along the line; towards the revealed side
    final half = Path()..addPolygon([b - v, a + v, a + v + n, b - v + n], true);
    return Path.combine(PathOperation.intersect, Path()..addRect(Offset.zero & s), half);
  }

  @override
  bool shouldReclip(_Wipe old) => old.t != t;
}

/// Four-point star centred on the origin (the ✦ used by the logo and the Upgrade button).
Path sparklePath(double r) {
  final path = Path();
  for (var k = 0; k < 8; k++) {
    final a = -math.pi / 2 + k * math.pi / 4;
    final rr = k.isEven ? r : r * .28;
    final pt = Offset(math.cos(a) * rr, math.sin(a) * rr);
    k == 0 ? path.moveTo(pt.dx, pt.dy) : path.lineTo(pt.dx, pt.dy);
  }
  return path..close();
}

/// Cold-start animation over the first screen: the mark assembles (tile, then the "P" turning over), the
/// wordmark ([PaperlyWordmark]) reveals itself, then everything fades to reveal the app (~1.9 s). The background matches the native splash
/// so the hand-over is seamless. Tapping skips it; with reduced motion it's a short still frame.
class PaperlyIntro extends StatefulWidget {
  const PaperlyIntro({super.key, required this.onDone});
  final VoidCallback onDone;

  @override
  State<PaperlyIntro> createState() => _PaperlyIntroState();
}

class _PaperlyIntroState extends State<PaperlyIntro> with TickerProviderStateMixin {
  late final _build = AnimationController(vsync: this, duration: const Duration(milliseconds: 1350));
  late final _out = AnimationController(vsync: this, duration: const Duration(milliseconds: 320));
  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    if (MediaQuery.disableAnimationsOf(context)) {
      _build.value = 1;
      Future.delayed(const Duration(milliseconds: 350), _finish);
    } else {
      _build.forward().then((_) => Future.delayed(const Duration(milliseconds: 250), _finish));
    }
  }

  void _finish() {
    if (!mounted || _out.isAnimating || _out.value == 1) return;
    _out.forward().then((_) => widget.onDone());
  }

  @override
  void dispose() {
    _build.dispose();
    _out.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.pc;
    return GestureDetector(
      onTap: _finish,
      behavior: HitTestBehavior.opaque,
      child: FadeTransition(
        opacity: ReverseAnimation(_out),
        // Material: this sits above the Navigator, where Text would otherwise get the debug "no Material" style.
        child: Material(
          color: c.canvas,
          child: Center(
            child: AnimatedBuilder(
              animation: _build,
              builder: (context, _) {
                final mark = (_build.value / .82).clamp(0.0, 1.0);
                // The name enters over the last ~780 ms, overlapping the end of the mark.
                final word = ((_build.value - .42) / .58).clamp(0.0, 1.0);
                return Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    PaperlyBrandMark(size: 120, progress: mark),
                    const SizedBox(height: 26),
                    // Semibold, tight tracking, one colour: a quiet, confident wordmark under the logo.
                    PaperlyWordmark(
                      progress: word,
                      sheen: c.brand,
                      style: PType.headlineLg.copyWith(
                        color: c.textPrimary,
                        fontWeight: FontWeight.w600,
                        fontSize: 36,
                        height: 1.0,
                        letterSpacing: -1.2,
                        fontFeatures: const [FontFeature.enable('cv05')], // Inter's tailed "l": a more distinctive name
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}

/// The app name as a wordmark. [progress] below 1 paints a frame of its entrance: a soft left-to-right reveal while
/// the letters close in from slightly open tracking and rise 6 px, then one faint [sheen]-tinted sweep. No bounce.
class PaperlyWordmark extends StatelessWidget {
  const PaperlyWordmark({super.key, this.progress = 1, required this.style, this.sheen});
  final double progress;
  final TextStyle style;
  final Color? sheen;

  @override
  Widget build(BuildContext context) {
    final t = progress.clamp(0.0, 1.0);
    final settle = Curves.easeOutCubic.transform((t / .7).clamp(0.0, 1.0));
    Widget text = Text(AppConfig.appName, style: style.copyWith(letterSpacing: (style.letterSpacing ?? 0) + 1.6 * (1 - settle)));
    if (t >= 1) return text;
    final sweep = Curves.easeInOut.transform(((t - .58) / .42).clamp(0.0, 1.0));
    if (sheen != null && sweep > 0 && sweep < 1) {
      final at = -.25 + 1.5 * sweep;
      text = ShaderMask(
        blendMode: BlendMode.srcATop, // only on the letters
        shaderCallback: (r) => LinearGradient(
          colors: [sheen!.withValues(alpha: 0), sheen!.withValues(alpha: .6), sheen!.withValues(alpha: 0)],
          stops: [(at - .16).clamp(0.0, 1.0), at.clamp(0.0, 1.0), (at + .16).clamp(0.0, 1.0)],
        ).createShader(r),
        child: text,
      );
    }
    final edge = -.3 + 1.3 * Curves.easeOutCubic.transform((t / .62).clamp(0.0, 1.0));
    text = ShaderMask(
      blendMode: BlendMode.dstIn,
      shaderCallback: (r) => LinearGradient(
        colors: const [Colors.white, Color(0x00FFFFFF)],
        stops: [edge.clamp(0.0, 1.0), (edge + .3).clamp(0.0, 1.0)],
      ).createShader(r),
      child: text,
    );
    return Transform.translate(offset: Offset(0, 6 * (1 - settle)), child: text);
  }
}

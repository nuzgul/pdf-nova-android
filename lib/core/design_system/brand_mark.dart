import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'tokens.dart';

/// The Paperly mark: a page with a folded corner and a bold "P", two sparkles, on an indigo → violet tile.
/// Painted natively so it stays sharp at every size; the launcher icon and splash PNGs are generated from the
/// same geometry (tool/branding/make_logo.py, 120×120 design units). [progress] below 1 paints a frame of the
/// opening animation: tile, page, fold, the "P" being drawn, then the sparkles.
class PaperlyBrandMark extends StatelessWidget {
  const PaperlyBrandMark({super.key, this.size = 40, this.withTile = true, this.progress = 1});

  final double size;

  /// false = page and sparkles only (the adaptive-icon foreground gets the tile from the background layer).
  final bool withTile;
  final double progress;

  @override
  Widget build(BuildContext context) => Semantics(
    label: 'Paperly',
    image: true,
    child: CustomPaint(
      size: Size.square(size),
      painter: BrandMarkPainter(withTile: withTile, progress: progress),
    ),
  );
}

class BrandMarkPainter extends CustomPainter {
  const BrandMarkPainter({this.withTile = true, this.progress = 1});
  final bool withTile;
  final double progress;

  static const indigo = Color(0xFF4F46E5);
  static const violet = Color(0xFF8B5CF6);
  static const _fold = Color(0xFFC7D2FE);
  static const _pEnd = Color(0xFF7C3AED);

  // Page and "P" geometry (design units), kept in sync with tool/branding/make_logo.py.
  static const _x0 = 32.0, _y0 = 21.0, _x1 = 88.0, _y1 = 97.0, _r = 9.0, _f = 19.0;
  static const _w = 10.5, _stem = 48.0, _top = 41.0, _bottom = 83.0, _bowlR = 11.0, _bowlX = 58.0;

  /// Stage progress in [a, b] of the whole animation.
  double _stage(double a, double b, [Curve curve = Curves.easeOutCubic]) => curve.transform(((progress - a) / (b - a)).clamp(0.0, 1.0));

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.shortestSide / 120);
    if (withTile) {
      final t = _stage(0, .3, Curves.easeOutBack), fade = _stage(0, .15);
      if (fade > 0) {
        canvas.save();
        canvas.translate(60, 60);
        canvas.scale(.6 + .4 * t);
        canvas.translate(-60, -60);
        const tile = Rect.fromLTWH(0, 0, 120, 120);
        canvas.drawRRect(
          RRect.fromRectAndRadius(tile, const Radius.circular(30)),
          Paint()
            ..shader = const LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [indigo, violet]).createShader(tile)
            ..color = Color.fromRGBO(0, 0, 0, fade),
        );
        canvas.restore();
      }
    }

    final page = _stage(.15, .45);
    if (page == 0) return;
    canvas.save();
    canvas.translate(0, 18 * (1 - page));
    canvas.drawRRect(
      RRect.fromRectAndRadius(const Rect.fromLTRB(_x0 + 1, _y0 + 4, _x1, _y1 + 4), const Radius.circular(_r)),
      Paint()
        ..color = const Color(0xFF1E145A).withValues(alpha: .27 * page)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3),
    );
    final sheet = Path()
      ..moveTo(_x0 + _r, _y0)
      ..lineTo(_x1 - _f, _y0)
      ..lineTo(_x1, _y0 + _f)
      ..lineTo(_x1, _y1 - _r)
      ..arcToPoint(const Offset(_x1 - _r, _y1), radius: const Radius.circular(_r))
      ..lineTo(_x0 + _r, _y1)
      ..arcToPoint(const Offset(_x0, _y1 - _r), radius: const Radius.circular(_r))
      ..lineTo(_x0, _y0 + _r)
      ..arcToPoint(const Offset(_x0 + _r, _y0), radius: const Radius.circular(_r))
      ..close();
    canvas.drawPath(sheet, Paint()..color = Colors.white.withValues(alpha: page));

    // The corner folds down from the page's top-right.
    final fold = _stage(.4, .58, Curves.easeOutBack);
    if (fold > 0) {
      canvas.save();
      canvas.translate(_x1, _y0);
      canvas.scale(fold);
      canvas.translate(-_x1, -_y0);
      final dogEar = Path()
        ..moveTo(_x1 - _f, _y0)
        ..lineTo(_x1 - _f, _y0 + _f - 5)
        ..quadraticBezierTo(_x1 - _f, _y0 + _f, _x1 - _f + 5, _y0 + _f)
        ..lineTo(_x1, _y0 + _f)
        ..close();
      canvas.drawPath(dogEar, Paint()..color = _fold);
      canvas.restore();
    }

    // "P": stem, then bowl, drawn as one stroke.
    final pen = _stage(.45, .82, Curves.easeInOutCubic);
    if (pen > 0) {
      final p = Path()
        ..moveTo(_stem, _bottom)
        ..lineTo(_stem, _top)
        ..lineTo(_bowlX, _top)
        ..arcToPoint(const Offset(_bowlX, _top + 2 * _bowlR), radius: const Radius.circular(_bowlR))
        ..lineTo(_stem, _top + 2 * _bowlR);
      final stroke = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = _w
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round
        ..shader = const LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [indigo, _pEnd]).createShader(const Rect.fromLTRB(0, 20, 120, 100));
      for (final m in p.computeMetrics()) {
        canvas.drawPath(pen >= 1 ? p : m.extractPath(0, m.length * pen), stroke);
      }
    }
    canvas.restore();

    _sparkle(canvas, const Offset(100, 26), 10, _stage(.72, .92, Curves.easeOutBack), 1);
    _sparkle(canvas, const Offset(108, 44), 5, _stage(.8, 1, Curves.easeOutBack), .9);
  }

  static void _sparkle(Canvas canvas, Offset c, double r, double t, double alpha) {
    if (t <= 0) return;
    canvas.save();
    canvas.translate(c.dx, c.dy);
    canvas.rotate((1 - t.clamp(0.0, 1.0)) * math.pi / 2);
    canvas.drawPath(sparklePath(r * t), Paint()..color = Colors.white.withValues(alpha: alpha * t.clamp(0.0, 1.0)));
    canvas.restore();
  }

  @override
  bool shouldRepaint(BrandMarkPainter old) => old.withTile != withTile || old.progress != progress;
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

/// Cold-start animation over the first screen: the mark assembles (tile, page, fold, the "P", sparkles), the
/// wordmark rises in, then everything fades to reveal the app (~1.7 s). The background matches the native splash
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
                final word = Curves.easeOutCubic.transform(((_build.value - .6) / .4).clamp(0.0, 1.0));
                return Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    PaperlyBrandMark(size: 128, progress: mark),
                    const SizedBox(height: 20),
                    Opacity(
                      opacity: word,
                      child: Transform.translate(
                        offset: Offset(0, 12 * (1 - word)),
                        child: Text(
                          'Paperly',
                          style: PType.headlineLg.copyWith(color: c.textPrimary, fontWeight: FontWeight.w700, fontSize: 30),
                        ),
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

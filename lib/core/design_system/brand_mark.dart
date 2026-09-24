import 'package:flutter/material.dart';

/// The Paperly brand mark, drawn from the approved Stitch SVG (screen 94293da321794103bb525dfeab9ed402,
/// viewBox 120×120). Painted natively so it stays sharp at every size and is never distorted
/// (always square).
class PaperlyBrandMark extends StatelessWidget {
  const PaperlyBrandMark({super.key, this.size = 40, this.withTile = true});

  final double size;

  /// false = sheet only (used for the adaptive-icon foreground, which gets the tile from the background layer).
  final bool withTile;

  @override
  Widget build(BuildContext context) => Semantics(
        label: 'Paperly',
        image: true,
        child: CustomPaint(size: Size.square(size), painter: BrandMarkPainter(withTile: withTile)),
      );
}

class BrandMarkPainter extends CustomPainter {
  const BrandMarkPainter({this.withTile = true});
  final bool withTile;

  static const indigo = Color(0xFF4F46E5);

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.shortestSide / 120;
    canvas.scale(s);
    if (withTile) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(const Rect.fromLTWH(0, 0, 120, 120), const Radius.circular(28)),
        Paint()..color = indigo,
      );
    }
    // Sheet: M34 26 C34 22 37 19 41 19 L68 19 C71 19 73 20.5 75 22.5 L86.5 34 C88.5 36 90 38 90 41
    // L90 89 C90 93 87 96 83 96 L41 96 C37 96 34 93 34 89 Z
    final sheet = Path()
      ..moveTo(34, 26)
      ..cubicTo(34, 22, 37, 19, 41, 19)
      ..lineTo(68, 19)
      ..cubicTo(71, 19, 73, 20.5, 75, 22.5)
      ..lineTo(86.5, 34)
      ..cubicTo(88.5, 36, 90, 38, 90, 41)
      ..lineTo(90, 89)
      ..cubicTo(90, 93, 87, 96, 83, 96)
      ..lineTo(41, 96)
      ..cubicTo(37, 96, 34, 93, 34, 89)
      ..close();
    canvas.drawPath(sheet, Paint()..color = Colors.white);

    // Corner fold: M68 19 L68 35 C68 38 71 41 74 41 L90 41 Z, gradient #A5B4FC@.9 → #818CF8@.6
    final fold = Path()
      ..moveTo(68, 19)
      ..lineTo(68, 35)
      ..cubicTo(68, 38, 71, 41, 74, 41)
      ..lineTo(90, 41)
      ..close();
    canvas.drawPath(
      fold,
      Paint()
        ..shader = const LinearGradient(
          colors: [Color(0xE6A5B4FC), Color(0x99818CF8)],
        ).createShader(const Rect.fromLTWH(68, 19, 22, 22)),
    );

    void bar(double y, double w, Color c) => canvas.drawRRect(
          RRect.fromRectAndRadius(Rect.fromLTWH(46, y, w, 5), const Radius.circular(2.5)),
          Paint()..color = c,
        );
    bar(52, 28, indigo.withValues(alpha: .85));
    bar(63, 20, const Color(0xFF6366F1).withValues(alpha: .6));
    bar(74, 24, const Color(0xFF818CF8).withValues(alpha: .4));
  }

  @override
  bool shouldRepaint(BrandMarkPainter old) => old.withTile != withTile;
}

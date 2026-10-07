import 'package:flutter/material.dart';

/// Sign-in provider marks drawn from their official artwork (no SVG package in the app): the Google "G"
/// (four-colour, Google Identity branding guidelines), the Facebook "f" mark (Facebook blue #0866FF) and the Microsoft
/// four squares. Each is drawn at [size] on any background.
enum BrandMark { google, facebook, microsoft }

class BrandMarkIcon extends StatelessWidget {
  const BrandMarkIcon(this.mark, {super.key, this.size = 20});
  final BrandMark mark;
  final double size;

  @override
  Widget build(BuildContext context) => SizedBox.square(
    dimension: size,
    child: CustomPaint(painter: _MarkPainter(mark)),
  );
}

class _MarkPainter extends CustomPainter {
  _MarkPainter(this.mark);
  final BrandMark mark;

  // Google "G", viewBox 48 × 48 (the standard sign-in button artwork).
  static const _google = [
    (0xFFEA4335, 'M24 9.5c3.54 0 6.71 1.22 9.21 3.6l6.85-6.85C35.9 2.38 30.47 0 24 0 14.62 0 6.51 5.38 2.56 13.22l7.98 6.19C12.43 13.72 17.74 9.5 24 9.5z'),
    (0xFF4285F4, 'M46.98 24.55c0-1.57-.15-3.09-.38-4.55H24v9.02h12.94c-.58 2.96-2.26 5.48-4.78 7.18l7.73 6c4.51-4.18 7.09-10.36 7.09-17.65z'),
    (0xFFFBBC05, 'M10.53 28.59c-.48-1.45-.76-2.99-.76-4.59s.27-3.14.76-4.59l-7.98-6.19C.92 16.46 0 20.12 0 24c0 3.88.92 7.54 2.56 10.78l7.97-6.19z'),
    (0xFF34A853, 'M24 48c6.48 0 11.93-2.13 15.89-5.81l-7.73-6c-2.15 1.45-4.92 2.3-8.16 2.3-6.26 0-11.57-4.22-13.47-9.91l-7.98 6.19C6.51 42.62 14.62 48 24 48z'),
  ];

  // Facebook "f" mark, viewBox 36 × 36: the blue disc and the white "f" cut-out.
  static const _facebookDisc = 'M15 35.8C6.5 34.3 0 26.9 0 18 0 8.1 8.1 0 18 0s18 8.1 18 18c0 8.9-6.5 16.3-15 17.8l-1-.8h-4l-1 .8z';
  static const _facebookF = 'M25 23l.8-5H21v-3.5c0-1.4.5-2.5 2.7-2.5H26V7.4c-1.3-.2-2.7-.4-4-.4-4.1 0-7 2.5-7 7v4h-4.5v5H15v12.7c1 .2 2 .3 3 .3s2-.1 3-.3V23h4z';

  @override
  void paint(Canvas canvas, Size size) {
    switch (mark) {
      case BrandMark.google:
        canvas.scale(size.width / 48, size.height / 48);
        for (final (color, d) in _google) {
          canvas.drawPath(svgPath(d), Paint()..color = Color(color));
        }
      case BrandMark.facebook:
        canvas.scale(size.width / 36, size.height / 36);
        canvas.drawPath(svgPath(_facebookDisc), Paint()..color = const Color(0xFF0866FF));
        canvas.drawPath(svgPath(_facebookF), Paint()..color = Colors.white);
      case BrandMark.microsoft:
        final s = size.width / 23 * 10, g = size.width / 23;
        const colors = [Color(0xFFF25022), Color(0xFF7FBA00), Color(0xFF00A4EF), Color(0xFFFFB900)];
        for (var i = 0; i < 4; i++) {
          canvas.drawRect(Rect.fromLTWH(g + (i % 2) * (s + g), g + (i ~/ 2) * (s + g), s, s), Paint()..color = colors[i]);
        }
    }
  }

  @override
  bool shouldRepaint(_MarkPainter old) => old.mark != mark;
}

/// The SVG path subset the marks use (M L H V C S Z, absolute and relative).
Path svgPath(String d) {
  final tokens = RegExp(r'[MmLlHhVvCcSsZz]|-?(?:\d+\.?\d*|\.\d+)').allMatches(d).map((m) => m[0]!).toList();
  final path = Path();
  var i = 0, x = 0.0, y = 0.0, sx = 0.0, sy = 0.0, cx = 0.0, cy = 0.0; // current, subpath start, last control point
  var cmd = 'M';
  double n() => double.parse(tokens[i++]);
  while (i < tokens.length) {
    if (RegExp('[A-Za-z]').hasMatch(tokens[i])) cmd = tokens[i++];
    final rel = cmd == cmd.toLowerCase();
    final ox = rel ? x : 0.0, oy = rel ? y : 0.0;
    switch (cmd.toUpperCase()) {
      case 'M':
        x = ox + n();
        y = oy + n();
        sx = x;
        sy = y;
        path.moveTo(x, y);
        cmd = rel ? 'l' : 'L'; // further pairs are line-tos
      case 'L':
        x = ox + n();
        y = oy + n();
        path.lineTo(x, y);
      case 'H':
        x = ox + n();
        path.lineTo(x, y);
      case 'V':
        y = oy + n();
        path.lineTo(x, y);
      case 'C':
        final x1 = ox + n(), y1 = oy + n(), x2 = ox + n(), y2 = oy + n();
        x = ox + n();
        y = oy + n();
        path.cubicTo(x1, y1, x2, y2, x, y);
        cx = x2;
        cy = y2;
        continue;
      case 'S':
        final x1 = 2 * x - cx, y1 = 2 * y - cy, x2 = ox + n(), y2 = oy + n();
        x = ox + n();
        y = oy + n();
        path.cubicTo(x1, y1, x2, y2, x, y);
        cx = x2;
        cy = y2;
        continue;
      case 'Z':
        path.close();
        x = sx;
        y = sy;
    }
    cx = x;
    cy = y;
  }
  return path;
}

import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:pdf_nova/features/pdf_editor/edit_items.dart';

void main() {
  test('auto-straighten recognises lines, boxes and ellipses and leaves scribbles alone', () {
    final line = [for (var i = 0; i <= 20; i++) Offset(i * 10.0, 50 + (i.isEven ? 2 : -2))];
    expect(straightenStroke(line)?.kind, ShapeKind.line);

    final box = [
      for (var i = 0; i <= 10; i++) Offset(i * 10.0, 0),
      for (var i = 0; i <= 6; i++) Offset(100, i * 10.0 + 1),
      for (var i = 10; i >= 0; i--) Offset(i * 10.0, 61),
      for (var i = 6; i >= 0; i--) Offset(1, i * 10.0),
    ];
    expect(straightenStroke(box)?.kind, ShapeKind.rect);

    final ellipse = [for (var a = 0; a <= 36; a++) Offset(100 + 80 * math.cos(a * math.pi / 18), 60 + 40 * math.sin(a * math.pi / 18))];
    expect(straightenStroke(ellipse)?.kind, ShapeKind.ellipse);

    final zigzag = [for (var i = 0; i <= 20; i++) Offset(i * 10.0, i.isEven ? 0 : 60)];
    expect(straightenStroke(zigzag), isNull);
  });
}

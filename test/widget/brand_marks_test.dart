import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:pdf_nova/features/account/brand_marks.dart';

void main() {
  test('brand mark paths parse inside their artboards (absolute, relative, smooth curves)', () {
    final g = svgPath('M24 9.5c3.54 0 6.71 1.22 9.21 3.6l6.85-6.85C35.9 2.38 30.47 0 24 0 14.62 0 6.51 5.38 2.56 13.22l7.98 6.19C12.43 13.72 17.74 9.5 24 9.5z');
    expect(const Rect.fromLTWH(-0.01, -0.01, 48.02, 48.02).contains(g.getBounds().topLeft), isTrue);
    expect(g.getBounds().right, closeTo(40.06, .05));
    final y = svgPath('M10.53 28.59c-.48-1.45-.76-2.99-.76-4.59s.27-3.14.76-4.59l-7.98-6.19C.92 16.46 0 20.12 0 24c0 3.88.92 7.54 2.56 10.78l7.97-6.19z');
    expect(y.getBounds().left, closeTo(0, .01));
    expect(y.getBounds().bottom, closeTo(34.78, .05));
    final h = svgPath('M0 0H10V5h-4v2z');
    expect(h.getBounds(), const Rect.fromLTRB(0, 0, 10, 7));
  });
}

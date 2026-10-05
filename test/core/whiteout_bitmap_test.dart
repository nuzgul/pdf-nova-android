import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:pdf_nova/features/pdf_editor/edit_items.dart';

void main() {
  test('feathered whiteout stays opaque over its box and fades out beyond it', () {
    final m = WhiteoutItem(page: 0, box: const Rect.fromLTWH(0, 0, 20, 10), color: 0xFFFAF7F0, feather: 2);
    final b = whiteoutBitmap(m);
    expect((b.w, b.h), (48, 28)); // (20 + 2·2) × 2 px, (10 + 2·2) × 2 px
    int alpha(int x, int y) => b.bgra[(y * b.w + x) * 4 + 3];
    expect(alpha(0, 0), lessThan(40)); // outer edge
    expect(alpha(4, 4), 255); // box corner (feather band = 4 px)
    expect(alpha(24, 14), 255);
    expect([b.bgra[(14 * b.w + 24) * 4], b.bgra[(14 * b.w + 24) * 4 + 2]], [0xF0, 0xFA]); // BGRA, no grain
  });

  test('grain varies the colour; a plain mask stays a vector rectangle', () {
    final g = whiteoutBitmap(WhiteoutItem(page: 0, box: const Rect.fromLTWH(0, 0, 10, 10), grain: true));
    expect({for (var i = 0; i < g.bgra.length; i += 4) g.bgra[i]}.length, greaterThan(3));
    expect(WhiteoutItem(page: 0, box: Rect.zero).textured, isFalse);
  });
}

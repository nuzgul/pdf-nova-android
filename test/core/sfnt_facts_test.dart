// Audit 2026-11-21: the embedded-font parser read past the end of a truncated font (RangeError: the editor could
// neither read nor save that page) and walked a crafted cmap without a limit.
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:pdf_nova/core/fonts/font_resolver.dart';

Uint8List _font(Map<String, (int, int)> tables, int length, [void Function(ByteData d)? fill]) {
  final b = Uint8List(length);
  final d = ByteData.sublistView(b)
    ..setUint32(0, 0x00010000)
    ..setUint16(4, tables.length);
  var i = 0;
  for (final MapEntry(key: tag, value: (off, len)) in tables.entries) {
    final o = 12 + i++ * 16;
    b.setAll(o, tag.codeUnits);
    d
      ..setUint32(o + 8, off)
      ..setUint32(o + 12, len);
  }
  fill?.call(d);
  return b;
}

void main() {
  test('a truncated head / maxp / cmap: no glyph facts, no exception', () {
    final b = _font({'cmap': (76, 40), 'head': (80, 54), 'maxp': (84, 6), 'loca': (86, 4)}, 90);
    expect(() => SfntFacts.parse(b), returnsNormally);
    expect(SfntFacts.parse(b)?.glyphs, isNull);
  });

  test('a cmap describing billions of characters is not walked', () {
    // Format 12 with 1000 groups of 65,536 characters each (65 M lookups) in a 12 KB font.
    const groups = 1000, cmapOff = 76;
    final len = cmapOff + 12 + 16 + groups * 12 + 200;
    final b = _font({'cmap': (cmapOff, len - cmapOff), 'head': (len - 120, 54), 'maxp': (len - 60, 6), 'loca': (len - 40, 40)}, len, (d) {
      d
        ..setUint16(cmapOff + 2, 1) // one encoding record
        ..setUint16(cmapOff + 4, 3)
        ..setUint16(cmapOff + 6, 10)
        ..setUint32(cmapOff + 8, 12);
      final sub = cmapOff + 12;
      d
        ..setUint16(sub, 12)
        ..setUint32(sub + 12, groups);
      for (var g = 0; g < groups; g++) {
        d
          ..setUint32(sub + 16 + g * 12, g * 0x10000)
          ..setUint32(sub + 20 + g * 12, g * 0x10000 + 0xFFFF)
          ..setUint32(sub + 24 + g * 12, 1);
      }
      d.setUint16(len - 60 + 4, 2); // numGlyphs
    });
    final sw = Stopwatch()..start();
    expect(SfntFacts.parse(b)?.glyphs, isNull);
    expect(sw.elapsed, lessThan(const Duration(seconds: 2)));
  });
}

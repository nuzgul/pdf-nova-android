import 'package:flutter_test/flutter_test.dart';
import 'package:pdf_nova/core/pdf/sf_ops.dart';

void main() {
  test('page numbers honour start page, start number and formats', () {
    const s = DesignSpec(kind: DesignKind.pageNumbers, startPage: 3, startNumber: 1, numberFormat: NumberFormatKind.nOfTotal);
    expect(marksFor(s, 2, 10), isEmpty);
    expect(marksFor(s, 3, 10).single.text, '1 / 8');
    expect(marksFor(s, 10, 10).single.text, '8 / 8');
    const p = DesignSpec(kind: DesignKind.pageNumbers, numberFormat: NumberFormatKind.pageN, pageWord: 'Page');
    expect(marksFor(p, 4, 9).single.text, 'Page 4');
  });

  test('stamp gets a border, watermark does not', () {
    expect(marksFor(const DesignSpec(kind: DesignKind.stamp, text: 'APPROVED'), 1, 1).single.border, isTrue);
    expect(marksFor(const DesignSpec(kind: DesignKind.watermark, text: 'DRAFT'), 1, 1).single.border, isFalse);
  });

  test('round 9: nothing placed draws nothing; a dragged watermark keeps where it was put', () {
    expect(marksFor(const DesignSpec(kind: DesignKind.watermark), 1, 1), isEmpty, reason: 'the tool opens without a watermark');
    expect(marksFor(const DesignSpec(kind: DesignKind.stamp, text: '  '), 1, 1), isEmpty);
    expect(marksFor(const DesignSpec(kind: DesignKind.watermark, text: 'DRAFT', at: (.3, .7)), 1, 1).single.at, (.3, .7));
  });

  test('tiled watermark: 2 × 3 marks placed inside the page, only on chosen pages', () {
    const s = DesignSpec(kind: DesignKind.watermark, text: 'DRAFT', tiled: true, pages: {2});
    expect(marksFor(s, 1, 3), isEmpty);
    final m = marksFor(s, 2, 3);
    expect(m, hasLength(6));
    expect(m.every((d) => d.at != null && d.at!.$1 > 0 && d.at!.$1 < 1 && d.at!.$2 > 0 && d.at!.$2 < 1), isTrue);
  });
}

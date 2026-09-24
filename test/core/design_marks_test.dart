import 'package:flutter_test/flutter_test.dart';
import 'package:paperly/core/pdf/sf_ops.dart';

void main() {
  test('page numbers honour start page, start number and formats', () {
    const s = DesignSpec(kind: DesignKind.pageNumbers, startPage: 3, startNumber: 1, numberFormat: NumberFormatKind.nOfTotal);
    expect(marksFor(s, 2, 10), isEmpty);
    expect(marksFor(s, 3, 10).single.text, '1 / 8');
    expect(marksFor(s, 10, 10).single.text, '8 / 8');
    const p = DesignSpec(kind: DesignKind.pageNumbers, numberFormat: NumberFormatKind.pageN, pageWord: 'Page');
    expect(marksFor(p, 4, 9).single.text, 'Page 4');
  });

  test('header/footer tokens and page filter', () {
    const s = DesignSpec(kind: DesignKind.headerFooter, headerText: '{filename} — {date}', footerText: '{page} of {total}', fileName: 'a.pdf', dateText: '2026-09-24', pages: {2});
    expect(marksFor(s, 1, 3), isEmpty);
    final m = marksFor(s, 2, 3);
    expect(m.map((e) => e.text), ['a.pdf — 2026-09-24', '2 of 3']);
  });

  test('stamp gets a border, watermark does not', () {
    expect(marksFor(const DesignSpec(kind: DesignKind.stamp, text: 'APPROVED'), 1, 1).single.border, isTrue);
    expect(marksFor(const DesignSpec(kind: DesignKind.watermark, text: 'DRAFT'), 1, 1).single.border, isFalse);
  });
}

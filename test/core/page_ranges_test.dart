import 'package:flutter_test/flutter_test.dart';
import 'package:pdf_nova/core/pdf/page_ranges.dart';

void main() {
  test('spec example 1-3,5,8-12', () {
    expect(parsePageRanges('1-3,5,8-12', 20), [
      [1, 2, 3],
      [5],
      [8, 9, 10, 11, 12],
    ]);
    expect(parsePageSelection(' 1-3, 5 ,2 ', 5), [1, 2, 3, 5]);
  });

  test('rejects invalid input', () {
    for (final bad in ['', '0', '3-1', '1-', 'a', '1,,2', '21', '5-21', '1-2-3']) {
      expect(() => parsePageRanges(bad, 20), throwsFormatException, reason: bad);
    }
  });

  test('chunks and formatting', () {
    expect(chunkPages(7, 3), [
      [1, 2, 3],
      [4, 5, 6],
      [7],
    ]);
    expect(chunkPages(3, 1).length, 3);
    expect(() => chunkPages(3, 0), throwsFormatException);
    expect(formatPageList([9, 1, 2, 3, 5, 8]), '1-3, 5, 8-9');
  });
}

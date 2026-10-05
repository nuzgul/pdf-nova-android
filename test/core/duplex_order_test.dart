import 'package:flutter_test/flutter_test.dart';
import 'package:pdf_nova/core/scanner/scan_processing.dart';
import 'package:pdf_nova/features/scanner/scan_session.dart';

void main() {
  test('double-sided: each back lands after its front, in scan order', () {
    var pages = [
      for (final f in ['f1', 'f2', 'f3']) ScanPage(id: f, photoPath: f, edit: const ScanEdit(), side: 'front'),
    ];
    for (final b in ['b1', 'b2', 'b3', 'b4']) {
      pages = [...pages]..insert(duplexBackIndex(pages), ScanPage(id: b, photoPath: b, edit: const ScanEdit(), side: 'back'));
    }
    expect(pages.map((e) => e.id), ['f1', 'b1', 'f2', 'b2', 'f3', 'b3', 'b4']); // an extra back just goes last
  });

  test('double-sided, reverse stack: fronts 1,3,5,7 then backs 8,6,4,2 give pages 1..8', () {
    ScanPage page(String id, String side) => ScanPage(id: id, photoPath: id, edit: const ScanEdit(), side: side);
    var pages = [
      for (final f in ['p1', 'p3', 'p5', 'p7']) page(f, 'front'),
    ];
    for (final b in ['p8', 'p6', 'p4', 'p2']) {
      pages = [...pages]..insert(duplexBackIndex(pages, reverse: true), page(b, 'back'));
    }
    expect(pages.map((e) => e.id), ['p1', 'p2', 'p3', 'p4', 'p5', 'p6', 'p7', 'p8']);
    // Scanned as "same order" by mistake, then fixed in review.
    var wrong = [
      for (final f in ['p1', 'p3', 'p5', 'p7']) page(f, 'front'),
    ];
    for (final b in ['p8', 'p6', 'p4', 'p2']) {
      wrong = [...wrong]..insert(duplexBackIndex(wrong), page(b, 'back'));
    }
    expect(reverseDuplexBacks(wrong).map((e) => e.id), ['p1', 'p2', 'p3', 'p4', 'p5', 'p6', 'p7', 'p8']);
  });
}

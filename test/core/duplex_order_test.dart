import 'package:flutter_test/flutter_test.dart';
import 'package:paperly/core/scanner/scan_processing.dart';
import 'package:paperly/features/scanner/scan_session.dart';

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
}

import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:pdf_nova/core/errors/pdf_nova_failure.dart';
import 'package:pdf_nova/features/conversion/open_any.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized(); // rootBundle for the bundled fonts
  late Directory dir;
  setUpAll(() async => dir = await Directory.systemTemp.createTemp('open_any'));
  tearDownAll(() => dir.delete(recursive: true));

  test('"Open with" a text file: a PDF made on the phone', () async {
    final f = File('${dir.path}/notes.txt')..writeAsStringSync('Hello PDF NOVA\nمرحبا');
    final pdf = await incomingAsPdf(f);
    expect(ascii.decode(pdf.sublist(0, 5)), '%PDF-');
  });

  test('legacy and unknown formats are refused, not uploaded', () async {
    for (final name in ['old.doc', 'file.bin']) {
      final f = File('${dir.path}/$name')..writeAsBytesSync([1, 2, 3]);
      await expectLater(incomingAsPdf(f), throwsA(isA<PdfNovaFailure>().having((e) => e.kind, 'kind', FailureKind.unsupportedFile)));
    }
  });
}

// Audit 2026-11-21: tools wrote a password-protected document's content out unprotected (Split, Organize, Compress,
// Redact …) and published the copy to Documents.
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:pdf/pdf.dart' show PdfPageFormat;
import 'package:pdf/widgets.dart' as pw;
import 'package:pdf_nova/core/pdf/pdf_ops.dart' show passwordOnce;
import 'package:pdf_nova/core/pdf/sf_ops.dart' show protectPdf;
import 'package:pdf_nova/features/tools/tool_scaffold.dart';
import 'package:pdfrx/pdfrx.dart';

Future<bool> opensWithout(List<int> bytes) async {
  try {
    final d = await PdfDocument.openData(Uint8List.fromList(bytes), passwordProvider: () => null, firstAttemptByEmptyPassword: true);
    await d.dispose();
    return true;
  } on PdfPasswordException {
    return false;
  }
}

void main() {
  final pdfium = File('build/native_assets/windows/pdfium.dll');
  late Uint8List plain;
  setUpAll(() async {
    Pdfrx.pdfiumModulePath = pdfium.absolute.path;
    await pdfrxInitialize();
    final doc = pw.Document()..addPage(pw.Page(pageFormat: PdfPageFormat.a4, build: (_) => pw.Text('medical record')));
    plain = await doc.save();
  });

  test('an output of a protected document gets its password; other cases are left alone', () async {
    final kept = await keepInputPassword(plain, 'record split.pdf', 'secret', 'organize');
    expect(await opensWithout(kept), isFalse, reason: 'protected with the input password');
    final d = await PdfDocument.openData(Uint8List.fromList(kept), passwordProvider: passwordOnce('secret'), firstAttemptByEmptyPassword: false);
    expect(d.pages, hasLength(1));
    await d.dispose();

    expect(identical(await keepInputPassword(plain, 'a.pdf', null, 'organize'), plain), isTrue, reason: 'opened without a password');
    expect(identical(await keepInputPassword(plain, 'a.pdf', '', 'organize'), plain), isTrue, reason: 'owner password only');
    expect(identical(await keepInputPassword(plain, 'a.pdf', 'secret', 'cert_sign'), plain), isTrue, reason: 'a rewrite breaks a signature');
    expect(identical(await keepInputPassword(plain, 'a.pdf', 'secret', 'pdfa'), plain), isTrue, reason: 'PDF/A forbids encryption');
    expect(identical(await keepInputPassword(plain, 'pages.zip', 'secret', 'organize'), plain), isTrue, reason: 'not a PDF');
    final already = await protectPdf(plain, userPassword: 'other');
    expect(identical(await keepInputPassword(already, 'a.pdf', 'secret', 'protect'), already), isTrue);
    expect(identical(await keepInputPassword(already, 'a.pdf', 'secret', 'redact'), already), isTrue, reason: 'already encrypted');
  }, skip: !File('build/native_assets/windows/pdfium.dll').existsSync());
}

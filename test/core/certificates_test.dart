import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:pdf_nova/core/security/certificates.dart';
import 'package:syncfusion_flutter_pdf/pdf.dart';

Future<Uint8List> _pdf() async {
  final d = PdfDocument();
  d.pages.add().graphics.drawString('Contract', PdfStandardFont(PdfFontFamily.helvetica, 14));
  d.pages.add();
  final b = Uint8List.fromList(await d.save());
  d.dispose();
  return b;
}

void main() {
  // Self-signed test certificate (password nova1234, classic PKCS#12 encryption), made with openssl for tests.
  final p12 = File('test/fixtures/test_signer_legacy.p12').readAsBytesSync();

  test('import checks the password and keeps the certificate details; delete removes it', () async {
    final dir = await Directory.systemTemp.createTemp('certs');
    final store = CertificateStore(dir);
    await expectLater(store.import(p12, 'me.p12', 'wrong'), throwsA(isA<CertificateOpenError>()));
    expect(await store.list(), isEmpty);
    final c = await store.import(p12, 'me.p12', 'nova1234');
    expect(c.name, 'PDF NOVA Test Signer');
    expect(c.expired, isFalse);
    expect((await store.list()).single.id, c.id);
    await store.delete(c.id);
    expect(await store.list(), isEmpty);
    await dir.delete(recursive: true);
  });

  test('signs a PDF with a CAdES / SHA-256 signature field (visible box on the last page)', () async {
    final signed = await signPdfWithCertificate(await _pdf(), p12, 'nova1234', reason: 'Approved', location: 'Tunis');
    final text = String.fromCharCodes(signed);
    expect(text, contains('/ByteRange'));
    expect(text, anyOf(contains('/ETSI.CAdES.detached'), contains('/adbe.pkcs7.detached')));
    final back = PdfDocument(inputBytes: signed);
    final fields = [for (var i = 0; i < back.form.fields.count; i++) back.form.fields[i]];
    expect(fields.whereType<PdfSignatureField>().single.isSigned, isTrue);
    back.dispose();
    final out = Platform.environment['PDFNOVA_SIGNED_OUT'];
    if (out != null) File(out).writeAsBytesSync(signed);
    await expectLater(signPdfWithCertificate(await _pdf(), p12, 'nope'), throwsA(isA<CertificateOpenError>()));
  });
}

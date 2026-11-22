// End-to-end: Security tools (protect, redact, metadata, certificate signature) and the rule that Unlock stays
// inactive. Real input -> the engine call the screen makes -> file on disk -> reopened by PDFium and Syncfusion; the
// signature is checked cryptographically with OpenSSL when it is installed.
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' show Rect;

import 'package:flutter_test/flutter_test.dart';
import 'package:pdf_nova/core/errors/pdf_nova_failure.dart';
import 'package:pdf_nova/core/pdf/pdf_ops.dart';
import 'package:pdf_nova/core/pdf/pdf_tools.dart';
import 'package:pdf_nova/core/pdf/pdfium_edit.dart' show pdfiumRead;
import 'package:pdf_nova/core/pdf/redaction.dart';
import 'package:pdf_nova/core/pdf/sf_ops.dart';
import 'package:pdf_nova/core/security/certificates.dart';
import 'package:pdf_nova/features/tools/tool_registry.dart';
import 'package:pdfrx/pdfrx.dart';
import 'package:syncfusion_flutter_pdf/pdf.dart' as sf;

import 'e2e_helpers.dart';

void main() {
  late String report;
  setUpAll(() async {
    await initEngines('security');
    report = save('report.pdf', await reportPdf(pages: 3));
  });
  tearDownAll(disposeEngines);

  Future<Object?> openError(List<int> pdf, String? password) async {
    try {
      final d = await PdfDocument.openData(Uint8List.fromList(pdf), passwordProvider: passwordOnce(password), firstAttemptByEmptyPassword: password == null);
      await d.dispose();
      return null;
    } catch (e) {
      return e;
    }
  }

  test('protect AES-256: no password or a wrong one is refused by PDFium and Syncfusion; the right one opens the text', () async {
    final out = save('protected.pdf', await protectPdf(File(report).readAsBytesSync(), userPassword: 'Tr0ub4dor&3'));
    final bytes = File(out).readAsBytesSync();
    expect(await openError(bytes, null), isA<PdfPasswordException>());
    expect(await openError(bytes, 'wrong'), isA<PdfPasswordException>());
    expect(() => sf.PdfDocument(inputBytes: bytes), throwsA(anything), reason: 'Syncfusion needs the password too');
    expect((await texts(bytes, password: 'Tr0ub4dor&3'))[2], contains('MARKER3'));
    expect(sfTexts(bytes, password: 'Tr0ub4dor&3')[0], contains('MARKER1'));
    final raw = latin1.decode(bytes, allowInvalid: true);
    expect(raw, contains('/Encrypt'));
    expect(RegExp(r'/V\s*5').hasMatch(raw) && RegExp(r'/R\s*6').hasMatch(raw), isTrue, reason: 'AES-256 (V5 R6) security handler');
    expect(raw, isNot(contains('MARKER1')), reason: 'content streams are encrypted');
    expect(await openError(File(report).readAsBytesSync(), null), isNull, reason: 'the original stays unprotected');
  });

  test('protect AES-128 with an owner password and restrictions: permissions bind the user password', () async {
    final out = await protectPdf(
      File(report).readAsBytesSync(),
      userPassword: 'reader',
      ownerPassword: 'owner-secret',
      aes128: true,
      allowPrint: true,
      allowCopy: false,
      allowAnnotations: false,
      allowAssembly: false,
    );
    final raw = latin1.decode(out, allowInvalid: true);
    expect(RegExp(r'/V\s*4').hasMatch(raw), isTrue, reason: 'AES-128 (V4): ${RegExp(r'/Encrypt.{0,300}', dotAll: true).firstMatch(raw)?[0]}');
    final d = await PdfDocument.openData(out, passwordProvider: passwordOnce('reader'), firstAttemptByEmptyPassword: false);
    try {
      // P bits per ISO 32000 table 22 (pdfrx's own getters read the wrong bits): 3 print, 5 copy, 6 annotations,
      // 11 assemble, 12 high-quality print.
      final p = d.permissions!.permissions;
      bool bit(int n) => p & (1 << (n - 1)) != 0;
      expect([bit(3), bit(5), bit(6), bit(11), bit(12)], [true, false, false, false, true], reason: p.toRadixString(2));
    } finally {
      await d.dispose();
    }
    expect((await texts(out, password: 'owner-secret'))[0], contains('MARKER1'), reason: 'the owner password opens it too');
    // Re-protect an already protected file (current password given), with a new password.
    final again = await protectPdf(out, userPassword: 'second', currentPassword: 'owner-secret');
    expect(await openError(again, 'reader'), isA<PdfPasswordException>());
    expect((await texts(again, password: 'second'))[1], contains('MARKER2'));
  });

  test('UNLOCK PDF stays inactive: not listed among the tools, not marked implemented', () {
    expect(allTools.where((t) => t.id == 'unlock'), isEmpty);
    expect(implementedTools, isNot(contains('unlock')));
  });

  test('redact: searched term and a drawn box are removed from the file itself, not just covered', () async {
    final before = File(report).readAsBytesSync();
    expect(allStreams(before), contains('MARKER2'), reason: 'the term is in the original content stream');
    final d = await PdfDocument.openFile(report);
    final boxes = await findTermRects(d, 'MARKER2');
    final pii = await findPii(d);
    await d.dispose();
    expect(boxes.keys, [1]);
    expect(pii.where((m) => m.kind == PiiKind.email).map((m) => m.page).toSet(), {0, 1, 2}, reason: 'finance@example.com on every page');
    final map = <int, List<Rect>>{
      1: [...boxes[1]!, ...pii.where((m) => m.page == 1).expand((m) => m.rects)],
      2: [const Rect.fromLTWH(56, 56, 300, 30)], // drawn over the page 3 heading
    };
    final progress = <(int, int)>[];
    final out = save('redacted.pdf', await redactPdf(report, map, mustNotContain: const ['MARKER2'], dpi: 150, onProgress: (a, b) => progress.add((a, b))));
    final bytes = File(out).readAsBytesSync();
    expect(progress.last, (2, 2));
    // 1. No reader finds it, 2. it is not in any (inflated) content stream, 3. redacted pages carry no text objects.
    final t = await texts(bytes);
    expect(t.join(' '), isNot(contains('MARKER2')));
    expect(sfTexts(bytes).join(' '), isNot(contains('MARKER2')));
    expect(allStreams(bytes), isNot(contains('MARKER2')));
    expect(allStreams(bytes), isNot(contains('Section 3')), reason: 'the page 3 heading under the drawn box is gone too');
    final objects = await pdfiumRead(out, (e) => [for (var i = 0; i < e.pageCount; i++) e.withPage(i, (p) => p.textObjects().length)]);
    expect(objects[1], 0);
    expect(objects[2], 0);
    expect(t[0], contains('MARKER1'), reason: 'the untouched page keeps its real text');
    expect((await links(bytes))[0].single.url, 'https://example.com/pdfnova', reason: 'and its link');
    // 4. The boxes are black pixels on the page.
    final box = boxes[1]!.first;
    expect(await inkShare(bytes, box.deflate(1), page: 1, color: 0x000000, tol: 30), greaterThan(.9));
    // 5. White boxes: same removal, white fill.
    final white = await redactPdf(report, {1: boxes[1]!}, white: true, mustNotContain: const ['MARKER2'], dpi: 120);
    expect(allStreams(white), isNot(contains('MARKER2')));
    expect(await inkShare(white, boxes[1]!.first.deflate(1), page: 1, color: 0xFFFFFF, tol: 30), greaterThan(.9));
  });

  test('redact: a page rendered above the 8000 px cap keeps its boxes on the text (no squashed rendering)', () async {
    final d = await PdfDocument.openFile(report);
    final boxes = await findTermRects(d, 'MARKER2');
    await d.dispose();
    // A4 at 720 dpi is 5950 x 8420 px: only the height is over the cap. Clamping each side on its own squashed the
    // page vertically while the boxes kept the full scale, so they landed below the text.
    final out = await redactPdf(report, {1: boxes[1]!}, mustNotContain: const ['MARKER2'], dpi: 720);
    expect(await inkShare(out, boxes[1]!.first.deflate(1), page: 1, color: 0x000000, tol: 30), greaterThan(.9));
    final r = await pdfiumRead(save('redacted_big.pdf', out), (e) => e.withPage(1, (p) => (p.width, p.height)));
    expect((r.$1 - 595.3).abs() < 1 && (r.$2 - 841.9).abs() < 1, isTrue, reason: 'the page keeps its A4 size: $r');
  });

  test('redact: a searched term left on a page without boxes fails verification and nothing is returned', () async {
    await expectLater(
      redactPdf(
        report,
        {
          0: const [Rect.fromLTWH(400, 700, 20, 20)],
        },
        mustNotContain: const ['MARKER2'],
        dpi: 100,
      ),
      throwsA(isA<PdfNovaFailure>().having((f) => f.kind, 'kind', FailureKind.redactionVerificationFailed)),
    );
  });

  test('wrong password: a typed wrong password fails fast with "incorrect password" instead of retrying forever', () async {
    final out = save('protected_wrong.pdf', await protectPdf(File(report).readAsBytesSync(), userPassword: 'right'));
    final sw = Stopwatch()..start();
    await expectLater(openForProcessing(out, password: 'wrong'), throwsA(isA<PdfNovaFailure>()));
    expect(sw.elapsed, lessThan(const Duration(seconds: 10)), reason: 'one attempt, no retry loop (${sw.elapsed})');
    final d = await openForProcessing(out, password: 'right');
    expect(d.pages, hasLength(3));
    await d.dispose();
  });

  test('metadata: read, remove selected fields, spoof others; EXIF stripped from photos', () async {
    final before = await readMetadata(File(report).readAsBytesSync());
    expect(before.fields, containsPair('author', 'Jane Analyst'));
    expect(before.fields, containsPair('title', 'Quarterly Report'));
    final out = save('meta.pdf', await removeMetadata(File(report).readAsBytesSync(), fields: {'author', 'keywords', 'producer'}, replace: {'creator': 'Office'}));
    final after = await readMetadata(File(out).readAsBytesSync());
    expect(after.fields['author'], isNull);
    expect(after.fields['keywords'], isNull);
    expect(after.fields['creator'], 'Office');
    expect(after.fields['title'], 'Quarterly Report', reason: 'fields not chosen are kept');
    final raw = latin1.decode(File(out).readAsBytesSync(), allowInvalid: true);
    expect(raw, isNot(contains('Jane Analyst')), reason: 'the removed author is gone from the file, not kept in an earlier revision');
    expect(raw, isNot(contains('report, finance')));
    expect(RegExp('startxref').allMatches(raw), hasLength(1), reason: 'one revision');
    expect((await texts(File(out).readAsBytesSync()))[0], contains('MARKER1'));
    // Audit 2026-11-21: the XMP copy kept what /Info no longer had (a PDF/A file's dc:title / producer).
    final archived = await buildPdfA([ArchivePage(200, 280, photoJpeg(w: 200, h: 280), const [])], fontsFromFiles(), title: 'Secret Merger Plan');
    expect(latin1.decode(archived, allowInvalid: true), contains('Secret Merger Plan'), reason: 'the fixture has XMP');
    final cleaned = await removeMetadata(archived, fields: {'title'});
    expect(latin1.decode(cleaned, allowInvalid: true), isNot(contains('Secret Merger Plan')), reason: 'gone from /Info and from the XMP');
    expect((await texts(cleaned)), hasLength(1), reason: 'still a readable PDF');
    // A PDF with an EXIF-bearing camera photo: detected, then re-embedded without it.
    final exifJpeg = _withExif(photoJpeg(w: 400, h: 300));
    final withExif = save('exif.pdf', await pdfWithJpeg(exifJpeg));
    expect(await countExifImages(withExif), 1);
    final stripped = save('exif_stripped.pdf', await stripExifImages(withExif));
    expect(await countExifImages(stripped), 0);
    expect(await imageCounts(stripped), [1], reason: 'the photo itself stays');
    // Audit 2026-11-21: a photo inside a form XObject (here: the EXIF PDF used as a letterhead) was not counted.
    final nested = save('exif_nested.pdf', await addLetterhead(report, letterheadPdf: File(withExif).readAsBytesSync()));
    expect(await countExifImages(nested), greaterThanOrEqualTo(1), reason: 'counted, so the result says it is still there');
  });

  test('certificate signature: CAdES / SHA-256, visible box on the last page, ByteRange covers the file, OpenSSL verifies', () async {
    final p12 = File('test/fixtures/test_signer_legacy.p12').readAsBytesSync();
    final out = save('signed.pdf', await signPdfWithCertificate(File(report).readAsBytesSync(), p12, 'nova1234', reason: 'Approved', location: 'Tunis', at: DateTime.utc(2026, 10, 3, 9)));
    final bytes = File(out).readAsBytesSync();
    final back = sf.PdfDocument(inputBytes: bytes);
    final sig = [for (var i = 0; i < back.form.fields.count; i++) back.form.fields[i]].whereType<sf.PdfSignatureField>().single;
    expect(sig.isSigned, isTrue);
    expect(back.pages.indexOf(sig.page!), 2, reason: 'on the last page');
    back.dispose();
    expect(sfTexts(bytes)[2], contains('MARKER3'), reason: 'content unchanged');
    // The visible box (lavender fill, indigo frame) at the bottom right of the last page, rendered by PDFium.
    expect(await inkShare(bytes, const Rect.fromLTWH(595.28 - 225, 841.89 - 70, 200, 46), page: 2, color: 0xF3F1FF, tol: 20), greaterThan(.3));
    expect(await inkShare(bytes, const Rect.fromLTWH(595.28 - 225, 841.89 - 70, 200, 46), page: 2, dark: 140), greaterThan(.01), reason: '"Digitally signed by …" text in the box');
    final m = RegExp(r'/ByteRange\s*\[\s*(\d+)\s+(\d+)\s+(\d+)\s+(\d+)\s*\]').firstMatch(latin1.decode(bytes, allowInvalid: true))!;
    final [a, b, c, d] = [for (var i = 1; i <= 4; i++) int.parse(m[i]!)];
    expect(a, 0);
    expect(c + d, bytes.length, reason: 'the signature covers the whole file');
    final openssl = await Process.run('openssl', ['version']).then((r) => r.exitCode == 0).catchError((_) => false);
    if (!openssl) {
      markTestSkipped('openssl not installed: cryptographic check skipped');
      return;
    }
    final hex = latin1.decode(bytes.sublist(a + b + 1, c - 1)).replaceAll(RegExp(r'(00)+$'), '');
    final der = [for (var i = 0; i + 1 < hex.length; i += 2) int.parse(hex.substring(i, i + 2), radix: 16)];
    final sigFile = save('sig.der', der), content = save('content.bin', [...bytes.sublist(a, a + b), ...bytes.sublist(c, c + d)]);
    final r = await Process.run('openssl', ['cms', '-verify', '-binary', '-inform', 'DER', '-in', sigFile, '-content', content, '-noverify', '-out', '${e2eDir.path}/null.bin']);
    expect(r.exitCode, 0, reason: 'openssl cms -verify: ${r.stderr}');
    final printed = await Process.run('openssl', ['cms', '-cmsout', '-print', '-inform', 'DER', '-in', sigFile]);
    expect('${printed.stdout}', contains('sha256'));
    // Any change after signing breaks it.
    final tampered = Uint8List.fromList(bytes);
    tampered[a + 100] ^= 1;
    final t2 = save('content2.bin', [...tampered.sublist(a, a + b), ...tampered.sublist(c, c + d)]);
    final bad = await Process.run('openssl', ['cms', '-verify', '-binary', '-inform', 'DER', '-in', sigFile, '-content', t2, '-noverify', '-out', '${e2eDir.path}/null2.bin']);
    expect(bad.exitCode, isNot(0));
  });
}

/// A JPEG with an APP1 Exif segment (camera make "PDFNOVA"), inserted right after SOI.
Uint8List _withExif(Uint8List jpeg) {
  final tiff = [
    0x4D,
    0x4D,
    0x00,
    0x2A,
    0x00,
    0x00,
    0x00,
    0x08,
    0x00,
    0x01,
    0x01,
    0x0F,
    0x00,
    0x02,
    0x00,
    0x00,
    0x00,
    0x08,
    0x00,
    0x00,
    0x00,
    0x1A,
    0x00,
    0x00,
    0x00,
    0x00,
    ...ascii.encode('PDFNOVA'),
    0,
  ];
  final payload = [...ascii.encode('Exif'), 0, 0, ...tiff];
  final len = payload.length + 2;
  return Uint8List.fromList([0xFF, 0xD8, 0xFF, 0xE1, len >> 8, len & 0xFF, ...payload, ...jpeg.sublist(2)]);
}

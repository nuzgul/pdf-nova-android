// Round 23 fuzz corpus findings, as fast targeted regressions (the full corpus: test/fuzz/fuzz_inputs_test.dart).
// Before the fixes each case hung, overflowed the stack or took hundreds of MB to GBs of memory; now each is refused
// in well under a second as a damaged / too large file.
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:archive/archive.dart' show getCrc32;
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:pdf_nova/core/conversion/office_layout.dart' show ooxmlUnzip;
import 'package:pdf_nova/core/errors/pdf_nova_failure.dart';
import 'package:pdf_nova/core/pdf/image_pdf.dart';
import 'package:pdf_nova/core/pdf/pdf_ops.dart' show checkPdfStreams;
import 'package:pdf_nova/core/pdf/sf_ops.dart' show DesignKind, DesignSpec, Fonts, applyDesign, openSf, sfJob;

Matcher failure(FailureKind k) => throwsA(isA<PdfNovaFailure>().having((f) => f.kind, 'kind', k));

/// A one-page PDF whose objects are [objects] (1: catalog, 2: pages, 3: page, 4: content, 5: font).
Uint8List pdf(List<String> objects) {
  final b = BytesBuilder()..add(latin1.encode('%PDF-1.7\n'));
  final offsets = <int>[];
  for (final (i, o) in objects.indexed) {
    offsets.add(b.length);
    b.add(latin1.encode('${i + 1} 0 obj\n$o\nendobj\n'));
  }
  final xref = b.length;
  b.add(latin1.encode('xref\n0 ${objects.length + 1}\n0000000000 65535 f \n${offsets.map((o) => '${o.toString().padLeft(10, '0')} 00000 n \n').join()}'));
  b.add(latin1.encode('trailer\n<< /Size ${objects.length + 1} /Root 1 0 R >>\nstartxref\n$xref\n%%EOF\n'));
  return b.toBytes();
}

const _page = '<< /Type /Page /Parent 2 0 R /MediaBox [0 0 595 842] /Contents 4 0 R /Resources << /Font << /F1 5 0 R >> >> >>';
const _font = '<< /Type /Font /Subtype /Type1 /BaseFont /Helvetica >>';
String _stream(List<int> data, {String dict = ''}) => '<< /Length ${data.length} $dict>>\nstream\n${latin1.decode(data)}\nendstream';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  group('images: the size a header claims is refused before any decoder allocates', () {
    Uint8List jpegClaiming(int w, int h) {
      final jpg = Uint8List.fromList(img.encodeJpg(img.Image(width: 8, height: 8)));
      final sof = [for (var i = 0; i < jpg.length - 1; i++) if (jpg[i] == 0xFF && jpg[i + 1] == 0xC0) i].first;
      ByteData.sublistView(jpg, sof + 5, sof + 9)
        ..setUint16(0, h)
        ..setUint16(2, w);
      return jpg;
    }

    test('header sizes of JPEG, PNG, GIF, BMP read from the bytes', () {
      final pic = img.Image(width: 37, height: 21);
      expect(imageHeaderSize(Uint8List.fromList(img.encodeJpg(pic))), (37, 21));
      expect(imageHeaderSize(img.encodePng(pic)), (37, 21));
      expect(imageHeaderSize(img.encodeGif(pic)), (37, 21));
      expect(imageHeaderSize(img.encodeBmp(pic)), (37, 21));
      expect(imageHeaderSize(jpegClaiming(65500, 65500)), (65500, 65500));
    });

    test('a JPEG claiming 65,500 × 65,500 pixels: refused at once (before: gigabytes, then a hang)', () {
      final sw = Stopwatch()..start();
      expect(() => decodeImageChecked(jpegClaiming(65500, 65500)), failure(FailureKind.fileTooLarge));
      expect(sw.elapsedMilliseconds, lessThan(1000));
    });

    test('a GIF claiming 65,535 × 65,535: refused', () {
      final gif = Uint8List.fromList(img.encodeGif(img.Image(width: 2, height: 2)));
      ByteData.sublistView(gif, 6, 10)
        ..setUint16(0, 65535, Endian.little)
        ..setUint16(2, 65535, Endian.little);
      expect(() => decodeImageChecked(gif), failure(FailureKind.fileTooLarge));
    });

    test('a real photo still decodes', () {
      final photo = File('test/fixtures/scanner/emulator_light_desk_capture.jpg').readAsBytesSync();
      expect(decodeImageChecked(photo)!.width, greaterThan(100));
    });
  });

  test('Office: a zip that lies about its sizes (declares 1 KB, inflates to 600 MB) is refused, not inflated', () {
    final zeros = Uint8List(600 << 20);
    final deflated = ZLibCodec(raw: true).encode(zeros);
    final crc = getCrc32(zeros);
    final name = utf8.encode('word/document.xml');
    final local = ByteData(30)
      ..setUint32(0, 0x04034b50, Endian.little)
      ..setUint16(4, 20, Endian.little)
      ..setUint16(8, 8, Endian.little)
      ..setUint32(14, crc, Endian.little)
      ..setUint32(18, deflated.length, Endian.little)
      ..setUint32(22, 1000, Endian.little) // the lie
      ..setUint16(26, name.length, Endian.little);
    final central = ByteData(46)
      ..setUint32(0, 0x02014b50, Endian.little)
      ..setUint16(4, 20, Endian.little)
      ..setUint16(6, 20, Endian.little)
      ..setUint16(10, 8, Endian.little)
      ..setUint32(16, crc, Endian.little)
      ..setUint32(20, deflated.length, Endian.little)
      ..setUint32(24, 1000, Endian.little)
      ..setUint16(28, name.length, Endian.little);
    final body = BytesBuilder()
      ..add(local.buffer.asUint8List())
      ..add(name)
      ..add(deflated);
    final cdAt = body.length;
    body
      ..add(central.buffer.asUint8List())
      ..add(name);
    final end = ByteData(22)
      ..setUint32(0, 0x06054b50, Endian.little)
      ..setUint16(8, 1, Endian.little)
      ..setUint16(10, 1, Endian.little)
      ..setUint32(12, 46 + name.length, Endian.little)
      ..setUint32(16, cdAt, Endian.little);
    body.add(end.buffer.asUint8List());
    expect(() => ooxmlUnzip(body.toBytes()), failure(FailureKind.corruptPdf));
  });

  group('PDF', () {
    test('a content stream that inflates to 200 MB is refused at import (before: +390 MB in PDFium)', () {
      final bomb = ZLibCodec().encode(Uint8List(200 << 20));
      final doc = pdf(['<< /Type /Catalog /Pages 2 0 R >>', '<< /Type /Pages /Kids [3 0 R] /Count 1 >>', _page, _stream(bomb, dict: '/Filter /FlateDecode '), _font]);
      expect(() => checkPdfStreams(doc), failure(FailureKind.corruptPdf));
      final normal = pdf(['<< /Type /Catalog /Pages 2 0 R >>', '<< /Type /Pages /Kids [3 0 R] /Count 1 >>', _page, _stream(ZLibCodec().encode(latin1.encode('BT /F1 12 Tf 72 720 Td (Hi) Tj ET')), dict: '/Filter /FlateDecode '), _font]);
      checkPdfStreams(normal); // a normal file passes
    });

    test('a page tree that loops: Page Numbers ends — refused or done — instead of spinning (before: > 25 s, endless)', () async {
      final loop = pdf(['<< /Type /Catalog /Pages 2 0 R >>', '<< /Type /Pages /Kids [2 0 R 3 0 R] /Count 2 >>', _page, _stream(latin1.encode('BT ET')), _font]);
      final fonts = await Fonts.load();
      try {
        await applyDesign(loop, fonts, const DesignSpec(kind: DesignKind.pageNumbers)).timeout(const Duration(seconds: 20));
      } on PdfNovaFailure {
        // refused as damaged: fine
      }
    });

    test('a Syncfusion job that never reports its document opened is stopped and fails as damaged', () async {
      await expectLater(sfJob(() async => Future<int>.delayed(const Duration(seconds: 30), () => 1), openLimit: const Duration(seconds: 1)), failure(FailureKind.corruptPdf));
    });

    test('a stream whose /Length points at itself: damaged, not a stack overflow', () async {
      final self = pdf(['<< /Type /Catalog /Pages 2 0 R >>', '<< /Type /Pages /Kids [3 0 R] /Count 1 >>', _page, '<< /Length 4 0 R >>\nstream\nBT ET\nendstream', _font]);
      await expectLater(
        sfJob(() {
          final d = openSf(self, null);
          return d.pages[0].graphics; // where Syncfusion recursed
        }),
        failure(FailureKind.corruptPdf),
      );
    });
  });
}

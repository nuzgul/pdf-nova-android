// Round 23: text → PDF (Open with … .txt, AI / translation / compare exports) on long inputs. Before: a paragraph
// longer than a page threw "Widget won't fit into the page"; a 2 MB run without spaces took minutes; every page stayed
// in memory until the save (an 800 KB file of short lines: +800 MB).
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:pdf_nova/core/pdf/pdf_ops.dart' show pageText;
import 'package:pdf_nova/core/pdf/sf_ops.dart';
import 'package:pdf_nova/features/conversion/simple_tools.dart';
import 'package:pdfrx/pdfrx.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final pdfium = File('build/native_assets/windows/pdfium.dll');
  late Fonts fonts;
  setUpAll(() async {
    fonts = await Fonts.load();
    if (pdfium.existsSync()) {
      Pdfrx.pdfiumModulePath = pdfium.absolute.path;
      await pdfrxInitialize();
    }
  });

  test('a paragraph several pages long continues on the next pages, nothing lost', () async {
    final para = List.generate(4000, (i) => 'word$i').join(' '); // ~35 KB, one line, ~10 pages
    final pdf = await textToPdf(para, fonts);
    final d = await PdfDocument.openData(pdf);
    try {
      expect(d.pages.length, greaterThan(3));
      final text = StringBuffer();
      for (final p in d.pages) {
        text.write(await pageText(p));
      }
      expect(text.toString(), contains('word0'));
      expect(text.toString(), contains('word3999'));
    } finally {
      await d.dispose();
    }
  }, skip: pdfium.existsSync() ? false : 'host PDFium not built');

  test('long texts are laid out in parts and joined: all pages, in order', () async {
    final lines = [for (var i = 0; i < 9000; i++) 'Line $i of a long log file'];
    expect(textPdfChunks(lines).length, greaterThan(1));
    final pdf = await textToPdf(lines.join('\n'), fonts);
    final d = await PdfDocument.openData(pdf);
    try {
      expect(await pageText(d.pages.first), contains('Line 0 of'));
      expect(await pageText(d.pages.last), contains('Line 8999 of'));
    } finally {
      await d.dispose();
    }
  }, timeout: const Timeout(Duration(minutes: 3)), skip: pdfium.existsSync() ? false : 'host PDFium not built');

  test('pieces: cut at spaces, unbroken runs wrapped every 60 characters, surrogate pairs kept whole', () {
    final para = ('lorem ' * 1000).trim();
    final pieces = textPieces(para);
    expect(pieces.every((p) => p.length <= 3000), isTrue);
    expect(pieces.join(' ').split(' ').length, 1000, reason: 'no word lost or split');
    final run = textPieces('x' * 150).single;
    expect(run.split('\n').map((l) => l.length), [60, 60, 30]);
    final emoji = textPieces('😀' * 100).single; // 200 UTF-16 units, 2 per character
    for (final line in emoji.split('\n')) {
      expect(line.runes.every((r) => r == 0x1F600), isTrue, reason: 'no half character');
    }
  });

  test('a 2 MB run without a space converts in seconds, not minutes', () async {
    final sw = Stopwatch()..start();
    final pdf = await textToPdf('x' * 2000000, fonts);
    expect(pdf.length, greaterThan(1000));
    expect(sw.elapsed, lessThan(const Duration(seconds: 60)));
  }, timeout: const Timeout(Duration(minutes: 3)), skip: pdfium.existsSync() ? false : 'host PDFium not built');
}

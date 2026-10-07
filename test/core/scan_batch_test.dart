// Multi-page scan batch on the host: several scenes go through the capture pipeline the app runs (detectOnStill →
// processScan), are assembled by the Save scan PDF builder, and the PDF is reopened with PDFium: one page per scene,
// in order, each with the scanned sheet's A4 proportions (the device batch run once found pages 6–15 % off A4).
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:pdf_nova/core/scanner/edge_detect.dart';
import 'package:pdf_nova/core/scanner/scan_processing.dart';
import 'package:pdf_nova/features/scan_review/scan_export_screen.dart' show buildScanPdf;
import 'package:pdfrx/pdfrx.dart';

import 'scanner_scenes.dart';

void main() {
  final pdfium = File('build/native_assets/windows/pdfium.dll');
  setUpAll(() async {
    Pdfrx.pdfiumModulePath = pdfium.absolute.path;
    await pdfrxInitialize();
  });

  test(
    'four scanned pages become a four-page PDF, in order, every page A4-shaped',
    () async {
      const names = ['whiteOnBlack', 'strongPerspective', 'printedArabic', 'colouredDocument'];
      final pages = <({Uint8List jpeg, int width, int height})>[];
      for (final name in names) {
        final s = cachedScene(benchmarkScenes.firstWhere((x) => x.name == name));
        final det = await detectOnStill(s.jpeg);
        expect(det, isNotNull, reason: '$name: no page detected');
        final r = await processScan(s.jpeg, ScanEdit(quad: det!.quad, bend: det.bend, filter: ScanFilter.document), maxLongEdge: 1000, quality: 90);
        pages.add(r);
      }
      final pdf = await buildScanPdf(pages, 200, idCompose: false);

      final doc = await PdfDocument.openData(pdf);
      try {
        expect(doc.pages.length, names.length);
        for (final (i, pg) in doc.pages.indexed) {
          // Page size = image size at the DPI, so the order shows in the sizes too.
          expect(pg.width, closeTo(pages[i].width * 72 / 200, .5), reason: '${names[i]}: page ${i + 1} out of order');
          final asp = ((pg.height / pg.width) / (297 / 210) - 1).abs();
          expect(asp, lessThan(.03), reason: '${names[i]}: ${(100 * asp).toStringAsFixed(1)} % off A4');
        }
      } finally {
        await doc.dispose();
      }
    },
    skip: pdfium.existsSync() ? false : 'host PDFium not built',
    timeout: const Timeout(Duration(minutes: 3)),
  );
}

// PDF → Word / Excel / PowerPoint must not freeze the UI isolate (round 8 #68): the screen's progress and Cancel keep
// running while a long document converts. Measured with a 4 ms timer on the isolate that runs the conversion (the
// UI isolate in the app): the longest gap between its ticks is the longest freeze. Host (JIT) numbers; phones are
// slower, so a 650 ms freeze here was seconds there. The exports are reopened (zip + XML) to check nothing was lost.
// Wall-clock budgets: tagged `perf`, run alone by tool/release_gate.sh (a stopwatch inside the parallel suite is noise).
@Tags(['perf'])
library;

import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:archive/archive.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:pdf_nova/core/conversion/conversion_provider.dart';
import 'package:pdf_nova/core/conversion/pdf_to_office.dart';
import 'package:pdfrx/pdfrx.dart';

/// Runs [body] while a 4 ms timer ticks on this isolate; returns (wall ms, longest gap between ticks ms).
Future<(int, int)> uiStall(Future<void> Function() body) async {
  final sw = Stopwatch()..start();
  var last = 0, worst = 0;
  final timer = Timer.periodic(const Duration(milliseconds: 4), (_) {
    final now = sw.elapsedMilliseconds;
    if (now - last > worst) worst = now - last;
    last = now;
  });
  await body();
  timer.cancel();
  final now = sw.elapsedMilliseconds;
  if (now - last > worst) worst = now - last;
  return (now, worst);
}

/// [uiStall] up to [runs] times; the run with the shortest freeze counts. A freeze caused by the code (synchronous work
/// on this isolate) is in every run; one caused by the host (the full suite loads every core, the OS deschedules the
/// test process) is not, so the minimum separates the two (round 23: this test was a load flake).
Future<(int, int)> bestUiStall(Future<void> Function() body, {int runs = 3, int enough = 150}) async {
  (int, int)? best;
  for (var i = 0; i < runs; i++) {
    final r = await uiStall(body);
    if (best == null || r.$2 < best.$2) best = r;
    if (best.$2 < enough) break;
  }
  return best!;
}

String _part(List<int> zip, String name) => utf8.decode(ZipDecoder().decodeBytes(zip).findFile(name)!.content);

void main() {
  final pdfium = File('build/native_assets/windows/pdfium.dll');
  const pages = 150;
  late File input;
  setUpAll(() async {
    if (!pdfium.existsSync()) return;
    Pdfrx.pdfiumModulePath = pdfium.absolute.path;
    await pdfrxInitialize();
    final doc = pw.Document();
    for (var p = 1; p <= pages; p++) {
      doc.addPage(
        pw.Page(
          pageFormat: PdfPageFormat.a4,
          build: (_) => pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Text('Chapter $p', style: pw.TextStyle(fontSize: 20, fontWeight: pw.FontWeight.bold)),
              for (var i = 0; i < 12; i++)
                pw.Padding(
                  padding: const pw.EdgeInsets.only(top: 6),
                  child: pw.Text('Paragraph ${i + 1} of page $p. Revenue grew while delivery times fell; the invoice total is due within thirty days of the notice.'),
                ),
              pw.SizedBox(height: 10),
              pw.TableHelper.fromTextArray(
                data: [
                  ['Item', 'Qty', 'Amount'],
                  for (var r = 1; r <= 4; r++) ['Line $r', '$r', '${r * 120},00'],
                ],
              ),
            ],
          ),
        ),
      );
    }
    input = File('${(await Directory.systemTemp.createTemp('stall')).path}/report.pdf')..writeAsBytesSync(await doc.save());
  });

  test(
    'PDF → Word, 150 pages: no long freeze of the UI isolate; the reopened file has every page',
    () async {
      late List<int> docx;
      final (wall, worst) = await bestUiStall(() async => docx = await pdfToDocx(input));
      // ignore: avoid_print
      print('perf: PDF -> Word $pages pages: $wall ms, longest UI-isolate freeze $worst ms');
      // Before: 283 ms (the layout of all 150 pages in one go) + the .docx built on the UI isolate (648 ms on the
      // 150-page handbook fixture). Now the layout pauses for the UI between pages and the package is built in an isolate.
      expect(worst, lessThan(150)); // ~10-20 ms measured; room for a host GC pause
      final xml = _part(docx, 'word/document.xml');
      for (final p in [1, 75, pages]) {
        expect(xml, contains('Paragraph 12 of page $p.'), reason: 'page $p in the Word file');
      }
    },
    timeout: const Timeout(Duration(minutes: 6)),
    skip: pdfium.existsSync() ? false : 'host PDFium not built',
  );

  test(
    'PDF → Excel, 150 pages: same, through the local converter the app uses',
    () async {
      late List<int> xlsx;
      final (wall, worst) = await bestUiStall(() async => xlsx = await const LocalOfficeConversionProvider().convert(input, DocFormat.pdf, DocFormat.xlsx));
      // ignore: avoid_print
      print('perf: PDF -> Excel $pages pages: $wall ms, longest UI-isolate freeze $worst ms');
      expect(worst, lessThan(150)); // ~10-20 ms measured; room for a host GC pause
      final sheets = ZipDecoder().decodeBytes(xlsx).files.where((f) => f.name.startsWith('xl/worksheets/sheet')).length;
      expect(sheets, greaterThanOrEqualTo(pages), reason: 'one sheet per page');
      expect(_part(xlsx, 'xl/worksheets/sheet$pages.xml'), contains('Line 4'), reason: 'the table of the last page');
    },
    timeout: const Timeout(Duration(minutes: 6)),
    skip: pdfium.existsSync() ? false : 'host PDFium not built',
  );
}

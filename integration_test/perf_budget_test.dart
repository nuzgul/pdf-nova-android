// Performance budgets on a real phone (audit PERF-4): the 150-page fixture (text, photos, scans) is opened,
// rendered and merged with the app's own PDFium paths; each step must stay under a generous budget (≈ 2–3× what a
// mid-range phone measures), so a 2× regression fails. Prints the timings and peak RSS for docs/perf/.
//   flutter test integration_test/perf_budget_test.dart --flavor qa -d <device> --dart-define-from-file=config/firebase_qa.json
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:path_provider/path_provider.dart';
import 'package:pdf_nova/core/pdf/pdf_ops.dart';
import 'package:pdfrx/pdfrx.dart';

import 'large_pdf_fixture.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('150-page PDF: open, first render, merge stay within budget', (t) async {
    await t.runAsync(() async {
      await pdfrxFlutterInitialize();
      final dir = await getTemporaryDirectory();
      final file = File('${dir.path}/perf_budget.pdf')..writeAsBytesSync(await buildLargePdf());
      var peakRss = ProcessInfo.currentRss;
      int ms(Stopwatch s) => s.elapsedMilliseconds;

      final open = Stopwatch()..start();
      final doc = await openForProcessing(file.path);
      final tOpen = ms(open);

      final render = Stopwatch()..start();
      final page = await renderPageBgra(doc.pages.first, 150);
      final tRender = ms(render);
      expect(page.width, greaterThan(0));
      await doc.dispose();
      if (ProcessInfo.currentRss > peakRss) peakRss = ProcessInfo.currentRss;

      final merge = Stopwatch()..start();
      final merged = await mergePdfs([(path: file.path, password: null), (path: file.path, password: null)]);
      final tMerge = ms(merge);
      if (ProcessInfo.currentRss > peakRss) peakRss = ProcessInfo.currentRss;
      expect(merged.length, greaterThan(file.lengthSync()));

      // ignore: avoid_print
      print('perf-budget: open ${tOpen}ms · render p1@150dpi ${tRender}ms · merge 2×$largePdfPages p ${tMerge}ms · peak RSS ${peakRss ~/ (1 << 20)} MB');
      expect(tOpen, lessThan(3000));
      expect(tRender, lessThan(3000));
      expect(tMerge, lessThan(20000));
      expect(peakRss, lessThan(900 << 20), reason: 'a 2 GB phone must not be pushed into the low-memory killer');
      file.deleteSync();
    });
  });
}

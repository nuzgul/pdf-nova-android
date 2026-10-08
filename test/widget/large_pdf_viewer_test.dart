// 100+ page PDFs (round 6 item 14), headless on the host PDFium: the 150-page fixture (text, photos, scanned pages)
// opened in the real viewer screen. Open time, thumbnails built lazily (only what is on screen), the page
// navigator, search across the document, Reading Mode on a long document. Device timings: large_pdf_test.dart.
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pdf/pdf.dart' show PdfPageFormat;
import 'package:pdf/widgets.dart' as pw;
import 'package:pdf_nova/core/files/document_repository.dart';
import 'package:pdf_nova/core/pdf/pdf_ops.dart' show pageText;
import 'package:pdf_nova/core/pdf/pdf_tools.dart' show detectHeadings;
import 'package:pdf_nova/core/pdf/sf_ops.dart';
import 'package:pdf_nova/features/viewer/pdf_viewer_screen.dart';
import 'package:pdfrx/pdfrx.dart';

import '../../integration_test/large_pdf_fixture.dart';
import 'screen_harness.dart';

Future<void> waitFor(WidgetTester t, bool Function() done, {int tries = 200}) async {
  for (var i = 0; i < tries && !done(); i++) {
    await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
    await t.pump(const Duration(milliseconds: 50));
  }
}

void main() {
  late Uint8List bytes;
  late String fixturePath;
  setUpAll(() async {
    Pdfrx.pdfiumModulePath = File('build/native_assets/windows/pdfium.dll').absolute.path;
    await pdfrxInitialize();
    final sw = Stopwatch()..start();
    bytes = await buildLargePdf();
    fixturePath = '${Directory.systemTemp.createTempSync('pdfnova_large').path}/large.pdf';
    File(fixturePath).writeAsBytesSync(bytes);
    // ignore: avoid_print
    print('large: fixture $largePdfPages pages, ${(bytes.length / 1048576).toStringAsFixed(1)} MB, built in ${sw.elapsedMilliseconds} ms');
  });

  test('the fixture is what the tests claim: 150 pages, text pages, scanned pages without text, the needle on page 140', () async {
    final doc = await PdfDocument.openFile(fixturePath);
    try {
      expect(doc.pages.length, largePdfPages);
      expect(await pageText(doc.pages[0]), contains('MARKER1'));
      expect(await pageText(doc.pages[needlePage - 1]), contains(needle));
      expect((await pageText(doc.pages[8])).trim(), isEmpty, reason: 'page 9 is a scan (image only)');
      var hits = 0;
      for (final p in doc.pages) {
        if ((await pageText(p)).contains(needle)) hits++;
      }
      expect(hits, 1);
    } finally {
      await doc.dispose();
    }
  });

  testWidgets('150-page document in the viewer: opens, thumbnails are lazy, the navigator jumps, search finds page 140', (t) async {
    late String id;
    await pumpScreen(
      t,
      Builder(builder: (_) => PdfViewerScreen(docId: id)),
      size: const Size(412, 900),
      seed: (db, repo) async => id = (await repo.saveBytes(bytes, 'Large handbook.pdf', sourceType: SourceType.imported)).id,
    );
    final sw = Stopwatch()..start();
    await waitFor(t, () => find.text('1 / $largePdfPages').evaluate().isNotEmpty);
    // ignore: avoid_print
    print('large: viewer ready (page count known) after ${sw.elapsedMilliseconds} ms');
    expect(find.text('1 / $largePdfPages'), findsOneWidget);

    // Scrolling through pages: a page change updates the chip / progress / scrubber only, never the whole screen
    // or the PDF view (before: ~345 element rebuilds per page change, the PdfViewer and the dock included).
    final perType = <String, int>{};
    var scrollRebuilds = 0;
    debugOnRebuildDirtyWidget = (e, _) {
      scrollRebuilds++;
      perType[e.widget.runtimeType.toString()] = (perType[e.widget.runtimeType.toString()] ?? 0) + 1;
    };
    for (var i = 0; i < 24; i++) {
      await t.drag(find.byType(PdfViewer), const Offset(0, -300));
      await t.pump(const Duration(milliseconds: 16));
    }
    debugOnRebuildDirtyWidget = null;
    final reached = int.parse(RegExp(r'^(\d+) / ').firstMatch(find.textContaining(RegExp(r'^\d+ / \d+$')).evaluate().map((e) => (e.widget as Text).data!).first)!.group(1)!);
    // ignore: avoid_print
    print('large: scrolled to page $reached: $scrollRebuilds element rebuilds (PdfViewer ${perType['PdfViewer'] ?? 0}, dock ${perType['_ActionDock'] ?? 0})');
    expect(reached, greaterThan(5));
    expect(perType['PdfViewer'] ?? 0, 0, reason: 'page changes do not rebuild the PDF view');
    expect(perType['_ActionDock'] ?? 0, 0, reason: 'nor the action dock');
    await t.tap(find.textContaining(RegExp(r'^\d+ / \d+$')));
    await t.pump(const Duration(milliseconds: 400));
    await t.enterText(find.byType(TextField).last, '1');
    await t.testTextInput.receiveAction(TextInputAction.done);
    await waitFor(t, () => find.text('1 / $largePdfPages').evaluate().isNotEmpty, tries: 60);

    // Thumbnails: a lazy grid; only the cells on screen (plus a small cache) exist, whatever the page count.
    await t.tap(find.text('Pages'));
    await waitFor(t, () => find.byType(PdfPageView).evaluate().isNotEmpty, tries: 40);
    final built = find.byType(PdfPageView).evaluate().length;
    // ignore: avoid_print
    print('large: thumbnails sheet built $built of $largePdfPages page thumbnails');
    expect(built, inInclusiveRange(1, 40));
    final grid = t.state<ScrollableState>(find.descendant(of: find.byType(GridView), matching: find.byType(Scrollable))).position;
    for (var y = 0.0; y < grid.maxScrollExtent * .93; y += 500) {
      grid.jumpTo(y); // scrolling through the whole document
      await t.pump(const Duration(milliseconds: 16));
    }
    await t.pump(const Duration(milliseconds: 300));
    expect(find.byType(PdfPageView).evaluate().length, lessThanOrEqualTo(40), reason: 'scrolled-off thumbnails are released');
    final thumb140 = find.byWidgetPredicate((w) => w is PdfPageView && w.pageNumber == 140);
    await t.scrollUntilVisible(
      thumb140,
      150,
      scrollable: find.descendant(of: find.byType(GridView), matching: find.byType(Scrollable)),
    );
    await t.ensureVisible(thumb140);
    await t.pump(const Duration(milliseconds: 100));
    await t.tap(thumb140);
    await waitFor(t, () => find.text('140 / $largePdfPages').evaluate().isNotEmpty, tries: 60);
    expect(find.text('140 / $largePdfPages'), findsOneWidget, reason: 'a tapped thumbnail opens its page');

    // Page navigator: the "x / n" chip opens Go to page.
    await t.tap(find.text('140 / $largePdfPages'));
    await t.pump(const Duration(milliseconds: 400));
    await t.enterText(find.byType(TextField).last, '120');
    await t.testTextInput.receiveAction(TextInputAction.done); // the keyboard's Go
    await waitFor(t, () => find.text('120 / $largePdfPages').evaluate().isNotEmpty, tries: 60);
    expect(find.text('120 / $largePdfPages'), findsOneWidget);

    // Search the whole document: one match, on page 140.
    await t.tap(find.byTooltip('Search'));
    await t.pump(const Duration(milliseconds: 300));
    final searchStart = Stopwatch()..start();
    var rebuilt = 0;
    final hist = <String, int>{};
    debugOnRebuildDirtyWidget = (e, _) {
      rebuilt++;
      hist[e.widget.runtimeType.toString()] = (hist[e.widget.runtimeType.toString()] ?? 0) + 1;
    };
    await t.enterText(find.byType(TextField).last, needle);
    await t.testTextInput.receiveAction(TextInputAction.search);
    bool spinning() => find.descendant(of: find.byType(TextField), matching: find.byType(CircularProgressIndicator)).evaluate().isNotEmpty;
    await waitFor(t, () => find.text('1 / 1').evaluate().isNotEmpty && !spinning(), tries: 600);
    debugOnRebuildDirtyWidget = null;
    // ignore: avoid_print
    print('large: search of "$needle" across $largePdfPages pages: ${searchStart.elapsedMilliseconds} ms (test clock), $rebuilt element rebuilds while it ran');
    expect(find.text('1 / 1'), findsOneWidget);
    // One notification per searched page: only the search bar follows it, not the screen (dock, scrubber, app bar).
    expect(hist['PdfViewer'] ?? 0, lessThan(10), reason: 'the viewer widget is not rebuilt for every page searched');
    expect(hist['_ActionDock'] ?? 0, lessThan(10), reason: 'only page changes (going to the match) rebuild the screen');
    await closeScreen(t);
  });

  // Measurement: the whole-document headings scan holds pdfrx's single PDFium worker, so a page turned while it runs
  // waits for it (round 6 report: request to scan in batches, lib/core/pdf/pdf_tools.dart detectHeadings).
  test('Reading Mode headings scan on 150 pages: completes; how long a page turn waits meanwhile', () async {
    final doc = await PdfDocument.openFile(fixturePath);
    try {
      var sw = Stopwatch()..start();
      await pageText(doc.pages[0]);
      final alone = sw.elapsedMilliseconds;
      sw = Stopwatch()..start();
      final headings = detectHeadings(fixturePath);
      await Future<void>.delayed(const Duration(milliseconds: 200)); // the reader turns the page while it runs
      final turn = Stopwatch()..start();
      await pageText(doc.pages[1]);
      final duringScan = turn.elapsedMilliseconds;
      final hs = await headings;
      final scan = sw.elapsedMilliseconds;
      // ignore: avoid_print
      print('large: page text alone $alone ms; during the headings scan $duringScan ms; headings scan $scan ms (${hs.length} headings)');
      expect(hs.where((h) => h.title.startsWith('Chapter')).length, greaterThanOrEqualTo(8));
    } finally {
      await doc.dispose();
    }
  });

  // Device QA round 8 (open with): page 2 of a two-page portrait + landscape PDF ran past both screen edges, and the
  // view could not be zoomed out far enough to see it whole.
  for (final (name, formats) in [
    ('portrait then landscape', [PdfPageFormat.a4, PdfPageFormat.a4.landscape]),
    ('six pages, one landscape', [for (var i = 0; i < 6; i++) i == 3 ? PdfPageFormat.a4.landscape : PdfPageFormat.a4]),
  ]) {
    testWidgets('continuous view, $name: at the opening zoom every page fits the screen width, and fills it', (t) async {
      final doc = pw.Document();
      for (final f in formats) {
        doc.addPage(pw.Page(pageFormat: f, build: (_) => pw.Text('Page')));
      }
      final pdf = await doc.save();
      late String id;
      await pumpScreen(
        t,
        Builder(builder: (_) => PdfViewerScreen(docId: id)),
        size: const Size(412, 915),
        seed: (db, repo) async => id = (await repo.saveBytes(pdf, 'mixed.pdf', sourceType: SourceType.imported)).id,
      );
      await waitFor(t, () => find.text('1 / ${formats.length}').evaluate().isNotEmpty);
      await waitFor(t, () => false, tries: 10); // the header settles
      final c = t.widget<PdfViewer>(find.byType(PdfViewer)).controller!;
      final view = t.getRect(find.byType(PdfViewer));
      for (final (i, r) in c.layout.pageLayouts.indexed) {
        final s = MatrixUtils.transformRect(c.value, r);
        expect(s.left >= -.5 && s.right <= view.width + .5, isTrue, reason: 'page ${i + 1} at x ${s.left.toStringAsFixed(1)}..${s.right.toStringAsFixed(1)} on a ${view.width} dp view');
        expect(s.width, greaterThan(view.width * .9), reason: 'page ${i + 1} uses the width of the phone (${s.width.toStringAsFixed(1)} dp)');
      }
      expect(c.minScale, lessThanOrEqualTo(c.currentZoom + 1e-6), reason: 'the opening zoom is reachable again by zooming out');
      await t.pumpWidget(const SizedBox());
      await t.pump(const Duration(seconds: 2));
    });
  }

  test('exporting the whole 150-page document (page numbers): every page numbered, scans too, text kept; reopened by PDFium', () async {
    final fonts = Fonts(File('assets/fonts/Inter-Regular.ttf').readAsBytesSync(), File('assets/fonts/NotoNaskhArabic-Regular.ttf').readAsBytesSync());
    final sw = Stopwatch()..start();
    final out = await applyDesign(bytes, fonts, const DesignSpec(kind: DesignKind.pageNumbers, numberFormat: NumberFormatKind.custom, customPattern: 'NOVA {n}/{total}'));
    final exportMs = sw.elapsedMilliseconds;
    final path = '${Directory.systemTemp.createTempSync('pdfnova_large_out').path}/numbered.pdf';
    File(path).writeAsBytesSync(out, flush: true);
    final doc = await PdfDocument.openFile(path);
    try {
      expect(doc.pages.length, largePdfPages);
      var numbered = 0;
      for (final p in doc.pages) {
        if ((await pageText(p)).contains('NOVA ${p.pageNumber}/$largePdfPages')) numbered++;
      }
      expect(numbered, largePdfPages);
      expect((await pageText(doc.pages[143])).trim(), 'NOVA 144/$largePdfPages', reason: 'page 144 is a scan: its only text is the new number');
      expect(await pageText(doc.pages[needlePage - 1]), contains(needle), reason: 'the original text is kept');
      // ignore: avoid_print
      print('large: export page numbers on $largePdfPages pages: $exportMs ms, ${(out.length / 1048576).toStringAsFixed(1)} MB (input ${(bytes.length / 1048576).toStringAsFixed(1)} MB)');
    } finally {
      await doc.dispose();
    }
  });
}

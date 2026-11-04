// 100+ page PDFs on a device (round 6 item 14): the 150-page fixture (text, photos, scanned pages; see
// large_pdf_fixture.dart) through the real app, with timings, frame statistics and memory (RSS).
// Run in profile mode (AOT, real timings):
//   flutter drive --profile --flavor prod -d emulator-5554 --driver=test_driver/integration_test.dart --target=integration_test/large_pdf_test.dart
// Prints "LARGE <step> ..." lines; numbers also in build/integration_response_data.json (key "large").
// Screenshots: /sdcard/Android/data/<app id>/files/qa/large_*.png (adb pull).
import 'dart:io';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:path_provider/path_provider.dart';
import 'package:pdf_nova/app/app.dart';
import 'package:pdf_nova/app/router.dart';
import 'package:pdf_nova/core/database/database.dart';
import 'package:pdf_nova/core/files/document_repository.dart';
import 'package:pdf_nova/core/pdf/pdf_ops.dart' show pageText;
import 'package:pdf_nova/core/pdf/sf_ops.dart';
import 'package:pdf_nova/core/providers.dart';
import 'package:pdf_nova/core/settings/app_settings.dart';
import 'package:pdf_nova/features/pdf_editor/page_edit_canvas.dart';
import 'package:pdfrx/pdfrx.dart';

import 'large_pdf_fixture.dart';

double _pct(List<double> sorted, double p) => sorted.isEmpty ? 0 : sorted[math.min(sorted.length - 1, (p * sorted.length).floor())];

Map<String, Object> _frames(List<FrameTiming> t) {
  final build = [for (final f in t) f.buildDuration.inMicroseconds / 1000]..sort();
  final raster = [for (final f in t) f.rasterDuration.inMicroseconds / 1000]..sort();
  const budget = 1000 / 60;
  final jank = t.where((f) => f.buildDuration.inMicroseconds / 1000 > budget || f.rasterDuration.inMicroseconds / 1000 > budget).length;
  String r(double v) => v.toStringAsFixed(1);
  return {
    'frames': t.length,
    'build_p50': r(_pct(build, .5)),
    'build_p90': r(_pct(build, .9)),
    'raster_p50': r(_pct(raster, .5)),
    'raster_p90': r(_pct(raster, .9)),
    'jank_pct': t.isEmpty ? '0.0' : (100 * jank / t.length).toStringAsFixed(1),
  };
}

int _rssMb() => ProcessInfo.currentRss ~/ 1048576;

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  binding.framePolicy = LiveTestWidgetsFlutterBindingFramePolicy.fullyLive;

  testWidgets('150-page PDF: open, scroll, thumbnails, navigator, search, reading mode, Edit PDF, OCR scope, tool switching, export, memory', (t) async {
    final report = <String, Object>{};
    void note(String step, Map<String, Object> values) {
      report[step] = values;
      debugPrint('LARGE $step ${values.entries.map((e) => '${e.key}=${e.value}').join(' ')}');
    }

    final shotKey = GlobalKey();
    final qa = await t.runAsync(() async => Directory('${(await getExternalStorageDirectory())!.path}/qa').create(recursive: true));
    Future<void> shot(String name) async {
      await t.runAsync(() async {
        final boundary = shotKey.currentContext!.findRenderObject()! as RenderRepaintBoundary;
        final image = await boundary.toImage(pixelRatio: t.view.devicePixelRatio);
        final png = await image.toByteData(format: ui.ImageByteFormat.png);
        await File('${qa!.path}/large_$name.png').writeAsBytes(png!.buffer.asUint8List());
        image.dispose();
      });
    }

    // Typing + the keyboard's action without the test IME (profile builds ignore simulated IME messages): the field's
    // own controller and onSubmitted, i.e. the code path the keyboard's Go / Search key runs.
    void submit(String text) {
      final field = t.widget<TextField>(find.byType(TextField).last);
      field.controller!.text = text;
      field.onSubmitted!(text);
    }

    Future<void> wait(int ms) async {
      await Future<void>.delayed(Duration(milliseconds: ms));
      await t.pump();
    }

    /// Milliseconds until [done] (polled every frame), or -1 after [timeoutMs].
    Future<int> until(bool Function() done, {int timeoutMs = 60000}) async {
      final sw = Stopwatch()..start();
      while (!done()) {
        if (sw.elapsedMilliseconds > timeoutMs) return -1;
        await wait(16);
      }
      return sw.elapsedMilliseconds;
    }

    final timings = <FrameTiming>[];
    void collect(List<FrameTiming> f) => timings.addAll(f);
    SchedulerBinding.instance.addTimingsCallback(collect);
    Future<Map<String, Object>> frames(Future<void> Function() body) async {
      await wait(400);
      timings.clear();
      await body();
      await wait(1200); // last timing batch
      return _frames(List.of(timings));
    }

    await t.runAsync(pdfrxFlutterInitialize);
    final rss0 = _rssMb();

    // 1. The document: built on the device, saved into the library like an import (page count probed by PDFium).
    final db = PdfNovaDatabase(NativeDatabase.memory());
    final repo = DocumentRepository(db);
    var sw = Stopwatch()..start();
    final bytes = (await t.runAsync(buildLargePdf))!;
    final buildMs = sw.elapsedMilliseconds;
    sw = Stopwatch()..start();
    final doc = (await t.runAsync(() => repo.saveBytes(bytes, 'Large handbook.pdf', sourceType: SourceType.imported)))!;
    note('fixture', {'pages': doc.pageCount ?? 0, 'mb': (bytes.length / 1048576).toStringAsFixed(1), 'build_ms': buildMs, 'save_probe_ms': sw.elapsedMilliseconds});
    expect(doc.pageCount, largePdfPages);

    final container = ProviderContainer(
      overrides: [
        databaseProvider.overrideWithValue(db),
        initialSettingsProvider.overrideWithValue(const AppSettings(onboardingDone: true, localeCode: 'en', themeMode: ThemeMode.light)),
        isPremiumProvider.overrideWithValue(true), // no consent / ad SDK during the run
      ],
    );
    await t.pumpWidget(
      RepaintBoundary(
        key: shotKey,
        child: UncontrolledProviderScope(container: container, child: const PdfNovaApp()),
      ),
    );
    final router = container.read(routerProvider);
    router.go('/home');
    await wait(3000);

    // 2. Open in the viewer: time until the page count is known and the first page is painted.
    String chip(int page) => '$page / $largePdfPages';
    sw = Stopwatch()..start();
    router.push('/viewer?doc=${doc.id}');
    final openMs = await until(() => find.text(chip(1)).evaluate().isNotEmpty);
    await wait(1500);
    await shot('01_viewer_open');
    note('open', {'ready_ms': openMs, 'rss_mb': _rssMb(), 'rss_start_mb': rss0});
    expect(openMs, greaterThanOrEqualTo(0));

    // 3. Scroll through the document: 14 flings down, frame statistics, memory while scrolling and after.
    final viewer = find.byType(PdfViewer);
    var maxRss = 0;
    final scroll = await frames(() async {
      for (var i = 0; i < 14; i++) {
        await t.timedDrag(viewer, const Offset(0, -1400), const Duration(milliseconds: 250));
        await wait(350);
        maxRss = math.max(maxRss, _rssMb());
      }
    });
    final pageAfterScroll = find.textContaining(RegExp(r'^\d+ / 150$')).evaluate().map((e) => (e.widget as Text).data).firstOrNull;
    note('scroll', {...scroll, 'reached': pageAfterScroll ?? '?', 'rss_max_mb': maxRss});

    // 4. Page navigator: Go to page 150 (the chip), then back to 1.
    await t.tap(find.textContaining(RegExp(r'^\d+ / 150$')));
    await wait(500);
    sw = Stopwatch()..start();
    submit('$largePdfPages');
    final jumpMs = await until(() => find.text(chip(largePdfPages)).evaluate().isNotEmpty);
    await wait(1200);
    await shot('02_page_150');
    note('navigator', {'jump_to_150_ms': jumpMs, 'rss_mb': _rssMb()});
    expect(jumpMs, greaterThanOrEqualTo(0));

    // 5. Thumbnails sheet: built lazily; scroll through all 150; tap page 75.
    await t.tap(find.text('Pages'));
    await wait(800);
    final built = find.byType(PdfPageView).evaluate().length;
    final grid = t.state<ScrollableState>(find.descendant(of: find.byType(GridView), matching: find.byType(Scrollable))).position;
    var maxThumbs = built;
    final thumbs = await frames(() async {
      for (var y = 0.0; y <= grid.maxScrollExtent; y += 420) {
        grid.jumpTo(y);
        await wait(120);
        maxThumbs = math.max(maxThumbs, find.byType(PdfPageView).evaluate().length);
      }
      grid.jumpTo(grid.maxScrollExtent);
      await wait(800);
    });
    await shot('03_thumbnails_end');
    note('thumbnails', {...thumbs, 'built_first': built, 'built_max': maxThumbs, 'rss_mb': _rssMb()});
    expect(maxThumbs, lessThanOrEqualTo(40), reason: 'thumbnails are virtualised');
    final t75 = find.byWidgetPredicate((w) => w is PdfPageView && w.pageNumber == 75);
    await t.scrollUntilVisible(
      t75,
      -300,
      scrollable: find.descendant(of: find.byType(GridView), matching: find.byType(Scrollable)),
    );
    await t.tap(t75);
    final thumbJump = await until(() => find.text(chip(75)).evaluate().isNotEmpty);
    note('thumbnail_tap', {'to_75_ms': thumbJump});

    // 6. Search the whole document for the word that is only on page 140.
    await t.tap(find.byTooltip('Search'));
    await wait(400);
    sw = Stopwatch()..start();
    submit(needle);
    final firstHit = await until(() => find.text('1 / 1').evaluate().isNotEmpty);
    final searchDone = await until(() => find.descendant(of: find.byType(TextField), matching: find.byType(CircularProgressIndicator)).evaluate().isEmpty);
    await wait(800);
    await shot('04_search_hit');
    note('search', {'first_hit_ms': firstHit, 'all_pages_ms': sw.elapsedMilliseconds - 800, 'complete_after_hit_ms': searchDone, 'rss_mb': _rssMb()});
    expect(find.text('1 / 1'), findsOneWidget);
    router.pop();
    await wait(1500);

    // 7. Reading Mode on the long document: first page text, then a page turn while the headings scan runs.
    sw = Stopwatch()..start();
    router.push('/viewer?doc=${doc.id}&reading=1&page=11');
    final readMs = await until(() => find.textContaining('Page 11 of $largePdfPages').evaluate().isNotEmpty);
    final turn = Stopwatch()..start();
    var turnMs = -1;
    if (readMs >= 0) {
      await t.fling(find.textContaining('Page 11 of $largePdfPages'), const Offset(-400, 0), 1500); // next page
      turnMs = await until(() => find.textContaining('Page 12 of $largePdfPages').evaluate().isNotEmpty);
    }
    await wait(1500);
    await shot('05_reading_mode');
    note('reading_mode', {'page_text_ms': readMs, 'page_turn_ms': turnMs, 'turn_total_ms': turn.elapsedMilliseconds, 'rss_mb': _rssMb()});
    router.pop();
    await wait(1200);

    // 8. Tool switching on the 150-page document: Edit PDF, OCR (page scope), Annotate, back to the viewer.
    Future<int> open(String route, bool Function() ready, String name) async {
      router.push(route);
      final ms = await until(ready);
      await wait(1000);
      await shot(name);
      return ms;
    }

    final editMs = await open('/editor?doc=${doc.id}', () => find.byType(PageEditCanvas).evaluate().isNotEmpty, '06_edit_pdf');
    final rssEdit = _rssMb();
    router.pop();
    await wait(800);
    // The page-scope card sits below the output options in a lazy ListView: open the tool, then scroll to it.
    final ocrMs = await open('/ocr?doc=${doc.id}', () => find.byType(ListView).evaluate().isNotEmpty, '07_ocr_scope');
    final scope = find.textContaining('All pages (1–$largePdfPages)');
    await t.scrollUntilVisible(scope, 200, scrollable: find.descendant(of: find.byType(ListView).first, matching: find.byType(Scrollable)).first);
    expect(scope, findsOneWidget);
    final hasRange = find.text('Custom range').evaluate().isNotEmpty;
    router.pop();
    await wait(800);
    final annotateMs = await open('/annotate?doc=${doc.id}', () => find.byType(PageEditCanvas).evaluate().isNotEmpty, '08_annotate');
    router.pop();
    await wait(800);
    final backMs = await open('/viewer?doc=${doc.id}', () => find.textContaining(RegExp(r'^\d+ / 150$')).evaluate().isNotEmpty, '09_viewer_again');
    router.pop();
    await wait(800);
    note('tools', {'edit_pdf_ms': editMs, 'edit_rss_mb': rssEdit, 'ocr_scope_ms': ocrMs, 'ocr_custom_range': hasRange, 'annotate_ms': annotateMs, 'viewer_again_ms': backMs, 'rss_mb': _rssMb()});
    expect(editMs, greaterThanOrEqualTo(0));
    expect(ocrMs, greaterThanOrEqualTo(0));

    // 9. Export the whole document (page numbers "NOVA n/150" on every page, what the Page Numbers tool runs), save,
    //    reopen the output with PDFium: every page numbered, scanned pages too, the original text kept.
    sw = Stopwatch()..start();
    final out = await t.runAsync(() async {
      final fonts = await Fonts.load();
      final numbered = await applyDesign(
        await File(doc.path).readAsBytes(),
        fonts,
        const DesignSpec(kind: DesignKind.pageNumbers, numberFormat: NumberFormatKind.custom, customPattern: 'NOVA {n}/{total}'),
      );
      return repo.saveBytes(numbered, 'Large handbook (numbered).pdf', sourceType: SourceType.edited);
    });
    final exportMs = sw.elapsedMilliseconds;
    final check = await t.runAsync(() async {
      final pdf = await PdfDocument.openFile(out!.path);
      try {
        var numbered = 0;
        for (final p in pdf.pages) {
          if ((await pageText(p)).contains('NOVA ${p.pageNumber}/$largePdfPages')) numbered++;
        }
        return (pages: pdf.pages.length, numbered: numbered, scan: await pageText(pdf.pages[143]), first: await pageText(pdf.pages.first));
      } finally {
        await pdf.dispose();
      }
    });
    note('export', {'page_numbers_ms': exportMs, 'mb': ((await File(out!.path).length()) / 1048576).toStringAsFixed(1), 'pages': check!.pages, 'numbered': check.numbered, 'rss_mb': _rssMb()});
    expect(check.pages, largePdfPages);
    expect(check.numbered, largePdfPages);
    expect(check.scan.trim(), 'NOVA 144/$largePdfPages', reason: 'page 144 is a scan: its only text is the new number');
    expect(check.first, contains('MARKER1'));

    // 10. Memory after everything is closed, and the temporary folder.
    router.go('/home');
    await wait(3000);
    final temp = await t.runAsync(() async => (await repo.tempFiles()).sizeBytes());
    note('end', {'rss_mb': _rssMb(), 'temp_kb': (temp ?? 0) ~/ 1024});

    SchedulerBinding.instance.removeTimingsCallback(collect);
    binding.reportData = {'large': report};
    await t.runAsync(() async {
      for (final d in [doc, out]) {
        await repo.delete(d);
      }
    });
    await t.pumpWidget(const SizedBox());
    await wait(500);
  });
}

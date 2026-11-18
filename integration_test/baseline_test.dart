// Round 23 baseline / performance budgets on a real phone (docs/round23/BASELINE.md).
//   flutter drive --profile --flavor qa -d <device> --driver=test_driver/integration_test.dart \
//     --target=integration_test/baseline_test.dart --dart-define-from-file=config/firebase_qa.json
// (1) a 500-page PDF scrolled in the viewer: frames, dropped frames (build or raster over the display's frame budget);
// (2) the 150-page fixture: open in the viewer, save one exact text edit, save a whole-document rewrite, OCR
// ("make searchable": scanned pages only) and OCR of every page; (3) peak RSS (kernel high-water mark, reset after the
// fixtures are built so their generation does not count). Prints "BASELINE <step> k=v ..." lines; numbers also in
// build/integration_response_data.json (key "baseline"). With --dart-define=PDFNOVA_BUDGETS=true the budgets of
// tool/release_gate.sh are enforced (fails the run).
import 'dart:async';
import 'dart:io';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:drift/native.dart';
import 'package:flutter/foundation.dart';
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
import 'package:pdf_nova/core/ocr/ocr_service.dart';
import 'package:pdf_nova/core/ocr/searchable_pdf.dart';
import 'package:pdf_nova/core/pdf/pdf_fonts.dart' show PdfFontPack;
import 'package:pdf_nova/core/pdf/sf_ops.dart';
import 'package:pdf_nova/core/providers.dart';
import 'package:pdf_nova/core/settings/app_settings.dart';
import 'package:pdf_nova/features/pdf_editor/edit_items.dart';
import 'package:pdfrx/pdfrx.dart';

import 'large_pdf_fixture.dart';

const _enforce = bool.fromEnvironment('PDFNOVA_BUDGETS');
// Profiling: PDFNOVA_TRACE=true prints the time the 500-page scroll spent per widget build and render-object paint
// ("TRACE <ms> x<count> <name>" lines); PDFNOVA_SCROLL_ONLY=true stops after the scroll.
const _trace = bool.fromEnvironment('PDFNOVA_TRACE');
const _scrollOnly = bool.fromEnvironment('PDFNOVA_SCROLL_ONLY');
// testWidgets switches accessibility semantics on by default; a phone without a screen reader runs without it (pdfrx then
// skips its per-text-line semantics widgets). PDFNOVA_SEMANTICS=true measures the TalkBack case.
const _semantics = bool.fromEnvironment('PDFNOVA_SEMANTICS');
// PDFNOVA_MEMINFO=true keeps the scrolled viewer open 12 s after printing MEMINFO_NOW (for `adb shell dumpsys meminfo`).
const _holdForMeminfo = bool.fromEnvironment('PDFNOVA_MEMINFO');
// PDFNOVA_NO_FULL_OCR=true skips reading every page of the 150-page file (25–30 min on the Redmi); the gate skips it too.
const _fullOcr = !bool.fromEnvironment('PDFNOVA_NO_FULL_OCR') && !_enforce;
const _scrollPages = 500;

/// Kernel peak RSS (VmHWM) in MB, or -1.
int _hwmMb() {
  final m = RegExp(r'VmHWM:\s+(\d+) kB').firstMatch(File('/proc/self/status').readAsStringSync());
  return m == null ? -1 : int.parse(m.group(1)!) ~/ 1024;
}

/// Proportional set size (MB; shared pages split between their users — Android's per-app memory figure, what
/// `dumpsys meminfo` calls TOTAL PSS), or -1.
int _pssMb() {
  try {
    final m = RegExp(r'^Pss:\s+(\d+) kB', multiLine: true).firstMatch(File('/proc/self/smaps_rollup').readAsStringSync());
    return m == null ? -1 : int.parse(m.group(1)!) ~/ 1024;
  } catch (_) {
    return -1;
  }
}

/// Resets VmHWM to the current RSS (Linux ≥ 4.0); false when the platform refuses.
bool _resetHwm() {
  try {
    File('/proc/self/clear_refs').writeAsStringSync('5');
    return true;
  } catch (_) {
    return false;
  }
}

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  binding.framePolicy = LiveTestWidgetsFlutterBindingFramePolicy.fullyLive;

  testWidgets('baseline: 500-page scroll, 150-page open / save / OCR, peak memory', (t) async {
    final report = <String, Object>{};
    void note(String step, Map<String, Object> values) {
      report[step] = values;
      debugPrint('BASELINE $step ${values.entries.map((e) => '${e.key}=${e.value}').join(' ')}');
    }

    Future<void> wait(int ms) async {
      await Future<void>.delayed(Duration(milliseconds: ms));
      await t.pump();
    }

    var peakSampled = 0, peakPss = 0;
    void sample() => peakSampled = math.max(peakSampled, ProcessInfo.currentRss ~/ 1048576);
    // PSS once a second (reading smaps_rollup walks the page tables: too slow for every frame).
    final pssTimer = Timer.periodic(const Duration(seconds: 1), (_) => peakPss = math.max(peakPss, _pssMb()));
    // Peak PSS per measured step (the sampled peak is reset at each step's end).
    final stepPss = <String, int>{};
    var overallPss = 0;
    void endStep(String name) {
      peakPss = math.max(peakPss, _pssMb());
      stepPss[name] = peakPss;
      overallPss = math.max(overallPss, peakPss);
      peakPss = _pssMb();
    }

    Future<int> until(bool Function() done, {int timeoutMs = 60000}) async {
      final sw = Stopwatch()..start();
      while (!done()) {
        if (sw.elapsedMilliseconds > timeoutMs) return -1;
        await wait(16);
        sample();
      }
      return sw.elapsedMilliseconds;
    }

    await t.runAsync(() async {
      await pdfrxFlutterInitialize();
      await PdfFontPack.ready();
    });

    // Fixtures, cached across runs in the app's support folder (building 500 pages takes a while).
    final fixtures = (await t.runAsync(() async {
      final dir = await getApplicationSupportDirectory();
      Future<File> fixture(String name, int pages) async {
        final f = File('${dir.path}/baseline_$name.pdf');
        if (!f.existsSync() || f.lengthSync() == 0) await f.writeAsBytes(await buildLargePdf(pages: pages));
        return f;
      }

      return (big: await fixture('500', _scrollPages), mid: await fixture('150', largePdfPages));
    }))!;

    final db = PdfNovaDatabase(NativeDatabase.memory());
    final repo = DocumentRepository(db);
    final docs = (await t.runAsync(() async {
      // Streamed into the library (as an import does), so the fixtures' size is not counted in the app's memory.
      final big = await repo.importFile(fixtures.big, displayName: 'Baseline 500.pdf', dedupe: false);
      final mid = await repo.importFile(fixtures.mid, displayName: 'Baseline 150.pdf', dedupe: false);
      return (big: big, mid: mid);
    }))!;
    expect(docs.big.pageCount, _scrollPages);
    expect(docs.mid.pageCount, largePdfPages);

    final container = ProviderContainer(
      overrides: [
        databaseProvider.overrideWithValue(db),
        initialSettingsProvider.overrideWithValue(const AppSettings(onboardingDone: true, localeCode: 'en', themeMode: ThemeMode.light)),
        isPremiumProvider.overrideWithValue(true), // no consent / ad SDK during the run
      ],
    );
    await t.pumpWidget(UncontrolledProviderScope(container: container, child: const PdfNovaApp()));
    final router = container.read(routerProvider);
    router.go('/home');
    await wait(3000);

    final hwmReset = _resetHwm();
    final rssStart = ProcessInfo.currentRss ~/ 1048576;
    final pssStart = _pssMb();

    final refresh = ui.PlatformDispatcher.instance.displays.first.refreshRate;
    final budgetMs = 1000 / (refresh > 0 ? refresh : 60);
    final timings = <FrameTiming>[];
    void collect(List<FrameTiming> f) => timings.addAll(f);
    SchedulerBinding.instance.addTimingsCallback(collect);

    // 1. 500 pages: open, then fling down until the last page (or 160 flings).
    String chip(int page, int of) => '$page / $of';
    final pageChip = RegExp(r'^(\d+) / ' '$_scrollPages' r'$');
    router.push('/viewer?doc=${docs.big.id}');
    final open500 = await until(() => find.text(chip(1, _scrollPages)).evaluate().isNotEmpty);
    await wait(1500);
    timings.clear();
    var reached = 1, flings = 0;
    final viewer = find.byType(PdfViewer);
    Future<void> scroll() async {
      while (reached < _scrollPages && flings < 160) {
        await t.timedDrag(viewer, const Offset(0, -1800), const Duration(milliseconds: 200));
        flings++;
        for (var i = 0; i < 20; i++) {
          await wait(16);
          sample();
        }
        final c = find.textContaining(pageChip).evaluate().map((e) => (e.widget as Text).data!).firstOrNull;
        if (c != null) reached = int.parse(pageChip.firstMatch(c)!.group(1)!);
      }
    }

    if (_trace) {
      // In-process timeline aggregation (no VM service needed): time spent per widget build / render-object paint.
      debugProfileBuildsEnabled = true;
      debugProfilePaintsEnabled = true;
      FlutterTimeline.debugCollectionEnabled = true;
      FlutterTimeline.debugReset();
      await scroll();
      final blocks = FlutterTimeline.debugCollect().aggregatedBlocks.toList()..sort((a, b) => b.duration.compareTo(a.duration));
      FlutterTimeline.debugCollectionEnabled = false;
      debugProfileBuildsEnabled = false;
      debugProfilePaintsEnabled = false;
      for (final b in blocks.take(40)) {
        debugPrint('TRACE ${b.duration.toStringAsFixed(1)} ms x${b.count} ${b.name}');
      }
    } else {
      await scroll();
    }
    await wait(1500); // last timing batch
    final frames = List.of(timings);
    double ms(Duration d) => d.inMicroseconds / 1000;
    final dropped = frames.where((f) => ms(f.buildDuration) > budgetMs || ms(f.rasterDuration) > budgetMs).length;
    final dropped60 = frames.where((f) => ms(f.buildDuration) > 1000 / 60 || ms(f.rasterDuration) > 1000 / 60).length;
    final raster = [for (final f in frames) ms(f.rasterDuration)]..sort();
    final build = [for (final f in frames) ms(f.buildDuration)]..sort();
    String pct(List<double> s, double p) => s.isEmpty ? '0' : s[math.min(s.length - 1, (p * s.length).floor())].toStringAsFixed(1);
    note('scroll500', {
      'open_ms': open500,
      'refresh_hz': refresh.toStringAsFixed(0),
      'flings': flings,
      'reached': reached,
      'frames': frames.length,
      'dropped': dropped,
      'dropped_60hz': dropped60,
      'build_p90': pct(build, .9),
      'build_max': pct(build, 1),
      'raster_p90': pct(raster, .9),
      'raster_max': pct(raster, 1),
      'rss_mb': ProcessInfo.currentRss ~/ 1048576,
      // An accessibility client (TalkBack, uiautomator) switches semantics on: pdfrx then builds a widget per text line.
      'semantics': SemanticsBinding.instance.semanticsEnabled,
    });
    endStep('scroll500');
    if (_holdForMeminfo) {
      debugPrint('MEMINFO_NOW'); // the host reads `dumpsys meminfo` while the scrolled viewer is still open
      await wait(12000);
    }
    router.pop();
    await wait(1500);
    if (_scrollOnly) {
      SchedulerBinding.instance.removeTimingsCallback(collect);
      pssTimer.cancel();
      note('memory_scroll', {'peak_pss_mb': stepPss['scroll500']!, 'peak_rss_mb': peakSampled});
      binding.reportData = {...?binding.reportData, 'baseline': report};
      await t.pumpWidget(const SizedBox());
      await wait(3000); // the viewer's timers (scrubber, last-page save) run out
      return;
    }

    // 2. 150 pages: open in the viewer.
    router.push('/viewer?doc=${docs.mid.id}');
    final open150 = await until(() => find.text(chip(1, largePdfPages)).evaluate().isNotEmpty);
    await wait(1500);
    endStep('open150');
    router.pop();
    await wait(1000);

    // 3. Save: one exact text edit (page 75), then a rewrite of every page (page numbers) saved into the library.
    final path = docs.mid.path;
    final saves = (await t.runAsync(() async {
      final u = editableTextUnits(await readTextObjects(path, 74), pageWidth: 595).firstWhere((x) => x.text.contains('Page 75 of'));
      final e = TextObjectEdit(page: 74, index: u.index, members: u.members, original: u.viewRect, originalText: u.text, style: u.style, text: u.text.replaceFirst('Page 75 of', 'Page 79 of'));
      var sw = Stopwatch()..start();
      final r = await applyEditsReport(path, [e]);
      final edited = await repo.saveBytes(r.pdf, 'Baseline 150 (edited).pdf', sourceType: SourceType.edited);
      final editMs = sw.elapsedMilliseconds;
      sample();
      endStep('save_edit');
      sw = Stopwatch()..start();
      final fonts = await Fonts.load();
      final numbered = await applyDesign(await File(path).readAsBytes(), fonts, const DesignSpec(kind: DesignKind.pageNumbers));
      final out = await repo.saveBytes(numbered, 'Baseline 150 (numbered).pdf', sourceType: SourceType.edited);
      final rewriteMs = sw.elapsedMilliseconds;
      sample();
      endStep('save_rewrite');
      await repo.delete(edited);
      await repo.delete(out);
      return (editMs: editMs, exact: r.report.exact.isNotEmpty, rewriteMs: rewriteMs);
    }))!;

    // 4. OCR: "make searchable" (scanned pages only, layer written) and every page read.
    final ocr = (await t.runAsync(() async {
      final service = OcrService();
      final work = await repo.workDir();
      var sw = Stopwatch()..start();
      final r = await ocrPdf(path, service: service, language: OcrLanguage.en, workDir: work, onProgress: (_, _) => sample());
      final layer = await searchableLayer(path, r.pages.where((p) => !p.ocr.isEmpty).toList());
      final searchableMs = sw.elapsedMilliseconds;
      sample();
      endStep('ocr_searchable');
      // Every page read (25 min on the Redmi in the first baseline): measured for the baseline, not in the gate.
      sw = Stopwatch()..start();
      final all = !_fullOcr ? null : await ocrPdf(path, service: OcrService(), language: OcrLanguage.en, workDir: work, skipPagesWithText: false, onProgress: (_, _) => sample());
      final allMs = sw.elapsedMilliseconds;
      sample();
      if (_fullOcr) endStep('ocr_all');
      return (searchableMs: searchableMs, scanned: r.pages.length, layerPages: layer.pages.length, allMs: allMs, allPages: all?.pages.length ?? 0);
    }))!;
    final hwm = _hwmMb();
    note('file150', {
      'open_ms': open150,
      'save_exact_edit_ms': saves.editMs,
      'exact': saves.exact,
      'save_rewrite_all_pages_ms': saves.rewriteMs,
      'ocr_searchable_ms': ocr.searchableMs,
      'ocr_scanned_pages': ocr.scanned,
      'ocr_all_pages_ms': ocr.allMs,
      'ocr_all_pages': ocr.allPages,
    });
    pssTimer.cancel();
    endStep('end');
    note('memory_steps', stepPss);
    note('memory', {'rss_start_mb': rssStart, 'pss_start_mb': pssStart, 'peak_pss_mb': overallPss, 'peak_sampled_mb': peakSampled, 'vm_hwm_mb': hwm, 'hwm_reset': hwmReset, 'rss_end_mb': ProcessInfo.currentRss ~/ 1048576, 'pss_end_mb': _pssMb()});

    SchedulerBinding.instance.removeTimingsCallback(collect);
    binding.reportData = {...?binding.reportData, 'baseline': report};
    await t.runAsync(() async {
      await repo.delete(docs.big);
      await repo.delete(docs.mid);
    });
    await t.pumpWidget(const SizedBox());
    await wait(500);

    if (_enforce) {
      // Budgets (round 23 targets): 0 dropped frames over 500 pages, peak memory < 250 MB.
      expect(reached, _scrollPages, reason: 'the scroll must reach the last page');
      expect(dropped, 0, reason: 'dropped frames scrolling $_scrollPages pages');
      expect(overallPss, lessThan(250), reason: 'peak PSS (MB): $stepPss');
    }
  }, semanticsEnabled: _semantics);
}

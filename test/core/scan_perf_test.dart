// Scanner performance harness (round 6, items 20-21), host JIT: the work of one live analysed frame (on the UI
// isolate vs in the analysis isolate) and the capture/export path (prepare at ≤2000 px, process at full size).
// Prints a table; asserts only the budgets that keep the UI responsive. Host numbers are relative (a phone's AOT build
// is faster per op, the emulator's debug build slower).
// Wall-clock budgets: tagged `perf`, run alone by tool/release_gate.sh (a stopwatch inside the parallel suite is noise).
@Tags(['perf'])
library;

import 'dart:isolate';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:pdf_nova/core/scanner/edge_detect.dart';
import 'package:pdf_nova/core/pdf/pdf_tools.dart' show isBlankImage;
import 'package:pdf_nova/core/scanner/scan_processing.dart';
import 'package:pdf_nova/core/scanner/scan_quality.dart';
import 'package:pdf_nova/features/scan_review/scan_export_screen.dart' show buildScanPdf;
import 'package:pdf_nova/features/scanner/scanner_screen.dart' show LiveAnalyzer;

import 'scanner_scenes.dart';

/// A camera Y plane (1280×960, sensor orientation: the upright scene turned a quarter) from a scene photo.
Uint8List yPlane(Scene s) {
  final im = img.copyRotate(img.decodeJpg(s.jpeg)!, angle: -90);
  final r = img.copyResize(im, width: 1280, height: 960);
  final y = Uint8List(1280 * 960);
  for (final p in r) {
    y[p.y * 1280 + p.x] = p.luminance.toInt();
  }
  return y;
}

int median(List<int> v) => (v..sort())[v.length ~/ 2];

void main() {
  test('live frame: UI-isolate work and round trip, capture and export path', () async {
    final scene = cachedScene(benchmarkScenes.firstWhere((s) => s.name == 'whiteOnWhite'));
    final plane = yPlane(scene);
    const runs = 12;

    // Before (r5): downsample on the UI isolate, then Isolate.run per frame with the small frame.
    final uiBefore = <int>[], tripBefore = <int>[];
    for (var i = 0; i < runs; i++) {
      final sw = Stopwatch()..start();
      final s = downsampleLuma(plane, 1280, 960, 1280);
      uiBefore.add(sw.elapsedMicroseconds);
      await Isolate.run(() => detectCandidates(s.gray, s.width, s.height, options: DetectOptions.document, keep: 3, turned: true));
      tripBefore.add(sw.elapsedMicroseconds);
    }

    // After: the UI isolate only copies the plane out of the camera buffer; one long-lived analysis isolate
    // downsamples and detects.
    final analyzer = await LiveAnalyzer.start();
    final uiAfter = <int>[], tripAfter = <int>[];
    try {
      for (var i = 0; i < runs; i++) {
        final sw = Stopwatch()..start();
        final job = analyzer.analyze(plane, 1280, 960, 1280, DetectOptions.document, const [], NRect.full, true);
        uiAfter.add(sw.elapsedMicroseconds);
        final r = await job;
        tripAfter.add(sw.elapsedMicroseconds);
        expect(r.ranked, isNotEmpty);
      }
    } finally {
      analyzer.close();
    }

    // Capture (prepare: decode, upright, ≤2000 px working copy, detection + refinement) and export (full size).
    final prepare = <int>[], process = <int>[];
    for (var i = 0; i < 3; i++) {
      final sw = Stopwatch()..start();
      final pr = await preparePhoto(scene.jpeg);
      prepare.add(sw.elapsedMilliseconds);
      sw.reset();
      await processScan(scene.jpeg, ScanEdit(quad: pr.detection!.quad, bend: pr.detection!.bend));
      process.add(sw.elapsedMilliseconds);
    }
    final table = [
      'live frame, UI isolate µs (median of $runs): before ${median(uiBefore)} (downsample) → after ${median(uiAfter)} (copy + send)',
      'live frame, round trip µs: before ${median(tripBefore)} (spawn + detect) → after ${median(tripAfter)} (worker isolate)',
      'capture: preparePhoto ms ${median(prepare)}; export: processScan full size ms ${median(process)}',
    ];
    // ignore: avoid_print
    print('SCAN PERF\n${table.join('\n')}');
    expect(median(uiAfter), lessThan(median(uiBefore)), reason: 'less work on the UI isolate per frame');
  }, timeout: const Timeout(Duration(minutes: 5)));

  // Round 8 #33: where the time goes from the shutter to the PDF, stage by stage, on a 12 MP camera photo (the
  // whiteOnWhite scene at 3000 × 4000). Capture = preparePhoto (its isolate's own stage timings); review = the
  // 1200-px preview + the 800-px quality check from the working copy; export = processScan's body at 2339 px
  // (200 DPI) with per-stage laps, the blank-page check of batch / duplex scans and the PDF assembly.
  test('capture → PDF stage profile, 12 MP photo', () async {
    final scene = cachedScene(benchmarkScenes.firstWhere((s) => s.name == 'whiteOnWhite'));
    final big = img.copyResize(img.decodeJpg(scene.jpeg)!, width: 3000, height: 4000, interpolation: img.Interpolation.linear);
    final jpeg = img.encodeJpg(big, quality: 92);
    final stages = <String, List<int>>{};
    void add(Map<String, int> t, String prefix) => t.forEach((k, v) => stages.putIfAbsent('$prefix $k', () => []).add(v));
    for (var run = 0; run < 4; run++) {
      final sw = Stopwatch()..start();
      final pr = await preparePhoto(jpeg);
      final capture = {...pr.ms, 'total (isolate)': sw.elapsedMilliseconds};
      final edit = ScanEdit(quad: pr.detection!.quad, bend: pr.detection!.bend, filter: ScanFilter.document);
      sw.reset();
      await processScan(pr.workJpeg, edit, maxLongEdge: 1200, quality: 80);
      final review = {'preview 1200 px': sw.elapsedMilliseconds};
      sw.reset();
      await assessScanPhoto(pr.workJpeg, edit);
      review['quality check'] = sw.elapsedMilliseconds;
      final export = <String, int>{};
      sw.reset();
      final page = finishPage(warpPage(jpeg, edit, 2339, timings: export), edit, timings: export);
      sw.reset();
      expect(isBlankImage(page), isFalse); // batch / duplex exports: on the page in memory (was a JPEG decode)
      export['blank check'] = sw.elapsedMilliseconds;
      sw.reset();
      final out = img.encodeJpg(page, quality: 85);
      export['encode'] = sw.elapsedMilliseconds;
      sw.reset();
      final pdf = await buildScanPdf([(jpeg: out, width: page.width, height: page.height)], 200, idCompose: false);
      export['pdf'] = sw.elapsedMilliseconds;
      expect(pdf.length, greaterThan(out.length));
      if (run == 0) continue; // warm-up (JIT)
      add(capture, 'capture');
      add(review, 'review');
      add(export, 'export');
    }
    final lines = [for (final e in stages.entries) '${e.key.padRight(28)} ${median(e.value).toString().padLeft(6)} ms'];
    final export = stages.entries.where((e) => e.key.startsWith('export')).map((e) => median(e.value)).reduce((a, b) => a + b);
    // ignore: avoid_print
    print('SCAN PROFILE (median of 3, host JIT)\n${lines.join('\n')}\nexport sum ${export.toString().padLeft(21)} ms');
  }, timeout: const Timeout(Duration(minutes: 10)));
}

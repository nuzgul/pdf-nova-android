// ignore_for_file: avoid_print
// Tuning aid (opt-in: PDFNOVA_REAL_DIAG=1): per real photo in test_assets/scanner_real/, still + live, the winner vs
// the nearest generated candidate and the best scored one within 3 % of the truth, with every score term and the
// per-side values (s support, c contrast, k inkOut, x crossing, o overrun, b border, ring lumas). Round 11.
import 'dart:io';
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:pdf_nova/core/scanner/edge_detect.dart';
import 'package:pdf_nova/core/scanner/scan_processing.dart';

import 'scanner_metrics.dart';
import 'scanner_planar_test.dart' show realPlanarScenes, liveFrame;
import 'package:pdf_nova/core/scanner/scan_profile.dart';

import 'scanner_scenes.dart';

const _keys = ['sides', 'interior', 'corner', 'geometry', 'fill', 'text', 'layout'];
String _t(Detection d) => '${[for (final k in _keys) '${k.substring(0, 3)} ${d.terms![k]!.toStringAsFixed(2)}'].join(' ')}'
    ' | ev ${d.sides!.map((e) => e.toStringAsFixed(2)).join(',')}'
    '\n        ${[for (var i = 0; i < 4; i++) 'S$i s${d.terms!['s$i']!.toStringAsFixed(2)} c${d.terms!['c$i']!.toStringAsFixed(2)} k${d.terms!['k$i']!.toStringAsFixed(2)} x${d.terms!['x$i']!.toStringAsFixed(2)} o${d.terms!['o$i']!.toStringAsFixed(2)} b${d.terms!['b$i']!.toInt()} li${d.terms!['li$i']!.toStringAsFixed(0)} lo${d.terms!['lo$i']!.toStringAsFixed(0)} ri${d.terms!['ri$i']!.toStringAsFixed(0)} ro${d.terms!['ro$i']!.toStringAsFixed(0)} ti${d.terms!['ti$i']!.toStringAsFixed(0)} to${d.terms!['to$i']!.toStringAsFixed(0)} ref${d.terms!['ref']!.toStringAsFixed(0)}'].join(' | ')}';

void _report(String label, DetectResult r, List<(Quad, String, Detection?)> all, Quad truth, int w, int h) {
  double err(Quad q) => cornerErrorPct(Quad.ordered(q.points), truth, w, h);
  final scored = all.where((e) => e.$3 != null).map((e) => e.$3!).toList()..sort((a, b) => b.confidence.compareTo(a.confidence));
  final win = scored.isEmpty ? null : scored.first;
  print('  $label: ${all.length} generated, ${scored.length} scored');
  if (win != null) print('    WIN  ${win.source.padRight(14)} conf ${win.confidence.toStringAsFixed(3)} err ${err(win.quad).toStringAsFixed(1)}%  ${_t(win)}');
  final gen = [...all]..sort((a, b) => err(a.$1).compareTo(err(b.$1)));
  final g = gen.first;
  print('    NEAREST generated ${g.$2} err ${err(g.$1).toStringAsFixed(1)}% ${g.$3 == null ? '(not scored)' : 'conf ${g.$3!.confidence.toStringAsFixed(3)}'}');
  double cd(Quad q) {
    final x = q.points.fold(0.0, (s, p) => s + p.x) / 4 - .5, y = q.points.fold(0.0, (s, p) => s + p.y) / 4 - .5;
    return math.sqrt(x * x + y * y);
  }
  final line = StringBuffer('    CENTRE win d ${win == null ? '-' : cd(win.quad).toStringAsFixed(2)} truth d ${cd(truth).toStringAsFixed(2)} | re-ranked err:');
  for (final l in [.1, .2, .3, .5]) {
    final best = [...scored]..sort((a, b) => (b.confidence - l * cd(b.quad)).compareTo(a.confidence - l * cd(a.quad)));
    if (best.isNotEmpty) line.write(' λ$l ${err(best.first.quad).toStringAsFixed(1)}%');
  }
  print(line);
  final near = scored.where((d) => err(d.quad) < 3).toList();
  if (near.isNotEmpty) {
    final n = near.first;
    print('    TRUTH-ish rank ${scored.indexOf(n) + 1} ${n.source.padRight(14)} conf ${n.confidence.toStringAsFixed(3)} err ${err(n.quad).toStringAsFixed(1)}%  ${_t(n)}');
  } else {
    print('    no scored candidate within 3 %');
  }
}

void main() {
  test('diag', () async {
    // PDFNOVA_REAL_DIAG_ONLY=<substring> limits the run to matching photos (also light_desk_preview, the repo's one).
    final only = Platform.environment['PDFNOVA_REAL_DIAG_ONLY'] ?? '';
    final notebook = loadRealScene('$scannerFixtures/owner_notebook_preview.png', '$scannerFixtures/owner_notebook_preview.json');
    for (final s in [...realPlanarScenes(), ...loadRealScenes(), ?notebook].where((s) => s.name.contains(only))) {
      print('== ${s.name}');
      final up0 = decodeUpright(s.jpeg);
      final up = math.max(up0.width, up0.height) <= 2000 ? up0 : up0.width >= up0.height ? shrinkAverage(up0, width: 2000) : shrinkAverage(up0, height: 2000);
      final small = up.width >= up.height ? shrinkAverage(up, width: 560) : shrinkAverage(up, height: 560);
      final rgb = small.getBytes(order: img.ChannelOrder.rgb);
      final gray = Uint8List(small.width * small.height);
      for (var p = 0; p < gray.length; p++) {
        gray[p] = (rgb[p * 3] * 299 + rgb[p * 3 + 1] * 587 + rgb[p * 3 + 2] * 114) ~/ 1000;
      }
      final all = <(Quad, String, Detection?)>[];
      final r = detectCandidates(gray, small.width, small.height,
          chroma: chromaFromRgb(rgb, small.width, small.height), chroma2: chroma2FromRgb(rgb, small.width, small.height), trace: (q, src, d) => all.add((q, src, d)));
      _report('still', r, all, Quad.ordered(s.truth.points), small.width, small.height);
      if (only.isNotEmpty && r.best != null) {
        // The refinement's own log on the work-size copy (as _prepare runs it).
        final wrgb = up.getBytes(order: img.ChannelOrder.rgb), wg = Uint8List(up.width * up.height);
        for (var p = 0; p < wg.length; p++) {
          wg[p] = (wrgb[p * 3] * 299 + wrgb[p * 3 + 1] * 587 + wrgb[p * 3 + 2] * 114) ~/ 1000;
        }
        print('    detected ${Quad.ordered(r.best!.quad.points)}');
        refineOutline(wg, up.width, up.height, Quad.ordered(r.best!.quad.points),
            chroma: chromaFromRgb(wrgb, up.width, up.height), chroma2: chroma2FromRgb(wrgb, up.width, up.height), log: (m) => print('    refine: $m'));
      }
      final refined = await detectOnStill(s.jpeg);
      if (refined != null) {
        final t = Quad.ordered(s.truth.points), q = Quad.ordered(refined.quad.points);
        print('    REFINED (the capture path) ${[for (var i = 0; i < 4; i++) 'c$i (${q.points[i].x.toStringAsFixed(3)},${q.points[i].y.toStringAsFixed(3)}) truth (${t.points[i].x.toStringAsFixed(3)},${t.points[i].y.toStringAsFixed(3)})'].join(' ')}');
      }
      final f = liveFrame(s);
      final all2 = <(Quad, String, Detection?)>[];
      final r2 = detectCandidates(f.gray, f.w, f.h, chroma: f.chroma, chroma2: f.chroma2, turned: true, trace: (q, src, d) => all2.add((q, src, d)));
      _report('live ', r2, all2, f.truth, f.w, f.h);
    }
  }, timeout: const Timeout(Duration(minutes: 5)), skip: Platform.environment['PDFNOVA_REAL_DIAG'] == null ? 'set PDFNOVA_REAL_DIAG=1' : null);

  // The AUTO classifier's measurements on the TRUE outline of every scene (PDFNOVA_REAL_DIAG=profiles).
  test('profiles', () async {
    final nb = loadRealScene('$scannerFixtures/owner_notebook_preview.png', '$scannerFixtures/owner_notebook_preview.json');
    final scenes = [
      for (final s in benchmarkScenes) cachedScene(s),
      for (final s in objectScenes) cachedObjectScene(s),
      ...loadRealScenes(),
      ?nb,
      ...realPlanarScenes(),
    ];
    for (final s in scenes) {
      final src = img.decodeJpg((await processScan(s.jpeg, ScanEdit(quad: s.truth, filter: ScanFilter.original), maxLongEdge: 900, quality: 92)).jpeg)!;
      print('${s.name.padRight(32)} ${classifyScan(src)}');
    }
  }, timeout: const Timeout(Duration(minutes: 5)), skip: Platform.environment['PDFNOVA_REAL_DIAG'] != 'profiles' ? 'set PDFNOVA_REAL_DIAG=profiles' : null);
}

// ignore_for_file: avoid_print
// Round 14: the automatic switch to Google's scanner fires only when the live outline is aimed at and holds an object
// (scene_check.dart). On the live path (426 × 320 YUV frame, as the camera stream gives it): no document scene and no
// bare desk (the camera before the user aims) may switch; synthetic objects with a live outline must. The owner's real
// photos (test_assets/scanner_real/, git-ignored) are printed, not asserted (docs/round14/PROGRESS.md).
import 'package:flutter_test/flutter_test.dart';
import 'package:pdf_nova/core/scanner/edge_detect.dart';
import 'package:pdf_nova/core/scanner/scene_check.dart';

import 'scanner_planar_test.dart' show realPlanarScenes, liveFrame;
import 'scanner_scenes.dart';

/// The live leader (the outline the scanner screen tracks) and whether the switch would fire on it.
({Detection? lead, bool google}) _verdict(Scene s) {
  final f = liveFrame(s);
  final lead = detectCandidates(f.gray, f.w, f.h, chroma: f.chroma, chroma2: f.chroma2, turned: true, keep: 3).ranked.where((d) => d.confidence >= DetectOptions.document.minScore).firstOrNull;
  return (lead: lead, google: lead != null && isAimedObject(f.gray, f.chroma!, f.chroma2!, f.w, f.h, lead.quad, NRect.full));
}

List<String> _where(Iterable<Scene> scenes, bool Function(({Detection? lead, bool google}) v) test) => [
  for (final s in scenes)
    if (_verdict(s) case final v when test(v)) '${s.name} (conf ${v.lead?.confidence.toStringAsFixed(2)})',
];

void main() {
  const timeout = Timeout(Duration(minutes: 5));
  test('documents never switch', () {
    final notebook = loadRealScene('$scannerFixtures/owner_notebook_preview.png', '$scannerFixtures/owner_notebook_preview.json');
    final docs = [for (final s in benchmarkScenes) cachedScene(s), ...loadRealScenes(), ?notebook, cachedObjectScene(objectScenes.firstWhere((o) => o.face == 'notebook'))];
    expect(_where(docs, (v) => v.google), isEmpty);
  }, timeout: timeout);

  test('bare desks never switch (a mouse pad or keyboard leads, off-centre)', () {
    final desks = [
      for (final desk in ['white', 'wood', 'darkWood', 'dark', 'grey'])
        for (final clutter in [false, true]) cachedObjectScene(ObjectSpec('deskOnly_${desk}_$clutter', face: 'red', wMm: 2, hMm: 2, depthMm: .1, desk: desk, clutter: clutter)),
    ];
    expect(_where(desks, (v) => v.google), isEmpty);
  }, timeout: timeout);

  test('coloured objects switch', () {
    final objects = [for (final o in objectScenes.where((o) => o.face != 'notebook')) cachedObjectScene(o)];
    // No live outline (smallRedCarton): nothing to judge, the scanner stays ours.
    expect(_where(objects, (v) => v.lead != null && !v.google), isEmpty);
  }, timeout: timeout);

  test('owner photos (printed)', () {
    final real = realPlanarScenes();
    final google = _where(real, (v) => v.google);
    if (real.isNotEmpty) print('${google.length} / ${real.length} switch: ${google.join(', ')}');
  }, timeout: timeout);
}

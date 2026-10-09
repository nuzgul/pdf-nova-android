// Scratch (round 11 scan agent, not committed): the two regressed geometry cases under R11_OFF switches.
import 'package:flutter_test/flutter_test.dart';
import 'package:pdf_nova/core/scanner/scan_processing.dart';

import 'scanner_metrics.dart';
import 'scanner_scenes.dart';

void main() {
  test('bisect', () async {
    final s = photoOfPage(bend: .014, tiltX: 18, rotZ: 4, table: 70, grain: true, w: 1500, h: 2000);
    final r = await preparePhoto(s.jpeg);
    final ldp = loadRealScenes().first;
    final r2 = await preparePhoto(ldp.jpeg, hint: ldp.wrongHint, hintAspect: ldp.width / ldp.height);
    // ignore: avoid_print
    print('BISECT curled ${(r.detection!.quad.maxCornerDistance(s.truth) * 100).toStringAsFixed(2)} % raw ${r.raw}\n'
        'BISECT ldp ${cornerErrorPct(r2.detection!.quad, ldp.truth, ldp.width, ldp.height).toStringAsFixed(2)} % src ${r2.ranked.first.source}');
  }, timeout: const Timeout(Duration(minutes: 3)));
}

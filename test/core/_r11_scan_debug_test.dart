// Scratch (round 11 scan agent, not committed): detection debug images and the candidates nearest the truth.
import 'dart:io';
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:pdf_nova/core/scanner/edge_detect.dart';
import 'package:pdf_nova/core/scanner/scan_processing.dart';

import 'scanner_metrics.dart';
import 'scanner_scenes.dart';

void main() {
  final out = Platform.environment['R11_DBG'] ?? 'build/r11dbg';
  final only = Platform.environment['R11_ONLY']?.split(',');
  final scenes = <String, Scene Function()>{
    for (final spec in objectScenes) spec.name: () => cachedObjectScene(spec),
    'owner': () => loadRealScene('$scannerFixtures/owner_notebook_preview.png', '$scannerFixtures/owner_notebook_preview.json')!,
    for (final b in benchmarkScenes) b.name: () => cachedScene(b),
  };
  for (final MapEntry(key: name, value: load) in scenes.entries) {
    if (only != null && !only.contains(name)) continue;
    test(name, () async {
      final s = load();
      final dir = '$out/$name';
      final r = await preparePhoto(s.jpeg, debugDir: dir);
      File('$dir/log.txt').writeAsStringSync('${r.log}\ntruth ${s.truth}\nerr ${r.detection == null ? '-' : cornerErrorPct(r.detection!.quad, s.truth, s.width, s.height)}\n');
      // The candidates nearest the truth on the same 560-px copy preparePhoto uses: generated? how do they score?
      final up = decodeUpright(s.jpeg);
      final small = up.width >= up.height ? shrinkAverage(up, width: 560) : shrinkAverage(up, height: 560);
      final rgb = small.getBytes(order: img.ChannelOrder.rgb);
      final gray = Uint8List(small.width * small.height);
      for (var p = 0; p < gray.length; p++) {
        gray[p] = (rgb[p * 3] * 299 + rgb[p * 3 + 1] * 587 + rgb[p * 3 + 2] * 114) ~/ 1000;
      }
      final truth = Quad.ordered(s.truth.points);
      final near = <(double, String, Detection?)>[];
      final res = detectCandidates(
        gray,
        small.width,
        small.height,
        chroma: chromaFromRgb(rgb, small.width, small.height),
        chroma2: chroma2FromRgb(rgb, small.width, small.height),
        trace: (q, src, d) {
          final e = Quad.ordered(q.points).maxCornerDistance(truth);
          if (e < .03) near.add((e, src, d));
          if (Platform.environment['R11_SRC'] != null && src.contains(Platform.environment['R11_SRC']!)) {
            // ignore: avoid_print
            print('  src $src err ${(e * 100).toStringAsFixed(1)}% ${d?.confidence.toStringAsFixed(3) ?? 'rejected'} $q ${d?.termsLine.split(' s0').first ?? ''}');
          }
        },
      );
      final masks = detectionMasks(gray, small.width, small.height, chroma: chromaFromRgb(rgb, small.width, small.height), chroma2: chroma2FromRgb(rgb, small.width, small.height));
      final sheet = img.Image(width: small.width * masks.length, height: small.height);
      for (final (k, (_, m)) in masks.indexed) {
        for (var y = 0; y < small.height; y++) {
          for (var x = 0; x < small.width; x++) {
            final v = m[y * small.width + x] * 255;
            sheet.setPixelRgb(x + k * small.width, y, v, v, v);
          }
        }
      }
      File('$dir/05_masks_${masks.map((m) => m.$1).join('_')}.png').writeAsBytesSync(img.encodePng(sheet));
      final maps = detectionMaps(gray, small.width, small.height, chroma: chromaFromRgb(rgb, small.width, small.height), chroma2: chroma2FromRgb(rgb, small.width, small.height));
      final lv = img.Image.from(small);
      for (final (k, l) in maps.lines.take(60).indexed) {
        final c = l.theta * 3.14159265 / 180, cs = c.isNaN ? 0.0 : c;
        final ct = math.cos(cs), st = math.sin(cs);
        final px = l.rho * ct, py = l.rho * st;
        img.drawLine(lv, x1: (px + 2000 * -st).round(), y1: (py + 2000 * ct).round(), x2: (px - 2000 * -st).round(), y2: (py - 2000 * ct).round(), color: k < 20 ? img.ColorRgb8(255, 0, 0) : img.ColorRgb8(0, 200, 255));
      }
      File('$dir/06_lines.png').writeAsBytesSync(img.encodePng(lv));
      for (final (k, e) in [for (var i = 0; i < maps.edge.length; i++) maps.edge[i]].indexed) {
        if (e != 0) lv.setPixelRgb(k % small.width, k ~/ small.width, 0, 255, 0);
      }
      near.sort((a, b) => (b.$3?.confidence ?? -1).compareTo(a.$3?.confidence ?? -1));
      final lines = [for (final n in near.take(4)) '  near ${(n.$1 * 100).toStringAsFixed(1)}% ${n.$2} ${n.$3?.confidence.toStringAsFixed(3) ?? 'rejected'} ${n.$3?.termsLine.split(' s0').first ?? ''} ${n.$3?.sides?.map((v) => v.toStringAsFixed(2)).join('/') ?? ''}'];
      final top = [for (final d in res.ranked.take(3)) '  top ${d.source} ${d.confidence.toStringAsFixed(3)} ${d.quad} ${d.termsLine.split(' s0').first} ${d.sides?.map((v) => v.toStringAsFixed(2)).join('/') ?? ''}'];
      // ignore: avoid_print
      print('$name: truth $truth\n${top.join('\n')}\nnear truth (${near.length}):\n${lines.join('\n')}');
    });
  }
}

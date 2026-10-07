// Scanner benchmark: the ten SPEC §17 scenes (synthetic, scanner_scenes.dart) and the real light-desk screenshot
// (plus any $PDFNOVA_EXTRA_SCENES) through the capture pipeline the app runs — detectOnStill, preparePhoto with
// the live outline as hint (the WRONG live outline where the scene has one), processScan in document / enhanced /
// bw — then the output metrics of scanner_metrics.dart. One row per scene; the whole table is printed at the end
// and written to $PDFNOVA_BENCH_OUT when set; PDFNOVA_BENCH_DUMP=<dir> also saves every output image. Expected to fail on today's detector for whiteOnWhite, weakEdges,
// partlyShadowed and the real fixture: that is what the detector/illumination work must fix.
import 'dart:io';
import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:pdf_nova/core/scanner/edge_detect.dart';
import 'package:pdf_nova/core/scanner/scan_processing.dart';
import 'package:pdf_nova/core/scanner/scan_quality.dart';

import 'scanner_metrics.dart';
import 'scanner_scenes.dart';

const _header = 'scene                 | det | conf | err%  | noHint% | bg%   | seam% | p5  | ink | col  | tri | asp% | objects (fill/obj, mm) | ms';

String _pad(Object v, int n, {bool right = false}) => right ? v.toString().padLeft(n) : v.toString().padRight(n);
String _f(double? v, [int d = 1]) => v == null ? '-' : v.toStringAsFixed(d);

/// A live outline never leaves the frame (the tracker and the crop editor clamp it), so a synthetic wrong hint is
/// clamped the same way.
Quad _inFrame(Quad q) => q.map((p) => NPoint(p.x.clamp(0, 1), p.y.clamp(0, 1)));

void main() {
  final rows = <String>[];
  final masks = <String, ContentMask>{};
  final real = loadRealScenes();
  final dump = Platform.environment['PDFNOVA_BENCH_DUMP'];
  if (dump != null) Directory(dump).createSync(recursive: true);

  tearDownAll(() {
    final table = '$_header\n${rows.join('\n')}';
    // ignore: avoid_print
    print('\nSCANNER BENCHMARK\n$table');
    final out = Platform.environment['PDFNOVA_BENCH_OUT'];
    if (out != null && out.isNotEmpty) File(out).writeAsStringSync('$table\n');
  });

  /// [objects]: what lies over the page (round 8 #29); the review's quality check must find exactly these (nothing on
  /// every other scene), and the scene is then processed with them removed, as after the user's "Remove".
  Future<void> run(String name, Scene Function() load, {bool realPhoto = false, Map<ObjectKind, Capsule> objects = const {}}) async {
    final s = load();
    final mask = s.contentName == null ? null : masks.putIfAbsent(s.contentName!, () => ContentMask(loadContent(s.contentName!)));
    final errLimit = realPhoto ? 2.0 : 1.0;
    final failures = <String>[];
    final sw = Stopwatch()..start();
    final plain = await detectOnStill(s.jpeg);
    final plainErr = plain == null ? null : cornerErrorPct(plain.quad, s.truth, s.width, s.height);
    Detection? det = plain;
    double? hintMoved;
    if (s.wrongHint != null) {
      // The capture flow: the live outline (here deliberately wrong) is the hint for the full-resolution detection.
      final hint = _inFrame(s.wrongHint!);
      final r = await preparePhoto(s.jpeg, hint: hint, hintAspect: s.width / s.height);
      det = r.detection;
      if (det != null) {
        hintMoved = 100 * det.quad.maxCornerDistance(hint);
        if (hintMoved < 1) failures.add('hinted detection returned the wrong hint itself (moved ${_f(hintMoved)} %)');
      }
    }
    double? err, bg, asp, col, seam;
    int? p5, ink;
    var tri = <String>[];
    var objectsCol = '-';
    if (det == null) {
      failures.add('no detection');
    } else {
      err = cornerErrorPct(det.quad, s.truth, s.width, s.height);
      if (err > errLimit) failures.add('corner error ${_f(err, 2)} % > $errLimit % (detected ${det.quad}\n  truth ${s.truth})');
      if (!orientationOk(det.quad, s.truth)) failures.add('corners assigned to the wrong page corners: output not upright');
      // Foreign objects (round 8 #29): the review's quality check on the photo and the detected outline.
      final quality = await assessScanPhoto(s.jpeg, ScanEdit(quad: det.quad, bend: det.bend));
      final found = quality.objects.map((o) => o.kind).toList()..sort((a, b) => a.index - b.index);
      if (found.length != objects.length || !found.toSet().containsAll(objects.keys)) {
        failures.add('objects over the page: found ${found.map((k) => k.name).toList()}, expected ${objects.keys.map((k) => k.name).toList()}');
      }
      final erase = quality.objectMask;
      if (erase != null && objects.isNotEmpty) {
        // The removal stays on the object: no filled cell further than 6 mm past the object or its shadow (the 1.5-mm
        // safety margin, one 1.5-mm cell measured from its centre, ≈ 1 mm of optical blur and the desk seam next to an
        // object at the edge). The column: the filled share of the page / the object's, and how far the fill reaches
        // past the object and its shadow (mm).
        var filled = 0, reach = 0.0;
        for (var i = 0; i < erase.cells.length; i++) {
          if (erase.cells[i] == 0) continue;
          filled++;
          final x = (i % erase.width + .5) / erase.width * PageCamera.pw * 1000, y = (i ~/ erase.width + .5) / erase.height * PageCamera.ph * 1000;
          reach = math.max(reach, objects.entries.map((o) => pastObject(o.value, x, y, pen: o.key == ObjectKind.pen)).reduce(math.min));
        }
        var under = 0;
        for (var v = 0.0; v < 1; v += 1 / 400) {
          for (var u = 0.0; u < 1; u += 1 / 300) {
            if (objects.values.any((c) => underCapsule(c, u, v))) under++;
          }
        }
        objectsCol = '${found.map((k) => k.name).join('+')} ${_f(100 * filled / erase.cells.length)}/${_f(100 * under / (400 * 300))}% +${_f(reach)}';
        if (reach > 6) failures.add('removal reaches ${_f(reach)} mm past the object and its shadow (> 6 mm)');
      }
      for (final filter in [ScanFilter.document, ScanFilter.enhanced, ScanFilter.bw]) {
        final r = await processScan(s.jpeg, ScanEdit(quad: det.quad, bend: det.bend, filter: filter).withErase(erase), maxLongEdge: 1000, quality: 90);
        final out = img.decodeJpg(r.jpeg)!;
        if (dump != null) File('$dump/${name}_${filter.name}.jpg').writeAsBytesSync(r.jpeg);
        final m = OutputMap(out, det.quad, det.bend, s.truth);
        if (objects.isNotEmpty && filter == ScanFilter.document) {
          // After "Remove" nothing of the object is left: its page area is paper (≥ 200) but for ≤ 3 % of it.
          var under = 0, dark = 0;
          for (var y = 0; y < m.h; y += 2) {
            for (var x = 0; x < m.w; x += 2) {
              final p = m.page(x, y);
              if (!OutputMap.inside(p) || !objects.values.any((c) => underCapsule(c, p.x, p.y))) continue;
              under++;
              if (m.luma[y * m.w + x] < 200) dark++;
            }
          }
          if (under == 0 || dark > .03 * under) failures.add('object left after removal: ${under == 0 ? 'not on the page' : '${_f(100 * dark / under)} % of its area dark'}');
        }
        if (filter == ScanFilter.document) {
          // Perspective undone: the synthetic pages are A4 (297 × 210 mm); the real photos' paper is not known.
          if (!realPhoto) {
            asp = 100 * ((out.height / out.width) / (297 / 210) - 1).abs();
            if (asp > 3) failures.add('page proportions ${_f(asp)} % off A4: perspective not undone (${out.width}×${out.height})');
          }
          bg = backgroundFraction(m);
          if (bg > .5) failures.add('background in the output: ${_f(bg, 2)} % > 0.5 %');
        }
        // Clean bounds (round 8 #31): no seam or sliver of desk along the edges once the paper is white.
        final sm = edgeSeams(out);
        seam = math.max(seam ?? 0, sm);
        if (sm > .5) failures.add('${filter.name}: desk seam along ${_f(sm, 2)} % of the edges > 0.5 %');
        if (filter != ScanFilter.bw) {
          final u = paperUniformity(m, mask: mask);
          p5 = p5 == null ? u.p5 : math.min(p5, u.p5);
          if (u.p5 < 230) failures.add('${filter.name}: paper not uniformly white, p5 of cell medians ${u.p5} < 230 (min ${u.min}, ${(u.share235 * 100).round()} % of ${u.cells} cells ≥ 235)');
        }
        final c = inkContrast(m, mask: mask);
        ink = ink == null ? c.contrast : math.min(ink, c.contrast);
        if (c.contrast < 60) failures.add('${filter.name}: ink contrast ${c.contrast} < 60 (paper ${c.paper}, ink ${c.ink})');
        // Colour pages: the colours keep their saturation and depth (round 8 #27: no washed-out or crushed colours).
        final cf = filter == ScanFilter.bw || mask == null ? null : colourFidelity(m, out, mask);
        if (cf != null) {
          if (filter == ScanFilter.document) col = cf.chroma;
          if (cf.chroma < .85 || cf.chroma > 1.35) failures.add('${filter.name}: colour saturation ×${_f(cf.chroma, 2)} of the page (0.85–1.35)');
          if (cf.dLuma < -20 || cf.dLuma > 10) failures.add('${filter.name}: colours ${_f(cf.dLuma)} levels off the page\'s luma (−20..+10)');
        }
        final t = darkCornerTriangles(out, map: m, mask: mask);
        if (t.isNotEmpty) {
          tri = {...tri, ...t}.toList();
          failures.add('${filter.name}: dark corner triangles $t');
        }
      }
    }
    final ms = sw.elapsedMilliseconds;
    final row =
        '${_pad(name, 21)} | ${_pad(det == null ? 'no' : 'yes', 3)} | ${_pad(det == null ? '-' : det.confidence.toStringAsFixed(2), 4)} | ${_pad(_f(err, 2), 5)} | '
        '${_pad(s.wrongHint == null ? '=' : _f(plainErr, 2), 7)} | ${_pad(_f(bg, 2), 5)} | ${_pad(_f(seam, 2), 5)} | ${_pad(p5 ?? '-', 3)} | ${_pad(ink ?? '-', 3)} | ${_pad(_f(col, 2), 4)} | ${_pad(tri.isEmpty ? '-' : tri.join(), 3)} | ${_pad(_f(asp), 4)} | ${_pad(objectsCol, 24)} | $ms'
        '${failures.isEmpty ? '' : '   FAIL'}';
    rows.add(row);
    // ignore: avoid_print
    print(row);
    expect(failures, isEmpty, reason: '$name:\n- ${failures.join('\n- ')}');
  }

  for (final spec in benchmarkScenes) {
    final objects = {if (spec.finger) ObjectKind.finger: fingerCapsule, if (spec.pen) ObjectKind.pen: penCapsule};
    test(spec.name, () => run(spec.name, () => cachedScene(spec), objects: objects), timeout: const Timeout(Duration(minutes: 3)));
  }
  for (final s in real) {
    test('real: ${s.name}', () => run(s.name, () => s, realPhoto: true), timeout: const Timeout(Duration(minutes: 3)));
  }
  test('the real light-desk fixture is present', () => expect(real.map((s) => s.name), contains('light_desk_preview')));
}

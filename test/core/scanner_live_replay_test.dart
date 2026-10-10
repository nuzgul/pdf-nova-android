// Live auto-capture gate on recorded camera sessions. Each test/fixtures/scanner/live/live_<scene>.json is ~6 s of
// the scanner's analysed frames on the Android emulator with a still poster in front of the camera
// (tool/emu_scan.sh <poster> imagefile, ZOOM so the page is inside the visible preview;
// integration_test/scanner_device_test.dart --dart-define=SCAN_RECORD=<scene>): per frame its time, sharpness,
// the part of the frame the cover-fitted preview shows, and the ranked outlines before the minScore cut. The
// debug build's first two frames (JIT warm-up, 2–4 s each) are not part of it. Replayed frame by frame through
// PageTracker with the scanner screen's settings (frame times, minScore cut, visible rect, sharpness, the three
// auto-capture speeds):
// - every POSITIVE (a whole page in view) is ready within 3 s of frames, its ready quad within 2 % of the
//   poster's truth (mapped into the frame by emu_scan.sh);
// - every NEGATIVE (desk only, a page cut by the frame, a blurred page) is never ready;
// - a KNOWN MISS is a positive the live detector does not get right yet: it must not be ready with a wrong quad
//   (manual capture still works; the photo is re-detected at full resolution either way).
import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:pdf_nova/core/scanner/edge_detect.dart';
import 'package:pdf_nova/core/scanner/page_tracker.dart';

const _dir = 'test/fixtures/scanner/live';
const positives = ['whiteOnBlack', 'whiteOnWhite', 'partlyShadowed'];
// Known misses (live resolution, 426 × 320): weakEdges — an outline with its top-left corner 7 % down the side (on
// the heading) scores .6905 against the right one's .6866 and shares its other three corners, so that corner is
// undecided; colouredDocument — the outline below the dark header band outscores the whole page; light_desk_preview
// — the page's right side is invisible on that light desk, no candidate within 2 % is generated and the leader (a
// page + keyboard outline, 12 % off) runs outside the visible preview.
const knownMisses = ['weakEdges', 'colouredDocument', 'light_desk_preview'];
const negatives = ['deskOnly', 'cutPage', 'blurredWhiteOnBlack'];

class Recording {
  Recording(this.scene, this.json);
  final String scene;
  final Map<String, Object?> json;
  List<Map<String, Object?>> get frames => (json['frames']! as List).cast<Map<String, Object?>>();
  int get sensor => json['sensor']! as int;
  List<double> pair(String k) => [for (final v in json[k]! as List) (v as num).toDouble()];

  /// The poster's page in the upright frame (positives only).
  Quad? get truth {
    final t = json['truth'] as List?;
    return t == null ? null : Quad.fromList([for (final p in t) ...(p as List).map((v) => (v as num).toDouble())]);
  }

  /// Sensor-frame quad → upright (portrait) frame, as the scanner screen turns it.
  Quad upright(Quad q) => Quad.ordered(q.map((n) => sensor == 270 ? NPoint(n.y, 1 - n.x) : NPoint(1 - n.y, n.x)).points);

  /// Corner error as % of the long edge of the upright frame.
  double error(Quad sensorQuad) {
    final a = pair('analysis'), w = math.min(a[0], a[1]), h = math.max(a[0], a[1]);
    final q = upright(sensorQuad), t = truth!;
    var e = 0.0;
    for (var i = 0; i < 4; i++) {
      e = math.max(e, math.sqrt(math.pow((q.points[i].x - t.points[i].x) * (w - 1), 2) + math.pow((q.points[i].y - t.points[i].y) * (h - 1), 2)));
    }
    return e / h * 100;
  }
}

Recording load(String scene) => Recording(scene, jsonDecode(File('$_dir/live_$scene.json').readAsStringSync()) as Map<String, Object?>);

/// One replay: when (s after the first frame) the tracker first said ready, with which raw quad, and the last state.
typedef Replay = ({double? readyAt, Quad? quad, TrackState last, double maxConfidence});

Replay replay(Recording r, {required int frames}) {
  final tracker = PageTracker(frames: frames);
  final t0 = r.frames.first['t']! as int;
  var maxConf = 0.0;
  TrackState s = TrackState.none;
  for (final f in r.frames) {
    final ranked = [
      for (final d in (f['ranked']! as List).cast<Map<String, Object?>>())
        if ((d['c']! as num) >= DetectOptions.document.minScore)
          Detection(Quad.fromList([for (final v in d['q']! as List) (v as num).toDouble()]), (d['c']! as num).toDouble(), null, null, null, d['real']! as int, d['src']! as String),
    ];
    final v = [for (final x in f['visible']! as List) (x as num).toDouble()];
    s = tracker.push(
      ranked,
      sharpness: (f['sharp']! as num).toDouble(),
      visible: NRect(v[0], v[1], v[2], v[3]),
      at: Duration(milliseconds: f['t']! as int),
    );
    maxConf = math.max(maxConf, s.confidence);
    if (s.ready) return (readyAt: ((f['t']! as int) - t0) / 1000, quad: s.raw, last: s, maxConfidence: maxConf);
  }
  return (readyAt: null, quad: null, last: s, maxConfidence: maxConf);
}

String describe(Recording r, Replay p) {
  final n = r.frames.length, span = ((r.frames.last['t']! as int) - (r.frames.first['t']! as int)) / 1000;
  final ready = p.readyAt == null ? 'never ready' : 'ready at ${p.readyAt!.toStringAsFixed(2)} s${r.truth == null ? '' : ', error ${r.error(p.quad!).toStringAsFixed(2)} %'}';
  final leader = p.last.raw == null || r.truth == null ? '' : ', leader error ${r.error(p.last.raw!).toStringAsFixed(2)} %';
  return '${r.scene}: $n frames / ${span.toStringAsFixed(1)} s; $ready; max confidence ${p.maxConfidence.toStringAsFixed(2)}; '
      'last: confidence ${p.last.confidence.toStringAsFixed(2)} stable ${p.last.stable} inside ${p.last.inside} real ${p.last.realSides}$leader; '
      'sharpness ${r.frames.first['sharp']}';
}

void main() {
  test('the recorded visible rect is the cover-fitted preview of the recorded viewport', () {
    for (final s in [...positives, ...knownMisses, ...negatives]) {
      final r = load(s);
      final vp = r.pair('viewport'), pv = r.pair('preview'), an = r.pair('analysis');
      final v = coverVisible(vp[0] / vp[1], pv[1] / pv[0], an[1] / an[0], r.sensor);
      final rec = [for (final x in r.frames.first['visible']! as List) (x as num).toDouble()];
      expect([v.x0, v.y0, v.x1, v.y1], [for (final x in rec) closeTo(x, 1e-3)], reason: s);
      expect(v.area, lessThan(.9), reason: '$s: a 20:9 phone shows only part of the 4:3 frame');
      expect(r.frames.length, greaterThanOrEqualTo(4), reason: '$s: a few seconds of frames');
    }
  });

  test('the detector still ranks the recorded frame as recorded (else the fixtures are stale: re-record)', () {
    // live_whiteOnWhite.png: that session's analysis frame (sensor orientation; the emulator's still poster gives
    // the same frame every time). Its ranking depends on the turned text axis and the text-row contrast rule.
    final r = load('whiteOnWhite'), png = img.decodePng(File('$_dir/live_whiteOnWhite.png').readAsBytesSync())!;
    final gray = png.getBytes(order: img.ChannelOrder.red);
    final v = [for (final x in r.frames.first['visible']! as List) (x as num).toDouble()];
    final got = detectCandidates(gray, png.width, png.height, visible: NRect(v[0], v[1], v[2], v[3]), turned: r.sensor % 180 != 0, keep: 3).ranked;
    final want = (r.frames.first['ranked']! as List).cast<Map<String, Object?>>();
    expect(got.length, want.length);
    // The leader is what the tracker follows: it must be exactly the recorded one. The runners-up may change with
    // the candidate generators (round 11: the snapped / colour candidates put another outline second).
    for (final (i, d) in got.take(1).indexed) {
      expect(d.confidence, closeTo((want[i]['c']! as num).toDouble(), 1e-3), reason: 'rank $i');
      expect(d.quad.maxCornerDistance(Quad.fromList([for (final x in want[i]['q']! as List) (x as num).toDouble()])), lessThan(1e-3), reason: 'rank $i');
    }
  });

  for (final (i, frames) in PageTracker.speedFrames.indexed) {
    final speed = const ['careful', 'balanced', 'fast'][i];
    group('$speed (hold ${(PageTracker(frames: frames).hold.inMilliseconds / 1000).toStringAsFixed(1)} s)', () {
      for (final s in positives) {
        test('positive $s: ready within 3 s, quad within 2 % of the truth', () {
          final r = load(s), p = replay(r, frames: frames);
          // ignore: avoid_print
          print('[$speed] ${describe(r, p)}');
          expect(p.readyAt, isNotNull, reason: describe(r, p));
          expect(p.readyAt, lessThanOrEqualTo(3), reason: describe(r, p));
          expect(r.error(p.quad!), lessThan(2), reason: describe(r, p));
        });
      }
      for (final s in knownMisses) {
        test('known miss $s: never ready with a wrong quad', () {
          final r = load(s), p = replay(r, frames: frames);
          // ignore: avoid_print
          print('[$speed] ${describe(r, p)}');
          if (p.readyAt != null) expect(r.error(p.quad!), lessThan(2), reason: describe(r, p));
        });
      }
      for (final s in negatives) {
        test('negative $s: never ready', () {
          final r = load(s), p = replay(r, frames: frames);
          // ignore: avoid_print
          print('[$speed] ${describe(r, p)}');
          expect(p.readyAt, isNull, reason: describe(r, p));
        });
      }
    });
  }
}

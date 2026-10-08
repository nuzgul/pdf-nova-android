import 'dart:io';
import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:pdf_nova/core/scanner/edge_detect.dart';
import 'package:pdf_nova/core/scanner/scan_objects.dart';
import 'package:pdf_nova/core/scanner/scan_processing.dart';
import 'package:pdf_nova/core/scanner/scan_quality.dart';

/// A 1000×1300 photo of a text page (lines of "words") on a grey desk, paper at 100 px from the border.
img.Image _photo({double paper = 1, double blur = 1.5}) {
  final im = img.Image(width: 1000, height: 1300)..clear(img.ColorRgb8(90, 85, 80));
  final p = (236 * paper).round();
  img.fillRect(im, x1: 100, y1: 100, x2: 899, y2: 1199, color: img.ColorRgb8(p, p, (p * .97).round()));
  for (var y = 180; y < 1120; y += 36) {
    for (var x = 160; x < 820; x += 70) {
      img.fillRect(im, x1: x, y1: y, x2: x + 40 + (x * 7 + y) % 25, y2: y + 9, color: img.ColorRgb8((30 * paper).round(), (30 * paper).round(), (30 * paper).round()));
    }
  }
  return blur > 0 ? img.gaussianBlur(im, radius: blur.round()) : im;
}

/// The warped page the object detector sees: A4 at 800 px (2.7 px/mm), lines of "words", then [draw] over it.
img.Image _page([void Function(img.Image)? draw]) {
  final im = img.Image(width: 566, height: 800)..clear(img.ColorRgb8(236, 236, 229));
  for (var y = 60; y < 740; y += 22) {
    for (var x = 40; x < 520; x += 48) {
      img.fillRect(im, x1: x, y1: y, x2: x + 28 + (x * 7 + y) % 14, y2: y + 6, color: img.ColorRgb8(35, 35, 40));
    }
  }
  draw?.call(im);
  return img.gaussianBlur(im, radius: 1);
}

/// A bar of radius [r] px from ([ax], [ay]) to ([bx], [by]) in [rgb]: [round] = lit like a cylinder with a specular
/// stripe (a pen lying on the page), else one flat colour (printed).
void _bar(img.Image im, double ax, double ay, double bx, double by, double r, List<int> rgb, {required bool round}) {
  final dx = bx - ax, dy = by - ay, l2 = dx * dx + dy * dy, l = math.sqrt(l2);
  for (var y = 0; y < im.height; y++) {
    for (var x = 0; x < im.width; x++) {
      final t = (((x - ax) * dx + (y - ay) * dy) / l2).clamp(0.0, 1.0);
      final d = math.sqrt(math.pow(ax + dx * t - x, 2) + math.pow(ay + dy * t - y, 2));
      if (d > r) continue;
      final across = ((x - ax) * dy - (y - ay) * dx) / l, cyl = math.sqrt(1 - (d / r) * (d / r));
      final k = round ? .55 + .45 * cyl : 1.0, spec = round && across > -.5 * r && across < -.15 * r ? 80 : 0;
      im.setPixelRgb(x, y, rgb[0] * k + spec, rgb[1] * k + spec, rgb[2] * k + spec);
    }
  }
}

const _quad = Quad(NPoint(100 / 999, 100 / 1299), NPoint(899 / 999, 100 / 1299), NPoint(899 / 999, 1199 / 1299), NPoint(100 / 999, 1199 / 1299));

void main() {
  ScanQuality assess(img.Image photo, Quad q) => assessScan(warpPage(img.encodePng(photo), ScanEdit(quad: q), 800), q);

  test('a good scan is not flagged', () {
    expect(assess(_photo(), _quad).reasons, isEmpty);
    expect(assess(_photo(blur: 2), _quad).reasons, isEmpty, reason: 'the optical blur of a phone photo is fine');
  });

  test('a blurred page is flagged', () {
    final q = assess(_photo(blur: 5), _quad);
    expect(q.issues, [ScanIssue.blurry]);
    expect(q.suggestRetake, isTrue);
  });

  test('a dark page is flagged', () {
    expect(assess(_photo(paper: .35), _quad).issues, contains(ScanIssue.dark));
  });

  test('an over-exposed page is flagged', () {
    final im = _photo();
    img.adjustColor(im, brightness: 1.6);
    expect(assess(im, _quad).issues, contains(ScanIssue.bright));
  });

  test('a corner at the frame border is flagged as cut off', () {
    const cut = Quad(NPoint(0, 100 / 1299), NPoint(899 / 999, 100 / 1299), NPoint(899 / 999, 1199 / 1299), NPoint(0, 1199 / 1299));
    expect(assess(_photo(), cut).issues, contains(ScanIssue.cutOff));
  });

  test('extreme perspective and low detector confidence are flagged', () {
    const steep = Quad(NPoint(.3, .1), NPoint(.7, .1), NPoint(.95, .9), NPoint(.05, .9)); // far side less than half the near side
    expect(assess(_photo(), steep).issues, contains(ScanIssue.perspective));
    expect(assessScan(warpPage(img.encodePng(_photo()), const ScanEdit(quad: _quad), 800), _quad, confidence: .3).issues, [ScanIssue.lowConfidence]);
  });

  test('assessScanPhoto runs off the UI thread on the photo bytes', () async {
    final q = await assessScanPhoto(img.encodePng(_photo(blur: 5)), const ScanEdit(quad: _quad));
    expect(q.issues, contains(ScanIssue.blurry));
  });

  test('objects over the page (#29): a pen and a clip are found, the pen with its region; writing, a signature, a marker and printed bars never are', () {
    List<ObjectKind> kinds(img.Image page) => [for (final o in findForeignObjects(page)) o.kind];
    expect(kinds(_page()), isEmpty);
    // A signature in thick pen (1.5 mm strokes) across the text, and a 2-mm marker line at 20°: thin, never thick.
    expect(
      kinds(
        _page((im) {
          for (var x = 150; x < 420; x += 3) {
            img.drawLine(im, x1: x, y1: (600 + 30 * math.sin(x / 9)).round(), x2: x + 3, y2: (600 + 30 * math.sin((x + 3) / 9)).round(), color: img.ColorRgb8(20, 30, 110), thickness: 4);
          }
          _bar(im, 80, 300, 480, 446, 2.7, [20, 20, 20], round: false);
        }),
      ),
      isEmpty,
    );
    // Printed: a solid 8-mm band tilted 20° and a solid stamp block (flat, however thick).
    expect(
      kinds(
        _page((im) {
          _bar(im, 120, 200, 400, 302, 11, [30, 52, 140], round: false);
          img.fillRect(im, x1: 380, y1: 520, x2: 470, y2: 600, color: img.ColorRgb8(180, 30, 40));
        }),
      ),
      isEmpty,
    );
    // The same band lit like a pen lying on the page: a pen, its removal region covers it and stays near it.
    final pen = findForeignObjects(_page((im) => _bar(im, 120, 200, 400, 302, 11, [30, 52, 140], round: true)));
    expect(pen.map((o) => o.kind), [ObjectKind.pen]);
    final m = pen.single.mask;
    bool filled(double x, double y) => m.cells[(y / 800 * m.height).floor() * m.width + (x / 566 * m.width).floor()] != 0;
    for (final t in [0.0, .25, .5, .75, 1.0]) {
      expect(filled(120 + 280 * t, 200 + 102 * t), isTrue, reason: 'the axis of the pen at $t is removed');
    }
    expect(filled(260, 420), isFalse);
    expect(filled(80, 80), isFalse);
    expect(m.cells.where((c) => c != 0).length / m.cells.length, lessThan(.04), reason: 'the pen covers ≈ 2 % of the page');
    // A dark metal clip holding the top edge (22 mm wide, reaching 22 mm in): a clip; the same block printed flat: nothing.
    expect(kinds(_page((im) => _bar(im, 300, -20, 300, 30, 30, [60, 60, 66], round: true))), [ObjectKind.clip]);
    expect(kinds(_page((im) => _bar(im, 300, -20, 300, 30, 30, [60, 60, 66], round: false))), isEmpty);
  });

  test('an outline that takes in the desk offers no object removal: what lies on the desk is not over the page (device QA, round 8)', () async {
    // The emulator's camera capture of the real light-desk photo (keyboard, mouse cable) with the outline the detector
    // gave it on the device: the quality check rightly says "the outline may include the desk", and the cable at
    // the top edge was offered as "Clip over the page".
    final photo = File('test/fixtures/scanner/emulator_light_desk_capture.jpg').readAsBytesSync();
    const wide = Quad(
      NPoint(0.108544567382365, 0.26706950421785375),
      NPoint(0.8879706854664764, 0.1952933839689439),
      NPoint(0.9061025228206383, 0.6800567818019894),
      NPoint(0.1046003606112125, 0.7412688190560953),
    );
    final q = await assessScanPhoto(photo, const ScanEdit(quad: wide));
    expect(q.issues, contains(ScanIssue.border));
    expect(q.objects, isEmpty, reason: 'nothing offered for removal until the outline is the page');
    expect(q.objectMask, isNull);
  });

  test('a finger the camera shows softly shaded is still a finger; a flat printed block of skin colour never is (device QA, round 8)', () async {
    // The emulator's camera capture of the fingerOnEdge poster with the outline the device found: its finger is
    // rounded (the middle ≈ 11 levels brighter than the rim) but the camera flattened it to a luma σ of 3.3, under
    // the σ ≥ 6 that alone used to decide "shaded", so no finger was offered.
    final photo = File('test/fixtures/scanner/emulator_finger_capture.jpg').readAsBytesSync();
    const outline = Quad(
      NPoint(0.2303405536479485, 0.18450881405521705),
      NPoint(0.8100942606682262, 0.20907017684477822),
      NPoint(0.7269420350171883, 0.7655903275821123),
      NPoint(0.2344194819460108, 0.7480250303303276),
    );
    final q = await assessScanPhoto(photo, const ScanEdit(quad: outline));
    expect(q.objects.map((o) => o.kind), [ObjectKind.finger]);
    // The same size and colour printed flat, entering from the edge, blurred harder than any camera: its rim only
    // gets lighter (paper bleeds in), so it is not taken for a round object.
    final printed = img.gaussianBlur(_page((im) => _bar(im, -40, 470, 60, 460, 24, [208, 150, 120], round: false)), radius: 4);
    expect([for (final o in findForeignObjects(printed)) o.kind], isEmpty);
  });
}

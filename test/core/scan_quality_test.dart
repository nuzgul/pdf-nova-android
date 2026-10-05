import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:pdf_nova/core/scanner/edge_detect.dart';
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
}

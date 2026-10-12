import 'dart:io';
import 'dart:isolate';
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:image/image.dart' as img;

import 'edge_detect.dart';
import 'scan_objects.dart';
import 'scan_processing.dart';

export 'scan_objects.dart' show ForeignObject, ObjectKind;

/// Why a scan might deserve a retake. Advisory only: the review screen shows a banner, the scan is never rejected.
enum ScanIssue {
  blurry, // the page is out of focus or motion-blurred
  dark, // under-exposed: paper far from white
  bright, // over-exposed: most of the page clipped at white
  cutOff, // a corner touches or leaves the frame: part of the page is missing
  perspective, // extreme tilt: the far side is much shorter than the near side
  lowConfidence, // the detector was not sure of the corners
  border, // a band along a side that is darker than the page with a crisp inner edge: the outline is probably too wide
}

/// One reason with its severity: 0.5 = noticeable, 1 = bad.
typedef ScanReason = ({ScanIssue issue, double severity});

class ScanQuality {
  const ScanQuality(this.reasons, {this.objects = const []});
  static const fine = ScanQuality([]);
  final List<ScanReason> reasons;

  /// Foreign objects over the page found with high confidence (round 8 #29): offered for removal, never removed by
  /// themselves, and not a reason to retake. None while the outline takes in the desk ([ScanIssue.border]).
  final List<ForeignObject> objects;
  bool get suggestRetake => reasons.isNotEmpty;
  List<ScanIssue> get issues => [for (final r in reasons) r.issue];

  /// Every object's region in one mask: what "Remove" fills ([ScanEdit.withErase]); null without objects.
  EraseMask? get objectMask => objects.isEmpty ? null : objects.map((o) => o.mask).reduce((a, b) => a | b);
}

/// Quality check of a page from its photo and outline, off the UI thread: the page warped at ≤ 800 px (before any
/// enhancement, unturned, nothing removed: the objects' masks are in that page's coordinates, whatever the turns
/// and an earlier removal) through [assessScan]. [confidence] is the detector's, when the outline came from detection.
Future<ScanQuality> assessScanPhoto(Uint8List photo, ScanEdit edit, {double? confidence}) =>
    Isolate.run(() => assessScan(warpPage(photo, ScanEdit(quad: edit.quad, bend: edit.bend), 800), edit.quad, confidence: confidence));

/// [assessScanPhoto] of the photo at [path], decoded natively when Android can (round 15, [decodeScanNative]).
Future<ScanQuality> assessScanFile(String path, ScanEdit edit, {double? confidence}) async {
  final native = await decodeScanNative(path);
  if (native == null) return assessScanPhoto(await File(path).readAsBytes(), edit, confidence: confidence);
  return Isolate.run(() => assessScan(warpUpright(rgbImageOf(native), ScanEdit(quad: edit.quad, bend: edit.bend), 800), edit.quad, confidence: confidence));
}

/// Quality signals on the warped, unenhanced page [page] (long edge ~800 px; larger pages are judged at that scale)
/// and its outline [quad] (normalised to the photo), plus the foreign objects over it ([findForeignObjects]).
/// Thresholds are meant to catch the clearly bad photo, never to reject a usable one: a 5-px optical blur at 1000 px,
/// a lamp gradient, a 30° tilt all pass.
ScanQuality assessScan(img.Image page, Quad quad, {double? confidence}) {
  final reasons = <ScanReason>[];
  void add(ScanIssue issue, double severity) => reasons.add((issue: issue, severity: severity));

  // Geometry first: independent of the pixels.
  for (final p in quad.points) {
    // A corner on or beyond the frame border: the page was not photographed whole (the warp paints the missing part
    // white, but the content is gone).
    final out = math.max(math.max(-p.x, p.x - 1), math.max(-p.y, p.y - 1));
    if (out >= -.002) {
      add(ScanIssue.cutOff, out > .01 ? 1 : .5);
      break;
    }
  }
  final c = quad.points;
  double len(int i, int j) => c[i].dist(c[j]);
  // Opposite sides: perspective shortens the far one. Beyond 1.8× (≈ 45° tilt) resolution across the page is too
  // uneven for clean text.
  final ratio = math.max(math.max(len(0, 1), len(3, 2)) / math.max(1e-6, math.min(len(0, 1), len(3, 2))), math.max(len(0, 3), len(1, 2)) / math.max(1e-6, math.min(len(0, 3), len(1, 2))));
  if (ratio > 1.8) add(ScanIssue.perspective, ratio > 2.5 ? 1 : .5);
  if (confidence != null && confidence < .5) add(ScanIssue.lowConfidence, confidence < .3 ? 1 : .5);

  // Pixels at a fixed scale, so thresholds do not depend on the output resolution.
  final long = math.max(page.width, page.height);
  final im = long > 800
      ? (page.width >= page.height ? shrinkAverage(page, width: 800) : shrinkAverage(page, height: 800))
      : page;
  final w = im.width, h = im.height, ch = im.numChannels.clamp(1, 3);
  final b = im.getBytes(order: ch == 1 ? img.ChannelOrder.red : img.ChannelOrder.rgb);
  final l = Uint8List(w * h);
  for (var p = 0; p < l.length; p++) {
    l[p] = ch == 1 ? b[p] : (b[p * 3] * 299 + b[p * 3 + 1] * 587 + b[p * 3 + 2] * 114) ~/ 1000;
  }
  final hist = List<int>.filled(256, 0);
  for (final v in l) {
    hist[v]++;
  }
  int pct(double q) {
    var acc = 0;
    for (var v = 0; v < 256; v++) {
      acc += hist[v];
      if (acc >= l.length * q) return v;
    }
    return 255;
  }

  final paper = pct(.9);
  if (paper < 110) add(ScanIssue.dark, paper < 80 ? 1 : .5);
  final clipped = (hist[254] + hist[255]) / l.length;
  if (clipped > .5) add(ScanIssue.bright, clipped > .75 ? 1 : .5);

  // Sharpness: energy of the 3×3 Laplacian over energy of the gradient (central differences). For an edge blurred by
  // σ the Laplacian falls as 1/σ² and the gradient as 1/σ, so the ratio measures edge sharpness whatever the amount
  // of content: ≈ 1.5–2.5 for a crisp page, 0.45–0.8 at the optical blur of a phone photo (3–5 px at 1000 px),
  // under 0.4 when a 6-px blur is added on top.
  var lq = 0.0, gq = 0.0;
  for (var y = 1; y < h - 1; y++) {
    for (var x = 1; x < w - 1; x++) {
      final i = y * w + x;
      final v = 4 * l[i] - l[i - 1] - l[i + 1] - l[i - w] - l[i + w];
      final gx = l[i + 1] - l[i - 1], gy = l[i + w] - l[i - w];
      lq += v * v;
      gq += gx * gx + gy * gy;
    }
  }
  final sharp = gq > 0 ? lq / (gq / 4) : 1.0;
  if (sharp < .42) add(ScanIssue.blurry, sharp < .3 ? 1 : .5);

  // Border band: from each side inward, rows (columns) whose median is < 0.9 × paper, followed by a crisp step back
  // to paper (a desk strip the outline included). A shadow at the border has no crisp inner edge; a page's own dark
  // border runs across the whole row with content beyond it less often but is reported too (advisory).
  // ponytail: no texture test (a uniform synthetic desk has none); add row-σ "grain" if real pages' header bars trip it.
  final limit = math.max(8, (math.min(w, h) * .06).round());
  int medianLine(int k, bool row) {
    final v = <int>[];
    if (row) {
      for (var x = 0; x < w; x += 2) {
        v.add(l[k * w + x]);
      }
    } else {
      for (var y = 0; y < h; y += 2) {
        v.add(l[y * w + k]);
      }
    }
    v.sort();
    return v[v.length ~/ 2];
  }

  var band = 0.0;
  for (final (row, from, step) in [(true, 0, 1), (true, h - 1, -1), (false, 0, 1), (false, w - 1, -1)]) {
    var d = 0;
    while (d < limit && medianLine(from + step * d, row) < .9 * paper) {
      d++;
    }
    if (d < 3 || d >= limit) continue; // nothing, or a wide dark area that is not a band (a dark page)
    // crisp inner edge: within 3 lines the median rises by at least a third of the way to paper
    final inner = medianLine(from + step * (d - 1), row), beyond = medianLine(from + step * math.min(limit, d + 2), row);
    if (beyond - inner > (paper - inner) / 3) band = math.max(band, d / limit);
  }
  if (band > 0) add(ScanIssue.border, band > .5 ? 1 : .5);
  // With the desk inside the outline, what lies on it (a cable, a mouse) is not over the page and the paper around it
  // is not known: no removal is offered until the outline is the page (a corner edit checks again).
  return ScanQuality(reasons, objects: band > 0 ? const [] : findForeignObjects(page));
}

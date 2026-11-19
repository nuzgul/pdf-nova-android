import 'dart:developer' as developer;
import 'dart:io';
import 'dart:isolate';
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:image/image.dart' as img;

import 'edge_detect.dart';
import 'scan_profile.dart';
import '../pdf/image_pdf.dart' show decodeImageChecked;

/// The processing profiles (round 11 #24; scan_colour_test and scanner_planar_test measure them):
/// original: the photo as taken, warped only · enhanced = AUTO: the profile [classifyScan] picks on the warped page
/// ([effectiveFilter]: paper → document, colour document → color, coloured object → object) · document (PAPER,
/// "magic colour"): text first: shadows out, paper pure white, neutral ink darker (gamma), colours kept with a light
/// boost, pastel fills kept · color (COLOR DOCUMENT): shadows out, paper white, black ink black again, colours at the
/// page's own saturation and depth · object (COLORED PLANAR OBJECT): geometry, realistic white balance and exposure,
/// mild local contrast, nothing whitened or desaturated ([_objectTone]) · grayscale: luminance only, levels stretched
/// · bw: adaptive threshold. Document, color, grayscale and bw run the illumination stage ([_flatten]);
/// [ScanEdit.cleanup] sets its strength. Text sharpening ([_sharpenText]) is on by default for every mode but
/// original and bw (object: a light touch). (Round 11: color used to be "vivid" 1.3× saturation; it is the colour-
/// document profile now, the old faithful Auto look.)
enum ScanFilter { original, enhanced, document, color, grayscale, bw, object }

/// Everything needed to (re)produce a processed page from its original photo. Plain data → isolate-safe.
class ScanEdit {
  const ScanEdit({
    this.quad = Quad.full,
    this.bend,
    this.turns = 0,
    this.filter = ScanFilter.enhanced,
    this.brightness = 0,
    this.contrast = 1,
    this.sharpen = true,
    this.cleanup = true,
    this.erase,
  });
  final Quad quad;
  final List<double>? bend; // curvature of the sides from edge detection ([coons]); null = straight
  final int turns; // clockwise quarter turns
  final ScanFilter filter;
  final double brightness; // -0.5..0.5
  final double contrast; // 0.5..2
  final bool sharpen; // text sharpening (default on); only where [sharpenable]
  final bool cleanup; // "Clean up": true = local shadow / uneven-light removal, false = global white balance only
  final EraseMask? erase; // foreign objects the user removed (round 8 #29); only valid for this outline

  ScanEdit copyWith({Quad? quad, int? turns, ScanFilter? filter, double? brightness, double? contrast, bool? sharpen, bool? cleanup}) => ScanEdit(
    quad: quad ?? this.quad,
    bend: bend,
    turns: turns ?? this.turns,
    filter: filter ?? this.filter,
    brightness: brightness ?? this.brightness,
    contrast: contrast ?? this.contrast,
    sharpen: sharpen ?? this.sharpen,
    cleanup: cleanup ?? this.cleanup,
    erase: quad == null ? erase : null, // a removal belongs to the outline it was found on
  );

  /// The edit with [m] filled in (or nothing removed when null).
  ScanEdit withErase(EraseMask? m) =>
      ScanEdit(quad: quad, bend: bend, turns: turns, filter: filter, brightness: brightness, contrast: contrast, sharpen: sharpen, cleanup: cleanup, erase: m);

  /// The page outline from detection or the crop screen: corners plus the sides' curvature. A removed object's
  /// region was found on the old outline's page, so it is dropped (the new page is checked again).
  ScanEdit withOutline(Quad q, List<double>? b) => ScanEdit(quad: q, bend: b, turns: turns, filter: filter, brightness: brightness, contrast: contrast, sharpen: sharpen, cleanup: cleanup);

  /// Whether [filter] gets text sharpening at all (original: the photo as taken; bw: already binary).
  bool get sharpenable => filter != ScanFilter.original && filter != ScanFilter.bw;

  String get cacheKey =>
      '${quad.toList().map((v) => v.toStringAsFixed(3)).join(',')}|${bend == null ? '-' : Object.hashAll(bend!)}|$turns|${filter.name}|${brightness.toStringAsFixed(2)}|${contrast.toStringAsFixed(2)}|$sharpen|$cleanup|${erase?.key ?? '-'}';

  // Value equality: a provider keyed by an edit (the review preview) is reused while the edit is the same.
  @override
  bool operator ==(Object other) => other is ScanEdit && other.cacheKey == cacheKey;
  @override
  int get hashCode => cacheKey.hashCode;

  /// The edit without brightness / contrast. The review preview is processed from it once; the tone is drawn on
  /// top with [toneMatrix], so moving a slider never reprocesses the page (round 8 #28).
  ScanEdit get untoned => brightness == 0 && contrast == 1 ? this : copyWith(brightness: 0, contrast: 1);

  /// Brightness and contrast as the 4×5 colour matrix of the last step of [processScan] ([_toneAdjust]: per channel
  /// v → v·(1 + brightness)·contrast + 127.5·(1 − contrast), clamped), for the live preview over the [untoned] page.
  List<double> get toneMatrix {
    final s = (1 + brightness) * contrast, o = 127.5 * (1 - contrast);
    return [s, 0, 0, 0, o, 0, s, 0, 0, o, 0, 0, s, 0, o, 0, 0, 0, 1, 0];
  }
}

/// Where foreign objects over the page were removed (round 8 #29): a grid of cells over the warped, unturned page
/// (the cells of the ~800-px page the detector looked at), 1 = fill. Plain data with its hash computed once, so
/// [ScanEdit.cacheKey] stays cheap.
class EraseMask {
  EraseMask(this.width, this.height, this.cells) : key = Object.hash(width, height, Object.hashAll(cells));
  final int width, height;
  final Uint8List cells;
  final int key;

  /// Both masks' cells (same grid: they come from one detection).
  EraseMask operator |(EraseMask o) => EraseMask(width, height, Uint8List.fromList([for (var i = 0; i < cells.length; i++) cells[i] | o.cells[i]]));
}

/// Decodes a photo, applies EXIF orientation and returns an upright image.
img.Image decodeUpright(Uint8List bytes) {
  final im = decodeImageChecked(bytes);
  if (im == null) throw const FormatException('unsupported image');
  return _upright(im);
}

/// A photo decoded by Android ([decodeScanNative]): RGBA rows of [stride] bytes, and the native decode time.
typedef NativePhoto = ({Uint8List rgba, int width, int height, int stride, int ms, String parts});

/// Round 15: the photo at [path] decoded by Android (ScanImages.kt: native JPEG decode, DCT-scaled), upright, long edge
/// ≤ [maxEdge] (0 = full size), also saved as a JPEG at [jpegOut] when given, instead of [decodeUpright] (~1 s for a
/// 12 MP photo in Dart). Null off Android or when the native decoder fails (the caller decodes in Dart). Turn it into an
/// image with [rgbImageOf] inside the processing isolate (the alpha is dropped there, off the UI thread).
Future<NativePhoto?> decodeScanNative(String path, {int maxEdge = 0, String? jpegOut, int quality = 90}) async {
  if (kIsWeb || !Platform.isAndroid) return null;
  try {
    final r = await const MethodChannel('pdfnova/intent').invokeMapMethod<String, Object?>('scanDecode', {'path': path, 'maxEdge': maxEdge, 'jpegOut': jpegOut, 'quality': quality});
    final rgba = r?['rgba'];
    if (r == null || rgba is! Uint8List) return null;
    return (rgba: rgba, width: r['width']! as int, height: r['height']! as int, stride: r['stride']! as int, ms: r['ms']! as int, parts: '${r['parts'] ?? ''}');
  } on Object {
    return null;
  }
}

/// The 8-bit RGB image of a [NativePhoto].
img.Image rgbImageOf(NativePhoto p) {
  final w = p.width, h = p.height, src = p.rgba, rgb = Uint8List(w * h * 3);
  var o = 0;
  for (var y = 0; y < h; y++) {
    for (var i = y * p.stride, end = i + w * 4; i < end; i += 4) {
      rgb[o++] = src[i];
      rgb[o++] = src[i + 1];
      rgb[o++] = src[i + 2];
    }
  }
  return img.Image.fromBytes(width: w, height: h, bytes: rgb.buffer, numChannels: 3);
}

/// EXIF orientation applied (bakeOrientation copies the whole image even when there is nothing to turn).
img.Image _upright(img.Image im) => (im.exif.imageIfd.orientation ?? 1) == 1 ? im : img.bakeOrientation(im);

/// img.copyResize(src, width, height, interpolation: average), bit for bit, read straight from the bytes of an
/// 8-bit grey or RGB image: package:image fetches every source pixel through a Color object, ≈ 0.3–0.5 s for a
/// 12 MP photo (round 8 #33). Anything else (palette, alpha, 16-bit, an EXIF turn still to apply) goes to
/// copyResize itself.
img.Image shrinkAverage(img.Image src, {int? width, int? height}) {
  final ch = src.numChannels;
  if (src.hasPalette || src.format != img.Format.uint8 || (ch != 1 && ch != 3) || src.numFrames > 1 || (src.exif.imageIfd.orientation ?? 1) != 1) {
    return img.copyResize(src, width: width, height: height, interpolation: img.Interpolation.average);
  }
  final h = height == null || height <= 0 ? (width! * (src.height / src.width)).round() : height;
  final w = width == null || width <= 0 ? (h * (src.width / src.height)).round() : width;
  if (w == src.width && h == src.height) return src.clone();
  final dst = img.Image.fromResized(src, width: w, height: h, noAnimation: true);
  final s = src.toUint8List(), d = dst.toUint8List(), sw = src.width, dy = src.height / h, dx = sw / w;
  // The same boxes as copyResize: [floor(x·dx), floor((x+1)·dx)), at least one pixel.
  final x1s = Int32List(w), x2s = Int32List(w);
  for (var x = 0; x < w; x++) {
    x1s[x] = (x * dx).toInt();
    x2s[x] = math.max(((x + 1) * dx).toInt(), x1s[x] + 1);
  }
  final cols = Int32List(sw * ch); // per source column, the sum over the box's rows
  var o = 0;
  for (var y = 0; y < h; y++) {
    final y1 = (y * dy).toInt(), y2 = math.max(((y + 1) * dy).toInt(), y1 + 1);
    cols.fillRange(0, cols.length, 0);
    for (var sy = y1; sy < y2; sy++) {
      final row = sy * sw * ch;
      for (var i = 0; i < cols.length; i++) {
        cols[i] += s[row + i];
      }
    }
    for (var x = 0; x < w; x++) {
      final inv = 1.0 / ((y2 - y1) * (x2s[x] - x1s[x]));
      for (var c = 0; c < ch; c++) {
        var sum = 0;
        for (var sx = x1s[x]; sx < x2s[x]; sx++) {
          sum += cols[sx * ch + c];
        }
        d[o++] = (sum * inv).toInt();
      }
    }
  }
  return dst;
}

/// What [preparePhoto] found for a captured or imported photo.
class PreparedPhoto {
  const PreparedPhoto(this.workJpeg, this.detection, {this.hint, this.raw, this.ranked = const [], this.log = '', this.ms = const {}});
  final Uint8List workJpeg; // upright copy (long edge ≤ workEdge, no EXIF): the crop screen and previews use it
  final Detection? detection; // final page corners, normalised to the upright image (so valid for the original too); null = nothing found
  final Quad? hint; // live-camera outline mapped onto this photo
  final Quad? raw; // detector output before edge refinement
  final List<Detection> ranked; // the detector's top candidates with their per-term scores (debugging)
  final String log; // sizes, corners, candidates and timings, printed in debug builds
  final Map<String, int> ms; // stage timings (decode, resize, detect, refine, encode), for the profile (scan_perf_test)
}

/// One pipeline for camera and gallery photos: decode, apply EXIF orientation, make an upright working copy,
/// find the page on a small copy, then snap the corners onto the page edges in the working copy (guarded: the
/// refined outline is kept only when it scores at least as well). [hint] is the outline the user saw in the live
/// camera (its frame had aspect [hintAspect]) and is a PRIOR, never an answer: with [hintConfidence] ≥ 0.6 the
/// candidates near it are preferred (bounded penalty); it is never returned itself, and a photo where no
/// candidate reaches [DetectOptions.minScore] yields a null detection (the crop screen opens with the full
/// frame). Debug builds pass [debugDir] to get 03_segmentation.png and 04_detected_quad.png written there.
Future<PreparedPhoto> preparePhoto(
  Uint8List bytes, {
  DetectOptions options = DetectOptions.document,
  Quad? hint,
  double? hintAspect,
  double hintConfidence = 0,
  int workEdge = 2000,
  String? debugDir,
}) => Isolate.run(() => _prepare(bytes, options, hint, hintAspect, hintConfidence, workEdge, encode: true, debugDir: debugDir));

/// [preparePhoto] for a working copy decoded natively ([decodeScanNative] at the working size, its JPEG already
/// written): detection and refinement only (round 15). [workJpeg] of the result is empty.
Future<PreparedPhoto> prepareDecoded(NativePhoto work, {DetectOptions options = DetectOptions.document, Quad? hint, double? hintAspect, double hintConfidence = 0}) =>
    Isolate.run(() => _findPage(rgbImageOf(work), options, hint, hintAspect, hintConfidence, _Laps({}), source: 'native work (${work.ms} ms)'));

/// Page corners on a photo (the crop screen's "Detect edges"): the same detection and refinement as [preparePhoto].
Future<Detection?> detectOnStill(Uint8List bytes, {DetectOptions options = DetectOptions.document}) => Isolate.run(() => _prepare(bytes, options, null, null, 0, 2000, encode: false).detection);

Uint8List _luma(img.Image im) {
  if (im.numChannels < 3 || im.hasPalette || im.format != img.Format.uint8) return Uint8List.fromList([for (final p in im) p.luminance.toInt()]);
  final rgb = im.getBytes(order: img.ChannelOrder.rgb);
  final gray = Uint8List(im.width * im.height);
  for (var p = 0; p < gray.length; p++) {
    gray[p] = (rgb[p * 3] * 299 + rgb[p * 3 + 1] * 587 + rgb[p * 3 + 2] * 114) ~/ 1000;
  }
  return gray;
}

PreparedPhoto _prepare(Uint8List bytes, DetectOptions options, Quad? hint, double? hintAspect, double hintConfidence, int workEdge, {required bool encode, String? debugDir}) {
  final ms = <String, int>{};
  final lap = _Laps(ms);
  final raw = decodeImageChecked(bytes);
  if (raw == null) throw const FormatException('unsupported image');
  lap('decode');
  final exif = raw.exif.imageIfd.orientation ?? 1;
  final upright = _upright(raw);
  final long = math.max(upright.width, upright.height);
  final work = long <= workEdge
      ? upright
      : upright.width >= upright.height
      ? shrinkAverage(upright, width: workEdge)
      : shrinkAverage(upright, height: workEdge);
  work.exif = img.ExifData(); // orientation is baked in; location and camera metadata stay out of the copy
  lap('resize');
  final found = _findPage(
    work,
    options,
    hint,
    hintAspect,
    hintConfidence,
    lap,
    debugDir: debugDir,
    source: 'photo ${raw.width}×${raw.height} exif $exif → upright ${upright.width}×${upright.height},',
    pxWidth: upright.width,
    pxHeight: upright.height,
  );
  final jpeg = encode ? img.encodeJpg(work, quality: 90) : Uint8List(0);
  lap('encode');
  return PreparedPhoto(jpeg, found.detection, hint: found.hint, raw: found.raw, ranked: found.ranked, log: found.log, ms: ms);
}

/// The detection half of [_prepare] on the upright working copy [work]: the hint mapped onto it, detection on a 560-px
/// copy, refinement at working size. [workJpeg] of the result is empty. Corners in the log are in [pxWidth] ×
/// [pxHeight] pixels (the full photo when known, else the working copy).
PreparedPhoto _findPage(
  img.Image work,
  DetectOptions options,
  Quad? hint,
  double? hintAspect,
  double hintConfidence,
  _Laps lap, {
  String? debugDir,
  required String source,
  int? pxWidth,
  int? pxHeight,
}) {
  final sw = Stopwatch()..start();
  final aspect = work.width / work.height;
  final mapped = hint == null ? null : mapBetweenStreams(Quad.ordered(hint.points), hintAspect ?? aspect, aspect);
  // Detection on a small copy (the detector is tuned for a few hundred pixels), refinement at working size.
  final small = work.width >= work.height ? shrinkAverage(work, width: 560) : shrinkAverage(work, height: 560);
  final gray = _luma(small);
  final rgbSmall = small.numChannels >= 3 && !small.hasPalette && small.format == img.Format.uint8 ? small.getBytes(order: img.ChannelOrder.rgb) : null;
  final chroma = rgbSmall == null ? null : chromaFromRgb(rgbSmall, small.width, small.height);
  final chroma2 = rgbSmall == null ? null : chroma2FromRgb(rgbSmall, small.width, small.height);
  final result = detectCandidates(gray, small.width, small.height, options: options, hint: mapped, hintConfidence: hintConfidence, chroma: chroma, chroma2: chroma2);
  final found = result.best;
  lap('detect');
  final tDetect = sw.elapsedMilliseconds;
  final workRgb = found != null && work.numChannels >= 3 && !work.hasPalette && work.format == img.Format.uint8 ? work.getBytes(order: img.ChannelOrder.rgb) : null;
  final workChroma = workRgb == null ? null : chromaFromRgb(workRgb, work.width, work.height);
  final workChroma2 = workRgb == null ? null : chroma2FromRgb(workRgb, work.width, work.height);
  final outline = found == null
      ? null
      : refineOutline(_luma(work), work.width, work.height, Quad.ordered(found.quad.points), options: options, chroma: workChroma, chroma2: workChroma2);
  final refined = outline == null ? null : found!.withOutline(outline.quad, outline.bend);
  final tRefine = sw.elapsedMilliseconds - tDetect;
  lap('refine');
  if (debugDir != null) _writeDetectionDebug(debugDir, small, gray, chroma, chroma2, result, found, mapped);
  final pw = pxWidth ?? work.width, ph = pxHeight ?? work.height;
  String px(Quad? q) => q == null ? '-' : q.points.map((p) => '(${(p.x * (pw - 1)).round()},${(p.y * (ph - 1)).round()})').join(' ');
  final log =
      '$source work ${work.width}×${work.height}, detect ${small.width}×${small.height}\n'
      'live ${hint ?? '-'} conf ${hintConfidence.toStringAsFixed(2)} (frame aspect ${hintAspect?.toStringAsFixed(3) ?? '-'}) → photo $mapped\n'
      'candidates ${result.candidates}, ${result.timing}; top:\n'
      '${result.ranked.take(3).map((d) => '  ${d.source} ${d.confidence.toStringAsFixed(3)} ${d.quad} [${d.termsLine}]').join('\n')}\n'
      'detected ${found?.quad ?? '-'} score ${found?.confidence.toStringAsFixed(2) ?? '-'} (min ${options.minScore})\n'
      'refined ${refined?.quad ?? '-'} = full-res px ${px(refined?.quad)}, sides bend ${refined?.bend == null ? 'no' : 'max ${(refined!.bend!.map((v) => v.abs()).reduce(math.max) * 100).toStringAsFixed(1)} %'}\n'
      'ms: detect $tDetect, refine $tRefine';
  return PreparedPhoto(Uint8List(0), refined, hint: mapped, raw: found?.quad, ranked: result.ranked, log: log, ms: lap.out ?? const {});
}

/// 03_segmentation.png (flattened luma | edges | paperness | Otsu, side by side) and 04_detected_quad.png (the
/// top-3 candidates red/orange/yellow, the chosen one green, the live hint blue) on the detection-size copy.
void _writeDetectionDebug(String dir, img.Image small, Uint8List gray, Uint8List? chroma, Uint8List? chroma2, DetectResult result, Detection? found, Quad? hint) {
  try {
    Directory(dir).createSync(recursive: true);
    final w = small.width, h = small.height;
    final maps = detectionMaps(gray, w, h, chroma: chroma, chroma2: chroma2);
    final seg = img.Image(width: w * 4, height: h, numChannels: 3);
    for (var y = 0; y < h; y++) {
      for (var x = 0; x < w; x++) {
        final i = y * w + x;
        for (final (k, v) in [maps.flat[i], maps.edge[i] * 255, maps.paper[i], maps.segmentation[i]].indexed) {
          seg.setPixelRgb(x + k * w, y, v, v, v);
        }
      }
    }
    File('$dir/03_segmentation.png').writeAsBytesSync(img.encodePng(seg));
    final view = img.Image.from(small);
    void draw(Quad? q, img.Color c, int t) {
      if (q == null) return;
      final p = [for (final n in q.points) (x: (n.x * (w - 1)).round(), y: (n.y * (h - 1)).round())];
      for (var k = 0; k < 4; k++) {
        img.drawLine(view, x1: p[k].x, y1: p[k].y, x2: p[(k + 1) % 4].x, y2: p[(k + 1) % 4].y, color: c, thickness: t);
      }
    }

    final cols = [img.ColorRgb8(230, 30, 30), img.ColorRgb8(255, 140, 0), img.ColorRgb8(255, 230, 0)];
    for (final (i, d) in result.ranked.take(3).indexed.toList().reversed) {
      draw(d.quad, cols[i], 2);
    }
    draw(hint, img.ColorRgb8(40, 120, 255), 2);
    draw(found?.quad, img.ColorRgb8(40, 220, 90), 3);
    File('$dir/04_detected_quad.png').writeAsBytesSync(img.encodePng(view));
  } catch (e) {
    developer.log('scan debug images: $e', name: 'scan');
  }
}

/// Where the gutter of a book spread is, 0..1 across the outline: the darkest vertical band (the shadow where the
/// pages meet) between 35 % and 65 % of the width, or the middle when there's no clear shadow.
Future<double> findGutter(Uint8List photo, Quad quad, List<double>? bend) => Isolate.run(() {
  final flat = _warp(decodeUpright(photo), quad, bend, 700);
  final w = flat.width, h = flat.height;
  final l = _luma(flat);
  final cols = List<double>.filled(w, 0);
  for (var x = 0; x < w; x++) {
    var s = 0;
    for (var y = h ~/ 10; y < h * 9 ~/ 10; y++) {
      s += l[y * w + x];
    }
    cols[x] = s / (h * .8);
  }
  final smooth = [for (var x = 0; x < w; x++) cols.sublist(math.max(0, x - 3), math.min(w, x + 4)).reduce((a, b) => a + b) / (math.min(w, x + 4) - math.max(0, x - 3))];
  final lo = (w * .35).round(), hi = (w * .65).round();
  var best = lo;
  for (var x = lo; x < hi; x++) {
    if (smooth[x] < smooth[best]) best = x;
  }
  final around = [...smooth.sublist(lo, hi)]..sort();
  return around[around.length ~/ 2] - smooth[best] >= 12 ? best / (w - 1) : .5;
});

/// Full pipeline: four-point perspective warp → rotate → cleanup → filter → adjustments → JPEG.
Future<({Uint8List jpeg, int width, int height})> processScan(Uint8List original, ScanEdit e, {int maxLongEdge = 2339, int quality = 85}) =>
    Isolate.run(() => _process(original, e, maxLongEdge, quality));

/// [processScan] of the photo at [path], decoded natively when Android can ([decodeScanNative], long edge ≤
/// [decodeEdge], 0 = full size), else in Dart as before (round 15).
Future<({Uint8List jpeg, int width, int height})> processScanFile(String path, ScanEdit e, {int maxLongEdge = 2339, int quality = 85, int decodeEdge = 0}) async {
  final native = await decodeScanNative(path, maxEdge: decodeEdge);
  if (native == null) return processScan(await File(path).readAsBytes(), e, maxLongEdge: maxLongEdge, quality: quality);
  return Isolate.run(() {
    final im = finishPage(warpUpright(rgbImageOf(native), e, maxLongEdge), e);
    return (jpeg: img.encodeJpg(im, quality: quality), width: im.width, height: im.height);
  });
}

/// [processScanUnlessBlank] of the photo at [path], decoded as in [processScanFile].
Future<({Uint8List jpeg, int width, int height})?> processScanFileUnlessBlank(String path, ScanEdit e, bool Function(img.Image page) blank, {int maxLongEdge = 2339, int quality = 85, int decodeEdge = 0}) async {
  final native = await decodeScanNative(path, maxEdge: decodeEdge);
  if (native == null) return processScanUnlessBlank(await File(path).readAsBytes(), e, blank, maxLongEdge: maxLongEdge, quality: quality);
  return Isolate.run(() {
    final im = finishPage(warpUpright(rgbImageOf(native), e, maxLongEdge), e);
    return blank(im) ? null : (jpeg: img.encodeJpg(im, quality: quality), width: im.width, height: im.height);
  });
}

/// [processScan] for an export that drops empty pages (batch and double-sided scans): null when [blank] says the
/// processed page is empty, judged on the page in memory before it is encoded (the export used to encode it, then
/// decode the JPEG again to judge it: ≈ 0.4 s a page at 200 DPI, round 8 #33). [blank] must be a top-level
/// function (it runs in the processing isolate).
Future<({Uint8List jpeg, int width, int height})?> processScanUnlessBlank(Uint8List original, ScanEdit e, bool Function(img.Image page) blank, {int maxLongEdge = 2339, int quality = 85}) =>
    Isolate.run(() {
      final im = finishPage(warpPage(original, e, maxLongEdge), e);
      return blank(im) ? null : (jpeg: img.encodeJpg(im, quality: quality), width: im.width, height: im.height);
    });

/// Debug builds only: one page's stages in [dir] (01 original, 02 upright, 03 detected quad, 05 warped,
/// 06 illumination corrected, 07 final), to see exactly where a scan goes wrong. Quads on 03: yellow = live
/// outline, red = detector, green = corners used.
Future<void> writeScanDebugImages(String dir, Uint8List original, Uint8List work, ScanEdit edit, {Quad? hint, Quad? raw}) => Isolate.run(() {
  Directory(dir).createSync(recursive: true);
  File('$dir/01_original.jpg').writeAsBytesSync(original);
  File('$dir/02_upright.jpg').writeAsBytesSync(work);
  final im = img.decodeJpg(work)!;
  void draw(Quad? q, img.Color c) {
    if (q == null) return;
    final p = [for (final n in q.points) (x: (n.x * (im.width - 1)).round(), y: (n.y * (im.height - 1)).round())];
    for (var k = 0; k < 4; k++) {
      img.drawLine(im, x1: p[k].x, y1: p[k].y, x2: p[(k + 1) % 4].x, y2: p[(k + 1) % 4].y, color: c, thickness: 4);
    }
  }

  draw(hint, img.ColorRgb8(255, 210, 0));
  draw(raw, img.ColorRgb8(230, 30, 30));
  final hm = Homography.of(edit.quad);
  for (var k = 0; k < 4 * 32; k++) {
    // the outline that is used, curved sides included
    NPoint along(int i) {
      final side = i ~/ 32, t = (i % 32) / 32;
      final (u, v) = switch (side) {
        0 => (t, 0.0),
        1 => (1.0, t),
        2 => (1 - t, 1.0),
        _ => (0.0, 1 - t),
      };
      final c = coons(edit.bend, u, v);
      return hm.map(c.x, c.y);
    }

    final a = along(k), b = along((k + 1) % (4 * 32));
    img.drawLine(
      im,
      x1: (a.x * (im.width - 1)).round(),
      y1: (a.y * (im.height - 1)).round(),
      x2: (b.x * (im.width - 1)).round(),
      y2: (b.y * (im.height - 1)).round(),
      color: img.ColorRgb8(40, 220, 90),
      thickness: 4,
    );
  }
  File('$dir/03_detected_quad.jpg').writeAsBytesSync(img.encodeJpg(im, quality: 85));
  // Processing stages (PNG, lossless, 1600 px): the warped page as photographed, after the illumination stage
  // alone, and the final page with the chosen filter.
  final warped = warpPage(work, edit, 1600);
  File('$dir/05_warped.png').writeAsBytesSync(img.encodePng(warped));
  final lit = img.Image.from(warped);
  _flatten(lit, local: edit.cleanup);
  File('$dir/06_illumination_corrected.png').writeAsBytesSync(img.encodePng(lit));
  File('$dir/07_final.png').writeAsBytesSync(img.encodePng(finishPage(img.Image.from(warped), edit)));
});

({Uint8List jpeg, int width, int height}) _process(Uint8List original, ScanEdit e, int maxLongEdge, int quality) {
  final im = finishPage(warpPage(original, e, maxLongEdge), e);
  return (jpeg: img.encodeJpg(im, quality: quality), width: im.width, height: im.height);
}

/// The page as photographed: decoded, upright, warped by [e]'s outline, removed objects filled in ([ScanEdit.erase])
/// and turned, before any enhancement (8-bit RGB, or 1-channel for a grey photo). Long edge ≤ [maxLongEdge].
/// [timings] (profiling, scan_perf_test) gets the ms of each stage.
img.Image warpPage(Uint8List original, ScanEdit e, int maxLongEdge, {Map<String, int>? timings}) {
  final lap = _Laps(timings);
  final im = decodeUpright(original);
  lap('decode');
  return _warpUpright(im, e, maxLongEdge, lap);
}

/// [warpPage] of a photo already decoded and upright (round 15: [decodeScanNative]).
img.Image warpUpright(img.Image upright, ScanEdit e, int maxLongEdge) => _warpUpright(upright, e, maxLongEdge, _Laps(null));

img.Image _warpUpright(img.Image im, ScanEdit e, int maxLongEdge, _Laps lap) {
  // 8-bit RGB from here on (gallery PNGs can be RGBA, 16-bit or palette).
  if (im.numChannels == 4 || im.hasPalette || im.format != img.Format.uint8) im = im.convert(format: img.Format.uint8, numChannels: 3);
  im = _warp(im, e.quad, e.bend, maxLongEdge, lap);
  if (e.erase != null) {
    _erase(im, e.erase!);
    lap('erase');
  }
  if (e.turns % 4 != 0) im = img.copyRotate(im, angle: 90 * (e.turns % 4));
  lap('rotate');
  return im;
}

/// QA diagnostics of one page (round 11 #29; QA / debug builds only): the profile AUTO picks and why, the corners,
/// the processing time and the colour before / after (mean saturation, highlight clipping) on a 900-px copy, off
/// the UI thread. [confidence] is the detector's, when the outline came from detection.
Future<String> scanDiagnostics(Uint8List photo, ScanEdit e, {double? confidence}) => Isolate.run(() {
  final sw = Stopwatch()..start();
  final warped = warpPage(photo, e, 900);
  final tWarp = sw.elapsedMilliseconds;
  final guess = classifyScan(_thumb(warped));
  final before = colourStats(warped);
  final filter = effectiveFilter(warped, e.filter);
  final after = colourStats(finishPage(img.Image.from(warped), e));
  final tFinish = sw.elapsedMilliseconds - tWarp;
  String pc(double v) => '${(100 * v).toStringAsFixed(1)} %';
  return [
    'Detection mode = ${guess.profile == ScanProfile.object ? 'Colored planar object' : 'Document'} (${guess.profile.name}: paper ${pc(guess.paperShare)}, coloured ${pc(guess.colouredShare)})',
    'Confidence = ${confidence == null ? 'manual / none' : confidence.toStringAsFixed(2)}',
    'Chosen profile = ${filter.name}${e.filter == ScanFilter.enhanced ? ' (AUTO)' : ' (manual)'}',
    'Corners = ${e.quad.points.map((p) => '(${p.x.toStringAsFixed(3)}, ${p.y.toStringAsFixed(3)})').join(' ')}',
    'Processing time = warp $tWarp ms + filter $tFinish ms (900 px)',
    'Mean saturation before/after = ${before.saturation.toStringAsFixed(2)} / ${after.saturation.toStringAsFixed(2)}',
    'Highlight clipping before/after = ${pc(before.clipped)} / ${pc(after.clipped)}',
  ].join('\n');
});

/// Stage timer for [warpPage] / [finishPage]: each call adds the ms since the previous one under its name.
class _Laps {
  _Laps(this.out);
  final Map<String, int>? out;
  final _sw = Stopwatch()..start();
  void call(String stage) {
    if (out == null) return;
    out![stage] = (out![stage] ?? 0) + _sw.elapsedMilliseconds;
    _sw.reset();
  }
}

/// The filter [finishPage] really applies: AUTO ([ScanFilter.enhanced]) becomes the profile [autoProfile] picks on
/// the warped page — paper → Document, colour document → Color, coloured planar object → Object; every other filter
/// is itself.
ScanFilter effectiveFilter(img.Image warped, ScanFilter f) => f != ScanFilter.enhanced
    ? f
    : switch (autoProfile(warped)) {
        ScanProfile.paper => ScanFilter.document,
        ScanProfile.colorDocument => ScanFilter.color,
        ScanProfile.object => ScanFilter.object,
      };

/// [classifyScan] on a 128-px area-averaged copy of the warped page: the 1200-px review preview and the full-size
/// export classify (nearly) the same pixels, so they pick the same profile.
// ponytail: stateless; a page right at a class boundary could still flip between preview and export. Store the
// resolved profile in ScanEdit if that is ever seen.
ScanProfile autoProfile(img.Image warped) => classifyScan(_thumb(warped)).profile;

img.Image _thumb(img.Image im) {
  final long = math.max(im.width, im.height);
  if (long <= 128) return im;
  return im.width >= im.height ? shrinkAverage(im, width: 128) : shrinkAverage(im, height: 128);
}

/// Illumination → filter → text sharpening → brightness / contrast on a warped page ([warpPage]), in place. AUTO is
/// resolved first ([effectiveFilter]); the Object profile skips the illumination stage (it estimates paper).
img.Image finishPage(img.Image im, ScanEdit e, {Map<String, int>? timings}) {
  final lap = _Laps(timings);
  final filter = effectiveFilter(im, e.filter);
  lap('classify');
  final noise = filter == ScanFilter.original || filter == ScanFilter.object ? null : _flatten(im, local: e.cleanup);
  lap('cleanup');
  var amount = 0.0; // text sharpening
  switch (filter) {
    case ScanFilter.original:
      break;
    case ScanFilter.enhanced: // resolved by effectiveFilter
    case ScanFilter.color:
      // Colour document, faithful: half the measured black lift is removed (the rest may be the ink's own grey).
      _tone(im, black: _blackPoint(im) ~/ 2);
      amount = .6;
    case ScanFilter.document:
      _tone(im, black: _blackPoint(im), saturation: 1.1, ink: true);
      amount = 1;
    case ScanFilter.object:
      _objectTone(im);
      _localContrast(im, .15, 10);
      amount = .3;
    case ScanFilter.grayscale:
      im = img.grayscale(im);
      _autoLevels(im);
      amount = 1;
    case ScanFilter.bw:
      im = img.grayscale(im);
      _adaptiveThreshold(im);
  }
  lap('filter');
  if (e.sharpen && e.sharpenable) _sharpenText(im, noise, amount);
  lap('sharpen');
  if (filter != ScanFilter.original) _cleanBounds(im);
  lap('bounds');
  // Last, so the review preview can show it live as a colour matrix ([ScanEdit.toneMatrix]) over a page processed
  // without it. (The sharpening is clamped to each pixel's neighbourhood, which a monotonic tone map keeps.)
  _toneAdjust(im, e.brightness, e.contrast);
  lap('tone');
  return im;
}

/// Brightness then contrast about mid-grey, per channel (package:image's adjustColor formula, as one 256-entry
/// lookup instead of a Color object per pixel): v → v·(1 + [brightness])·[contrast] + 127.5·(1 − [contrast]).
void _toneAdjust(img.Image im, double brightness, double contrast) {
  if (brightness == 0 && contrast == 1) return;
  final ch = im.numChannels.clamp(1, 3);
  final bytes = im.getBytes(order: ch == 1 ? img.ChannelOrder.red : img.ChannelOrder.rgb);
  final s = (1 + brightness) * contrast, o = 127.5 * (1 - contrast);
  final lut = Uint8List.fromList([for (var v = 0; v < 256; v++) (v * s + o).round().clamp(0, 255)]);
  for (var i = 0; i < bytes.length; i++) {
    bytes[i] = lut[bytes[i]];
  }
  _writeBack(im, bytes, ch);
}

/// Four-point perspective transform (homography), following curved sides when the page isn't flat ([coons]): the
/// outline becomes the whole output image, so nothing outside the page is kept. Output proportions are the page's
/// real ones ([pageAspect], snapped to A4 / Letter / Legal / ID-1 when close; the longest top/bottom side ×
/// longest left/right side when no estimate), at the resolution of the longest side, capped at [maxLongEdge].
/// A small inset (0.2 % of the short side, 2–6 px) drops the seam where paper meets background, [_trimEdges]
/// removes any strip of background that is left, and [whitenEdgeGaps] paints thin leftovers at the border white.
img.Image _warp(img.Image im, Quad q, List<double>? bend, int maxLongEdge, [_Laps? lap]) {
  var out = im;
  if (q.maxCornerDistance(Quad.full) >= .002 || bend != null) {
    final ch = im.numChannels.clamp(1, 3);
    final c = [for (final n in q.points) (x: n.x * (im.width - 1), y: n.y * (im.height - 1))];
    double d(int i, int j) => math.sqrt(math.pow(c[i].x - c[j].x, 2) + math.pow(c[i].y - c[j].y, 2));
    final sidesW = math.max(d(0, 1), d(3, 2)), sidesH = math.max(d(0, 3), d(1, 2));
    // Tilt shortens the sides leaning away from the camera (a 40° tilt made A4 come out almost square).
    final byPerspective = pageAspect(q, im.width, im.height);
    var ratio = byPerspective == null ? sidesW / sidesH : byPerspective.clamp(sidesW / sidesH / 1.8, sidesW / sidesH * 1.8);
    // A sheet of paper or a card: its exact proportions, the nearest within 3.5 %, or within 6 % when the photo
    // can't tell the lens and some plausible lens gives exactly them ([pageAspectRange]; posters seen through the
    // emulator's 0.8 zoom, a 21 mm-equivalent lens, came out 4.4 % off A4 with the 26 mm guess).
    final reach = byPerspective == null ? null : pageAspectRange(q, im.width, im.height);
    double? paperRatio;
    for (final paper in const [210 / 297, 8.5 / 11, 8.5 / 14, 53.98 / 85.6]) {
      for (final r in [paper, 1 / paper]) {
        final off = (ratio / r - 1).abs();
        final fits = off < .035 || (reach != null && off < .06 && r >= reach.$1 && r <= reach.$2);
        if (fits && (paperRatio == null || off < (ratio / paperRatio - 1).abs())) paperRatio = r;
      }
    }
    if (paperRatio != null) ratio = paperRatio;
    final ow = math.max(sidesW, sidesH * ratio), oh = ow / ratio;
    final s = math.min(1.0, maxLongEdge / math.max(ow, oh));
    final w = math.max(16, (ow * s).round()), h = math.max(16, (oh * s).round());
    final t = (math.min(w, h) * .002).round().clamp(2, 6);
    // Minifying by more than 1.5× with point samples aliases halftones and fine text: the source is first shrunk
    // by area averaging to ≈ 1.3× the output, which bilinear then filters properly. The outline is normalised, so
    // the homography is the same on the smaller photo.
    final minify = math.max(sidesW / w, sidesH / h);
    final photo = minify > 1.5
        ? shrinkAverage(im, width: math.max(16, (im.width * 1.3 / minify).round()), height: math.max(16, (im.height * 1.3 / minify).round()))
        : im;
    lap?.call('minify');
    final sw = photo.width, sh = photo.height;
    final hm = Homography.of(q);
    final order = ch == 1 ? img.ChannelOrder.red : img.ChannelOrder.rgb;
    final src = photo.getBytes(order: order);
    final dst = Uint8List(w * h * ch);
    var o = 0;
    for (var y = 0; y < h; y++) {
      final r = (y + t) / (h - 1 + 2 * t);
      for (var x = 0; x < w; x++) {
        final u = coons(bend, (x + t) / (w - 1 + 2 * t), r);
        final z = hm.g * u.x + hm.h * u.y + 1;
        final rx = (hm.a * u.x + hm.b * u.y + hm.c) / z * (sw - 1), ry = (hm.d * u.x + hm.e * u.y + hm.f) / z * (sh - 1);
        if (rx < -.5 || ry < -.5 || rx > sw - .5 || ry > sh - .5) {
          // The outline reaches past the photo: nothing was photographed there, so it's blank paper, not a smear
          // of the photo's edge.
          for (var k = 0; k < ch; k++) {
            dst[o++] = 255;
          }
          continue;
        }
        final px = rx.clamp(0.0, sw - 1.0), py = ry.clamp(0.0, sh - 1.0);
        final ix = math.min(px.floor(), sw - 2), iy = math.min(py.floor(), sh - 2);
        final fx = px - ix, fy = py - iy;
        final i00 = (iy * sw + ix) * ch, i10 = i00 + ch, i01 = i00 + sw * ch, i11 = i01 + ch;
        for (var k = 0; k < ch; k++) {
          final top = src[i00 + k] + (src[i10 + k] - src[i00 + k]) * fx;
          final bottom = src[i01 + k] + (src[i11 + k] - src[i01 + k]) * fx;
          dst[o++] = (top + (bottom - top) * fy).round();
        }
      }
    }
    lap?.call('warp');
    final out = whitenEdgeGaps(_trimEdges(img.Image.fromBytes(width: w, height: h, bytes: dst.buffer, numChannels: ch, order: order)));
    lap?.call('edges');
    return out;
  }
  final long = math.max(out.width, out.height);
  if (long > maxLongEdge) {
    out = out.width >= out.height
        ? shrinkAverage(out, width: maxLongEdge)
        : shrinkAverage(out, height: maxLongEdge);
  }
  return out;
}

/// Last safeguard after the warp: removes up to 3 px per side of rows/columns that are clearly not paper: over a
/// third of their pixels far darker (< 0.62×) than the page 5 px further in, but not a feature uniform across the
/// whole row or column (a dark page border, a header bar: that is content). Judging against the pixels just inside
/// rather than the page's paper level keeps shadowed page rows (shadow inside and outside the row alike) and never
/// touches a strip wider than the cap. Geometry does the real work; this only drops the last pixel or two of desk
/// the edge fit missed, and never hides a wrong outline.
img.Image _trimEdges(img.Image im) {
  final w = im.width, h = im.height;
  if (w < 16 || h < 16) return im;
  final l = _luma(im);
  const maxX = 3, maxY = 3, inward = 5;
  bool background(int x0, int y0, int dx, int dy, int n, int ix, int iy) {
    var count = 0;
    for (var i = 0; i < n; i++) {
      final x = x0 + dx * i, y = y0 + dy * i;
      if (l[y * w + x] < .62 * l[(y + iy) * w + x + ix]) count++;
    }
    return count > n / 3 && count < n * .97;
  }

  var top = 0, bottom = 0, left = 0, right = 0;
  while (top < maxY && background(0, top, 1, 0, w, 0, inward)) {
    top++;
  }
  while (bottom < maxY && background(0, h - 1 - bottom, 1, 0, w, 0, -inward)) {
    bottom++;
  }
  while (left < maxX && background(left, 0, 0, 1, h, inward, 0)) {
    left++;
  }
  while (right < maxX && background(w - 1 - right, 0, 0, 1, h, -inward, 0)) {
    right++;
  }
  if (top + bottom + left + right == 0) return im;
  return img.copyCrop(im, x: left, y: top, width: w - left - right, height: h - top - bottom);
}

/// Last cleanup at the page border: desk that still touches the edge after the warp and [_trimEdges] (a sliver at
/// a corner, a partial strip the outline missed by a pixel or two) is painted white. Only pixels far darker (< 0.7×)
/// than the page 5 px further in, connected to the border and within a 3-px band qualify (a shadowed corner is as
/// dark 5 px in: untouched), and nothing is painted when that would cover more than 1.5 % of the page: then the
/// corners are clearly wrong, and a white patch would only hide it (the quality check reports it and the user fixes
/// the corners instead). Debug builds log how many pixels were painted.
img.Image whitenEdgeGaps(img.Image im) {
  final w = im.width, h = im.height;
  if (w < 16 || h < 16) return im;
  final l = _luma(im);
  final centre = <int>[
    for (var y = h ~/ 5; y < h * 4 ~/ 5; y += 4)
      for (var x = w ~/ 5; x < w * 4 ~/ 5; x += 4) l[y * w + x],
  ]..sort();
  final paper = centre[(centre.length * .9).floor()];
  if (paper < 120) return im; // a dark page (or a photo of one): nothing to call "desk"
  const band = 3, inward = 5;
  final mark = Uint8List(w * h);
  final queue = <int>[];
  bool dark(int x, int y) {
    // against the pixel [inward] px away from the nearest border, same row or column
    final ix = x < band ? x + inward : (x >= w - band ? x - inward : x), iy = y < band ? y + inward : (y >= h - band ? y - inward : y);
    return l[y * w + x] < .7 * l[iy * w + ix];
  }

  void seed(int x, int y) {
    final i = y * w + x;
    if (mark[i] == 0 && dark(x, y)) {
      mark[i] = 1;
      queue.add(i);
    }
  }

  // A side whose whole border line is dark is a page feature (a coloured strip, a dark border), not desk: its band
  // is left alone (no seeds, no flood into it).
  final feature = List<bool>.filled(4, false); // top, bottom, left, right
  for (final (side, vertical, k) in [(0, false, 0), (1, false, h - 1), (2, true, 0), (3, true, w - 1)]) {
    final n = vertical ? h : w;
    var count = 0;
    for (var i = 0; i < n; i++) {
      if (vertical ? dark(k, i) : dark(i, k)) count++;
    }
    feature[side] = count >= n * .97;
  }
  bool protected(int x, int y) => (feature[0] && y < band) || (feature[1] && y >= h - band) || (feature[2] && x < band) || (feature[3] && x >= w - band);
  for (var x = 0; x < w; x++) {
    for (final y in [0, h - 1]) {
      if (!protected(x, y)) seed(x, y);
    }
  }
  for (var y = 1; y < h - 1; y++) {
    for (final x in [0, w - 1]) {
      if (!protected(x, y)) seed(x, y);
    }
  }
  for (var head = 0; head < queue.length; head++) {
    if (queue.length > w * h * .015) return im; // too much: wrong corners, don't hide them
    final i = queue[head], x = i % w, y = i ~/ w;
    for (final (nx, ny) in [(x - 1, y), (x + 1, y), (x, y - 1), (x, y + 1)]) {
      if (nx < 0 || ny < 0 || nx >= w || ny >= h) continue;
      if (math.min(math.min(nx, ny), math.min(w - 1 - nx, h - 1 - ny)) >= band || protected(nx, ny)) continue;
      seed(nx, ny);
    }
  }
  if (queue.isEmpty) return im;
  assert(() {
    developer.log('whitenEdgeGaps: ${queue.length} px of border painted white ($w×$h)', name: 'scan');
    return true;
  }());
  final ch = im.numChannels.clamp(1, 3);
  final order = ch == 1 ? img.ChannelOrder.red : img.ChannelOrder.rgb;
  final bytes = im.getBytes(order: order);
  for (final i in queue) {
    for (var c = 0; c < ch; c++) {
      bytes[i * ch + c] = 255;
    }
  }
  _writeBack(im, bytes, ch);
  return im;
}

/// The illumination stage alone ([_flatten], local), in place: paper ≈ 245 and neutral, shadows and lamp gradients
/// gone, content keeps its colour. The object detector (scan_objects.dart) judges what is paper on this.
void flattenIllumination(img.Image im) => _flatten(im, local: true);

/// Fills the cells of [m] in the warped page [im] (round 8 #29: a finger, pen or clip the user chose to remove) with
/// the paper around them: per channel, the mean of the known paper pixels in a box around each hole pixel, the box
/// growing (1, 2, 4 … px) until 30 % of it is known paper, so the fill follows shading and paper tint. Known = not in
/// the hole and no darker than the region's paper (90th percentile) − 40: text next to the object is not smeared in.
/// Only the hole changes. What the object hid (text under a pen) is not recovered: it is paper afterwards.
// ponytail: one paper threshold for the whole region; a hole half in deep shadow takes the lit paper's tone in
// Original (the filters even it out). Use a local threshold if that shows on real photos.
void _erase(img.Image im, EraseMask m) {
  final w = im.width, h = im.height, ch = im.numChannels.clamp(1, 3);
  final cx = Int32List(w);
  for (var x = 0; x < w; x++) {
    cx[x] = math.min(m.width - 1, (x + .5) * m.width ~/ w);
  }
  final hole = Uint8List(w * h);
  var x0 = w, y0 = h, x1 = -1, y1 = -1;
  for (var y = 0; y < h; y++) {
    final row = math.min(m.height - 1, (y + .5) * m.height ~/ h) * m.width;
    for (var x = 0; x < w; x++) {
      if (m.cells[row + cx[x]] == 0) continue;
      hole[y * w + x] = 1;
      x0 = math.min(x0, x);
      x1 = math.max(x1, x);
      y0 = math.min(y0, y);
      y1 = math.max(y1, y);
    }
  }
  if (x1 < 0) return;
  // The hole's box grown by half its size: the paper around it.
  final pad = math.max(x1 - x0, y1 - y0) ~/ 2 + 8;
  final rx = math.max(0, x0 - pad), ry = math.max(0, y0 - pad), rw = math.min(w, x1 + pad + 1) - rx, rh = math.min(h, y1 + pad + 1) - ry;
  final bytes = im.getBytes(order: ch == 1 ? img.ChannelOrder.red : img.ChannelOrder.rgb);
  final n = rw * rh;
  final lum = Uint8List(n), inHole = Uint8List(n);
  final hist = Int32List(256);
  var outside = 0, left = 0;
  for (var y = 0; y < rh; y++) {
    for (var x = 0; x < rw; x++) {
      final p = y * rw + x, i = (y + ry) * w + x + rx, o = i * ch;
      lum[p] = ch == 1 ? bytes[o] : (bytes[o] * 299 + bytes[o + 1] * 587 + bytes[o + 2] * 114) ~/ 1000;
      inHole[p] = hole[i];
      if (hole[i] == 0) {
        hist[lum[p]]++;
        outside++;
      } else {
        left++;
      }
    }
  }
  var acc = 0, paper = 255;
  for (var v = 0; v < 256; v++) {
    acc += hist[v];
    if (acc >= outside * .9) {
      paper = v;
      break;
    }
  }
  // Known paper (weight 1) and its values, per channel.
  final known = Float64List(n), vals = [for (var c = 0; c < ch; c++) Float64List(n)];
  final mean = List<double>.filled(ch, 0);
  var nk = 0;
  for (var p = 0; p < n; p++) {
    if (inHole[p] != 0 || lum[p] < paper - 40) continue;
    known[p] = 1;
    nk++;
    final o = (((p ~/ rw) + ry) * w + (p % rw) + rx) * ch;
    for (var c = 0; c < ch; c++) {
      vals[c][p] = bytes[o + c].toDouble();
      mean[c] += bytes[o + c];
    }
  }
  final out = [for (var c = 0; c < ch; c++) Float64List(n)];
  final done = Uint8List(n);
  for (var r = 1; left > 0 && r < 2 * math.max(rw, rh); r *= 2) {
    final kw = _boxSum(known, rw, rh, r), kv = [for (var c = 0; c < ch; c++) _boxSum(vals[c], rw, rh, r)];
    for (var p = 0; p < n; p++) {
      if (inHole[p] == 0 || done[p] != 0) continue;
      final x = p % rw, y = p ~/ rw;
      final area = (math.min(x + r, rw - 1) - math.max(x - r, 0) + 1) * (math.min(y + r, rh - 1) - math.max(y - r, 0) + 1);
      if (kw[p] < .3 * area) continue;
      for (var c = 0; c < ch; c++) {
        out[c][p] = kv[c][p] / kw[p];
      }
      done[p] = 1;
      left--;
    }
  }
  for (var p = 0; p < n; p++) {
    if (inHole[p] == 0) continue;
    final o = (((p ~/ rw) + ry) * w + (p % rw) + rx) * ch;
    for (var c = 0; c < ch; c++) {
      // Nothing known within reach (the hole covers the whole region): the region's mean paper colour.
      bytes[o + c] = (done[p] != 0 ? out[c][p] : (nk == 0 ? paper : mean[c] / nk)).round().clamp(0, 255);
    }
  }
  _writeBack(im, bytes, ch);
}

/// Sums over the (2r+1)² box around each cell of a [w]×[h] grid, clipped at the edges (running sums: O(1) per cell
/// whatever [r]).
Float64List _boxSum(Float64List a, int w, int h, int r) {
  final t = Float64List(a.length), o = Float64List(a.length);
  for (var y = 0; y < h; y++) {
    final row = y * w;
    var s = 0.0;
    for (var x = 0; x <= math.min(r, w - 1); x++) {
      s += a[row + x];
    }
    for (var x = 0; x < w; x++) {
      t[row + x] = s;
      if (x + r + 1 < w) s += a[row + x + r + 1];
      if (x - r >= 0) s -= a[row + x - r];
    }
  }
  for (var x = 0; x < w; x++) {
    var s = 0.0;
    for (var y = 0; y <= math.min(r, h - 1); y++) {
      s += t[y * w + x];
    }
    for (var y = 0; y < h; y++) {
      o[y * w + x] = s;
      if (y + r + 1 < h) s += t[(y + r + 1) * w + x];
      if (y - r >= 0) s -= t[(y - r) * w + x];
    }
  }
  return o;
}

/// Clean bounds for every filter but Original (round 8 #31). Once the paper is white, the seam where paper met the
/// desk (the optics blur a dark desk 1–2 px into the page) or a sliver of desk the outline missed shows as a grey or
/// black line along the edge; [whitenEdgeGaps] only takes what is far darker than the paper in the photo. Here,
/// pixels connected to the outer 2 px within a band of 0.5 % of the short side (3–10 px), visibly darker than the
/// paper (by more than 12) while the page just inside the band is paper, take the colour of that paper. Content
/// printed up to the edge is dark inside the band too and stays, and so does a wider strip of desk (a wrong outline:
/// the quality check reports it, this does not hide it). A side with a coloured strip all along it (a printed edge
/// band thinner than the band) is left alone.
void _cleanBounds(img.Image im) {
  final w = im.width, h = im.height;
  if (w < 32 || h < 32) return;
  final ch = im.numChannels.clamp(1, 3);
  final bytes = im.getBytes(order: ch == 1 ? img.ChannelOrder.red : img.ChannelOrder.rgb);
  final l = _luma(im);
  final centre = <int>[
    for (var y = h ~/ 5; y < h * 4 ~/ 5; y += 4)
      for (var x = w ~/ 5; x < w * 4 ~/ 5; x += 4) l[y * w + x],
  ]..sort();
  final paper = centre[(centre.length * .9).floor()];
  if (paper < 160) return; // a dark page: no white paper to judge a seam against
  final band = (math.min(w, h) * .005).round().clamp(3, 10), depth = band + 3;
  // The paper pixel a border pixel is judged against (and painted with): [depth] px in from its nearest sides.
  int ref(int x, int y) => (y < band ? depth : (y >= h - band ? h - 1 - depth : y)) * w + (x < band ? depth : (x >= w - band ? w - 1 - depth : x));
  bool seam(int x, int y) => l[y * w + x] < paper - 12 && l[ref(x, y)] >= paper - 20;
  // Top, bottom, left, right: a coloured strip printed along the edge (coloured dark pixels within the band at 90 %
  // of the places along the side). Grey and B&W pages have no colour to tell such a strip from a seam.
  final keep = List<bool>.filled(4, false);
  if (ch == 3) {
    for (final (side, vertical, k, dk) in [(0, false, 0, 1), (1, false, h - 1, -1), (2, true, 0, 1), (3, true, w - 1, -1)]) {
      final n = vertical ? h : w;
      var coloured = 0;
      for (var i = 0; i < n; i++) {
        for (var d = 0; d < band; d++) {
          final x = vertical ? k + dk * d : i, y = vertical ? i : k + dk * d, o = (y * w + x) * 3;
          final spread = math.max(bytes[o], math.max(bytes[o + 1], bytes[o + 2])) - math.min(bytes[o], math.min(bytes[o + 1], bytes[o + 2]));
          if (spread >= 40 && seam(x, y)) {
            coloured++;
            break;
          }
        }
      }
      keep[side] = coloured >= n * .9;
    }
  }
  bool kept(int x, int y) => (keep[0] && y < band) || (keep[1] && y >= h - band) || (keep[2] && x < band) || (keep[3] && x >= w - band);
  final mark = Uint8List(w * h), queue = <int>[];
  void visit(int x, int y) {
    final i = y * w + x;
    if (mark[i] == 0 && !kept(x, y) && seam(x, y)) {
      mark[i] = 1;
      queue.add(i);
    }
  }

  // Seeds in the outer 2 px (a seam can sit one pixel in, behind a border row [whitenEdgeGaps] already painted).
  for (var k = 0; k < 2; k++) {
    for (var x = 0; x < w; x++) {
      visit(x, k);
      visit(x, h - 1 - k);
    }
    for (var y = 0; y < h; y++) {
      visit(k, y);
      visit(w - 1 - k, y);
    }
  }
  for (var head = 0; head < queue.length; head++) {
    final i = queue[head], x = i % w, y = i ~/ w;
    for (final (nx, ny) in [(x - 1, y), (x + 1, y), (x, y - 1), (x, y + 1)]) {
      if (nx < 0 || ny < 0 || nx >= w || ny >= h || math.min(math.min(nx, ny), math.min(w - 1 - nx, h - 1 - ny)) >= band) continue;
      visit(nx, ny);
    }
  }
  if (queue.isEmpty) return;
  for (final i in queue) {
    final r = ref(i % w, i ~/ w);
    for (var c = 0; c < ch; c++) {
      bytes[i * ch + c] = bytes[r * ch + c];
    }
  }
  _writeBack(im, bytes, ch);
}

/// Width / height of the real page from its perspective outline in a [w]×[h] photo (Zhang & He 2007,
/// "Whiteboard scanning and image enhancement"). The focal length comes from the two vanishing points when both
/// are well defined; otherwise (a page tilted mostly in one direction, the usual case) a typical phone lens is
/// assumed, 0.75 × the long edge (≈26 mm equivalent). The principal point is taken at the image centre. Null when
/// not computable.
double? pageAspect(Quad q, int w, int h) {
  final m = _aspectModel(q, w, h);
  return m == null ? null : _finite(m.at(m.focal ?? .75 * m.long));
}

/// When the outline can't tell the focal length ([pageAspect] then assumes 26 mm), the width / height every
/// plausible phone lens would give: 0.55–1.6 × the long edge (a 19 mm-equivalent wide main camera to 2× zoom), as
/// (min, max). Null when the focal length comes from the outline itself, or nothing is computable.
/// ponytail: a flat prior over that range; read EXIF FocalLengthIn35mmFilm to narrow it when a phone writes it.
(double, double)? pageAspectRange(Quad q, int w, int h) {
  final m = _aspectModel(q, w, h);
  if (m == null || m.focal != null) return null;
  final a = _finite(m.at(.55 * m.long)), b = _finite(m.at(1.6 * m.long)); // monotonic in the focal length
  return a == null || b == null ? null : (math.min(a, b), math.max(a, b));
}

double? _finite(double r) => r.isFinite && r > 0 ? r : null;

/// [pageAspect]'s geometry: width / height [at] a focal length, the focal length the outline gives (null when one
/// vanishing point is too weak to tell), and the photo's long edge.
({double Function(double f) at, double? focal, double long})? _aspectModel(Quad q, int w, int h) {
  List<double> m(NPoint p) => [p.x * (w - 1), p.y * (h - 1), 1];
  List<double> cross(List<double> a, List<double> b) => [a[1] * b[2] - a[2] * b[1], a[2] * b[0] - a[0] * b[2], a[0] * b[1] - a[1] * b[0]];
  double dot(List<double> a, List<double> b) => a[0] * b[0] + a[1] * b[1] + a[2] * b[2];
  final m1 = m(q.tl), m2 = m(q.tr), m3 = m(q.bl), m4 = m(q.br);
  final k2 = dot(cross(m1, m4), m3) / dot(cross(m2, m4), m3);
  final k3 = dot(cross(m1, m4), m2) / dot(cross(m3, m4), m2);
  if (!k2.isFinite || !k3.isFinite) return null;
  final n2 = [for (var i = 0; i < 3; i++) k2 * m2[i] - m1[i]]; // along the top side (width)
  final n3 = [for (var i = 0; i < 3; i++) k3 * m3[i] - m1[i]]; // along the left side (height)
  final u0 = (w - 1) / 2, v0 = (h - 1) / 2, long = math.max(w, h).toDouble();
  double? focal;
  final den = n2[2] * n3[2];
  // A nearly parallel pair of sides (|k − 1| small) puts its vanishing point near infinity, where 0.1 % of corner
  // noise moves the estimated focal length by ±40 % (a 40° tilt came out 14.5 % off A4, a coloured page 6.6 %):
  // the focal length is then unobservable ([pageAspectRange]).
  if (den.abs() > 1e-9 && (k2 - 1).abs() > .1 && (k3 - 1).abs() > .1) {
    final f2 = -((n2[0] * n3[0] - (n2[0] * n3[2] + n2[2] * n3[0]) * u0 + n2[2] * n3[2] * u0 * u0) + (n2[1] * n3[1] - (n2[1] * n3[2] + n2[2] * n3[1]) * v0 + n2[2] * n3[2] * v0 * v0)) / den;
    if (f2 > 0 && math.sqrt(f2) > .3 * long && math.sqrt(f2) < 3 * long) focal = math.sqrt(f2);
  }
  double at(double f) {
    double len2(List<double> n) {
      final x = (n[0] - u0 * n[2]) / f, y = (n[1] - v0 * n[2]) / f;
      return x * x + y * y + n[2] * n[2];
    }

    return math.sqrt(len2(n2) / len2(n3));
  }

  return (at: at, focal: focal, long: long);
}

/// Per-channel 1%–99% stretch (removes grey cast, lifts faded ink).
void _autoLevels(img.Image im) {
  final n = im.width * im.height;
  final ch = im.numChannels.clamp(1, 3);
  final bytes = im.getBytes(order: ch == 1 ? img.ChannelOrder.red : img.ChannelOrder.rgb);
  for (var c = 0; c < ch; c++) {
    final hist = List<int>.filled(256, 0);
    for (var i = c; i < bytes.length; i += ch) {
      hist[bytes[i]]++;
    }
    int lo = 0, hi = 255, acc = 0;
    for (var v = 0; v < 256; v++) {
      acc += hist[v];
      if (acc > n * .01) {
        lo = v;
        break;
      }
    }
    acc = 0;
    for (var v = 255; v >= 0; v--) {
      acc += hist[v];
      if (acc > n * .01) {
        hi = v;
        break;
      }
    }
    if (hi - lo < 16) continue;
    final lut = Uint8List(256);
    for (var v = 0; v < 256; v++) {
      lut[v] = (((v - lo) * 255) / (hi - lo)).round().clamp(0, 255);
    }
    for (var i = c; i < bytes.length; i += ch) {
      bytes[i] = lut[bytes[i]];
    }
  }
  _writeBack(im, bytes, ch);
}

/// Per coarse cell of [s] px, how much [_flatten] lifted it: 0 = gain ≤ 1.5× (noise as photographed), 1 = ≤ 2.5×,
/// 2 = more (a deep shadow, its noise lifted with it). The denoise in [_flatten] and [_unsharp] read it.
class _Noise {
  const _Noise(this.cls, this.cw, this.s);
  final Uint8List cls;
  final int cw, s;
  int at(int x, int y) => cls[(y ~/ s) * cw + x ~/ s];
}

/// Illumination correction: every pixel is divided by the paper brightness under it, so shadows, lamp gradients
/// and colour casts go and paper comes out a neutral ≈ 245 while ink, photos and colours keep their tones relative
/// to the paper (Dart port of scratchpad r4_proposal_proto.py). On a grid of [s] = longEdge / 200 px cells:
/// 1. each cell's paper level is the 90th percentile of its luma, closed over 5×5 cells: ink, handwriting, text
///    lines and rules (dips up to 4 cells wide) drop out of the background estimate, big dark blocks (photos, filled
///    boxes, banners) stay dark in it with their exact edges;
/// 2. a text-free slope map on 2-px cells (3×3 max closing: strokes under ~3 px vanish, anything the 90th percentile
///    keeps stays a crisp edge) tells a printed edge (the step within 2–4 px) from a penumbra (spread over > 7 px);
/// 3. paper = the cells reached from the brightest paper (≥ 92 % of its 95th percentile) by region growing through
///    smooth shading (≤ 12 levels per cell) or a penumbra: shadows of any depth are paper, printed content with
///    crisp edges is not;
/// 4. the illumination field is the closing on paper cells, inpainted under content by normalised convolution at
///    growing radii (a photo inside a shadow gets the correction of the paper around it). Per channel, the local
///    tint is followed where it is within 6 % of the page's paper tint (a colour cast), fading to the page's paper
///    tint by 14 % (a coloured area is content and keeps its colour);
/// 5. out = in × 245 / field, bilinear between cells, refined per pixel from the 2-px closing inside ramp cells (a
///    penumbra shorter than a cell); near-paper pixels of cells lifted more than 1.5× get a 3×3 (more than 2.5×:
///    5×5) mean over their near-paper neighbours, since the gain multiplies the noise too.
/// [local] false: the global white balance only (the paper's 95th percentile → 245 neutral), nothing local.
_Noise _flatten(img.Image im, {required bool local}) {
  final w = im.width, h = im.height, ch = im.numChannels.clamp(1, 3);
  final order = ch == 1 ? img.ChannelOrder.red : img.ChannelOrder.rgb;
  final bytes = im.getBytes(order: order);
  final s = math.max(4, (math.max(w, h) / 200).round());
  final cw = (w + s - 1) ~/ s, chh = (h + s - 1) ~/ s, n = cw * chh;
  final w2 = (w + 1) ~/ 2, h2 = (h + 1) ~/ 2;
  // Cell sums per channel on the s grid, luma on the 2-px grid, and per cell the 90th percentile of the luma: the
  // paper level with the ink (up to 90 % of the cell) ignored, without spreading across cells as a max filter would
  // (which shifts a shadow's edge by a cell and leaves a dark band along hard penumbras).
  final sum = Int32List(n * ch), cnt = Int32List(n), sum2 = Int32List(w2 * h2), cnt2 = Int32List(w2 * h2);
  final p90 = Float32List(n), hist = Int32List(cw * 256);
  final col = Int32List(w), col2 = Int32List(w);
  for (var x = 0; x < w; x++) {
    col[x] = x ~/ s;
    col2[x] = x >> 1;
  }
  var i = 0;
  for (var y = 0; y < h; y++) {
    final cy = (y ~/ s) * cw, qy = (y >> 1) * w2;
    for (var x = 0; x < w; x++) {
      final c = cy + col[x], q = qy + col2[x];
      int l;
      if (ch == 1) {
        l = bytes[i++];
        sum[c] += l;
      } else {
        final r = bytes[i++], g = bytes[i++], b = bytes[i++];
        sum[c * 3] += r;
        sum[c * 3 + 1] += g;
        sum[c * 3 + 2] += b;
        l = (r * 299 + g * 587 + b * 114) ~/ 1000;
      }
      cnt[c]++;
      sum2[q] += l;
      cnt2[q]++;
      hist[col[x] * 256 + l]++;
    }
    if (y % s == s - 1 || y == h - 1) {
      for (var cx = 0; cx < cw; cx++) {
        final c = cy + cx, target = cnt[c] * .9;
        var acc = 0, v = 0;
        while (v < 255 && acc + hist[cx * 256 + v] < target) {
          acc += hist[cx * 256 + v];
          v++;
        }
        p90[c] = v.toDouble();
      }
      hist.fillRange(0, hist.length, 0);
    }
  }
  // Closing (5×5 max then 5×5 min) of the cell paper levels: dips up to 4 cells wide (a blurred text line that fills
  // its cells, a rule, a small logo: ≈ 2 % of the page) drop out of the background estimate; wider dark areas keep
  // their exact edges (the min undoes the max's shift), so a hard shadow gets no bright band on its dark side.
  final braw = _extreme(_extreme(p90, cw, chh, 2), cw, chh, 2, min: true);
  Float32List lumaOf(Float32List v) => ch == 1 ? v : Float32List.fromList([for (var p = 0; p < n; p++) v[p * 3] * .299 + v[p * 3 + 1] * .587 + v[p * 3 + 2] * .114]);
  final gc = Float32List(n * ch);
  for (var p = 0; p < n; p++) {
    for (var c = 0; c < ch; c++) {
      gc[p * ch + c] = sum[p * ch + c] / math.max(1, cnt[p]);
    }
  }
  // Closing per channel (3×3 max, blurred): the colour of the paper around each cell, for the tint only.
  final bc = Float32List(n * ch);
  for (var c = 0; c < ch; c++) {
    final closed = _box(_extreme(Float32List.fromList([for (var p = 0; p < n; p++) gc[p * ch + c]]), cw, chh, 1), cw, chh, 1);
    for (var p = 0; p < n; p++) {
      bc[p * ch + c] = closed[p];
    }
  }
  // Slope of the text-free luminance on the 2-px grid: the steepest drop over a 4-px span, in levels per px, each
  // direction averaged over 3 cells across (noise σ6 would otherwise push a 12-px penumbra's measured slope past a
  // crisp edge's), per cell the steepest sub-cell, dilated by one cell so a printed edge guards its neighbours. (A
  // 4-px grid removed strokes up to 8 px that the 90th percentile keeps at s ≤ 8: a thick stroke then looked like a
  // step with no edge, i.e. a penumbra, and was bleached.)
  final g2 = Float32List(w2 * h2);
  for (var q = 0; q < g2.length; q++) {
    g2[q] = sum2[q] / math.max(1, cnt2[q]);
  }
  final c2 = _extreme(g2, w2, h2, 1), ax = Float32List(w2 * h2), ay = Float32List(w2 * h2), e = Float32List(n);
  // Proper closing (max then min) for the per-pixel field in ramp cells: strokes under ~4 px vanish and a ramp keeps
  // its position (the max alone shifts it 2–4 px towards the dark side, which left half the dip in place).
  final cl2 = _extreme(c2, w2, h2, 1, min: true);
  for (var y2 = 0; y2 < h2; y2++) {
    final up = math.max(0, y2 - 1) * w2, dn = math.min(h2 - 1, y2 + 1) * w2, row = y2 * w2;
    for (var x2 = 0; x2 < w2; x2++) {
      ax[row + x2] = (c2[up + x2] + c2[row + x2] + c2[dn + x2]) / 3;
      ay[row + x2] = (c2[row + math.max(0, x2 - 1)] + c2[row + x2] + c2[row + math.min(w2 - 1, x2 + 1)]) / 3;
    }
  }
  for (var y2 = 0; y2 < h2; y2++) {
    final cy = ((y2 * 2) ~/ s) * cw;
    for (var x2 = 0; x2 < w2; x2++) {
      final q = y2 * w2 + x2;
      var sl = x2 + 2 < w2 ? (ax[q + 2] - ax[q]).abs() : 0.0;
      if (y2 + 2 < h2) sl = math.max(sl, (ay[q + 2 * w2] - ay[q]).abs());
      final cell = cy + (x2 * 2) ~/ s;
      if (sl / 4 > e[cell]) e[cell] = sl / 4;
    }
  }
  final edge = _extreme(e, cw, chh, 1);
  // The drop a cell sits in: the range of the paper level over its 3×3 neighbourhood. A penumbra wider than a cell
  // puts only part of its drop into one cell step, while the slope is the whole ramp's: the width test must
  // compare that slope with the whole drop.
  final hi = _extreme(braw, cw, chh, 1), lo = _extreme(braw, cw, chh, 1, min: true);
  // Paper: region growing from the brightest cells (within 8 % of the page's paper: a thick faint stroke at 80 %
  // the 90th percentile keeps must not seed).
  final pLum = _p95(braw);
  final reach = Uint8List(n), queue = Int32List(n);
  var qn = 0;
  for (var p = 0; p < n; p++) {
    if (braw[p] >= .92 * pLum) {
      reach[p] = 1;
      queue[qn++] = p;
    }
  }
  for (var head = 0; head < qn; head++) {
    final m = queue[head], mx = m % cw, my = m ~/ cw;
    for (final nb in [if (mx > 0) m - 1, if (mx + 1 < cw) m + 1, if (my > 0) m - cw, if (my + 1 < chh) m + cw]) {
      if (reach[nb] != 0) continue;
      // A drop spread over more than 7 px (a crisp edge measures 4 px with the 4-px span, a printed edge blurred by
      // the optics ≈ max(4, blur) + 2, a penumbra ≥ 8), or smooth shading: a step ≤ 12 levels, unless it belongs to
      // a crisp drop of 6–30 levels: the edge of a light printed fill. (Those used to pass in two partial cell
      // steps: a pale green or pink box was taken for paper, its tint for a colour cast, and bleached white. The
      // shoulders of a deep penumbra see a crisp slope next door too, but a drop of more than 30.)
      final step = braw[m] - braw[nb], drop = math.max(hi[m] - lo[m], hi[nb] - lo[nb]);
      final crisp = math.max(edge[m], edge[nb]) * 7 >= drop;
      if (!crisp || (step <= 12 && (drop < 6 || drop > 30))) {
        reach[nb] = 1;
        queue[qn++] = nb;
      }
    }
  }
  // Hard weights: a softened mask would let a one-cell stroke (a thick faint line the 90th percentile keeps) count
  // as half-known paper and be bleached to white.
  final wgt = Float32List.fromList([for (var p = 0; p < n; p++) reach[p].toDouble()]);
  // The page's paper colour (95th percentile over paper cells) as a tint relative to its luma.
  final paper = [
    for (var c = 0; c < ch; c++)
      _p95(
        Float32List.fromList([
          for (var p = 0; p < n; p++)
            if (reach[p] != 0) bc[p * ch + c],
        ]),
      ),
  ];
  final paperLum = ch == 1 ? paper[0] : paper[0] * .299 + paper[1] * .587 + paper[2] * .114;
  // Round 11 #23: the "paper" found on a coloured surface (a carton, a coloured card) is the surface's own colour,
  // not a white lit by a coloured lamp: dividing its tint out and pushing its luma to 245 whitened it (kraft box
  // saturation 0.68 → 0.15). A clearly coloured paper (saturation > 0.25) keeps its tint and only has its light
  // evened out, its brightest channel taken to 235 instead of its luma to 245 (no channel driven into clipping).
  final pMax = paper.reduce(math.max), pMin = paper.reduce(math.min);
  final colouredPaper = ch == 3 && pMax > 16 && (pMax - pMin) / pMax > .25;
  final target = colouredPaper ? 235 * paperLum / pMax : 245.0;
  final pt = [for (var c = 0; c < ch; c++) colouredPaper ? 1.0 : math.max(paper[c], 1) / math.max(paperLum, 1)];
  final field = _inpaint(braw, wgt, cw, chh, pLum);
  final tf = <Float32List>[];
  if (ch == 3 && !colouredPaper) {
    final bl = lumaOf(bc), tint = [for (var c = 0; c < 3; c++) Float32List(n)];
    for (var p = 0; p < n; p++) {
      var dev = 0.0;
      for (var c = 0; c < 3; c++) {
        dev = math.max(dev, (bc[p * 3 + c] / math.max(bl[p], 1) / pt[c] - 1).abs());
      }
      final wc = ((.14 - dev) / .08).clamp(0.0, 1.0);
      for (var c = 0; c < 3; c++) {
        tint[c][p] = wc * bc[p * 3 + c] / math.max(bl[p], 1) + (1 - wc) * pt[c];
      }
    }
    for (var c = 0; c < 3; c++) {
      tf.add(_inpaint(tint[c], wgt, cw, chh, pt[c]));
    }
  }
  final gain = Float32List(n * ch), cls = Uint8List(n), fl = Float32List(n), ramp = Float32List(n);
  for (var p = 0; p < n; p++) {
    final lum = math.max(local ? field[p] : pLum, 16.0), g = target / lum;
    fl[p] = lum;
    cls[p] = g > 2.5 ? 2 : (g > 1.5 ? 1 : 0);
    for (var c = 0; c < ch; c++) {
      gain[p * ch + c] = ch == 1 || colouredPaper ? g : target / math.max(lum * (local ? tf[c][p] : pt[c]), 16);
    }
    // A ramp cell: paper whose paper neighbours differ by more than 12 levels (a penumbra, a contact shadow). The
    // cell field cannot follow a ramp shorter than a cell (a dark band stayed along hard penumbras, black in B&W), so
    // in these cells the field is refined per pixel from the 2-px closing. Not next to content: there the closing
    // follows the block and would bleach its rim.
    if (local && reach[p] != 0) {
      final px = p % cw, py = p ~/ cw;
      for (final q in [if (px > 0) p - 1, if (px + 1 < cw) p + 1, if (py > 0) p - cw, if (py + 1 < chh) p + cw]) {
        if (reach[q] != 0 && (braw[p] - braw[q]).abs() > 12) ramp[p] = 1;
      }
    }
  }
  // Per pixel: bilinear between cell centres.
  final x0s = Int32List(w), x1s = Int32List(w), txs = Float32List(w);
  for (var x = 0; x < w; x++) {
    final fx = ((x + .5) / s - .5).clamp(0.0, cw - 1.0);
    x0s[x] = fx.floor();
    x1s[x] = math.min(x0s[x] + 1, cw - 1);
    txs[x] = fx - x0s[x];
  }
  i = 0;
  for (var y = 0; y < h; y++) {
    final fy = ((y + .5) / s - .5).clamp(0.0, chh - 1.0);
    final y0 = fy.floor(), y1 = math.min(y0 + 1, chh - 1), ty = fy - y0;
    final row2 = (y >> 1) * w2;
    for (var x = 0; x < w; x++) {
      final ia = y0 * cw + x0s[x], ib = y0 * cw + x1s[x], ic = y1 * cw + x0s[x], id = y1 * cw + x1s[x], tx = txs[x];
      final wa = (1 - tx) * (1 - ty), wb = tx * (1 - ty), wc = (1 - tx) * ty, wd = tx * ty;
      var refine = 1.0;
      if (ramp[ia] + ramp[ib] + ramp[ic] + ramp[id] > 0) {
        // the field as the pixel's own closed luminance says, within ±50 % of the cell field
        final rt = ramp[ia] * wa + ramp[ib] * wb + ramp[ic] * wc + ramp[id] * wd;
        final ref = (cl2[row2 + (x >> 1)] / math.max(fl[ia] * wa + fl[ib] * wb + fl[ic] * wc + fl[id] * wd, 16)).clamp(.5, 1.5);
        refine = 1 - rt + rt / ref;
      }
      if (ch == 1) {
        final g = gain[ia] * wa + gain[ib] * wb + gain[ic] * wc + gain[id] * wd;
        bytes[i] = (bytes[i] * g * refine).round().clamp(0, 255);
        i++;
      } else {
        double at(int c) => bytes[i + c] * (gain[ia * 3 + c] * wa + gain[ib * 3 + c] * wb + gain[ic * 3 + c] * wc + gain[id * 3 + c] * wd) * refine;
        _putFitted(bytes, i, at(0), at(1), at(2), keepSaturation: true);
        i += 3;
      }
    }
  }
  // Denoise where the gain lifted the noise: near-paper pixels only, averaged with near-paper neighbours only, so
  // ink edges don't bleed into the paper.
  if (cls.any((v) => v != 0)) {
    final src = Uint8List.fromList(bytes);
    bool paperAt(int j) {
      for (var c = 0; c < ch; c++) {
        if ((src[j + c] - 245).abs() >= 25) return false;
      }
      return true;
    }

    for (var y = 0; y < h; y++) {
      final cy = (y ~/ s) * cw;
      for (var x = 0; x < w; x++) {
        final r = cls[cy + col[x]];
        if (r == 0) continue;
        final j = (y * w + x) * ch;
        if (!paperAt(j)) continue;
        var k = 0, a0 = 0, a1 = 0, a2 = 0;
        for (var yy = math.max(0, y - r); yy <= math.min(h - 1, y + r); yy++) {
          for (var xx = math.max(0, x - r); xx <= math.min(w - 1, x + r); xx++) {
            final jj = (yy * w + xx) * ch;
            if (!paperAt(jj)) continue;
            k++;
            a0 += src[jj];
            if (ch == 3) {
              a1 += src[jj + 1];
              a2 += src[jj + 2];
            }
          }
        }
        bytes[j] = (a0 / k).round();
        if (ch == 3) {
          bytes[j + 1] = (a1 / k).round();
          bytes[j + 2] = (a2 / k).round();
        }
      }
    }
  }
  _writeBack(im, bytes, ch);
  return _Noise(cls, cw, s);
}

/// Normalised convolution: [v] is known where [wgt] ≈ 1; cells with weight < 0.5 take the weighted mean of a
/// growing neighbourhood (radii 1, 2, 4, 8, 16 cells) until every cell has one; [fallback] where nothing is near.
Float32List _inpaint(Float32List v, Float32List wgt, int w, int h, double fallback) {
  final n = w * h, l = Float32List(n), wt = Float32List.fromList(wgt);
  for (var p = 0; p < n; p++) {
    l[p] = v[p] * wgt[p];
  }
  for (final r in const [1, 2, 4, 8, 16]) {
    // Every cell known: the larger radii would change nothing (a text page is usually done after one or two).
    if (!wt.any((v) => v < .5)) break;
    final lb = _box(l, w, h, r), wb = _box(wt, w, h, r);
    for (var p = 0; p < n; p++) {
      if (wt[p] < .5) {
        l[p] = lb[p];
        wt[p] = wb[p];
      }
    }
  }
  for (var p = 0; p < n; p++) {
    l[p] = wt[p] > 1e-3 ? l[p] / wt[p] : fallback;
  }
  return l;
}

/// Separable (2r+1)² maximum (or [min]imum) on a [w]×[h] grid (edges replicated).
Float32List _extreme(Float32List a, int w, int h, int r, {bool min = false}) {
  final t = Float32List(a.length), o = Float32List(a.length);
  for (var y = 0; y < h; y++) {
    final row = y * w;
    for (var x = 0; x < w; x++) {
      var v = a[row + x];
      for (var d = -r; d <= r; d++) {
        final u = a[row + _at(x + d, w)];
        if (min ? u < v : u > v) v = u;
      }
      t[row + x] = v;
    }
  }
  for (var y = 0; y < h; y++) {
    for (var x = 0; x < w; x++) {
      var v = t[y * w + x];
      for (var d = -r; d <= r; d++) {
        final u = t[_at(y + d, h) * w + x];
        if (min ? u < v : u > v) v = u;
      }
      o[y * w + x] = v;
    }
  }
  return o;
}

/// Separable (2r+1)² box mean on a [w]×[h] grid (edges replicated).
Float32List _box(Float32List a, int w, int h, int r) {
  final t = Float32List(a.length), o = Float32List(a.length);
  final k = 2 * r + 1;
  for (var y = 0; y < h; y++) {
    final row = y * w;
    for (var x = 0; x < w; x++) {
      var acc = 0.0;
      for (var d = -r; d <= r; d++) {
        acc += a[row + _at(x + d, w)];
      }
      t[row + x] = acc / k;
    }
  }
  for (var y = 0; y < h; y++) {
    for (var x = 0; x < w; x++) {
      var acc = 0.0;
      for (var d = -r; d <= r; d++) {
        acc += t[_at(y + d, h) * w + x];
      }
      o[y * w + x] = acc / k;
    }
  }
  return o;
}

/// [i] clamped to 0..[n] − 1: the grid filters' edge replication. (They used num.clamp and a function-valued
/// min / max per tap, boxed numbers in the hottest loops of the illumination stage: round 8 #33.)
int _at(int i, int n) => i < 0 ? 0 : (i >= n ? n - 1 : i);

double _p95(Float32List v) {
  if (v.isEmpty) return 0;
  final s = Float32List.fromList(v)..sort();
  return s[((s.length - 1) * .95).floor()];
}

/// The flattened page's black (paper ≈ 245): veiling flare and the camera's tone curve lift black ink to 15–45,
/// the washed-out look of a phone photo. The 5th percentile of the dark neutral pixels (luma < 128, channel spread
/// < 24), at most 48; 0 when fewer than 0.1 % of the page are dark and neutral (no black ink to judge by: a page of
/// colour only keeps its darkest colour).
int _blackPoint(img.Image im) {
  final ch = im.numChannels.clamp(1, 3);
  final bytes = im.getBytes(order: ch == 1 ? img.ChannelOrder.red : img.ChannelOrder.rgb);
  final hist = Int32List(128);
  var n = 0;
  for (var i = 0; i < bytes.length; i += ch) {
    int l;
    if (ch == 1) {
      l = bytes[i];
    } else {
      final r = bytes[i], g = bytes[i + 1], b = bytes[i + 2];
      if (math.max(r, math.max(g, b)) - math.min(r, math.min(g, b)) >= 24) continue;
      l = (r * 299 + g * 587 + b * 114) ~/ 1000;
    }
    if (l < 128) {
      hist[l]++;
      n++;
    }
  }
  if (n < im.width * im.height * .001) return 0;
  var acc = 0;
  for (var v = 0; v < 128; v++) {
    acc += hist[v];
    if (acc >= n * .05) return math.min(v, 48);
  }
  return 0;
}

/// Tone and colour of the flattened page (paper ≈ 245) with every hue kept: levels [black, 245] → [0, 255] applied
/// to all channels alike (a per-channel stretch turned black text red and blue violet), then per pixel the luma
/// gets [contrast] about mid-grey and, with [ink], the "magic colour" ink curve for neutral pixels (paper ≥ 236
/// flattened → pure white, gamma 1.6 below: ink darker, never lighter; faded out over a channel spread of 0–48, so pastel
/// fills and colours keep their tone), and the chroma is scaled by [saturation] about that luma.
void _tone(img.Image im, {required int black, double saturation = 1, double contrast = 1, bool ink = false}) {
  final ch = im.numChannels.clamp(1, 3);
  final bytes = im.getBytes(order: ch == 1 ? img.ChannelOrder.red : img.ChannelOrder.rgb);
  final levels = Uint8List(256), inkLut = Float32List(256);
  for (var v = 0; v < 256; v++) {
    levels[v] = ((v - black) * 255 / (245 - black)).round().clamp(0, 255);
    // 236 on the flattened scale (before the levels): ink is never lighter than with the curve alone.
    inkLut[v] = math.pow((v * 245 / 255 / 236).clamp(0.0, 1.0), 1.6) * 255 - v.toDouble();
  }
  if (ch == 1) {
    for (var i = 0; i < bytes.length; i++) {
      final l = levels[bytes[i]];
      bytes[i] = ((128 + (l - 128) * contrast) + (ink ? inkLut[l] : 0)).round().clamp(0, 255);
    }
  } else {
    for (var i = 0; i < bytes.length; i += 3) {
      final r = levels[bytes[i]], g = levels[bytes[i + 1]], b = levels[bytes[i + 2]];
      final l = (r * 299 + g * 587 + b * 114) / 1000;
      var t = 128 + (l - 128) * contrast;
      if (ink) {
        final spread = math.max(r, math.max(g, b)) - math.min(r, math.min(g, b));
        if (spread < 48) t += inkLut[l.round()] * (1 - spread / 48);
      }
      _putFitted(bytes, i, t + (r - l) * saturation, t + (g - l) * saturation, t + (b - l) * saturation);
    }
  }
  _writeBack(im, bytes, ch);
}

/// Writes an RGB triple at [i] brought into 0..255 without a hue shift (round 11 #23): a per-channel clamp of an
/// out-of-range colour changes its hue (a bright red past 255 in red only turned orange, a blue band violet). Here
/// the colour moves towards its own luma, just enough for every channel to fit: hue and luma kept, only the excess
/// saturation goes; a luma beyond the range is white (or black). [keepSaturation] (the illumination stage): a colour
/// only too bright is scaled down as a whole instead (hue and saturation kept, a little luma goes): a lit finger or a
/// red stamp stays as coloured as the camera saw it, which the object finder and the later tone stage rely on.
void _putFitted(Uint8List bytes, int i, double r, double g, double b, {bool keepSaturation = false}) {
  final mx = math.max(r, math.max(g, b)), mn = math.min(r, math.min(g, b));
  if (keepSaturation && mx > 255.5 && mn >= 0) {
    final k = 255 / mx;
    r *= k;
    g *= k;
    b *= k;
  } else if (mx > 255.5 || mn < -.5) {
    final l = (r * 299 + g * 587 + b * 114) / 1000;
    if (l >= 255) {
      r = g = b = 255;
    } else if (l <= 0) {
      r = g = b = 0;
    } else {
      var k = 1.0;
      if (mx > 255) k = math.min(k, (255 - l) / (mx - l));
      if (mn < 0) k = math.min(k, l / (l - mn));
      r = l + (r - l) * k;
      g = l + (g - l) * k;
      b = l + (b - l) * k;
    }
  }
  bytes[i] = r.round().clamp(0, 255);
  bytes[i + 1] = g.round().clamp(0, 255);
  bytes[i + 2] = b.round().clamp(0, 255);
}

/// COLORED PLANAR OBJECT (round 11 #22–24): realistic, nothing whitened. In linear light: a white balance taken only
/// from the surface's own near-neutral highlights (a white label or band: ±12 % per channel at most, at 75 %, none
/// when under 1.5 % of the surface is near-neutral, so a fully coloured carton keeps the camera's balance); half of
/// the veiling flare removed (the 0.5th percentile of each pixel's darkest channel, at most sRGB 24: flare greys
/// colours); a lift only for a clearly under-exposed photo (its brightest content below sRGB 137, at most 2×), never
/// a darkening; and a highlight shoulder above 0.8 that scales a pixel's channels together (hue and saturation kept,
/// nothing clipped). No paper estimate, no levels stretch, no saturation change.
void _objectTone(img.Image im) {
  final ch = im.numChannels.clamp(1, 3);
  final bytes = im.getBytes(order: ch == 1 ? img.ChannelOrder.red : img.ChannelOrder.rgb);
  final lin = srgbToLinear;
  final minHist = Int32List(256), maxHist = Int32List(256), lumHist = Int32List(256);
  var sampled = 0;
  for (var i = 0; i < bytes.length; i += ch * 4) {
    final r = bytes[i], g = ch == 1 ? r : bytes[i + 1], b = ch == 1 ? r : bytes[i + 2];
    minHist[math.min(r, math.min(g, b))]++;
    maxHist[math.max(r, math.max(g, b))]++;
    lumHist[(r * 299 + g * 587 + b * 114) ~/ 1000]++;
    sampled++;
  }
  if (sampled == 0) return;
  int pct(Int32List h, double q) {
    var acc = 0;
    for (var v = 0; v < 256; v++) {
      acc += h[v];
      if (acc >= sampled * q) return v;
    }
    return 255;
  }

  final black = math.min(pct(minHist, .005), 24), bLin = lin[black] * .5;
  final mLin = lin[pct(maxHist, .995)];
  final exposure = mLin < .25 ? math.min(2.0, .25 / math.max(mLin, 1e-4)) : 1.0;
  var gr = 1.0, gg = 1.0, gb = 1.0;
  if (ch == 3) {
    final lumRef = pct(lumHist, .99) * .5;
    var sr = 0.0, sg = 0.0, sb = 0.0, k = 0, seen = 0;
    for (var i = 0; i < bytes.length; i += 12) {
      seen++;
      final r = bytes[i], g = bytes[i + 1], b = bytes[i + 2];
      final mx = math.max(r, math.max(g, b)), mn = math.min(r, math.min(g, b));
      if (mx >= 250 || mx < 24 || (mx - mn) / mx >= .15 || (r * 299 + g * 587 + b * 114) / 1000 < lumRef) continue;
      sr += lin[r];
      sg += lin[g];
      sb += lin[b];
      k++;
    }
    if (k >= seen * .015 && k > 0) {
      final y = .2126 * sr + .7152 * sg + .0722 * sb;
      double gain(double c) => 1 + .75 * ((y / math.max(c, 1e-6)).clamp(.88, 1.14) - 1);
      gr = gain(sr);
      gg = gain(sg);
      gb = gain(sb);
      final norm = .2126 * gr + .7152 * gg + .0722 * gb; // keep the luminance
      gr /= norm;
      gg /= norm;
      gb /= norm;
    }
  }
  Float32List table(double g) => Float32List.fromList([for (var v = 0; v < 256; v++) math.max(0.0, (lin[v] * g - bLin) / (1 - bLin) * exposure)]);
  final tr = table(gr), tg = table(gg), tb = table(gb);
  const knee = .8;
  double shoulder(double m) => m <= knee ? m : knee + (1 - knee) * (1 - math.exp(-(m - knee) / (1 - knee)));
  if (ch == 1) {
    for (var i = 0; i < bytes.length; i++) {
      bytes[i] = linearToSrgb(shoulder(tr[bytes[i]]));
    }
  } else {
    for (var i = 0; i < bytes.length; i += 3) {
      var r = tr[bytes[i]], g = tg[bytes[i + 1]], b = tb[bytes[i + 2]];
      final m = math.max(r, math.max(g, b));
      if (m > knee) {
        final k = shoulder(m) / m;
        r *= k;
        g *= k;
        b *= k;
      }
      bytes[i] = linearToSrgb(r);
      bytes[i + 1] = linearToSrgb(g);
      bytes[i + 2] = linearToSrgb(b);
    }
  }
  _writeBack(im, bytes, ch);
}

/// Mild local contrast (round 11 #24, Object): each pixel's luma moves away from its box mean over a radius of 1 % of
/// the long edge by [amount], at most ±[limit] levels; every channel gets the same shift, limited so no channel leaves
/// 0..255 (no clipping, no hue change).
void _localContrast(img.Image im, double amount, int limit) {
  final w = im.width, h = im.height, ch = im.numChannels.clamp(1, 3);
  final r = math.max(4, (math.max(w, h) / 100).round());
  if (w <= 2 * r || h <= 2 * r) return;
  final bytes = im.getBytes(order: ch == 1 ? img.ChannelOrder.red : img.ChannelOrder.rgb);
  final l = Uint8List(w * h);
  for (var p = 0; p < l.length; p++) {
    l[p] = ch == 1 ? bytes[p] : (bytes[p * 3] * 299 + bytes[p * 3 + 1] * 587 + bytes[p * 3 + 2] * 114) ~/ 1000;
  }
  // Box sums by running sums, rows then columns (edges clipped).
  final hs = Int32List(w * h);
  for (var y = 0; y < h; y++) {
    final o = y * w;
    var s = 0;
    for (var x = 0; x <= r; x++) {
      s += l[o + x];
    }
    for (var x = 0; x < w; x++) {
      hs[o + x] = s;
      if (x + r + 1 < w) s += l[o + x + r + 1];
      if (x - r >= 0) s -= l[o + x - r];
    }
  }
  final cnt = Int32List(w);
  for (var x = 0; x < w; x++) {
    cnt[x] = (math.min(w - 1, x + r) - math.max(0, x - r) + 1).toInt();
  }
  final col = Int32List(w);
  for (var y = 0; y <= r; y++) {
    for (var x = 0; x < w; x++) {
      col[x] += hs[y * w + x];
    }
  }
  for (var y = 0; y < h; y++) {
    final rows = math.min(h - 1, y + r) - math.max(0, y - r) + 1;
    for (var x = 0; x < w; x++) {
      final p = y * w + x;
      final d = (amount * (l[p] - col[x] / (rows * cnt[x]))).clamp(-limit.toDouble(), limit.toDouble());
      if (d.abs() < .5) continue;
      final o = p * ch;
      var mx = bytes[o], mn = bytes[o];
      for (var c = 1; c < ch; c++) {
        mx = math.max(mx, bytes[o + c]);
        mn = math.min(mn, bytes[o + c]);
      }
      final s = d.clamp(-mn.toDouble(), 255.0 - mx).round();
      for (var c = 0; c < ch; c++) {
        bytes[o + c] += s;
      }
    }
    // slide the column window: add the row entering below, drop the row leaving above
    if (y + r + 1 < h) {
      for (var x = 0; x < w; x++) {
        col[x] += hs[(y + r + 1) * w + x];
      }
    }
    if (y - r >= 0) {
      for (var x = 0; x < w; x++) {
        col[x] -= hs[(y - r) * w + x];
      }
    }
  }
  _writeBack(im, bytes, ch);
}

/// Text sharpening without halos, grain or colour fringes, on the luma only (the same shift for every channel):
/// each pixel moves away from its 5×5 mean by [amount] × the difference beyond a 4-level noise floor (soft coring:
/// paper grain and JPEG noise stay as they are), then is held within its 3×3 neighbourhood's range. An edge gets
/// steeper, but nothing overshoots the darkest or lightest pixel next to it: no light rim around text on a coloured
/// or grey background, no dark rim around white text. Where [_flatten] lifted the noise the amount drops (0.6× at
/// gain > 1.5×, nothing at > 2.5×).
// ponytail: the amount follows the known gain, not a measured local σ; measure σ if real photos still show grain.
void _sharpenText(img.Image im, _Noise? noise, double amount) {
  final w = im.width, h = im.height, ch = im.numChannels.clamp(1, 3);
  if (w < 5 || h < 5) return;
  final bytes = im.getBytes(order: ch == 1 ? img.ChannelOrder.red : img.ChannelOrder.rgb);
  final l = ch == 1 ? Uint8List.fromList(bytes) : Uint8List(w * h);
  if (ch == 3) {
    for (var p = 0; p < l.length; p++) {
      l[p] = (bytes[p * 3] * 299 + bytes[p * 3 + 1] * 587 + bytes[p * 3 + 2] * 114) ~/ 1000;
    }
  }
  // Horizontal 5-sums and 3-wide min / max.
  final hs = Uint16List(w * h), lo = Uint8List(w * h), hi = Uint8List(w * h);
  for (var y = 0; y < h; y++) {
    final r = y * w;
    for (var x = 2; x < w - 2; x++) {
      final i = r + x, a = l[i - 1], b = l[i], c = l[i + 1];
      hs[i] = l[i - 2] + a + b + c + l[i + 2];
      lo[i] = math.min(a, math.min(b, c));
      hi[i] = math.max(a, math.max(b, c));
    }
  }
  final scale = [amount, amount * .6, 0.0];
  for (var y = 2; y < h - 2; y++) {
    for (var x = 2; x < w - 2; x++) {
      final a = noise == null ? amount : scale[noise.at(x, y)];
      if (a == 0) continue;
      final i = y * w + x, v = l[i];
      final d = v - (hs[i - 2 * w] + hs[i - w] + hs[i] + hs[i + w] + hs[i + 2 * w]) / 25;
      final cored = d.abs() - 4;
      if (cored <= 0) continue;
      final lim = d > 0 ? math.max(hi[i - w], math.max(hi[i], hi[i + w])) : math.min(lo[i - w], math.min(lo[i], lo[i + w]));
      final t = d > 0 ? math.min(v + a * cored, lim.toDouble()) : math.max(v - a * cored, lim.toDouble());
      final delta = (t - v).round();
      if (delta == 0) continue;
      for (var c = i * ch; c < i * ch + ch; c++) {
        bytes[c] = (bytes[c] + delta).clamp(0, 255);
      }
    }
  }
  _writeBack(im, bytes, ch);
}

/// Sauvola-style adaptive threshold on 8-px cells: T = m · (0.88 − 0.1 · max(0, 1 − σ/30)) over a window of
/// ≈ 1/4 of the width (mean m and deviation σ from cell sums and sums of squares, bilinear between cells). Where the
/// window holds only paper (σ small) the threshold drops to 0.78·m, so residual shading and penumbras never turn
/// black; where there is ink (σ ≥ 30) it is the plain 0.88·m that keeps faint text.
void _adaptiveThreshold(img.Image gray) {
  final w = gray.width, h = gray.height;
  final src = gray.getBytes(order: img.ChannelOrder.red);
  const cs = 8;
  final cw = (w + cs - 1) ~/ cs, chh = (h + cs - 1) ~/ cs, n = cw * chh;
  final sum = Float64List(n), sq = Float64List(n), cnt = Int32List(n);
  for (var y = 0; y < h; y++) {
    final cy = (y ~/ cs) * cw;
    for (var x = 0; x < w; x++) {
      final v = src[y * w + x], c = cy + x ~/ cs;
      sum[c] += v;
      sq[c] += v * v;
      cnt[c]++;
    }
  }
  // Integral images over cells.
  final iw = cw + 1, isum = Float64List(iw * (chh + 1)), isq = Float64List(iw * (chh + 1)), icnt = Float64List(iw * (chh + 1));
  for (var y = 0; y < chh; y++) {
    var rs = 0.0, rq = 0.0, rc = 0.0;
    for (var x = 0; x < cw; x++) {
      rs += sum[y * cw + x];
      rq += sq[y * cw + x];
      rc += cnt[y * cw + x];
      isum[(y + 1) * iw + x + 1] = isum[y * iw + x + 1] + rs;
      isq[(y + 1) * iw + x + 1] = isq[y * iw + x + 1] + rq;
      icnt[(y + 1) * iw + x + 1] = icnt[y * iw + x + 1] + rc;
    }
  }
  final r = math.max(1, (w / 384).round());
  final t = Float32List(n);
  for (var y = 0; y < chh; y++) {
    final y0 = math.max(0, y - r), y1 = math.min(chh - 1, y + r);
    for (var x = 0; x < cw; x++) {
      final x0 = math.max(0, x - r), x1 = math.min(cw - 1, x + r);
      double win(Float64List im) => im[(y1 + 1) * iw + x1 + 1] - im[y0 * iw + x1 + 1] - im[(y1 + 1) * iw + x0] + im[y0 * iw + x0];
      final k = win(icnt), m = win(isum) / k, sigma = math.sqrt(math.max(0, win(isq) / k - m * m));
      t[y * cw + x] = m * (.88 - .1 * math.max(0, 1 - sigma / 30));
    }
  }
  final x0s = Int32List(w), x1s = Int32List(w), txs = Float32List(w);
  for (var x = 0; x < w; x++) {
    final fx = ((x + .5) / cs - .5).clamp(0.0, cw - 1.0);
    x0s[x] = fx.floor();
    x1s[x] = math.min(x0s[x] + 1, cw - 1);
    txs[x] = fx - x0s[x];
  }
  final out = Uint8List(w * h);
  for (var y = 0; y < h; y++) {
    final fy = ((y + .5) / cs - .5).clamp(0.0, chh - 1.0);
    final y0 = fy.floor(), y1 = math.min(y0 + 1, chh - 1), ty = fy - y0;
    for (var x = 0; x < w; x++) {
      final a = t[y0 * cw + x0s[x]], b = t[y0 * cw + x1s[x]], c = t[y1 * cw + x0s[x]], d = t[y1 * cw + x1s[x]];
      final top = a + (b - a) * txs[x], bottom = c + (d - c) * txs[x];
      out[y * w + x] = src[y * w + x] < top + (bottom - top) * ty ? 0 : 255;
    }
  }
  _writeBack(gray, out, 1);
}

void _writeBack(img.Image im, Uint8List bytes, int ch) {
  // getBytes() hands out the image's own buffer when the channel layout already matches: nothing to copy back.
  if (ch == im.numChannels && bytes.buffer == im.buffer) return;
  var i = 0;
  for (final p in im) {
    if (ch == 1) {
      final v = bytes[i++];
      p
        ..r = v
        ..g = v
        ..b = v;
    } else {
      p
        ..r = bytes[i++]
        ..g = bytes[i++]
        ..b = bytes[i++];
    }
  }
}

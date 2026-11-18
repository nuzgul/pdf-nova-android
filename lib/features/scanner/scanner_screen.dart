import 'dart:async';
import 'dart:io';
import 'dart:isolate';
import 'dart:ui' as ui;

import 'package:camera/camera.dart';
import 'package:camera_android_camerax/camera_android_camerax.dart' show AndroidCameraCameraX;
import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_mlkit_document_scanner/google_mlkit_document_scanner.dart';
import 'package:path/path.dart' as p;
import 'package:permission_handler/permission_handler.dart';
import 'package:uuid/uuid.dart';

import '../../core/analytics/analytics.dart';
import '../../core/design_system/design_system.dart';
import '../../core/providers.dart';
import '../../core/scanner/edge_detect.dart';
import '../../core/scanner/page_tracker.dart';
import '../../core/scanner/scene_check.dart';
import '../../core/utilities/l10n_x.dart';
import '../premium/profile_sheet.dart';
import '../scan_review/crop_editor.dart';
import '../tools/tool_info_sheet.dart';
import '../tools/tool_registry.dart';
import 'scan_session.dart';

part 'scanner_stitch.dart';

/// Stitch "Scanner Camera". Live edge detection on the Y plane (≈6–7 fps, off the UI isolate, smoothed),
/// manual/auto capture, flash, gallery import, multi-page counter, high-speed batch and ID front/back.
class ScannerScreen extends ConsumerStatefulWidget {
  const ScannerScreen({super.key, this.mode = ScanMode.document, this.autoCapture = false, this.replacePageId, this.fromReview = false, this.insertInto, this.insertAt = 0});
  final ScanMode mode;
  final bool autoCapture;
  final String? replacePageId; // retake
  final bool fromReview; // add-page from the review screen: pop back instead of opening another review
  final String? insertInto; // Insert pages → Scan: the export inserts the pages into this document
  final int insertAt;
  static final debugState = ValueNotifier<ScannerDebugState?>(null); // never set in release builds

  /// Debug/profile only: when non-null, every analysed frame is appended as JSON-ready data (time, sharpness, the
  /// visible rect and the ranked outlines before the minScore cut; the first one also carries the gray frame). The
  /// device harness records live sessions with it for test/core/scanner_live_replay_test.dart.
  static List<Map<String, Object?>>? debugRecord;
  @override
  ConsumerState<ScannerScreen> createState() => _ScannerScreenState();
}

enum _CamState { permission, denied, starting, ready, error }

/// What the live scanner last saw: a test hook for the device harness (integration_test/scanner_device_test.dart).
/// Published through [ScannerScreen.debugState] in debug and profile builds only.
class ScannerDebugState {
  const ScannerDebugState({this.frame, this.preview, this.viewport, this.visible, this.sensor, this.quad, this.raw, this.confidence = 0, this.stable = false, this.captures = 0});
  final ({int w, int h})? frame; // analysis frame (sensor orientation)
  final Size? preview;
  final Size? viewport; // the preview's on-screen box (logical px); BoxFit.cover crops the preview to it
  final NRect? visible; // the part of the analysis frame shown in it (sensor orientation)
  final int? sensor; // sensorOrientation in degrees
  final Quad? quad; // smoothed detection in the upright preview frame (null: nothing found)
  final Quad? raw; // the tracker leader's raw detection, upright: what a capture passes as the hint
  final double confidence;
  final bool stable; // auto-capture would fire
  final int captures; // photos taken so far
  @override
  String toString() =>
      'frame ${frame?.w}×${frame?.h} preview $preview viewport $viewport visible $visible sensor $sensor° quad $quad raw $raw conf ${confidence.toStringAsFixed(2)} stable $stable captures $captures';
}

class _ScannerScreenState extends ConsumerState<ScannerScreen> with WidgetsBindingObserver {
  CameraController? _cam;
  int _camGen = 0; // bumped by every _start, pause and dispose: a start whose number is stale disposes its own controller
  _CamState _state = _CamState.permission;
  late ScanMode _mode = widget.mode;
  late bool _auto = widget.autoCapture || widget.mode == ScanMode.batch;
  FlashMode _flash = FlashMode.off;
  bool _grid = false;
  Detection? _det;
  bool _stable = false;
  bool _analyzing = false;
  LiveAnalyzer? _analyzer; // the live detector's isolate, started with the first camera frame
  Future<LiveAnalyzer>? _analyzerStarting;
  bool _capturing = false;
  bool _armed = true; // batch: re-armed once the previous page leaves the frame
  DateTime _lastFrame = DateTime.fromMillisecondsSinceEpoch(0);
  ({int w, int h})? _frame; // analysis frame size (sensor orientation)
  Size? _viewport; // the camera preview's on-screen box, set at layout
  bool _detecting = false; // finding the page on the captured photo
  bool _duplexBacks = false; // double-sided: the stack has been turned over
  bool _twoPages = true; // book: split each photo into two pages
  bool _passport = false; // ID mode: a passport's photo page (one side) instead of a card's two sides
  int _speed = 1; // auto capture: 0 careful, 1 balanced, 2 fast (frames the page must hold still)
  var _tracker = PageTracker(); // multi-hypothesis tracking + confidence gate (page_tracker.dart)
  TrackState _track = TrackState.none; // the tracker's last verdict: its raw leader is the capture hint
  bool _haptics = true; // batch: haptic pulse per page
  bool _sound = false; // batch: click per page
  final _shots = <DateTime>[]; // capture times (batch telemetry: seconds per sheet)
  bool _frameLogged = false;
  bool _google = false; // Google's scanner is up (round 14)
  bool _googleAuto = true; // the automatic switch, once per scanner visit (closing Google's screen = stay with ours)
  bool _googleReady = false; // Google's scanner module is installed (asked once per visit): the automatic switch needs it
  int _objectFrames = 0; // consecutive frames whose live outline is an aimed-at object (box, card, foil), held still
  Quad? _objectQuad; // that outline on the last such frame
  static const _switchFrames = 5; // ≈ 0.75 s at the live analysis rate

  void _publishDebug() {
    if (kReleaseMode) return;
    final c = _cam;
    ScannerScreen.debugState.value = ScannerDebugState(
      frame: _frame,
      preview: c?.value.previewSize,
      viewport: _viewport,
      visible: _visible,
      sensor: c?.description.sensorOrientation,
      quad: _det == null ? null : Quad.ordered(_det!.quad.map(_toPreview).points),
      raw: _track.raw == null ? null : Quad.ordered(_track.raw!.map(_toPreview).points),
      confidence: _det?.confidence ?? 0,
      stable: _stable,
      captures: _shots.length,
    );
  }

  void _update(VoidCallback f) => setState(f); // for the Stitch layouts (extension)

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    // Portrait only, like the capture below: the live outline is mapped sensor → portrait, and a rotated screen
    // would put it 90° off the photo. Landscape documents are turned in review (Rotate).
    SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
    AndroidCameraCameraX.wantsFrame = _wantsFrame; // round 15: frames we would drop are not copied to Dart at all
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(scanSessionProvider.notifier).start(widget.mode); // not during build: providers can't change then
      // Round 14: never switch by itself into Play services' download or error screen (offline first use, no Play
      // Store): only once the module is ready; Play services fetches it in the background otherwise.
      const MethodChannel('pdfnova/intent').invokeMethod<bool>('googleScannerReady').then((v) => _googleReady = v ?? false, onError: (Object _) => false);
      if (widget.insertInto != null) ref.read(scanSessionProvider.notifier).setInsertTarget(widget.insertInto!, widget.insertAt);
      _requestAndStart();
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    if (AndroidCameraCameraX.wantsFrame == _wantsFrame) AndroidCameraCameraX.wantsFrame = null;
    _camGen++;
    _cam?.dispose();
    _analyzer?.close();
    _analyzerStarting?.then((a) => a.close()).ignore();
    SystemChrome.setPreferredOrientations([]);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState s) {
    final c = _cam;
    if (s == AppLifecycleState.inactive) {
      _camGen++; // a start still initialising must not install its controller while we are away
      _cam = null;
      c?.dispose();
    } else if (s == AppLifecycleState.resumed && (_state == _CamState.ready || _state == _CamState.starting)) {
      _start();
    }
  }

  Future<void> _requestAndStart() async {
    var status = await Permission.camera.status;
    if (!status.isGranted) status = await Permission.camera.request();
    if (!mounted) return;
    if (!status.isGranted) {
      setState(() => _state = _CamState.denied);
      return;
    }
    await _start();
  }

  Future<void> _start() async {
    final gen = ++_camGen;
    final old = _cam; // a start that overlaps a running camera replaces it
    _cam = null;
    old?.dispose();
    setState(() => _state = _CamState.starting);
    CameraController? c;
    try {
      final cams = await availableCameras();
      final back = cams.where((c) => c.lensDirection == CameraLensDirection.back).firstOrNull ?? cams.firstOrNull;
      if (back == null) throw CameraException('none', 'no camera');
      // max: the photo uses the sensor's full resolution (veryHigh capped it at 1920×1080). CameraX keeps the
      // preview and the analysis stream at sizes the device supports alongside it.
      c = CameraController(back, ResolutionPreset.max, enableAudio: false, imageFormatGroup: ImageFormatGroup.yuv420);
      await c.initialize();
      await c.lockCaptureOrientation(DeviceOrientation.portraitUp); // photos upright in the same frame as the preview
      await c.setFlashMode(_flash);
      await c.startImageStream(_onFrame);
      if (!mounted || gen != _camGen) {
        await c.dispose(); // screen closed, app paused or a newer start took over while this one was initialising
        return;
      }
      setState(() {
        _cam = c;
        _state = _CamState.ready;
      });
    } catch (_) {
      c?.dispose().ignore(); // never leave a half-started controller behind
      if (mounted && gen == _camGen) setState(() => _state = _CamState.error);
    }
  }

  /// Whether [_onFrame] would analyse a frame now (the camera plugin skips copying the others, PATCHES.md #3).
  bool _wantsFrame() => !_analyzing && !_capturing && !_google && DateTime.now().difference(_lastFrame).inMilliseconds >= 150;

  void _onFrame(CameraImage f) {
    final now = DateTime.now();
    if (_analyzing || _capturing || _google || now.difference(_lastFrame).inMilliseconds < 150) return;
    final analyzer = _analyzer;
    if (analyzer == null) {
      _analyzerStarting ??= LiveAnalyzer.start().then((a) {
        if (mounted) return _analyzer = a;
        a.close();
        return a;
      });
      return;
    }
    _analyzing = true;
    _lastFrame = now;
    // The plugin may reuse the plane buffer after this callback: [LiveAnalyzer.analyze] copies it once and hands the
    // copy to the analysis isolate, which downsamples and detects: the UI isolate does no per-pixel work.
    final y = f.planes.first;
    // Round 11 #18: the U and V planes too (YUV420), so the live detector sees colour edges (a blue box on wood has
    // almost no luma step). Absent on a frame of another layout: luma only, as before.
    final uv = f.planes.length >= 3 ? (u: f.planes[1].bytes, v: f.planes[2].bytes, rowStride: f.planes[1].bytesPerRow, pixelStride: f.planes[1].bytesPerPixel ?? 1) : null;
    _frame = (w: f.width, h: f.height);
    final options = detectOptionsFor(_mode);
    final visible = _visible;
    final turned = (_cam?.description.sensorOrientation ?? 90) % 180 != 0; // the sensor frame lies sideways
    final record = !kReleaseMode && ScannerScreen.debugRecord != null;
    analyzer
        .analyze(y.bytes, f.width, f.height, y.bytesPerRow, options, _tracker.seeds, visible, turned, uv: uv, withGray: record && ScannerScreen.debugRecord!.isEmpty)
        .then((r) {
          if (!mounted) return;
          if (record && ScannerScreen.debugRecord != null) _record(r, visible, r.gray, r.width, r.height, now);
          final ranked = [
            for (final d in r.ranked)
              if (d.confidence >= options.minScore) d,
          ];
          final raw = ranked.firstOrNull?.quad;
          // Batch: after a capture, wait until the page leaves (or moves) before arming again.
          if (!_armed && (raw == null || (_det != null && raw.maxCornerDistance(_det!.quad) > .12))) _armed = true;
          // The tracker keeps the leading hypothesis across frames; ready = confident, inside the part of the frame
          // the user sees, still and sharp.
          final track = _track = _tracker.push(
            ranked,
            sharpness: r.sharp,
            visible: visible,
            at: Duration(milliseconds: now.millisecondsSinceEpoch),
          );
          // Round 14 (owner): an object aimed at and held still for about a second hands over to Google's scanner before
          // the shutter, so nothing is shot twice; documents and bare desks never trigger it (docs/round14/PROGRESS.md).
          // A phone still moving over the desk restarts the count (the outline jumps more than 6 % between frames).
          final held = r.object && raw != null && _googleAuto && _googleReady && _googleAutoHere;
          _objectFrames = !held ? 0 : (_objectQuad != null && raw.maxCornerDistance(_objectQuad!) < .06 ? _objectFrames + 1 : 1);
          _objectQuad = held ? raw : null;
          setState(() {
            _det = track.quad == null ? null : Detection(track.quad!, track.confidence, null, null, null, track.realSides);
            _stable = track.ready;
          });
          if (kDebugMode && !_frameLogged && _cam != null) {
            _frameLogged = true;
            debugPrint('[scan] analysis frame ${_frame?.w}×${_frame?.h}, preview ${_cam!.value.previewSize}, sensor ${_cam!.description.sensorOrientation}°');
          }
          _publishDebug();
          if (_objectFrames >= _switchFrames) {
            _scanWithGoogle(auto: true);
          } else if (_auto && _stable && _armed && !_capturing && _objectFrames == 0) {
            _capture(auto: true); // waits while an object streak builds: that outline is Google's to take
          }
        })
        // A frame that could not be analysed (scanner closing) is skipped; the next one is analysed.
        .catchError((Object _) {})
        .whenComplete(() => _analyzing = false);
  }

  /// The part of the analysis frame the cover-fitted preview shows on screen (the whole frame until laid out).
  NRect get _visible {
    final v = _viewport, c = _cam, f = _frame;
    final ps = c?.value.previewSize;
    if (v == null || ps == null || f == null || v.isEmpty || !v.isFinite) return NRect.full;
    final sensor = c!.description.sensorOrientation;
    return coverVisible(v.width / v.height, ps.height / ps.width, _uprightAspect(f.w, f.h), sensor);
  }

  void _record(LiveFrame r, NRect visible, Uint8List? gray, int w, int h, DateTime at) {
    final rec = ScannerScreen.debugRecord!;
    List<double> round(Iterable<double> v) => [for (final x in v) (x * 10000).round() / 10000];
    rec.add({
      't': at.millisecondsSinceEpoch,
      'ms': r.ms, // detection time in the isolate; the rest of the gap to the next frame is spawn + throttle
      'sharp': (r.sharp * 10).round() / 10,
      'visible': round([visible.x0, visible.y0, visible.x1, visible.y1]),
      'ranked': [
        for (final d in r.ranked)
          {
            'q': round(d.quad.toList()),
            'c': (d.confidence * 10000).round() / 10000,
            'real': d.realSides,
            'src': d.source,
            if (d.sides != null) 'sides': round(d.sides!),
            if (d.terms != null) 'terms': {for (final e in d.terms!.entries) e.key: (e.value * 1000).round() / 1000},
          },
      ],
      if (rec.isEmpty && gray != null) ...{'gray': gray, 'w': w, 'h': h},
    });
  }

  /// Sensor-frame (landscape) normalised point → portrait preview point.
  NPoint _toPreview(NPoint n) {
    final o = _cam?.description.sensorOrientation ?? 90;
    return o == 270 ? NPoint(n.y, 1 - n.x) : NPoint(1 - n.y, n.x);
  }

  String? get _nextSide {
    if (_mode == ScanMode.duplex) return _duplexBacks ? 'back' : 'front';
    if (_mode != ScanMode.id || _passport) return null;
    final pages = ref.read(scanSessionProvider).pages;
    return pages.any((p) => p.side == 'front') && !pages.any((p) => p.side == 'back') ? 'back' : 'front';
  }

  Future<void> _capture({bool auto = false}) async {
    final c = _cam;
    if (c == null || _capturing || _google || !c.value.isInitialized) return;
    setState(() => _capturing = true);
    if (_haptics) HapticFeedback.mediumImpact();
    if (_sound) SystemSound.play(SystemSoundType.click);
    // The tracker's leader in the upright frame (its raw detection, not the smoothed outline drawn on screen) and
    // its confidence: a prior for the detection on the captured photo (used from 0.6 up, never returned itself).
    // Rotating to upright moves the corners round (the sensor's top-left is the photo's top-right): re-order.
    final track = _track;
    final live = track.raw == null ? null : Quad.ordered(track.raw!.map(_toPreview).points);
    final f = _frame;
    final liveAspect = f == null ? null : _uprightAspect(f.w, f.h);
    try {
      if (c.value.isStreamingImages) await c.stopImageStream();
      final shutter = Stopwatch()..start();
      final shot = await c.takePicture();
      if (kDebugMode || appFlavor == 'qa') print('[scan] takePicture ${shutter.elapsedMilliseconds} ms'); // ignore: avoid_print
      if (kDebugMode) debugPrint('[scan] capture: frame ${f?.w}×${f?.h} (upright aspect ${liveAspect?.toStringAsFixed(3)}), live leader $live conf ${track.confidence.toStringAsFixed(2)}');
      if (mounted) setState(() => _detecting = true);
      final side = _nextSide;
      final fast = (_mode == ScanMode.batch || _mode == ScanMode.duplex) && widget.replacePageId == null; // no crop step between pages
      final id = await ref
          .read(scanSessionProvider.notifier)
          .addPhoto(shot.path, replaceId: widget.replacePageId, side: side, awaitDetection: !fast, hint: live, hintAspect: liveAspect, hintConfidence: track.confidence);
      if (mounted) setState(() => _detecting = false);
      Analytics.log(AnalyticsEvent.scanCompleted);
      _shots.add(DateTime.now());
      _publishDebug();
      _armed = !_auto; // auto modes wait for the next page before capturing again
      _tracker.reset();
      _track = TrackState.none;
      if (!fast) await _cropPage(id);
      if (!mounted) return;
      if (!_staysInCamera) {
        _review();
        return;
      }
      await c.startImageStream(_onFrame);
    } catch (e) {
      if (mounted) showPdfNovaSnack(context, failureMessage(context.l10n, e));
      try {
        if (!c.value.isStreamingImages) await c.startImageStream(_onFrame);
      } catch (_) {}
    } finally {
      if (mounted) {
        setState(() {
          _capturing = false;
          _detecting = false;
        });
      }
    }
  }

  /// Width / height of the analysis frame once turned upright (the sensor is usually mounted at 90° or 270°).
  double _uprightAspect(int w, int h) {
    final o = _cam?.description.sensorOrientation ?? 90;
    return o % 180 == 0 ? w / h : h / w;
  }

  Future<void> _importFromGallery() async {
    final files = await FilePicker.pickFiles(type: FileType.image);
    if (files.isEmpty) return;
    final work = await ref.read(documentRepositoryProvider).workDir();
    String? id;
    for (final f in files) {
      final tmp = File(p.join(work.path, '${const Uuid().v4()}${p.extension(f.name)}'));
      final sink = tmp.openWrite();
      await sink.addStream(f.readAsByteStream());
      await sink.close();
      id = await ref.read(scanSessionProvider.notifier).addPhoto(tmp.path, side: _nextSide, awaitDetection: files.length == 1);
    }
    await ref.read(documentRepositoryProvider).discardTemp(files.map((f) => f.path));
    // One photo: adjust its corners now. Several: they're detected in the background and adjustable in review.
    if (files.length == 1) await _cropPage(id!);
    if (!mounted) return;
    if (files.length > 1 || !_staysInCamera) {
      _review();
    } else {
      setState(() {});
    }
  }

  /// Modes Google's scanner can stand in for (round 14): not ID (front / back), double-sided (fronts, then backs),
  /// book (spread split) or a retake (replaces one page).
  bool get _googleHere => widget.replacePageId == null && const {ScanMode.document, ScanMode.batch, ScanMode.receipt, ScanMode.businessCard, ScanMode.whiteboard}.contains(_mode);

  /// The automatic switch: single-page modes only (in batch it would break the page rhythm).
  bool get _googleAutoHere => _googleHere && _mode != ScanMode.batch;

  /// Google's ML Kit document scanner (round 14: the button right of the shutter, or [auto] when the live outline holds
  /// an object), with its own capture, edge detection and corner screens (base mode: no Google filters). Its cropped
  /// pages join this session as they are (no detection of ours) and go to review, where our AUTO / Object processing
  /// applies. Our camera is released while Google's screen is up (inactive → [didChangeAppLifecycleState]). Closing it
  /// returns to our camera, which then never switches by itself again in this visit.
  Future<void> _scanWithGoogle({bool auto = false}) async {
    if (_google || _capturing) return;
    setState(() {
      _google = true;
      _googleAuto = false;
      _objectFrames = 0;
    });
    final scanner = DocumentScanner(options: DocumentScannerOptions(pageLimit: 20, mode: ScannerMode.base));
    try {
      final pages = (await scanner.scanDocument()).images ?? const <String>[];
      for (final path in pages) {
        await ref.read(scanSessionProvider.notifier).addPhoto(path, side: _nextSide, detect: false);
        Analytics.log(AnalyticsEvent.scanCompleted);
      }
      if (mounted && pages.isNotEmpty) _review();
    } on PlatformException catch (e) {
      // Not available (no Google Play services, module not downloadable): ours stays; said only when the user asked.
      if (mounted && !auto && e.message != 'Operation cancelled') showPdfNovaSnack(context, context.l10n.scanGoogleUnavailable);
    } finally {
      scanner.close().ignore();
      if (mounted) setState(() => _google = false);
    }
  }

  /// Shows the page's photo with its detected corners (or the full frame) to drag into place. Back keeps them.
  Future<void> _cropPage(String id) async {
    final page = ref.read(scanSessionProvider).pages.where((e) => e.id == id).firstOrNull;
    if (page == null || !mounted) return;
    final o = await Navigator.of(context).push<PageOutline>(
      MaterialPageRoute(
        fullscreenDialog: true,
        builder: (_) => CropEditor(photoPath: page.viewPath, initial: page.edit.quad, bend: page.edit.bend, options: detectOptionsFor(_mode)),
      ),
    );
    if (o != null) ref.read(scanSessionProvider.notifier).updateEdit(id, (e) => e.withOutline(o.quad, o.bend));
    // Book: one photo of an open book = two pages, split at the gutter.
    if (_mode == ScanMode.book && _twoPages) await ref.read(scanSessionProvider.notifier).splitSpread(id);
  }

  /// Multi-page modes (batch, book) and an ID card still missing its back keep the camera open after a page;
  /// everything else goes on to the result.
  bool get _staysInCamera {
    if (widget.replacePageId != null) return false;
    final pages = ref.read(scanSessionProvider).pages;
    return _mode == ScanMode.batch || _mode == ScanMode.duplex || _mode == ScanMode.book || (_mode == ScanMode.id && !_passport && !pages.any((p) => p.side == 'back'));
  }

  void _cycleSpeed() => setState(() {
    _speed = (_speed + 1) % 3;
    _tracker = PageTracker(frames: PageTracker.speedFrames[_speed]);
  });

  /// Turning to the backs: asks how the stack was turned over, which decides the order the backs come in.
  Future<void> _toggleDuplex(bool hasPages) async {
    if (!hasPages) return;
    if (_duplexBacks) {
      setState(() => _duplexBacks = false);
      return;
    }
    final l = context.l10n;
    final reverse = await showPdfNovaSheet<bool>(
      context,
      builder: (ctx) => PdfNovaSheetBody(
        icon: Icons.flip_rounded,
        title: l.duplexOrderTitle,
        message: l.duplexOrderBody,
        child: Column(
          children: [
            PdfNovaChoiceCard(
              title: l.duplexSameOrder,
              subtitle: l.duplexSameOrderSub,
              icon: Icons.low_priority_rounded,
              selected: false,
              trailingIcon: Icons.chevron_right_rounded,
              onTap: () => Navigator.pop(ctx, false),
            ),
            const SizedBox(height: PSpace.sm),
            PdfNovaChoiceCard(
              title: l.duplexReverseOrder,
              subtitle: l.duplexReverseOrderSub,
              icon: Icons.swap_vert_rounded,
              selected: false,
              trailingIcon: Icons.chevron_right_rounded,
              onTap: () => Navigator.pop(ctx, true),
            ),
          ],
        ),
      ),
    );
    if (reverse == null || !mounted) return;
    ref.read(scanSessionProvider.notifier).setDuplexReverse(reverse);
    setState(() => _duplexBacks = true);
  }

  void _review() {
    if (widget.replacePageId != null || widget.fromReview) {
      context.pop();
    } else {
      context.pushReplacement('/scan-review');
    }
  }

  Future<void> _cycleFlash() async {
    final next = switch (_flash) {
      FlashMode.off => FlashMode.auto,
      FlashMode.auto => FlashMode.torch,
      _ => FlashMode.off,
    };
    await _cam?.setFlashMode(next);
    setState(() => _flash = next);
  }

  Future<bool> _confirmDiscard() async {
    final pages = ref.read(scanSessionProvider).pages;
    if (pages.isEmpty || widget.replacePageId != null || widget.fromReview) return true;
    final l = context.l10n;
    return showPdfNovaConfirm(context, title: l.scanDiscardTitle, message: l.scanDiscardBody(pages.length), confirmLabel: l.scanDiscard, destructive: true);
  }

  String _modeLabel(ScanMode m) {
    final l = context.l10n;
    return switch (m) {
      ScanMode.document => l.scanModeDocument,
      ScanMode.batch => l.scanModeBatch,
      ScanMode.duplex => l.scanModeDuplex,
      ScanMode.receipt => l.scanModeReceipt,
      ScanMode.id => l.scanModeId,
      ScanMode.book => l.scanModeBook,
      ScanMode.businessCard => l.scanModeBusinessCard,
      ScanMode.whiteboard => l.scanModeWhiteboard,
    };
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final c = context.pc;
    final session = ref.watch(scanSessionProvider);
    final count = session.pages.length;

    if (_state == _CamState.denied) {
      return Scaffold(
        appBar: PdfNovaFlowHeader(title: l.toolScan),
        body: PdfNovaErrorState(
          icon: Icons.no_photography_outlined,
          title: l.permCameraTitle,
          message: l.permCameraBody,
          actions: [
            PdfNovaPrimaryButton(label: l.permOpenSettings, icon: Icons.settings_outlined, onPressed: openAppSettings),
            PdfNovaSecondaryButton(
              label: l.scanImportInstead,
              icon: Icons.photo_library_outlined,
              onPressed: () async {
                await _importFromGallery();
                if (mounted && ref.read(scanSessionProvider).pages.isNotEmpty) _review();
              },
            ),
          ],
        ),
      );
    }
    if (_state == _CamState.error) {
      return Scaffold(
        appBar: PdfNovaFlowHeader(title: l.toolScan),
        body: PdfNovaErrorState(
          icon: Icons.videocam_off_outlined,
          title: l.errCameraUnavailable,
          actions: [
            PdfNovaPrimaryButton(label: l.commonRetry, onPressed: _start),
            PdfNovaSecondaryButton(label: l.scanImportInstead, icon: Icons.photo_library_outlined, onPressed: _importFromGallery),
          ],
        ),
      );
    }

    final cam = _cam;
    final status = switch ((_det, _stable)) {
      _ when _detecting => l.scanDetectingPage,
      _ when _capturing => l.scanCapturing,
      _ when _google || _objectFrames >= 2 => l.scanSwitchingToGoogle,
      (null, _) => _mode == ScanMode.id ? (_nextSide == 'back' ? l.scanIdBack : l.scanIdFront) : l.scanLookingForEdges,
      (_, true) => _auto ? l.scanHoldSteadyAuto(count + 1) : l.scanDocumentDetected(count + 1),
      _ => l.scanAlign,
    };
    if (_stitchMode) return _stitchScaffold(context, status);

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) async {
        if (didPop) return;
        if (await _confirmDiscard()) {
          if (widget.replacePageId == null && !widget.fromReview) await ref.read(scanSessionProvider.notifier).clear();
          if (context.mounted) Navigator.of(context).pop();
        }
      },
      child: Scaffold(
        backgroundColor: Colors.black,
        body: Column(
          children: [
            Expanded(
              child: ClipRRect(
                borderRadius: const BorderRadius.vertical(bottom: Radius.circular(28)),
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    if (cam != null && cam.value.isInitialized) _cameraView() else const Center(child: CircularProgressIndicator(color: Colors.white)),
                    // top controls
                    SafeArea(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(PSpace.md, PSpace.sm, PSpace.md, 0),
                        child: Column(
                          children: [
                            Row(
                              children: [
                                _GlassCircle(icon: Icons.close_rounded, tooltip: l.commonClose, onTap: () => Navigator.of(context).maybePop()),
                                const SizedBox(width: 8),
                                // One row that scrolls sideways when the controls don't fit (long labels, narrow phones,
                                // the QA button): every control stays reachable, the edge fades + arrows show there is more.
                                Expanded(
                                  key: const ValueKey('scan-top-controls'),
                                  child: PdfNovaHScroll(
                                    children: [
                                      _GlassPill(
                                        icon: switch (_flash) {
                                          FlashMode.auto => Icons.flash_auto_rounded,
                                          FlashMode.torch => Icons.flash_on_rounded,
                                          _ => Icons.flash_off_rounded,
                                        },
                                        label: switch (_flash) {
                                          FlashMode.auto => l.scanFlashAuto,
                                          FlashMode.torch => l.scanFlashOn,
                                          _ => l.scanFlashOff,
                                        },
                                        onTap: _cycleFlash,
                                      ),
                                      _GlassPill(label: l.scanAutoScan, dot: true, active: _auto, onTap: () => setState(() => _auto = !_auto)),
                                      if (_auto && (_mode == ScanMode.batch || _mode == ScanMode.duplex))
                                        _GlassPill(icon: Icons.speed_rounded, label: [l.scanSpeedCareful, l.scanSpeedBalanced, l.scanSpeedFast][_speed], onTap: _cycleSpeed),
                                      _GlassCircle(icon: Icons.grid_on_rounded, tooltip: l.scanGrid, active: _grid, onTap: () => setState(() => _grid = !_grid)),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: PSpace.md),
                            Semantics(
                              liveRegion: true,
                              child: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                                decoration: BoxDecoration(color: Colors.black.withValues(alpha: .45), borderRadius: BorderRadius.circular(PRadius.pill)),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(_stable ? Icons.check_circle_outline_rounded : Icons.center_focus_weak_rounded, size: 18, color: _stable ? const Color(0xFF34D399) : Colors.white),
                                    const SizedBox(width: 8),
                                    Flexible(
                                      child: Text(status, style: PType.labelLg.copyWith(color: Colors.white)),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            // Double-sided: fronts first, then turn the stack over and scan the backs.
                            if (_mode == ScanMode.duplex) ...[
                              const SizedBox(height: PSpace.sm),
                              _GlassPill(
                                icon: _duplexBacks ? Icons.flip_to_back_rounded : Icons.flip_to_front_rounded,
                                label: _duplexBacks
                                    ? l.duplexBacks(session.pages.where((p) => p.side == 'back').length, session.pages.where((p) => p.side == 'front').length)
                                    : session.pages.isEmpty
                                    ? l.duplexHint
                                    : l.duplexScanBacks,
                                active: _duplexBacks,
                                onTap: () => _toggleDuplex(session.pages.isNotEmpty),
                              ),
                              if (_duplexBacks) ...[
                                const SizedBox(height: 6),
                                _GlassPill(
                                  icon: Icons.swap_vert_rounded,
                                  label: session.duplexReverse ? l.duplexReverseOrder : l.duplexSameOrder,
                                  onTap: () => ref.read(scanSessionProvider.notifier).setDuplexReverse(!session.duplexReverse),
                                ),
                              ],
                            ],
                            if (_mode == ScanMode.id) ...[
                              const SizedBox(height: PSpace.sm),
                              _GlassPill(
                                icon: _passport ? Icons.menu_book_rounded : Icons.badge_outlined,
                                label: _passport ? l.scanIdPassport : l.scanIdCard,
                                onTap: session.pages.isNotEmpty ? () {} : () => setState(() => _passport = !_passport),
                              ),
                            ],
                            if (_mode == ScanMode.book) ...[
                              const SizedBox(height: PSpace.sm),
                              _GlassPill(label: l.bookTwoPages, dot: true, active: _twoPages, onTap: () => setState(() => _twoPages = !_twoPages)),
                            ],
                          ],
                        ),
                      ),
                    ),
                    if (_capturing) Container(color: Colors.white.withValues(alpha: .25)),
                    if (kDebugMode && cam != null && cam.value.isInitialized)
                      Positioned(
                        left: 8,
                        bottom: 8,
                        child: Text(
                          'preview ${cam.value.previewSize?.width.round()}×${cam.value.previewSize?.height.round()} · frame ${_frame?.w}×${_frame?.h} · sensor ${cam.description.sensorOrientation}°',
                          style: const TextStyle(color: Colors.yellowAccent, fontSize: 11, backgroundColor: Colors.black54),
                        ),
                      ),
                  ],
                ),
              ),
            ),
            // mode carousel
            SizedBox(
              height: 52,
              child: PdfNovaScrollCue(
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: PSpace.md),
                  children: [
                    for (final m in ScanMode.values)
                      Semantics(
                        selected: m == _mode,
                        button: true,
                        child: InkWell(
                          onTap: session.pages.isNotEmpty && m == ScanMode.id && _mode != ScanMode.id
                              ? null
                              : () {
                                  setState(() {
                                    _mode = m;
                                    if (m == ScanMode.batch || m == ScanMode.duplex) _auto = true;
                                  });
                                  ref.read(scanSessionProvider.notifier).setMode(m);
                                },
                          borderRadius: BorderRadius.circular(PRadius.pill),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  _modeLabel(m),
                                  style: PType.labelLg.copyWith(color: m == _mode ? const Color(0xFF34D399) : Colors.white70, fontWeight: m == _mode ? FontWeight.w700 : FontWeight.w500),
                                ),
                                const SizedBox(height: 4),
                                AnimatedContainer(
                                  duration: PMotion.fast,
                                  width: m == _mode ? 6 : 0,
                                  height: 6,
                                  decoration: const BoxDecoration(color: Color(0xFF34D399), shape: BoxShape.circle),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
            // capture row
            SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(PSpace.lg, 4, PSpace.lg, PSpace.md),
                child: Row(
                  children: [
                    SizedBox(
                      width: 92,
                      child: Align(
                        alignment: Alignment.centerLeft,
                        child: count == 0
                            ? _GlassCircle(icon: Icons.photo_library_outlined, tooltip: l.scanImportGallery, onTap: _importFromGallery, size: 56)
                            : Semantics(
                                button: true,
                                label: l.scanReview(count),
                                child: GestureDetector(
                                  onTap: _review,
                                  child: Stack(
                                    clipBehavior: Clip.none,
                                    children: [
                                      Container(
                                        width: 56,
                                        height: 64,
                                        decoration: BoxDecoration(
                                          borderRadius: BorderRadius.circular(10),
                                          border: Border.all(color: Colors.white70, width: 2),
                                        ),
                                        clipBehavior: Clip.antiAlias,
                                        child: Image.file(File(session.pages.last.photoPath), fit: BoxFit.cover, cacheWidth: 160),
                                      ),
                                      Positioned(
                                        top: -8,
                                        right: -8,
                                        child: Container(
                                          padding: const EdgeInsets.all(6),
                                          decoration: BoxDecoration(color: c.brandStrong, shape: BoxShape.circle),
                                          child: Text('$count', style: PType.labelSm.copyWith(color: Colors.white)),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                      ),
                    ),
                    Expanded(
                      child: Center(
                        child: Semantics(
                          button: true,
                          label: l.scanCapture,
                          child: GestureDetector(
                            onTap: () => _capture(),
                            child: Container(
                              width: 84,
                              height: 84,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                border: Border.all(color: Colors.white, width: 5),
                              ),
                              padding: const EdgeInsets.all(5),
                              child: Container(
                                decoration: BoxDecoration(color: c.brandStrong, shape: BoxShape.circle, boxShadow: PShadow.bloom(c)),
                                child: _capturing
                                    ? const Padding(
                                        padding: EdgeInsets.all(22),
                                        child: CircularProgressIndicator(color: Colors.white, strokeWidth: 3),
                                      )
                                    : const Icon(Icons.photo_camera_outlined, color: Colors.white, size: 32),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                    SizedBox(
                      width: 92,
                      // Round 14 (owner): the switch to Google's scanner, right of the shutter. The thumbnail on the
                      // left (count badge) still opens review where the Review button stood.
                      child: _googleHere
                          ? Align(
                              alignment: AlignmentDirectional.centerStart,
                              child: _GoogleSwitch(onTap: _scanWithGoogle),
                            )
                          : count == 0
                          ? const SizedBox()
                          : FilledButton(
                              onPressed: _review,
                              style: FilledButton.styleFrom(backgroundColor: Colors.white.withValues(alpha: .18), shape: const StadiumBorder(), padding: const EdgeInsets.symmetric(horizontal: 10)),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Flexible(
                                    child: Text(
                                      l.scanReview(count),
                                      overflow: TextOverflow.ellipsis,
                                      style: PType.labelLg.copyWith(color: Colors.white, fontWeight: FontWeight.w600),
                                    ),
                                  ),
                                  const Icon(Icons.chevron_right_rounded, color: Colors.white, size: 20),
                                ],
                              ),
                            ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// One analysed live frame: the top outlines (the caller keeps those that reach the minimum score; the tracker weighs
/// them across frames), its sharpness, the detection time, and (debug recordings) the downsampled frame.
typedef LiveFrame = ({List<Detection> ranked, double sharp, int ms, Uint8List? gray, int width, int height, bool object});

/// The live detector's long-lived isolate (one per open scanner, not one spawned per frame). The UI isolate only
/// copies the camera's Y plane, once, into a [TransferableTypedData] (the plugin reuses its buffer); the analysis
/// isolate downsamples it to about 426x320, detects the frame's top-3 outlines (seeded with the tracker's leaders,
/// sized against the part of the frame the user sees, read sideways when the sensor frame is turned) and measures
/// sharpness, and whether the leading outline is an aimed-at object ([isAimedObject], round 14). One frame at a time: the
/// screen waits for a result before it sends the next frame.
class LiveAnalyzer {
  LiveAnalyzer._(this._isolate, this._port);
  final Isolate _isolate;
  final ReceivePort _port;
  late final SendPort _send;
  Completer<LiveFrame>? _pending;
  bool _closed = false;

  static Future<LiveAnalyzer> start() async {
    final port = ReceivePort();
    final iso = await Isolate.spawn(_liveWorker, port.sendPort, errorsAreFatal: false, debugName: 'scanner-live');
    final a = LiveAnalyzer._(iso, port);
    final ready = Completer<SendPort>();
    port.listen((m) {
      if (m is SendPort) return ready.complete(m);
      final job = a._pending;
      a._pending = null;
      if (m is String) {
        job?.completeError(StateError(m));
      } else {
        job?.complete(m as LiveFrame);
      }
    });
    a._send = await ready.future;
    return a;
  }

  Future<LiveFrame> analyze(
    Uint8List plane,
    int width,
    int height,
    int rowStride,
    DetectOptions options,
    List<Quad> seeds,
    NRect visible,
    bool turned, {
    ({Uint8List u, Uint8List v, int rowStride, int pixelStride})? uv,
    bool withGray = false,
  }) {
    if (_closed) return Future.error(StateError('closed'));
    final job = _pending = Completer<LiveFrame>();
    final chroma = uv == null ? null : (TransferableTypedData.fromList([uv.u]), TransferableTypedData.fromList([uv.v]), uv.rowStride, uv.pixelStride);
    _send.send((TransferableTypedData.fromList([plane]), width, height, rowStride, options, seeds, visible, turned, withGray, chroma));
    return job.future;
  }

  void close() {
    if (_closed) return;
    _closed = true;
    _pending?.completeError(StateError('closed'));
    _pending = null;
    _port.close();
    _isolate.kill(priority: Isolate.immediate);
  }
}

void _liveWorker(SendPort reply) {
  final inbox = ReceivePort();
  reply.send(inbox.sendPort);
  inbox.listen((m) {
    try {
      final (TransferableTypedData data, int width, int height, int rowStride, DetectOptions options, List<Quad> seeds, NRect visible, bool turned, bool withGray, uv) =
          m as (TransferableTypedData, int, int, int, DetectOptions, List<Quad>, NRect, bool, bool, (TransferableTypedData, TransferableTypedData, int, int)?);
      final s = downsampleLuma(
        data.materialize().asUint8List(),
        width,
        height,
        rowStride,
        u: uv?.$1.materialize().asUint8List(),
        v: uv?.$2.materialize().asUint8List(),
        uvRowStride: uv?.$3 ?? 0,
        uvPixelStride: uv?.$4 ?? 1,
      );
      final r = detectCandidates(s.gray, s.width, s.height, options: options, seeds: seeds, visible: visible, turned: turned, keep: 3, chroma: s.chroma, chroma2: s.chroma2);
      final lead = r.ranked.where((d) => d.confidence >= options.minScore).firstOrNull;
      final object = lead != null && s.chroma != null && s.chroma2 != null && isAimedObject(s.gray, s.chroma!, s.chroma2!, s.width, s.height, lead.quad, visible);
      final LiveFrame out = (
        ranked: r.ranked,
        sharp: sharpness(s.gray, s.width, s.height),
        ms: r.timing['total'] ?? 0,
        gray: withGray ? s.gray : null,
        width: s.width,
        height: s.height,
        object: object,
      );
      reply.send(out);
    } catch (e) {
      reply.send('live analysis failed: $e');
    }
  });
}

/// Round 14 (owner): the switch to Google's scanner, right of the shutter. [onCard]: the Stitch layouts' light card
/// style; otherwise the full-screen camera's glass.
class _GoogleSwitch extends StatelessWidget {
  const _GoogleSwitch({required this.onTap, this.onCard = false});
  final VoidCallback onTap;
  final bool onCard;
  @override
  Widget build(BuildContext context) {
    final c = context.pc;
    final label = context.l10n.scanUseGoogle;
    return Tooltip(
      message: label,
      child: Semantics(
        button: true,
        label: label,
        excludeSemantics: true,
        onTap: onTap,
        child: InkResponse(
          key: const ValueKey('scan-google'),
          onTap: onTap,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(shape: BoxShape.circle, color: onCard ? c.card : Colors.black.withValues(alpha: .45), boxShadow: onCard ? PShadow.md(c) : null),
                child: Icon(Icons.document_scanner_outlined, color: onCard ? c.brandStrong : Colors.white, size: 22),
              ),
              const SizedBox(height: 4),
              Text(
                'Google',
                style: PType.labelSm.copyWith(color: onCard ? c.textSecondary : Colors.white70, fontWeight: FontWeight.w600),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _GlassCircle extends StatelessWidget {
  const _GlassCircle({required this.icon, required this.tooltip, required this.onTap, this.active = false, this.size = 48});
  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;
  final bool active;
  final double size;
  @override
  Widget build(BuildContext context) => Tooltip(
    message: tooltip,
    child: Semantics(
      button: true,
      selected: active,
      label: tooltip,
      excludeSemantics: true,
      onTap: onTap,
      child: InkResponse(
        onTap: onTap,
        child: Container(
          width: size,
          height: size,
          decoration: BoxDecoration(shape: BoxShape.circle, color: active ? context.pc.brandStrong : Colors.black.withValues(alpha: .45)),
          child: Icon(icon, color: Colors.white),
        ),
      ),
    ),
  );
}

class _GlassPill extends StatelessWidget {
  const _GlassPill({required this.label, required this.onTap, this.icon, this.dot = false, this.active = false});
  final String label;
  final VoidCallback onTap;
  final IconData? icon;
  final bool dot;
  final bool active;
  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    selected: active,
    label: label,
    excludeSemantics: true,
    onTap: onTap,
    child: InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(PRadius.pill),
      child: AnimatedContainer(
        duration: PMotion.fast,
        constraints: const BoxConstraints(minHeight: 44),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(color: active ? context.pc.brandStrong : Colors.black.withValues(alpha: .45), borderRadius: BorderRadius.circular(PRadius.pill)),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null) ...[Icon(icon, color: Colors.white, size: 18), const SizedBox(width: 6)],
            if (dot) ...[
              Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(color: active ? const Color(0xFF34D399) : Colors.white54, shape: BoxShape.circle),
              ),
              const SizedBox(width: 8),
            ],
            Text(
              label,
              style: PType.labelLg.copyWith(color: Colors.white, fontWeight: FontWeight.w600),
            ),
          ],
        ),
      ),
    ),
  );
}

class _QuadPainter extends CustomPainter {
  const _QuadPainter(this.q, {required this.locked, required this.color});
  final Quad q;
  final bool locked;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    Offset o(NPoint p) => Offset(p.x * size.width, p.y * size.height);
    final path = Path()..addPolygon([o(q.tl), o(q.tr), o(q.br), o(q.bl)], true);
    if (!locked) {
      // Round 11 #27: not ready = a candidate, not a find: a thin dashed outline, no fill, no corner handles (the
      // owner's screenshot showed a wrong wood outline drawn solid, as if found). The crop editor fixes it after capture.
      final dash = Paint()
        ..color = color.withValues(alpha: .8)
        ..strokeWidth = 3
        ..style = PaintingStyle.stroke;
      for (final m in path.computeMetrics()) {
        for (var d = 0.0; d < m.length; d += 22) {
          canvas.drawPath(m.extractPath(d, d + 12 < m.length ? d + 12 : m.length), dash);
        }
      }
      return;
    }
    canvas.drawPath(path, Paint()..color = color.withValues(alpha: .22));
    canvas.drawPath(
      path,
      Paint()
        ..color = color
        ..strokeWidth = 6
        ..strokeJoin = StrokeJoin.round
        ..style = PaintingStyle.stroke,
    );
    for (final p in q.points) {
      canvas.drawCircle(o(p), 16, Paint()..color = color);
      canvas.drawCircle(o(p), 9, Paint()..color = Colors.white);
    }
  }

  @override
  bool shouldRepaint(_QuadPainter old) => old.q != q || old.locked != locked;
}

class _GridPainter extends CustomPainter {
  const _GridPainter();
  @override
  void paint(Canvas canvas, Size s) {
    final p = Paint()
      ..color = Colors.white30
      ..strokeWidth = 2;
    for (var i = 1; i < 3; i++) {
      canvas.drawLine(Offset(s.width * i / 3, 0), Offset(s.width * i / 3, s.height), p);
      canvas.drawLine(Offset(0, s.height * i / 3), Offset(s.width, s.height * i / 3), p);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// ID-1 card guide (85.6 × 54 mm) to help framing.
class _IdGuidePainter extends CustomPainter {
  const _IdGuidePainter({this.aspect = 1.586});
  final double aspect; // ID-1 card 85.6 × 54 mm; passport page 125 × 88 mm
  @override
  void paint(Canvas canvas, Size s) {
    final w = s.width * .86, h = w / aspect;
    final r = Rect.fromCenter(center: s.center(Offset.zero), width: w, height: h);
    canvas.drawPath(
      Path.combine(ui.PathOperation.difference, Path()..addRect(Offset.zero & s), Path()..addRRect(RRect.fromRectAndRadius(r, const Radius.circular(24)))),
      Paint()..color = Colors.black45,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(r, const Radius.circular(24)),
      Paint()
        ..color = Colors.white
        ..style = PaintingStyle.stroke
        ..strokeWidth = 4,
    );
  }

  @override
  bool shouldRepaint(covariant _IdGuidePainter oldDelegate) => oldDelegate.aspect != aspect;
}

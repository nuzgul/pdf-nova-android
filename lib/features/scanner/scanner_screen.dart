import 'dart:async';
import 'dart:io';
import 'dart:isolate';
import 'dart:ui' as ui;

import 'package:camera/camera.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:path/path.dart' as p;
import 'package:permission_handler/permission_handler.dart';
import 'package:uuid/uuid.dart';

import '../../core/analytics/analytics.dart';
import '../../core/design_system/design_system.dart';
import '../../core/providers.dart';
import '../../core/scanner/edge_detect.dart';
import '../../core/utilities/l10n_x.dart';
import '../scan_review/crop_editor.dart';
import 'scan_session.dart';

/// Stitch "Scanner Camera". Live edge detection on the Y plane (≈6–7 fps, off the UI isolate, smoothed),
/// manual/auto capture, flash, gallery import, multi-page counter, high-speed batch and ID front/back.
class ScannerScreen extends ConsumerStatefulWidget {
  const ScannerScreen({
    super.key,
    this.mode = ScanMode.document,
    this.autoCapture = false,
    this.replacePageId,
    this.fromReview = false,
    this.insertInto,
    this.insertAt = 0,
  });
  final ScanMode mode;
  final bool autoCapture;
  final String? replacePageId; // retake
  final bool fromReview; // add-page from the review screen: pop back instead of opening another review
  final String? insertInto; // Insert pages → Scan: the export inserts the pages into this document
  final int insertAt;
  @override
  ConsumerState<ScannerScreen> createState() => _ScannerScreenState();
}

enum _CamState { permission, denied, starting, ready, error }

class _ScannerScreenState extends ConsumerState<ScannerScreen> with WidgetsBindingObserver {
  CameraController? _cam;
  _CamState _state = _CamState.permission;
  late ScanMode _mode = widget.mode;
  late bool _auto = widget.autoCapture || widget.mode == ScanMode.batch;
  FlashMode _flash = FlashMode.off;
  bool _grid = false;
  Detection? _det;
  bool _stable = false;
  bool _analyzing = false;
  bool _capturing = false;
  bool _armed = true; // batch: re-armed once the previous page leaves the frame
  DateTime _lastFrame = DateTime.fromMillisecondsSinceEpoch(0);
  ({int w, int h})? _frame; // analysis frame size (sensor orientation)
  bool _detecting = false; // finding the page on the captured photo
  bool _duplexBacks = false; // double-sided: the stack has been turned over
  bool _twoPages = true; // book: split each photo into two pages
  final _tracker = StabilityTracker();
  final _smoother = QuadSmoother();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    // Portrait only, like the capture below: the live outline is mapped sensor → portrait, and a rotated screen
    // would put it 90° off the photo. Landscape documents are turned in review (Rotate).
    SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(scanSessionProvider.notifier).start(widget.mode); // not during build: providers can't change then
      if (widget.insertInto != null) ref.read(scanSessionProvider.notifier).setInsertTarget(widget.insertInto!, widget.insertAt);
      _requestAndStart();
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _cam?.dispose();
    SystemChrome.setPreferredOrientations([]);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState s) {
    final c = _cam;
    if (s == AppLifecycleState.inactive) {
      _cam = null;
      c?.dispose();
    } else if (s == AppLifecycleState.resumed && _state == _CamState.ready) {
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
    setState(() => _state = _CamState.starting);
    try {
      final cams = await availableCameras();
      final back = cams.where((c) => c.lensDirection == CameraLensDirection.back).firstOrNull ?? cams.firstOrNull;
      if (back == null) throw CameraException('none', 'no camera');
      // max: the photo uses the sensor's full resolution (veryHigh capped it at 1920×1080). CameraX keeps the
      // preview and the analysis stream at sizes the device supports alongside it.
      final c = CameraController(back, ResolutionPreset.max, enableAudio: false, imageFormatGroup: ImageFormatGroup.yuv420);
      await c.initialize();
      await c.lockCaptureOrientation(DeviceOrientation.portraitUp); // photos upright in the same frame as the preview
      await c.setFlashMode(_flash);
      await c.startImageStream(_onFrame);
      if (!mounted) {
        await c.dispose();
        return;
      }
      setState(() {
        _cam = c;
        _state = _CamState.ready;
      });
      if (kDebugMode) debugPrint('[scan] preview ${c.value.previewSize}, sensor ${back.sensorOrientation}°');
    } catch (_) {
      if (mounted) setState(() => _state = _CamState.error);
    }
  }

  void _onFrame(CameraImage f) {
    final now = DateTime.now();
    if (_analyzing || _capturing || now.difference(_lastFrame).inMilliseconds < 150) return;
    _analyzing = true;
    _lastFrame = now;
    // The plugin may reuse the plane buffer after this callback: sample it now (≈200px, cheap), analyse off-thread.
    final y = f.planes.first;
    _frame = (w: f.width, h: f.height);
    final s = downsampleLuma(y.bytes, f.width, f.height, y.bytesPerRow);
    final options = detectOptionsFor(_mode);
    _analyzeFrame(s.gray, s.width, s.height, options)
        .then((r) {
          if (!mounted) return;
          final raw = r.det?.quad;
          // Batch: after a capture, wait until the page leaves (or moves) before arming again.
          if (!_armed && (raw == null || (_det != null && raw.maxCornerDistance(_det!.quad) > .12))) _armed = true;
          final smooth = _smoother.push(raw);
          final stable = _tracker.push(raw);
          setState(() {
            _det = smooth == null ? null : Detection(smooth, r.det?.confidence ?? _det?.confidence ?? 0);
            _stable = stable && r.sharp > 40;
          });
          if (_auto && _stable && _armed && !_capturing) _capture(auto: true);
        })
        .whenComplete(() => _analyzing = false);
  }

  /// Sensor-frame (landscape) normalised point → portrait preview point.
  NPoint _toPreview(NPoint n) {
    final o = _cam?.description.sensorOrientation ?? 90;
    return o == 270 ? NPoint(n.y, 1 - n.x) : NPoint(1 - n.y, n.x);
  }

  String? get _nextSide {
    if (_mode == ScanMode.duplex) return _duplexBacks ? 'back' : 'front';
    if (_mode != ScanMode.id) return null;
    final pages = ref.read(scanSessionProvider).pages;
    return pages.any((p) => p.side == 'front') && !pages.any((p) => p.side == 'back') ? 'back' : 'front';
  }

  Future<void> _capture({bool auto = false}) async {
    final c = _cam;
    if (c == null || _capturing || !c.value.isInitialized) return;
    setState(() => _capturing = true);
    HapticFeedback.mediumImpact();
    // The outline the user sees, in the upright frame: the hint for detection on the captured photo.
    // Rotating to upright moves the corners round (the sensor's top-left is the photo's top-right): re-order.
    final live = _det == null ? null : Quad.ordered(_det!.quad.map(_toPreview).points);
    final f = _frame;
    final liveAspect = f == null ? null : _uprightAspect(f.w, f.h);
    try {
      if (c.value.isStreamingImages) await c.stopImageStream();
      final shot = await c.takePicture();
      if (kDebugMode) debugPrint('[scan] capture: frame ${f?.w}×${f?.h} (upright aspect ${liveAspect?.toStringAsFixed(3)}), live outline $live');
      if (mounted) setState(() => _detecting = true);
      final side = _nextSide;
      final fast = (_mode == ScanMode.batch || _mode == ScanMode.duplex) && widget.replacePageId == null; // no crop step between pages
      final id = await ref
          .read(scanSessionProvider.notifier)
          .addPhoto(shot.path, replaceId: widget.replacePageId, side: side, awaitDetection: !fast, hint: live, hintAspect: liveAspect);
      if (mounted) setState(() => _detecting = false);
      Analytics.log(AnalyticsEvent.scanCompleted);
      _armed = !_auto; // auto modes wait for the next page before capturing again
      _tracker.reset();
      _smoother.reset();
      if (!fast) await _cropPage(id);
      if (!mounted) return;
      if (!_staysInCamera) {
        _review();
        return;
      }
      await c.startImageStream(_onFrame);
    } catch (e) {
      if (mounted) showPaperlySnack(context, failureMessage(context.l10n, e));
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
    return _mode == ScanMode.batch || _mode == ScanMode.duplex || _mode == ScanMode.book || (_mode == ScanMode.id && !pages.any((p) => p.side == 'back'));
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
    return showPaperlyConfirm(context, title: l.scanDiscardTitle, message: l.scanDiscardBody(pages.length), confirmLabel: l.scanDiscard, destructive: true);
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
        appBar: PaperlyFlowHeader(title: l.toolScan),
        body: PaperlyErrorState(
          icon: Icons.no_photography_outlined,
          title: l.permCameraTitle,
          message: l.permCameraBody,
          actions: [
            PaperlyPrimaryButton(label: l.permOpenSettings, icon: Icons.settings_outlined, onPressed: openAppSettings),
            PaperlySecondaryButton(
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
        appBar: PaperlyFlowHeader(title: l.toolScan),
        body: PaperlyErrorState(
          icon: Icons.videocam_off_outlined,
          title: l.errCameraUnavailable,
          actions: [
            PaperlyPrimaryButton(label: l.commonRetry, onPressed: _start),
            PaperlySecondaryButton(label: l.scanImportInstead, icon: Icons.photo_library_outlined, onPressed: _importFromGallery),
          ],
        ),
      );
    }

    final cam = _cam;
    final status = switch ((_det, _stable)) {
      _ when _detecting => l.scanDetectingPage,
      _ when _capturing => l.scanCapturing,
      (null, _) => _mode == ScanMode.id ? (_nextSide == 'back' ? l.scanIdBack : l.scanIdFront) : l.scanLookingForEdges,
      (_, true) => _auto ? l.scanHoldSteadyAuto(count + 1) : l.scanDocumentDetected(count + 1),
      _ => l.scanAlign,
    };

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
                    if (cam != null && cam.value.isInitialized)
                      FittedBox(
                        fit: BoxFit.cover,
                        child: SizedBox(
                          width: cam.value.previewSize!.height,
                          height: cam.value.previewSize!.width,
                          child: Stack(
                            fit: StackFit.expand,
                            children: [
                              CameraPreview(cam),
                              if (_grid) const CustomPaint(painter: _GridPainter()),
                              if (_mode == ScanMode.id) const CustomPaint(painter: _IdGuidePainter()),
                              if (_det != null)
                                TweenAnimationBuilder<double>(
                                  tween: Tween(begin: 0, end: 1),
                                  duration: PMotion.base,
                                  builder: (_, v, _) => CustomPaint(
                                    painter: _QuadPainter(
                                      _det!.quad.map(_toPreview),
                                      locked: _stable,
                                      color: _stable ? const Color(0xFF34D399) : const Color(0xFF22D3EE),
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ),
                      )
                    else
                      const Center(child: CircularProgressIndicator(color: Colors.white)),
                    // top controls
                    SafeArea(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(PSpace.md, PSpace.sm, PSpace.md, 0),
                        child: Column(
                          children: [
                            Row(
                              children: [
                                _GlassCircle(icon: Icons.close_rounded, tooltip: l.commonClose, onTap: () => Navigator.of(context).maybePop()),
                                const Spacer(),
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
                                const SizedBox(width: 8),
                                _GlassPill(label: l.scanAutoScan, dot: true, active: _auto, onTap: () => setState(() => _auto = !_auto)),
                                const Spacer(),
                                _GlassCircle(icon: Icons.grid_on_rounded, tooltip: l.scanGrid, active: _grid, onTap: () => setState(() => _grid = !_grid)),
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
                                    Icon(
                                      _stable ? Icons.check_circle_outline_rounded : Icons.center_focus_weak_rounded,
                                      size: 18,
                                      color: _stable ? const Color(0xFF34D399) : Colors.white,
                                    ),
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
                                onTap: session.pages.isEmpty ? () {} : () => setState(() => _duplexBacks = !_duplexBacks),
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
                                style: PType.labelLg.copyWith(
                                  color: m == _mode ? const Color(0xFF34D399) : Colors.white70,
                                  fontWeight: m == _mode ? FontWeight.w700 : FontWeight.w500,
                                ),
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
                      child: count == 0
                          ? const SizedBox()
                          : FilledButton(
                              onPressed: _review,
                              style: FilledButton.styleFrom(
                                backgroundColor: Colors.white.withValues(alpha: .18),
                                shape: const StadiumBorder(),
                                padding: const EdgeInsets.symmetric(horizontal: 10),
                              ),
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

/// Top-level on purpose: an isolate closure written inside the State would capture the State (and its
/// CameraController), which can't be sent to an isolate, so every frame failed and no outline ever showed.
Future<({Detection? det, double sharp})> _analyzeFrame(Uint8List gray, int w, int h, DetectOptions options) =>
    Isolate.run(() => (det: detectDocument(gray, w, h, options: options), sharp: sharpness(gray, w, h)));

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
    child: InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(PRadius.pill),
      child: AnimatedContainer(
        duration: PMotion.fast,
        constraints: const BoxConstraints(minHeight: 44),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: active ? context.pc.brandStrong : Colors.black.withValues(alpha: .45),
          borderRadius: BorderRadius.circular(PRadius.pill),
        ),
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
    canvas.drawPath(path, Paint()..color = color.withValues(alpha: locked ? .22 : .12));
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
  const _IdGuidePainter();
  @override
  void paint(Canvas canvas, Size s) {
    final w = s.width * .86, h = w / 1.586;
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
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

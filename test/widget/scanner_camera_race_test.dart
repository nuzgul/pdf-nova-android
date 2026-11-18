// Camera lifecycle race: a controller still initialising when the screen closes (or the app pauses) must be disposed,
// never installed, and nothing may touch state after dispose.
import 'dart:async';

// ignore: depend_on_referenced_packages
import 'package:camera_platform_interface/camera_platform_interface.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pdf_nova/core/design_system/design_system.dart';
import 'package:pdf_nova/l10n/generated/app_localizations.dart';
import 'package:pdf_nova/features/scanner/scanner_screen.dart';

class _FakeCamera extends CameraPlatform {
  final gate = Completer<void>(); // initializeCamera waits here: the "still awaiting initialize()" window
  final created = <int>[];
  final disposed = <int>[];
  int _next = 1;
  final _init = StreamController<CameraInitializedEvent>.broadcast();

  @override
  Future<List<CameraDescription>> availableCameras() async => [const CameraDescription(name: 'back', lensDirection: CameraLensDirection.back, sensorOrientation: 90)];
  @override
  Future<int> createCameraWithSettings(CameraDescription d, MediaSettings s) async => _created();
  @override
  Future<int> createCamera(CameraDescription d, ResolutionPreset? p, {bool enableAudio = false}) async => _created();
  int _created() {
    created.add(_next);
    return _next++;
  }

  @override
  Future<void> initializeCamera(int id, {ImageFormatGroup imageFormatGroup = ImageFormatGroup.unknown}) async {
    await gate.future;
    _init.add(CameraInitializedEvent(id, 1920, 1080, ExposureMode.auto, true, FocusMode.auto, true));
  }

  @override
  Stream<CameraInitializedEvent> onCameraInitialized(int id) => _init.stream.where((e) => e.cameraId == id);
  @override
  Stream<CameraClosingEvent> onCameraClosing(int id) => StreamController<CameraClosingEvent>().stream;
  @override
  Stream<CameraErrorEvent> onCameraError(int id) => StreamController<CameraErrorEvent>().stream;
  @override
  Stream<DeviceOrientationChangedEvent> onDeviceOrientationChanged() => const Stream.empty();
  @override
  Widget buildPreview(int id) => const SizedBox();
  @override
  bool supportsImageStreaming() => true;
  @override
  Future<void> lockCaptureOrientation(int id, DeviceOrientation o) async {}
  @override
  Future<void> setFlashMode(int id, FlashMode m) async {}
  @override
  Stream<CameraImageData> onStreamedFrameAvailable(int id, {CameraImageStreamOptions? options}) => const Stream.empty();
  @override
  Future<void> dispose(int id) async => disposed.add(id);
}

Future<(_FakeCamera, ValueNotifier<bool>)> _pump(WidgetTester t) async {
    final cam = _FakeCamera();
    CameraPlatform.instance = cam;
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(const MethodChannel('flutter.baseflow.com/permissions/methods'), (c) async {
      if (c.method == 'checkPermissionStatus' || c.method == 'requestPermissions') return c.method == 'checkPermissionStatus' ? 1 : {1: 1};
      return null;
    });
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(const MethodChannel('pdfnova/intent'), (c) async => false);
    final show = ValueNotifier(true);
    await t.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          theme: buildPdfNovaTheme(Brightness.light),
          localizationsDelegates: const [AppLocalizations.delegate, GlobalMaterialLocalizations.delegate, GlobalWidgetsLocalizations.delegate, GlobalCupertinoLocalizations.delegate],
          supportedLocales: AppLocalizations.supportedLocales,
          home: ValueListenableBuilder<bool>(valueListenable: show, builder: (_, v, _) => v ? const ScannerScreen() : const SizedBox()),
        ),
      ),
    );
    await t.pump();
    await t.pump(const Duration(milliseconds: 50));
    return (cam, show);
}

void main() {
  testWidgets('screen closed while initialize() is pending: the controller is disposed, no setState after dispose', (t) async {
    final (cam, show) = await _pump(t);
    expect(cam.created, [1], reason: 'the controller exists and is awaiting initialize()');
    show.value = false; // dispose while initialising
    await t.pump();
    cam.gate.complete();
    await t.pump(const Duration(milliseconds: 100));
    expect(cam.disposed, contains(1), reason: 'a controller finished after dispose must be disposed, not leaked');
    await t.pump(const Duration(seconds: 1));
    expect(t.takeException(), isNull);
  });

  testWidgets('app paused and resumed while initialize() is pending: the stale controller is disposed, the new one kept', (t) async {
    final (cam, show) = await _pump(t);
    expect(cam.created, [1]);
    t.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    t.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await t.pump(const Duration(milliseconds: 50));
    expect(cam.created, [1, 2], reason: 'resume restarts the camera that the pause abandoned');
    cam.gate.complete();
    await t.pump(const Duration(milliseconds: 100));
    expect(cam.disposed, [1], reason: 'the superseded controller must not be installed or leaked; the current one stays');
    show.value = false;
    await t.pump(const Duration(seconds: 1));
    expect(cam.disposed, containsAll([1, 2]));
    expect(t.takeException(), isNull);
  });
}

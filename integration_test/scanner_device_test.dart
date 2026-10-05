// Live camera scan inside the real app: on the emulator with a document poster in front of the virtual back camera
// (tool/emu_scan.sh <poster.png>) or on a phone pointed at a page. Logs what the live detector saw through
// ScannerScreen.debugState, takes the photo, reads the crop quad, and leaves in cache/qa: scan_live.png (camera +
// outline), scan_crop.png, scan_review.png, scan_photo.jpg (the capture) and scan_out.jpg (the processed page).
// Run: flutter test integration_test/scanner_device_test.dart -d emulator-5554 --flavor prod --no-uninstall
// Pull: adb exec-out run-as com.pdfnova.app cat code_cache/qa/scan_out.jpg > scan_out.jpg (Directory.systemTemp is code_cache)
//
// --dart-define=SCAN_RECORD=<scene>: records ~6 s of analysed frames (ScannerScreen.debugRecord: ranked outlines,
// sharpness, visible rect) to qa/live_<scene>.json plus the first analysis frame as qa/live_<scene>.pgm, then stops
// (no capture) unless SCAN_AUTO is set too. These are the fixtures of test/core/scanner_live_replay_test.dart.
// --dart-define=SCAN_AUTO=true: opens the scanner with auto-capture on and waits up to 15 s for it to fire (logs
// "auto-capture after X s" or "no auto-capture"); without one it captures by hand and carries on.
// --dart-define=SCAN_CONTENT=<latin|arabic|coloured|form|handwriting>: the poster's printed text (scanner_content.dart);
// the processed page (export size, 200 DPI) is read with on-device OCR and the share of its words found is logged
// as READABILITY.
import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:camera/camera.dart' show CameraPreview;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart' show OffsetLayer;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:pdf_nova/app/app.dart';
import 'package:pdf_nova/app/router.dart';
import 'package:pdf_nova/core/database/database.dart';
import 'package:pdf_nova/core/ocr/ocr_service.dart';
import 'package:pdf_nova/core/providers.dart';
import 'package:pdf_nova/core/scanner/scan_processing.dart';
import 'package:pdf_nova/core/settings/app_settings.dart';
import 'package:pdf_nova/features/scan_review/crop_editor.dart';
import 'package:pdf_nova/features/scan_review/scan_review_screen.dart';
import 'package:pdf_nova/features/scanner/scan_session.dart';
import 'package:pdf_nova/features/scanner/scanner_screen.dart';
import 'package:path_provider/path_provider.dart';

import 'scanner_content.dart';

Future<void> settle(WidgetTester t, [int ms = 1500]) async {
  for (var i = 0; i < ms ~/ 250; i++) {
    await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 250)));
    await t.pump();
  }
}

Future<void> until(WidgetTester t, Finder f, {int seconds = 20}) async {
  for (var i = 0; i < seconds * 4 && f.evaluate().isEmpty; i++) {
    await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 250)));
    await t.pump();
  }
}

Future<Directory> qaDir() => Directory('${Directory.systemTemp.path}/qa').create(recursive: true);

Future<void> shot(WidgetTester t, String name) async {
  final view = t.binding.renderViews.first;
  final layer = view.debugLayer! as OffsetLayer;
  final size = view.flutterView.physicalSize;
  await t.runAsync(() async {
    final image = await layer.toImage(Offset.zero & size);
    final png = await image.toByteData(format: ui.ImageByteFormat.png);
    await File('${(await qaDir()).path}/$name.png').writeAsBytes(png!.buffer.asUint8List());
    image.dispose();
  });
}

// ignore: avoid_print
void log(String s) => print('[scan-dev] $s');

const recordScene = String.fromEnvironment('SCAN_RECORD');
const autoCapture = bool.fromEnvironment('SCAN_AUTO');
const content = String.fromEnvironment('SCAN_CONTENT');

/// Analysed frames dropped from the start of a recording: a debug build's detector is still being JIT-compiled
/// there (2–3 s per frame instead of ~0.5 s on the emulator, well under that on a phone's release build).
const warmUp = 2;

/// Writes the recorded frames after [warmUp] (and the first gray frame as a PGM: the emulator's still poster gives
/// the same frame every time) for [recordScene].
Future<void> saveRecording(WidgetTester t, List<Map<String, Object?>> all) async {
  final d = ScannerScreen.debugState.value;
  final gray = all.first.remove('gray')! as List<int>;
  final w = all.first.remove('w')! as int, h = all.first.remove('h')! as int;
  final frames = all.sublist(warmUp);
  final t0 = frames.first['t']! as int;
  for (final f in frames) {
    f['t'] = (f['t']! as int) - t0;
  }
  final json = {
    'scene': recordScene,
    'frame': [d?.frame?.w, d?.frame?.h],
    'analysis': [w, h],
    'preview': [d?.preview?.width, d?.preview?.height],
    'viewport': [d?.viewport?.width, d?.viewport?.height],
    'sensor': d?.sensor,
    'warmUp': [for (final f in all.take(warmUp)) f['ms']],
    'frames': frames,
  };
  await t.runAsync(() async {
    final qa = (await qaDir()).path;
    await File('$qa/live_$recordScene.json').writeAsString(jsonEncode(json));
    await File('$qa/live_$recordScene.pgm').writeAsBytes([...ascii.encode('P5 $w $h 255 '), ...gray]);
  });
  log('recorded ${frames.length} frames over ${frames.last['t']} ms → qa/live_$recordScene.json');
}

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('live scan: detect, capture, crop, review, process', (t) async {
    final container = ProviderContainer(
      overrides: [
        databaseProvider.overrideWithValue(PdfNovaDatabase(NativeDatabase.memory())),
        initialSettingsProvider.overrideWithValue(const AppSettings(onboardingDone: true, themeMode: ThemeMode.light)),
        isPremiumProvider.overrideWithValue(false),
      ],
    );
    await t.pumpWidget(UncontrolledProviderScope(container: container, child: const PdfNovaApp()));
    await settle(t, 1500);
    final router = container.read(routerProvider);
    // getTemporaryDirectory() is the app's cache dir; Directory.systemTemp is the same place on Android.
    log('cache dir ${(await t.runAsync(getTemporaryDirectory))!.path}, qa dir ${(await qaDir()).path}');

    final frames = <Map<String, Object?>>[];
    if (recordScene.isNotEmpty || autoCapture) ScannerScreen.debugRecord = frames;
    router.push(autoCapture ? '/scanner?auto=1' : '/scanner');
    await until(t, find.byType(CameraPreview), seconds: 15);
    expect(find.byType(CameraPreview), findsOneWidget, reason: 'camera started (permission granted: adb shell pm grant <app> android.permission.CAMERA)');

    // The live detector: up to 20 s for a steady page (recording: 6 s of frames; auto: up to 15 s for the capture).
    // The hook is updated after every analysed frame.
    ScannerDebugState? d;
    var auto = false;
    // A recording needs more time: a debug build on the emulator analyses about one frame a second.
    for (var i = 0; i < (recordScene.isEmpty ? 80 : 160); i++) {
      await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 250)));
      await t.pump();
      d = ScannerScreen.debugState.value;
      if (i % 4 == 3) log('t=${(i + 1) ~/ 4}s $d');
      if (autoCapture) {
        if ((d?.captures ?? 0) > 0 || find.byType(CropEditor).evaluate().isNotEmpty) {
          auto = true;
          break;
        }
        if (frames.isNotEmpty && DateTime.now().millisecondsSinceEpoch - (frames.first['t']! as int) > 15000) break;
      } else if (recordScene.isNotEmpty) {
        if (frames.length > warmUp + 1 && (frames.last['t']! as int) - (frames[warmUp]['t']! as int) >= 6000) break;
      } else if (d?.quad != null && d!.stable) {
        break;
      }
    }
    final firstFrame = frames.isEmpty ? null : frames.first['t']! as int;
    ScannerScreen.debugRecord = null;
    log('frame ${d?.frame?.w}×${d?.frame?.h} preview ${d?.preview} viewport ${d?.viewport} visible ${d?.visible} sensor ${d?.sensor}°');
    log('live quad ${d?.quad} raw ${d?.raw} confidence ${d?.confidence.toStringAsFixed(3)} stable ${d?.stable}');
    expect(d?.frame, isNotNull, reason: 'analysis frames arrived');
    if (autoCapture) {
      final secs = firstFrame == null ? null : (DateTime.now().millisecondsSinceEpoch - firstFrame) / 1000;
      log(auto ? 'AUTO-CAPTURE fired ≈ ${secs?.toStringAsFixed(1)} s after the first analysed frame' : 'NO AUTO-CAPTURE within 15 s of frames');
    }
    if (recordScene.isNotEmpty && frames.length > warmUp) await saveRecording(t, frames);
    if (recordScene.isNotEmpty && !autoCapture) {
      await shot(t, 'live_$recordScene');
      router.pop();
      await settle(t, 800);
      return;
    }
    if (!auto) {
      await shot(t, 'scan_live');
      await t.tap(find.bySemanticsLabel('Capture page'));
    }
    await until(t, find.byType(CropEditor), seconds: 30);
    expect(find.byType(CropEditor), findsOneWidget, reason: 'the photo was taken and the crop screen opened');
    await settle(t, 1500);
    var page = container.read(scanSessionProvider).pages.last;
    log('captured ${page.photoPath} (work ${page.workPath}); captures ${ScannerScreen.debugState.value?.captures}');
    log('crop quad ${page.edit.quad} autoDetected ${page.autoDetected}');
    await shot(t, 'scan_crop');

    await t.tap(find.text('Apply'));
    await until(t, find.byType(ScanReviewScreen), seconds: 15);
    expect(find.byType(ScanReviewScreen), findsOneWidget);
    await settle(t, 5000); // the processed preview is rendered in the background
    await shot(t, 'scan_review');

    page = container.read(scanSessionProvider).pages.last;
    final qa = await qaDir();
    await t.runAsync(() async {
      await File(page.photoPath).copy('${qa.path}/scan_photo.jpg');
      // As Save scan does it: the original photo, at the default export size (High, 200 DPI).
      final sw = Stopwatch()..start();
      final r = await processScan(await File(page.photoPath).readAsBytes(), page.edit, maxLongEdge: longEdgeFor(ScanQuality.high));
      final ms = sw.elapsedMilliseconds;
      await File('${qa.path}/scan_out.jpg').writeAsBytes(r.jpeg);
      log('processed page ${r.width}×${r.height} in $ms ms with ${page.edit.quad} filter ${page.edit.filter} → ${qa.path}/scan_out.jpg');
      if (content.isNotEmpty) {
        sw.reset();
        final service = OcrService();
        final lang = content == 'arabic' ? OcrLanguage.ar : OcrLanguage.en;
        final ocr = await service.recognize('${qa.path}/scan_out.jpg', lang);
        final ms = sw.elapsedMilliseconds;
        // Baseline: the camera photo itself, unprocessed. The emulated camera (a soft 960x1280 frame of a poster that
        // is itself a blurred synthetic photo) limits what any processing can recover.
        final photo = await service.recognize(page.photoPath, lang);
        final truth = truthOf(content);
        log(
          'READABILITY $content: ${(wordRecall(truth, ocr.text) * 100).toStringAsFixed(1)} % of ${words(truth).length} words read back '
          '(${ocr.engine}, $ms ms); the unprocessed photo: ${(wordRecall(truth, photo.text) * 100).toStringAsFixed(1)} %',
        );
      }
    });
    router.pop();
    await settle(t, 800);
  }, timeout: const Timeout(Duration(minutes: 5)));
}

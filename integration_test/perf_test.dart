// Frame-time profile of the main screens with the ambient background animation on and off (SPEC 22).
// Run in profile mode on a device / emulator:
//   flutter drive --profile --flavor prod -d emulator-5554 --driver=test_driver/integration_test.dart --target=integration_test/perf_test.dart
// Prints one line per segment ("PERF ...") and writes the numbers to build/integration_response_data.json
// (key "perf"): frames, build / raster p50 · p90 · p99 (ms) and jank % (frames over the 16.7 ms budget).
// Screenshots of the four tabs with the background static (pixel-comparable between builds):
// /sdcard/Android/data/<app id>/files/qa/perf_<tab>.png (adb pull).
import 'dart:io';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:path_provider/path_provider.dart';
import 'package:pdf_nova/app/app.dart';
import 'package:pdf_nova/app/router.dart';
import 'package:pdf_nova/core/database/database.dart';
import 'package:pdf_nova/core/design_system/design_system.dart';
import 'package:pdf_nova/core/files/document_repository.dart';
import 'package:pdf_nova/core/providers.dart';
import 'package:pdf_nova/core/settings/app_settings.dart';
import 'package:pdf/pdf.dart' show PdfPageFormat;
import 'package:pdf/widgets.dart' as pw;
import 'package:pdfrx/pdfrx.dart';

Future<List<int>> _pdf() async {
  final doc = pw.Document();
  for (var p = 0; p < 3; p++) {
    doc.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        build: (_) => pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            pw.Text('Quarterly report — page ${p + 1}', style: pw.TextStyle(fontSize: 22, fontWeight: pw.FontWeight.bold)),
            for (var i = 0; i < 14; i++) pw.Text('Paragraph ${i + 1}. Revenue grew 18% year over year while delivery times fell; the invoice total is due on Nov 07.'),
          ],
        ),
      ),
    );
  }
  return doc.save();
}

double _pct(List<double> sorted, double p) => sorted.isEmpty ? 0 : sorted[math.min(sorted.length - 1, (p * sorted.length).floor())];

Map<String, Object> _summary(List<FrameTiming> t) {
  final build = [for (final f in t) f.buildDuration.inMicroseconds / 1000]..sort();
  final raster = [for (final f in t) f.rasterDuration.inMicroseconds / 1000]..sort();
  const budget = 1000 / 60;
  final jank = t.where((f) => f.buildDuration.inMicroseconds / 1000 > budget || f.rasterDuration.inMicroseconds / 1000 > budget).length;
  String r(double v) => v.toStringAsFixed(1);
  return {
    'frames': t.length,
    'build_p50': r(_pct(build, .5)),
    'build_p90': r(_pct(build, .9)),
    'build_p99': r(_pct(build, .99)),
    'raster_p50': r(_pct(raster, .5)),
    'raster_p90': r(_pct(raster, .9)),
    'raster_p99': r(_pct(raster, .99)),
    'jank_pct': t.isEmpty ? '0.0' : (100 * jank / t.length).toStringAsFixed(1),
  };
}

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  binding.framePolicy = LiveTestWidgetsFlutterBindingFramePolicy.fullyLive;

  testWidgets('frame timings: Home / Files / Tools scroll, editor and scanner open, background animation on vs off', (t) async {
    await t.runAsync(pdfrxFlutterInitialize);
    final db = PdfNovaDatabase(NativeDatabase.memory());
    final repo = DocumentRepository(db);
    final bytes = await t.runAsync(_pdf);
    String? first;
    await t.runAsync(() async {
      for (var i = 0; i < 24; i++) {
        final d = await repo.saveBytes(bytes!, 'Report ${i + 1}.pdf', sourceType: i.isEven ? SourceType.imported : SourceType.scan);
        first ??= d.id;
      }
    });
    final container = ProviderContainer(
      overrides: [
        databaseProvider.overrideWithValue(db),
        initialSettingsProvider.overrideWithValue(const AppSettings(onboardingDone: true, accent: PdfNovaAccent.crimson, themeMode: ThemeMode.light)),
        isPremiumProvider.overrideWithValue(true), // no consent / ad SDK during the run
      ],
    );
    final shotKey = GlobalKey();
    await t.pumpWidget(
      RepaintBoundary(
        key: shotKey,
        child: UncontrolledProviderScope(container: container, child: const PdfNovaApp()),
      ),
    );
    final router = container.read(routerProvider);

    Future<void> wait(int ms) async {
      await Future<void>.delayed(Duration(milliseconds: ms));
      await t.pump();
    }

    final timings = <FrameTiming>[];
    void collect(List<FrameTiming> f) => timings.addAll(f);
    SchedulerBinding.instance.addTimingsCallback(collect);
    final report = <String, Object>{};

    Future<void> segment(String name, Future<void> Function() body) async {
      await wait(600);
      timings.clear();
      await body();
      await wait(1500); // the engine reports timings in batches: let the last one arrive
      final s = _summary(List.of(timings));
      report[name] = s;
      debugPrint('PERF $name ${s.entries.map((e) => '${e.key}=${e.value}').join(' ')}');
    }

    Future<void> scroll() async {
      final list = find.byType(CustomScrollView).first;
      for (var i = 0; i < 3; i++) {
        await t.timedDrag(list, const Offset(0, -700), const Duration(milliseconds: 350));
        await wait(900);
      }
      for (var i = 0; i < 3; i++) {
        await t.timedDrag(list, const Offset(0, 700), const Duration(milliseconds: 350));
        await wait(900);
      }
    }

    router.go('/home');
    await wait(3000); // first build, fonts, thumbnails

    // Static screenshots of the tabs (motion off): the same pixels are expected from build to build.
    final qa = await t.runAsync(() async => Directory('${(await getExternalStorageDirectory())!.path}/qa').create(recursive: true));
    AmbientMotion.debugForce = false;
    for (final tab in ['home', 'files', 'tools', 'settings']) {
      router.go('/$tab');
      await wait(1500);
      await t.runAsync(() async {
        final image = await (shotKey.currentContext!.findRenderObject()! as RenderRepaintBoundary).toImage(pixelRatio: t.view.devicePixelRatio);
        final png = await image.toByteData(format: ui.ImageByteFormat.png);
        await File('${qa!.path}/perf_$tab.png').writeAsBytes(png!.buffer.asUint8List());
        image.dispose();
      });
    }

    for (final anim in [true, false]) {
      AmbientMotion.debugForce = anim;
      final tag = anim ? 'anim_on' : 'anim_off';
      router.go('/home');
      await wait(1200);
      await segment('home_idle_$tag', () => wait(4000));
      report['home_idle_animating_$tag'] = AmbientMotion.activeCount; // decorations animating right then
      debugPrint('PERF home_idle_animating_$tag ${AmbientMotion.activeCount}');
      await segment('home_scroll_$tag', scroll);
      router.go('/files');
      await wait(1200);
      await segment('files_scroll_$tag', scroll);
      router.go('/tools');
      await wait(1200);
      await segment('tools_scroll_$tag', scroll);
      await segment('editor_open_$tag', () async {
        router.push('/editor?doc=$first');
        await wait(3500);
        router.pop();
        await wait(1000);
      });
      await segment('scanner_open_$tag', () async {
        router.push('/scanner');
        await wait(3500);
        router.pop();
        await wait(1000);
      });
    }

    // The natural guard (no forcing): does the jank / battery-saver check keep the animation on this device?
    AmbientMotion.debugForce = null;
    router.go('/home');
    await segment('home_idle_natural', () => wait(6000));
    report['natural_motion_allowed'] = AmbientMotion.allowed.value;
    report['natural_motion_off_reason'] = AmbientMotion.offReason ?? '';
    debugPrint('PERF natural allowed=${AmbientMotion.allowed.value} reason=${AmbientMotion.offReason}');

    SchedulerBinding.instance.removeTimingsCallback(collect);
    binding.reportData = {'perf': report};
    await t.pumpWidget(const SizedBox());
    await wait(500);
  });
}

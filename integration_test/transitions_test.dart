// Page-transition frame cost on a phone (2026-11-19: after the go_router fix, pushes on the Redmi Note 13 paced at
// ~30-40 fps: the dock's live blur cost ~15 ms of raster on every frame where Home moved). Profile build: tool/perf/drive.sh <serial> <log> integration_test/transitions_test.dart
// [--dart-define=PDFNOVA_TRACE=true for the per-widget build/paint aggregation].
// ignore_for_file: avoid_print
import 'dart:io';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:drift/native.dart';
import 'package:flutter/foundation.dart';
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
import 'package:pdf_nova/core/files/document_repository.dart';
import 'package:pdf_nova/core/providers.dart';
import 'package:pdf_nova/core/settings/app_settings.dart';
import 'package:pdfrx/pdfrx.dart';

import 'large_pdf_fixture.dart';

const _trace = bool.fromEnvironment('PDFNOVA_TRACE');

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  binding.framePolicy = LiveTestWidgetsFlutterBindingFramePolicy.fullyLive;

  testWidgets('transitions: frame build / raster cost of each push and pop', (t) async {
    Future<void> wait(int ms) async {
      await Future<void>.delayed(Duration(milliseconds: ms));
      await t.pump();
    }

    await t.runAsync(pdfrxFlutterInitialize);
    final pdf = (await t.runAsync(() async {
      final f = File('${(await getApplicationSupportDirectory()).path}/transitions_12.pdf');
      if (!f.existsSync() || f.lengthSync() == 0) await f.writeAsBytes(await buildLargePdf(pages: 12));
      return f;
    }))!;
    final db = PdfNovaDatabase(NativeDatabase.memory());
    final doc = (await t.runAsync(() => DocumentRepository(db).importFile(pdf, displayName: 'Transitions.pdf', dedupe: false)))!;
    final container = ProviderContainer(overrides: [
      databaseProvider.overrideWithValue(db),
      initialSettingsProvider.overrideWithValue(const AppSettings(onboardingDone: true, localeCode: 'en', themeMode: ThemeMode.light)),
      isPremiumProvider.overrideWithValue(true),
    ]);
    await t.pumpWidget(UncontrolledProviderScope(container: container, child: const PdfNovaApp()));
    final router = container.read(routerProvider);
    router.go('/home');
    await wait(5000); // past the start intro

    final refresh = ui.PlatformDispatcher.instance.displays.first.refreshRate;
    final budget = 1000 / (refresh > 0 ? refresh : 60);
    final timings = <FrameTiming>[];
    SchedulerBinding.instance.addTimingsCallback(timings.addAll);
    double ms(Duration d) => d.inMicroseconds / 1000;
    String pct(List<double> s, double p) => s.isEmpty ? '-' : s[math.min(s.length - 1, (p * s.length).floor())].toStringAsFixed(1);

    Future<void> measure(String name, void Function() act) async {
      await wait(800);
      timings.clear();
      if (_trace) {
        debugProfileBuildsEnabled = true;
        debugProfilePaintsEnabled = true;
        FlutterTimeline.debugCollectionEnabled = true;
        FlutterTimeline.debugReset();
      }
      act();
      await wait(900); // the 450 ms transition + the first frames of the new screen
      if (_trace) {
        final blocks = FlutterTimeline.debugCollect().aggregatedBlocks.toList()..sort((a, b) => b.duration.compareTo(a.duration));
        FlutterTimeline.debugCollectionEnabled = false;
        debugProfileBuildsEnabled = false;
        debugProfilePaintsEnabled = false;
        for (final b in blocks.take(12)) {
          print('TRACE $name ${b.duration.toStringAsFixed(1)} ms x${b.count} ${b.name}');
        }
      }
      await wait(600); // last timing batch
      final f = List.of(timings);
      final build = [for (final x in f) ms(x.buildDuration)]..sort();
      final raster = [for (final x in f) ms(x.rasterDuration)]..sort();
      final total = [for (final x in f) ms(x.totalSpan)]..sort();
      final slow = f.where((x) => ms(x.buildDuration) > budget || ms(x.rasterDuration) > budget).length;
      print('TRANSITION $name frames=${f.length} slow=$slow hz=${refresh.toStringAsFixed(0)} '
          'build_p50=${pct(build, .5)} build_p90=${pct(build, .9)} build_max=${pct(build, 1)} '
          'raster_p50=${pct(raster, .5)} raster_p90=${pct(raster, .9)} raster_max=${pct(raster, 1)} '
          'span_max=${pct(total, 1)} first_build=${f.isEmpty ? '-' : ms(f.first.buildDuration).toStringAsFixed(1)}');
    }

    for (var round = 1; round <= 2; round++) {
      await measure('search_push#$round', () => router.push('/search'));
      await measure('search_pop#$round', router.pop);
      await measure('help_push#$round', () => router.push('/settings/help'));
      await measure('help_pop#$round', router.pop);
      await measure('merge_push#$round', () => router.push('/merge'));
      await measure('merge_pop#$round', router.pop);
      await measure('viewer_push#$round', () => router.push('/viewer?doc=${doc.id}'));
      await measure('viewer_pop#$round', router.pop);
      await measure('tab_files#$round', () => router.go('/files'));
      await measure('tab_home#$round', () => router.go('/home'));
    }
    await t.pumpWidget(const SizedBox());
    await wait(500);
    await db.close();
  });
}

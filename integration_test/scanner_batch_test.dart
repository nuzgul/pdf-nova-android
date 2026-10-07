// Multi-page batch scan, end to end on a device with the real engines: four photos of different pages (the scanner
// benchmark posters: dark desk, Arabic, handwriting, coloured document) are added to a Batch session as the camera
// adds them (addPhoto: upright working copy, automatic corners), then Save scan runs exactly as the user does it
// (Export as PDF, OCR on, Automatic language). The saved PDF is reopened with PDFium: one page per photo in order,
// A4-shaped pages, each page's text layer readable (OCR word recall against the printed text) and the session's
// photos deleted afterwards.
// Inputs: <cache>/qa_batch/<name>.jpg + <name>.json (pushed by the runner: the poster and its truth corners; the app's
// cache dir, since installing the test APK clears code_cache).
// Run: flutter test integration_test/scanner_batch_test.dart -d emulator-5554 --flavor prod --no-uninstall
import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:pdf_nova/app/app.dart';
import 'package:pdf_nova/app/router.dart';
import 'package:pdf_nova/core/database/database.dart';
import 'package:pdf_nova/core/pdf/pdf_ops.dart';
import 'package:pdf_nova/core/providers.dart';
import 'package:pdf_nova/core/scanner/edge_detect.dart';
import 'package:pdf_nova/core/settings/app_settings.dart';
import 'package:pdf_nova/features/scanner/scan_session.dart';
import 'package:path_provider/path_provider.dart';
import 'package:pdfrx/pdfrx.dart';

import 'scanner_content.dart';

// ignore: avoid_print
void log(String s) => print('[scan-batch] $s');

Future<void> settle(WidgetTester t, [int ms = 1000]) async {
  for (var i = 0; i < ms ~/ 250; i++) {
    await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 250)));
    await t.pump();
  }
}

const order = ['whiteOnBlack', 'printedArabic', 'handwriting', 'colouredDocument'];

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('batch: 4 photos → automatic corners → Save scan with OCR → reopened PDF', (t) async {
    final container = ProviderContainer(
      overrides: [
        databaseProvider.overrideWithValue(PdfNovaDatabase(NativeDatabase.memory())),
        initialSettingsProvider.overrideWithValue(const AppSettings(onboardingDone: true, themeMode: ThemeMode.light)),
        isPremiumProvider.overrideWithValue(true), // no ad or credit prompt between the steps under test
      ],
    );
    await t.pumpWidget(UncontrolledProviderScope(container: container, child: const PdfNovaApp()));
    await settle(t, 1500);
    final dir = Directory('${(await t.runAsync(getTemporaryDirectory))!.path}/qa_batch');
    expect(dir.existsSync(), isTrue, reason: 'pushed inputs in ${dir.path}');

    final session = container.read(scanSessionProvider.notifier)..start(ScanMode.batch);
    final contents = <String>[];
    for (final name in order) {
      final meta = jsonDecode(File('${dir.path}/$name.json').readAsStringSync()) as Map<String, Object?>;
      contents.add(meta['content']! as String);
      final truth = Quad.fromList([
        for (final p in meta['truth']! as List)
          for (final v in p as List) (v as num).toDouble(),
      ]);
      final tmp = await t.runAsync(() => File('${dir.path}/$name.jpg').copy('${Directory.systemTemp.path}/batch_$name.jpg'));
      final sw = Stopwatch()..start();
      final id = await t.runAsync(() => session.addPhoto(tmp!.path, awaitDetection: true));
      final page = container.read(scanSessionProvider).pages.firstWhere((p) => p.id == id);
      final err = page.edit.quad.maxCornerDistance(truth) * 100;
      log('$name: corners ${page.autoDetected ? 'detected' : 'NOT detected'} in ${sw.elapsedMilliseconds} ms, max corner error ${err.toStringAsFixed(2)} % of the frame');
      expect(page.autoDetected, isTrue, reason: '$name: corners found');
      expect(err, lessThan(2), reason: '$name: corners on the page');
    }
    final photos = [for (final p in container.read(scanSessionProvider).pages) p.photoPath];
    expect(photos, hasLength(4));

    // Save scan, as the user does it: OCR is opt-in, so turn on Make searchable (Automatic language), then Export as PDF.
    final router = container.read(routerProvider);
    router.push('/scan-export');
    await settle(t, 1500);
    await t.tap(find.text('Make searchable (OCR)'));
    await settle(t, 500);
    final sw = Stopwatch()..start();
    await t.tap(find.text('Export as PDF'));
    for (var i = 0; i < 600 && find.text('Done').evaluate().isEmpty; i++) {
      await settle(t, 500);
    }
    log('Save scan (4 pages, process + OCR + verify) took ${(sw.elapsedMilliseconds / 1000).toStringAsFixed(1)} s');
    expect(find.text('Done'), findsWidgets, reason: 'the export finished');
    final partly = find.text("Some pages aren't searchable").evaluate().isNotEmpty;
    log('result screen: ${partly ? 'partly searchable notice shown' : 'no notice (every page searchable)'}');

    final docs = await t.runAsync(() => container.read(documentRepositoryProvider).watch().first);
    final saved = docs!.first;
    log('saved ${saved.displayName} (${saved.sizeBytes} bytes) source ${saved.sourceType}');
    expect(saved.sourceType, 'ocr', reason: 'the scan was saved with its text layer');
    await t.runAsync(() async {
      final pdf = await PdfDocument.openFile(saved.path);
      try {
        expect(pdf.pages, hasLength(4), reason: 'one page per photo');
        for (final (i, page) in pdf.pages.indexed) {
          final aspect = page.height / page.width;
          final text = await pageText(page);
          final recall = wordRecall(truthOf(contents[i]), text);
          log(
            'page ${i + 1} (${order[i]}, ${contents[i]}): ${page.width.round()}×${page.height.round()} pt, aspect ${aspect.toStringAsFixed(3)} (A4 1.414), text layer ${text.length} chars, word recall ${(recall * 100).toStringAsFixed(1)} %',
          );
          expect((aspect - math.sqrt2).abs(), lessThan(.06), reason: 'page ${i + 1} has the page proportions, not the photo frame');
          if (contents[i] == 'latin') expect(recall, greaterThan(.8), reason: 'page ${i + 1} is searchable');
          // The coloured poster is a soft photo (scene blur 3, 19 px text): ML Kit reads about a third of it; the
          // layer must hold what was read, not the guesses of another engine.
          if (contents[i] == 'coloured') expect(recall, greaterThan(.3), reason: 'page ${i + 1} keeps its Latin text');
          if (contents[i] == 'arabic') expect(isArabicPage(text), isTrue, reason: 'page ${i + 1} has its Arabic text layer');
          // Handwriting is not read by the engines; Automatic's guess at it is kept only if it verifies.
          if (contents[i] == 'handwriting') expect(partly || text.trim().isNotEmpty, isTrue, reason: 'an unverified page is reported');
        }
      } finally {
        await pdf.dispose();
      }
    });
    await t.ensureVisible(find.text('Done').last); // the success page scrolls: Done sits below the result card
    await t.pump();
    await t.tap(find.text('Done').last);
    await settle(t, 2500);
    expect(container.read(scanSessionProvider).pages, isEmpty, reason: 'Done ends the session');
    expect(photos.where((p) => File(p).existsSync()), isEmpty, reason: 'the session photos are deleted when it ends');
  }, timeout: const Timeout(Duration(minutes: 15)));
}

bool isArabicPage(String text) => RegExp('[؀-ۿ]').allMatches(text).length > 40;

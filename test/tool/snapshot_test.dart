// Dev tool: renders one app route with real fonts to a PNG, to compare with its Stitch reference.
//   SNAP=settings SNAP_ROUTE=/settings flutter test test/tool/snapshot_test.dart --update-goldens
//   SNAP=find SNAP_ROUTE=/find-replace?doc={doc} …   ({doc} = a seeded 3-page sample PDF)
// Options: SNAP_W / SNAP_H (dp, default 390 × 2600), SNAP_PRO=1, SNAP_LANG=de, SNAP_TOOLS_GRID=1, SNAP_LIGHT=1, SNAP_TYPE=text, SNAP_WAIT=n,
// SNAP_TAP=label; {doc2} = a revised copy of the sample.
// → test/tool/snap_<SNAP>.png (git-ignored). Skipped in normal test runs.
import 'dart:async';
import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:pdf_nova/app/app_lock_gate.dart';
import 'package:pdf_nova/app/router.dart';
import 'package:pdf_nova/core/ads/ad_provider.dart';
import 'package:pdf_nova/core/database/database.dart';
import 'package:pdf_nova/core/design_system/design_system.dart';
import 'package:pdf_nova/core/files/document_repository.dart';
import 'package:pdf_nova/core/providers.dart';
import 'package:pdf_nova/core/security/app_lock.dart';
import 'package:pdf_nova/core/settings/app_settings.dart';
import 'package:pdf_nova/l10n/generated/app_localizations.dart';
import 'package:pdf/pdf.dart' show PdfPageFormat;
import 'package:pdf/widgets.dart' as pw;
import 'package:pdfrx/pdfrx.dart';

import '../widget/screen_harness.dart';

final _env = Platform.environment;

/// [revised]: a second version with a few edits (the {doc2} of Compare).
Future<Uint8List> _samplePdf({bool revised = false}) async {
  final doc = pw.Document();
  for (final (i, title) in ['Quarterly Financial Report', 'Operations Review', 'Appendix', if (revised) 'Addendum'].indexed) {
    doc.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        build: (_) => pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            pw.Text(title, style: const pw.TextStyle(fontSize: 22)),
            pw.SizedBox(height: 12),
            // SNAP_FORM=1: AcroForm fields on the first page (Fill forms).
            if (_env['SNAP_FORM'] == '1' && i == 0)
              pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  for (final n in ['Full name', 'Email', 'Company', 'Date'])
                    pw.Padding(
                      padding: const pw.EdgeInsets.only(bottom: 6),
                      child: pw.Row(
                        children: [
                          pw.SizedBox(width: 90, child: pw.Text(n)),
                          pw.TextField(name: n, width: 200, height: 18),
                        ],
                      ),
                    ),
                  pw.Row(
                    children: [
                      pw.Checkbox(name: 'Agree to terms', value: false),
                      pw.SizedBox(width: 6),
                      pw.Text('Agree to terms'),
                    ],
                  ),
                ],
              ),
            // SNAP_IMAGES=1: an embedded raster per page (Extract images).
            if (_env['SNAP_IMAGES'] == '1')
              pw.Image(
                pw.RawImage(
                  width: 480 - i * 120,
                  height: 320,
                  bytes: Uint8List.fromList([
                    for (var y = 0; y < 320; y++)
                      for (var x = 0; x < 480 - i * 120; x++) ...[x * 255 ~/ (480 - i * 120), y * 255 ~/ 320, 120 + i * 60, 255],
                  ]),
                ),
                height: 120,
              ),
            for (var p = 0; p < 6; p++)
              pw.Padding(
                padding: const pw.EdgeInsets.only(bottom: 8),
                child: pw.Text(
                  revised && p == 2
                      ? 'Page ${i + 1}, paragraph ${p + 1}. Revenue grew 21% year over year. The invoice total is \$7,500.00 due on Nov 30, 2026 with a 2% early settlement discount.'
                      : 'Page ${i + 1}, paragraph ${p + 1}. Revenue grew 18% year over year while delivery times fell. The invoice total is \$5,400.00 due on Nov 07, 2026.',
                ),
              ),
          ],
        ),
      ),
    );
  }
  return doc.save();
}

void main() {
  final which = _env['SNAP'];
  setUpAll(() async {
    if (which == null) return;
    Pdfrx.pdfiumModulePath = File('build/native_assets/windows/pdfium.dll').absolute.path;
    await pdfrxInitialize();
  });

  testWidgets('snapshot', skip: which == null, (t) async {
    await loadRealFonts();
    final icons = FontLoader('MaterialIcons')
      ..addFont(Future.value(File('${Platform.environment['FLUTTER_ROOT']}/bin/cache/artifacts/material_fonts/materialicons-regular.otf').readAsBytesSync()).then((b) => ByteData.view(b.buffer)));
    await icons.load();
    final size = Size(double.parse(_env['SNAP_W'] ?? '390'), double.parse(_env['SNAP_H'] ?? '2600'));
    final db = PdfNovaDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    final repo = DocumentRepository(db, rootOverride: Directory.systemTemp.createTempSync('pdf_nova_snap'));
    final bytes = await t.runAsync(_samplePdf);
    final docId = (await t.runAsync(() => repo.saveBytes(bytes!, 'Quarterly_Financial_Report_2026.pdf', sourceType: SourceType.imported)))!.id;
    final route = _env['SNAP_ROUTE'] ?? '/$which';
    final doc2 = route.contains('{doc2}')
        ? (await t.runAsync(() async => repo.saveBytes(await _samplePdf(revised: true), 'Quarterly_Financial_Report_2026_v2.pdf', sourceType: SourceType.imported)))!.id
        : '';
    // MediaQuery reports a real phone (so screen-relative heights and column counts are the phone's), while the
    // surface is as tall as the capture.
    t.view.devicePixelRatio = 1;
    t.view.physicalSize = Size(size.width, 844);
    addTearDown(t.view.reset);
    await t.binding.setSurfaceSize(size);
    // Camera screens: the permission request never answers, so the scanner stays in its "starting" layout.
    t.binding.defaultBinaryMessenger.setMockMethodCallHandler(const MethodChannel('flutter.baseflow.com/permissions/methods'), (_) => Completer<Object?>().future);
    t.binding.defaultBinaryMessenger.setMockMethodCallHandler(const MethodChannel('flutter_tts'), (_) async => 1); // AI screens stop speech on dispose
    final key = GlobalKey();
    final settings = AppSettings(onboardingDone: true, toolsGrid: _env['SNAP_TOOLS_GRID'] == '1', themeMode: _env['SNAP_LIGHT'] == '1' ? ThemeMode.light : ThemeMode.system);
    GoRouter? router;
    await t.pumpWidget(
      ProviderScope(
        overrides: [
          databaseProvider.overrideWithValue(db),
          documentRepositoryProvider.overrideWithValue(repo),
          initialSettingsProvider.overrideWithValue(settings),
          adProviderProvider.overrideWithValue(TestAdProvider()),
          consentServiceProvider.overrideWithValue(FakeConsent()),
          isPremiumProvider.overrideWithValue(_env['SNAP_PRO'] == '1'),
          appLockAuthProvider.overrideWithValue(FakeLock(supports: LockSupport.biometrics)),
        ],
        child: Consumer(
          builder: (context, ref, _) {
            router = ref.watch(routerProvider);
            return MaterialApp.router(
              theme: buildPdfNovaTheme(Brightness.light, accent: ref.watch(settingsProvider).accent),
              locale: Locale(_env['SNAP_LANG'] ?? 'en'),
              supportedLocales: AppLocalizations.supportedLocales,
              localizationsDelegates: const [AppLocalizations.delegate, GlobalMaterialLocalizations.delegate, GlobalWidgetsLocalizations.delegate, GlobalCupertinoLocalizations.delegate],
              routerConfig: router,
              builder: (context, child) => RepaintBoundary(
                key: key,
                child: MediaQuery(data: MediaQuery.of(context).copyWith(disableAnimations: true), child: child!),
              ),
            );
          },
        ),
      ),
    );
    router!.go(route.replaceAll('{doc2}', doc2).replaceAll('{doc}', docId));
    for (var i = 0; i < 14; i++) {
      await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 60)));
      await t.pump(const Duration(milliseconds: 120));
    }
    // SNAP_WAIT=n: n more real-time waits (pages loaded through isolates).
    for (var i = 0; i < int.parse(_env['SNAP_WAIT'] ?? '0'); i++) {
      await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 200)));
      await t.pump(const Duration(milliseconds: 120));
    }
    // SNAP_TYPE=text: typed into the first text field (e.g. the Find box) before the capture.
    if (_env['SNAP_TYPE'] case final text?) {
      await t.enterText(find.byType(TextField).first, text);
      for (var i = 0; i < 40; i++) {
        await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 150)));
        await t.pump(const Duration(milliseconds: 120));
      }
    }
    // SNAP_TAP=label: taps the first widget showing that text (e.g. "Compare") and lets the work finish.
    if (_env['SNAP_TAP'] case final label?) {
      await t.tap(find.text(label).last);
      for (var i = 0; i < 40; i++) {
        await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 150)));
        await t.pump(const Duration(milliseconds: 120));
      }
    }
    await expectLater(find.byKey(key), matchesGoldenFile('snap_$which.png'));
    await t.pumpWidget(const SizedBox());
    await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 200)));
    await t.pump(const Duration(seconds: 2));
  });
}

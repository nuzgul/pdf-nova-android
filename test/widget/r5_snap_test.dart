// Dev tool (skipped in normal runs): renders main screens in light and dark with real fonts to PNGs, to review the
// visual identity (red primary, surfaces, background family).
//   R5SNAP=<out dir> [R5SNAP_ONLY=home,files] flutter test test/widget/r5_snap_test.dart
import 'dart:async';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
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

import 'screen_harness.dart';

final _env = Platform.environment;

const _screens = {'home': '/home', 'files': '/files', 'tools': '/tools', 'watermark': '/design?type=watermark&doc={doc}', 'read_aloud': '/read-aloud?doc={doc}', 'settings': '/settings', 'viewer': '/viewer?doc={doc}'};

Future<Uint8List> _pdf() async {
  final doc = pw.Document();
  for (final title in ['Quarterly Financial Report', 'Operations Review']) {
    doc.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        build: (_) => pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            pw.Text(title, style: const pw.TextStyle(fontSize: 22)),
            for (var p = 0; p < 6; p++) pw.Text('Paragraph ${p + 1}. Revenue grew 18% year over year while delivery times fell.'),
          ],
        ),
      ),
    );
  }
  return doc.save();
}

void main() {
  final out = _env['R5SNAP'];
  setUpAll(() async {
    if (out == null) return;
    Pdfrx.pdfiumModulePath = File('build/native_assets/windows/pdfium.dll').absolute.path;
    await pdfrxInitialize();
  });

  for (final dark in [false, true]) {
    for (final MapEntry(key: name, value: route) in _screens.entries) {
      final only = _env['R5SNAP_ONLY']?.split(',');
      testWidgets('snap $name ${dark ? 'dark' : 'light'}', skip: out == null || (only != null && !only.contains(name)), (t) async {
        await loadRealFonts();
        final icons = FontLoader('MaterialIcons')
          ..addFont(Future.value(File('${Platform.environment['FLUTTER_ROOT']}/bin/cache/artifacts/material_fonts/materialicons-regular.otf').readAsBytesSync()).then((b) => ByteData.view(b.buffer)));
        await icons.load();
        final h = double.parse(_env['R5SNAP_H'] ?? '1700');
        final db = PdfNovaDatabase(NativeDatabase.memory());
        addTearDown(db.close);
        final repo = DocumentRepository(db, rootOverride: Directory.systemTemp.createTempSync('pdf_nova_r5snap'));
        final bytes = await t.runAsync(_pdf);
        final docId = (await t.runAsync(() => repo.saveBytes(bytes!, 'Quarterly_Financial_Report_2026.pdf', sourceType: SourceType.imported)))!.id;
        await t.runAsync(() => repo.saveBytes(bytes!, 'Scan 2026-10-01.pdf', sourceType: SourceType.scan));
        await t.runAsync(() => repo.saveBytes(bytes!, 'Lease contract.pdf', sourceType: SourceType.signed));
        t.view.devicePixelRatio = 1;
        t.view.physicalSize = const Size(390, 844);
        addTearDown(t.view.reset);
        await t.binding.setSurfaceSize(Size(390, h));
        t.binding.defaultBinaryMessenger.setMockMethodCallHandler(const MethodChannel('flutter.baseflow.com/permissions/methods'), (_) => Completer<Object?>().future);
        t.binding.defaultBinaryMessenger.setMockMethodCallHandler(const MethodChannel('flutter_tts'), (_) async => 1);
        final cache = Directory.systemTemp.createTempSync('pdf_nova_r5cache');
        t.binding.defaultBinaryMessenger.setMockMethodCallHandler(const MethodChannel('plugins.flutter.io/path_provider'), (_) async => cache.path);
        final key = GlobalKey();
        GoRouter? router;
        await t.pumpWidget(
          ProviderScope(
            overrides: [
              databaseProvider.overrideWithValue(db),
              documentRepositoryProvider.overrideWithValue(repo),
              initialSettingsProvider.overrideWithValue(AppSettings(onboardingDone: true, accent: PdfNovaAccent.crimson, themeMode: dark ? ThemeMode.dark : ThemeMode.light)),
              adProviderProvider.overrideWithValue(TestAdProvider()),
              consentServiceProvider.overrideWithValue(FakeConsent()),
              isPremiumProvider.overrideWithValue(false),
              appLockAuthProvider.overrideWithValue(FakeLock(supports: LockSupport.biometrics)),
            ],
            child: Consumer(
              builder: (context, ref, _) {
                router = ref.watch(routerProvider);
                return MaterialApp.router(
                  theme: buildPdfNovaTheme(Brightness.light, accent: ref.watch(settingsProvider).accent),
                  darkTheme: buildPdfNovaTheme(Brightness.dark, accent: ref.watch(settingsProvider).accent),
                  themeMode: dark ? ThemeMode.dark : ThemeMode.light,
                  locale: const Locale('en'),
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
        router!.go(route.replaceAll('{doc}', docId));
        for (var i = 0; i < 16; i++) {
          await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 80)));
          await t.pump(const Duration(milliseconds: 120));
        }
        final boundary = key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
        final image = await t.runAsync(() => boundary.toImage());
        final png = await t.runAsync(() => image!.toByteData(format: ui.ImageByteFormat.png));
        File('$out/r5_${name}_${dark ? 'dark' : 'light'}.png').writeAsBytesSync(png!.buffer.asUint8List());
        await t.pumpWidget(const SizedBox());
        await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 200)));
        await t.pump(const Duration(seconds: 2));
      });
    }
  }
}

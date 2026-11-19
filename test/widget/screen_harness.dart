import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pdf_nova/app/app_lock_gate.dart';
import 'package:pdf_nova/core/ads/ad_provider.dart';
import 'package:pdf_nova/core/ads/consent_service.dart';
import 'package:pdf_nova/core/database/database.dart';
import 'package:pdf_nova/core/design_system/design_system.dart';
import 'package:pdf_nova/core/files/document_repository.dart';
import 'package:pdf_nova/core/providers.dart';
import 'package:pdf_nova/core/security/app_lock.dart';
import 'package:pdf_nova/core/settings/app_settings.dart';
import 'package:pdf_nova/l10n/generated/app_localizations.dart';

class FakeConsent extends ConsentService {
  @override
  bool get canRequestAds => false;
  @override
  Future<void> gatherAndInitialize() async {}
  @override
  Future<bool> privacyOptionsRequired() async => false;
}

/// The device's lock as a test controls it.
class FakeLock implements AppLockAuth {
  FakeLock({this.supports = LockSupport.biometrics, this.passes = true});
  LockSupport supports;
  bool passes;
  int prompts = 0;
  @override
  Future<LockSupport> support() async => supports;
  @override
  Future<bool> authenticate(String reason) async {
    prompts++;
    return passes;
  }
}

/// Pumps [screen] like the app shows it: in-memory library, PDF NOVA theme (with the settings' accent), a
/// [size] phone, [textScale] and [locale]. Returns the database so a test can seed or read it.
Future<PdfNovaDatabase> pumpScreen(
  WidgetTester t,
  Widget screen, {
  Size size = const Size(360, 800),
  double textScale = 1,
  Locale locale = const Locale('en'),
  bool premium = false,
  AppSettings settings = const AppSettings(onboardingDone: true),
  AppLockAuth? lock,
  PdfNovaDatabase? db,
  AdProvider? ads,
  ConsentService? consent,
  Future<void> Function(PdfNovaDatabase db, DocumentRepository repo)? seed,
  List overrides = const [],
}) async {
  final database = db ?? PdfNovaDatabase(NativeDatabase.memory());
  if (db == null) addTearDown(database.close);
  final dir = Directory.systemTemp.createTempSync('pdf_nova_screen');
  addTearDown(() {
    try {
      dir.deleteSync(recursive: true);
    } on FileSystemException {
      // a PDF still open in PDFium (Windows locks it); the OS temp dir is cleaned anyway
    }
  });
  final repo = DocumentRepository(database, rootOverride: dir);
  if (seed != null) await t.runAsync(() => seed(database, repo));
  await t.binding.setSurfaceSize(size);
  addTearDown(() => t.binding.setSurfaceSize(null));
  await t.pumpWidget(
    ProviderScope(
      overrides: [
        databaseProvider.overrideWithValue(database),
        documentRepositoryProvider.overrideWithValue(repo),
        initialSettingsProvider.overrideWithValue(settings),
        adProviderProvider.overrideWithValue(ads ?? TestAdProvider()),
        consentServiceProvider.overrideWithValue(consent ?? FakeConsent()),
        isPremiumProvider.overrideWithValue(premium),
        appLockAuthProvider.overrideWithValue(lock ?? FakeLock()),
        ...overrides,
      ],
      child: Consumer(
        builder: (context, ref, _) => MaterialApp(
          theme: buildPdfNovaTheme(Brightness.light, accent: ref.watch(settingsProvider.select((s) => s.accent))),
          darkTheme: buildPdfNovaTheme(Brightness.dark, accent: ref.watch(settingsProvider.select((s) => s.accent))),
          themeMode: ref.watch(settingsProvider.select((s) => s.themeMode)),
          locale: locale,
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: const [AppLocalizations.delegate, GlobalMaterialLocalizations.delegate, GlobalWidgetsLocalizations.delegate, GlobalCupertinoLocalizations.delegate],
          home: MediaQuery(
            data: MediaQueryData(size: size, textScaler: TextScaler.linear(textScale), disableAnimations: true),
            child: screen,
          ),
        ),
      ),
    ),
  );
  for (var i = 0; i < 4; i++) {
    await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 20)));
    await t.pump(const Duration(milliseconds: 50));
  }
  return database;
}

/// Loads PDF NOVA's real fonts (Inter in its four weights, Noto Naskh for Arabic): widget tests otherwise draw
/// every glyph as a square box about twice as wide as Inter's, which says nothing about how text fits.
Future<void> loadRealFonts() async {
  final inter = FontLoader('Inter');
  for (final w in ['Regular', 'Medium', 'SemiBold', 'Bold']) {
    inter.addFont(rootBundle.load('assets/fonts/Inter-$w.ttf'));
  }
  await inter.load();
  await (FontLoader('Noto Naskh Arabic')..addFont(rootBundle.load('assets/fonts/NotoNaskhArabic-Regular.ttf'))).load();
}

/// Pumps frames ([step] of fake time each) and lets real I/O run until [done] is true or [timeout] of REAL time has
/// passed (then returns false; the test's own expectation reports what is missing). Waits are bounded by time, never by
/// a count of rounds: under full-suite load real I/O (PDFium, files, the database, isolates) is many times slower, and a
/// round-count cap was the cause of the suite's load flakes (round 23).
Future<bool> pumpUntil(WidgetTester t, bool Function() done, {Duration step = const Duration(milliseconds: 60), Duration timeout = const Duration(seconds: 30)}) async {
  final sw = Stopwatch()..start();
  while (!done()) {
    if (sw.elapsed > timeout) return false;
    await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 15)));
    await t.pump(step);
  }
  return true;
}

/// Unmounts the screen and lets the library's stream timers finish, so a test ends without pending timers.
Future<void> closeScreen(WidgetTester t) async {
  await t.pumpWidget(const SizedBox());
  await t.pump(const Duration(milliseconds: 10));
}

final _letter = RegExp(r'\p{L}', unicode: true);

/// Every piece of text on screen whose lines break inside a word ("Unlimite|d"), as "text @ break".
List<String> midWordBreaks(WidgetTester t) {
  final out = <String>[];
  for (final e in find.byType(RichText, skipOffstage: false).evaluate()) {
    final p = e.renderObject as RenderParagraph?;
    if (p == null || !p.hasSize || p.size.width <= 0) continue;
    final text = p.text.toPlainText(includeSemanticsLabels: false, includePlaceholders: false);
    if (text.length < 2) continue;
    // Two neighbouring letters drawn on different lines = a word broken in two.
    double? top(int i) {
      final boxes = p.getBoxesForSelection(TextSelection(baseOffset: i, extentOffset: i + 1));
      return boxes.isEmpty ? null : boxes.first.top;
    }

    double? prev = top(0);
    for (var i = 1; i < text.length; i++) {
      final cur = top(i);
      if (prev != null && cur != null && (cur - prev).abs() > 2 && _letter.hasMatch(text[i - 1]) && _letter.hasMatch(text[i])) out.add('"$text" @ $i');
      prev = cur;
    }
  }
  return out;
}

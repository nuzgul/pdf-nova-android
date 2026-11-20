// go_router 18 recognises `material_ui`'s MaterialApp, not the `flutter/material` one this app uses, so routes with a
// plain `builder` became NoTransitionPage (0 ms: no page transition, no Hero flight; seen on the Redmi 2026-11-19).
// Pushed screens must get Flutter's MaterialPage and the theme's Android transition.
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pdf_nova/app/app.dart';
import 'package:pdf_nova/app/app_lock_gate.dart';
import 'package:pdf_nova/app/router.dart';
import 'package:pdf_nova/core/ads/ad_provider.dart';
import 'package:pdf_nova/core/database/database.dart';
import 'package:pdf_nova/core/providers.dart';
import 'package:pdf_nova/core/settings/app_settings.dart';
import 'package:pdf_nova/features/home/search_screen.dart';
import 'package:pdf_nova/features/settings/info_screens.dart';

import 'screen_harness.dart';

void main() {
  testWidgets('pushed screens animate: MaterialPage with the theme transition, not a 0 ms page', (t) async {
    final db = PdfNovaDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    await t.binding.setSurfaceSize(const Size(412, 900));
    addTearDown(() => t.binding.setSurfaceSize(null));
    final container = ProviderContainer(overrides: [
      databaseProvider.overrideWithValue(db),
      initialSettingsProvider.overrideWithValue(const AppSettings(onboardingDone: true, themeMode: ThemeMode.light)),
      adProviderProvider.overrideWithValue(TestAdProvider()),
      consentServiceProvider.overrideWithValue(FakeConsent()),
      isPremiumProvider.overrideWithValue(true),
      appLockAuthProvider.overrideWithValue(FakeLock()),
    ]);
    addTearDown(container.dispose);
    Future<void> settle([int ms = 600]) async {
      for (var i = 0; i < ms ~/ 100; i++) {
        await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 10)));
        await t.pump(const Duration(milliseconds: 100));
      }
    }

    await t.pumpWidget(UncontrolledProviderScope(container: container, child: const PdfNovaApp()));
    await settle(4000); // past the start intro

    for (final (path, screen) in [('/settings/help', HelpScreen), ('/search', SearchScreen)]) {
      container.read(routerProvider).push(path);
      await t.pump();
      await t.pump(const Duration(milliseconds: 16));
      final route = ModalRoute.of(t.element(find.byType(screen)))!;
      expect(route.settings, isA<MaterialPage<void>>(), reason: path);
      expect(route.transitionDuration, const Duration(milliseconds: 450), reason: '$path: the Android page transition');
      expect(route.animation!.value, lessThan(1.0), reason: '$path: still mid-transition one frame after the push');
      await settle(800);
      container.read(routerProvider).pop();
      await settle(800);
    }
    // The dock: no live blur on Android (it cost ~15 ms of raster per moving frame), a near-opaque fill instead.
    final dock = t.widget<BackdropFilter>(find.byType(BackdropFilter).last);
    expect(dock.enabled, isFalse, reason: 'Android dock: no live blur');
    await t.pumpWidget(const SizedBox());
    await t.pump(const Duration(seconds: 10)); // the start's own timers run out
  });
}

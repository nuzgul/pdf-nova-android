// Round 8 #64 #65, the Free plan's start: consent is gathered and the ads SDK started whatever decides the plan
// (the device flows override the Pro gate itself: the start used to wait forever for an entitlement nobody listened
// to), and the 15 s session clock of the first interstitial runs from the app's start (the coordinator was created
// at the first ad decision, so a tool's Done right after the first export saw "active 0s").
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pdf_nova/app/app.dart';
import 'package:pdf_nova/app/app_lock_gate.dart';
import 'package:pdf_nova/core/ads/ad_provider.dart';
import 'package:pdf_nova/core/database/database.dart';
import 'package:pdf_nova/core/providers.dart';
import 'package:pdf_nova/core/settings/app_settings.dart';

import 'screen_harness.dart';

class _CountingConsent extends FakeConsent {
  int gathers = 0;
  @override
  Future<void> gatherAndInitialize() async => gathers++;
}

Future<(ProviderContainer, _CountingConsent)> _start(WidgetTester t, {required bool premium}) async {
  final db = PdfNovaDatabase(NativeDatabase.memory());
  addTearDown(db.close);
  await t.binding.setSurfaceSize(const Size(412, 900));
  addTearDown(() => t.binding.setSurfaceSize(null));
  final consent = _CountingConsent();
  final container = ProviderContainer(
    overrides: [
      databaseProvider.overrideWithValue(db),
      initialSettingsProvider.overrideWithValue(const AppSettings(onboardingDone: true, themeMode: ThemeMode.light)),
      adProviderProvider.overrideWithValue(TestAdProvider()),
      consentServiceProvider.overrideWithValue(consent),
      isPremiumProvider.overrideWithValue(premium),
      appLockAuthProvider.overrideWithValue(FakeLock()),
    ],
  );
  addTearDown(container.dispose);
  await t.pumpWidget(UncontrolledProviderScope(container: container, child: const PdfNovaApp()));
  for (var i = 0; i < 30; i++) {
    await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 20)));
    await t.pump(const Duration(milliseconds: 100));
  }
  return (container, consent);
}

Future<void> _stop(WidgetTester t) async {
  await t.pumpWidget(const SizedBox());
  await t.pump(const Duration(seconds: 10)); // the start's own timers (intro, sync schedule) run out
}

void main() {
  testWidgets('Free start: consent gathered once, and the session clock already running', (t) async {
    final (container, consent) = await _start(t, premium: false);
    expect(consent.gathers, 1, reason: 'the Free start asks for consent and starts the ads SDK');
    expect(container.exists(monetizationCoordinatorProvider), isTrue, reason: 'the session clock starts with the app, not at the first ad decision');
    await _stop(t);
  });

  testWidgets('Pro start: no consent form, no ads SDK', (t) async {
    final (_, consent) = await _start(t, premium: true);
    expect(consent.gathers, 0);
    await _stop(t);
  });
}

// Round 9 #25 on a device: the quick-actions notification is posted by the app itself at start, with the default
// settings (onboarding done, nothing changed). The runner watches `dumpsys notification` while this waits.
// Run: flutter test integration_test/r9_quick_actions_test.dart -d emulator-5554 --flavor prod --no-uninstall
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:pdf_nova/app/app.dart';
import 'package:pdf_nova/app/router.dart';
import 'package:pdf_nova/core/database/database.dart';
import 'package:pdf_nova/core/providers.dart';
import 'package:pdf_nova/core/services/platform_bridge.dart';
import 'package:pdf_nova/core/settings/app_settings.dart';

// ignore: avoid_print
void log(String s) => print('[r9qa] $s');

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('quick actions: posted by default at start, no settings change', (t) async {
    final db = PdfNovaDatabase(NativeDatabase.memory());
    final container = ProviderContainer(
      overrides: [
        databaseProvider.overrideWithValue(db),
        initialSettingsProvider.overrideWithValue(const AppSettings(onboardingDone: true)),
        isPremiumProvider.overrideWithValue(true),
      ],
    );
    await t.pumpWidget(UncontrolledProviderScope(container: container, child: const PdfNovaApp()));
    for (var i = 0; i < 40; i++) {
      await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 250)));
      await t.pump();
    }
    final s = container.read(settingsProvider);
    log('settings: onboardingDone ${s.onboardingDone}, quickActions ${s.quickActions}; navigator context ${rootNavigatorKey.currentContext != null}');
    log('notifications allowed: ${await t.runAsync(PlatformBridge.instance.notificationsAllowed)}');
    log('QUICK ACTIONS CHECK');
    // The runner looks at dumpsys now.
    for (var i = 0; i < 60; i++) {
      await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 250)));
      await t.pump();
    }
    await t.pumpWidget(const SizedBox());
  });
}

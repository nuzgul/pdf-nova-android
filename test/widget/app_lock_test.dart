import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pdf_nova/app/app_lock_gate.dart';
import 'package:pdf_nova/core/design_system/design_system.dart';
import 'package:pdf_nova/core/providers.dart';
import 'package:pdf_nova/core/security/app_lock.dart';
import 'package:pdf_nova/core/services/platform_bridge.dart';
import 'package:pdf_nova/core/settings/app_settings.dart';
import 'package:pdf_nova/l10n/generated/app_localizations.dart';

import 'screen_harness.dart' show FakeLock;

Future<void> _pump(WidgetTester t, FakeLock lock, {bool enabled = true}) async {
  await t.pumpWidget(
    ProviderScope(
      overrides: [
        initialSettingsProvider.overrideWithValue(AppSettings(onboardingDone: true, appLock: enabled)),
        appLockAuthProvider.overrideWithValue(lock),
      ],
      child: MaterialApp(
        theme: buildPdfNovaTheme(Brightness.light),
        localizationsDelegates: const [AppLocalizations.delegate, GlobalMaterialLocalizations.delegate, GlobalWidgetsLocalizations.delegate, GlobalCupertinoLocalizations.delegate],
        supportedLocales: AppLocalizations.supportedLocales,
        builder: (context, child) => AppLockGate(grace: const Duration(milliseconds: 200), child: child!),
        home: const Scaffold(body: Text('My documents')),
      ),
    ),
  );
  await t.pump();
  await t.pump();
}

void _lifecycle(WidgetTester t, AppLifecycleState s) => t.binding.handleAppLifecycleStateChanged(s);

class _ThrowingLock extends FakeLock {
  _ThrowingLock() : super(passes: false);
  @override
  Future<LockSupport> support() async => throw PlatformException(code: 'error');
}

void main() {
  testWidgets('on launch: nothing shows until the device check passes', (t) async {
    final lock = FakeLock(passes: false);
    await _pump(t, lock);
    expect(lock.prompts, 1, reason: 'the system prompt opens by itself');
    expect(find.text('PDF NOVA is locked'), findsOneWidget);
    expect(find.text('My documents').hitTestable(), findsNothing);
    lock.passes = true;
    await t.tap(find.text('Unlock'));
    await t.pump();
    await t.pump();
    expect(find.text('PDF NOVA is locked'), findsNothing);
    expect(find.text('My documents').hitTestable(), findsOneWidget);
  });

  testWidgets('coming back after the grace period locks again; a short trip (file picker) does not', (t) async {
    final lock = FakeLock();
    await _pump(t, lock);
    expect(find.text('My documents').hitTestable(), findsOneWidget);

    _lifecycle(t, AppLifecycleState.inactive);
    await t.pump();
    expect(find.text('My documents').hitTestable(), findsNothing, reason: 'covered before the recent-apps snapshot');
    expect(find.text('PDF NOVA is locked'), findsNothing, reason: 'covered, not locked');
    _lifecycle(t, AppLifecycleState.hidden);
    _lifecycle(t, AppLifecycleState.paused);
    _lifecycle(t, AppLifecycleState.hidden);
    _lifecycle(t, AppLifecycleState.inactive);
    _lifecycle(t, AppLifecycleState.resumed);
    await t.pump();
    expect(lock.prompts, 1, reason: 'back within the grace period: no new prompt');
    expect(find.text('My documents').hitTestable(), findsOneWidget);

    _lifecycle(t, AppLifecycleState.inactive);
    _lifecycle(t, AppLifecycleState.hidden);
    _lifecycle(t, AppLifecycleState.paused);
    await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 250)));
    _lifecycle(t, AppLifecycleState.hidden);
    _lifecycle(t, AppLifecycleState.inactive);
    _lifecycle(t, AppLifecycleState.resumed);
    await t.pump();
    await t.pump();
    expect(lock.prompts, 2, reason: 'away longer than the grace period: asked again');
    expect(find.text('My documents').hitTestable(), findsOneWidget, reason: 'the fake check passed');

    // Audit 2026-11-21: the notification shade or a permission dialog (inactive → resumed, never hidden) read the
    // previous trip's time away and locked again, every time.
    _lifecycle(t, AppLifecycleState.inactive);
    _lifecycle(t, AppLifecycleState.resumed);
    await t.pump();
    await t.pump();
    expect(lock.prompts, 2, reason: 'not away at all: no new prompt');
    expect(find.text('My documents').hitTestable(), findsOneWidget);
  });

  testWidgets('a cancelled prompt does not come straight back; the lock screen waits for Unlock', (t) async {
    final lock = FakeLock(passes: false);
    await _pump(t, lock);
    expect(lock.prompts, 1);
    // Closing the system prompt makes the app inactive then resumed again.
    _lifecycle(t, AppLifecycleState.inactive);
    _lifecycle(t, AppLifecycleState.resumed);
    await t.pump();
    await t.pump();
    expect(lock.prompts, 1, reason: 'no prompt loop');
    expect(find.text('PDF NOVA is locked'), findsOneWidget);
    expect(find.text('My documents').hitTestable(), findsNothing);
  });

  testWidgets('lock on but the phone has no screen lock any more: the app opens instead of locking the user out', (t) async {
    // Audit 2026-11-21: the check could never pass, every document was out of reach.
    final lock = FakeLock(supports: LockSupport.notEnrolled, passes: false);
    await _pump(t, lock);
    expect(find.text('PDF NOVA is locked'), findsNothing);
    expect(find.text('My documents').hitTestable(), findsOneWidget);
    expect(lock.prompts, 0);
  });

  testWidgets('the platform cannot say what the device supports: the check is still asked (fails closed)', (t) async {
    final lock = _ThrowingLock();
    await _pump(t, lock);
    expect(lock.prompts, 1);
    expect(find.text('PDF NOVA is locked'), findsOneWidget);
  });

  testWidgets('switched off: never asks', (t) async {
    final lock = FakeLock();
    await _pump(t, lock, enabled: false);
    expect(lock.prompts, 0);
    expect(find.text('My documents').hitTestable(), findsOneWidget);
  });

  testWidgets('lock on: Android keeps the app out of the recent-apps snapshots; off: snapshots again', (t) async {
    PlatformBridge.debugAndroid = true;
    final calls = <Object?>[];
    const ch = MethodChannel('pdfnova/intent');
    t.binding.defaultBinaryMessenger.setMockMethodCallHandler(ch, (c) async {
      if (c.method == 'hideInRecents') calls.add(c.arguments);
      return null;
    });
    addTearDown(() {
      PlatformBridge.debugAndroid = null;
      t.binding.defaultBinaryMessenger.setMockMethodCallHandler(ch, null);
    });
    await _pump(t, FakeLock());
    expect(calls, [true]);
    await _pump(t, FakeLock(), enabled: false); // the setting turned off
    expect(calls, [true, false]);
  });
}

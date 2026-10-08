// Round 8 #21 / round 9 #25: the Android quick-actions notification. On by default: after onboarding the app asks for the
// notification permission ONCE and shows the notification through the 'pdfnova/intent' channel with the app's labels;
// the Settings switch turns it off (removed for good, no permission asked) and on again. An "off" saved before stays off.
// Each action deep-links to its exact tool.
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:pdf_nova/app/app.dart' show openQuickAction, syncQuickActions;
import 'package:pdf_nova/app/router.dart' show rootNavigatorKey;
import 'package:pdf_nova/core/database/database.dart';
import 'package:pdf_nova/core/design_system/design_system.dart';
import 'package:pdf_nova/core/providers.dart';
import 'package:pdf_nova/core/services/platform_bridge.dart';
import 'package:pdf_nova/core/settings/app_settings.dart';
import 'package:pdf_nova/features/settings/settings_screen.dart';
import 'package:pdf_nova/features/tools/tool_registry.dart';
import 'package:pdf_nova/l10n/generated/app_localizations.dart';
import 'package:permission_handler/permission_handler.dart';

import 'screen_harness.dart';

const _intent = MethodChannel('pdfnova/intent');
const _permissions = MethodChannel('flutter.baseflow.com/permissions/methods');

// permission_handler's wire values for PermissionStatus.denied / .granted / .permanentlyDenied.
const _denied = 0, _granted = 1, _permanentlyDenied = 4;

/// Records the quick-action calls MainActivity would receive; Android answers [status] for the permission.
List<MethodCall> _mockAndroid({required int status, String? launchedBy}) {
  final calls = <MethodCall>[];
  PlatformBridge.debugAndroid = true;
  addTearDown(() => PlatformBridge.debugAndroid = null);
  final messenger = TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
  messenger.setMockMethodCallHandler(_intent, (call) async {
    if (call.method == 'quickActions') calls.add(call);
    return call.method == 'consumeQuickAction' ? launchedBy : null;
  });
  messenger.setMockMethodCallHandler(_permissions, (call) async {
    calls.add(call);
    return switch (call.method) {
      'requestPermissions' => {Permission.notification.value: status},
      'checkPermissionStatus' => status,
      _ => null,
    };
  });
  addTearDown(() {
    messenger.setMockMethodCallHandler(_intent, null);
    messenger.setMockMethodCallHandler(_permissions, null);
  });
  return calls;
}

Future<void> _toggle(WidgetTester t) async {
  await t.tap(find.byKey(const Key('quickActionsToggle')));
  for (var i = 0; i < 5; i++) {
    await t.pump(const Duration(milliseconds: 100));
  }
}

bool _on(WidgetTester t) => t.widget<StitchToggle>(find.byKey(const Key('quickActionsToggle'))).value;

/// The app's root navigator in a ProviderScope with an in-memory library (the sync reads the persisted flags); the
/// returned ref reaches that scope.
Future<(WidgetRef, PdfNovaDatabase)> _pumpApp(WidgetTester t, AppSettings settings) async {
  final db = PdfNovaDatabase(NativeDatabase.memory());
  late WidgetRef ref;
  await t.pumpWidget(
    ProviderScope(
      overrides: [databaseProvider.overrideWithValue(db), initialSettingsProvider.overrideWithValue(settings)],
      child: Consumer(
        builder: (context, r, _) {
          ref = r;
          return MaterialApp(navigatorKey: rootNavigatorKey, localizationsDelegates: AppLocalizations.localizationsDelegates, supportedLocales: AppLocalizations.supportedLocales, home: const Scaffold());
        },
      ),
    ),
  );
  return (ref, db);
}

Future<void> _closeApp(WidgetTester t, PdfNovaDatabase db) async {
  await t.pumpWidget(const SizedBox());
  await t.runAsync(db.close);
}

List<String> _methods(List<MethodCall> calls) => [for (final c in calls) c.method];

void main() {
  const labels = {'title': 'PDF NOVA', 'channel': 'Quick actions', 'close': 'Close', 'scan': 'Scan', 'edit_text': 'Edit PDF', 'sign': 'Sign', 'ask_pdf': 'Ask AI'};

  test('on by default; a stored "off" stays off, a missing value (new install) is on', () {
    expect(const AppSettings().quickActions, isTrue);
    expect(AppSettings.fromMap(const {}).quickActions, isTrue, reason: 'new install');
    expect(AppSettings.fromMap(const {'quickActions': 'false'}).quickActions, isFalse, reason: 'turned off before this update');
    expect(AppSettings.fromMap(const {'quickActions': 'true'}).quickActions, isTrue);
    expect(AppSettings.fromMap(const AppSettings(quickActions: false).toMap()).quickActions, isFalse);
  });

  test('an "off" saved in the database comes back off after the update; an empty database comes back on', () async {
    final db = PdfNovaDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    final repo = SettingsRepository(db);
    expect((await repo.load()).quickActions, isTrue);
    await repo.save(const AppSettings(quickActions: false));
    expect((await repo.load()).quickActions, isFalse);
  });

  testWidgets('Settings switch: on by default (the screen asks nothing); off removes it for good; on again asks the permission then posts', (t) async {
    final calls = _mockAndroid(status: _granted);
    await pumpScreen(t, const SettingsScreen(), size: const Size(412, 12000));
    final c = ProviderScope.containerOf(t.element(find.byType(SettingsScreen)));
    expect(c.read(settingsProvider).quickActions, isTrue);
    expect(_on(t), isTrue);
    expect(_methods(calls), isNot(contains('requestPermissions')), reason: 'the screen only checks the state; the app asks once after onboarding');
    expect(find.text('Notifications are blocked for PDF NOVA.'), findsNothing);

    await _toggle(t);
    expect(_methods(calls).where((m) => m != 'checkPermissionStatus'), ['quickActions']);
    expect(calls.last.arguments, isNull, reason: 'null = remove it and forget it (no re-post after a reboot)');
    expect(c.read(settingsProvider).quickActions, isFalse);
    expect(_on(t), isFalse);

    calls.clear();
    await _toggle(t);
    expect(_methods(calls), ['requestPermissions', 'quickActions']);
    expect(calls.first.arguments, [Permission.notification.value]);
    expect(calls.last.arguments, labels);
    expect(c.read(settingsProvider).quickActions, isTrue);
    expect(_on(t), isTrue);
    await closeScreen(t);
  });

  testWidgets('Permission refused when turning it on: the switch stays off, nothing is posted, the user is told where to allow it', (t) async {
    final calls = _mockAndroid(status: _permanentlyDenied);
    await pumpScreen(t, const SettingsScreen(), size: const Size(412, 12000), settings: const AppSettings(onboardingDone: true, quickActions: false));
    final c = ProviderScope.containerOf(t.element(find.byType(SettingsScreen)));
    expect(_on(t), isFalse);

    await _toggle(t);
    expect(_methods(calls), contains('requestPermissions'));
    expect(_methods(calls), isNot(contains('quickActions')));
    expect(c.read(settingsProvider).quickActions, isFalse);
    expect(_on(t), isFalse);
    expect(find.text('Allow notifications for PDF NOVA to show the quick actions.'), findsOneWidget);
    await closeScreen(t);
  });

  testWidgets('On but notifications blocked: the row says so and offers the system settings', (t) async {
    _mockAndroid(status: _permanentlyDenied);
    await pumpScreen(t, const SettingsScreen(), size: const Size(412, 12000));
    expect(_on(t), isTrue, reason: 'the setting itself stays on; only Android blocks the notification');
    expect(find.text('Notifications are blocked for PDF NOVA.'), findsOneWidget);
    expect(find.text('Open settings'), findsOneWidget);
    await closeScreen(t);
  });

  testWidgets('first start after onboarding asks the permission once, then only (re)posts; before onboarding nothing happens', (t) async {
    final calls = _mockAndroid(status: _denied);
    final before = await _pumpApp(t, const AppSettings());
    await t.runAsync(() => syncQuickActions(before.$1));
    expect(calls, isEmpty, reason: 'onboarding not done: no prompt, no notification');
    await _closeApp(t, before.$2);

    final started = await _pumpApp(t, const AppSettings(onboardingDone: true));
    await t.runAsync(() => syncQuickActions(started.$1));
    expect(_methods(calls), ['requestPermissions', 'quickActions'], reason: 'first time: ask, then post (Android posts nothing without the permission)');
    expect(calls.last.arguments, labels);
    calls.clear();
    await t.runAsync(() => syncQuickActions(started.$1));
    expect(_methods(calls), ['quickActions'], reason: 'refused once is never asked again');
    await _closeApp(t, started.$2);
  });

  testWidgets('switched off: the sync removes the notification and never asks', (t) async {
    final calls = _mockAndroid(status: _granted);
    final (ref, db) = await _pumpApp(t, const AppSettings(onboardingDone: true, quickActions: false));
    await t.runAsync(() => syncQuickActions(ref));
    expect(_methods(calls), ['quickActions']);
    expect(calls.single.arguments, isNull);
    await _closeApp(t, db);
  });

  test('each action opens its exact tool', () {
    final routes = {for (final id in PlatformBridge.quickActionTools) id: toolById(id).route};
    expect(routes, {'scan': '/scanner', 'edit_text': '/editor', 'sign': '/sign', 'ask_pdf': '/ai/ask'});
    for (final id in PlatformBridge.quickActionTools) {
      expect(implementedTools, contains(id));
      expect(toolById(id).query, isEmpty, reason: 'the plain tool, not a variant (e.g. a scanner mode)');
    }
  });

  testWidgets('taps reach the app only for the four quick-action tools', (t) async {
    _mockAndroid(status: _granted, launchedBy: 'sign');
    expect(await PlatformBridge.instance.consumeQuickAction(), 'sign', reason: 'the tap that started the app');

    final taps = <String>[];
    final sub = PlatformBridge.instance.quickActionTaps.listen(taps.add);
    addTearDown(sub.cancel);
    Future<void> fromAndroid(Object? tool) =>
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.handlePlatformMessage(_intent.name, _intent.codec.encodeMethodCall(MethodCall('toolOpened', tool)), (_) {});
    await fromAndroid('scan');
    await fromAndroid('protect'); // a real tool, but not a quick action
    await fromAndroid('ask_pdf');
    await fromAndroid(42);
    await t.pump();
    expect(taps, ['scan', 'ask_pdf']);
  });

  testWidgets('an unknown id that started the app is ignored', (t) async {
    _mockAndroid(status: _granted, launchedBy: '../viewer');
    expect(await PlatformBridge.instance.consumeQuickAction(), isNull);
  });

  testWidgets('a tap opens the tool from the root navigator, as the running app does', (t) async {
    final db = PdfNovaDatabase(NativeDatabase.memory());
    final router = GoRouter(
      navigatorKey: rootNavigatorKey,
      initialLocation: '/home',
      routes: [
        GoRoute(
          path: '/home',
          builder: (_, _) => const Scaffold(body: Text('HOME')),
        ),
        GoRoute(
          path: '/scanner',
          builder: (_, _) => const Scaffold(body: Text('SCANNER')),
        ),
      ],
    );
    late WidgetRef ref;
    await t.pumpWidget(
      ProviderScope(
        overrides: [databaseProvider.overrideWithValue(db)],
        child: Consumer(
          builder: (context, r, _) {
            ref = r;
            return MaterialApp.router(routerConfig: router, localizationsDelegates: AppLocalizations.localizationsDelegates, supportedLocales: AppLocalizations.supportedLocales);
          },
        ),
      ),
    );
    await t.pumpAndSettle();
    await t.runAsync(() => openQuickAction(ref, 'scan')); // records the tool in the history (drift), then pushes
    await t.pumpAndSettle();
    expect(router.state.uri.toString(), '/scanner');
    expect(find.text('SCANNER'), findsOneWidget);
    await t.pumpWidget(const SizedBox());
    await t.runAsync(db.close);
  });
}

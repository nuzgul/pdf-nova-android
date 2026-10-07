// Round 8 #21: the optional Android quick-actions notification. Settings switch (off by default) asks for the
// notification permission only when it is turned on, then shows the notification through the 'pdfnova/intent'
// channel with the app's labels; turning it off removes it. Each action deep-links to its exact tool.
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:pdf_nova/app/app.dart' show openQuickAction;
import 'package:pdf_nova/app/router.dart' show rootNavigatorKey;
import 'package:pdf_nova/core/database/database.dart';
import 'package:pdf_nova/core/design_system/design_system.dart';
import 'package:pdf_nova/core/providers.dart';
import 'package:pdf_nova/core/services/platform_bridge.dart';
import 'package:pdf_nova/features/settings/settings_screen.dart';
import 'package:pdf_nova/features/tools/tool_registry.dart';
import 'package:pdf_nova/l10n/generated/app_localizations.dart';
import 'package:permission_handler/permission_handler.dart';

import 'screen_harness.dart';

const _intent = MethodChannel('pdfnova/intent');
const _permissions = MethodChannel('flutter.baseflow.com/permissions/methods');

// permission_handler's wire values for PermissionStatus.granted / .permanentlyDenied.
const _granted = 1, _permanentlyDenied = 4;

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

void main() {
  testWidgets('Settings switch: off by default; on asks the permission then shows it with the labels; off removes it', (t) async {
    final calls = _mockAndroid(status: _granted);
    await pumpScreen(t, const SettingsScreen(), size: const Size(412, 5000));
    final c = ProviderScope.containerOf(t.element(find.byType(SettingsScreen)));
    expect(c.read(settingsProvider).quickActions, isFalse);
    expect(_on(t), isFalse);
    expect(calls, isEmpty, reason: 'no permission prompt and no notification before the user turns it on');

    await _toggle(t);
    expect(calls.map((c) => c.method), ['requestPermissions', 'quickActions']);
    expect(calls.first.arguments, [Permission.notification.value]);
    expect(calls.last.arguments, {'title': 'PDF NOVA', 'channel': 'Quick actions', 'close': 'Close', 'scan': 'Scan', 'edit_text': 'Edit PDF', 'sign': 'Sign', 'ask_pdf': 'Ask AI'});
    expect(c.read(settingsProvider).quickActions, isTrue);
    expect(_on(t), isTrue);

    calls.clear();
    await _toggle(t);
    expect(calls.map((c) => c.method), ['quickActions'], reason: 'turning it off never asks for a permission');
    expect(calls.single.arguments, isNull, reason: 'null = remove it and forget it (no re-post after a reboot)');
    expect(c.read(settingsProvider).quickActions, isFalse);
    await closeScreen(t);
  });

  testWidgets('Permission refused: the switch stays off, nothing is posted, the user is told where to allow it', (t) async {
    final calls = _mockAndroid(status: _permanentlyDenied);
    await pumpScreen(t, const SettingsScreen(), size: const Size(412, 5000));
    final c = ProviderScope.containerOf(t.element(find.byType(SettingsScreen)));

    await _toggle(t);
    expect(calls.map((c) => c.method), ['requestPermissions']);
    expect(c.read(settingsProvider).quickActions, isFalse);
    expect(_on(t), isFalse);
    expect(find.text('Allow notifications for PDF NOVA to show the quick actions.'), findsOneWidget);
    await closeScreen(t);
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

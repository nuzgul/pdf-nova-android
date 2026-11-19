// SPEC item 5: Cloud processing ON ⇔ Offline mode OFF, never both, in both directions — and signing in, connecting
// a cloud drive or Vault Sync never turns Cloud processing on (with Offline mode on they send nothing at all).
import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pdf_nova/core/auth/auth_service.dart';
import 'package:pdf_nova/core/cloud/cloud_drives.dart';
import 'package:pdf_nova/core/design_system/design_system.dart';
import 'package:pdf_nova/core/providers.dart';
import 'package:pdf_nova/core/settings/app_settings.dart';
import 'package:pdf_nova/core/vault/vault_crypto.dart';
import 'package:pdf_nova/core/vault/vault_library.dart';
import 'package:pdf_nova/core/vault/vault_sync.dart';
import 'package:pdf_nova/features/settings/settings_screen.dart';

import 'cloud_states_test.dart' show drives;
import 'screen_harness.dart';

/// A signed-in account without Firebase (the Auth emulator flows are in integration_test/account_device_test.dart).
class FakeAuth extends AuthService {
  @override
  AuthState build() => const AuthSignedOut();
  void signInAs(String uid) => state = AuthSignedIn(AccountUser(uid: uid, email: '$uid@example.com', providers: const ['password']));
  @override
  Future<String?> idToken({bool forceRefresh = false}) async => state is AuthSignedIn ? 'id-token' : null;
}

bool toggle(WidgetTester t, String key) => t.widget<StitchToggle>(find.byKey(Key(key))).value;

/// Lets real I/O started inside the test zone finish (file reads of the vault state, etc.).
Future<void> idle(WidgetTester t, [int rounds = 20]) async {
  for (var i = 0; i < rounds; i++) {
    await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 10)));
    await t.pump(const Duration(milliseconds: 50));
  }
}

void main() {
  testWidgets('Settings: switching either one flips the other; never both on, never both off', (t) async {
    await pumpScreen(t, const SettingsScreen(), size: const Size(412, 5000)); // every row laid out, no scrolling
    final c = ProviderScope.containerOf(t.element(find.byType(SettingsScreen)));
    Future<void> tap(String key) async {
      await t.tap(find.byKey(Key(key)));
      await t.pump(const Duration(milliseconds: 300));
    }

    void expectMode(ProcessingMode m) {
      final s = c.read(settingsProvider);
      expect(s.processingMode, m);
      expect(s.offlineMode, !s.cloudProcessing, reason: 'exactly one of the two');
      expect(toggle(t, 'offlineToggle'), m == ProcessingMode.offline);
      expect(toggle(t, 'cloudToggle'), m == ProcessingMode.cloud);
    }

    expectMode(ProcessingMode.cloud); // default
    await tap('offlineToggle'); // Offline ON → Cloud OFF
    expectMode(ProcessingMode.offline);
    await tap('cloudToggle'); // Cloud ON → Offline OFF
    expectMode(ProcessingMode.cloud);
    await tap('cloudToggle'); // Cloud OFF → Offline ON
    expectMode(ProcessingMode.offline);
    await tap('offlineToggle'); // Offline OFF → Cloud ON
    expectMode(ProcessingMode.cloud);
    await closeScreen(t);
  });

  testWidgets('Offline mode on: sign-in, connecting a drive and Vault Sync leave it on and send nothing', (t) async {
    // Vault Sync set up on this device (state on disk, keys "wrapped" by a fake Keystore channel).
    final tmp = Directory.systemTemp.createTempSync('mode_vault');
    addTearDown(() => tmp.deleteSync(recursive: true));
    final keys = (await t.runAsync(VaultKeys.create))!;
    Directory('${tmp.path}/vault').createSync(recursive: true);
    File('${tmp.path}/vault/state.json').writeAsStringSync(
      jsonEncode({
        'vaultId': keys.vaultId,
        'deviceId': 'dev-1',
        'deviceName': 'Phone',
        'key': base64.encode(keys.vaultKey),
        'token': base64.encode(utf8.encode('device-token-0000000001')),
        'cursor': 0,
      }),
    );
    final messenger = t.binding.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(const MethodChannel('plugins.flutter.io/path_provider'), (call) async => tmp.path);
    messenger.setMockMethodCallHandler(const MethodChannel('pdfnova/keystore'), (call) async => (call.arguments as Map?)?['data']);
    addTearDown(() {
      messenger.setMockMethodCallHandler(const MethodChannel('plugins.flutter.io/path_provider'), null);
      messenger.setMockMethodCallHandler(const MethodChannel('pdfnova/keystore'), null);
    });

    final fakes = drives(configured: {CloudDrive.dropbox});
    await pumpScreen(
      t,
      const SizedBox(),
      premium: true,
      settings: const AppSettings(onboardingDone: true, processingMode: ProcessingMode.offline),
      overrides: [authServiceProvider.overrideWith(FakeAuth.new), cloudClientsProvider.overrideWithValue(fakes)],
    );
    final c = ProviderScope.containerOf(t.element(find.byType(SizedBox).first));
    final vault = c.read(vaultSyncProvider);
    await idle(t);
    await pumpUntil(t, () => vault.configured); // the state file loads with real I/O
    expect(vault.configured, isTrue);

    // Sign in: the vault provider reacts (schedules a run) — the run is paused by Offline mode.
    (c.read(authServiceProvider.notifier) as FakeAuth).signInAs('alice');
    await t.pump(const Duration(milliseconds: 400)); // the provider's scheduled run
    await idle(t);
    expect(vault.status.value.phase, VaultPhase.offline);
    await t.runAsync(vault.sync);
    await idle(t, 5);
    expect(vault.status.value.phase, VaultPhase.offline);
    expect(vault.paused, isTrue);
    expect(c.read(settingsProvider).processingMode, ProcessingMode.offline);

    // Connecting a drive: refused as Offline, the provider's sign-in never starts.
    await expectLater(c.read(cloudLinksProvider.notifier).connect(CloudDrive.dropbox), throwsA(isA<CloudException>().having((e) => e.kind, 'kind', CloudErrorKind.offline)));
    expect(fakes[CloudDrive.dropbox]!.pending, isNull, reason: 'no OAuth flow was opened');
    expect(c.read(cloudLinksProvider)[CloudDrive.dropbox]!.phase, CloudPhase.offline);
    expect(c.read(settingsProvider).processingMode, ProcessingMode.offline, reason: 'connecting a drive does not switch Cloud processing on');

    // A new vault cannot be created either while Offline mode is on.
    final fresh = VaultSync(
      dir: Directory('${tmp.path}/other'),
      library: _NoLibrary(),
      wrapper: AndroidKeystoreWrapper(),
      baseUrl: 'https://vault.test',
      blocked: () => c.read(settingsProvider).offlineMode,
    );
    final refused = await t.runAsync(() async {
      try {
        await fresh.create('Phone');
        return null;
      } catch (e) {
        return e;
      }
    });
    expect(refused, isA<SocketException>());
    expect(fresh.configured, isFalse);
    fresh.dispose();

    // Turning Offline mode off is the user's choice: then (and only then) Cloud processing is on.
    await c.read(settingsProvider.notifier).update((s) => s.copyWith(processingMode: ProcessingMode.cloud));
    expect(c.read(settingsProvider).cloudProcessing, isTrue);
    expect(vault.paused, isFalse);
    await closeScreen(t);
  });
}

class _NoLibrary implements VaultLibrary {
  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError();
}

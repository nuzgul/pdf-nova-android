// Vault Sync screen on the PDF NOVA account: signed out → "Sign in to use Vault Sync" + Sign in (no set-up buttons);
// no Firebase config in the build → "Configuration required"; Offline mode → paused note, no set-up; signed in →
// set-up offered. The real account + Worker flow runs in integration_test/account_device_test.dart.
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:pdf_nova/core/auth/auth_service.dart';
import 'package:pdf_nova/core/settings/app_settings.dart';
import 'package:pdf_nova/core/vault/vault_library.dart';
import 'package:pdf_nova/core/vault/vault_sync.dart';
import 'package:pdf_nova/features/settings/vault_screen.dart';

import '../core/vault_sync_test.dart' show MemoryLibrary, XorWrapper;
import 'screen_harness.dart';

class _Auth extends AuthService {
  _Auth(this.initial);
  final AuthState initial;
  @override
  AuthState build() => initial;
  @override
  Future<String?> idToken({bool forceRefresh = false}) async => state is AuthSignedIn ? 'id-token' : null;
}

void main() {
  late Directory tmp;
  setUp(() => tmp = Directory.systemTemp.createTempSync('vault_acct_ui'));
  tearDown(() => tmp.deleteSync(recursive: true));

  Future<VaultSync> pump(WidgetTester t, AuthState auth, {bool offline = false}) async {
    final calls = <String>[];
    final vault = VaultSync(
      dir: Directory('${tmp.path}/state'),
      library: MemoryLibrary(tmp),
      wrapper: XorWrapper(),
      baseUrl: 'https://vault.test',
      client: MockClient((r) async {
        calls.add(r.url.path);
        return http.Response('{}', 500);
      }),
      accountToken: ({bool force = false}) async => auth is AuthSignedIn ? 'id-token' : null,
      blocked: () => offline,
    );
    addTearDown(vault.dispose);
    await pumpScreen(
      t,
      const VaultScreen(),
      size: const Size(412, 1800),
      settings: AppSettings(onboardingDone: true, processingMode: offline ? ProcessingMode.offline : ProcessingMode.cloud),
      overrides: [vaultSyncProvider.overrideWithValue(vault), authServiceProvider.overrideWith(() => _Auth(auth))],
    );
    expect(calls, isEmpty, reason: 'opening the screen sends nothing');
    return vault;
  }

  testWidgets('signed out: sign-in card and button, no set-up', (t) async {
    await pump(t, const AuthSignedOut());
    expect(find.text('Sign in to use Vault Sync'), findsOneWidget);
    expect(find.byKey(const Key('vaultSignInButton')), findsOneWidget);
    expect(find.byKey(const Key('vaultCreate')), findsNothing);
    expect(find.byKey(const Key('vaultJoin')), findsNothing);
    await closeScreen(t);
  });

  testWidgets('accounts not set up in this build: Configuration required, no buttons that cannot work', (t) async {
    await pump(t, const AuthConfigurationRequired());
    expect(find.byKey(const Key('vaultAccountConfig')), findsOneWidget);
    expect(find.text('Configuration required'), findsWidgets);
    expect(find.byKey(const Key('vaultSignInButton')), findsNothing);
    expect(find.byKey(const Key('vaultCreate')), findsNothing);
    await closeScreen(t);
  });

  testWidgets('signed in: set-up offered; with Offline mode on: paused note instead', (t) async {
    const user = AuthSignedIn(AccountUser(uid: 'u1', email: 'ada@example.com', providers: ['password']));
    await pump(t, user);
    expect(find.byKey(const Key('vaultCreate')), findsOneWidget);
    expect(find.byKey(const Key('vaultSignIn')), findsNothing);
    await closeScreen(t);

    await pump(t, user, offline: true);
    expect(find.byKey(const Key('vaultOfflineMode')), findsOneWidget);
    expect(find.textContaining('Vault Sync is paused'), findsOneWidget);
    expect(find.byKey(const Key('vaultCreate')), findsNothing);
    await closeScreen(t);
  });

  test('phase label for the Settings row', () {
    expect(VaultPhase.values, contains(VaultPhase.signedOut));
  });
}

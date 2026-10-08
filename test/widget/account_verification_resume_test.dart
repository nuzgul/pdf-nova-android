// Owner #21: the e-mail is verified in the browser, outside the app; back in the app (resume) the real AuthService
// reloads the Firebase user and forces a new ID token → the profile shows Verified at once, no sign-out / sign-in.
// Firebase itself is a fake here (no network): it flips emailVerified only when the app calls reload().
import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pdf_nova/core/auth/account_api.dart';
import 'package:pdf_nova/core/auth/account_sync.dart';
import 'package:pdf_nova/core/auth/auth_service.dart';
import 'package:pdf_nova/core/auth/firebase_setup.dart';
import 'package:pdf_nova/features/premium/profile_sheet.dart';

import 'screen_harness.dart';

class _PasswordInfo extends Fake implements UserInfo {
  @override
  String get providerId => 'password';
}

/// The signed-in Firebase user as the server sees it: [serverVerified] becomes true when the link is opened.
class _FakeUser extends Fake implements User {
  bool serverVerified = false;
  bool _verified = false;
  int reloads = 0;
  final tokenRefreshes = <bool>[];

  @override
  String get uid => 'u1';
  @override
  String? get email => 'ada@example.com';
  @override
  String? get displayName => 'Ada Lovelace';
  @override
  bool get emailVerified => _verified;
  @override
  List<UserInfo> get providerData => [_PasswordInfo()];

  @override
  Future<void> reload() async {
    reloads++;
    _verified = serverVerified;
  }

  @override
  Future<String?> getIdToken([bool forceRefresh = false]) async {
    tokenRefreshes.add(forceRefresh);
    return 'token';
  }
}

class _FakeFirebaseAuth extends Fake implements FirebaseAuth {
  _FakeFirebaseAuth(this.user);
  final _FakeUser user;
  final changes = StreamController<User?>.broadcast();
  @override
  User? get currentUser => user;
  @override
  Stream<User?> userChanges() => changes.stream;
}

/// The real AuthService, only its Firebase instance is the fake.
class _Auth extends AuthService {
  _Auth(this.fake);
  final _FakeFirebaseAuth fake;
  @override
  FirebaseAuth get firebaseAuth => fake;
}

class _Sync extends AccountSync {
  @override
  Future<AccountRemote?> build() async => const AccountRemote(uid: 'u1', serverPro: false);
}

Future<void> _settle(WidgetTester t) async {
  for (var i = 0; i < 4; i++) {
    await t.pump(const Duration(milliseconds: 100));
  }
}

void main() {
  setUp(() => FirebaseSetup.debugReady = true);
  tearDown(() => FirebaseSetup.debugReady = false);

  testWidgets('resume after verifying in the browser → reload + new ID token → Verified, still signed in', (t) async {
    final user = _FakeUser();
    final fake = _FakeFirebaseAuth(user);
    final auth = _Auth(fake);
    await pumpScreen(
      t,
      Scaffold(
        body: Consumer(
          builder: (c, ref, _) => Center(
            child: TextButton(onPressed: () => showProfileSheet(c, ref), child: const Text('open')),
          ),
        ),
      ),
      overrides: [authServiceProvider.overrideWith(() => auth), accountSyncProvider.overrideWith(_Sync.new)],
    );
    await t.tap(find.text('open'));
    await _settle(t);
    // Opened before the link was clicked: unverified, said so (the start-up check found nothing new).
    expect(find.byKey(const Key('account-resend-verification')), findsOneWidget);
    expect(user.reloads, 1);
    expect(user.tokenRefreshes, isEmpty, reason: 'no forced token while still unverified');

    // The user leaves for the mail app, opens the link, comes back.
    user.serverVerified = true;
    t.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    t.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
    expect(user.reloads, 1, reason: 'nothing happens while away');
    t.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    t.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await _settle(t);

    expect(user.reloads, 2);
    expect(user.tokenRefreshes, [true], reason: 'forced ID token so the server sees email_verified too');
    expect(find.byKey(const Key('account-resend-verification')), findsNothing);
    expect(find.byKey(const Key('account-refresh-verification')), findsNothing);
    final s = auth.state;
    expect(s, isA<AuthSignedIn>());
    expect((s as AuthSignedIn).user.emailVerified, isTrue);

    // Verified accounts are not reloaded on every resume.
    t.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    t.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await _settle(t);
    expect(user.reloads, 2);
    await closeScreen(t);
    await fake.changes.close();
  });
}

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pdf_nova/core/auth/account_api.dart';
import 'package:pdf_nova/core/auth/account_sync.dart';
import 'package:pdf_nova/core/auth/auth_service.dart';
import 'package:pdf_nova/features/account/account_screens.dart';
import 'package:pdf_nova/features/premium/profile_sheet.dart';

import 'screen_harness.dart';

/// The account as a test controls it (no Firebase).
class FakeAuth extends AuthService {
  FakeAuth(this.initial, {this.signInResult});
  final AuthState initial;
  final AuthErrorKind? signInResult;
  int signOuts = 0;
  bool verifyOnRefresh = false;
  int refreshes = 0;

  @override
  Future<bool> refreshVerification() async {
    refreshes++;
    final s = state;
    if (s is AuthSignedIn && verifyOnRefresh) {
      state = AuthSignedIn(AccountUser(uid: s.user.uid, email: s.user.email, displayName: s.user.displayName, emailVerified: true, providers: s.user.providers));
    }
    return verifyOnRefresh;
  }

  @override
  AuthState build() => initial;

  @override
  bool get googleAvailable => false;
  @override
  bool get microsoftAvailable => false;

  @override
  Future<String?> idToken({bool forceRefresh = false}) async => state is AuthSignedIn ? 'token' : null;

  @override
  Future<AuthErrorKind?> signIn({required String email, required String password}) async {
    state = signInResult == null ? const AuthSignedIn(AccountUser(uid: 'u1')) : AuthError(signInResult!);
    return signInResult;
  }

  @override
  Future<AuthErrorKind?> signOut() async {
    signOuts++;
    state = const AuthSignedOut();
    return null;
  }
}

/// Google and Facebook enabled in this build (Microsoft not).
class SocialAuth extends FakeAuth {
  SocialAuth() : super(const AuthSignedOut());
  int facebookTaps = 0;
  @override
  bool get googleAvailable => true;
  @override
  bool get facebookAvailable => true;
  @override
  Future<AuthErrorKind?> signInWithFacebook() async {
    facebookTaps++;
    return AuthErrorKind.cancelled; // the Custom Tab was closed: stays on this screen
  }
}

class FakeSync extends AccountSync {
  FakeSync(this.remote, {this.fail = false});
  final AccountRemote? remote;
  final bool fail;
  @override
  Future<AccountRemote?> build() async => fail ? throw AccountApiException(0, 'offline') : remote;
}

const _user = AccountUser(uid: 'u1', email: 'ada@example.com', displayName: 'Ada Lovelace', emailVerified: true, providers: ['password']);
const _unverified = AccountUser(uid: 'u1', email: 'ada@example.com', displayName: 'Ada Lovelace', providers: ['password']);

Future<FakeAuth> _open(WidgetTester t, AuthState state, {bool premium = false, AccountRemote? remote, bool syncFails = false}) async {
  final auth = FakeAuth(state);
  await pumpScreen(
    t,
    Scaffold(
      body: Consumer(
        builder: (c, ref, _) => Center(
          child: TextButton(onPressed: () => showProfileSheet(c, ref), child: const Text('open')),
        ),
      ),
    ),
    premium: premium,
    overrides: [
      authServiceProvider.overrideWith(() => auth),
      accountSyncProvider.overrideWith(() => FakeSync(remote, fail: syncFails)),
    ],
  );
  await t.tap(find.text('open'));
  for (var i = 0; i < 6; i++) {
    await t.pump(const Duration(milliseconds: 100));
  }
  return auth;
}

void main() {
  testWidgets('configurationRequired: says so, offers no sign-in, keeps Upgrade', (t) async {
    await _open(t, const AuthConfigurationRequired());
    expect(find.byKey(const Key('account-config-required')), findsOneWidget);
    expect(find.text('Configuration required'), findsOneWidget);
    expect(find.byKey(const Key('account-sign-in')), findsNothing);
    expect(find.byKey(const Key('account-create')), findsNothing);
    expect(find.byKey(const Key('profile-upgrade')), findsOneWidget);
    await closeScreen(t);
  });

  testWidgets('signedOut: Sign in / Create account / Continue without account (dismisses)', (t) async {
    await _open(t, const AuthSignedOut());
    expect(find.byKey(const Key('account-sign-in')), findsOneWidget);
    expect(find.byKey(const Key('account-create')), findsOneWidget);
    expect(find.text('Continue without account'), findsOneWidget);
    expect(find.byKey(const Key('account-error')), findsNothing);
    await t.tap(find.byKey(const Key('account-continue-without')));
    await t.pumpAndSettle();
    expect(find.byType(ProfileSheet), findsNothing);
    await closeScreen(t);
  });

  testWidgets('signingIn: progress shown', (t) async {
    await _open(t, const AuthSigningIn());
    expect(find.byKey(const Key('account-signing-in')), findsOneWidget);
    expect(find.text('Signing in…'), findsOneWidget);
    await closeScreen(t);
  });

  testWidgets('error states show their message (wrong password, expired)', (t) async {
    await _open(t, const AuthError(AuthErrorKind.wrongPassword));
    expect(find.text('Wrong e-mail or password.'), findsOneWidget);
    await closeScreen(t);
    await _open(t, const AuthError(AuthErrorKind.expired));
    expect(find.text('Authentication expired. Sign in again to continue.'), findsOneWidget);
    expect(find.byKey(const Key('account-sign-in')), findsOneWidget);
    await closeScreen(t);
  });

  testWidgets('signedIn: profile, subscription, cloud, sync, security, sign out', (t) async {
    final auth = await _open(t, const AuthSignedIn(_user), remote: const AccountRemote(uid: 'u1', serverPro: false));
    expect(find.text('AL'), findsOneWidget); // avatar initials
    expect(find.text('Ada Lovelace'), findsOneWidget);
    expect(find.text('ada@example.com'), findsOneWidget);
    expect(find.text('Subscription'), findsOneWidget);
    expect(find.text('Free plan'), findsWidgets);
    for (final k in ['account-cloud', 'account-sync', 'account-security', 'account-sign-out']) {
      expect(find.byKey(Key(k)), findsOneWidget, reason: k);
    }
    expect(find.byKey(const Key('account-sign-in')), findsNothing);
    await t.tap(find.byKey(const Key('account-sign-out')));
    for (var i = 0; i < 4; i++) {
      await t.pump(const Duration(milliseconds: 100));
    }
    expect(auth.signOuts, 1);
    expect(find.byKey(const Key('account-sign-in')), findsOneWidget); // back to the signed-out sheet
    await closeScreen(t);
  });

  testWidgets('signedIn: Pro granted by the account is labelled; server unreachable is said', (t) async {
    await _open(t, const AuthSignedIn(_user), premium: true, remote: const AccountRemote(uid: 'u1', serverPro: true));
    expect(find.text('PDF NOVA Pro'), findsWidgets);
    expect(find.text('Pro restored from your account'), findsOneWidget);
    await closeScreen(t);
    await _open(t, const AuthSignedIn(_user), syncFails: true);
    expect(find.byKey(const Key('account-server-unreachable')), findsOneWidget);
    await closeScreen(t);
  });

  testWidgets('sign-in screen: configuration required shows no form; a wrong password is reported', (t) async {
    await pumpScreen(t, const AccountAuthScreen(create: false), overrides: [authServiceProvider.overrideWith(() => FakeAuth(const AuthConfigurationRequired()))]);
    expect(find.byKey(const Key('account-config-required')), findsOneWidget);
    expect(find.byKey(const Key('account-email')), findsNothing);
    await closeScreen(t);

    await pumpScreen(t, const AccountAuthScreen(create: false), overrides: [authServiceProvider.overrideWith(() => FakeAuth(const AuthSignedOut(), signInResult: AuthErrorKind.wrongPassword))]);
    expect(find.byKey(const Key('account-google')), findsNothing); // no social buttons unless configured
    expect(find.byKey(const Key('account-microsoft')), findsNothing);
    await t.enterText(find.byKey(const Key('account-email')), 'ada@example.com');
    await t.enterText(find.byKey(const Key('account-password')), 'nope');
    await t.tap(find.byKey(const Key('account-submit')));
    await t.pump();
    await t.pump(const Duration(milliseconds: 100));
    expect(find.text('Wrong e-mail or password.'), findsOneWidget);
    await closeScreen(t);
  });

  testWidgets('unverified e-mail: Refresh verification status shows Verified without signing out', (t) async {
    final auth = await _open(t, const AuthSignedIn(_unverified), remote: const AccountRemote(uid: 'u1', serverPro: false));
    expect(find.byKey(const Key('account-refresh-verification')), findsOneWidget);
    // Not opened yet: still unverified, said so.
    await t.tap(find.byKey(const Key('account-refresh-verification')));
    for (var i = 0; i < 4; i++) {
      await t.pump(const Duration(milliseconds: 100));
    }
    expect(find.text('Not verified yet. Open the link in the e-mail, then try again.'), findsOneWidget);
    expect(find.byKey(const Key('account-refresh-verification')), findsOneWidget);
    // The link was opened in the browser: the same tap now turns it Verified.
    auth.verifyOnRefresh = true;
    await t.tap(find.byKey(const Key('account-refresh-verification')));
    for (var i = 0; i < 4; i++) {
      await t.pump(const Duration(milliseconds: 100));
    }
    expect(find.byKey(const Key('account-refresh-verification')), findsNothing);
    expect(find.byKey(const Key('account-resend-verification')), findsNothing);
    expect(auth.refreshes, 2);
    expect(auth.signOuts, 0);
    await closeScreen(t);
  });

  testWidgets('sign-in screen: Google / Facebook rows first, OR, then Continue with Email opens the form', (t) async {
    final auth = SocialAuth();
    await pumpScreen(t, const AccountAuthScreen(create: true), overrides: [authServiceProvider.overrideWith(() => auth)]);
    expect(find.text('Continue with Google'), findsOneWidget);
    expect(find.text('Continue with Facebook'), findsOneWidget);
    expect(find.text('Continue with Microsoft'), findsNothing, reason: 'not enabled in this build: no button that cannot work');
    expect(find.text('OR'), findsOneWidget);
    expect(find.byKey(const Key('account-email')), findsNothing, reason: 'no e-mail form beside the provider buttons');
    final google = t.getTopLeft(find.text('Continue with Google')).dy;
    expect(google, lessThan(t.getTopLeft(find.text('OR')).dy));
    expect(t.getTopLeft(find.text('OR')).dy, lessThan(t.getTopLeft(find.text('Continue with Email')).dy));
    await t.tap(find.text('Continue with Email'));
    await t.pump();
    expect(find.byKey(const Key('account-email')), findsOneWidget);
    expect(find.byKey(const Key('account-name')), findsOneWidget);
    await t.tap(find.text('Continue with Facebook'));
    await t.pump();
    expect(auth.facebookTaps, 1);
    expect(t.takeException(), isNull);
    await closeScreen(t);
  });
}

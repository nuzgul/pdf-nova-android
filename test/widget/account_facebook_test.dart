// Continue with Facebook (owner #20): the real AuthService and sign-in screen; only the Facebook Android SDK and
// Firebase are fakes (no network, no Meta app). Proves the wiring, not a real Facebook login.
import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_facebook_auth/flutter_facebook_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:pdf_nova/core/auth/account_api.dart';
import 'package:pdf_nova/core/auth/account_sync.dart';
import 'package:pdf_nova/core/auth/auth_service.dart';
import 'package:pdf_nova/core/auth/firebase_setup.dart';
import 'package:pdf_nova/features/account/account_screens.dart';
import 'package:pdf_nova/features/premium/profile_sheet.dart';

import 'screen_harness.dart';

class _FacebookInfo extends Fake implements UserInfo {
  @override
  String get providerId => 'facebook.com';
}

class _FacebookUser extends Fake implements User {
  @override
  String get uid => 'fb1';
  @override
  String? get email => 'ada@example.com';
  @override
  String? get displayName => 'Ada Lovelace';
  @override
  bool get emailVerified => true;
  @override
  List<UserInfo> get providerData => [_FacebookInfo()];
}

class _Credential extends Fake implements UserCredential {}

/// Firebase as the test controls it: records the credentials it is given; [reject] = the error Firebase answers with.
class _FakeFirebaseAuth extends Fake implements FirebaseAuth {
  final changes = StreamController<User?>.broadcast();
  final credentials = <AuthCredential>[];
  FirebaseAuthException? reject;
  User? _user;
  @override
  User? get currentUser => _user;
  @override
  Stream<User?> userChanges() => changes.stream;
  @override
  Future<UserCredential> signInWithCredential(AuthCredential credential) async {
    credentials.add(credential);
    if (reject != null) throw reject!;
    _user = _FacebookUser();
    changes.add(_user);
    return _Credential();
  }

  @override
  Future<void> signOut() async {
    _user = null;
    changes.add(null);
  }
}

/// The Facebook Android SDK as the test controls it.
class _FakeFacebook extends Fake implements FacebookAuth {
  _FakeFacebook(this.result);
  final LoginResult result;
  final logins = <List<String>>[];
  int logOuts = 0;
  @override
  Future<LoginResult> login({
    List<String> permissions = const ['email', 'public_profile'],
    LoginBehavior loginBehavior = LoginBehavior.nativeWithFallback,
    LoginTracking loginTracking = LoginTracking.limited,
    String? nonce,
  }) async {
    logins.add(permissions);
    return result;
  }

  @override
  Future<void> logOut() async => logOuts++;
}

/// The real AuthService; [configured] stands for a build with both Facebook dart-defines.
class _Auth extends AuthService {
  _Auth(this.fake, this.facebook, {required this.configured});
  final _FakeFirebaseAuth fake;
  final _FakeFacebook facebook;
  final bool configured;
  @override
  FirebaseAuth get firebaseAuth => fake;
  @override
  FacebookAuth get facebookAuth => facebook;
  @override
  bool get facebookAvailable => configured ? FirebaseSetup.ready : super.facebookAvailable;
}

class _Sync extends AccountSync {
  @override
  Future<AccountRemote?> build() async => const AccountRemote(uid: 'fb1', serverPro: false);
}

LoginResult _success() => LoginResult(
  status: LoginStatus.success,
  accessToken: ClassicToken(declinedPermissions: const [], grantedPermissions: const ['public_profile', 'email'], userId: '42', expires: DateTime(2030), tokenString: 'fb-token', applicationId: '1234567890'),
);

Future<void> _settle(WidgetTester t) async {
  for (var i = 0; i < 4; i++) {
    await t.pump(const Duration(milliseconds: 100));
  }
}

/// Home (profile sheet + sign-in) and the real sign-in screen behind go_router, as the app opens it.
Future<_Auth> _open(WidgetTester t, LoginResult result, {required bool configured, FirebaseAuthException? reject}) async {
  final auth = _Auth(_FakeFirebaseAuth()..reject = reject, _FakeFacebook(result), configured: configured);
  addTearDown(auth.fake.changes.close);
  final router = GoRouter(
    routes: [
      GoRoute(
        path: '/',
        builder: (context, _) => Consumer(
          builder: (context, ref, _) => Scaffold(
            body: Column(
              children: [
                TextButton(onPressed: () => context.push('/account/sign-in'), child: const Text('sign in')),
                TextButton(onPressed: () => showProfileSheet(context, ref), child: const Text('profile')),
              ],
            ),
          ),
        ),
      ),
      GoRoute(path: '/account/sign-in', builder: (_, _) => const AccountAuthScreen(create: false)),
    ],
  );
  await pumpScreen(t, Router.withConfig(config: router), overrides: [authServiceProvider.overrideWith(() => auth), accountSyncProvider.overrideWith(_Sync.new)]);
  await t.tap(find.text('sign in'));
  await _settle(t);
  await t.tap(find.byKey(const Key('account-facebook')));
  await _settle(t);
  return auth;
}

void main() {
  setUp(() => FirebaseSetup.debugReady = true);
  tearDown(() => FirebaseSetup.debugReady = false);

  testWidgets('no Facebook app id / client token in this build: Configuration required, the SDK is never called', (t) async {
    final auth = await _open(t, _success(), configured: false);
    expect(find.text('Configuration required'), findsOneWidget);
    expect(auth.facebook.logins, isEmpty);
    expect(auth.fake.credentials, isEmpty);
    expect(auth.state, isA<AuthSignedOut>());
    await closeScreen(t);
  });

  testWidgets('configured: SDK login with public_profile + email only → Firebase facebook.com credential → signed in, sign-out logs out of Facebook', (t) async {
    final auth = await _open(t, _success(), configured: true);
    expect(auth.facebook.logins, [
      ['public_profile', 'email'],
    ]);
    final c = auth.fake.credentials.single;
    expect(c.providerId, 'facebook.com');
    expect(c.accessToken, 'fb-token');
    expect(find.byType(AccountAuthScreen), findsNothing, reason: 'the sign-in screen closes');
    expect((auth.state as AuthSignedIn).user.providers, ['facebook.com']);

    await t.tap(find.text('profile'));
    await _settle(t);
    expect(find.text('Ada Lovelace'), findsOneWidget);
    expect(find.text('ada@example.com'), findsOneWidget);
    await t.tap(find.byKey(const Key('account-sign-out')));
    await _settle(t);
    expect(auth.facebook.logOuts, 1);
    expect(auth.state, isA<AuthSignedOut>());
    await closeScreen(t);
  });

  testWidgets('configured: closing the Facebook dialog signs nobody in and never reaches Firebase', (t) async {
    final auth = await _open(t, LoginResult(status: LoginStatus.cancelled), configured: true);
    expect(auth.facebook.logins, hasLength(1));
    expect(auth.fake.credentials, isEmpty);
    expect(auth.state, isNot(isA<AuthSignedIn>()));
    expect(find.text('Sign-in cancelled.'), findsOneWidget, reason: 'same as Google / Microsoft');
    expect(find.byType(AccountAuthScreen), findsOneWidget);
    await closeScreen(t);
  });

  testWidgets('configured: an SDK failure or a Firebase refusal shows its message, still signed out', (t) async {
    var auth = await _open(t, LoginResult(status: LoginStatus.failed, message: 'Invalid key hash'), configured: true);
    expect(auth.fake.credentials, isEmpty);
    expect(find.text('Something went wrong. Try again.'), findsOneWidget);
    expect(auth.state, isNot(isA<AuthSignedIn>()));
    await closeScreen(t);

    auth = await _open(t, _success(), configured: true, reject: FirebaseAuthException(code: 'account-exists-with-different-credential'));
    expect(auth.fake.credentials, hasLength(1));
    expect(find.text('This e-mail already uses another sign-in method. Sign in with that one first.'), findsOneWidget);
    expect(auth.state, isNot(isA<AuthSignedIn>()));
    await closeScreen(t);
  });
}

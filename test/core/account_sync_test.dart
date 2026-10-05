import 'dart:convert';

import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:pdf_nova/core/auth/account_api.dart';
import 'package:pdf_nova/core/auth/account_sync.dart';
import 'package:pdf_nova/core/auth/auth_service.dart';
import 'package:pdf_nova/core/database/database.dart';
import 'package:pdf_nova/core/providers.dart';

class _Auth extends AuthService {
  _Auth(this.initial);
  final AuthState initial;
  final forced = <bool>[];
  @override
  AuthState build() => initial;
  @override
  Future<String?> idToken({bool forceRefresh = false}) async {
    forced.add(forceRefresh);
    return state is AuthSignedIn ? (forceRefresh ? 'fresh' : 'stale') : null;
  }
}

void main() {
  late PdfNovaDatabase db;
  setUp(() => db = PdfNovaDatabase(NativeDatabase.memory()));
  tearDown(() => db.close());

  Future<(ProviderContainer, _Auth, List<http.Request>)> start(AuthState state, {required bool serverPro, bool firstCall401 = false}) async {
    final auth = _Auth(state);
    final calls = <http.Request>[];
    final client = MockClient((req) async {
      calls.add(req);
      if (firstCall401 && req.headers['authorization'] == 'Bearer stale') return http.Response('{"error":"invalid_token"}', 401);
      return http.Response(
        jsonEncode({
          'uid': 'u1',
          'entitlement': {'pro': serverPro, 'status': serverPro ? 'verified' : 'none'},
        }),
        200,
      );
    });
    final c = ProviderContainer(
      overrides: [
        databaseProvider.overrideWithValue(db),
        authServiceProvider.overrideWith(() => auth),
        accountApiProvider.overrideWith((ref) => AccountApi(ref.read(authServiceProvider.notifier), client: client, base: 'https://api.test')),
      ],
    );
    addTearDown(c.dispose);
    c.listen(isPremiumProvider, (_, _) {});
    await c.read(accountSyncProvider.future).catchError((_) => null);
    return (c, auth, calls);
  }

  test('server-verified Pro on the account makes the app Pro (local Free)', () async {
    final (c, _, calls) = await start(const AuthSignedIn(AccountUser(uid: 'u1')), serverPro: true);
    expect(calls.single.url.path, '/v1/account/me');
    expect(c.read(accountProProvider), isTrue);
    expect(c.read(isPremiumProvider), isTrue);
  });

  test('server says not Pro → stays Free; signed out → no call, Free', () async {
    final (c, _, _) = await start(const AuthSignedIn(AccountUser(uid: 'u1')), serverPro: false);
    expect(c.read(isPremiumProvider), isFalse);
    final (c2, _, calls2) = await start(const AuthSignedOut(), serverPro: true);
    expect(calls2, isEmpty);
    expect(c2.read(isPremiumProvider), isFalse);
  });

  test('an expired ID token is refreshed once (401 → force refresh → retry)', () async {
    final (c, auth, calls) = await start(const AuthSignedIn(AccountUser(uid: 'u1')), serverPro: true, firstCall401: true);
    expect(auth.forced, [false, true]);
    expect(calls.map((r) => r.headers['authorization']), ['Bearer stale', 'Bearer fresh']);
    expect(c.read(accountProProvider), isTrue);
  });

  test('without a backend URL the account adds nothing (no request)', () async {
    final auth = _Auth(const AuthSignedIn(AccountUser(uid: 'u1')));
    final c = ProviderContainer(
      overrides: [
        databaseProvider.overrideWithValue(db),
        authServiceProvider.overrideWith(() => auth),
        accountApiProvider.overrideWith((ref) => AccountApi(auth, base: '')),
      ],
    );
    addTearDown(c.dispose);
    expect(await c.read(accountSyncProvider.future), isNull);
    expect(c.read(isPremiumProvider), isFalse);
  });

  test('avatar initials', () {
    expect(const AccountUser(uid: 'x', displayName: 'Ada Lovelace').initials, 'AL');
    expect(const AccountUser(uid: 'x', email: 'bob.smith@example.com').initials, 'B');
    expect(const AccountUser(uid: 'x').initials, '?');
  });
}

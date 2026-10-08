// Drive clients against a local fake of each provider's REST API (package:http MockClient): the requests are the real
// endpoints, headers and bodies; the responses mimic the documented payloads. No credentials, no network.
import 'dart:convert';
import 'dart:io';

import 'package:flutter_appauth/flutter_appauth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:pdf_nova/core/cloud/cloud_client_base.dart';
import 'package:pdf_nova/core/cloud/cloud_drives.dart';
import 'package:pdf_nova/core/cloud/dropbox_client.dart';
import 'package:pdf_nova/core/cloud/google_drive_client.dart';
import 'package:pdf_nova/core/cloud/graph_client.dart';

class MemStore implements SecureStore {
  final m = <String, String>{};
  @override
  Future<String?> read(String key) async => m[key];
  @override
  Future<void> write(String key, String value) async => m[key] = value;
  @override
  Future<void> delete(String key) async => m.remove(key);
}

typedef Route = http.Response Function(http.Request r);

/// A fake API: routes by "METHOD host/path", records every request.
class FakeApi {
  FakeApi(this.routes);
  final Map<String, Route> routes;
  final calls = <http.Request>[];
  late final client = MockClient((r) async {
    calls.add(r);
    final key = '${r.method} ${r.url.host}${r.url.path}';
    final h = routes[key];
    if (h == null) return http.Response('no route $key', 500);
    return h(r);
  });
  http.Request last(String pathPart) => calls.lastWhere((c) => c.url.toString().contains(pathPart));
}

http.Response json(Object body, [int status = 200, Map<String, String> headers = const {}]) => http.Response(jsonEncode(body), status, headers: {'content-type': 'application/json', ...headers});

Map<String, String> form(http.Request r) => Uri.splitQueryString(r.body);

/// Records the AppAuth request; returns a code + the verifier AppAuth generated.
class FakeAppAuth {
  AuthorizationRequest? request;
  Future<AuthorizationResponse> call(AuthorizationRequest r) async {
    request = r;
    return const AuthorizationResponse(authorizationCode: 'CODE123', codeVerifier: 'VERIFIER456');
  }
}

Future<Directory> tmp() => Directory.systemTemp.createTemp('cloud_test');

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('secure storage', () {
    test('tokens round-trip through the Keystore store without leaking in toString', () async {
      FlutterSecureStorage.setMockInitialValues({});
      final store = KeystoreSecureStore();
      final t = OAuthTokens(access: 'AT', refresh: 'RT', expiresAt: DateTime.fromMillisecondsSinceEpoch(1700000000000), account: 'me@example.com');
      await store.write('cloud.dropbox', jsonEncode(t.toJson()));
      final back = OAuthTokens.fromJson((jsonDecode((await store.read('cloud.dropbox'))!) as Map).cast<String, Object?>());
      expect([back.access, back.refresh, back.expiresAt, back.account], ['AT', 'RT', t.expiresAt, 'me@example.com']);
      expect(back.toString(), isNot(contains('AT')));
      await store.delete('cloud.dropbox');
      expect(await store.read('cloud.dropbox'), isNull);
    });
  });

  group('Dropbox', () {
    late MemStore store;
    late FakeAppAuth appAuth;
    var tokenCalls = 0;
    FakeApi api0(Map<String, Route> extra) => FakeApi({
      'POST api.dropboxapi.com/oauth2/token': (r) {
        tokenCalls++;
        final f = form(r);
        if (f['grant_type'] == 'refresh_token') return f['refresh_token'] == 'RT' ? json({'access_token': 'AT2', 'expires_in': 14400, 'token_type': 'bearer'}) : json({'error': 'invalid_grant'}, 400);
        return json({'access_token': 'AT1', 'refresh_token': 'RT', 'expires_in': 14400, 'token_type': 'bearer', 'account_id': 'dbid:x'});
      },
      'POST api.dropboxapi.com/2/users/get_current_account': (r) => json({
        'email': 'ana@example.com',
        'name': {'display_name': 'Ana'},
      }),
      ...extra,
    });
    setUp(() {
      store = MemStore();
      appAuth = FakeAppAuth();
      tokenCalls = 0;
    });
    DropboxClient client(FakeApi api, {String key = 'APPKEY'}) => DropboxClient(store: store, appKey: key, client: api.client, authorize: appAuth.call);

    test('no App key → Configuration required, nothing sent', () async {
      final api = api0({});
      final c = client(api, key: '');
      expect(c.configured, isFalse);
      await expectLater(c.connect(), throwsA(isA<CloudException>().having((e) => e.kind, 'kind', CloudErrorKind.configurationRequired)));
      expect(appAuth.request, isNull);
      expect(api.calls, isEmpty);
    });

    test('connect: PKCE authorize request + code exchange without a client secret', () async {
      final api = api0({});
      final c = client(api);
      expect(await c.connect(), 'ana@example.com');
      final a = appAuth.request!;
      expect(a.clientId, 'APPKEY');
      expect(a.redirectUrl, 'com.pdfnova.app.oauth://callback');
      // Exactly what the client uses: account label, list/search, download, upload. Nothing more.
      expect(a.scopes, ['account_info.read', 'files.metadata.read', 'files.content.read', 'files.content.write']);
      expect(a.additionalParameters, {'token_access_type': 'offline'});
      expect(a.serviceConfiguration!.authorizationEndpoint, 'https://www.dropbox.com/oauth2/authorize');
      final t = form(api.last('oauth2/token'));
      expect(t, {'grant_type': 'authorization_code', 'code': 'CODE123', 'redirect_uri': 'com.pdfnova.app.oauth://callback', 'client_id': 'APPKEY', 'code_verifier': 'VERIFIER456'});
      expect(t.keys, isNot(contains('client_secret')));
      expect(api.last('get_current_account').headers['Authorization'], 'Bearer AT1');
      final saved = jsonDecode(store.m['cloud.dropbox']!) as Map;
      expect([saved['r'], saved['n']], ['RT', 'ana@example.com']);
      expect(await c.account(), 'ana@example.com');
    });

    test('an authorization response without a PKCE verifier is refused: no code exchange', () async {
      final api = api0({});
      final c = DropboxClient(store: store, appKey: 'K', client: api.client, authorize: (_) async => const AuthorizationResponse(authorizationCode: 'CODE'));
      await expectLater(c.connect(), throwsA(isA<CloudException>().having((e) => e.detail, 'detail', 'no code')));
      expect(api.calls, isEmpty);
      expect(store.m, isEmpty);
    });

    test('user closes the browser → cancelled', () async {
      final c = DropboxClient(
        store: store,
        appKey: 'K',
        client: api0({}).client,
        authorize: (_) async => throw FlutterAppAuthUserCancelledException(code: 'user_cancelled', message: 'x', platformErrorDetails: FlutterAppAuthPlatformErrorDetails()),
      );
      await expectLater(c.connect(), throwsA(isA<CloudException>().having((e) => e.kind, 'kind', CloudErrorKind.cancelled)));
      expect(store.m, isEmpty);
    });

    test('list_folder + continue, folders/files mapped, deleted skipped', () async {
      final api = api0({
        'POST api.dropboxapi.com/2/files/list_folder': (r) => json({
          'entries': [
            {'.tag': 'folder', 'name': 'Invoices', 'path_display': '/Invoices', 'id': 'id:f1'},
            {'.tag': 'file', 'name': 'a.pdf', 'path_display': '/a.pdf', 'id': 'id:a', 'size': 1234, 'server_modified': '2026-09-01T10:00:00Z'},
          ],
          'cursor': 'CUR1',
          'has_more': true,
        }),
        'POST api.dropboxapi.com/2/files/list_folder/continue': (r) => json({
          'entries': [
            {'.tag': 'deleted', 'name': 'gone.pdf', 'path_display': '/gone.pdf'},
            {'.tag': 'file', 'name': 'b.docx', 'path_display': '/b.docx', 'id': 'id:b', 'size': 9},
          ],
          'cursor': 'CUR2',
          'has_more': false,
        }),
      });
      final c = client(api);
      await c.connect();
      final p1 = await c.list(null);
      expect(jsonDecode(api.last('list_folder').body), {'path': '', 'limit': 200});
      expect(p1.entries.map((e) => (e.id, e.folder, e.size)), [('/Invoices', true, null), ('/a.pdf', false, 1234)]);
      expect(p1.cursor, 'CUR1');
      final p2 = await c.list(null, cursor: p1.cursor);
      expect(jsonDecode(api.last('continue').body), {'cursor': 'CUR1'});
      expect(p2.entries.single.name, 'b.docx');
      expect(p2.cursor, isNull);
    });

    test('expired access token → refresh_token grant, retried, refresh token kept', () async {
      var first = true;
      final api = api0({
        'POST api.dropboxapi.com/2/files/list_folder': (r) {
          if (first) {
            first = false;
            return json({
              'error_summary': 'expired_access_token/',
              'error': {'.tag': 'expired_access_token'},
            }, 401);
          }
          expect(r.headers['Authorization'], 'Bearer AT2');
          return json({'entries': [], 'cursor': 'C', 'has_more': false});
        },
      });
      final c = client(api);
      await c.connect();
      await c.list(null);
      final f = form(api.calls.where((r) => r.url.path == '/oauth2/token').last);
      expect(f, {'grant_type': 'refresh_token', 'refresh_token': 'RT', 'client_id': 'APPKEY'});
      final saved = jsonDecode(store.m['cloud.dropbox']!) as Map;
      expect([saved['a'], saved['r']], ['AT2', 'RT']);
      expect(tokenCalls, 2);
    });

    test('revoked grant → authExpired and the stored tokens are deleted', () async {
      final api = api0({
        'POST api.dropboxapi.com/2/files/list_folder': (r) => json({'error_summary': 'invalid_access_token/'}, 401),
      });
      final c = client(api);
      await c.connect();
      store.m['cloud.dropbox'] = store.m['cloud.dropbox']!.replaceFirst('"RT"', '"BAD"');
      final fresh = client(api); // reads the store again
      await expectLater(fresh.list(null), throwsA(isA<CloudException>().having((e) => e.kind, 'kind', CloudErrorKind.authExpired)));
      expect(store.m, isEmpty);
    });

    test('download: Dropbox-API-Arg escapes non-ASCII, progress reported', () async {
      final api = api0({'POST content.dropboxapi.com/2/files/download': (r) => http.Response.bytes(List.filled(3000, 7), 200)});
      final c = client(api);
      await c.connect();
      final dir = await tmp();
      final seen = <int>[];
      final f = await c.download(
        const CloudEntry(id: '/Factures/reçu été.pdf', name: 'reçu été.pdf', size: 3000),
        dir,
        onProgress: (d, _) => seen.add(d),
      );
      final arg = api.last('files/download').headers['Dropbox-API-Arg']!;
      expect(arg, r'{"path":"/Factures/re\u00e7u \u00e9t\u00e9.pdf"}');
      expect(arg.codeUnits.every((u) => u < 128), isTrue);
      expect(await f.length(), 3000);
      expect(seen.last, 3000);
      await dir.delete(recursive: true);
    });

    test('upload: conflict, keep both (autorename), replace (overwrite)', () async {
      final api = api0({
        'POST content.dropboxapi.com/2/files/upload': (r) {
          final arg = jsonDecode(r.headers['Dropbox-API-Arg']!) as Map;
          if (arg['mode'] == 'add' && arg['autorename'] == false) return json({'error_summary': 'path/conflict/file/..'}, 409);
          expect(r.headers['Content-Type'], 'application/octet-stream');
          expect(r.bodyBytes.length, 5);
          return json({'name': arg['autorename'] == true ? 'out (1).pdf' : 'out.pdf', 'path_display': '/Docs/out.pdf', 'id': 'id:o', 'size': 5});
        },
      });
      final c = client(api);
      await c.connect();
      final dir = await tmp();
      final f = File('${dir.path}/out.pdf')..writeAsBytesSync([1, 2, 3, 4, 5]);
      await expectLater(c.upload(f, folderId: '/Docs', name: 'out.pdf'), throwsA(isA<CloudException>().having((e) => e.kind, 'kind', CloudErrorKind.conflict)));
      expect((await c.upload(f, folderId: '/Docs', name: 'out.pdf', conflict: CloudConflict.keepBoth)).name, 'out (1).pdf');
      await c.upload(f, folderId: '/Docs', name: 'out.pdf', conflict: CloudConflict.replace);
      expect(jsonDecode(api.last('files/upload').headers['Dropbox-API-Arg']!), {'path': '/Docs/out.pdf', 'mode': 'overwrite', 'autorename': false, 'mute': false});
      await dir.delete(recursive: true);
    });

    test('rate limit, missing file, offline map to typed errors', () async {
      final api = api0({
        'POST api.dropboxapi.com/2/files/list_folder': (r) => json({'error_summary': 'too_many_requests/'}, 429, {'retry-after': '3'}),
        'POST api.dropboxapi.com/2/files/search_v2': (r) => throw const SocketException('Failed host lookup'),
        'POST content.dropboxapi.com/2/files/download': (r) => json({'error_summary': 'path/not_found/..'}, 409),
      });
      final c = client(api)..wait = (_) async {}; // the Retry-After waits themselves: cloud_network_test.dart
      await c.connect();
      Matcher kind(CloudErrorKind k) => throwsA(isA<CloudException>().having((e) => e.kind, 'kind', k));
      await expectLater(c.list(null), kind(CloudErrorKind.rateLimited));
      await expectLater(c.search('x'), kind(CloudErrorKind.offline));
      final dir = await tmp();
      await expectLater(c.download(const CloudEntry(id: '/x.pdf', name: 'x.pdf'), dir), kind(CloudErrorKind.notFound));
      await dir.delete(recursive: true);
    });

    test('disconnect revokes the token and deletes it', () async {
      final api = api0({'POST api.dropboxapi.com/2/auth/token/revoke': (r) => http.Response('null', 200)});
      final c = client(api);
      await c.connect();
      await c.disconnect();
      expect(api.last('token/revoke').headers['Authorization'], 'Bearer AT1');
      expect(store.m, isEmpty);
      expect(await c.account(), isNull);
    });
  });

  group('Google Drive', () {
    late MemStore store;
    late FakeGoogle tokens;
    setUp(() {
      store = MemStore();
      tokens = FakeGoogle();
    });
    FakeApi api0(Map<String, Route> extra) => FakeApi({
      'GET www.googleapis.com/drive/v3/about': (r) => json({
        'user': {'displayName': 'Ana', 'emailAddress': 'ana@gmail.com'},
      }),
      ...extra,
    });
    GoogleDriveClient client(FakeApi api) => GoogleDriveClient(store: store, configured: true, tokens: tokens, client: api.client);

    test('scopes: drive.readonly (browse) + drive.file (save), or drive.file only', () {
      expect(GoogleDriveClient.scopesFor('readonly'), ['https://www.googleapis.com/auth/drive.readonly', 'https://www.googleapis.com/auth/drive.file']);
      expect(GoogleDriveClient.scopesFor('file'), ['https://www.googleapis.com/auth/drive.file']);
    });

    test('connect → about.user; files.list query; download alt=media', () async {
      final api = api0({
        'GET www.googleapis.com/drive/v3/files': (r) => json({
          'files': [
            {'id': 'F1', 'name': 'Taxes', 'mimeType': 'application/vnd.google-apps.folder', 'modifiedTime': '2026-09-01T10:00:00.000Z'},
            {'id': 'P1', 'name': 'scan.pdf', 'mimeType': 'application/pdf', 'size': '2048', 'modifiedTime': '2026-09-02T10:00:00.000Z'},
          ],
          'nextPageToken': 'NEXT',
        }),
        'GET www.googleapis.com/drive/v3/files/P1': (r) {
          expect(r.url.queryParameters['alt'], 'media');
          return http.Response.bytes(List.filled(2048, 1), 200);
        },
      });
      final c = client(api);
      expect(await c.connect(), 'ana@gmail.com');
      expect(api.last('about').headers['Authorization'], 'Bearer G1');
      final page = await c.list('F0', cursor: 'TOKEN');
      final q = api.last('/files?').url.queryParameters;
      expect(q['q'], "'F0' in parents and trashed = false");
      expect(q['pageToken'], 'TOKEN');
      expect(page.entries.map((e) => (e.name, e.folder, e.size)), [('Taxes', true, null), ('scan.pdf', false, 2048)]);
      expect(page.cursor, 'NEXT');
      final dir = await tmp();
      final f = await c.download(page.entries[1], dir);
      expect(await f.length(), 2048);
      await dir.delete(recursive: true);
    });

    test('search escapes quotes', () async {
      final api = api0({
        'GET www.googleapis.com/drive/v3/files': (r) => json({'files': []}),
      });
      final c = client(api);
      await c.connect();
      await c.search("O'Brien");
      expect(api.last('/files?').url.queryParameters['q'], r"name contains 'O\'Brien' and trashed = false");
    });

    test('multipart upload, conflict → keep both / replace', () async {
      final api = api0({
        'GET www.googleapis.com/drive/v3/files': (r) => json({
          'files': [
            {'id': 'E1', 'name': 'out.pdf', 'mimeType': 'application/pdf'},
            {'id': 'E2', 'name': 'out (2).pdf', 'mimeType': 'application/pdf'},
          ],
        }),
        'POST www.googleapis.com/upload/drive/v3/files': (r) {
          expect(r.url.queryParameters['uploadType'], 'multipart');
          expect(r.headers['Content-Type'], startsWith('multipart/related; boundary='));
          final body = utf8.decode(r.bodyBytes, allowMalformed: true);
          final meta = jsonDecode(RegExp(r'\{.*?\]\}').firstMatch(body)![0]!) as Map;
          expect(meta['parents'], ['FOLDER']);
          expect(body, contains('Content-Type: application/pdf'));
          return json({'id': 'NEW', 'name': meta['name'], 'mimeType': 'application/pdf', 'size': '5'});
        },
        'PATCH www.googleapis.com/upload/drive/v3/files/E1': (r) => json({'id': 'E1', 'name': 'out.pdf', 'mimeType': 'application/pdf', 'size': '5'}),
      });
      final c = client(api);
      await c.connect();
      final dir = await tmp();
      final f = File('${dir.path}/out.pdf')..writeAsBytesSync([1, 2, 3, 4, 5]);
      await expectLater(c.upload(f, folderId: 'FOLDER', name: 'out.pdf'), throwsA(isA<CloudException>().having((e) => e.kind, 'kind', CloudErrorKind.conflict)));
      expect((await c.upload(f, folderId: 'FOLDER', name: 'out.pdf', conflict: CloudConflict.keepBoth)).name, 'out (3).pdf');
      expect((await c.upload(f, folderId: 'FOLDER', name: 'out.pdf', conflict: CloudConflict.replace)).id, 'E1');
      expect(api.last('upload/drive/v3/files/E1').method, 'PATCH');
      await dir.delete(recursive: true);
    });

    test('files over 5 MB use a resumable session', () async {
      final api = api0({
        'GET www.googleapis.com/drive/v3/files': (r) => json({'files': []}),
        'POST www.googleapis.com/upload/drive/v3/files': (r) {
          expect(r.url.queryParameters['uploadType'], 'resumable');
          expect(r.headers['X-Upload-Content-Length'], '${6 * 1024 * 1024}');
          return http.Response('', 200, headers: {'location': 'https://www.googleapis.com/upload/drive/v3/files?upload_id=SESSION'});
        },
        'PUT www.googleapis.com/upload/drive/v3/files': (r) {
          expect(r.url.queryParameters['upload_id'], 'SESSION');
          expect(r.bodyBytes.length, 6 * 1024 * 1024);
          return json({'id': 'BIG', 'name': 'big.pdf', 'mimeType': 'application/pdf'});
        },
      });
      final c = client(api);
      await c.connect();
      final dir = await tmp();
      final f = File('${dir.path}/big.pdf')..writeAsBytesSync(List.filled(6 * 1024 * 1024, 0));
      expect((await c.upload(f, name: 'big.pdf')).id, 'BIG');
      await dir.delete(recursive: true);
    });

    test('401 → cached token cleared, silent re-authorisation, retry; grant gone → authExpired', () async {
      var n = 0;
      final api = api0({
        'GET www.googleapis.com/drive/v3/files': (r) => n++ == 0 ? json({'error': 'invalid'}, 401) : json({'files': []}),
      });
      final c = client(api);
      await c.connect();
      await c.list(null);
      expect(tokens.cleared, ['G1']);
      expect(api.last('/files?').headers['Authorization'], 'Bearer G2');
      tokens.grantGone = true;
      n = 0;
      await expectLater(c.list(null), throwsA(isA<CloudException>().having((e) => e.kind, 'kind', CloudErrorKind.authExpired)));
      expect(store.m, isEmpty);
    });

    test('403 rateLimitExceeded → rateLimited; other 403 → insufficientScope', () async {
      var limited = true;
      final api = api0({
        'GET www.googleapis.com/drive/v3/files': (r) => json({
          'error': {
            'errors': [
              {'reason': limited ? 'userRateLimitExceeded' : 'insufficientPermissions'},
            ],
          },
        }, 403),
      });
      final c = client(api)..wait = (_) async {};
      await c.connect();
      await expectLater(c.list(null), throwsA(isA<CloudException>().having((e) => e.kind, 'kind', CloudErrorKind.rateLimited)));
      limited = false;
      await expectLater(c.list(null), throwsA(isA<CloudException>().having((e) => e.kind, 'kind', CloudErrorKind.insufficientScope)));
    });

    test('disconnect revokes at Google and deletes the local grant', () async {
      final api = api0({'POST oauth2.googleapis.com/revoke': (r) => http.Response('', 200)});
      final c = client(api);
      await c.connect();
      await c.disconnect();
      expect(form(api.last('revoke')), {'token': 'G1'});
      expect(store.m, isEmpty);
    });
  });

  group('OAuth configuration (no secret, minimal scopes, redirect = manifest)', () {
    test('no client secret anywhere in the app code', () {
      for (final f in Directory('lib').listSync(recursive: true).whereType<File>().where((f) => f.path.endsWith('.dart'))) {
        final src = f.readAsStringSync();
        expect(RegExp(r'client_secret|clientSecret|app_secret|appSecret', caseSensitive: false).hasMatch(src), isFalse, reason: f.path);
      }
    });

    test('redirect URI per flavor = the appAuthRedirectScheme of that flavor in build.gradle.kts', () {
      final gradle = File('android/app/build.gradle.kts').readAsStringSync();
      for (final (flavor, name) in [(null, 'prod'), ('qa', 'qa')]) {
        final block = RegExp('create\\("$name"\\)\\s*\\{([^}]*)\\}').firstMatch(gradle)![1]!;
        final scheme = RegExp(r'manifestPlaceholders\["appAuthRedirectScheme"\] = "([^"]+)"').firstMatch(block)![1]!;
        expect(CloudConfig.redirectUriFor(flavor), '$scheme://callback', reason: name);
      }
      expect(CloudConfig.redirectUriFor(null), 'com.pdfnova.app.oauth://callback');
      expect(CloudConfig.redirectUriFor('qa'), 'com.pdfnova.app.qa.oauth://callback');
    });

    test('the app builds no SharePoint client: Sites.Read.All is never requested; OneDrive asks only for what it uses', () {
      final container = ProviderContainer(overrides: [cloudSecureStoreProvider.overrideWithValue(MemStore())]);
      addTearDown(container.dispose);
      final clients = container.read(cloudClientsProvider);
      expect(clients.keys, unorderedEquals(CloudDrive.mobile));
      final od = clients[CloudDrive.oneDrive]! as GraphClient;
      expect(od.oauth.scopes, ['offline_access', 'User.Read', 'Files.ReadWrite']);
      expect(od.oauth.authorizationEndpoint, 'https://login.microsoftonline.com/common/oauth2/v2.0/authorize');
      final db = clients[CloudDrive.dropbox]! as DropboxClient;
      expect(db.oauth.extraParams, {'token_access_type': 'offline'});
    });
  });

  group('Microsoft Graph', () {
    late MemStore store;
    late FakeAppAuth appAuth;
    FakeApi api0(Map<String, Route> extra) => FakeApi({
      'POST login.microsoftonline.com/common/oauth2/v2.0/token': (r) {
        final f = form(r);
        if (f['grant_type'] == 'refresh_token') return json({'access_token': 'MS2', 'refresh_token': 'RT2', 'expires_in': 3600});
        return json({'access_token': 'MS1', 'refresh_token': 'RT1', 'expires_in': 3600, 'token_type': 'Bearer'});
      },
      'GET graph.microsoft.com/v1.0/me': (r) => json({'displayName': 'Ana', 'mail': null, 'userPrincipalName': 'ana@contoso.com'}),
      ...extra,
    });
    setUp(() {
      store = MemStore();
      appAuth = FakeAppAuth();
    });
    GraphClient client(CloudDrive d, FakeApi api) => GraphClient(d, store: store, clientId: 'MSID', client: api.client, authorize: appAuth.call);

    test('OneDrive connect: scopes, select_account, code exchange without secret', () async {
      final api = api0({});
      expect(await client(CloudDrive.oneDrive, api).connect(), 'ana@contoso.com');
      final a = appAuth.request!;
      expect(a.scopes, ['offline_access', 'User.Read', 'Files.ReadWrite']);
      expect(a.promptValues, ['select_account']);
      expect(a.serviceConfiguration!.authorizationEndpoint, 'https://login.microsoftonline.com/common/oauth2/v2.0/authorize');
      final t = form(api.last('/token'));
      expect(t['code_verifier'], 'VERIFIER456');
      expect(t.keys, isNot(contains('client_secret')));
    });

    test('root children, nextLink paging, 302 download fetched without the token', () async {
      final api = api0({
        'GET graph.microsoft.com/v1.0/me/drive/root/children': (r) => json({
          'value': [
            {
              'id': 'ITEM1',
              'name': 'Work',
              'folder': {'childCount': 2},
            },
            {
              'id': 'ITEM2',
              'name': 'deck.pptx',
              'size': 77,
              'file': {'mimeType': 'application/vnd.openxmlformats-officedocument.presentationml.presentation'},
              'lastModifiedDateTime': '2026-09-03T08:00:00Z',
            },
          ],
          '@odata.nextLink': 'https://graph.microsoft.com/v1.0/me/drive/root/children?\$skiptoken=ABC',
        }),
        'GET graph.microsoft.com/v1.0/me/drive/items/ITEM2/content': (r) {
          expect(r.followRedirects, isFalse);
          return http.Response('', 302, headers: {'location': 'https://public.dm.files.1drv.com/y4m/deck.pptx'});
        },
        'GET public.dm.files.1drv.com/y4m/deck.pptx': (r) {
          expect(r.headers.containsKey('Authorization'), isFalse);
          return http.Response.bytes(List.filled(77, 3), 200);
        },
      });
      final c = client(CloudDrive.oneDrive, api);
      await c.connect();
      final page = await c.list(null);
      expect(page.entries.map((e) => (e.id, e.folder)), [('ITEM1', true), ('ITEM2', false)]);
      expect(page.cursor, contains('skiptoken=ABC'));
      final dir = await tmp();
      expect(await (await c.download(page.entries[1], dir)).length(), 77);
      await dir.delete(recursive: true);
    });

    test('small upload PUT …:/name:/content with conflictBehavior; 409 → conflict', () async {
      final api = api0({
        'PUT graph.microsoft.com/v1.0/me/drive/items/PARENT:/My%20file.pdf:/content': (r) {
          final b = r.url.queryParameters['@microsoft.graph.conflictBehavior'];
          if (b == 'fail') {
            return json({
              'error': {'code': 'nameAlreadyExists', 'message': 'exists'},
            }, 409);
          }
          return json({'id': 'UP', 'name': b == 'rename' ? 'My file 1.pdf' : 'My file.pdf', 'size': 5, 'file': {}});
        },
      });
      final c = client(CloudDrive.oneDrive, api);
      await c.connect();
      final dir = await tmp();
      final f = File('${dir.path}/x.pdf')..writeAsBytesSync([1, 2, 3, 4, 5]);
      await expectLater(c.upload(f, folderId: 'PARENT', name: 'My file.pdf'), throwsA(isA<CloudException>().having((e) => e.kind, 'kind', CloudErrorKind.conflict)));
      expect((await c.upload(f, folderId: 'PARENT', name: 'My file.pdf', conflict: CloudConflict.keepBoth)).name, 'My file 1.pdf');
      expect(api.last(':/content').url.toString(), contains('My%20file.pdf'));
      await dir.delete(recursive: true);
    });

    test('over 4 MB: upload session in 320 KiB-multiple chunks, no bearer token on the session URL', () async {
      final ranges = <String>[];
      final api = api0({
        'POST graph.microsoft.com/v1.0/me/drive/root:/big.pdf:/createUploadSession': (r) {
          expect(jsonDecode(r.body), {
            'item': {'@microsoft.graph.conflictBehavior': 'replace'},
          });
          return json({'uploadUrl': 'https://sn3302.up.1drv.com/up/SESSION', 'expirationDateTime': '2026-10-04T00:00:00Z'});
        },
        'PUT sn3302.up.1drv.com/up/SESSION': (r) {
          expect(r.headers.containsKey('Authorization'), isFalse);
          ranges.add(r.headers['Content-Range']!);
          final done = ranges.length == 2;
          return done
              ? json({'id': 'BIG', 'name': 'big.pdf', 'size': 5 * 1024 * 1024, 'file': {}}, 201)
              : json({
                  'nextExpectedRanges': ['${GraphClient.chunk}-'],
                }, 202);
        },
      });
      final c = client(CloudDrive.oneDrive, api);
      await c.connect();
      final dir = await tmp();
      final size = 5 * 1024 * 1024;
      final f = File('${dir.path}/big.pdf')..writeAsBytesSync(List.filled(size, 0));
      expect((await c.upload(f, name: 'big.pdf', conflict: CloudConflict.replace)).id, 'BIG');
      expect(GraphClient.chunk % (320 * 1024), 0);
      expect(ranges, ['bytes 0-${GraphClient.chunk - 1}/$size', 'bytes ${GraphClient.chunk}-${size - 1}/$size']);
      await dir.delete(recursive: true);
    });

    test('refresh rotates the refresh token', () async {
      var n = 0;
      final api = api0({
        'GET graph.microsoft.com/v1.0/me/drive/root/children': (r) => n++ == 0 ? json({}, 401) : json({'value': []}),
      });
      final c = client(CloudDrive.oneDrive, api);
      await c.connect();
      await c.list(null);
      expect(form(api.last('/token'))['refresh_token'], 'RT1');
      final saved = jsonDecode(store.m['cloud.oneDrive']!) as Map;
      expect([saved['a'], saved['r']], ['MS2', 'RT2']);
    });

    test('SharePoint: sites → libraries → items; saving only inside a library', () async {
      final api = api0({
        'GET graph.microsoft.com/v1.0/sites': (r) {
          expect(r.url.queryParameters['search'], '*');
          return json({
            'value': [
              {'id': 'contoso.sharepoint.com,S1,W1', 'displayName': 'Finance'},
            ],
          });
        },
        'GET graph.microsoft.com/v1.0/sites/contoso.sharepoint.com,S1,W1/drives': (r) => json({
          'value': [
            {'id': 'DRV', 'name': 'Documents'},
          ],
        }),
        'GET graph.microsoft.com/v1.0/drives/DRV/root/children': (r) => json({
          'value': [
            {
              'id': 'I1',
              'name': 'budget.xlsx',
              'size': 10,
              'file': {},
              'parentReference': {'driveId': 'DRV'},
            },
          ],
        }),
      });
      final c = client(CloudDrive.sharePoint, api);
      await c.connect();
      expect(appAuth.request!.scopes, containsAll(['Sites.Read.All', 'Files.ReadWrite.All', 'offline_access']));
      final sites = await c.list(null);
      expect(sites.entries.single.id, 's|contoso.sharepoint.com,S1,W1');
      expect(c.canUploadTo(null), isFalse);
      expect(c.canUploadTo(sites.entries.single.id), isFalse);
      final libs = await c.list(sites.entries.single.id);
      expect(libs.entries.single.id, 'd|DRV|');
      expect(c.canUploadTo('d|DRV|'), isTrue);
      final items = await c.list('d|DRV|');
      expect(items.entries.single.id, 'd|DRV|I1');
    });
  });
}

class FakeGoogle implements GoogleTokenSource {
  var n = 0;
  var grantGone = false;
  final cleared = <String>[];
  @override
  Future<String> authorize() async => 'G${++n}';
  @override
  Future<String?> silent() async => grantGone ? null : 'G${++n}';
  @override
  Future<void> clear(String accessToken) async => cleared.add(accessToken);
}

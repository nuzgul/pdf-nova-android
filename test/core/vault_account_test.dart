// Vault Sync on the PDF NOVA account, against a scripted HTTP fake (no network): the account token goes with every
// request, an expired one is refreshed once, signed out / Offline mode send nothing, and the offline queue
// survives a restart. The real server + Firebase Auth emulator run is the E2E test in vault_sync_test.dart.
import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:path/path.dart' as p;
import 'package:pdf_nova/core/vault/vault_api.dart';
import 'package:pdf_nova/core/vault/vault_sync.dart';

import 'vault_sync_test.dart' show MemoryLibrary, XorWrapper;

/// A minimal Vault server: create, empty change feed, chunk uploads, commits. Records every request.
class FakeVault {
  final calls = <http.Request>[]; // requests the account token was accepted for
  var down = false; // true: the network is gone
  final tokensSeen = <String?>[];
  String validToken = 'id-token-1';
  late final client = MockClient((r) async {
    if (down) throw const SocketException('no route to host');
    tokensSeen.add(r.headers['authorization']);
    if (r.headers['authorization'] != 'Bearer $validToken') return http.Response('{"error":"invalid_token","reason":"expired"}', 401);
    calls.add(r); // accepted requests
    final path = r.url.path;
    final j = {'content-type': 'application/json'};
    if (path == '/v1/vault/create') return http.Response(jsonEncode({'device_id': 'dev-1', 'token': 'device-session-token-0001'}), 200, headers: j);
    if (r.headers['x-vault-token'] != 'device-session-token-0001') return http.Response('{"error":"device_revoked"}', 401);
    if (path == '/v1/vault/changes') return http.Response(jsonEncode({'items': [], 'cursor': 0, 'more': false}), 200, headers: j);
    if (r.method == 'PUT' && path.contains('/chunks/')) return http.Response('', 204);
    if (path.endsWith('/commit')) return http.Response(jsonEncode({'version': 1, 'seq': 1}), 200, headers: j);
    return http.Response('{"error":"not found"}', 404, headers: j);
  });
  int count(String part) => calls.where((c) => c.url.path.contains(part)).length;
}

void main() {
  late Directory tmp;
  setUp(() async => tmp = await Directory.systemTemp.createTemp('vault_acct'));
  tearDown(() async => tmp.delete(recursive: true));

  VaultSync engine(FakeVault server, MemoryLibrary lib, {required Future<String?> Function({bool force}) token, bool Function()? blocked}) =>
      VaultSync(dir: Directory(p.join(tmp.path, 'state')), library: lib, wrapper: XorWrapper(), baseUrl: 'https://vault.test', client: server.client, accountToken: token, blocked: blocked);

  test('every request carries the account token and the device token; an expired ID token is refreshed once', () async {
    final server = FakeVault();
    final lib = MemoryLibrary(await Directory(p.join(tmp.path, 'lib')).create());
    await lib.put('a.pdf', List.filled(3000, 7));
    var refreshes = 0;
    final v = engine(
      server,
      lib,
      token: ({bool force = false}) async {
        if (force) refreshes++;
        return force ? 'id-token-2' : 'id-token-1';
      },
    );
    await v.create('Phone');
    server.validToken = 'id-token-2'; // the first token expired meanwhile
    await v.sync();
    expect(v.status.value.phase, VaultPhase.idle, reason: '${v.status.value.error}');
    expect(refreshes, greaterThan(0));
    expect(server.tokensSeen, containsAllInOrder(['Bearer id-token-1', 'Bearer id-token-2']), reason: 'refused once, then the fresh token');
    expect(server.calls.where((c) => c.url.path != '/v1/vault/create').every((c) => c.headers['x-vault-token'] == 'device-session-token-0001'), isTrue);
    expect(server.count('/commit'), 1);
    v.dispose();
  });

  test('signed out: "Sign in required", nothing is sent; create needs the account too', () async {
    final server = FakeVault();
    final lib = MemoryLibrary(await Directory(p.join(tmp.path, 'lib')).create());
    String? token = 'id-token-1';
    final v = engine(server, lib, token: ({bool force = false}) async => token);
    await v.create('Phone');
    await lib.put('a.pdf', List.filled(10, 1));
    token = null; // signed out
    final before = server.calls.length;
    await v.sync();
    expect(v.status.value.phase, VaultPhase.signedOut);
    expect(v.status.value.pending, 1, reason: 'the change waits for the next sign-in');
    expect(server.calls.length, before, reason: 'nothing sent while signed out');
    // Signed in again → it syncs.
    token = 'id-token-1';
    await v.sync();
    expect(v.status.value.phase, VaultPhase.idle);
    expect(server.count('/commit'), 1);

    final fresh = VaultSync(
      dir: Directory(p.join(tmp.path, 's2')),
      library: lib,
      wrapper: XorWrapper(),
      baseUrl: 'https://vault.test',
      client: server.client,
      accountToken: ({bool force = false}) async => null,
    );
    await expectLater(fresh.create('Other'), throwsA(isA<VaultHttpError>().having((e) => e.accountRequired, 'accountRequired', isTrue)));
    expect(fresh.configured, isFalse);
    v.dispose();
    fresh.dispose();
  });

  test('Offline mode: paused, nothing sent, changes queued; switched off → uploaded', () async {
    final server = FakeVault();
    final lib = MemoryLibrary(await Directory(p.join(tmp.path, 'lib')).create());
    var offlineMode = false;
    final v = engine(server, lib, token: ({bool force = false}) async => 'id-token-1', blocked: () => offlineMode);
    await v.create('Phone');
    offlineMode = true;
    await lib.put('a.pdf', List.filled(10, 1));
    await lib.put('b.pdf', List.filled(20, 2));
    final before = server.calls.length;
    await v.sync();
    expect(v.status.value.phase, VaultPhase.offline);
    expect(v.paused, isTrue);
    expect(v.status.value.pending, 2);
    expect(server.calls.length, before);
    offlineMode = false;
    await v.sync();
    expect(v.status.value.phase, VaultPhase.idle);
    expect(server.count('/commit'), 2);
    v.dispose();
  });

  test('no network: "Offline" with the queue; the queue survives an app restart and is uploaded later', () async {
    final server = FakeVault();
    final lib = MemoryLibrary(await Directory(p.join(tmp.path, 'lib')).create());
    final v = engine(server, lib, token: ({bool force = false}) async => 'id-token-1');
    await v.create('Phone');
    final r = Random(3);
    await lib.put('big.pdf', List.generate(2500000, (_) => r.nextInt(256))); // 3 chunks
    await lib.put('small.pdf', List.filled(10, 1));
    server.down = true;
    await v.sync();
    expect(v.status.value.phase, VaultPhase.offline);
    expect(v.status.value.pending, 2);
    v.dispose();

    // "Restart": a new engine reads the saved state (keys through the wrapper) and finds the same queue.
    final again = engine(server, lib, token: ({bool force = false}) async => 'id-token-1');
    await again.init();
    expect(again.configured, isTrue);
    await again.refreshPending();
    expect(again.status.value.pending, 2);
    server.down = false;
    final progress = <int>[];
    again.status.addListener(() {
      if (again.status.value.phase == VaultPhase.syncing && again.status.value.totalBytes > 0) progress.add(again.status.value.doneBytes);
    });
    await again.sync();
    expect(again.status.value.phase, VaultPhase.idle, reason: '${again.status.value.error}');
    expect(server.count('/chunks/'), 4, reason: '3 chunks + 1');
    expect(server.count('/commit'), 2);
    expect(progress.last, 2500010, reason: 'upload progress reaches the total');
    again.dispose();
  });
}

import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'dart:typed_data';

import 'package:cryptography/cryptography.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:pdf_nova/core/vault/vault_api.dart';
import 'package:pdf_nova/core/vault/vault_crypto.dart';
import 'package:pdf_nova/core/vault/vault_sync.dart';
import 'package:path/path.dart' as p;

/// A device's library in a temp folder.
class MemoryLibrary implements VaultLibrary {
  MemoryLibrary(this.root);
  final Directory root;
  final docs = <String, LocalDoc>{};
  var _n = 0;

  Future<LocalDoc> put(String name, List<int> bytes, {String? folder}) async {
    final id = 'doc${_n++}';
    final f = File(p.join(root.path, '$id-$name'));
    await f.writeAsBytes(bytes);
    return docs[id] = LocalDoc(id: id, path: f.path, name: name, folder: folder);
  }

  @override
  Future<List<LocalDoc>> all() async => docs.values.toList();
  @override
  Future<LocalDoc?> byId(String id) async => docs[id];
  @override
  Future<LocalDoc> add(File content, Map<String, Object?> meta) async {
    final d = await put(meta['n'] as String, await content.readAsBytes(), folder: meta['f'] as String?);
    await content.delete();
    return d;
  }

  @override
  Future<void> replaceContent(String id, File content) async {
    await content.copy(docs[id]!.path);
    await content.delete();
  }

  @override
  Future<LocalDoc> applyMeta(String id, Map<String, Object?> meta) async {
    final d = docs[id]!;
    return docs[id] = LocalDoc(
      id: id,
      path: d.path,
      name: meta['n'] as String,
      folder: meta['f'] as String?,
      category: meta['c'] as String?,
      tags: meta['t'] as String? ?? '',
      favorite: meta['fav'] == true,
    );
  }

  @override
  Future<void> rename(String id, String name) async {
    final d = docs[id]!;
    docs[id] = LocalDoc(id: id, path: d.path, name: name, folder: d.folder);
  }

  @override
  Future<void> delete(String id) async {
    final d = docs.remove(id);
    if (d != null) await File(d.path).delete();
  }

  @override
  Future<Directory> tempDir() async => root;
}

/// Test-only wrapper (the app uses the Android Keystore).
class XorWrapper implements KeyWrapper {
  @override
  Future<Uint8List> wrap(Uint8List secret) async => Uint8List.fromList([for (final b in secret) b ^ 0x5a]);
  @override
  Future<Uint8List> unwrap(Uint8List wrapped) async => Uint8List.fromList([for (final b in wrapped) b ^ 0x5a]);
  @override
  Future<void> forget() async {}
}

Uint8List _bytes(int n, int seed) {
  final r = Random(seed);
  return Uint8List.fromList(List.generate(n, (_) => r.nextInt(256)));
}

void main() {
  test('vault code round trip; typos are caught', () async {
    final k = await VaultKeys.create();
    final code = k.code;
    expect(code.replaceAll('-', '').length, 82);
    final back = decodeVaultCode(code.toLowerCase().replaceAll('-', ' '))!;
    expect(back.vaultId, k.vaultId);
    expect(back.vaultKey, k.vaultKey);
    final typo = code.replaceRange(10, 11, code[10] == 'A' ? 'B' : 'A');
    expect(decodeVaultCode(typo), isNull);
    expect(decodeVaultCode('not a code'), isNull);
  });

  test('chunks are AES-GCM sealed and bound to their place; another vault key cannot open them', () async {
    final a = await VaultKeys.create();
    final b = await VaultKeys.create();
    final data = _bytes(5000, 1);
    final sealed = await a.seal(data, a.chunkAad('item', 'up', 0, 1));
    expect(sealed.length, data.length + 28);
    expect(await a.open(sealed, a.chunkAad('item', 'up', 0, 1)), data);
    await expectLater(a.open(sealed, a.chunkAad('item', 'up', 1, 2)), throwsA(isA<SecretBoxAuthenticationError>()));
    await expectLater(b.open(sealed, b.chunkAad('item', 'up', 0, 1)), throwsA(isA<SecretBoxAuthenticationError>()));
    // Same vault code on another device: same keys.
    final again = await VaultKeys.derive(a.vaultId, a.vaultKey);
    expect(await again.open(sealed, a.chunkAad('item', 'up', 0, 1)), data);
    expect(again.auth, a.auth);
  });

  test('an item that fails to apply (not a network error) is skipped, not retried; the rest syncs and local changes upload', () async {
    final server = _FakeVaultServer();
    final tmp = await Directory.systemTemp.createTemp('vault_skip');
    final libA = MemoryLibrary(await Directory(p.join(tmp.path, 'a')).create());
    final libB = MemoryLibrary(await Directory(p.join(tmp.path, 'b')).create());
    VaultSync device(MemoryLibrary lib, String state) =>
        VaultSync(dir: Directory(p.join(tmp.path, state)), library: lib, wrapper: XorWrapper(), baseUrl: 'https://vault.test', client: MockClient(server.handle));
    final a = device(libA, 'sa');
    var b = device(libB, 'sb');
    try {
      await libA.put('X.pdf', _bytes(3000, 1));
      final y = await libA.put('Y.pdf', _bytes(3000, 2));
      await libA.put('Z.pdf', _bytes(3000, 3));
      final code = await a.create('A');
      await a.sync();
      expect(server.items.length, 3);
      final yItem = server.items.values.firstWhere((i) => i.seq == 2);
      yItem.chunks[0]![10] ^= 0xff; // corrupt on the server: decryption fails on B (SecretBoxAuthenticationError)

      await libB.put('Local.pdf', _bytes(2000, 4)); // B's own change, made before its first sync
      await b.join(code, 'B');
      await b.sync();
      expect(b.status.value.phase, VaultPhase.idle, reason: '${b.status.value.error}');
      expect(b.status.value.skipped, 1);
      expect(libB.docs.values.map((d) => d.name).toSet(), {'Local.pdf', 'X.pdf', 'Z.pdf'});
      expect(server.items.length, 4, reason: 'the local document was uploaded in the same run');
      final state = File(p.join(tmp.path, 'sb', 'state.json'));
      var j = jsonDecode(await state.readAsString()) as Map;
      expect(j['cursor'], 3, reason: 'cursor moved past the skipped item');
      expect((j['skipped'] as Map).keys, [yItem.id]);

      // Next run re-reads the whole feed (fresh process, cursor reset): the skipped item is not fetched again.
      b.dispose();
      j['cursor'] = 0;
      await state.writeAsString(jsonEncode(j));
      b = device(libB, 'sb');
      await b.init();
      expect(b.status.value.skipped, 1);
      final gets = server.chunkGets[yItem.id];
      await b.sync();
      expect(b.status.value.phase, VaultPhase.idle);
      expect(server.chunkGets[yItem.id], gets, reason: 'not retried');
      expect(b.status.value.skipped, 1);
      expect(libB.docs.length, 3);

      // A new revision of the item is tried again.
      await File(y.path).writeAsBytes(_bytes(3500, 5));
      await a.sync();
      await b.sync();
      expect(b.status.value.skipped, 0);
      expect(libB.docs.values.map((d) => d.name).toSet(), {'Local.pdf', 'X.pdf', 'Y.pdf', 'Z.pdf'});
    } finally {
      a.dispose();
      b.dispose();
      await tmp.delete(recursive: true);
    }
  });

  test('a document too big for the vault: deletions still go out and the other documents upload; "full" is reported', () async {
    // Audit 2026-11-21: the push sent deletions last and stopped at the first 413, so deleting documents to make room
    // never reached the server and nothing else synced again.
    final server = _FakeVaultServer();
    final tmp = await Directory.systemTemp.createTemp('vault_full');
    final lib = MemoryLibrary(await Directory(p.join(tmp.path, 'a')).create());
    final a = VaultSync(dir: Directory(p.join(tmp.path, 'sa')), library: lib, wrapper: XorWrapper(), baseUrl: 'https://vault.test', client: MockClient(server.handle));
    try {
      final old = await lib.put('Old.pdf', _bytes(3000, 1));
      await a.create('A');
      await a.sync();
      expect(server.items.length, 1);
      await lib.put('Huge.pdf', _bytes(9000, 2)); // listed first: refused by the server
      await lib.put('Small.pdf', _bytes(1000, 3));
      await lib.delete(old.id);
      server.maxChunk = 5000;
      await a.sync();
      expect(a.status.value.phase, VaultPhase.error);
      expect((a.status.value.error as VaultHttpError).full, isTrue, reason: 'the user is told the vault is full');
      expect(server.items.values.where((i) => i.deleted), hasLength(1), reason: 'the deletion reached the server');
      expect(server.items.values.where((i) => !i.deleted), hasLength(1), reason: 'Small.pdf uploaded despite Huge.pdf');
    } finally {
      a.dispose();
      await tmp.delete(recursive: true);
    }
  });

  test('a commit applied on the server whose answer was lost: the next sync adopts it, no "(conflict …)" copy', () async {
    // Audit 2026-11-21: this device's own edit came back as a change made on both devices.
    final server = _FakeVaultServer();
    final tmp = await Directory.systemTemp.createTemp('vault_lost');
    final lib = MemoryLibrary(await Directory(p.join(tmp.path, 'a')).create());
    final a = VaultSync(dir: Directory(p.join(tmp.path, 'sa')), library: lib, wrapper: XorWrapper(), baseUrl: 'https://vault.test', client: MockClient(server.handle));
    try {
      final doc = await lib.put('Report.pdf', _bytes(3000, 1));
      await a.create('A');
      await a.sync();
      await File(doc.path).writeAsBytes(_bytes(3200, 2)); // edited here
      server.loseNextCommitAnswer = true;
      await a.sync();
      expect(a.status.value.phase, isNot(VaultPhase.idle), reason: 'the answer never arrived');
      await a.sync();
      expect(a.status.value.phase, VaultPhase.idle, reason: '${a.status.value.error}');
      expect(lib.docs.values.map((d) => d.name), ['Report.pdf'], reason: 'no conflict copy of our own edit');
      expect(a.status.value.conflicts, 0);
    } finally {
      a.dispose();
      await tmp.delete(recursive: true);
    }
  });

  // End-to-end test against a real Vault API. Vault Sync needs the PDF NOVA account, so the server must accept the
  // account tokens: run the Worker locally with the Firebase Auth emulator (docs/VAULT_SYNC.md → "Verify"):
  //   PDFNOVA_VAULT_E2E=http://127.0.0.1:8787 PDFNOVA_AUTH_EMULATOR=127.0.0.1:9099 flutter test test/core/vault_sync_test.dart
  final base = Platform.environment['PDFNOVA_VAULT_E2E'];
  final emulator = Platform.environment['PDFNOVA_AUTH_EMULATOR'];

  /// A new Firebase account on the Auth emulator → its ID token (the same REST call the SDK makes).
  Future<String> signUp(String who) async {
    final r = await http.post(
      Uri.parse('http://$emulator/identitytoolkit.googleapis.com/v1/accounts:signUp?key=demo-key'),
      headers: {'content-type': 'application/json'},
      body: jsonEncode({'email': '$who${DateTime.now().microsecondsSinceEpoch}@example.com', 'password': 'pass-$who-123', 'returnSecureToken': true}),
    );
    return (jsonDecode(r.body) as Map)['idToken'] as String;
  }

  test(
    'two devices of one account: encrypted upload, join with the code, download, rename, edit, conflict, delete, revoke; other account refused; account deletion',
    () async {
      final tmp = await Directory.systemTemp.createTemp('vault_e2e');
      final libA = MemoryLibrary(await Directory(p.join(tmp.path, 'a')).create());
      final libB = MemoryLibrary(await Directory(p.join(tmp.path, 'b')).create());
      final alice = emulator == null ? null : await signUp('alice');
      final bob = emulator == null ? null : await signUp('bob');
      Future<String?> aliceToken({bool force = false}) async => alice;
      final a = VaultSync(dir: Directory(p.join(tmp.path, 'sa')), library: libA, wrapper: XorWrapper(), baseUrl: base!, accountToken: alice == null ? null : aliceToken);
      final b = VaultSync(dir: Directory(p.join(tmp.path, 'sb')), library: libB, wrapper: XorWrapper(), baseUrl: base, accountToken: alice == null ? null : aliceToken);
      try {
        final big = _bytes(2500000, 7); // 3 chunks
        final docA = await libA.put('Contract.pdf', big, folder: 'Work');
        await libA.put('Note.pdf', _bytes(1000, 8));
        final code = await a.create('Phone A');
        await a.sync();
        expect(a.status.value.phase, VaultPhase.idle, reason: '${a.status.value.error}');

        if (bob != null) {
          // Another PDF NOVA account with the right code: refused, nothing downloaded.
          final intruder = VaultSync(
            dir: Directory(p.join(tmp.path, 'sx')),
            library: MemoryLibrary(await Directory(p.join(tmp.path, 'x')).create()),
            wrapper: XorWrapper(),
            baseUrl: base,
            accountToken: ({bool force = false}) async => bob,
          );
          await expectLater(intruder.join(code, 'Intruder'), throwsA(isA<VaultHttpError>().having((e) => e.wrongAccount, 'wrongAccount', isTrue)));
          expect(intruder.configured, isFalse);
          intruder.dispose();
        }
        await b.join(code, 'Phone B');
        await b.sync();
        expect(b.status.value.phase, VaultPhase.idle, reason: '${b.status.value.error}');
        final contractB = libB.docs.values.firstWhere((d) => d.name == 'Contract.pdf');
        expect(await File(contractB.path).readAsBytes(), big, reason: 'decrypted on device B');
        expect(contractB.folder, 'Work');
        expect(libB.docs.length, 2);

        // B renames, A edits the content: both changes arrive, nothing duplicated.
        await libB.rename(contractB.id, 'Contract signed.pdf');
        await b.sync();
        final edited = _bytes(40000, 9);
        await File(docA.path).writeAsBytes(edited);
        await a.sync();
        expect(libA.docs[docA.id]!.name, 'Contract signed.pdf');
        await b.sync();
        expect(await File(libB.docs[contractB.id]!.path).readAsBytes(), edited);
        expect(libB.docs.length, 2);

        // Both edit the same document offline: both versions are kept.
        final noteA = libA.docs.values.firstWhere((d) => d.name == 'Note.pdf');
        final noteB = libB.docs.values.firstWhere((d) => d.name == 'Note.pdf');
        await File(noteA.path).writeAsBytes(_bytes(1200, 10));
        await File(noteB.path).writeAsBytes(_bytes(1300, 11));
        await a.sync();
        await b.sync();
        expect(b.status.value.conflicts, 1);
        await a.sync();
        expect(libA.docs.length, 3, reason: 'the conflict copy reached A too');
        expect(libB.docs.length, 3);

        // Deleted on A: deleted on B.
        await libA.delete(docA.id);
        await a.sync();
        await b.sync();
        expect(libB.docs.values.where((d) => d.name.startsWith('Contract')), isEmpty);

        // A removes B: B's next sync reports it.
        final devices = await a.devices();
        expect(devices.length, 2);
        await a.revoke(devices.firstWhere((d) => !d.current).id);
        await File(libB.docs.values.first.path).writeAsBytes(_bytes(10, 12));
        await b.sync();
        expect(b.status.value.phase, VaultPhase.removed);

        if (alice != null) {
          // Deleting the account erases its vault on the server; this device's documents stay.
          final before = {for (final d in libA.docs.values) d.name: await File(d.path).readAsBytes()};
          final del = await http.delete(Uri.parse('$base/v1/account/me'), headers: {'authorization': 'Bearer $alice'});
          expect(del.statusCode, 200);
          await File(libA.docs.values.first.path).writeAsBytes(_bytes(10, 13));
          await a.sync();
          expect(a.status.value.phase, VaultPhase.removed, reason: '${a.status.value.error}');
          expect(libA.docs.length, before.length, reason: 'no local document deleted');
          for (final d in libA.docs.values) {
            expect(await File(d.path).exists(), isTrue);
          }
          await a.turnOff(revoke: false); // nothing left on the server to destroy
        }
      } finally {
        if (a.configured && a.status.value.phase != VaultPhase.removed) await a.destroy();
        await tmp.delete(recursive: true);
      }
    },
    skip: base == null ? 'set PDFNOVA_VAULT_E2E to the API base URL (and PDFNOVA_AUTH_EMULATOR for the account)' : false,
    timeout: const Timeout(Duration(minutes: 5)),
  );
}

class _FakeItem {
  _FakeItem(this.id);
  final String id;
  int version = 0, seq = 0, size = 0;
  bool deleted = false;
  String? meta;
  Map<int, Uint8List> chunks = {};
}

/// In-memory Vault API (the subset VaultSync uses), for engine tests without the Worker.
class _FakeVaultServer {
  final items = <String, _FakeItem>{};
  final uploads = <String, Map<int, Uint8List>>{};
  final chunkGets = <String, int>{};
  var loseNextCommitAnswer = false;
  var maxChunk = 1 << 30; // a sealed chunk over this is refused with 413 ("vault full")
  var _seq = 0, _devices = 0;

  Future<http.Response> handle(http.Request req) async {
    final seg = req.url.pathSegments.skip(2).toList(); // after v1/vault
    Map body() => req.body.isEmpty ? const {} : jsonDecode(req.body) as Map;
    http.Response ok(Object j) => http.Response(jsonEncode(j), 200);
    if (seg.first == 'create' || seg.first == 'join') return ok({'device_id': 'dev${_devices++}', 'token': 't'});
    if (seg.first == 'changes') {
      final since = int.parse(req.url.queryParameters['since']!);
      final list = items.values.where((i) => i.seq > since).toList()..sort((x, y) => x.seq.compareTo(y.seq));
      return ok({
        'items': [for (final i in list) {'id': i.id, 'version': i.version, 'seq': i.seq, 'deleted': i.deleted ? 1 : 0, 'meta': i.meta, 'size': i.size, 'chunks': i.chunks.length}],
        'cursor': list.isEmpty ? since : list.last.seq,
        'more': false,
      });
    }
    final id = seg[1];
    if (req.method == 'PUT') {
      if (req.bodyBytes.length > maxChunk) return http.Response('{"error":"vault full"}', 413);
      (uploads[seg[3]] ??= {})[int.parse(seg[5])] = req.bodyBytes;
      return ok({});
    }
    if (req.method == 'GET') {
      chunkGets[id] = (chunkGets[id] ?? 0) + 1;
      return http.Response.bytes(items[id]!.chunks[int.parse(seg[3])]!, 200);
    }
    final item = items[id] ??= _FakeItem(id);
    if ((body()['base_version'] as num).toInt() != item.version) return http.Response('{"error":"conflict"}', 409);
    item
      ..version += 1
      ..seq = ++_seq;
    if (seg[2] == 'delete') {
      item.deleted = true;
    } else {
      item.meta = body()['meta'] as String;
      final up = body()['upload_id'] as String?;
      if (up != null) {
        item.chunks = uploads.remove(up)!;
        item.size = item.chunks.values.fold(0, (n, c) => n + c.length);
      }
    }
    if (loseNextCommitAnswer) {
      loseNextCommitAnswer = false;
      throw http.ClientException('connection reset'); // applied here, the answer lost on the way
    }
    return ok({'version': item.version});
  }
}

import 'dart:convert';
import 'dart:typed_data';

import 'package:http/http.dart' as http;

import '../auth/app_check.dart';

/// An answer of the Vault Sync server that isn't a success.
class VaultHttpError implements Exception {
  const VaultHttpError(this.status, [this.body = '']);
  final int status;
  final String body;
  bool get conflict => status == 409 && !body.contains('vault_limit');
  bool get unauthorized => status == 401;
  bool get wrongCode => status == 403 && !wrongAccount;
  bool get notFound => status == 404;
  bool get full => status == 413;

  /// This device was removed from the vault (on another device, or the vault / account was deleted).
  bool get deviceRevoked => status == 401 && body.contains('device_revoked');

  /// The PDF NOVA account is missing, expired or refused (sign in again), or accounts aren't set up on the server.
  bool get accountRequired => (status == 401 && !deviceRevoked) || (status == 503 && body.contains('account_not_configured'));

  /// The vault belongs to another PDF NOVA account than the signed-in one.
  bool get wrongAccount => status == 403 && body.contains('wrong_account');

  /// The account already owns the maximum number of vaults.
  bool get vaultLimit => status == 409 && body.contains('vault_limit');

  @override
  String toString() => 'VaultHttpError($status)'; // never the body: it may echo ids
}

/// One entry of the change feed (metadata still encrypted).
class RemoteItem {
  const RemoteItem({required this.id, required this.version, required this.seq, required this.deleted, this.meta, required this.size, required this.chunks, this.deviceId});
  final String id;
  final int version;
  final int seq;
  final bool deleted;
  final String? meta;
  final int size;
  final int chunks;
  final String? deviceId;

  factory RemoteItem.fromJson(Map<String, Object?> j) => RemoteItem(
    id: j['id'] as String,
    version: (j['version'] as num).toInt(),
    seq: (j['seq'] as num).toInt(),
    deleted: (j['deleted'] as num? ?? 0) != 0,
    meta: j['meta'] as String?,
    size: (j['size'] as num? ?? 0).toInt(),
    chunks: (j['chunks'] as num? ?? 0).toInt(),
    deviceId: j['device_id'] as String?,
  );
}

class VaultDevice {
  const VaultDevice({required this.id, required this.name, required this.created, required this.lastSeen, required this.current});
  final String id;
  final String name;
  final DateTime created;
  final DateTime lastSeen;
  final bool current;
}

/// The signed-in account's Firebase ID token (null when signed out); [force] asks for a fresh one.
typedef AccountTokenSource = Future<String?> Function({bool force});

/// HTTP client of the Vault Sync API (backend/worker/src/vault.ts). Every body it sends is ciphertext except
/// the vault id, the auth key and the device name.
///
/// Two credentials go with each request: the signed-in PDF NOVA account (`Authorization: Bearer <Firebase ID
/// token>`, from [accountToken]; refreshed once when the server refuses it) and this device's session token
/// (`X-Vault-Token`). Without [accountToken] (tests of the sync engine) only the device token is sent.
class VaultApi {
  VaultApi(this.baseUrl, {http.Client? client, this.token, this.accountToken}) : _http = client ?? WorkerClient();
  final String baseUrl;
  final http.Client _http;
  final AccountTokenSource? accountToken;
  String? token;

  static const jsonTimeout = Duration(seconds: 60);
  static const chunkTimeout = Duration(seconds: 120);

  Uri _u(String path, [Map<String, String>? q]) => Uri.parse('$baseUrl$path').replace(queryParameters: q);

  /// Sends a request (rebuilt for the retry), with both credentials; non-2xx → [VaultHttpError].
  Future<http.Response> _send(String method, String path, {Map<String, String>? query, Object? json, Uint8List? bytes, Duration timeout = jsonTimeout}) async {
    for (var attempt = 0; ; attempt++) {
      final req = http.Request(method, _u(path, query));
      if (token != null) req.headers['x-vault-token'] = token!;
      if (accountToken != null) {
        final t = await accountToken!(force: attempt > 0);
        if (t == null) throw const VaultHttpError(401, '{"error":"signed_out"}');
        req.headers['authorization'] = 'Bearer $t';
      }
      if (json != null) {
        req.headers['content-type'] = 'application/json';
        req.body = jsonEncode(json);
      } else if (bytes != null) {
        req.headers['content-type'] = 'application/octet-stream';
        req.bodyBytes = bytes;
      }
      final r = await http.Response.fromStream(await _http.send(req).timeout(timeout)).timeout(timeout);
      if (r.statusCode >= 200 && r.statusCode < 300) return r;
      final e = VaultHttpError(r.statusCode, r.body);
      if (e.accountRequired && e.status == 401 && accountToken != null && attempt == 0) continue; // the ID token expired meanwhile
      throw e;
    }
  }

  Future<Map<String, Object?>> _json(String method, String path, {Map<String, String>? query, Object? json}) async {
    final r = await _send(method, path, query: query, json: json);
    if (r.body.isEmpty) return const {};
    return (jsonDecode(r.body) as Map).cast<String, Object?>();
  }

  /// Creates the vault on the server; returns (device id, session token).
  Future<(String, String)> create(String vaultId, List<int> auth, String deviceName) async {
    final j = await _json('POST', '/v1/vault/create', json: {'vault_id': vaultId, 'auth': base64.encode(auth), 'device_name': deviceName});
    return (j['device_id'] as String, j['token'] as String);
  }

  /// Admits this device with the auth key derived from the vault code; 403 when the code is wrong.
  Future<(String, String)> join(String vaultId, List<int> auth, String deviceName) async {
    final j = await _json('POST', '/v1/vault/join', json: {'vault_id': vaultId, 'auth': base64.encode(auth), 'device_name': deviceName});
    return (j['device_id'] as String, j['token'] as String);
  }

  Future<({int bytes, int maxBytes, int items})> status() async {
    final j = await _json('GET', '/v1/vault/status');
    return (bytes: (j['bytes'] as num).toInt(), maxBytes: (j['max_bytes'] as num).toInt(), items: (j['items'] as num).toInt());
  }

  Future<List<VaultDevice>> devices() async {
    final j = await _json('GET', '/v1/vault/devices');
    return [
      for (final d in (j['devices'] as List).cast<Map>())
        VaultDevice(
          id: d['id'] as String,
          name: d['name'] as String,
          created: DateTime.fromMillisecondsSinceEpoch((d['created_at'] as num).toInt()),
          lastSeen: DateTime.fromMillisecondsSinceEpoch((d['last_seen'] as num).toInt()),
          current: d['current'] == true,
        ),
    ];
  }

  Future<void> revoke(String deviceId) => _json('DELETE', '/v1/vault/devices/$deviceId');

  Future<void> destroy() => _json('POST', '/v1/vault/destroy', json: const {});

  Future<({List<RemoteItem> items, int cursor, bool more})> changes(int since) async {
    final j = await _json('GET', '/v1/vault/changes', query: {'since': '$since', 'limit': '200'});
    return (items: [for (final i in (j['items'] as List).cast<Map>()) RemoteItem.fromJson(i.cast<String, Object?>())], cursor: (j['cursor'] as num).toInt(), more: j['more'] == true);
  }

  Future<void> putChunk(String itemId, String uploadId, int index, Uint8List bytes) => _send('PUT', '/v1/vault/items/$itemId/uploads/$uploadId/chunks/$index', bytes: bytes, timeout: chunkTimeout);

  /// New content ([uploadId] + [chunks]) or, without an upload, new metadata only. Returns the new version.
  Future<int> commit(String itemId, {required int baseVersion, required String meta, String? uploadId, int? chunks}) async {
    final j = await _json('POST', '/v1/vault/items/$itemId/commit', json: {'base_version': baseVersion, 'meta': meta, 'upload_id': ?uploadId, 'chunks': ?chunks});
    return (j['version'] as num).toInt();
  }

  Future<int> delete(String itemId, int baseVersion) async {
    final j = await _json('POST', '/v1/vault/items/$itemId/delete', json: {'base_version': baseVersion});
    return (j['version'] as num).toInt();
  }

  Future<Uint8List> getChunk(String itemId, int index) async => (await _send('GET', '/v1/vault/items/$itemId/chunks/$index', timeout: chunkTimeout)).bodyBytes;
}

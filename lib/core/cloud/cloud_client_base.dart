import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart' show PlatformException;
import 'package:flutter_appauth/flutter_appauth.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;
import 'package:path/path.dart' as p;

import '../config/app_config.dart';
import '../errors/pdf_nova_failure.dart';
import '../files/document_repository.dart';
import 'cloud_drives.dart';

/// Where refresh tokens live. Android: Keystore-backed [FlutterSecureStorage]. Never the settings table, never logs.
abstract interface class SecureStore {
  Future<String?> read(String key);
  Future<void> write(String key, String value);
  Future<void> delete(String key);
}

class KeystoreSecureStore implements SecureStore {
  final _s = const FlutterSecureStorage();
  @override
  Future<String?> read(String key) => _s.read(key: key);
  @override
  Future<void> write(String key, String value) => _s.write(key: key, value: value);
  @override
  Future<void> delete(String key) => _s.delete(key: key);
}

/// A drive grant: short-lived access token, the refresh token (PKCE providers) and the account label.
class OAuthTokens {
  OAuthTokens({required this.access, this.refresh, this.expiresAt, this.account});
  String access;
  String? refresh;
  DateTime? expiresAt;
  String? account;

  bool get expired => expiresAt != null && DateTime.now().isAfter(expiresAt!.subtract(const Duration(minutes: 1)));

  Map<String, Object?> toJson() => {'a': access, 'r': refresh, 'e': expiresAt?.millisecondsSinceEpoch, 'n': account};
  static OAuthTokens fromJson(Map<String, Object?> m) =>
      OAuthTokens(access: m['a']! as String, refresh: m['r'] as String?, expiresAt: m['e'] == null ? null : DateTime.fromMillisecondsSinceEpoch(m['e']! as int), account: m['n'] as String?);

  @override
  String toString() => 'OAuthTokens(account: $account)'; // never print tokens
}

typedef AppAuthAuthorize = Future<AuthorizationResponse> Function(AuthorizationRequest request);

/// Authorization Code + PKCE for public clients (Dropbox, Microsoft). The system browser (Custom Tab) shows the
/// provider's own login page; AppAuth creates the code verifier and sends `code_challenge_method=S256`. The code is
/// exchanged here, over HTTPS, with the verifier — there is no client secret.
class PkceOAuth {
  PkceOAuth({
    required this.clientId,
    required this.authorizationEndpoint,
    required this.tokenEndpoint,
    required this.scopes,
    this.extraParams = const {},
    this.prompt = const [],
    AppAuthAuthorize? authorize,
  }) : _authorize = authorize ?? const FlutterAppAuth().authorize;
  final String clientId;
  final String authorizationEndpoint;
  final String tokenEndpoint;
  final List<String> scopes;
  final Map<String, String> extraParams;
  final List<String> prompt;
  final AppAuthAuthorize _authorize;

  Future<OAuthTokens> signIn(http.Client client) async {
    final AuthorizationResponse res;
    try {
      res = await _authorize(
        AuthorizationRequest(
          clientId,
          CloudConfig.redirectUri,
          serviceConfiguration: AuthorizationServiceConfiguration(authorizationEndpoint: authorizationEndpoint, tokenEndpoint: tokenEndpoint),
          scopes: scopes,
          additionalParameters: extraParams,
          promptValues: prompt,
        ),
      );
    } on FlutterAppAuthUserCancelledException {
      throw const CloudException(CloudErrorKind.cancelled);
    } on PlatformException catch (e) {
      throw CloudException(CloudErrorKind.unknown, detail: 'authorize ${e.code}');
    }
    final code = res.authorizationCode;
    if (code == null || res.codeVerifier == null) throw const CloudException(CloudErrorKind.unknown, detail: 'no code');
    return _token(client, {'grant_type': 'authorization_code', 'code': code, 'redirect_uri': CloudConfig.redirectUri, 'client_id': clientId, 'code_verifier': res.codeVerifier!});
  }

  Future<OAuthTokens> refresh(http.Client client, OAuthTokens t) async {
    if (t.refresh == null) throw const CloudException(CloudErrorKind.authExpired, detail: 'no refresh token');
    final n = await _token(client, {'grant_type': 'refresh_token', 'refresh_token': t.refresh!, 'client_id': clientId});
    n.refresh ??= t.refresh; // Dropbox keeps the refresh token; Microsoft rotates it
    n.account = t.account;
    return n;
  }

  Future<OAuthTokens> _token(http.Client client, Map<String, String> form) async {
    final http.Response r;
    try {
      r = await client.post(Uri.parse(tokenEndpoint), body: form).timeout(CloudClientBase.responseTimeout);
    } catch (e) {
      throw cloudNetworkError(e);
    }
    if (r.statusCode == 400 || r.statusCode == 401) throw CloudException(CloudErrorKind.authExpired, detail: 'token ${r.statusCode}');
    if (r.statusCode != 200) throw CloudException(statusKind(r.statusCode), detail: 'token ${r.statusCode}');
    final j = jsonDecode(r.body) as Map<String, dynamic>;
    final expires = j['expires_in'];
    return OAuthTokens(
      access: j['access_token'] as String,
      refresh: j['refresh_token'] as String?,
      expiresAt: expires is int ? DateTime.now().add(Duration(seconds: expires)) : null,
    );
  }
}

CloudErrorKind statusKind(int status) => switch (status) {
  401 => CloudErrorKind.authExpired,
  403 => CloudErrorKind.insufficientScope,
  404 => CloudErrorKind.notFound,
  409 || 412 => CloudErrorKind.conflict,
  429 || 503 => CloudErrorKind.rateLimited,
  _ => CloudErrorKind.unknown,
};

CloudException cloudNetworkError(Object e) {
  if (e is CloudException) return e;
  if (e is TimeoutException) return const CloudException(CloudErrorKind.timeout, detail: 'TimeoutException');
  if (e is SocketException || e is http.ClientException || e is HandshakeException) return CloudException(CloudErrorKind.offline, detail: e.runtimeType.toString());
  return CloudException(CloudErrorKind.unknown, detail: e.runtimeType.toString());
}

/// Token lifecycle + authorised requests shared by the three drive clients.
///
/// Network rules (no silent failure, no eternal spinner): every request has a deadline ([responseTimeout] for API
/// calls, longer for uploads, [idleTimeout] between the bytes of a download) → [CloudErrorKind.timeout]; a 401
/// refreshes the token once and retries; 429 / 503 wait for `Retry-After` (at most [maxRetryWait], twice) and
/// retry, a longer wait is reported as [CloudErrorKind.rateLimited]; transfers can be cancelled ([CloudCancel]).
abstract class CloudClientBase implements CloudDriveClient {
  CloudClientBase({required this.store, http.Client? client}) : client = client ?? http.Client();
  final SecureStore store;
  final http.Client client;
  OAuthTokens? _tokens;

  static const responseTimeout = Duration(seconds: 30);
  static const idleTimeout = Duration(seconds: 60);
  static const maxRetryWait = Duration(seconds: 30);

  /// How a retry waits, the response deadline and the download idle limit (tests shorten them).
  Future<void> Function(Duration) wait = Future<void>.delayed;
  Duration Function(http.BaseRequest) deadline = deadlineFor;
  Duration idle = idleTimeout;

  /// Deadline for the response headers: API calls 30 s; an upload streams its body first, so it gets 2 minutes
  /// plus the time of a slow (32 KB/s) connection for its size.
  static Duration deadlineFor(http.BaseRequest r) {
    final size = r is http.StreamedRequest ? (r.contentLength ?? 0) : 0;
    return size == 0 ? responseTimeout : const Duration(minutes: 2) + Duration(seconds: size ~/ (32 * 1024));
  }

  /// `Retry-After` in seconds or as an HTTP date; null when absent / unreadable.
  static Duration? retryAfter(String? v) {
    if (v == null) return null;
    final s = int.tryParse(v.trim());
    if (s != null) return Duration(seconds: s);
    try {
      final d = HttpDate.parse(v).difference(DateTime.now());
      return d.isNegative ? Duration.zero : d;
    } catch (_) {
      return null;
    }
  }

  String get _key => 'cloud.${drive.name}';

  /// Interactive sign-in → fresh tokens.
  Future<OAuthTokens> obtainTokens();

  /// Silent renewal; throws [CloudErrorKind.authExpired] when the grant is gone.
  Future<OAuthTokens> refreshTokens(OAuthTokens t);

  /// E-mail / name of the signed-in account, with the new tokens.
  Future<String> fetchAccount();

  /// Revokes the grant at the provider when its API allows it.
  Future<void> revoke(OAuthTokens t) async {}

  /// Maps a failed response to a typed error (providers refine it).
  CloudException errorFor(int status, String body) => CloudException(statusKind(status), detail: 'HTTP $status');

  Future<OAuthTokens?> _load() async {
    if (_tokens != null) return _tokens;
    final raw = await store.read(_key);
    if (raw == null) return null;
    try {
      return _tokens = OAuthTokens.fromJson((jsonDecode(raw) as Map).cast<String, Object?>());
    } catch (_) {
      await store.delete(_key);
      return null;
    }
  }

  Future<void> _save(OAuthTokens t) async {
    _tokens = t;
    await store.write(_key, jsonEncode(t.toJson()));
  }

  @override
  Future<String?> account() async => configured ? (await _load())?.account : null;

  @override
  Future<String> connect() async {
    if (!configured) throw const CloudException(CloudErrorKind.configurationRequired);
    _tokens = await obtainTokens();
    final label = await fetchAccount();
    _tokens!.account = label;
    await _save(_tokens!);
    return label;
  }

  @override
  Future<void> disconnect() async {
    final t = await _load();
    try {
      if (t != null) await revoke(t);
    } catch (_) {
      // offline / already revoked: the local grant is deleted anyway
    } finally {
      _tokens = null;
      await store.delete(_key);
    }
  }

  Future<String> accessToken({bool force = false}) async {
    final t = await _load();
    if (t == null) throw const CloudException(CloudErrorKind.authExpired, detail: 'not connected');
    if (!force && !t.expired) return t.access;
    try {
      await _save(await refreshTokens(t));
    } on CloudException catch (e) {
      if (e.kind == CloudErrorKind.authExpired) {
        _tokens = null;
        await store.delete(_key);
      }
      rethrow;
    }
    return _tokens!.access;
  }

  /// Sends an authorised request built by [build] (called again for the retry), refreshing the token once on 401.
  /// Non-2xx responses become [CloudException]s.
  Future<http.StreamedResponse> send(http.BaseRequest Function() build, {bool auth = true}) async {
    var refreshed = false;
    var rateRetries = 0;
    while (true) {
      final req = build();
      if (auth) req.headers['Authorization'] = 'Bearer ${await accessToken(force: refreshed)}';
      final http.StreamedResponse res;
      try {
        res = await client.send(req).timeout(deadline(req));
      } catch (e) {
        throw cloudNetworkError(e);
      }
      if (res.statusCode < 300 || (res.statusCode < 400 && !req.followRedirects)) return res;
      final body = await res.stream.bytesToString().timeout(responseTimeout).catchError((_) => '');
      final err = errorFor(res.statusCode, body);
      if (auth && err.kind == CloudErrorKind.authExpired && !refreshed) {
        refreshed = true;
        continue;
      }
      if (err.kind == CloudErrorKind.rateLimited && rateRetries < 2) {
        final after = retryAfter(res.headers['retry-after']) ?? Duration(seconds: 2 << rateRetries);
        if (after > maxRetryWait) throw CloudException(CloudErrorKind.rateLimited, detail: 'retry after ${after.inSeconds}s');
        rateRetries++;
        await wait(after);
        continue;
      }
      throw err;
    }
  }

  Future<Map<String, dynamic>> sendJson(http.BaseRequest Function() build, {bool auth = true}) async {
    final res = await send(build, auth: auth);
    final body = await res.stream.bytesToString();
    return body.isEmpty ? const {} : jsonDecode(body) as Map<String, dynamic>;
  }

  static http.Request request(String method, Uri url, {Object? json, Map<String, String>? headers}) {
    final r = http.Request(method, url);
    if (headers != null) r.headers.addAll(headers);
    if (json != null) {
      r.headers['Content-Type'] = 'application/json';
      r.body = jsonEncode(json);
    }
    return r;
  }

  /// A streamed request whose body is [prefix] + the file + [suffix], reporting upload progress.
  static http.StreamedRequest fileRequest(
    String method,
    Uri url,
    File file, {
    Map<String, String>? headers,
    List<int> prefix = const [],
    List<int> suffix = const [],
    int start = 0,
    int? end,
    CloudProgress? onProgress,
    CloudCancel? cancel,
  }) {
    final total = (end ?? file.lengthSync()) - start;
    final r = http.StreamedRequest(method, url)..contentLength = prefix.length + total + suffix.length;
    if (headers != null) r.headers.addAll(headers);
    () async {
      try {
        r.sink.add(prefix);
        var sent = 0;
        await for (final chunk in file.openRead(start, end)) {
          cancel?.check();
          r.sink.add(chunk);
          sent += chunk.length;
          onProgress?.call(sent, total);
        }
        r.sink.add(suffix);
      } catch (e) {
        r.sink.addError(e);
      } finally {
        await r.sink.close();
      }
    }();
    return r;
  }

  /// Streams a download into `into/<name>` with progress; a cancel or error removes the partial file.
  Future<File> saveStream(http.StreamedResponse res, CloudEntry e, Directory into, {CloudProgress? onProgress, CloudCancel? cancel}) async {
    final total = res.contentLength ?? e.size;
    // Same cap as the import check, applied before/while streaming so an oversized file never fills storage.
    if ((total ?? 0) > AppConfig.maxImportBytes) throw const PdfNovaFailure(FailureKind.fileTooLarge);
    final out = File(p.join(into.path, DocumentRepository.sanitizeFileName(e.name)));
    final sink = out.openWrite();
    var got = 0;
    try {
      // A stalled connection (no byte for idleTimeout) ends the download instead of spinning forever.
      await for (final chunk in res.stream.timeout(idle)) {
        cancel?.check();
        got += chunk.length;
        if (got > AppConfig.maxImportBytes) throw const PdfNovaFailure(FailureKind.fileTooLarge);
        sink.add(chunk);
        onProgress?.call(got, total);
      }
      // A connection that drops can end the stream without an error: fewer bytes than announced is a failed
      // download, never a (truncated) document (round 23: offline during a Drive download).
      if (res.contentLength != null && got != res.contentLength) throw CloudException(CloudErrorKind.offline, detail: 'got $got of ${res.contentLength} bytes');
      await sink.close();
      return out;
    } catch (err) {
      await sink.close().catchError((_) {});
      if (await out.exists()) await out.delete();
      if (err is PdfNovaFailure) rethrow;
      throw cloudNetworkError(err);
    }
  }

  /// Runs a transfer; when the user cancelled, whatever error the aborted stream produced becomes "cancelled".
  static Future<T> cancellable<T>(CloudCancel? cancel, Future<T> Function() op) async {
    try {
      return await op();
    } catch (e) {
      if (cancel?.cancelled ?? false) throw const CloudException(CloudErrorKind.cancelled);
      rethrow;
    }
  }

  @override
  bool canUploadTo(String? folderId) => true;
}

import 'dart:convert';
import 'dart:io';

import 'package:google_sign_in/google_sign_in.dart' hide GoogleIdentity;
import 'package:path/path.dart' as p;

import '../auth/google_identity.dart';
import '../files/document_repository.dart' show mimeFor;
import 'cloud_client_base.dart';
import 'cloud_drives.dart';

/// Google access tokens come from Google Play services (google_sign_in 7 authorization client): it shows Google's own
/// account / consent sheet and renews tokens silently; the app never sees a refresh token or a password.
abstract interface class GoogleTokenSource {
  Future<String> authorize(); // interactive
  Future<String?> silent(); // null when the grant is gone
  Future<void> clear(String accessToken);
}

class PlayServicesGoogleTokens implements GoogleTokenSource {
  PlayServicesGoogleTokens({required this.scopes});
  final List<String> scopes;

  GoogleSignInAuthorizationClient get _client => GoogleIdentity.instance.signIn.authorizationClient;

  @override
  Future<String> authorize() async {
    try {
      await GoogleIdentity.instance.ensureInitialized();
      return (await _client.authorizeScopes(scopes)).accessToken;
    } on GoogleSignInException catch (e) {
      throw CloudException(switch (e.code) {
        GoogleSignInExceptionCode.canceled || GoogleSignInExceptionCode.interrupted => CloudErrorKind.cancelled,
        GoogleSignInExceptionCode.clientConfigurationError || GoogleSignInExceptionCode.providerConfigurationError => CloudErrorKind.configurationRequired,
        _ => CloudErrorKind.unknown,
      }, detail: 'google ${e.code.name}');
    }
  }

  @override
  Future<String?> silent() async {
    await GoogleIdentity.instance.ensureInitialized();
    return (await _client.authorizationForScopes(scopes))?.accessToken;
  }

  @override
  Future<void> clear(String accessToken) => _client.clearAuthorizationToken(accessToken: accessToken);
}

/// Google Drive REST v3 over package:http.
class GoogleDriveClient extends CloudClientBase {
  GoogleDriveClient({required super.store, required this.configured, required this.tokens, super.client});

  static const _api = 'https://www.googleapis.com/drive/v3';
  static const _upload = 'https://www.googleapis.com/upload/drive/v3/files';
  static const _folderMime = 'application/vnd.google-apps.folder';
  static const _fields = 'id,name,mimeType,size,modifiedTime';
  static const multipartLimit = 5 * 1024 * 1024; // Drive: multipart up to 5 MB, resumable above

  /// `readonly`: browse everything (restricted scope) and save with drive.file. `file`: drive.file only.
  static List<String> scopesFor(String mode) => [if (mode != 'file') 'https://www.googleapis.com/auth/drive.readonly', 'https://www.googleapis.com/auth/drive.file'];

  @override
  final bool configured;
  final GoogleTokenSource tokens;

  @override
  CloudDrive get drive => CloudDrive.googleDrive;

  // Play services tokens last an hour; asking again before that returns the cached one.
  OAuthTokens _wrap(String access) => OAuthTokens(access: access, expiresAt: DateTime.now().add(const Duration(minutes: 50)));

  @override
  Future<OAuthTokens> obtainTokens() async => _wrap(await tokens.authorize());

  @override
  Future<OAuthTokens> refreshTokens(OAuthTokens t) async {
    await tokens.clear(t.access).catchError((_) {});
    final fresh = await tokens.silent();
    if (fresh == null) throw const CloudException(CloudErrorKind.authExpired, detail: 'google grant gone');
    return _wrap(fresh)..account = t.account;
  }

  @override
  Future<String> fetchAccount() async {
    final j = await sendJson(() => CloudClientBase.request('GET', Uri.parse('$_api/about?fields=user(displayName,emailAddress)')));
    final u = (j['user'] as Map?) ?? const {};
    return (u['emailAddress'] ?? u['displayName'] ?? 'Google Drive') as String;
  }

  @override
  Future<void> revoke(OAuthTokens t) async {
    await client.post(Uri.parse('https://oauth2.googleapis.com/revoke'), body: {'token': t.access}).timeout(CloudClientBase.responseTimeout);
    await tokens.clear(t.access);
  }

  @override
  CloudException errorFor(int status, String body) {
    if (status == 403 && (body.contains('rateLimitExceeded') || body.contains('userRateLimitExceeded'))) return CloudException(CloudErrorKind.rateLimited, detail: 'HTTP $status');
    return super.errorFor(status, body);
  }

  CloudEntry _entry(Map<String, dynamic> f) => CloudEntry(
    id: f['id'] as String,
    name: f['name'] as String? ?? '',
    folder: f['mimeType'] == _folderMime,
    size: int.tryParse('${f['size']}'),
    modified: DateTime.tryParse('${f['modifiedTime']}'),
    mimeType: f['mimeType'] as String?,
  );

  static String _q(String s) => s.replaceAll(r'\', r'\\').replaceAll("'", r"\'");

  Future<CloudPage> _files(String q, {String? cursor, String orderBy = 'folder,name'}) async {
    final url = Uri.parse('$_api/files').replace(queryParameters: {'q': q, 'fields': 'nextPageToken,files($_fields)', 'pageSize': '200', 'orderBy': orderBy, 'spaces': 'drive', 'pageToken': ?cursor});
    final j = await sendJson(() => CloudClientBase.request('GET', url));
    return CloudPage([for (final f in (j['files'] as List? ?? const [])) _entry(f as Map<String, dynamic>)], cursor: j['nextPageToken'] as String?);
  }

  @override
  Future<CloudPage> list(String? folderId, {String? cursor}) => _files("'${_q(folderId ?? 'root')}' in parents and trashed = false", cursor: cursor);

  @override
  Future<CloudPage> search(String query, {String? folderId}) => _files("name contains '${_q(query)}' and trashed = false", orderBy: 'modifiedTime desc');

  @override
  Future<File> download(CloudEntry entry, Directory into, {CloudProgress? onProgress, CloudCancel? cancel}) async {
    if (entry.mimeType?.startsWith('application/vnd.google-apps.') ?? false) throw const CloudException(CloudErrorKind.unknown, detail: 'google native doc');
    final res = await send(() => CloudClientBase.request('GET', Uri.parse('$_api/files/${entry.id}?alt=media')));
    return saveStream(res, entry, into, onProgress: onProgress, cancel: cancel);
  }

  @override
  Future<CloudEntry> upload(File local, {String? folderId, required String name, CloudConflict conflict = CloudConflict.fail, CloudProgress? onProgress, CloudCancel? cancel}) async {
    final parent = folderId ?? 'root';
    // Drive allows duplicate names; PDF NOVA asks first, like the other drives.
    final ext = p.extension(name);
    final base = p.basenameWithoutExtension(name);
    final same = (await _files("name contains '${_q(base)}' and '${_q(parent)}' in parents and trashed = false")).entries.where((e) => !e.folder).toList();
    final existing = same.where((e) => e.name == name).firstOrNull;
    var target = name;
    if (existing != null) {
      switch (conflict) {
        case CloudConflict.fail:
          throw CloudException(CloudErrorKind.conflict, detail: existing.id);
        case CloudConflict.keepBoth:
          final names = {for (final e in same) e.name};
          for (var n = 2; names.contains(target); n++) {
            target = '$base ($n)$ext';
          }
        case CloudConflict.replace:
          break;
      }
    }
    final replaceId = existing != null && conflict == CloudConflict.replace ? existing.id : null;
    final meta = <String, Object>{
      'name': target,
      if (replaceId == null) 'parents': [parent],
    };
    final mime = mimeFor(name);
    final size = await local.length();
    final method = replaceId == null ? 'POST' : 'PATCH';
    final path = replaceId == null ? _upload : '$_upload/$replaceId';
    return CloudClientBase.cancellable(cancel, () async {
      if (size <= multipartLimit) {
        const b = 'pdf_nova_part_boundary';
        final prefix = utf8.encode('--$b\r\nContent-Type: application/json; charset=UTF-8\r\n\r\n${jsonEncode(meta)}\r\n--$b\r\nContent-Type: $mime\r\n\r\n');
        final suffix = utf8.encode('\r\n--$b--\r\n');
        final url = Uri.parse('$path?uploadType=multipart&fields=$_fields');
        final j = await sendJson(
          () => CloudClientBase.fileRequest(method, url, local, headers: {'Content-Type': 'multipart/related; boundary=$b'}, prefix: prefix, suffix: suffix, onProgress: onProgress, cancel: cancel),
        );
        return _entry(j);
      }
      final start = await send(
        () => CloudClientBase.request(method, Uri.parse('$path?uploadType=resumable&fields=$_fields'), json: meta, headers: {'X-Upload-Content-Type': mime, 'X-Upload-Content-Length': '$size'}),
      );
      await start.stream.drain<void>();
      final session = start.headers['location'];
      if (session == null) throw const CloudException(CloudErrorKind.unknown, detail: 'no upload session');
      final j = await sendJson(() => CloudClientBase.fileRequest('PUT', Uri.parse(session), local, headers: {'Content-Type': mime}, onProgress: onProgress, cancel: cancel));
      return _entry(j);
    });
  }
}

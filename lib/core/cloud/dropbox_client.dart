import 'dart:convert';
import 'dart:io';

import 'cloud_client_base.dart';
import 'cloud_drives.dart';

/// Dropbox API v2: PKCE sign-in (App key only, no app secret), offline refresh token.
class DropboxClient extends CloudClientBase {
  DropboxClient({required super.store, required this.appKey, super.client, AppAuthAuthorize? authorize})
    : oauth = PkceOAuth(
        clientId: appKey,
        authorizationEndpoint: 'https://www.dropbox.com/oauth2/authorize',
        tokenEndpoint: 'https://api.dropboxapi.com/oauth2/token',
        scopes: const ['account_info.read', 'files.metadata.read', 'files.content.read', 'files.content.write'],
        extraParams: const {'token_access_type': 'offline'},
        authorize: authorize,
      );

  static const _api = 'https://api.dropboxapi.com/2';
  static const _content = 'https://content.dropboxapi.com/2';
  static const uploadLimit = 150 * 1024 * 1024; // /files/upload; larger files need upload sessions

  final String appKey;
  final PkceOAuth oauth;

  @override
  CloudDrive get drive => CloudDrive.dropbox;
  @override
  bool get configured => appKey.isNotEmpty;

  @override
  Future<OAuthTokens> obtainTokens() => oauth.signIn(client);
  @override
  Future<OAuthTokens> refreshTokens(OAuthTokens t) => oauth.refresh(client, t);

  @override
  Future<String> fetchAccount() async {
    final j = await sendJson(() => CloudClientBase.request('POST', Uri.parse('$_api/users/get_current_account')));
    return (j['email'] ?? (j['name'] as Map?)?['display_name'] ?? 'Dropbox') as String;
  }

  @override
  Future<void> revoke(OAuthTokens t) async => (await send(() => CloudClientBase.request('POST', Uri.parse('$_api/auth/token/revoke')))).stream.drain<void>();

  /// Dropbox reports most API errors as 409 with an `error_summary` such as `path/not_found/..`.
  @override
  CloudException errorFor(int status, String body) {
    if (status == 401 && body.contains('missing_scope')) return const CloudException(CloudErrorKind.insufficientScope, detail: 'missing_scope');
    if (status == 409) {
      if (body.contains('not_found')) return const CloudException(CloudErrorKind.notFound, detail: 'HTTP 409');
      if (body.contains('conflict')) return const CloudException(CloudErrorKind.conflict, detail: 'HTTP 409');
      return const CloudException(CloudErrorKind.unknown, detail: 'HTTP 409');
    }
    return super.errorFor(status, body);
  }

  /// The Dropbox-API-Arg header must be ASCII: other characters are sent as \uXXXX escapes.
  static String apiArg(Map<String, Object?> m) => jsonEncode(m).replaceAllMapped(RegExp(r'[^\x20-\x7e]'), (c) => '\\u${c[0]!.codeUnitAt(0).toRadixString(16).padLeft(4, '0')}');

  CloudEntry _entry(Map<String, dynamic> m) => CloudEntry(
    id: (m['path_display'] ?? m['id']) as String,
    name: m['name'] as String? ?? '',
    folder: m['.tag'] == 'folder',
    size: m['size'] as int?,
    modified: DateTime.tryParse('${m['server_modified']}'),
  );

  CloudPage _page(Map<String, dynamic> j) => CloudPage([
    for (final e in (j['entries'] as List? ?? const []))
      if ((e as Map)['.tag'] != 'deleted') _entry(e.cast<String, dynamic>()),
  ], cursor: j['has_more'] == true ? j['cursor'] as String? : null);

  @override
  Future<CloudPage> list(String? folderId, {String? cursor}) async => _page(
    await sendJson(
      () => cursor == null
          ? CloudClientBase.request('POST', Uri.parse('$_api/files/list_folder'), json: {'path': folderId ?? '', 'limit': 200})
          : CloudClientBase.request('POST', Uri.parse('$_api/files/list_folder/continue'), json: {'cursor': cursor}),
    ),
  );

  @override
  Future<CloudPage> search(String query, {String? folderId}) async {
    final j = await sendJson(
      () => CloudClientBase.request(
        'POST',
        Uri.parse('$_api/files/search_v2'),
        json: {
          'query': query,
          'options': {'path': folderId ?? '', 'max_results': 100},
        },
      ),
    );
    return CloudPage([for (final m in (j['matches'] as List? ?? const [])) _entry((((m as Map)['metadata'] as Map)['metadata'] as Map).cast<String, dynamic>())]);
  }

  @override
  Future<File> download(CloudEntry entry, Directory into, {CloudProgress? onProgress, CloudCancel? cancel}) async {
    final res = await send(
      () => CloudClientBase.request(
        'POST',
        Uri.parse('$_content/files/download'),
        headers: {
          'Dropbox-API-Arg': apiArg({'path': entry.id}),
        },
      ),
    );
    return saveStream(res, entry, into, onProgress: onProgress, cancel: cancel);
  }

  @override
  Future<CloudEntry> upload(File local, {String? folderId, required String name, CloudConflict conflict = CloudConflict.fail, CloudProgress? onProgress, CloudCancel? cancel}) async {
    // ponytail: single-request upload (≤150 MB); add upload_session/start|append_v2|finish for bigger files.
    if (await local.length() > uploadLimit) throw const CloudException(CloudErrorKind.unknown, detail: 'file over 150 MB');
    final arg = apiArg({'path': '${folderId ?? ''}/$name', 'mode': conflict == CloudConflict.replace ? 'overwrite' : 'add', 'autorename': conflict == CloudConflict.keepBoth, 'mute': false});
    return CloudClientBase.cancellable(cancel, () async {
      final j = await sendJson(
        () => CloudClientBase.fileRequest(
          'POST',
          Uri.parse('$_content/files/upload'),
          local,
          headers: {'Dropbox-API-Arg': arg, 'Content-Type': 'application/octet-stream'},
          onProgress: onProgress,
          cancel: cancel,
        ),
      );
      return _entry({...j, '.tag': 'file'});
    });
  }
}

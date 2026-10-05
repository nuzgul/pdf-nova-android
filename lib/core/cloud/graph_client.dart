import 'dart:io';

import 'cloud_client_base.dart';
import 'cloud_drives.dart';

/// Microsoft Graph for OneDrive (personal + work) and SharePoint document libraries. One Entra app registration
/// (public client, PKCE); SharePoint asks for Sites.Read.All + Files.ReadWrite.All, which some work tenants only allow
/// after an admin consents.
///
/// SharePoint ids: `s|<siteId>` a site, `d|<driveId>|<itemId>` an item of a library (empty item = library root).
class GraphClient extends CloudClientBase {
  GraphClient(this.drive, {required super.store, required this.clientId, super.client, AppAuthAuthorize? authorize})
    : assert(drive == CloudDrive.oneDrive || drive == CloudDrive.sharePoint),
      oauth = PkceOAuth(
        clientId: clientId,
        authorizationEndpoint: 'https://login.microsoftonline.com/common/oauth2/v2.0/authorize',
        tokenEndpoint: 'https://login.microsoftonline.com/common/oauth2/v2.0/token',
        scopes: drive == CloudDrive.sharePoint ? const ['offline_access', 'User.Read', 'Files.ReadWrite.All', 'Sites.Read.All'] : const ['offline_access', 'User.Read', 'Files.ReadWrite'],
        prompt: const ['select_account'],
        authorize: authorize,
      );

  static const _api = 'https://graph.microsoft.com/v1.0';
  static const simpleUploadLimit = 4 * 1024 * 1024; // PUT …/content; bigger files use an upload session
  static const chunk = 10 * 320 * 1024; // upload session chunks must be multiples of 320 KiB

  @override
  final CloudDrive drive;
  final String clientId;
  final PkceOAuth oauth;

  bool get _sp => drive == CloudDrive.sharePoint;

  @override
  bool get configured => clientId.isNotEmpty;

  @override
  Future<OAuthTokens> obtainTokens() => oauth.signIn(client);
  @override
  Future<OAuthTokens> refreshTokens(OAuthTokens t) => oauth.refresh(client, t);

  // Microsoft has no per-app token revocation endpoint for public clients: disconnect deletes the tokens here, and the
  // user can remove the consent at https://myapps.microsoft.com or https://account.live.com/consent/Manage.

  @override
  Future<String> fetchAccount() async {
    final j = await sendJson(() => CloudClientBase.request('GET', Uri.parse('$_api/me?\$select=displayName,mail,userPrincipalName')));
    return (j['mail'] ?? j['userPrincipalName'] ?? j['displayName'] ?? drive.label) as String;
  }

  @override
  CloudException errorFor(int status, String body) {
    if (status == 409 && body.contains('nameAlreadyExists')) return const CloudException(CloudErrorKind.conflict, detail: 'nameAlreadyExists');
    if (status == 403 && body.contains('activityLimitReached')) return const CloudException(CloudErrorKind.rateLimited, detail: 'activityLimitReached');
    return super.errorFor(status, body);
  }

  /// Graph path of a folder / file id.
  String _item(String? id) {
    if (!_sp) return id == null ? '/me/drive/root' : '/me/drive/items/$id';
    final parts = (id ?? '').split('|');
    if (parts.length != 3 || parts[0] != 'd') throw const CloudException(CloudErrorKind.notFound, detail: 'not a library item');
    return parts[2].isEmpty ? '/drives/${parts[1]}/root' : '/drives/${parts[1]}/items/${parts[2]}';
  }

  String? _driveOf(String? id) => id != null && id.startsWith('d|') ? id.split('|')[1] : null;

  CloudEntry _entry(Map<String, dynamic> m, {String? driveId}) {
    final id = m['id'] as String;
    final dId = driveId ?? ((m['parentReference'] as Map?)?['driveId'] as String?);
    return CloudEntry(
      id: _sp ? 'd|$dId|$id' : id,
      name: m['name'] as String? ?? '',
      folder: m['folder'] != null,
      size: m['size'] as int?,
      modified: DateTime.tryParse('${m['lastModifiedDateTime']}'),
      mimeType: (m['file'] as Map?)?['mimeType'] as String?,
    );
  }

  Future<CloudPage> _items(Uri url, {String? driveId}) async {
    final j = await sendJson(() => CloudClientBase.request('GET', url));
    return CloudPage([for (final m in (j['value'] as List? ?? const [])) _entry((m as Map).cast<String, dynamic>(), driveId: driveId)], cursor: j['@odata.nextLink'] as String?);
  }

  static const _select = r'$select=id,name,size,lastModifiedDateTime,folder,file,parentReference&$top=200';

  @override
  Future<CloudPage> list(String? folderId, {String? cursor}) async {
    if (cursor != null) return _items(Uri.parse(cursor), driveId: _driveOf(folderId));
    if (_sp && folderId == null) return _sites(Uri.parse('$_api/sites?search=*'));
    if (_sp && folderId!.startsWith('s|')) {
      final j = await sendJson(() => CloudClientBase.request('GET', Uri.parse('$_api/sites/${folderId.substring(2)}/drives?\$select=id,name,lastModifiedDateTime')));
      return CloudPage([
        for (final m in (j['value'] as List? ?? const []))
          CloudEntry(id: 'd|${(m as Map)['id']}|', name: m['name'] as String? ?? '', folder: true, modified: DateTime.tryParse('${m['lastModifiedDateTime']}')),
      ]);
    }
    return _items(Uri.parse('$_api${_item(folderId)}/children?$_select'), driveId: _driveOf(folderId));
  }

  Future<CloudPage> _sites(Uri url) async {
    final j = await sendJson(() => CloudClientBase.request('GET', url));
    return CloudPage([
      for (final m in (j['value'] as List? ?? const [])) CloudEntry(id: 's|${(m as Map)['id']}', name: (m['displayName'] ?? m['name'] ?? '') as String, folder: true),
    ], cursor: j['@odata.nextLink'] as String?);
  }

  @override
  Future<CloudPage> search(String query, {String? folderId}) {
    final q = Uri.encodeComponent(query.replaceAll("'", "''"));
    if (_sp && _driveOf(folderId) == null) return _sites(Uri.parse('$_api/sites?search=${Uri.encodeQueryComponent(query)}'));
    final root = _sp ? '/drives/${_driveOf(folderId)}/root' : '/me/drive/root';
    return _items(Uri.parse("$_api$root/search(q='$q')?$_select"), driveId: _driveOf(folderId));
  }

  @override
  bool canUploadTo(String? folderId) => !_sp || _driveOf(folderId) != null;

  @override
  Future<File> download(CloudEntry entry, Directory into, {CloudProgress? onProgress, CloudCancel? cancel}) async {
    // …/content answers 302 with a pre-authenticated URL: fetched without our token.
    var res = await send(() => CloudClientBase.request('GET', Uri.parse('$_api${_item(entry.id)}/content'))..followRedirects = false);
    final location = res.headers['location'];
    if (res.statusCode >= 300 && location != null) {
      await res.stream.drain<void>();
      res = await send(() => CloudClientBase.request('GET', Uri.parse(location)), auth: false);
    }
    return saveStream(res, entry, into, onProgress: onProgress, cancel: cancel);
  }

  @override
  Future<CloudEntry> upload(File local, {String? folderId, required String name, CloudConflict conflict = CloudConflict.fail, CloudProgress? onProgress, CloudCancel? cancel}) async {
    if (!canUploadTo(folderId)) throw const CloudException(CloudErrorKind.notFound, detail: 'pick a library');
    final behavior = switch (conflict) {
      CloudConflict.fail => 'fail',
      CloudConflict.keepBoth => 'rename',
      CloudConflict.replace => 'replace',
    };
    final target = '$_api${_item(folderId)}:/${Uri.encodeComponent(name)}:';
    final size = await local.length();
    final driveId = _driveOf(folderId);
    return CloudClientBase.cancellable(cancel, () async {
      if (size <= simpleUploadLimit) {
        final j = await sendJson(
          () => CloudClientBase.fileRequest(
            'PUT',
            Uri.parse('$target/content?@microsoft.graph.conflictBehavior=$behavior'),
            local,
            headers: {'Content-Type': 'application/octet-stream'},
            onProgress: onProgress,
            cancel: cancel,
          ),
        );
        return _entry(j, driveId: driveId);
      }
      final s = await sendJson(
        () => CloudClientBase.request(
          'POST',
          Uri.parse('$target/createUploadSession'),
          json: {
            'item': {'@microsoft.graph.conflictBehavior': behavior},
          },
        ),
      );
      final uploadUrl = Uri.parse(s['uploadUrl'] as String);
      Map<String, dynamic> last = const {};
      try {
        for (var start = 0; start < size; start += chunk) {
          final end = start + chunk < size ? start + chunk : size;
          // A chunk that failed on the way (network drop, timeout, 5xx) is sent again: the session accepts the same
          // byte range until it is complete. Three tries per chunk, then the whole upload fails.
          for (var attempt = 1; ; attempt++) {
            try {
              // The session URL is pre-authenticated: Microsoft asks not to send the bearer token to it.
              last = await sendJson(
                () => CloudClientBase.fileRequest(
                  'PUT',
                  uploadUrl,
                  local,
                  start: start,
                  end: end,
                  headers: {'Content-Range': 'bytes $start-${end - 1}/$size'},
                  onProgress: onProgress == null ? null : (d, _) => onProgress(start + d, size),
                  cancel: cancel,
                ),
                auth: false,
              );
              break;
            } on CloudException catch (e) {
              cancel?.check();
              final transient = e.kind == CloudErrorKind.offline || e.kind == CloudErrorKind.timeout || (e.detail?.startsWith('HTTP 5') ?? false);
              if (!transient || attempt >= 3) rethrow;
              await wait(Duration(seconds: attempt));
            }
          }
        }
      } catch (_) {
        // Nothing half-uploaded stays behind: the unfinished session is cancelled (no file appears on the drive).
        await client.delete(uploadUrl).timeout(CloudClientBase.responseTimeout).then((_) {}, onError: (_) {});
        rethrow;
      }
      return _entry(last, driveId: driveId);
    });
  }
}

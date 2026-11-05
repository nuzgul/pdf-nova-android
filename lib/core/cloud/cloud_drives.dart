import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show appFlavor;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;

import '../auth/google_identity.dart';
import '../providers.dart';
import 'cloud_client_base.dart';
import 'dropbox_client.dart';
import 'google_drive_client.dart';
import 'graph_client.dart';

/// Pro cloud drives. Local files stay primary: a drive only lists, imports and saves back what the user picks.
enum CloudDrive {
  googleDrive('Google Drive', Icons.add_to_drive_rounded, Color(0xFF1E8E3E)),
  dropbox('Dropbox', Icons.inventory_2_outlined, Color(0xFF0061FE)),
  oneDrive('OneDrive', Icons.cloud_outlined, Color(0xFF0078D4)),
  sharePoint('SharePoint', Icons.groups_outlined, Color(0xFF03787C));

  const CloudDrive(this.label, this.icon, this.color);

  /// The drives offered in the app: SharePoint stays in the engine (work accounts) but is not offered on mobile.
  static const mobile = [googleDrive, dropbox, oneDrive];
  final String label; // product names, not translated
  final IconData icon;
  final Color color;
}

/// Public app registrations, passed at build time (docs/CLOUD_STORAGE.md). None is a secret: these are public OAuth
/// clients (PKCE), there is no client secret anywhere in the app.
abstract final class CloudConfig {
  static const dropboxAppKey = String.fromEnvironment('PDFNOVA_DROPBOX_APP_KEY');
  static const microsoftClientId = String.fromEnvironment('PDFNOVA_MS_CLIENT_ID');

  /// `file` (default since 2026-11-05, owner's OK): `drive.file` only — no Google verification / CASA, but the
  /// in-app browser only sees files PDF NOVA saved; any other Drive file opens through the phone's file picker, where
  /// Google Drive is listed. `readonly`: browse the whole Drive (restricted scope `drive.readonly`, needs Google's
  /// verification before public users) + `drive.file` to save.
  static const googleDriveScope = String.fromEnvironment('PDFNOVA_GOOGLE_DRIVE_SCOPE', defaultValue: 'file');

  /// Registered in android/app/build.gradle.kts (appAuthRedirectScheme, one per flavor, so a QA login never lands in
  /// the store app) and with Dropbox + Microsoft: prod `com.pdfnova.app.oauth://callback`, QA
  /// `com.pdfnova.app.qa.oauth://callback` (scheme://host: the form both consoles accept for native apps).
  static String redirectUriFor(String? flavor) => 'com.pdfnova.app${flavor == 'qa' ? '.qa' : ''}.oauth://callback';
  static final redirectUri = redirectUriFor(appFlavor);
}

class CloudEntry {
  const CloudEntry({required this.id, required this.name, this.folder = false, this.size, this.modified, this.mimeType});
  final String id;
  final String name;
  final bool folder;
  final int? size;
  final DateTime? modified;
  final String? mimeType;

  /// PDFs, Office documents and images: what the library can import.
  bool get supported => folder || supportedCloudExtensions.contains(p.extension(name).toLowerCase());
}

const supportedCloudExtensions = {'.pdf', '.doc', '.docx', '.xls', '.xlsx', '.ppt', '.pptx', '.odt', '.ods', '.odp', '.txt', '.csv', '.jpg', '.jpeg', '.png', '.webp'};

class CloudPage {
  const CloudPage(this.entries, {this.cursor});
  final List<CloudEntry> entries;
  final String? cursor; // null: no more
}

enum CloudConflict { fail, keepBoth, replace }

/// [timeout]: the drive did not answer in time (no eternal spinner: every request has a deadline).
enum CloudErrorKind { authExpired, offline, rateLimited, notFound, insufficientScope, configurationRequired, conflict, cancelled, timeout, unknown }

class CloudException implements Exception {
  const CloudException(this.kind, {this.detail});
  final CloudErrorKind kind;

  /// Developer detail (status code, API error tag). Never tokens or file contents.
  final String? detail;

  @override
  String toString() => 'CloudException(${kind.name}${detail == null ? '' : ': $detail'})';
}

typedef CloudProgress = void Function(int done, int? total);

class CloudCancel {
  bool _cancelled = false;
  bool get cancelled => _cancelled;
  void cancel() => _cancelled = true;
  void check() {
    if (_cancelled) throw const CloudException(CloudErrorKind.cancelled);
  }
}

/// One drive: official OAuth sign-in, then its REST API. See docs/CLOUD_STORAGE.md.
abstract interface class CloudDriveClient {
  CloudDrive get drive;

  /// False when this build has no client ID for the drive → "Configuration required".
  bool get configured;

  /// The signed-in account (e-mail or name) kept from the last connect; null when not connected.
  Future<String?> account();

  /// Interactive sign-in (browser / Google account sheet). Returns the account label.
  Future<String> connect();

  /// Revokes the grant where the API allows it and deletes the stored tokens.
  Future<void> disconnect();

  Future<CloudPage> list(String? folderId, {String? cursor});
  Future<CloudPage> search(String query, {String? folderId});

  /// Whether files can be saved into [folderId] (SharePoint: not into the site list itself).
  bool canUploadTo(String? folderId);

  Future<File> download(CloudEntry entry, Directory into, {CloudProgress? onProgress, CloudCancel? cancel});
  Future<CloudEntry> upload(File local, {String? folderId, required String name, CloudConflict conflict = CloudConflict.fail, CloudProgress? onProgress, CloudCancel? cancel});
}

/// The states shown for a drive (SPEC 21). Never "connected" without a real stored grant.
enum CloudPhase { configurationRequired, disconnected, connecting, connected, syncing, authExpired, failed, offline }

class CloudLink {
  const CloudLink(this.phase, {this.account});
  final CloudPhase phase;
  final String? account;
  bool get isConnected => phase == CloudPhase.connected || phase == CloudPhase.syncing;
}

final cloudSecureStoreProvider = Provider<SecureStore>((_) => KeystoreSecureStore());

/// Every drive client of this build (configured or not). Tests override it with fakes. No SharePoint client on mobile
/// (round 8): its Sites.Read.All / Files.ReadWrite.All scopes are never requested by the app.
final cloudClientsProvider = Provider<Map<CloudDrive, CloudDriveClient>>((ref) {
  final store = ref.watch(cloudSecureStoreProvider);
  return {
    CloudDrive.googleDrive: GoogleDriveClient(
      store: store,
      configured: GoogleIdentity.configured,
      tokens: PlayServicesGoogleTokens(scopes: GoogleDriveClient.scopesFor(CloudConfig.googleDriveScope)),
    ),
    CloudDrive.dropbox: DropboxClient(store: store, appKey: CloudConfig.dropboxAppKey),
    CloudDrive.oneDrive: GraphClient(CloudDrive.oneDrive, store: store, clientId: CloudConfig.microsoftClientId),
  };
});

final cloudLinksProvider = NotifierProvider<CloudLinks, Map<CloudDrive, CloudLink>>(CloudLinks.new);

/// The drives that are really connected (Settings counts and chips).
final cloudDriveProvidersProvider = Provider<Map<CloudDrive, CloudDriveClient>>((ref) {
  final links = ref.watch(cloudLinksProvider);
  final clients = ref.watch(cloudClientsProvider);
  return {
    for (final e in links.entries)
      if (e.value.isConnected && clients[e.key] != null) e.key: clients[e.key]!,
  };
});

class CloudLinks extends Notifier<Map<CloudDrive, CloudLink>> {
  Map<CloudDrive, CloudDriveClient> get _clients => ref.read(cloudClientsProvider);

  @override
  Map<CloudDrive, CloudLink> build() {
    final clients = ref.watch(cloudClientsProvider);
    unawaited(_restore(clients));
    return {for (final d in CloudDrive.values) d: CloudLink((clients[d]?.configured ?? false) ? CloudPhase.disconnected : CloudPhase.configurationRequired)};
  }

  Future<void> _restore(Map<CloudDrive, CloudDriveClient> clients) async {
    for (final d in CloudDrive.values) {
      final c = clients[d];
      if (c == null || !c.configured) continue;
      try {
        final account = await c.account();
        if (account != null && state[d]?.phase == CloudPhase.disconnected) _set(d, CloudLink(CloudPhase.connected, account: account));
      } catch (_) {
        // unreadable store: stays "Connect"
      }
    }
  }

  void _set(CloudDrive d, CloudLink l) => state = {...state, d: l};

  CloudPhase _phaseFor(CloudErrorKind k) => switch (k) {
    CloudErrorKind.authExpired => CloudPhase.authExpired,
    CloudErrorKind.offline => CloudPhase.offline,
    CloudErrorKind.configurationRequired => CloudPhase.configurationRequired,
    _ => CloudPhase.failed,
  };

  bool get _offlineMode => ref.read(settingsProvider).offlineMode;

  /// Interactive connect. Throws the [CloudException] after recording the state (cancel → back to "Connect").
  Future<String> connect(CloudDrive d) async {
    final c = _clients[d];
    if (c == null || !c.configured) {
      _set(d, const CloudLink(CloudPhase.configurationRequired));
      throw const CloudException(CloudErrorKind.configurationRequired);
    }
    if (_offlineMode) {
      _set(d, const CloudLink(CloudPhase.offline));
      throw const CloudException(CloudErrorKind.offline, detail: 'offline mode');
    }
    _set(d, const CloudLink(CloudPhase.connecting));
    try {
      final account = await c.connect();
      _set(d, CloudLink(CloudPhase.connected, account: account));
      return account;
    } on CloudException catch (e) {
      _set(d, CloudLink(e.kind == CloudErrorKind.cancelled ? CloudPhase.disconnected : _phaseFor(e.kind)));
      rethrow;
    } catch (e) {
      _set(d, const CloudLink(CloudPhase.failed));
      throw CloudException(CloudErrorKind.unknown, detail: e.runtimeType.toString());
    }
  }

  Future<void> disconnect(CloudDrive d) async {
    try {
      await _clients[d]?.disconnect();
    } finally {
      _set(d, CloudLink((_clients[d]?.configured ?? false) ? CloudPhase.disconnected : CloudPhase.configurationRequired));
    }
  }

  /// Runs a drive operation; [syncing] shows "Syncing…" while it transfers. Auth / network failures update the state.
  Future<T> run<T>(CloudDrive d, Future<T> Function(CloudDriveClient c) op, {bool syncing = false}) async {
    final c = _clients[d]!;
    final before = state[d]!;
    if (_offlineMode) {
      _set(d, CloudLink(CloudPhase.offline, account: before.account));
      throw const CloudException(CloudErrorKind.offline, detail: 'offline mode');
    }
    if (syncing) _set(d, CloudLink(CloudPhase.syncing, account: before.account));
    try {
      final r = await op(c);
      _set(d, CloudLink(CloudPhase.connected, account: before.account));
      return r;
    } on CloudException catch (e) {
      final phase = switch (e.kind) {
        CloudErrorKind.authExpired || CloudErrorKind.offline => _phaseFor(e.kind),
        _ => CloudPhase.connected, // a missing file or a cancel doesn't change the link
      };
      _set(d, CloudLink(phase, account: before.account));
      rethrow;
    }
  }
}

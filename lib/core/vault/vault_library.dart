import 'dart:async';
import 'dart:io';

import 'package:drift/drift.dart' show Value;
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../auth/auth_service.dart';
import '../config/app_config.dart';
import '../database/database.dart';
import '../files/document_repository.dart';
import '../providers.dart';
import 'vault_api.dart';
import 'vault_sync.dart';

/// The app's library (DocumentRepository) as Vault Sync sees it. Folders are matched by name across devices.
class RepositoryVaultLibrary implements VaultLibrary {
  RepositoryVaultLibrary(this.repo, this.db);
  final DocumentRepository repo;
  final PdfNovaDatabase db;

  Future<Map<String, String>> _folderNames() async => {for (final f in await repo.watchFolders().first) f.id: f.name};

  Future<String?> _folderId(String? name) async {
    if (name == null || name.trim().isEmpty) return null;
    for (final f in await repo.watchFolders().first) {
      if (f.name == name) return f.id;
    }
    return (await repo.createFolder(name)).id;
  }

  LocalDoc _local(Document d, Map<String, String> folders) => LocalDoc(
    id: d.id,
    path: d.path,
    name: d.displayName,
    folder: d.folderId == null ? null : folders[d.folderId],
    category: d.category,
    tags: d.tags,
    favorite: d.favorite,
    sourceType: d.sourceType,
    created: d.createdAt,
  );

  @override
  Future<List<LocalDoc>> all() async {
    final folders = await _folderNames();
    return [for (final d in await repo.watch().first) _local(d, folders)];
  }

  @override
  Future<LocalDoc?> byId(String id) async {
    final d = await repo.byId(id);
    return d == null ? null : _local(d, await _folderNames());
  }

  @override
  Future<LocalDoc> add(File content, Map<String, Object?> meta) async {
    final source = SourceType.values.where((s) => s.name == meta['src']).firstOrNull ?? SourceType.imported;
    final d = await repo.importFile(content, displayName: meta['n'] as String? ?? 'Document.pdf', sourceType: source, category: meta['c'] as String?, dedupe: false);
    try {
      await content.delete();
    } on FileSystemException {
      // temp file, purged later
    }
    await _meta(d.id, meta, rename: false);
    return (await byId(d.id))!;
  }

  @override
  Future<void> replaceContent(String id, File content) async {
    final d = await repo.byId(id);
    if (d == null) return;
    final part = File('${d.path}.vault');
    await content.copy(part.path);
    // Renamed or deleted during the copy (a big file): the content goes to the document's current path, or nowhere
    // (audit 2026-11-21: a file with no row, and later the old content pushed over the other device's edit).
    final now = await repo.byId(id);
    if (now == null) {
      await part.delete();
      return;
    }
    await part.rename(now.path); // atomic replace
    try {
      await content.delete();
    } on FileSystemException {
      // temp
    }
    await repo.refreshFileInfo(id);
  }

  Future<void> _meta(String id, Map<String, Object?> meta, {required bool rename}) async {
    var d = await repo.byId(id);
    if (d == null) return;
    final name = meta['n'] as String?;
    if (rename && name != null && name != d.displayName) d = await repo.rename(d, name);
    final tags = (meta['t'] as String? ?? '').split(',').map((t) => t.trim().replaceAll(',', ' ')).where((t) => t.isNotEmpty).toSet().join(',');
    final folder = await _folderId(meta['f'] as String?);
    final fav = meta['fav'] == true;
    final cat = meta['c'] as String?;
    // One write per document (not one per field) so library watchers reload once per pulled item.
    final changed = DocumentsCompanion(
      category: cat != d.category ? Value(cat) : const Value.absent(),
      tags: tags != d.tags ? Value(tags) : const Value.absent(),
      favorite: fav != d.favorite ? Value(fav) : const Value.absent(),
      folderId: folder != d.folderId ? Value(folder) : const Value.absent(),
    );
    if (changed.category.present || changed.tags.present || changed.favorite.present || changed.folderId.present) {
      await db.transaction(() => (db.update(db.documents)..where((t) => t.id.equals(id))).write(changed));
    }
  }

  @override
  Future<LocalDoc> applyMeta(String id, Map<String, Object?> meta) async {
    await _meta(id, meta, rename: true);
    return (await byId(id))!;
  }

  @override
  Future<void> rename(String id, String name) async {
    final d = await repo.byId(id);
    if (d != null) await repo.rename(d, name);
  }

  @override
  Future<void> delete(String id) async {
    final d = await repo.byId(id);
    if (d != null) await repo.delete(d);
  }

  @override
  Future<Directory> tempDir() => repo.workDir();
}

/// The app's Vault Sync. Loads this device's vault (if any) and, once set up, syncs after library changes,
/// when the app comes back to the foreground (PdfNovaApp) and every 10 minutes while it is open.
///
/// It runs on the signed-in PDF NOVA account (the server checks its Firebase ID token): signing out pauses it
/// ("Sign in required"), signing in resumes it. Offline mode pauses it too ("Offline"). It never changes Offline
/// mode / Cloud processing itself.
final vaultSyncProvider = Provider<VaultSync>((ref) {
  final repo = ref.watch(documentRepositoryProvider);
  final auth = ref.read(authServiceProvider.notifier);
  final v = VaultSync(
    library: RepositoryVaultLibrary(repo, ref.watch(databaseProvider)),
    wrapper: AndroidKeystoreWrapper(),
    baseUrl: AppConfig.aiBaseUrl,
    accountToken: ({bool force = false}) async {
      try {
        return await auth.idToken(forceRefresh: force);
      } on FirebaseAuthException catch (e) {
        // No network → "Offline" (retried); a session Firebase refused (disabled, revoked…) → "Sign in required".
        if (e.code == 'network-request-failed') throw const SocketException('account token');
        throw const VaultHttpError(401, '{"error":"signed_out"}');
      }
    },
    blocked: () => ref.read(settingsProvider).offlineMode,
  );
  // Sign-in / sign-out and Offline mode on / off: run now so the state is current (a run that is not allowed only
  // updates the state, nothing is sent).
  ref.listen(authServiceProvider.select((s) => s is AuthSignedIn ? s.user.uid : null), (_, _) => v.schedule(const Duration(milliseconds: 300)));
  ref.listen(settingsProvider.select((s) => s.offlineMode), (_, _) => v.schedule(const Duration(milliseconds: 300)));
  StreamSubscription<Object?>? changes;
  void listen() {
    changes?.cancel();
    if (!v.configured) return;
    // The first event is the current library: only later ones are changes.
    // Only what Vault Sync carries (content, name, folder, category, tags, favourite): opening a document doesn't sync.
    changes = repo
        .watch()
        .map(
          (docs) => [
            for (final d in docs) [d.id, d.path, d.sizeBytes, d.modifiedAt.millisecondsSinceEpoch, d.displayName, d.folderId, d.category, d.tags, d.favorite].join('|'),
          ].join('\n'),
        )
        .distinct()
        .skip(1)
        .listen((_) => v.schedule());
  }

  v.status.addListener(() {
    if (v.configured && changes == null) listen();
    if (!v.configured) {
      changes?.cancel();
      changes = null;
    }
  });
  v.init().then((_) {
    if (v.configured) {
      listen();
      v.schedule(const Duration(seconds: 2));
    }
  });
  ref.onDispose(() {
    changes?.cancel();
    v.dispose();
  });
  return v;
});

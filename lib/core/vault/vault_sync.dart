import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart' as hash;
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import 'vault_api.dart';
import 'vault_crypto.dart';

/// A document of the local library, as Vault Sync sees it.
class LocalDoc {
  const LocalDoc({required this.id, required this.path, required this.name, this.folder, this.category, this.tags = '', this.favorite = false, this.sourceType = 'imported', this.created});
  final String id;
  final String path;
  final String name;
  final String? folder; // folder name (folders are matched by name across devices)
  final String? category;
  final String tags;
  final bool favorite;
  final String sourceType;
  final DateTime? created;

  /// Everything synced besides the content.
  String get metaSignature => jsonEncode([name, folder, category, tags, favorite]);
}

/// What Vault Sync needs from the library (implemented over DocumentRepository by the app, in memory by tests).
abstract class VaultLibrary {
  Future<List<LocalDoc>> all();
  Future<LocalDoc?> byId(String id);

  /// A new document with [content] (a finished temp file, moved into the library) and [meta].
  Future<LocalDoc> add(File content, Map<String, Object?> meta);

  /// The document's content replaced by [content] (atomically).
  Future<void> replaceContent(String id, File content);

  /// Name, folder, category, tags and favourite set from [meta].
  Future<LocalDoc> applyMeta(String id, Map<String, Object?> meta);

  Future<void> rename(String id, String name);
  Future<void> delete(String id);
  Future<Directory> tempDir();
}

/// Keeps the vault key and the session token wrapped by a key that never leaves the device (Android Keystore).
abstract class KeyWrapper {
  Future<Uint8List> wrap(Uint8List secret);
  Future<Uint8List> unwrap(Uint8List wrapped);
  Future<void> forget();
}

class AndroidKeystoreWrapper implements KeyWrapper {
  static const _ch = MethodChannel('pdfnova/keystore');
  @override
  Future<Uint8List> wrap(Uint8List secret) async => (await _ch.invokeMethod<Uint8List>('wrap', {'data': secret}))!;
  @override
  Future<Uint8List> unwrap(Uint8List wrapped) async => (await _ch.invokeMethod<Uint8List>('unwrap', {'data': wrapped}))!;
  @override
  Future<void> forget() => _ch.invokeMethod<void>('delete');
}

/// [signedOut]: set up on this device, but the PDF NOVA account it needs is signed out / expired (nothing is sent
/// until the user signs in again; the keys and the offline queue stay).
enum VaultPhase { off, idle, syncing, offline, error, removed, signedOut }

@immutable
class VaultStatus {
  const VaultStatus(this.phase, {this.doneBytes = 0, this.totalBytes = 0, this.current, this.pending = 0, this.lastSync, this.error, this.conflicts = 0, this.synced = 0, this.skipped = 0});
  final VaultPhase phase;
  final int doneBytes, totalBytes; // transfer progress of the running sync
  final String? current; // document being transferred
  final int pending; // local changes not uploaded yet (offline queue)
  final DateTime? lastSync;
  final Object? error;
  final int conflicts; // kept-both copies made by the last sync
  final int synced; // documents in the vault after the last sync
  final int skipped; // vault items this device can't apply (corrupt / unreadable), skipped until they change

  bool get enabled => phase != VaultPhase.off;
}

/// What this device remembers about one synced document.
class _Synced {
  _Synced({
    required this.item,
    required this.version,
    required this.hash,
    required this.size,
    required this.mtime,
    required this.meta,
    required this.upload,
    required this.chunks,
    required this.remoteMeta,
  });
  String item;
  int version;
  String hash; // SHA-256 of the content (hex)
  int size;
  int mtime; // file modification time (ms) when last synced
  String meta; // LocalDoc.metaSignature when last synced
  String upload;
  int chunks;
  String remoteMeta; // the metadata signature in the vault when last synced

  Map<String, Object?> toJson() => {'item': item, 'v': version, 'h': hash, 's': size, 'm': mtime, 'meta': meta, 'u': upload, 'k': chunks, 'rs': remoteMeta};
  static _Synced fromJson(Map j) => _Synced(
    item: j['item'] as String,
    version: (j['v'] as num).toInt(),
    hash: j['h'] as String,
    size: (j['s'] as num).toInt(),
    mtime: (j['m'] as num).toInt(),
    meta: j['meta'] as String,
    upload: j['u'] as String,
    chunks: (j['k'] as num).toInt(),
    remoteMeta: j['rs'] as String? ?? '',
  );
}

/// PDF NOVA Vault Sync engine: end-to-end encrypted sync of the library between the user's devices.
///
/// Each run pulls the server's change feed (new / changed / deleted documents of other devices: downloaded,
/// decrypted, checked against their SHA-256, then added or applied) and pushes this device's changes (new or
/// changed documents are encrypted in 1 MiB chunks and committed; renames, folders and tags as encrypted
/// metadata; deletions as tombstones). A document changed on two devices is kept twice ("conflict" copy), never
/// overwritten. Changes made offline are found again by comparing the library with what was last synced, so
/// nothing is lost when a run fails; it retries with back-off.
///
/// [accountToken]: the signed-in PDF NOVA account (the server only serves a vault to the account that owns it);
/// signed out → [VaultPhase.signedOut], nothing is sent. [blocked]: true while the app's Offline mode is on →
/// [VaultPhase.offline], nothing is sent (changes wait in the offline queue).
class VaultSync {
  VaultSync({Directory? dir, required this.library, required this.wrapper, required String baseUrl, http.Client? client, AccountTokenSource? accountToken, bool Function()? blocked})
    : _dir = dir,
      _blocked = blocked,
      _api = VaultApi(baseUrl, client: client, accountToken: accountToken);

  Directory? _dir; // private state (state.json); default: <app support>/vault
  final VaultLibrary library;
  final KeyWrapper wrapper;
  final VaultApi _api;
  final bool Function()? _blocked;

  /// True when the vault needs a signed-in PDF NOVA account (the app); false in engine tests.
  bool get needsAccount => _api.accountToken != null;

  /// True while the app's Offline mode keeps Vault Sync paused.
  bool get paused => _blocked?.call() ?? false;

  static const chunkSize = 1024 * 1024;

  final status = ValueNotifier(const VaultStatus(VaultPhase.off));
  VaultKeys? _keys;
  Map<String, Object?>? _state;
  Map<String, _Synced> _docs = {};
  Future<void>? _running;
  bool _again = false;
  Timer? _timer;
  int _failures = 0;

  bool get configured => _keys != null;
  String? get vaultCode => _keys?.code;
  String? get deviceName => _state?['deviceName'] as String?;
  String? get deviceId => _state?['deviceId'] as String?;

  File get _file => File(p.join(_dir!.path, 'state.json'));
  bool get available => _api.baseUrl.isNotEmpty;

  Future<void> _save() async {
    final s = _state;
    if (s == null) return;
    s['docs'] = {for (final e in _docs.entries) e.key: e.value.toJson()};
    final tmp = File('${_file.path}.part');
    await _dir!.create(recursive: true);
    await tmp.writeAsString(jsonEncode(s), flush: true);
    await tmp.rename(_file.path);
  }

  /// Loads the vault this device belongs to, if any.
  Future<void> init() async {
    try {
      _dir ??= Directory(p.join((await getApplicationSupportDirectory()).path, 'vault'));
      if (!await _file.exists()) return;
      final s = (jsonDecode(await _file.readAsString()) as Map).cast<String, Object?>();
      final key = await wrapper.unwrap(base64.decode(s['key'] as String));
      final token = await wrapper.unwrap(base64.decode(s['token'] as String));
      _keys = await VaultKeys.derive(s['vaultId'] as String, key);
      _api.token = utf8.decode(token);
      _state = s;
      _docs = {for (final e in ((s['docs'] as Map?) ?? const {}).entries) e.key as String: _Synced.fromJson(e.value as Map)};
      status.value = VaultStatus(s['removed'] == true ? VaultPhase.removed : VaultPhase.idle, lastSync: _lastSync, synced: _docs.length, skipped: _skipped.length);
    } catch (e) {
      if (kDebugMode) debugPrint('[vault] state unreadable: ${e.runtimeType}');
      _keys = null;
      status.value = const VaultStatus(VaultPhase.off);
    }
  }

  DateTime? get _lastSync {
    final ms = _state?['lastSync'] as num?;
    return ms == null ? null : DateTime.fromMillisecondsSinceEpoch(ms.toInt());
  }

  /// Lets a running sync finish (its errors are its own) before the keys / token / state change under it.
  Future<void> _idle() async {
    while (_running != null) {
      try {
        await _running;
      } catch (_) {}
    }
    _timer?.cancel(); // the finished run may have scheduled the next one
  }

  Future<void> _adopt(VaultKeys keys, String deviceId, String token, String deviceName) async {
    await _idle();
    _dir ??= Directory(p.join((await getApplicationSupportDirectory()).path, 'vault'));
    _keys = keys;
    _api.token = token;
    _docs = {};
    _state = {
      'vaultId': keys.vaultId,
      'deviceId': deviceId,
      'deviceName': deviceName,
      'key': base64.encode(await wrapper.wrap(keys.vaultKey)),
      'token': base64.encode(await wrapper.wrap(Uint8List.fromList(utf8.encode(token)))),
      'cursor': 0,
    };
    await _save();
    status.value = const VaultStatus(VaultPhase.idle);
  }

  /// Creates a new vault on this device; returns its vault code (to add another device).
  Future<String> create(String deviceName) async {
    if (paused) throw const SocketException('offline mode');
    final keys = await VaultKeys.create();
    final (id, token) = await _api.create(keys.vaultId, keys.auth, deviceName);
    await _adopt(keys, id, token, deviceName);
    return keys.code;
  }

  /// Joins the vault of [code]. Throws [FormatException] for a code with a typo, [VaultHttpError] 403/404 when
  /// the server doesn't know it.
  Future<void> join(String code, String deviceName) async {
    if (paused) throw const SocketException('offline mode');
    final c = decodeVaultCode(code);
    if (c == null) throw const FormatException('vault code');
    final keys = await VaultKeys.derive(c.vaultId, c.vaultKey);
    final (id, token) = await _api.join(keys.vaultId, keys.auth, deviceName);
    await _adopt(keys, id, token, deviceName);
  }

  Future<List<VaultDevice>> devices() => _api.devices();
  Future<void> revoke(String deviceId) => _api.revoke(deviceId);
  Future<({int bytes, int maxBytes, int items})> usage() => _api.status();

  /// Leaves the vault on this device: its session is revoked and its keys forgotten. Local documents stay.
  Future<void> turnOff({bool revoke = true}) async {
    _timer?.cancel();
    final id = deviceId;
    if (revoke && id != null && status.value.phase != VaultPhase.removed) {
      try {
        await _api.revoke(id);
      } catch (_) {
        // offline: the session stays listed until another device removes it
      }
    }
    await _forget();
  }

  /// Deletes everything this vault stored on the server (every device is disconnected). Local documents stay.
  Future<void> destroy() async {
    await _api.destroy();
    await _forget();
  }

  Future<void> _forget() async {
    await _idle();
    _keys = null;
    _api.token = null;
    _state = null;
    _docs = {};
    if (_dir != null && await _file.exists()) await _file.delete();
    try {
      await wrapper.forget();
    } catch (_) {}
    status.value = const VaultStatus(VaultPhase.off);
  }

  /// Runs a sync soon ([delay] debounces bursts of library changes); failures retry with back-off.
  void schedule([Duration delay = const Duration(seconds: 4)]) {
    if (!configured || status.value.phase == VaultPhase.removed) return;
    _timer?.cancel();
    _timer = Timer(delay, () => sync().ignore());
  }

  /// One sync now (a second call while one runs makes it run again at the end).
  Future<void> sync() {
    if (!configured || status.value.phase == VaultPhase.removed) return Future.value();
    if (_running != null) {
      _again = true;
      return _running!;
    }
    final f = _run();
    _running = f;
    return f.whenComplete(() => _running = null);
  }

  Future<void> _run() async {
    do {
      _again = false;
      _conflicts = 0;
      if (_blocked?.call() ?? false) {
        // Offline mode: nothing leaves the device; the changes wait (the provider syncs when it is switched off).
        _timer?.cancel();
        status.value = VaultStatus(VaultPhase.offline, lastSync: _lastSync, pending: await _pendingCount(), synced: _docs.length);
        return;
      }
      status.value = VaultStatus(VaultPhase.syncing, lastSync: _lastSync, pending: status.value.pending, synced: _docs.length);
      try {
        for (var round = 0; round < 3; round++) {
          await _pull();
          if (!await _push()) break; // true: a concurrent change on the server, pull again
        }
        _state!['lastSync'] = DateTime.now().millisecondsSinceEpoch;
        await _save();
        _failures = 0;
        status.value = VaultStatus(VaultPhase.idle, lastSync: _lastSync, conflicts: _conflicts, synced: _docs.length, skipped: _skipped.length);
        _timer?.cancel();
        _timer = Timer(const Duration(minutes: 10), () => sync().ignore()); // picks up other devices' changes
      } catch (e) {
        await _save();
        final pending = await _pendingCount();
        if (e is VaultHttpError && (e.deviceRevoked || (!needsAccount && e.unauthorized))) {
          // This device was removed from the vault on another device (or the vault / its account was deleted).
          _state!['removed'] = true;
          await _save();
          status.value = VaultStatus(VaultPhase.removed, lastSync: _lastSync, error: e, pending: pending);
          return;
        }
        if (e is VaultHttpError && e.accountRequired) {
          // Signed out / session expired: wait for the next sign-in (the provider schedules a sync then).
          _timer?.cancel();
          status.value = VaultStatus(VaultPhase.signedOut, lastSync: _lastSync, error: e, pending: pending, synced: _docs.length, skipped: _skipped.length);
          return;
        }
        status.value = VaultStatus(_network(e) ? VaultPhase.offline : VaultPhase.error, lastSync: _lastSync, error: e, pending: pending, synced: _docs.length, skipped: _skipped.length);
        _failures++;
        final wait = Duration(seconds: (30 * (1 << (_failures - 1).clamp(0, 5))).clamp(30, 900));
        _timer?.cancel();
        _timer = Timer(wait, () => sync().ignore());
        if (kDebugMode) debugPrint('[vault] sync failed (${e.runtimeType}); retry in ${wait.inSeconds}s');
        return;
      }
    } while (_again);
  }

  int _conflicts = 0;
  int _done = 0, _total = 0;

  /// Remote items that failed to apply for a reason of their own: item id → {v: version, why: error type}.
  Map<String, Object?> get _skipped => (_state!['skipped'] ??= <String, Object?>{}) as Map<String, Object?>;

  static bool _network(Object e) => e is SocketException || e is TimeoutException || e is http.ClientException || e is HandshakeException;

  /// Errors that are not the item's fault: the run stops and retries later.
  static bool _transient(Object e) => _network(e) || e is VaultHttpError || e is FileSystemException;

  void _progress(String? name) => status.value = VaultStatus(VaultPhase.syncing, doneBytes: _done, totalBytes: _total, current: name, lastSync: _lastSync, synced: _docs.length);

  Future<String> _sha(File f) async => (await hash.sha256.bind(f.openRead()).first).toString();

  String? _docOf(String itemId) => _docs.entries.where((e) => e.value.item == itemId).firstOrNull?.key;

  /// Whether [d]'s content differs from what was last synced (cheap check first, hash when the file changed).
  Future<bool> _contentChanged(LocalDoc d, _Synced s) async {
    final f = File(d.path);
    if (!await f.exists()) return false;
    final st = await f.stat();
    if (st.size == s.size && st.modified.millisecondsSinceEpoch == s.mtime) return false;
    final h = await _sha(f);
    if (h == s.hash) {
      s.mtime = st.modified.millisecondsSinceEpoch; // touched but identical
      return false;
    }
    return true;
  }

  // ------------------------------------------------------------------------------------------------- pull

  /// Library documents not linked to the vault yet, by content hash (computed once per pull, when needed):
  /// a document that is already here (same content) is linked instead of downloaded again.
  Map<String, LocalDoc>? _unlinked;

  Future<LocalDoc?> _sameHere(String sha) async {
    if (_unlinked == null) {
      _unlinked = {};
      for (final d in await library.all()) {
        if (_docs.containsKey(d.id) || !await File(d.path).exists()) continue;
        _unlinked![await _sha(File(d.path))] = d;
      }
    }
    return _unlinked!.remove(sha);
  }

  Future<void> _pull() async {
    final keys = _keys!;
    _unlinked = null;
    var cursor = (_state!['cursor'] as num? ?? 0).toInt();
    while (true) {
      final page = await _api.changes(cursor);
      _total = page.items.where((r) => !r.deleted).fold(0, (n, r) => n + r.size);
      _done = 0;
      for (final r in page.items) {
        final q = _skipped[r.id] as Map?;
        if (q == null || q['v'] != r.version) {
          try {
            await _applyRemote(keys, r);
            _skipped.remove(r.id);
          } catch (e) {
            // Network / server / account / disk: the whole run fails and retries (cursor kept). Anything else is
            // this item's own fault (checksum, decryption, corrupt PDF…): skipped until it changes, the rest syncs.
            if (_transient(e)) rethrow;
            _skipped[r.id] = {'v': r.version, 'why': e.runtimeType.toString()};
            if (kDebugMode) debugPrint('[vault] item skipped (${e.runtimeType})');
          }
        }
        _state!['cursor'] = r.seq;
        await _save();
      }
      cursor = page.cursor;
      _state!['cursor'] = cursor;
      if (!page.more) break;
    }
  }

  Future<void> _applyRemote(VaultKeys keys, RemoteItem r) async {
    final docId = _docOf(r.id);
    final known = docId == null ? null : _docs[docId];
    if (known != null && known.version >= r.version) return; // our own change coming back
    if (r.deleted) {
      if (docId == null) return;
      final d = await library.byId(docId);
      _docs.remove(docId);
      // Deleted elsewhere: removed here too, unless it was changed here since (then it's kept and uploaded anew).
      if (d != null && !await _contentChanged(d, known!) && d.metaSignature == known.meta) await library.delete(docId);
      return;
    }
    final meta = await keys.openMeta(r.id, r.meta!);
    final d = docId == null ? null : await library.byId(docId);
    if (d == null) {
      // New on another device (or deleted here but changed there: the newer copy wins back).
      if (docId != null) _docs.remove(docId);
      final same = await _sameHere(meta['h'] as String);
      if (same != null) {
        final rec = await _record(same, r, meta);
        rec.meta = '';
        _docs[same.id] = rec; // linked; its own name / folder are uploaded by the push
        return;
      }
      final file = await _download(keys, r, meta);
      final added = await library.add(file, meta);
      _docs[added.id] = await _record(added, r, meta);
      return;
    }
    final contentChangedHere = await _contentChanged(d, known!);
    final metaChangedHere = d.metaSignature != known.meta;
    final contentChangedThere = meta['h'] != known.hash;
    if (contentChangedHere && contentChangedThere && await File(d.path).exists() && await _sha(File(d.path)) == meta['h']) {
      // This device's own commit whose answer was lost (timeout, app killed before the state was saved): the vault
      // already holds these exact bytes. Adopted, not kept twice as a "(conflict …)" copy (audit 2026-11-21).
      final now = metaChangedHere ? d : await library.applyMeta(d.id, meta);
      final rec = await _record(now, r, meta);
      if (metaChangedHere) rec.meta = known.meta; // still to upload
      _docs[d.id] = rec;
      return;
    }
    if (contentChangedHere && contentChangedThere) {
      // Changed on both devices: keep both. This device's version becomes a separate "conflict" document
      // (uploaded as a new item), the other device's version takes the original's place.
      _conflicts++;
      final stamp = DateTime.now();
      await library.rename(d.id, '${p.basenameWithoutExtension(d.name)} (conflict ${deviceName ?? ''} ${stamp.year}-${_two(stamp.month)}-${_two(stamp.day)})${p.extension(d.name)}');
      _docs.remove(d.id);
      final file = await _download(keys, r, meta);
      final added = await library.add(file, meta);
      _docs[added.id] = await _record(added, r, meta);
      return;
    }
    if (contentChangedThere) {
      final file = await _download(keys, r, meta);
      await library.replaceContent(d.id, file);
    }
    // Metadata (name, folder, tags…): the other device's change is applied; a change made only here stays and
    // is uploaded by the push. Changed on both: the other device's wins.
    final metaChangedThere = meta['sig'] != known.remoteMeta;
    final now = metaChangedThere ? await library.applyMeta(d.id, meta) : (await library.byId(d.id) ?? d);
    final rec = await _record(now, r, meta);
    if (!metaChangedThere && metaChangedHere) rec.meta = known.meta; // still to upload
    if (contentChangedHere) {
      // Edited here only: the record keeps the synced file's size / time, so the push uploads the edit.
      rec
        ..size = known.size
        ..mtime = known.mtime;
    }
    _docs[d.id] = rec;
  }

  static String _two(int n) => n.toString().padLeft(2, '0');

  Future<_Synced> _record(LocalDoc d, RemoteItem r, Map<String, Object?> meta) async {
    final st = await File(d.path).stat();
    return _Synced(
      item: r.id,
      version: r.version,
      hash: meta['h'] as String,
      size: st.size,
      mtime: st.modified.millisecondsSinceEpoch,
      meta: d.metaSignature,
      upload: meta['u'] as String,
      chunks: (meta['k'] as num).toInt(),
      remoteMeta: meta['sig'] as String? ?? '',
    );
  }

  /// Downloads, decrypts and verifies an item's content into a temp file.
  Future<File> _download(VaultKeys keys, RemoteItem r, Map<String, Object?> meta) async {
    final upload = meta['u'] as String, count = (meta['k'] as num).toInt();
    final out = File(p.join((await library.tempDir()).path, 'vault_${r.id}_${DateTime.now().microsecondsSinceEpoch}.part'));
    final sink = out.openWrite();
    final digest = _DigestSink();
    final hasher = hash.sha256.startChunkedConversion(digest);
    try {
      for (var i = 0; i < count; i++) {
        final plain = await keys.open(await _api.getChunk(r.id, i), keys.chunkAad(r.id, upload, i, count));
        sink.add(plain);
        hasher.add(plain);
        _done += plain.length;
        _progress(meta['n'] as String?);
      }
    } catch (_) {
      await sink.close();
      await out.delete(); // never leave decrypted half content behind (network / auth error mid-download)
      rethrow;
    } finally {
      await sink.close();
      hasher.close();
    }
    if (digest.value.toString() != meta['h']) {
      await out.delete();
      throw const FormatException('vault content does not match its checksum');
    }
    return out;
  }

  // ------------------------------------------------------------------------------------------------- push

  /// Uploads this device's changes; true when the server had a newer version (pull again first).
  Future<bool> _push() async {
    final keys = _keys!;
    final docs = await library.all();
    final present = {for (final d in docs) d.id};
    var conflict = false;

    final work = <(LocalDoc, _Synced?, bool)>[]; // doc, record, content changed
    for (final d in docs) {
      final s = _docs[d.id];
      if (s != null && _skipped.containsKey(s.item)) continue;
      if (s == null) {
        work.add((d, null, true));
      } else {
        final changed = await _contentChanged(d, s);
        if (changed || d.metaSignature != s.meta) work.add((d, s, changed));
      }
    }
    _total = 0;
    for (final (d, _, changed) in work) {
      if (changed) _total += await File(d.path).length();
    }
    _done = 0;

    // Deleted here since the last sync: tombstones, first. They free room in the vault; sent after the uploads, a
    // document too big for it failed every run before them, so a full vault could never be emptied (audit 2026-11-21).
    for (final id in [..._docs.keys.where((id) => !present.contains(id))]) {
      final s = _docs[id]!;
      try {
        await _api.delete(s.item, s.version);
        _docs.remove(id);
        await _save();
      } on VaultHttpError catch (e) {
        if (e.notFound) {
          _docs.remove(id);
        } else if (e.conflict) {
          // Changed on another device after the deletion here: that version comes back on the next pull.
          _docs.remove(id);
          _state!['cursor'] = 0;
          conflict = true;
        } else {
          rethrow;
        }
      }
    }
    VaultHttpError? full;
    for (final (d, s, changed) in work) {
      try {
        if (changed) {
          _docs[d.id] = await _upload(keys, d, s);
        } else {
          final meta = await keys.sealMeta(s!.item, _metaOf(d, s.hash, s.upload, s.chunks, await File(d.path).length()));
          s.version = await _api.commit(s.item, baseVersion: s.version, meta: meta);
          s.meta = s.remoteMeta = d.metaSignature;
        }
        await _save();
      } on VaultHttpError catch (e) {
        // A document that doesn't fit: the others still go up; "full" is reported once this pass is done.
        if (e.full) {
          full ??= e;
          continue;
        }
        if (!e.conflict) rethrow;
        conflict = true;
      }
    }
    if (full != null && !conflict) throw full;
    if (conflict) {
      _state!['cursor'] = 0; // re-read the feed: what changed meanwhile is applied, the rest is skipped
      await _save();
    }
    return conflict;
  }

  Map<String, Object?> _metaOf(LocalDoc d, String sha, String upload, int chunks, int size) => {
    'n': d.name,
    'f': d.folder,
    'c': d.category,
    't': d.tags,
    'fav': d.favorite,
    'src': d.sourceType,
    'h': sha,
    's': size,
    'u': upload,
    'k': chunks,
    'ct': d.created?.millisecondsSinceEpoch,
    'sig': d.metaSignature,
  };

  Future<_Synced> _upload(VaultKeys keys, LocalDoc d, _Synced? s) async {
    final f = File(d.path);
    final st = await f.stat();
    final size = st.size;
    final count = size == 0 ? 1 : (size + chunkSize - 1) ~/ chunkSize;
    final item = s?.item ?? VaultKeys.newId();
    final upload = VaultKeys.newId();
    final raf = await f.open();
    final digest = _DigestSink();
    final hasher = hash.sha256.startChunkedConversion(digest);
    try {
      for (var i = 0; i < count; i++) {
        final plain = await raf.read(chunkSize);
        hasher.add(plain);
        await _api.putChunk(item, upload, i, await keys.seal(plain, keys.chunkAad(item, upload, i, count)));
        _done += plain.length;
        _progress(d.name);
      }
    } finally {
      await raf.close();
      hasher.close();
    }
    final sha = digest.value.toString();
    final meta = await keys.sealMeta(item, _metaOf(d, sha, upload, count, size));
    final version = await _api.commit(item, baseVersion: s?.version ?? 0, meta: meta, uploadId: upload, chunks: count);
    return _Synced(item: item, version: version, hash: sha, size: size, mtime: st.modified.millisecondsSinceEpoch, meta: d.metaSignature, upload: upload, chunks: count, remoteMeta: d.metaSignature);
  }

  /// Local changes not in the vault yet (shown while offline).
  Future<int> _pendingCount() async {
    try {
      final docs = await library.all();
      var n = 0;
      for (final d in docs) {
        final s = _docs[d.id];
        if (s == null || d.metaSignature != s.meta || await _contentChanged(d, s)) n++;
      }
      return n + _docs.keys.where((id) => !docs.any((d) => d.id == id)).length;
    } catch (_) {
      return 0;
    }
  }

  Future<void> refreshPending() async {
    if (!configured) return;
    final s = status.value;
    final n = await _pendingCount();
    if (status.value.phase == s.phase) {
      status.value = VaultStatus(s.phase, lastSync: s.lastSync, error: s.error, pending: n, conflicts: s.conflicts, synced: _docs.length, skipped: s.skipped);
    }
  }

  void dispose() {
    _timer?.cancel();
    status.dispose();
  }
}

class _DigestSink implements Sink<hash.Digest> {
  late hash.Digest value;
  @override
  void add(hash.Digest data) => value = data;
  @override
  void close() {}
}

import 'dart:io';
import 'dart:isolate';

import 'package:crypto/crypto.dart';
import 'package:drift/drift.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:pdfrx/pdfrx.dart';
import 'package:uuid/uuid.dart';

import '../config/app_config.dart';
import '../database/database.dart';
import '../errors/pdf_nova_failure.dart';
import '../pdf/pdf_ops.dart' show checkPdfStreams, pdfStreamCheckMaxFile;
import '../search/search_text.dart';
import 'temporary_file_manager.dart';

String mimeFor(String path) => switch (p.extension(path).toLowerCase()) {
  '.pdf' => 'application/pdf',
  '.jpg' || '.jpeg' => 'image/jpeg',
  '.png' => 'image/png',
  '.webp' => 'image/webp',
  '.txt' => 'text/plain',
  '.csv' => 'text/csv',
  '.docx' => 'application/vnd.openxmlformats-officedocument.wordprocessingml.document',
  '.xlsx' => 'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet',
  '.pptx' => 'application/vnd.openxmlformats-officedocument.presentationml.presentation',
  '.doc' => 'application/msword',
  '.xls' => 'application/vnd.ms-excel',
  '.ppt' => 'application/vnd.ms-powerpoint',
  '.odt' => 'application/vnd.oasis.opendocument.text',
  '.ods' => 'application/vnd.oasis.opendocument.spreadsheet',
  '.odp' => 'application/vnd.oasis.opendocument.presentation',
  '.rtf' => 'application/rtf',
  '.mp3' => 'audio/mpeg',
  _ => 'application/octet-stream',
};

enum SourceType { imported, scan, converted, signed, edited, merged, split, compressed, ocr, redacted, protected }

enum DocSort { recent, oldest, nameAz, nameZa, largest, smallest }

enum DocFilter { all, pdfs, scans, converted, signed, favorites }

const documentCategories = ['receipts', 'invoices', 'tax', 'contracts', 'id_documents', 'school', 'work', 'forms', 'books', 'other'];

/// PDF NOVA keeps every document in a private library folder (no storage permission needed).
/// Files enter via SAF picker / share intent / scanner and leave via share or SAF "save as".
class DocumentRepository {
  DocumentRepository(this._db, {Directory? rootOverride}) : _rootOverride = rootOverride;
  final PdfNovaDatabase _db;
  final Directory? _rootOverride;
  final _uuid = const Uuid();

  Directory? _library;

  Future<Directory> libraryDir() async {
    if (_library != null) return _library!;
    final root = _rootOverride ?? await getApplicationDocumentsDirectory();
    return _library = await Directory(p.join(root.path, 'library')).create(recursive: true);
  }

  /// Deletes the `<name>.part` files an import or save leaves in the library when the app is killed between writing
  /// and renaming them (no write is in progress when the app starts); returns how many. Documents are never touched.
  Future<int> removeInterruptedWrites({Duration minAge = const Duration(minutes: 1)}) async {
    // Also a Vault Sync replacement (.vault) and an empty name placeholder no document row points at, left by a kill
    // mid-import (audit 2026-11-21). Files touched in the last minute are left: this runs while the app starts, when
    // an "Open with" import may already be writing.
    final known = {for (final d in await _db.select(_db.documents).get()) d.path};
    final cutoff = DateTime.now().subtract(minAge);
    var n = 0;
    await for (final f in (await libraryDir()).list()) {
      if (f is! File) continue;
      try {
        final st = await f.stat();
        if (st.modified.isAfter(cutoff)) continue;
        final leftover = f.path.endsWith('.part') || f.path.endsWith('.vault') || (st.size == 0 && !known.contains(f.path));
        if (!leftover) continue;
        await f.delete();
        n++;
      } on FileSystemException {
        // in use or already gone: next start
      }
    }
    return n;
  }

  /// Scratch space for in-progress work; see docs/TEMP_FILE_POLICY.md for when it is purged.
  Future<Directory> workDir() async {
    final root = _rootOverride ?? await getTemporaryDirectory();
    return Directory(p.join(root.path, 'work')).create(recursive: true);
  }

  /// Strips separators, control and reserved characters, leading dots; caps length. Blocks traversal.
  static String sanitizeFileName(String raw, {String fallback = 'document'}) {
    var name = raw.split(RegExp(r'[\\/]')).last;
    name = name.replaceAll(RegExp(r'[\x00-\x1f<>:"|?*]'), '_').trim();
    name = name.replaceFirst(RegExp(r'^\.+'), '');
    if (name.length > 120) {
      final ext = p.extension(name);
      name = name.substring(0, 120 - ext.length) + ext;
    }
    return name.isEmpty ? fallback : name;
  }

  Future<String> _uniquePath(String fileName) async {
    final dir = await libraryDir();
    final base = p.basenameWithoutExtension(fileName);
    final ext = p.extension(fileName).isEmpty ? '.pdf' : p.extension(fileName);
    var candidate = p.join(dir.path, '$base$ext');
    var i = 2;
    // Reserve the name atomically (exclusive create): two concurrent imports / saves of the same name can
    // never pick the same destination or share its `.part` file. Callers rename onto the empty placeholder
    // and must delete it on every path that doesn't (dedupe hit, failure).
    while (true) {
      try {
        await File(candidate).create(exclusive: true);
        return candidate;
      } on FileSystemException {
        if (!await File(candidate).exists()) rethrow; // a real I/O error, not a name collision
        candidate = p.join(dir.path, '$base ($i)$ext');
        i++;
      }
    }
  }

  static Future<void> _dropPlaceholder(String path) async {
    final f = File(path);
    if (await f.exists() && await f.length() == 0) await f.delete();
  }

  /// Copies [source] into the library and records metadata. Never modifies the source.
  /// If identical bytes are already in the library, returns that document instead of a duplicate.
  Future<Document> importFile(File source, {String? displayName, SourceType sourceType = SourceType.imported, String? category, bool dedupe = true}) async {
    if (!await source.exists()) throw const PdfNovaFailure(FailureKind.fileNotFound);
    final size = await source.length();
    if (size > AppConfig.maxImportBytes) throw const PdfNovaFailure(FailureKind.fileTooLarge);
    return importStream(source.openRead(), displayName ?? p.basename(source.path), knownSize: size, sourceType: sourceType, category: category, dedupe: dedupe);
  }

  /// Streams a picked file (content:// on Android) into the library without buffering it in memory.
  /// Bytes are hashed on the way in; an identical existing document is reused (and marked opened).
  Future<Document> importStream(Stream<List<int>> data, String name, {int? knownSize, SourceType sourceType = SourceType.imported, String? category, bool dedupe = true}) async {
    if (knownSize != null && knownSize > AppConfig.maxImportBytes) throw const PdfNovaFailure(FailureKind.fileTooLarge);
    final dest = await _uniquePath(sanitizeFileName(name));
    final tmp = File('$dest.part');
    var written = 0;
    final digest = _DigestSink();
    final hasher = sha1.startChunkedConversion(digest);
    try {
      final sink = tmp.openWrite();
      try {
        await for (final chunk in data) {
          written += chunk.length;
          if (written > AppConfig.maxImportBytes) throw const PdfNovaFailure(FailureKind.fileTooLarge);
          sink.add(chunk);
          hasher.add(chunk);
        }
      } finally {
        await sink.close();
        hasher.close();
      }
    } catch (e) {
      if (await tmp.exists()) await tmp.delete();
      await _dropPlaceholder(dest);
      throw asFailure(e, fallback: FailureKind.outOfStorage);
    }
    final hash = digest.value.toString();
    final existing = dedupe ? await (_db.select(_db.documents)..where((t) => t.contentHash.equals(hash))).get() : const <Document>[];
    for (final d in existing) {
      if (await File(d.path).exists()) {
        await tmp.delete();
        await _dropPlaceholder(dest);
        await markOpened(d.id);
        return (await byId(d.id))!;
      }
    }
    try {
      await _moveInto(tmp, dest);
      return await _register(File(dest), sourceType: sourceType, category: category, contentHash: hash, untrusted: true);
    } catch (e) {
      if (await tmp.exists()) await tmp.delete();
      if (await File(dest).exists()) await File(dest).delete(); // don't keep an unreadable file in the library
      rethrow;
    }
  }

  /// Writes bytes produced by a tool as a new library document.
  /// Save safety: temp file (flushed) → atomic rename → validate (a PDF must open) + DB insert. If validation or
  /// the insert fails, the file is removed again: no orphan in the library, no fake success, no credit consumed.
  Future<Document> saveBytes(List<int> bytes, String fileName, {required SourceType sourceType, String? category}) async {
    if (bytes.isEmpty) throw const PdfNovaFailure(FailureKind.processingFailed, detail: 'empty output');
    final dest = await _uniquePath(sanitizeFileName(fileName));
    final tmp = File('$dest.part');
    try {
      await tmp.writeAsBytes(bytes, flush: true);
      await _moveInto(tmp, dest); // atomic: a crash never leaves a half-written document in the library
    } on FileSystemException catch (e) {
      if (await tmp.exists()) await tmp.delete();
      await _dropPlaceholder(dest);
      throw asFailure(e, fallback: FailureKind.outOfStorage);
    }
    try {
      return await _register(File(dest), sourceType: sourceType, category: category);
    } catch (_) {
      if (await File(dest).exists()) await File(dest).delete();
      rethrow;
    }
  }

  Future<Document> _register(File file, {required SourceType sourceType, String? category, String? contentHash, bool untrusted = false}) async {
    final now = DateTime.now();
    final info = await probePdf(file.path, untrusted: untrusted);
    final doc = DocumentsCompanion.insert(
      id: _uuid.v4(),
      path: file.path,
      displayName: p.basename(file.path),
      sizeBytes: Value(await file.length()),
      pageCount: Value(info.pageCount),
      encrypted: Value(info.encrypted),
      createdAt: now,
      modifiedAt: now,
      lastOpenedAt: Value(now),
      sourceType: Value(sourceType.name),
      category: Value(category),
      contentHash: Value(contentHash),
      mimeType: Value(mimeFor(file.path)),
    );
    await _db.into(_db.documents).insert(doc);
    return (await byId(doc.id.value))!;
  }

  /// Page count / encryption without loading pages. Encrypted files report pageCount = null. An [untrusted] file (one
  /// entering the library from outside) is first checked for decompression bombs ([checkPdfStreams]).
  static Future<({int? pageCount, bool encrypted})> probePdf(String path, {bool untrusted = false}) async {
    if (p.extension(path).toLowerCase() != '.pdf') return (pageCount: null, encrypted: false);
    if (untrusted && await File(path).length() <= pdfStreamCheckMaxFile) {
      final bytes = await File(path).readAsBytes();
      await Isolate.run(() => checkPdfStreams(bytes)); // before PDFium inflates anything (decompression bombs)
    }
    PdfDocument? d;
    try {
      d = await PdfDocument.openFile(path, passwordProvider: () => null, firstAttemptByEmptyPassword: true);
      return (pageCount: d.pages.length, encrypted: d.isEncrypted);
    } on PdfPasswordException {
      return (pageCount: null, encrypted: true);
    } catch (_) {
      throw const PdfNovaFailure(FailureKind.corruptPdf);
    } finally {
      await d?.dispose();
    }
  }

  Future<Document?> byId(String id) => (_db.select(_db.documents)..where((t) => t.id.equals(id))).getSingleOrNull();

  Stream<List<Document>> watch({DocFilter filter = DocFilter.all, DocSort sort = DocSort.recent, String query = '', String? folderId, String? category}) {
    final q = _db.select(_db.documents);
    q.where((t) {
      Expression<bool> e = const Constant(true);
      switch (filter) {
        case DocFilter.all:
          break;
        case DocFilter.pdfs:
          e = t.mimeType.equals('application/pdf');
        case DocFilter.scans:
          e = t.sourceType.equals(SourceType.scan.name);
        case DocFilter.converted:
          e = t.sourceType.isIn([SourceType.converted.name, SourceType.ocr.name]);
        case DocFilter.signed:
          e = t.sourceType.equals(SourceType.signed.name);
        case DocFilter.favorites:
          e = t.favorite.equals(true);
      }
      if (folderId != null) e = e & t.folderId.equals(folderId);
      if (category != null) e = e & t.category.equals(category);
      return e;
    });
    q.orderBy([
      switch (sort) {
        DocSort.recent => (t) => OrderingTerm.desc(coalesce([t.lastOpenedAt, t.modifiedAt])),
        DocSort.oldest => (t) => OrderingTerm.asc(t.createdAt),
        DocSort.nameAz => (t) => OrderingTerm.asc(t.displayName.collate(Collate.noCase)),
        DocSort.nameZa => (t) => OrderingTerm.desc(t.displayName.collate(Collate.noCase)),
        DocSort.largest => (t) => OrderingTerm.desc(t.sizeBytes),
        DocSort.smallest => (t) => OrderingTerm.asc(t.sizeBytes),
      },
    ]);
    final tokens = queryTokens(query);
    if (tokens.isEmpty) return q.watch();
    // Filtered in Dart: SQLite LIKE is only ASCII-case-insensitive, and "resume" must find "Résumé".
    return q.watch().map(
      (docs) => [
        for (final d in docs)
          if (matchesAll(tokens, [d.displayName, d.tags, d.category ?? ''])) d,
      ],
    );
  }

  Stream<Map<DocFilter, int>> watchCounts() => _db
      .select(_db.documents)
      .watch()
      .map(
        (all) => {
          DocFilter.all: all.length,
          DocFilter.pdfs: all.where((d) => d.mimeType == 'application/pdf').length,
          DocFilter.scans: all.where((d) => d.sourceType == SourceType.scan.name).length,
          DocFilter.converted: all.where((d) => d.sourceType == SourceType.converted.name || d.sourceType == SourceType.ocr.name).length,
          DocFilter.signed: all.where((d) => d.sourceType == SourceType.signed.name).length,
          DocFilter.favorites: all.where((d) => d.favorite).length,
        },
      );

  Future<void> markOpened(String id, {int? page}) =>
      (_db.update(_db.documents)..where((t) => t.id.equals(id))).write(DocumentsCompanion(lastOpenedAt: Value(DateTime.now()), lastPage: page == null ? const Value.absent() : Value(page)));

  /// The viewer saves its reading position on every page turn. Nothing on screen shows it, so the write doesn't
  /// notify the library streams (Home, Files, folder counts, Vault Sync would otherwise all re-run per page turn).
  Future<void> saveLastPage(String id, int page) => _db.customUpdate('UPDATE documents SET last_page = ? WHERE id = ?', variables: [Variable.withInt(page), Variable.withString(id)]);

  Future<void> setFavorite(String id, bool fav) => (_db.update(_db.documents)..where((t) => t.id.equals(id))).write(DocumentsCompanion(favorite: Value(fav)));

  Future<void> setCategory(String id, String? category) => (_db.update(_db.documents)..where((t) => t.id.equals(id))).write(DocumentsCompanion(category: Value(category)));

  Future<void> setTags(String id, List<String> tags) =>
      (_db.update(_db.documents)..where((t) => t.id.equals(id))).write(DocumentsCompanion(tags: Value(tags.map((t) => t.trim().replaceAll(',', ' ')).where((t) => t.isNotEmpty).toSet().join(','))));

  Future<void> moveToFolder(String id, String? folderId) => (_db.update(_db.documents)..where((t) => t.id.equals(id))).write(DocumentsCompanion(folderId: Value(folderId)));

  Future<Document> rename(Document doc, String newName) async {
    var name = sanitizeFileName(newName.trim());
    if (p.extension(name).toLowerCase() != p.extension(doc.path).toLowerCase()) name = '$name${p.extension(doc.path)}';
    if (name == p.basename(doc.path)) return doc; // unchanged: its own name is not a collision
    final dest = await _uniquePath(name);
    try {
      await File(doc.path).rename(dest);
    } catch (_) {
      await _dropPlaceholder(dest);
      rethrow;
    }
    try {
      await (_db.update(_db.documents)..where((t) => t.id.equals(doc.id))).write(DocumentsCompanion(path: Value(dest), displayName: Value(p.basename(dest)), modifiedAt: Value(DateTime.now())));
    } catch (_) {
      // The row still names the old path (disk full, database error): the file goes back there, or the document showed
      // as "file not found" with its bytes under the new name (audit 2026-11-21).
      await File(dest).rename(doc.path);
      rethrow;
    }
    return (await byId(doc.id))!;
  }

  Future<Document> duplicate(Document doc) async {
    final copy = await importFile(
      File(doc.path),
      displayName: '${p.basenameWithoutExtension(doc.displayName)} copy${p.extension(doc.displayName)}',
      sourceType: SourceType.values.byName(doc.sourceType),
      dedupe: false,
    );
    if (doc.category != null) await setCategory(copy.id, doc.category);
    return copy;
  }

  /// Deletes the library copy and its metadata (bookmarks cascade).
  Future<void> delete(Document doc) async {
    final f = File(doc.path);
    if (await f.exists()) await f.delete();
    await (_db.delete(_db.documents)..where((t) => t.id.equals(doc.id))).go();
  }

  /// The page count the viewer read (a password-protected file is stored without one). Not a change of the document.
  Future<void> setPageCount(String id, int pages) =>
      _db.customUpdate('UPDATE documents SET page_count = ? WHERE id = ?', variables: [Variable.withInt(pages), Variable.withString(id)], updates: {_db.documents});

  /// Re-reads size/pages after an in-place change (e.g. unlock).
  Future<void> refreshFileInfo(String id) async {
    final d = await byId(id);
    if (d == null) return;
    final f = File(d.path);
    final info = await probePdf(d.path);
    await (_db.update(_db.documents)..where((t) => t.id.equals(id))).write(
      DocumentsCompanion(sizeBytes: Value(await f.length()), pageCount: Value(info.pageCount), encrypted: Value(info.encrypted), modifiedAt: Value(DateTime.now())),
    );
  }

  // Folders
  Stream<List<Folder>> watchFolders() => (_db.select(_db.folders)..orderBy([(t) => OrderingTerm.asc(t.name)])).watch();
  Future<Folder> createFolder(String name) async {
    final id = _uuid.v4();
    await _db.into(_db.folders).insert(FoldersCompanion.insert(id: id, name: name.trim(), createdAt: DateTime.now()));
    return (await (_db.select(_db.folders)..where((t) => t.id.equals(id))).getSingle());
  }

  Future<void> deleteFolder(String id) => _db.transaction(() async {
    await (_db.update(_db.documents)..where((t) => t.folderId.equals(id))).write(const DocumentsCompanion(folderId: Value(null)));
    await (_db.delete(_db.folders)..where((t) => t.id.equals(id))).go();
  });

  Stream<Map<String, int>> watchFolderCounts() => _db.select(_db.documents).watch().map((all) {
    final m = <String, int>{};
    for (final d in all) {
      if (d.folderId != null) m[d.folderId!] = (m[d.folderId!] ?? 0) + 1;
    }
    return m;
  });

  // Bookmarks
  Stream<List<Bookmark>> watchBookmarks(String docId) =>
      (_db.select(_db.bookmarks)
            ..where((t) => t.documentId.equals(docId))
            ..orderBy([(t) => OrderingTerm.asc(t.page)]))
          .watch();

  Future<void> toggleBookmark(String docId, int page) => _db.transaction(() async {
    final existing = await (_db.select(_db.bookmarks)..where((t) => t.documentId.equals(docId) & t.page.equals(page))).get();
    if (existing.isNotEmpty) {
      await (_db.delete(_db.bookmarks)..where((t) => t.documentId.equals(docId) & t.page.equals(page))).go();
    } else {
      await _db.into(_db.bookmarks).insert(BookmarksCompanion.insert(documentId: docId, page: page, createdAt: DateTime.now()));
    }
  });

  /// Reading-mode note on a page: the page's bookmark with its text (created when missing).
  Future<void> saveBookmarkNote(String docId, int page, String note) => _db.transaction(() async {
    final existing = await (_db.select(_db.bookmarks)..where((t) => t.documentId.equals(docId) & t.page.equals(page))).get();
    if (existing.isEmpty) {
      await _db.into(_db.bookmarks).insert(BookmarksCompanion.insert(documentId: docId, page: page, createdAt: DateTime.now(), label: Value(note.trim())));
    } else {
      await (_db.update(_db.bookmarks)..where((t) => t.documentId.equals(docId) & t.page.equals(page))).write(BookmarksCompanion(label: Value(note.trim())));
    }
  });

  Future<int> librarySizeBytes() async {
    final dir = await libraryDir();
    var total = 0;
    await for (final e in dir.list(recursive: true)) {
      if (e is File) total += await e.length();
    }
    return total;
  }

  /// PDF NOVA's temporary files (see TemporaryFileManager / docs/TEMP_FILE_POLICY.md).
  Future<TemporaryFileManager> tempFiles() async => TemporaryFileManager(_rootOverride ?? await getTemporaryDirectory());

  /// Manual "Clear" removes every temporary file; automatic sweeps pass [olderThan] (24 h).
  /// Deletes intermediates a task is done with (e.g. the picker plugin's copy after we've imported it).
  /// Only paths inside the managed temp folders are touched; anything else is ignored.
  Future<void> discardTemp(Iterable<String?> paths) async => (await tempFiles()).discard(paths.whereType<String>());

  Future<int> clearTemporaryFiles({Duration olderThan = Duration.zero}) async => (await tempFiles()).purge(olderThan: olderThan);
}

class _DigestSink implements Sink<Digest> {
  late Digest value;
  @override
  void add(Digest data) => value = data;
  @override
  void close() {}
}

/// Atomic rename of a finished temp file onto its library name. On Windows (the host tests) a virus scan of the
/// just-written file can refuse the rename for a moment ("access denied"): retried briefly there; Android never retries.
Future<void> _moveInto(File tmp, String dest) async {
  for (var i = 0; ; i++) {
    try {
      await tmp.rename(dest);
      return;
    } on FileSystemException {
      if (!Platform.isWindows || i >= 20) rethrow;
      await Future<void>.delayed(const Duration(milliseconds: 50));
    }
  }
}

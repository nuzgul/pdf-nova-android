import 'dart:io';

import 'package:path/path.dart' as p;

/// Owns PDF NOVA's *temporary* files and nothing else (docs/TEMP_FILE_POLICY.md).
///
/// Everything it may delete lives under [cacheRoot] in one of [managedDirs], or is a camera capture left at the
/// cache root by the camera plugin. User documents (the library in app documents), saved signatures (app
/// support), the database and thumbnails are outside those folders and cannot be reached: every candidate path
/// is re-checked with `isWithin` after canonicalisation, and symbolic links are never followed.
class TemporaryFileManager {
  TemporaryFileManager(this.cacheRoot, {DateTime Function()? now}) : _now = now ?? DateTime.now;

  final Directory cacheRoot;
  final DateTime Function() _now;

  /// `work`: scanner photos/previews, OCR page images, picked-image copies, one-off signatures, conversion inputs.
  /// `incoming`: "Open with"/share copies waiting to be imported. `file_picker`: the picker plugin's own copies.
  /// `share_plus`: the share plugin's copy of the files last shared (it only empties the folder at the next share,
  /// so the last shared documents stayed in the cache indefinitely).
  static const managedDirs = ['work', 'incoming', 'file_picker', 'share_plus'];

  /// Automatic sweeps only remove files at least this old; the manual "Clear" removes everything.
  static const retention = Duration(hours: 24);

  /// camera_android_camerax writes captures as `File.createTempFile("CAP", ".jpg", cacheDir)`; the printing plugin's
  /// web page → PDF output is `createTempFile("printing", "pdf")` (left behind when a conversion fails).
  static final _cameraCapture = RegExp(r'^(CAP\d*\.jpg|printing\d*pdf)$');

  String get _root => p.canonicalize(cacheRoot.path);

  Directory dir(String name) {
    if (!managedDirs.contains(name)) throw ArgumentError.value(name, 'name', 'not a managed temp dir');
    return Directory(p.join(cacheRoot.path, name));
  }

  /// True only for paths PDF NOVA generated as temporary data.
  bool isManaged(String path) {
    final c = p.canonicalize(path);
    if (managedDirs.any((d) => p.isWithin(p.join(_root, d), c))) return true;
    return p.dirname(c) == _root && _cameraCapture.hasMatch(p.basename(path)); // canonicalize lowercases on Windows
  }

  /// Deletes managed files last modified at least [olderThan] ago; returns bytes freed. Empty sub-folders are
  /// removed too (the managed roots themselves are kept).
  Future<int> purge({Duration olderThan = Duration.zero}) async {
    var freed = 0;
    final cutoff = _now().subtract(olderThan);
    for (final file in await _candidates()) {
      try {
        final stat = await file.stat();
        if (stat.type != FileSystemEntityType.file || stat.modified.isAfter(cutoff)) continue;
        await file.delete();
        freed += stat.size;
      } on FileSystemException {
        // in use or already gone; next sweep
      }
    }
    await _removeEmptyDirs();
    return freed;
  }

  /// Total size of managed temporary files.
  Future<int> sizeBytes() async {
    var total = 0;
    for (final f in await _candidates()) {
      try {
        total += await f.length();
      } on FileSystemException {
        // vanished
      }
    }
    return total;
  }

  /// Immediate cleanup of intermediates a task no longer needs. Paths outside the managed area are ignored,
  /// so a caller can never delete a user's original by mistake.
  Future<void> discard(Iterable<String> paths) async {
    for (final path in paths) {
      if (!isManaged(path)) continue;
      try {
        await File(path).delete();
      } on FileSystemException {
        // already gone
      }
    }
  }

  Future<List<File>> _candidates() async {
    final out = <File>[];
    for (final name in managedDirs) {
      final d = dir(name);
      if (!await d.exists()) continue;
      await for (final e in d.list(recursive: true, followLinks: false)) {
        if (e is File && isManaged(e.path)) out.add(e);
      }
    }
    if (await cacheRoot.exists()) {
      await for (final e in cacheRoot.list(followLinks: false)) {
        if (e is File && isManaged(e.path)) out.add(e);
      }
    }
    return out;
  }

  Future<void> _removeEmptyDirs() async {
    for (final name in managedDirs) {
      final root = dir(name);
      if (!await root.exists()) continue;
      final dirs = <Directory>[
        await for (final e in root.list(recursive: true, followLinks: false))
          if (e is Directory) e,
      ]..sort((a, b) => b.path.length.compareTo(a.path.length)); // deepest first
      for (final d in dirs) {
        try {
          if (await d.list().isEmpty) await d.delete();
        } on FileSystemException {
          // not empty / in use
        }
      }
    }
  }
}

import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:pdf_nova/core/files/temporary_file_manager.dart';
import 'package:path/path.dart' as p;

void main() {
  late Directory sandbox, cache, library, support;
  final now = DateTime(2026, 9, 25, 12);

  File make(Directory dir, String rel, {Duration age = Duration.zero, int bytes = 10}) {
    final f = File(p.join(dir.path, rel))..createSync(recursive: true);
    f.writeAsBytesSync(List.filled(bytes, 1));
    f.setLastModifiedSync(now.subtract(age));
    return f;
  }

  setUp(() {
    sandbox = Directory.systemTemp.createTempSync('pdf_nova_tmp');
    cache = Directory(p.join(sandbox.path, 'cache'))..createSync();
    library = Directory(p.join(sandbox.path, 'app_flutter', 'library'))..createSync(recursive: true);
    support = Directory(p.join(sandbox.path, 'files', 'signatures'))..createSync(recursive: true);
  });
  tearDown(() => sandbox.deleteSync(recursive: true));

  TemporaryFileManager manager() => TemporaryFileManager(cache, now: () => now);

  test('automatic sweep removes old temp files and keeps fresh ones', () async {
    final oldScan = make(cache, 'work/scans/page1.jpg', age: const Duration(hours: 30), bytes: 100);
    final oldPick = make(cache, 'file_picker/1727/invoice.pdf', age: const Duration(days: 3), bytes: 50);
    final oldCapture = make(cache, 'CAP123456.jpg', age: const Duration(hours: 25), bytes: 7);
    final fresh = make(cache, 'work/ocr_page.jpg', age: const Duration(hours: 2));
    final freed = await manager().purge(olderThan: TemporaryFileManager.retention);
    expect(freed, 157);
    expect(oldScan.existsSync() || oldPick.existsSync() || oldCapture.existsSync(), isFalse);
    expect(fresh.existsSync(), isTrue);
    expect(Directory(p.join(cache.path, 'work', 'scans')).existsSync(), isFalse, reason: 'empty sub-folders are removed');
    expect(Directory(p.join(cache.path, 'work')).existsSync(), isTrue, reason: 'managed roots stay');
  });

  test('user documents, signatures and unrelated cache files are never deleted', () async {
    final doc = make(library, 'Contract.pdf', age: const Duration(days: 400));
    final sig = make(support, 'sig_1.png', age: const Duration(days: 400));
    final otherCache = make(cache, 'flutter_engine/shader.bin', age: const Duration(days: 400));
    final notACapture = make(cache, 'CAPTION.jpg', age: const Duration(days: 400));
    await manager().purge();
    expect([doc, sig, otherCache, notACapture].every((f) => f.existsSync()), isTrue);
  });

  test('manual clear (no age) empties managed folders', () async {
    make(cache, 'work/a.jpg');
    make(cache, 'incoming/shared.pdf');
    final m = manager();
    expect(await m.sizeBytes(), 20);
    expect(await m.purge(), 20);
    expect(await m.sizeBytes(), 0);
  });

  test('discard only deletes managed paths', () async {
    final temp = make(cache, 'work/copy.png');
    final doc = make(library, 'Keep.pdf');
    await manager().discard([temp.path, doc.path, p.join(cache.path, 'work', '..', '..', 'app_flutter', 'library', 'Keep.pdf')]);
    expect(temp.existsSync(), isFalse);
    expect(doc.existsSync(), isTrue, reason: 'traversal outside the managed area is refused');
  });

  test('symbolic links are not followed', () async {
    final doc = make(library, 'Linked.pdf', age: const Duration(days: 9));
    Directory(p.join(cache.path, 'work')).createSync(recursive: true);
    try {
      Link(p.join(cache.path, 'work', 'lib')).createSync(library.path);
    } on FileSystemException {
      return; // no symlink privilege on this host (Windows without developer mode)
    }
    await manager().purge();
    expect(doc.existsSync(), isTrue);
  });
}

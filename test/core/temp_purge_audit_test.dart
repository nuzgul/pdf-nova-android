// Round 6 temp-file audit (item 22): Auto-purge (24 h) and Settings → Storage → Clear, run through the repository the
// app uses, on a data folder where the library and every other kind of user data sit NEXT TO the managed temp
// folders (worst case). Only temporary data may go; documents, exports, signatures, templates / study sets,
// certificates, the vault, offline OCR data, thumbnails and other plugins' caches stay. docs/TEMP_FILE_POLICY.md.
import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:pdf_nova/core/database/database.dart';
import 'package:pdf_nova/core/files/document_repository.dart';
import 'package:pdf_nova/core/files/temporary_file_manager.dart';

void main() {
  late Directory root;
  late PdfNovaDatabase db;
  late DocumentRepository repo;

  File make(String rel, {Duration age = const Duration(days: 400), int bytes = 10}) {
    final f = File(p.join(root.path, rel))..createSync(recursive: true);
    f.writeAsBytesSync(List.filled(bytes, 7));
    f.setLastModifiedSync(DateTime.now().subtract(age));
    return f;
  }

  setUp(() {
    root = Directory.systemTemp.createTempSync('pdfnova_purge');
    db = PdfNovaDatabase(NativeDatabase.memory());
    repo = DocumentRepository(db, rootOverride: root); // library AND temp folders under one root
  });
  tearDown(() async {
    await db.close();
    root.deleteSync(recursive: true);
  });

  test('Auto-purge deletes only old temporary files; Clear deletes all temporary files; user data always stays', () async {
    // User data, all very old.
    final src = File(p.join(Directory.systemTemp.createTempSync().path, 'Contract.txt'))..writeAsStringSync('signed contract');
    final doc = await repo.importFile(src, sourceType: SourceType.signed);
    final export = await repo.saveBytes('converted text'.codeUnits, 'Contract (converted).txt', sourceType: SourceType.converted);
    for (final f in [File(doc.path), File(export.path)]) {
      f.setLastModifiedSync(DateTime.now().subtract(const Duration(days: 400)));
    }
    final kept = [
      make('signatures/sig_1.png'), // saved signatures
      make('study_sets/biology.json'), // AI Study sets
      make('autofill_profile.json'), // form autofill profile
      make('certificates/me.p12'), // signing certificates
      make('vault/state.json'), // Vault Sync keys and state
      make('tessdata/eng.traineddata', bytes: 100), // offline OCR data
      make('thumbs/0123_abcd.png'), // thumbnails (Settings → Clear handles them separately)
      make('WebView/Default/HTTP Cache/data_0'), // another plugin's cache
      make('flutter_engine/shaders.bin'),
      make('CAPTION.jpg'), // looks like a camera capture, isn't one
      make('work_notes.txt'), // a sibling of a managed folder
      make('share_plus_backup/x.pdf'),
    ];
    // Temporary data: old and fresh.
    final old = [
      make('work/scans/page1.jpg', bytes: 100),
      make('work/cloud_dl/report.pdf', bytes: 50),
      make('incoming/shared.pdf'),
      make('file_picker/1727/invoice.pdf'),
      make('share_plus/Contract.pdf', bytes: 30), // the share plugin's copy of the last shared file
      make('CAP123456789.jpg'), // camera capture
      make('printing4711pdf'), // web page → PDF left by a failed conversion
    ];
    final fresh = [make('work/ocr_page.jpg', age: const Duration(hours: 2)), make('share_plus/now.pdf', age: const Duration(minutes: 5))];

    // Auto-purge: what bootstrap and the hourly resume sweep run when the setting is on.
    final freed = await repo.clearTemporaryFiles(olderThan: TemporaryFileManager.retention);
    expect(freed, 100 + 50 + 10 + 10 + 30 + 10 + 10);
    expect(old.where((f) => f.existsSync()), isEmpty);
    expect(fresh.every((f) => f.existsSync()), isTrue, reason: 'a task in progress keeps its inputs for 24 h');

    // Settings → Storage → Clear: every temporary file, whatever its age.
    await repo.clearTemporaryFiles();
    expect(fresh.where((f) => f.existsSync()), isEmpty);
    expect(await (await repo.tempFiles()).sizeBytes(), 0);

    // Never touched: documents (files and rows) and every other kind of user data.
    expect(File(doc.path).readAsStringSync(), 'signed contract');
    expect(File(export.path).existsSync(), isTrue);
    expect((await repo.byId(doc.id))?.path, doc.path);
    expect((await repo.byId(export.id))?.path, export.path);
    expect(kept.where((f) => !f.existsSync()).map((f) => p.relative(f.path, from: root.path)), isEmpty);
    expect(Directory(p.join(root.path, 'work')).existsSync(), isTrue, reason: 'managed roots stay, only their files go');
  });

  test('discarding intermediates never reaches a document, even through .. or the library path', () async {
    final src = File(p.join(Directory.systemTemp.createTempSync().path, 'Keep.txt'))..writeAsStringSync('keep');
    final doc = await repo.importFile(src);
    final scratch = make('work/copy.png');
    await repo.discardTemp([scratch.path, doc.path, p.join(root.path, 'work', '..', 'library', p.basename(doc.path)), null]);
    expect(scratch.existsSync(), isFalse);
    expect(File(doc.path).readAsStringSync(), 'keep');
  });
}

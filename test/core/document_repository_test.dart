import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pdf_nova/core/database/database.dart';
import 'package:pdf_nova/core/files/document_repository.dart';

void main() {
  late Directory tmp;
  late PdfNovaDatabase db;
  late DocumentRepository repo;

  setUp(() {
    tmp = Directory.systemTemp.createTempSync('pdf_nova_repo');
    db = PdfNovaDatabase(NativeDatabase.memory());
    repo = DocumentRepository(db, rootOverride: tmp);
  });
  tearDown(() async {
    await db.close();
    tmp.deleteSync(recursive: true);
  });

  File src(String name, String content) => File('${tmp.path}/$name')..writeAsStringSync(content);

  test('save safety: an invalid PDF or empty output fails and leaves no file behind', () async {
    final library = await repo.libraryDir();
    await expectLater(repo.saveBytes('not a pdf'.codeUnits, 'broken.pdf', sourceType: SourceType.converted), throwsA(anything));
    await expectLater(repo.saveBytes(const [], 'empty.pdf', sourceType: SourceType.converted), throwsA(anything));
    expect(library.listSync(), isEmpty, reason: 'no orphan or .part file in the library');
    expect(await db.select(db.documents).get(), isEmpty);
    final ok = await repo.saveBytes('fine'.codeUnits, 'notes.txt', sourceType: SourceType.converted);
    expect(File(ok.path).readAsStringSync(), 'fine');
    expect(mimeFor('Report.docx'), contains('wordprocessingml'), reason: 'Office results are typed, not octet-stream');
    expect(mimeFor('Sheet.xlsx'), contains('spreadsheetml'));
  });

  test('concurrent imports of the same name never share a destination or delete each other', () async {
    final results = await Future.wait([
      for (var i = 0; i < 6; i++) repo.importStream(Stream.value('content $i'.codeUnits), 'invoice.txt', dedupe: false),
    ]);
    final paths = results.map((d) => d.path).toSet();
    expect(paths.length, 6, reason: 'each import got its own file');
    for (var i = 0; i < 6; i++) {
      expect(File(results[i].path).readAsStringSync(), 'content $i', reason: 'no interleaved bytes');
    }
    final library = await repo.libraryDir();
    expect(library.listSync().where((e) => e.path.endsWith('.part')), isEmpty);
    // A dedupe hit drops its reserved placeholder instead of leaving an empty file behind.
    await repo.importStream(Stream.value('content 0'.codeUnits), 'invoice.txt');
    expect(library.listSync().length, 6);
  });

  test('sanitizeFileName blocks traversal, control and reserved characters', () {
    expect(DocumentRepository.sanitizeFileName('../../etc/passwd'), 'passwd');
    expect(DocumentRepository.sanitizeFileName(r'..\..\evil.pdf'), 'evil.pdf');
    expect(DocumentRepository.sanitizeFileName('a<b>c:d|e?.pdf'), 'a_b_c_d_e_.pdf');
    expect(DocumentRepository.sanitizeFileName('...hidden'), 'hidden');
    expect(DocumentRepository.sanitizeFileName(''), 'document');
    expect(DocumentRepository.sanitizeFileName('${'x' * 300}.pdf').length, 120);
  });

  test('import copies into the library, never touches the source, and de-duplicates identical bytes', () async {
    final a = src('notes.txt', 'hello');
    final d1 = await repo.importFile(a);
    expect(File(d1.path).existsSync(), isTrue);
    expect(d1.path, isNot(a.path));
    expect(a.readAsStringSync(), 'hello');
    expect(d1.mimeType, 'text/plain');

    final d2 = await repo.importFile(src('notes-again.txt', 'hello'));
    expect(d2.id, d1.id, reason: 'same content returns the existing document');

    final d3 = await repo.importFile(src('other.txt', 'different'));
    expect(d3.id, isNot(d1.id));
    expect((await repo.watch().first).length, 2);
  });

  test('duplicate makes a real copy; rename keeps extension and unique names', () async {
    final d = await repo.importFile(src('report.txt', 'x'));
    final copy = await repo.duplicate(d);
    expect(copy.id, isNot(d.id));
    expect(copy.displayName, 'report copy.txt');

    final renamed = await repo.rename(d, 'report copy');
    expect(renamed.displayName, 'report copy (2).txt', reason: 'name collision gets a suffix');
    expect(File(renamed.path).existsSync(), isTrue);

    // Audit 2026-11-21: Save in the Rename sheet without a change renamed it to "… (3)".
    final same = await repo.rename(renamed, 'report copy (2)');
    expect(same.path, renamed.path, reason: 'its own name is not a collision');
    expect(File(same.path).existsSync(), isTrue);
  });

  test('delete removes file and metadata (bookmarks cascade)', () async {
    final d = await repo.importFile(src('b.txt', 'y'));
    await repo.toggleBookmark(d.id, 3);
    await repo.delete(d);
    expect(File(d.path).existsSync(), isFalse);
    expect(await repo.byId(d.id), isNull);
    expect(await db.select(db.bookmarks).get(), isEmpty);
  });

  test('favorites filter and name sort', () async {
    final a = await repo.importFile(src('b.txt', '1'));
    await repo.importFile(src('a.txt', '2'));
    await repo.setFavorite(a.id, true);
    expect((await repo.watch(filter: DocFilter.favorites).first).map((d) => d.id), [a.id]);
    expect((await repo.watch(sort: DocSort.nameAz).first).map((d) => d.displayName), ['a.txt', 'b.txt']);
  });

  test('an import or save cut short by the app being killed leaves a .part file: removed at the next start', () async {
    // Round 23 QA: the write goes to "<name>.part" then is renamed; a kill in between left the .part in the library for
    // ever (up to the import cap: 512 MB). Documents and their files are never touched.
    final library = await repo.libraryDir();
    final kept = await repo.saveBytes('fine'.codeUnits, 'notes.txt', sourceType: SourceType.converted);
    File('${library.path}/report.pdf.part').writeAsBytesSync(List.filled(4096, 1));
    File('${library.path}/scan.jpg.part').writeAsBytesSync(List.filled(10, 1));
    // Audit 2026-11-21: also a Vault Sync replacement and an empty name placeholder no row points at; a file written
    // in the last minute (an import running while the app starts) is left alone.
    File('${library.path}/old.pdf.vault').writeAsBytesSync(List.filled(64, 1));
    File('${library.path}/reserved.pdf').createSync();
    expect(await repo.removeInterruptedWrites(), 0, reason: 'all just written');
    expect(await repo.removeInterruptedWrites(minAge: Duration.zero), 4);
    expect(library.listSync().map((f) => f.uri.pathSegments.last), ['notes.txt']);
    expect(File(kept.path).readAsStringSync(), 'fine');
  });
}

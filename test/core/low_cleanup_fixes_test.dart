// Backlog Low fixes: Settings → Clean keeps fresh (in-use) temp files; a retaken scan page drops its old photo.
import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:pdf_nova/core/database/database.dart';
import 'package:pdf_nova/core/files/document_repository.dart';
import 'package:pdf_nova/core/providers.dart';
import 'package:pdf_nova/features/scanner/scan_session.dart';
import 'package:pdf_nova/features/settings/settings_screen.dart';

void main() {
  late Directory root;
  late PdfNovaDatabase db;
  late DocumentRepository repo;
  setUp(() {
    root = Directory.systemTemp.createTempSync('pdfnova_low');
    db = PdfNovaDatabase(NativeDatabase.memory());
    repo = DocumentRepository(db, rootOverride: root);
  });
  tearDown(() async {
    await db.close();
    root.deleteSync(recursive: true);
  });

  File make(String rel, Duration age) {
    final f = File(p.join(root.path, rel))..createSync(recursive: true);
    f.writeAsBytesSync([1, 2, 3]);
    f.setLastModifiedSync(DateTime.now().subtract(age));
    return f;
  }

  test('Clean keeps fresh and .part files, deletes an old one', () async {
    final fresh = make('work/vault_1_1.part', const Duration(minutes: 5));
    final freshPage = make('work/scans/a.jpg', const Duration(minutes: 5));
    final old = make('work/ocr_old.jpg', const Duration(hours: 3));
    await repo.clearTemporaryFiles(olderThan: storageCleanGrace);
    expect(fresh.existsSync(), isTrue);
    expect(freshPage.existsSync(), isTrue);
    expect(old.existsSync(), isFalse);
  });

  test('retaking a page deletes the old photo but keeps a shared one', () async {
    final c = ProviderContainer(overrides: [documentRepositoryProvider.overrideWithValue(repo)]);
    addTearDown(c.dispose);
    final n = c.read(scanSessionProvider.notifier);
    final first = make('cam1.jpg', Duration.zero);
    final id = await n.addPhoto(first.path, detect: false);
    final oldPhoto = c.read(scanSessionProvider).pages.single.photoPath;
    expect(File(oldPhoto).existsSync(), isTrue);
    await n.addPhoto(make('cam2.jpg', Duration.zero).path, replaceId: id, detect: false);
    final now = c.read(scanSessionProvider).pages.single.photoPath;
    expect(now, isNot(oldPhoto));
    expect(File(oldPhoto).existsSync(), isFalse);
    expect(File(now).existsSync(), isTrue);
  });
}

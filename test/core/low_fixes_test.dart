// Low-severity audit fixes: DB indexes, oversize cloud download, Vault pull writing once per document.
import 'dart:async';
import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:pdf_nova/core/cloud/cloud_drives.dart';
import 'package:pdf_nova/core/cloud/dropbox_client.dart';
import 'package:pdf_nova/core/config/app_config.dart';
import 'package:pdf_nova/core/database/database.dart';
import 'package:pdf_nova/core/errors/pdf_nova_failure.dart';
import 'package:pdf_nova/core/files/document_repository.dart';
import 'package:pdf_nova/core/vault/vault_library.dart';

import 'cloud_clients_test.dart' show FakeApi, FakeAppAuth, MemStore, json, tmp;

Map<String, http.Response Function(http.Request)> dropboxAuth() => {
  'POST api.dropboxapi.com/oauth2/token': (r) => json({'access_token': 'AT1', 'refresh_token': 'RT', 'expires_in': 14400}),
  'POST api.dropboxapi.com/2/users/get_current_account': (r) => json({'email': 'ana@example.com'}),
};

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('DB has the lookup indexes after open', () async {
    final db = PdfNovaDatabase(NativeDatabase.memory());
    final names = <String>{};
    for (final t in ['documents', 'bookmarks']) {
      for (final r in await db.customSelect('PRAGMA index_list($t)').get()) {
        names.add(r.read<String>('name'));
      }
    }
    expect(names, containsAll(['idx_documents_content_hash', 'idx_documents_folder_id', 'idx_bookmarks_document_id']));
    await db.close();
  });

  test('cloud download over the import cap is refused up front and leaves no file', () async {
    final store = MemStore();
    await DropboxClient(store: store, appKey: 'K', client: FakeApi(dropboxAuth()).client, authorize: FakeAppAuth().call).connect();
    final c = DropboxClient(
      store: store,
      appKey: 'K',
      client: MockClient.streaming((r, _) async => http.StreamedResponse(const Stream.empty(), 200, contentLength: AppConfig.maxImportBytes + 1)),
    );
    final dir = await tmp();
    await expectLater(
      c.download(const CloudEntry(id: '/a.pdf', name: 'a.pdf'), dir),
      throwsA(isA<PdfNovaFailure>().having((e) => e.kind, 'kind', FailureKind.fileTooLarge)),
    );
    expect(dir.listSync(), isEmpty);
    await dir.delete(recursive: true);
  });

  test('Vault applyMeta writes all changed fields in one watcher emission', () async {
    final root = Directory.systemTemp.createTempSync('pdf_nova_vault');
    final db = PdfNovaDatabase(NativeDatabase.memory());
    final repo = DocumentRepository(db, rootOverride: root);
    final lib = RepositoryVaultLibrary(repo, db);
    final d = await repo.saveBytes(_pdf, 'a.pdf', sourceType: SourceType.imported);
    var emissions = 0;
    final sub = db.select(db.documents).watch().listen((_) => emissions++);
    await Future<void>.delayed(const Duration(milliseconds: 100));
    emissions = 0;
    final l = await lib.applyMeta(d.id, {'c': 'Work', 't': 'a,b', 'fav': true, 'f': 'Inbox'});
    await Future<void>.delayed(const Duration(milliseconds: 100));
    expect(l.category, 'Work');
    expect(l.tags, 'a,b');
    expect(l.favorite, isTrue);
    expect(l.folder, 'Inbox');
    expect(emissions, lessThanOrEqualTo(2)); // folder creation is not on documents; one document write
    await sub.cancel();
    await db.close();
    root.deleteSync(recursive: true);
  });
}

// Smallest valid PDF.
final _pdf = '%PDF-1.4\n1 0 obj<</Type/Catalog/Pages 2 0 R>>endobj\n2 0 obj<</Type/Pages/Kids[3 0 R]/Count 1>>endobj\n3 0 obj<</Type/Page/Parent 2 0 R/MediaBox[0 0 10 10]>>endobj\ntrailer<</Root 1 0 R>>\n%%EOF'.codeUnits;

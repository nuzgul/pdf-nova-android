// Document thumbnails (Files / Home rows), rendered by the host PDFium:
// - a row shows its first-page thumbnail as soon as it is rendered (round 6 fix: the cache's future waited for
//   itself and never completed, so a row stayed on the placeholder until it was rebuilt from scratch);
// - the disk cache stays bounded: a new version of a document replaces the old PNG, pre-round-6 names are removed,
//   other documents keep theirs.
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:pdf_nova/core/database/database.dart';
import 'package:pdf_nova/core/design_system/design_system.dart';
import 'package:pdf_nova/features/files/document_thumbnail.dart';
import 'package:pdfrx/pdfrx.dart';

void main() {
  late Directory cache, docs;
  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    Pdfrx.pdfiumModulePath = File('build/native_assets/windows/pdfium.dll').absolute.path;
    await pdfrxInitialize();
    cache = Directory.systemTemp.createTempSync('pdfnova_thumbs');
    docs = Directory.systemTemp.createTempSync('pdfnova_docs');
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(const MethodChannel('plugins.flutter.io/path_provider'), (_) async => cache.path);
  });

  // (Plain test first: the cache is a singleton whose render queue would otherwise belong to the widget test's fake clock.)
  test('a new version of a document replaces its thumbnail; legacy names go; other documents keep theirs', () async {
    // Not PDFs: the render itself fails fast, what matters here is the cache folder.
    final a = File('${docs.path}/a.pdf')..writeAsStringSync('version 2');
    final b = File('${docs.path}/b.pdf')..writeAsStringSync('other');
    String doc(File f) => sha1.convert(f.path.codeUnits).toString();
    final thumbs = Directory('${cache.path}/thumbs')..createSync(recursive: true);
    File png(String name) => File('${thumbs.path}/$name.png')..writeAsBytesSync([1]);
    final aOld = png('${doc(a)}_${'1' * 40}'); // a.pdf, an earlier version
    final bThumb = png('${doc(b)}_${'2' * 40}'); // b.pdf's current thumbnail
    final legacy = png('a' * 40); // pre-round-6 naming

    expect(await ThumbnailCache.instance.get(a.path, sizeBytes: 9, modified: DateTime(2026, 2, 1)).timeout(const Duration(seconds: 10)), isNull, reason: 'not a PDF: no thumbnail');
    expect(aOld.existsSync(), isFalse, reason: "a.pdf's old version is gone");
    expect(legacy.existsSync(), isFalse, reason: 'old-style names are removed');
    expect(bThumb.existsSync(), isTrue, reason: 'other documents keep theirs');
  });

  testWidgets('a document row shows its rendered first page (the cache future completes)', (t) async {
    final f = File('${docs.path}/report.pdf');
    await t.runAsync(() async => f.writeAsBytesSync(await (pw.Document()..addPage(pw.Page(build: (_) => pw.Text('Quarterly report')))).save()));
    final now = DateTime(2026, 10, 3);
    final doc = Document(
      id: 'd1',
      path: f.path,
      displayName: 'report.pdf',
      mimeType: 'application/pdf',
      sizeBytes: f.lengthSync(),
      createdAt: now,
      modifiedAt: now,
      favorite: false,
      tags: '',
      sourceType: 'imported',
      lastPage: 1,
      encrypted: false,
    );
    await t.pumpWidget(
      MaterialApp(
        theme: buildPdfNovaTheme(Brightness.light),
        home: Center(
          child: SizedBox(width: 60, height: 80, child: DocumentThumbnail(doc: doc)),
        ),
      ),
    );
    expect(find.byType(PdfNovaThumbPlaceholder), findsOneWidget, reason: 'placeholder while it renders');
    for (var i = 0; i < 100 && find.byType(Image).evaluate().isEmpty; i++) {
      await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 30)));
      await t.pump();
    }
    expect(find.byType(Image), findsOneWidget, reason: 'the same row now shows the thumbnail');
    expect(find.byType(PdfNovaThumbPlaceholder), findsNothing);
  });
}

// Cloud drive round trip in the real UI, with the real Dropbox client talking to an HTTP-level fake of Dropbox's API
// (same endpoints, headers and payloads as dropbox.com; no account needed):
//   browse → tap a PDF → downloaded, imported into the library, opened → document menu → Save to cloud drive →
//   folder → Save here → name exists → Keep both → uploaded; refresh lists it; disconnect revokes and forgets.
// The downloaded library file and the uploaded bytes are re-opened with Syncfusion (independent PDF reader).
import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:pdf_nova/core/cloud/cloud_client_base.dart';
import 'package:pdf_nova/core/cloud/cloud_drives.dart';
import 'package:pdf_nova/core/cloud/dropbox_client.dart';
import 'package:pdf_nova/core/providers.dart';
import 'package:pdf_nova/features/cloud/cloud_browser_screen.dart';
import 'package:pdf_nova/features/files/document_actions.dart';
import 'package:syncfusion_flutter_pdf/pdf.dart' as sf;

import 'screen_harness.dart';

class MemStore implements SecureStore {
  final m = <String, String>{};
  @override
  Future<String?> read(String key) async => m[key];
  @override
  Future<void> write(String key, String value) async => m[key] = value;
  @override
  Future<void> delete(String key) async => m.remove(key);
}

Uint8List makePdf(String text) {
  final doc = sf.PdfDocument();
  for (var i = 1; i <= 2; i++) {
    doc.pages.add().graphics.drawString('$text page $i', sf.PdfStandardFont(sf.PdfFontFamily.helvetica, 18), bounds: const Rect.fromLTWH(40, 40, 400, 40));
  }
  final bytes = Uint8List.fromList(doc.saveSync());
  doc.dispose();
  return bytes;
}

String pdfText(List<int> bytes) {
  final d = sf.PdfDocument(inputBytes: bytes);
  final text = sf.PdfTextExtractor(d).extractText();
  final pages = d.pages.count;
  d.dispose();
  return '$pages|$text';
}

Future<void> idle(WidgetTester t, [int rounds = 40, Finder? until]) async {
  if (until != null) {
    await pumpUntil(t, () => until.evaluate().isNotEmpty);
    return;
  }
  for (var i = 0; i < rounds; i++) {
    await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 10)));
    await t.pump(const Duration(milliseconds: 60));
  }
}

void main() {
  testWidgets('Dropbox: browse → import → open; document menu → Save to cloud drive → Keep both → refresh → disconnect', (t) async {
    await loadRealFonts();
    // The document menu's 44×52 thumbnail slot used to overflow the placeholder by 5 px (fixed 2026-10-07):
    // overflows are counted here and must stay at 0.
    final reportError = FlutterError.onError;
    var thumbOverflows = 0;
    FlutterError.onError = (d) => d.exceptionAsString().contains('RenderFlex overflowed') ? thumbOverflows++ : reportError?.call(d);
    final remotePdf = makePdf('Invoice 42');
    final uploads = <({Map<String, dynamic> arg, Uint8List body})>[];
    final files = <Map<String, Object?>>[
      {'.tag': 'folder', 'name': 'Invoices', 'path_display': '/Invoices', 'id': 'id:f'},
      {'.tag': 'file', 'name': 'a.pdf', 'path_display': '/a.pdf', 'id': 'id:a', 'size': remotePdf.length, 'server_modified': '2026-09-01T10:00:00Z'},
    ];
    final invoices = <Map<String, Object?>>[];
    var revoked = false;
    final api = MockClient((r) async {
      expect(r.headers['Authorization'], 'Bearer AT', reason: 'every Dropbox call is authorised with the stored grant');
      final key = '${r.method} ${r.url.host}${r.url.path}';
      final j = {'content-type': 'application/json'};
      switch (key) {
        case 'POST api.dropboxapi.com/2/files/list_folder':
          final path = (jsonDecode(r.body) as Map)['path'];
          return http.Response(jsonEncode({'entries': path == '/Invoices' ? invoices : files, 'cursor': 'c', 'has_more': false}), 200, headers: j);
        case 'POST content.dropboxapi.com/2/files/download':
          expect(jsonDecode(r.headers['Dropbox-API-Arg']!), {'path': '/a.pdf'});
          return http.Response.bytes(remotePdf, 200, headers: {'content-type': 'application/octet-stream', 'content-length': '${remotePdf.length}'});
        case 'POST content.dropboxapi.com/2/files/upload':
          final arg = (jsonDecode(r.headers['Dropbox-API-Arg']!) as Map).cast<String, dynamic>();
          final name = (arg['path'] as String).split('/').last;
          final exists = invoices.any((e) => e['name'] == name);
          if (exists && arg['mode'] == 'add' && arg['autorename'] != true) return http.Response(jsonEncode({'error_summary': 'path/conflict/file/..'}), 409, headers: j);
          final stored = exists ? name.replaceFirst('.pdf', ' (1).pdf') : name;
          uploads.add((arg: arg, body: r.bodyBytes));
          final meta = {'.tag': 'file', 'name': stored, 'path_display': '/Invoices/$stored', 'id': 'id:$stored', 'size': r.bodyBytes.length, 'server_modified': '2026-10-03T10:00:00Z'};
          invoices.add(meta);
          return http.Response(jsonEncode(meta), 200, headers: j);
        case 'POST api.dropboxapi.com/2/auth/token/revoke':
          revoked = true;
          return http.Response('null', 200, headers: j);
      }
      return http.Response('no route $key', 500);
    });
    final store = MemStore()..m['cloud.dropbox'] = jsonEncode(OAuthTokens(access: 'AT', refresh: 'RT', expiresAt: DateTime.now().add(const Duration(hours: 3)), account: 'ana@example.com').toJson());
    final dropbox = DropboxClient(store: store, appKey: 'APPKEY', client: api);

    // getTemporaryDirectory() for the download.
    final tmp = Directory.systemTemp.createTempSync('cloud_flow');
    // A thumbnail render still in flight at the end can hold a file open on Windows: cleanup is best effort.
    addTearDown(() {
      try {
        tmp.deleteSync(recursive: true);
      } on FileSystemException catch (_) {}
    });
    t.binding.defaultBinaryMessenger.setMockMethodCallHandler(const MethodChannel('plugins.flutter.io/path_provider'), (call) async => tmp.path);
    addTearDown(() => t.binding.defaultBinaryMessenger.setMockMethodCallHandler(const MethodChannel('plugins.flutter.io/path_provider'), null));

    final router = GoRouter(
      routes: [
        GoRoute(
          path: '/',
          builder: (context, _) => Consumer(
            builder: (context, ref, _) => Scaffold(
              body: Column(
                children: [
                  TextButton(onPressed: () => context.push('/cloud/browse?drive=dropbox'), child: const Text('browse')),
                  TextButton(
                    onPressed: () async {
                      final doc = (await ref.read(documentRepositoryProvider).watch().first).first;
                      if (context.mounted) await showDocumentActions(context, ref, doc);
                    },
                    child: const Text('menu'),
                  ),
                ],
              ),
            ),
          ),
        ),
        GoRoute(
          path: '/cloud/browse',
          builder: (_, s) => CloudBrowserScreen(drive: CloudDrive.dropbox, pickFolder: s.uri.queryParameters['pick'] == '1'),
        ),
        GoRoute(
          path: '/viewer',
          builder: (_, s) => Scaffold(body: Text('viewer ${s.uri.queryParameters['doc']}')),
        ),
      ],
    );
    await pumpScreen(
      t,
      Router.withConfig(config: router),
      size: const Size(412, 1500), // the whole document menu fits
      premium: true,
      overrides: [
        cloudClientsProvider.overrideWithValue({CloudDrive.dropbox: dropbox}),
      ],
    );
    final container = ProviderScope.containerOf(t.element(find.text('browse')));
    container.read(cloudLinksProvider); // the app reads it at start (Files / Settings); restoring is async
    await idle(t, 10);
    expect(container.read(cloudLinksProvider)[CloudDrive.dropbox]!.phase, CloudPhase.connected, reason: 'grant restored from secure storage');

    // 1. Browse → tap a.pdf → download + import + open.
    await t.tap(find.text('browse'));
    await idle(t, 40, find.text('a.pdf'));
    await t.pump(const Duration(seconds: 1));
    expect(find.text('Invoices'), findsWidgets);
    await t.tap(find.text('a.pdf'));
    await idle(t, 80, find.textContaining('viewer '));
    expect(find.textContaining('viewer '), findsOneWidget, reason: 'the imported document opens');
    final docs = await t.runAsync(() => container.read(documentRepositoryProvider).watch().first);
    expect(docs!.map((d) => d.displayName), ['a.pdf']);
    final local = (await t.runAsync(() => File(docs.single.path).readAsBytes()))!;
    expect(local, remotePdf, reason: 'library file = the drive file, byte for byte');
    expect(pdfText(local), allOf(startsWith('2|'), contains('Invoice 42 page 2')));

    // 2. Back home → document menu → Save to cloud drive → Invoices → Save here.
    router.go('/');
    await idle(t, 10);
    await t.pump(const Duration(seconds: 6)); // the "added to your library" snack bar goes away
    await idle(t, 10);
    invoices.add({'.tag': 'file', 'name': 'a.pdf', 'path_display': '/Invoices/a.pdf', 'id': 'id:old', 'size': 10, 'server_modified': '2026-01-01T00:00:00Z'});
    await t.tap(find.text('menu'));
    await idle(t, 20, find.text('Save to cloud drive'));
    await t.pump(const Duration(seconds: 1)); // the sheet finishes sliding in
    await t.tap(find.text('Save to cloud drive'));
    await idle(t, 40, find.text('Invoices'));
    await t.pump(const Duration(seconds: 1));
    await t.tap(find.text('Invoices').last);
    await idle(t, 40, find.text('a.pdf'));
    await t.tap(find.byKey(const Key('cloudSaveHere')));
    // 3. The name exists → Keep both.
    await idle(t, 60, find.text('Keep both'));
    await t.pump(const Duration(seconds: 1));
    expect(find.text('“a.pdf” already exists'), findsOneWidget);
    await t.tap(find.text('Keep both'));
    await idle(t, 60, find.textContaining('Saved to Dropbox'));
    expect(find.textContaining('Saved to Dropbox'), findsOneWidget);
    expect(uploads, hasLength(1));
    expect(uploads.single.arg, {'path': '/Invoices/a.pdf', 'mode': 'add', 'autorename': true, 'mute': false});
    expect(uploads.single.body, local, reason: 'the uploaded bytes are the library document');
    expect(pdfText(uploads.single.body), contains('Invoice 42 page 1'));
    expect(invoices.map((e) => e['name']), ['a.pdf', 'a (1).pdf']);

    // 4. Refresh: the browser lists the new file.
    await t.tap(find.text('browse'));
    await idle(t, 40, find.text('Invoices'));
    await t.pump(const Duration(seconds: 1));
    await t.tap(find.text('Invoices').last);
    await idle(t, 40, find.text('a (1).pdf'));
    expect(find.text('a (1).pdf'), findsOneWidget);
    router.go('/');
    await idle(t, 10);

    // 5. Disconnect: revoked at Dropbox, the grant is gone from secure storage, local files stay.
    await t.runAsync(() => container.read(cloudLinksProvider.notifier).disconnect(CloudDrive.dropbox));
    expect(revoked, isTrue);
    expect(store.m, isEmpty);
    expect(container.read(cloudLinksProvider)[CloudDrive.dropbox]!.phase, CloudPhase.disconnected);
    expect(await t.runAsync(() => File(docs.single.path).exists()), isTrue);
    await closeScreen(t);
    FlutterError.onError = reportError;
    expect(thumbOverflows, 0, reason: 'the document menu thumbnail placeholder must not overflow');
  });
}

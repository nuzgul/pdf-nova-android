import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:pdf_nova/core/design_system/design_system.dart';
import 'package:pdf_nova/core/files/document_repository.dart';
import 'package:pdf_nova/core/security/certificates.dart';
import 'package:pdf_nova/core/settings/app_settings.dart';
import 'package:pdf_nova/core/vault/vault_library.dart';
import 'package:pdf_nova/core/vault/vault_sync.dart';
import 'package:pdf_nova/features/conversion/web_office_screens.dart';
import 'package:pdf_nova/features/home/search_screen.dart';
import 'package:pdf_nova/features/settings/settings_screen.dart';
import 'package:pdf_nova/features/settings/vault_screen.dart';
import 'package:pdf_nova/features/sign/certificate_screens.dart';
import 'package:pdf_nova/features/tools/tool_scaffold.dart';
import 'package:pdf_nova/features/tools/tools_screen.dart';
import 'package:pdf_nova/features/tools/workspace_ui.dart';
import 'package:pdf_nova/l10n/generated/app_localizations.dart';

import '../core/vault_sync_test.dart' show MemoryLibrary, XorWrapper;
import 'screen_harness.dart';

/// A screen with one button that opens a modifying tool (unsaved edits from the start).
class _Launcher extends StatelessWidget {
  const _Launcher({this.runs});
  final List<int>? runs;
  @override
  Widget build(BuildContext context) => Scaffold(
    body: Center(
      child: ElevatedButton(
        onPressed: () => Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) => ToolScaffold(
              toolId: 'watermark',
              title: 'Watermark',
              actionLabel: 'Apply',
              unsavedChanges: true,
              consumesCredit: false,
              body: const Center(child: Text('tool body')),
              run: (progress) async {
                runs?.add(1);
                return const ToolOutput([
                  ToolResultFile(name: 'out.txt', sourceType: SourceType.edited, bytes: [104, 105]),
                ]);
              },
            ),
          ),
        ),
        child: const Text('open tool'),
      ),
    ),
  );
}

/// Lets real I/O (files, the in-memory database) and frames progress together.
Future<void> idle(WidgetTester t, [int rounds = 25, Finder? until]) async {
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
  testWidgets('Tools list: one white card per tool with coloured icon, badge, description and an (i) for the info sheet', (t) async {
    await pumpScreen(t, const ToolsScreen(), size: const Size(412, 2400));
    expect(find.byType(PdfNovaToolRow), findsWidgets);
    expect(find.text('CREATE & CAPTURE'), findsNothing, reason: 'category headers are titles, not caps');
    expect(find.textContaining('TOOLS'), findsWidgets, reason: 'tool count per category');
    final info = find.byIcon(Icons.info_outline_rounded);
    expect(info, findsWidgets);
    final reader = find.ancestor(of: find.text('PDF Reader'), matching: find.byType(PdfNovaToolRow)).first;
    await t.ensureVisible(reader);
    await t.tap(find.descendant(of: reader, matching: info));
    await t.pump(const Duration(milliseconds: 400));
    expect(find.textContaining('smooth zoom'), findsOneWidget, reason: 'the Reader info sheet');
    await closeScreen(t);
  });

  testWidgets('Settings rows: title and value on top, description across the card below; real vault / certificate states', (t) async {
    await pumpScreen(t, const SettingsScreen(), size: const Size(412, 6000));
    // Round 8 #20 shortened the description to one line, so its own width says nothing: the room it is laid out in
    // (the whole card width under the title, not the space beside the switch) is what this checks.
    final description = find.text('Clears temporary files after 24 hours');
    final purge = t.getRect(description);
    final title = find.textContaining('Auto-purge temporary'); // may break after the 2nd word at this width
    final row = t.getRect(find.ancestor(of: title, matching: find.byType(StitchRow)));
    final room = t.renderObject<RenderBox>(find.descendant(of: description, matching: find.byType(RichText))).constraints.maxWidth;
    expect(room, greaterThan(row.width * .7), reason: 'description laid out across almost the whole card width');
    expect(purge.top, greaterThan(t.getRect(title).bottom - 1), reason: 'below the title row');
    expect(find.descendant(of: find.byKey(const Key('vaultRow')), matching: find.text('Off')), findsOneWidget);
    expect(find.descendant(of: find.byKey(const Key('certRow')), matching: find.text('Not set up')), findsOneWidget);
    expect(find.textContaining('Not available yet'), findsNothing);
    await closeScreen(t);
  });

  testWidgets('Unsaved changes: Cancel stays, Discard leaves without saving, Save & Continue saves then leaves', (t) async {
    final runs = <int>[];
    final db = await pumpScreen(t, _Launcher(runs: runs), premium: true);
    Future<void> openAndBack() async {
      await t.tap(find.text('open tool'));
      await idle(t, 40, find.text('tool body'));
      expect(find.text('tool body'), findsOneWidget);
      await t.state<NavigatorState>(find.byType(Navigator).first).maybePop();
      await pumpUntil(t, () => find.text('Unsaved changes').evaluate().isNotEmpty);
      await idle(t, 8);
      expect(find.text('Unsaved changes'), findsOneWidget);
      expect(find.text('Save & Continue'), findsOneWidget);
      expect(find.text('Discard Changes'), findsOneWidget);
    }

    await openAndBack();
    await t.tap(find.text('Cancel'));
    await idle(t, 8);
    expect(find.text('tool body'), findsOneWidget, reason: 'Cancel: still in the tool');

    await t.state<NavigatorState>(find.byType(Navigator).first).maybePop();
    await pumpUntil(t, () => find.text('Unsaved changes').evaluate().isNotEmpty);
    await idle(t, 8);
    expect(find.text('Unsaved changes'), findsOneWidget);
    await t.tap(find.text('Discard Changes'));
    for (var i = 0; i < 40 && find.text('tool body').evaluate().isNotEmpty; i++) {
      await idle(t, 1);
    }
    expect(find.text('open tool'), findsOneWidget, reason: 'Discard: back, nothing saved');
    expect(runs, isEmpty);

    await openAndBack();
    await t.tap(find.text('Save & Continue'));
    await idle(t, 300, find.text('open tool')); // the save runs real I/O: slow when the whole suite runs in parallel
    expect(runs, [1]);
    expect(find.text('open tool'), findsOneWidget, reason: 'saved, then continued (left the tool)');
    expect(find.text('Saved successfully'), findsWidgets);
    final docs = await t.runAsync(() => db.select(db.documents).get());
    expect(docs!.single.displayName, 'out.txt');
    await closeScreen(t);
  });

  testWidgets('After a successful save: "Saved successfully" with Share and View file, anchored above Done', (t) async {
    await pumpScreen(t, const _Launcher(), premium: true);
    await t.tap(find.text('open tool'));
    await idle(t, 8);
    await t.tap(find.text('Apply'));
    await pumpUntil(t, () => find.byType(SavedActionsPopup).evaluate().isNotEmpty);
    await idle(t);
    expect(find.byType(SavedActionsPopup), findsOneWidget);
    expect(find.text('Saved successfully'), findsWidgets);
    expect(find.text('Share'), findsOneWidget);
    expect(find.text('View file'), findsOneWidget);
    expect(t.getRect(find.byType(SavedActionsPopup)).bottom, lessThanOrEqualTo(t.getRect(find.text('Done')).top));
    await closeScreen(t);
  });

  testWidgets('Search history: submitted searches are remembered locally, can be searched again, removed and cleared', (t) async {
    final db = await pumpScreen(t, const SearchScreen());
    await t.enterText(find.byType(TextField), 'invoice');
    await t.testTextInput.receiveAction(TextInputAction.search);
    await t.pump(const Duration(milliseconds: 300));
    await t.enterText(find.byType(TextField), 'merge');
    await t.testTextInput.receiveAction(TextInputAction.search);
    await t.pump(const Duration(milliseconds: 300));
    await t.enterText(find.byType(TextField), '');
    await t.pump(const Duration(milliseconds: 300));
    expect(find.text('RECENT SEARCHES'), findsOneWidget);
    expect(find.text('merge'), findsOneWidget);
    expect(find.text('invoice'), findsOneWidget);
    expect(t.getRect(find.text('merge')).top, lessThan(t.getRect(find.text('invoice')).top), reason: 'newest first');
    final stored = await t.runAsync(() => SettingsRepository(db).readValue('searchHistory'));
    expect(stored, contains('merge'));
    await t.tap(find.byTooltip('Remove invoice from history'));
    await t.pump(const Duration(milliseconds: 100));
    expect(find.text('invoice'), findsNothing);
    await t.tap(find.text('merge'));
    await t.pump(const Duration(milliseconds: 400));
    expect(find.widgetWithText(TextField, 'merge'), findsOneWidget, reason: 'tap: searches again');
    await t.enterText(find.byType(TextField), '');
    await t.pump(const Duration(milliseconds: 300));
    await t.tap(find.byKey(const Key('clearSearchHistory')));
    await t.pump(const Duration(milliseconds: 100));
    expect(find.text('RECENT SEARCHES'), findsNothing);
    await closeScreen(t);
  });

  testWidgets('Horizontal rows: a right arrow while more is to the right, a left arrow after scrolling, none at the ends', (t) async {
    await t.pumpWidget(
      MaterialApp(
        theme: buildPdfNovaTheme(Brightness.light),
        home: Scaffold(
          body: Center(
            child: SizedBox(
              width: 360,
              child: PdfNovaHScroll(children: [for (var i = 0; i < 20; i++) Chip(label: Text('Option $i'))]),
            ),
          ),
        ),
      ),
    );
    await t.pump(const Duration(milliseconds: 600));
    double opacity(String key) => t.widget<AnimatedOpacity>(find.descendant(of: find.byKey(ValueKey(key)), matching: find.byType(AnimatedOpacity))).opacity;
    expect(opacity('hscroll-forward'), 1);
    expect(opacity('hscroll-back'), 0);
    await t.tap(find.byKey(const ValueKey('hscroll-forward')));
    await t.pumpAndSettle();
    expect(opacity('hscroll-back'), 1);
    await t.drag(find.byType(SingleChildScrollView), const Offset(-5000, 0));
    await t.pumpAndSettle();
    expect(opacity('hscroll-forward'), 0, reason: 'at the end');
  });

  testWidgets('"More options below": shown while settings continue below the screen, gone once the user scrolls', (t) async {
    Widget page(int items) => MaterialApp(
      theme: buildPdfNovaTheme(Brightness.light),
      localizationsDelegates: const [AppLocalizations.delegate],
      home: Scaffold(
        body: MoreBelowHint(
          child: ListView(children: [for (var i = 0; i < items; i++) SizedBox(height: 100, child: Text('row $i'))]),
        ),
      ),
    );
    await t.pumpWidget(page(30));
    await t.pump(const Duration(milliseconds: 100));
    await t.pump(const Duration(milliseconds: 300));
    expect(find.text('More options below'), findsOneWidget);
    await t.drag(find.byType(ListView), const Offset(0, -300));
    await t.pump(const Duration(milliseconds: 400));
    await t.pump(const Duration(milliseconds: 800));
    expect(find.text('More options below'), findsNothing);

    await t.pumpWidget(page(2));
    await t.pump(const Duration(milliseconds: 300));
    final hint = find.text('More options below');
    if (hint.evaluate().isNotEmpty) {
      expect(
        t.widget<AnimatedOpacity>(find.ancestor(of: hint, matching: find.byType(AnimatedOpacity)).first).opacity,
        0,
        reason: 'everything fits',
      );
    }
  });

  testWidgets('Web page to PDF: a clearly labelled "Live Preview" action, no clipboard icon', (t) async {
    await pumpScreen(t, const WebToPdfScreen(), size: const Size(412, 1600));
    expect(find.widgetWithText(FilledButton, 'Live Preview'), findsOneWidget);
    expect(find.byIcon(Icons.content_paste_rounded), findsNothing);
    await closeScreen(t);
  });

  testWidgets('Vault Sync screen: create a vault, the code must be saved before continuing; status from the server', (t) async {
    final calls = <String>[];
    final client = MockClient((r) async {
      calls.add('${r.method} ${r.url.path}');
      final json = {'content-type': 'application/json'};
      return switch (r.url.path) {
        '/v1/vault/create' => http.Response(jsonEncode({'device_id': 'dev-1', 'token': 'token-token-token-token-1'}), 200, headers: json),
        '/v1/vault/changes' => http.Response(jsonEncode({'items': [], 'cursor': 0, 'more': false}), 200, headers: json),
        '/v1/vault/status' => http.Response(jsonEncode({'seq': 0, 'bytes': 0, 'max_bytes': 1073741824, 'items': 0, 'device_id': 'dev-1'}), 200, headers: json),
        '/v1/vault/devices' => http.Response(
          jsonEncode({
            'devices': [
              {'id': 'dev-1', 'name': 'My phone', 'created_at': 0, 'last_seen': 0, 'current': true},
            ],
          }),
          200,
          headers: json,
        ),
        _ => http.Response('{}', 404, headers: json),
      };
    });
    final tmp = Directory.systemTemp.createTempSync('vault_ui');
    addTearDown(() => tmp.deleteSync(recursive: true));
    final vault = VaultSync(dir: Directory('${tmp.path}/state'), library: MemoryLibrary(tmp), wrapper: XorWrapper(), baseUrl: 'https://vault.test', client: client);
    await pumpScreen(t, const VaultScreen(), size: const Size(412, 2400), overrides: [vaultSyncProvider.overrideWithValue(vault)]);
    expect(find.text('Off'), findsOneWidget);
    await t.tap(find.byKey(const Key('vaultCreate')));
    await idle(t, 100, find.byKey(const Key('vaultCode')));
    await idle(t, 8); // the sheet finishes sliding in
    expect(find.byKey(const Key('vaultCode')), findsOneWidget);
    final done = find.widgetWithText(PdfNovaPrimaryButton, 'Done');
    expect(t.widget<PdfNovaPrimaryButton>(done).onPressed, isNull, reason: 'the code must be saved first');
    await t.ensureVisible(find.text('I saved my vault code'));
    await t.pump();
    await t.tap(find.text('I saved my vault code'));
    await t.pump();
    expect(t.widget<PdfNovaPrimaryButton>(done).onPressed, isNotNull);
    await t.tap(done);
    await idle(t, 150, find.text('This device'));
    await idle(t, 150, find.text('Up to date'));
    expect(calls, contains('POST /v1/vault/create'));
    expect(calls, contains('GET /v1/vault/changes'));
    expect(find.text('Up to date'), findsOneWidget, reason: 'only after a finished sync');
    expect(find.text('This device'), findsOneWidget);
    vault.status.value = const VaultStatus(VaultPhase.offline, pending: 2);
    await t.pump();
    expect(find.text('Offline'), findsOneWidget);
    expect(find.text('2 changes waiting to upload'), findsOneWidget);
    vault.status.value = VaultStatus(VaultPhase.idle, lastSync: DateTime.now(), skipped: 3);
    await t.pump();
    expect(find.text('3 synced documents can’t be opened on this device: they are skipped until they change'), findsOneWidget);
    await closeScreen(t);
    vault.dispose();
  });

  testWidgets('Certificates: only imported certificates are counted and listed', (t) async {
    final tmp = Directory.systemTemp.createTempSync('certs_ui');
    addTearDown(() => tmp.deleteSync(recursive: true));
    final store = CertificateStore(tmp, null);
    await t.runAsync(() => store.import(Uint8List.fromList(File('test/fixtures/test_signer_legacy.p12').readAsBytesSync()), 'me.p12', 'nova1234'));
    await pumpScreen(t, const CertificatesScreen(), size: const Size(412, 1600), overrides: [certificateStoreProvider.overrideWithValue(store)]);
    await pumpUntil(t, () => find.textContaining(RegExp(r'^PDF NOVA\sTest\sSigner$')).evaluate().isNotEmpty);
    await idle(t);
    expect(find.textContaining(RegExp(r'^PDF NOVA\sTest\sSigner$')), findsOneWidget); // the title may break after its 2nd word
    await closeScreen(t);
  });
}

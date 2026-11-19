// Round 8 #5: Done on a tool's result starts the SAME tool again with a fresh session (as the Tools grid opens it:
// document tools ask for a document first) in place of the finished screen, instead of going back to Home.
import 'dart:io';

import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:pdf_nova/core/ads/ad_provider.dart';
import 'package:pdf_nova/core/ads/consent_service.dart';
import 'package:pdf_nova/core/database/database.dart';
import 'package:pdf_nova/core/design_system/design_system.dart';
import 'package:pdf_nova/core/files/document_repository.dart';
import 'package:pdf_nova/core/providers.dart';
import 'package:pdf_nova/features/tools/tool_scaffold.dart';
import 'screen_harness.dart';
import 'package:pdf_nova/l10n/generated/app_localizations.dart';

class _Consent extends ConsentService {
  @override
  bool get canRequestAds => true;
  @override
  Future<void> gatherAndInitialize() async {}
}

/// A real registry tool id on its real route; the body shows which document it got and holds user input.
Widget _tool(String id, GoRouterState s) => ToolScaffold(
  toolId: id,
  title: 'Tool',
  actionLabel: 'Export',
  body: Column(
    children: [
      Text('doc:${s.uri.queryParameters['doc'] ?? '-'}'),
      const TextField(key: Key('userInput')),
    ],
  ),
  run: (p) async => const ToolOutput([
    ToolResultFile(name: 'out.txt', sourceType: SourceType.converted, bytes: [104, 105]),
  ]),
);

Future<(GoRouter, PdfNovaDatabase)> _pump(WidgetTester t, String location) async {
  final dir = Directory.systemTemp.createTempSync('pdf_nova_restart');
  addTearDown(() => dir.deleteSync(recursive: true));
  final db = PdfNovaDatabase(NativeDatabase.memory());
  final router = GoRouter(
    initialLocation: '/home',
    routes: [
      GoRoute(
        path: '/home',
        builder: (_, _) => const Scaffold(body: Text('HOME')),
      ),
      GoRoute(path: '/text-to-pdf', builder: (_, s) => _tool('text_to_pdf', s)),
      GoRoute(path: '/compress', builder: (_, s) => _tool('compress', s)),
    ],
  );
  await t.pumpWidget(
    ProviderScope(
      overrides: [
        databaseProvider.overrideWithValue(db),
        documentRepositoryProvider.overrideWithValue(DocumentRepository(db, rootOverride: dir)),
        adProviderProvider.overrideWithValue(TestAdProvider()),
        consentServiceProvider.overrideWithValue(_Consent()),
        isPremiumProvider.overrideWithValue(true),
      ],
      child: MaterialApp.router(
        routerConfig: router,
        theme: buildPdfNovaTheme(Brightness.light),
        localizationsDelegates: const [AppLocalizations.delegate, GlobalMaterialLocalizations.delegate, GlobalWidgetsLocalizations.delegate, GlobalCupertinoLocalizations.delegate],
        supportedLocales: AppLocalizations.supportedLocales,
      ),
    ),
  );
  router.push(location);
  await _settle(t);
  return (router, db);
}

/// Real async work (drift, file IO) runs outside fake time: pump until the screen stops changing.
Future<void> _settle(WidgetTester t) async {
  String snapshot() => find.byType(Text).evaluate().map((e) => (e.widget as Text).data).join('|');
  var last = '', stable = 0;
  for (var i = 0; i < 120 && stable < 5; i++) {
    await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 40)));
    await t.pump(const Duration(milliseconds: 50));
    final now = snapshot();
    stable = now == last && find.byType(PdfNovaProgressView).evaluate().isEmpty ? stable + 1 : 0;
    last = now;
  }
}

/// Types into the tool, runs it, and returns the finished session's state.
Future<ToolScaffoldState> _runToSuccess(WidgetTester t) async {
  await t.enterText(find.byKey(const Key('userInput')), 'first session');
  await t.tap(find.text('Export'));
  await _settle(t);
  await pumpUntil(t, () => find.text('Done!').evaluate().isNotEmpty);
  expect(find.text('Done!'), findsOneWidget);
  return t.state<ToolScaffoldState>(find.byType(ToolScaffold));
}

Future<void> _tapDone(WidgetTester t) async {
  await t.ensureVisible(find.text('Done'));
  await t.tap(find.text('Done'));
  await _settle(t);
}

Future<void> _end(WidgetTester t, PdfNovaDatabase db) async {
  await t.pumpWidget(const SizedBox());
  await t.pump(Duration.zero);
  await t.runAsync(db.close);
}

void main() {
  testWidgets('Done lands on a fresh session of the same tool, not Home; Back then leads Home', (t) async {
    final (router, db) = await _pump(t, '/text-to-pdf');
    final finished = await _runToSuccess(t);

    await _tapDone(t);
    expect(find.text('HOME'), findsNothing);
    expect(find.text('Done!'), findsNothing);
    await pumpUntil(t, () => find.text('Export').evaluate().isNotEmpty);
    expect(find.text('Export'), findsOneWidget); // configure step again
    expect(t.state<ToolScaffoldState>(find.byType(ToolScaffold)), isNot(same(finished)));
    expect(t.widget<EditableText>(find.descendant(of: find.byKey(const Key('userInput')), matching: find.byType(EditableText))).controller.text, isEmpty);
    expect(find.text('first session'), findsNothing);
    expect(router.state.uri.path, '/text-to-pdf');

    // The finished screen was replaced, not stacked: one Back is Home.
    router.pop();
    await _settle(t);
    await pumpUntil(t, () => find.text('HOME').evaluate().isNotEmpty);
    expect(find.text('HOME'), findsOneWidget);
    expect(find.byType(ToolScaffold), findsNothing);
    expect(router.canPop(), isFalse);
    await _end(t, db);
  });

  testWidgets('a document tool asks for a document first, then opens fresh on the picked one', (t) async {
    final (router, db) = await _pump(t, '/compress?doc=first');
    await t.runAsync(
      () => db
          .into(db.documents)
          .insert(DocumentsCompanion.insert(id: 'second', path: '/nowhere/Second.pdf', displayName: 'Second.pdf', createdAt: DateTime(2026), modifiedAt: DateTime(2026), encrypted: const Value(true))),
    );
    await pumpUntil(t, () => find.text('doc:first').evaluate().isNotEmpty);
    expect(find.text('doc:first'), findsOneWidget);
    await _runToSuccess(t);

    await _tapDone(t);
    await pumpUntil(t, () => find.text('Choose a document').evaluate().isNotEmpty);
    expect(find.text('Choose a document'), findsOneWidget);
    await t.tap(find.text('Second.pdf'));
    await _settle(t);
    await pumpUntil(t, () => find.text('doc:second').evaluate().isNotEmpty);
    expect(find.text('doc:second'), findsOneWidget);
    expect(find.text('Done!'), findsNothing);
    expect(find.text('first session'), findsNothing);

    router.pop();
    await _settle(t);
    await pumpUntil(t, () => find.text('HOME').evaluate().isNotEmpty);
    expect(find.text('HOME'), findsOneWidget);
    expect(router.canPop(), isFalse);
    await _end(t, db);
  });

  testWidgets('no document picked: Done leaves the tool (like closing the picker from the Tools grid)', (t) async {
    final (router, db) = await _pump(t, '/compress?doc=first');
    await _runToSuccess(t);

    await _tapDone(t);
    await pumpUntil(t, () => find.text('Choose a document').evaluate().isNotEmpty);
    expect(find.text('Choose a document'), findsOneWidget);
    await t.tapAt(const Offset(10, 10)); // outside the sheet
    await _settle(t);
    await pumpUntil(t, () => find.text('HOME').evaluate().isNotEmpty);
    expect(find.text('HOME'), findsOneWidget);
    expect(find.byType(ToolScaffold), findsNothing);
    expect(router.canPop(), isFalse);
    await _end(t, db);
  });
}

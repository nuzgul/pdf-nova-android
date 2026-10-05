// Every tool runs in ToolScaffold (configure -> progress -> success / error). Item 24: no eternal spinner. Real page
// progress is shown; Cancel returns to the tool at once even when the engine call never checks for it; a run that
// reports nothing for too long stops with a clear message; nothing is saved by a cancelled or stopped run; the
// user's input survives every outcome.
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pdf_nova/core/database/database.dart';
import 'package:pdf_nova/core/files/document_repository.dart';
import 'package:pdf_nova/core/settings/app_settings.dart';
import 'package:pdf_nova/features/tools/tool_scaffold.dart';

import '../widget/screen_harness.dart';

void main() {
  late PdfNovaDatabase db;
  late Completer<void> release;
  var saved = 0;

  Future<void> pumpTool(WidgetTester t, Future<ToolOutput> Function(ToolProgress p) run) async {
    db = await pumpScreen(
      t,
      ToolScaffold(
        toolId: 'compress',
        title: 'Compress PDF',
        actionLabel: 'Run tool',
        body: const TextField(key: Key('userInput')),
        run: run,
      ),
      premium: true, // no credit gate in these tests
      settings: const AppSettings(onboardingDone: true, saveTarget: SaveTarget.appOnly), // no Android MediaStore on the host
    );
    await t.enterText(find.byKey(const Key('userInput')), 'my settings');
  }

  Future<int> libraryCount(WidgetTester t) async => (await t.runAsync(() => db.select(db.documents).get()))!.length;

  setUp(() {
    release = Completer<void>();
    saved = 0;
  });
  tearDown(() => ToolScaffold.stallLimit = const Duration(minutes: 10));

  testWidgets('real page progress, then the result is saved and the success screen shows', (t) async {
    await pumpTool(t, (p) async {
      for (var i = 1; i <= 5; i++) {
        p.report(i, 5);
        if (i == 2) await release.future;
      }
      saved++;
      return const ToolOutput([
        ToolResultFile(name: 'out.txt', sourceType: SourceType.converted, bytes: [104, 105]),
      ]);
    });
    await t.tap(find.text('Run tool'));
    await t.pump();
    expect(find.text('Processing page 2 of 5'), findsOneWidget);
    release.complete();
    for (var i = 0; i < 100 && find.text('Done!').evaluate().isEmpty; i++) {
      await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 30)));
      await t.pump(const Duration(milliseconds: 50));
    }
    expect(find.text('Done!'), findsOneWidget);
    expect(await libraryCount(t), 1);
    await closeScreen(t);
  });

  testWidgets('Cancel during an engine call that never checks: back to the tool at once, input kept, nothing saved', (t) async {
    await pumpTool(t, (p) async {
      p.indeterminate(null);
      await release.future; // a long native call that ignores cancellation
      saved++;
      return const ToolOutput([
        ToolResultFile(name: 'late.pdf', sourceType: SourceType.compressed, bytes: [1]),
      ]);
    });
    await t.tap(find.text('Run tool'));
    await t.pump();
    expect(find.text('Processing…'), findsOneWidget);
    await t.tap(find.text('Cancel'));
    await t.pump();
    await t.pump(const Duration(milliseconds: 100));
    expect(find.text('Processing…'), findsNothing, reason: 'no spinner left behind');
    expect(find.text('Cancelled.'), findsOneWidget);
    expect(find.text('my settings'), findsOneWidget, reason: 'the configure screen with the user input');
    // The engine call finishes later: its result is dropped, not saved.
    release.complete();
    await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 100)));
    await t.pump();
    expect(saved, 1);
    expect(await libraryCount(t), 0);
    expect(find.text('Done!'), findsNothing);
    await closeScreen(t);
  });

  testWidgets('a run that reports nothing for too long stops with a clear message; Try again returns to the tool', (t) async {
    ToolScaffold.stallLimit = const Duration(milliseconds: 300);
    await pumpTool(t, (p) async {
      p.indeterminate(null);
      await release.future; // hung engine
      return const ToolOutput([
        ToolResultFile(name: 'never.pdf', sourceType: SourceType.compressed, bytes: [1]),
      ]);
    });
    await t.tap(find.text('Run tool'));
    await t.pump();
    for (var i = 0; i < 20 && find.textContaining('taking too long').evaluate().isEmpty; i++) {
      await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
      await t.pump(const Duration(milliseconds: 50));
    }
    expect(find.text('This was taking too long, so it was stopped. Your original file is unchanged. Try again, or with fewer pages.'), findsOneWidget);
    await t.tap(find.text('Try again'));
    await t.pump();
    expect(find.text('my settings'), findsOneWidget);
    release.complete();
    await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
    expect(await libraryCount(t), 0);
    await closeScreen(t);
  });

  testWidgets('an engine error shows its message (not a spinner) and keeps the input', (t) async {
    await pumpTool(t, (p) async {
      p.report(1, 3);
      throw Exception('PDFium could not render page 2');
    });
    await t.tap(find.text('Run tool'));
    await t.pump();
    await t.pump(const Duration(milliseconds: 100));
    expect(find.text('Something went wrong while processing. Your original file is unchanged.'), findsOneWidget);
    await t.tap(find.text('Try again'));
    await t.pump();
    expect(find.text('my settings'), findsOneWidget);
    await closeScreen(t);
  });
}

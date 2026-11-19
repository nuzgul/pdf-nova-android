// Redact PDF (owner, round 9 #14 / #15, round 8 #56–60): the redaction colour is a small dot in the top options toolbar
// (no colour / mode section under the page), the page sits in the shared canvas (no "PAGE 1 OF 2" row), Apply appears
// only with the first real redaction area and asks once, in a concise modal; only "Apply Redaction" removes the
// content, for good (the reopened file has no text left there).
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pdf/pdf.dart' show PdfPageFormat;
import 'package:pdf/widgets.dart' as pw;
import 'package:pdf_nova/core/database/database.dart';
import 'package:pdf_nova/core/design_system/design_system.dart';
import 'package:pdf_nova/core/files/document_repository.dart';
import 'package:pdf_nova/core/pdf/pdf_ops.dart' show pageText;
import 'package:pdf_nova/features/pdf_tools/box_editor.dart';
import 'package:pdf_nova/features/redaction/redact_screen.dart';
import 'package:pdfrx/pdfrx.dart';

import 'screen_harness.dart';

Future<void> _idle(WidgetTester t, {int rounds = 30, Finder? until}) async {
  if (until != null) {
    await pumpUntil(t, () => until.evaluate().isNotEmpty);
    return;
  }
  for (var i = 0; i < rounds; i++) {
    await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 30)));
    await t.pump(const Duration(milliseconds: 60));
  }
}

const _size = Size(412, 915);
const _message = 'Redaction permanently removes the selected content and cannot be undone after saving.';

Future<Uint8List> _pdf(List<String> pages) {
  final doc = pw.Document();
  for (final text in pages) {
    doc.addPage(pw.Page(pageFormat: PdfPageFormat.a4, build: (_) => pw.Text(text, style: const pw.TextStyle(fontSize: 28))));
  }
  return doc.save();
}

Future<PdfNovaDatabase> _open(WidgetTester t, List<String> pages, {bool premium = false}) async {
  final bytes = await t.runAsync(() => _pdf(pages));
  late String id;
  final db = await pumpScreen(
    t,
    Builder(builder: (_) => RedactScreen(docId: id)),
    size: _size,
    premium: premium,
    seed: (db, repo) async => id = (await repo.saveBytes(bytes!, 'invoice.pdf', sourceType: SourceType.imported)).id,
  );
  await _idle(t, rounds: 80, until: find.byType(PageBoxEditor));
  return db;
}

Future<void> _close(WidgetTester t) async {
  await t.pumpWidget(const SizedBox());
  await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 300)));
  await t.pump(const Duration(seconds: 10));
}

void main() {
  setUpAll(() async {
    Pdfrx.pdfiumModulePath = File('build/native_assets/windows/pdfium.dll').absolute.path;
    await pdfrxInitialize();
  });

  testWidgets('open: no Apply, the colour dot in the top toolbar opens the colours, nothing about colour or pages under the page', (t) async {
    await _open(t, ['IBAN TN59 0809', 'Second page']);
    final pane = find.byKey(const ValueKey('page-preview'));
    await _idle(t, rounds: 40, until: find.byKey(const ValueKey('page-nav-next')));
    expect(find.byType(PdfNovaPrimaryButton), findsNothing, reason: 'no Apply before a redaction area');
    final dot = find.byKey(const Key('redact-color'));
    expect(dot, findsOneWidget);
    expect(t.getRect(dot).bottom, lessThanOrEqualTo(t.getRect(pane).top + 1), reason: 'in the top options toolbar, above the page');
    expect(t.getRect(find.byKey(const Key('redact-whole-page'))).center.dy, closeTo(t.getRect(dot).center.dy, 2), reason: 'same toolbar row');
    for (final gone in ['Mode:', 'Blackout', 'Whiteout', 'PERMANENT REMOVAL', 'PAGE 1 OF 2']) {
      expect(find.text(gone), findsNothing, reason: '"$gone" is gone');
    }
    expect(find.textContaining('Marked areas are removed for good'), findsNothing, reason: 'no standing warning');
    // The page canvas: side navigation and "1 / 2", no page row.
    expect(find.descendant(of: pane, matching: find.text('1 / 2')), findsOneWidget);
    await t.tap(find.byKey(const ValueKey('page-nav-next')));
    await pumpUntil(t, () => find.descendant(of: pane, matching: find.text('2 / 2')).evaluate().isNotEmpty);
    await _idle(t, rounds: 8);
    expect(find.descendant(of: pane, matching: find.text('2 / 2')), findsOneWidget);

    // The dot opens the shared colour row; white is picked, the dot shows it; choosing a colour is not a change.
    await t.tap(dot);
    await pumpUntil(t, () => find.text('Redaction colour').evaluate().isNotEmpty);
    await _idle(t, rounds: 8);
    expect(find.text('Redaction colour'), findsOneWidget);
    final white = find.byWidgetPredicate((w) => w is AnimatedContainer && (w.decoration as BoxDecoration?)?.color == const Color(0xFFFFFFFF) && (w.decoration as BoxDecoration?)?.shape == BoxShape.circle);
    await t.tap(white.first);
    await _idle(t, rounds: 10);
    final disc = t.widget<Container>(find.descendant(of: dot, matching: find.byType(Container)));
    expect((disc.decoration! as BoxDecoration).color, const Color(0xFFFFFFFF));
    expect(find.byType(PdfNovaPrimaryButton), findsNothing, reason: 'picking a colour is not a redaction');

    // Redact whole page (toolbar) is a real redaction area: Apply slides in.
    await t.tap(find.byKey(const Key('redact-whole-page')));
    await pumpUntil(t, () => find.text('Apply 1 redaction').evaluate().isNotEmpty);
    await _idle(t, rounds: 10);
    expect(find.text('Apply 1 redaction'), findsOneWidget);
    await _close(t);
  }, timeout: const Timeout(Duration(minutes: 2)));

  testWidgets('draw an area: Apply slides in, asks with the exact message, Cancel keeps it, Apply Redaction removes the text for good', (t) async {
    // The success page draws the saved file's thumbnail (cache folder).
    final tmp = Directory.systemTemp.createTempSync('redact_cache');
    t.binding.defaultBinaryMessenger.setMockMethodCallHandler(const MethodChannel('plugins.flutter.io/path_provider'), (call) async => tmp.path);
    addTearDown(() => t.binding.defaultBinaryMessenger.setMockMethodCallHandler(const MethodChannel('plugins.flutter.io/path_provider'), null));
    final db = await _open(t, ['TOPSECRET 4242'], premium: true);
    expect(find.byType(PdfNovaPrimaryButton), findsNothing);
    final page = t.getRect(find.descendant(of: find.byType(PageBoxEditor), matching: find.byType(PdfPageView)));
    // The text sits in the top-left of the page: a box over the top-left quarter covers it.
    await t.dragFrom(page.topLeft + const Offset(3, 3), Offset(page.width / 2, page.height / 3));
    await _idle(t, rounds: 10);
    expect(find.byType(PdfNovaPrimaryButton), findsOneWidget, reason: 'the first area brings Apply');
    expect(find.text('Apply 1 redaction'), findsOneWidget);

    await t.tap(find.text('Apply 1 redaction'));
    await pumpUntil(t, () => find.text(_message).evaluate().isNotEmpty);
    await _idle(t, rounds: 10);
    expect(find.text(_message), findsOneWidget);
    expect(find.text('Apply Redaction'), findsOneWidget);
    expect(find.text('Cancel'), findsOneWidget);
    await t.tap(find.text('Cancel'));
    await _idle(t, rounds: 10);
    expect(find.text(_message), findsNothing);
    expect(find.text('Apply 1 redaction'), findsOneWidget, reason: 'Cancel keeps the area; nothing removed');
    expect(await t.runAsync(() => db.select(db.documents).get()), hasLength(1), reason: 'nothing saved');

    await t.tap(find.text('Apply 1 redaction'));
    await _idle(t, rounds: 10);
    await t.tap(find.text('Apply Redaction'));
    await _idle(t, rounds: 400, until: find.text('Redactions applied'));
    expect(find.text('Redactions applied'), findsOneWidget);
    final docs = (await t.runAsync(() => db.select(db.documents).get()))!;
    final out = docs.singleWhere((d) => d.displayName.contains('redacted'));
    final text = await t.runAsync(() async {
      final d = await PdfDocument.openFile(out.path);
      try {
        return await pageText(d.pages.first);
      } finally {
        await d.dispose();
      }
    });
    expect(text!.trim(), isEmpty, reason: 'the redacted page carries no text: TOPSECRET is gone for good');
    await _close(t);
  }, timeout: const Timeout(Duration(minutes: 3)));

  testWidgets('full screen: the header and the action bar go away, one exit button brings them back', (t) async {
    await _open(t, ['IBAN']);
    await _idle(t, rounds: 60, until: find.byKey(const Key('doc-focus')));
    expect(find.text('Redact PDF'), findsWidgets);
    await t.tap(find.byKey(const Key('doc-focus')));
    await _idle(t, rounds: 6);
    expect(find.byKey(const Key('doc-focus')), findsNothing, reason: 'header hidden');
    expect(find.byKey(const Key('doc-focus-exit')), findsOneWidget);
    expect(find.byKey(const Key('redact-color')), findsNothing, reason: 'the toolbar steps aside');
    expect(t.getRect(find.byKey(const ValueKey('page-preview'))).height, greaterThan(_size.height * .85), reason: 'the page gets the screen');
    await t.tap(find.byKey(const Key('doc-focus-exit')));
    await _idle(t, rounds: 6);
    expect(find.byKey(const Key('doc-focus')), findsOneWidget, reason: 'header back');
    expect(find.byKey(const Key('redact-color')), findsOneWidget);
    await _close(t);
  }, timeout: const Timeout(Duration(minutes: 2)));
}

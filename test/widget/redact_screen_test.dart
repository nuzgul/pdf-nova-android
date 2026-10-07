// Redact PDF (owner, round 8 #56–60): a compact "N areas" count, a short how-to, Redact whole page in the mode bar,
// Apply only once something is marked, and a clear confirmation instead of a standing warning.
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:pdf_nova/core/files/document_repository.dart';
import 'package:pdf_nova/features/redaction/redact_screen.dart';
import 'package:pdfrx/pdfrx.dart';

import 'screen_harness.dart';

Future<void> _idle(WidgetTester t, {int rounds = 30, Finder? until}) async {
  for (var i = 0; i < rounds; i++) {
    if (until != null && until.evaluate().isNotEmpty) return;
    await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 30)));
    await t.pump(const Duration(milliseconds: 60));
  }
}

void main() {
  setUpAll(() async {
    Pdfrx.pdfiumModulePath = File('build/native_assets/windows/pdfium.dll').absolute.path;
    await pdfrxInitialize();
  });

  testWidgets('0 areas and no Apply; whole page in the mode bar → 1 area, Apply slides in and asks before removing', (t) async {
    final pdf = await (pw.Document()..addPage(pw.Page(pageFormat: PdfPageFormat.a4, build: (_) => pw.Text('IBAN TN59 0809')))).save();
    late String id;
    await pumpScreen(
      t,
      Builder(builder: (_) => RedactScreen(docId: id)),
      size: const Size(412, 1400),
      seed: (db, repo) async => id = (await repo.saveBytes(pdf, 'invoice.pdf', sourceType: SourceType.imported)).id,
    );
    await _idle(t, rounds: 60, until: find.byKey(const Key('redact-whole-page')));
    expect(find.text('0 areas'), findsOneWidget);
    expect(find.text('Drag to mark content. Tap a box to move, resize or delete.'), findsOneWidget);
    expect(find.textContaining('Apply'), findsNothing, reason: 'no Apply before anything is marked');
    expect(find.textContaining('Marked areas are removed for good'), findsNothing, reason: 'no standing warning');

    await t.tap(find.byKey(const Key('redact-whole-page')));
    await _idle(t, rounds: 10);
    expect(find.text('1 area'), findsOneWidget);
    expect(find.textContaining('Apply'), findsOneWidget, reason: 'Apply appears with the first mark');

    await t.tap(find.textContaining('Apply'));
    await _idle(t, rounds: 10);
    expect(find.text('Permanently remove marked content?'), findsOneWidget);
    expect(find.text('This cannot be undone after the new PDF is saved.'), findsOneWidget);
    await t.tap(find.text('Cancel'));
    await _idle(t, rounds: 10);
    expect(find.text('1 area'), findsOneWidget, reason: 'cancel keeps the marks, nothing removed');
    await t.pumpWidget(const SizedBox());
    await t.pump(const Duration(seconds: 10));
  }, timeout: const Timeout(Duration(minutes: 2)));

  testWidgets('full screen: the header and the action bar go away, one exit button brings them back', (t) async {
    final pdf = await (pw.Document()..addPage(pw.Page(pageFormat: PdfPageFormat.a4, build: (_) => pw.Text('IBAN')))).save();
    late String id;
    await pumpScreen(
      t,
      Builder(builder: (_) => RedactScreen(docId: id)),
      size: const Size(412, 1400),
      seed: (db, repo) async => id = (await repo.saveBytes(pdf, 'a.pdf', sourceType: SourceType.imported)).id,
    );
    await _idle(t, rounds: 60, until: find.byKey(const Key('doc-focus')));
    expect(find.text('Redact PDF'), findsWidgets);
    await t.tap(find.byKey(const Key('doc-focus')));
    await _idle(t, rounds: 6);
    expect(find.byKey(const Key('doc-focus')), findsNothing, reason: 'header hidden');
    expect(find.byKey(const Key('doc-focus-exit')), findsOneWidget);
    await t.tap(find.byKey(const Key('doc-focus-exit')));
    await _idle(t, rounds: 6);
    expect(find.byKey(const Key('doc-focus')), findsOneWidget, reason: 'header back');
    await t.pumpWidget(const SizedBox());
    await t.pump(const Duration(seconds: 10));
  }, timeout: const Timeout(Duration(minutes: 2)));
}

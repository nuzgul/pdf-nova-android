// Sign PDF (owner, round 8 #46–47): no standing Auto-save / Date options — compact Save to Vault / Add Date toggles
// while a signature is being made; Apply & save only once a signature is on the page.
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:pdf_nova/core/design_system/design_system.dart';
import 'package:pdf_nova/core/files/document_repository.dart';
import 'package:pdf_nova/features/sign/sign_screen.dart';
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

  testWidgets('vault tab: no options and no Apply; Draw: Save to Vault and Add Date toggles', (t) async {
    final pdf = await (pw.Document()..addPage(pw.Page(pageFormat: PdfPageFormat.a4, build: (_) => pw.Text('Contract')))).save();
    late String id;
    await pumpScreen(
      t,
      Builder(builder: (_) => SignScreen(docId: id)),
      size: const Size(412, 1600),
      seed: (db, repo) async => id = (await repo.saveBytes(pdf, 'contract.pdf', sourceType: SourceType.imported)).id,
    );
    await _idle(t, rounds: 60, until: find.text('Draw'));
    expect(find.textContaining('Auto-save'), findsNothing);
    expect(find.textContaining('Include date'), findsNothing);
    expect(find.byKey(const Key('sign-save-vault')), findsNothing, reason: 'vault tab: nothing is being made');
    expect(find.textContaining('Apply'), findsNothing, reason: 'no signature placed yet');

    await t.tap(find.text('Draw'));
    await _idle(t, rounds: 10);
    expect(find.byKey(const Key('sign-save-vault')), findsOneWidget);
    expect(find.byKey(const Key('sign-add-date')), findsOneWidget);
    await t.tap(find.byKey(const Key('sign-add-date')));
    await _idle(t, rounds: 4);
    expect(t.widget<PdfNovaFilterChip>(find.byKey(const Key('sign-add-date'))).selected, isTrue);
    await t.pumpWidget(const SizedBox());
    await t.pump(const Duration(seconds: 10));
  }, timeout: const Timeout(Duration(minutes: 2)));
}

// My designs (round 8 #63): Free users see the Pro offer everywhere (gallery card, the screen, the editor);
// Pro users see their stored designs and rename / delete them. Import -> create -> reopen: test/e2e/my_designs_e2e_test.
import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:pdf_nova/features/templates/my_designs.dart';
import 'package:pdf_nova/features/templates/template_screens.dart';
import 'package:pdfrx/pdfrx.dart';

import 'screen_harness.dart';

/// Lets the store's real file I/O (and the list reloading after it) finish between frames, until [until] shows.
Future<void> settleIo(WidgetTester t, [Finder? until]) async {
  for (var i = 0; i < 6; i++) {
    await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 30)));
    await t.pump(const Duration(milliseconds: 50));
  }
  if (until != null) await pumpUntil(t, () => until.evaluate().isNotEmpty, step: const Duration(milliseconds: 50));
}

void main() {
  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    Pdfrx.pdfiumModulePath = File('build/native_assets/windows/pdfium.dll').absolute.path;
    await pdfrxInitialize();
  });

  testWidgets('Free: the gallery card says PRO and opens the Pro offer; the screen and the editor stay locked', (t) async {
    await pumpScreen(t, const CreatePdfScreen(), size: const Size(412, 900));
    final card = find.byKey(const Key('my-designs-card'));
    expect(card, findsOneWidget);
    expect(find.descendant(of: card, matching: find.text('PRO')), findsOneWidget);
    await t.tap(card);
    await t.pump();
    await t.pump(const Duration(milliseconds: 400)); // template previews keep spinning: no pumpAndSettle
    expect(find.text('My designs are Pro'), findsOneWidget, reason: 'the offer, not the designs');
    expect(find.text('Upgrade to Pro'), findsOneWidget);
    await closeScreen(t);

    await pumpScreen(t, const MyDesignsScreen());
    expect(find.text('My designs are Pro'), findsOneWidget);
    expect(find.text('Import design'), findsNothing);
    await closeScreen(t);

    await pumpScreen(t, const TemplateEditorScreen(id: 'letter.minimal', designId: 'any'));
    expect(find.text('My designs are Pro'), findsOneWidget, reason: 'a deep link to a design does not bypass the gate');
    expect(find.text('Export PDF'), findsNothing);
    await closeScreen(t);
  });

  testWidgets('Pro: stored designs are listed; rename and delete', (t) async {
    final root = Directory.systemTemp.createTempSync('my_designs_w');
    addTearDown(() {
      try {
        root.deleteSync(recursive: true);
      } on FileSystemException {
        // the thumbnail's PDF is still open in PDFium (Windows lock); the OS temp cleaner takes it
      }
    });
    final dir = Directory('${root.path}/my_designs')..createSync();
    final pdf = await t.runAsync(() => (pw.Document()..addPage(pw.Page(build: (_) => pw.Text('ACME')))).save());
    File('${dir.path}/d1.pdf').writeAsBytesSync(pdf!);
    File('${dir.path}/d1.json').writeAsStringSync(jsonEncode({'id': 'd1', 'name': 'ACME letterhead', 'createdAt': '2026-10-01T10:00:00.000', 'top': 120, 'bottom': 60}));
    final store = MyDesignStore(root: root);

    await pumpScreen(t, const MyDesignsScreen(), premium: true, overrides: [myDesignStoreProvider.overrideWithValue(store)]);
    await settleIo(t, find.text('ACME letterhead'));
    expect(find.text('ACME letterhead'), findsOneWidget);
    expect(find.text('Import design'), findsOneWidget);

    await t.tap(find.byType(PopupMenuButton<bool>));
    await t.pumpAndSettle();
    await t.tap(find.text('Rename'));
    await t.pumpAndSettle();
    await t.enterText(find.byType(TextField), 'Office paper');
    await t.tap(find.text('Save'));
    await settleIo(t, find.text('Office paper'));
    expect(find.text('Office paper'), findsOneWidget);
    final saved = (await t.runAsync(store.list))!.single;
    expect((saved.name, saved.top, saved.bottom), ('Office paper', 120.0, 60.0), reason: 'rename keeps the measured text area');

    await t.tap(find.byType(PopupMenuButton<bool>));
    await t.pumpAndSettle();
    await t.tap(find.text('Delete'));
    await t.pumpAndSettle();
    expect(find.text('Delete this design?'), findsOneWidget);
    await t.tap(find.text('Delete').last); // the dialog's confirm button
    await settleIo(t, find.text('No designs yet'));
    expect(find.text('No designs yet'), findsOneWidget);
    expect(File('${dir.path}/d1.pdf').existsSync(), isFalse);
    await closeScreen(t);
  });

  testWidgets('Pro: a design opens in the template editor like a built-in template (its fields, its name)', (t) async {
    final root = Directory.systemTemp.createTempSync('my_designs_e');
    addTearDown(() {
      try {
        root.deleteSync(recursive: true);
      } on FileSystemException {
        // a preview may still hold a temp file on Windows
      }
    });
    final dir = Directory('${root.path}/my_designs')..createSync();
    final pdf = await t.runAsync(() => (pw.Document()..addPage(pw.Page(build: (_) => pw.Text('ACME')))).save());
    File('${dir.path}/d1.pdf').writeAsBytesSync(pdf!);
    File('${dir.path}/d1.json').writeAsStringSync(jsonEncode({'id': 'd1', 'name': 'ACME letterhead', 'createdAt': '2026-10-01T10:00:00.000'}));
    await pumpScreen(
      t,
      const TemplateEditorScreen(id: 'letter.minimal', designId: 'd1'),
      premium: true,
      size: const Size(412, 2400),
      overrides: [myDesignStoreProvider.overrideWithValue(MyDesignStore(root: root))],
    );
    await settleIo(t, find.textContaining('ACME LETTERHEAD'));
    expect(find.text('MY DESIGNS · ACME LETTERHEAD'), findsOneWidget, reason: 'header overline (upper case)');
    expect(find.text('Export PDF'), findsOneWidget);
    expect(
      find.byWidgetPredicate((w) => w is TextField && (w.controller?.text.startsWith('Alex Morgan') ?? false)),
      findsWidgets, // sender and signature
      reason: 'the letter fields, pre-filled',
    );
    await closeScreen(t);
  });
}

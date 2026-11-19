// Round 8 #2 on the form tools: Create form and Fill forms get the shared full-screen focus. The header and the
// action bar go, the tool's own chrome (Fill / Build tabs, how-to line, document card, toolbox) steps aside, the
// page / fields stay (same state, same page) and the body keeps off the status and navigation bars (ToolScaffold's
// SafeArea in focus).
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:pdf_nova/core/design_system/design_system.dart';
import 'package:pdf_nova/core/files/document_repository.dart';
import 'package:pdf_nova/core/pdf/sf_ops.dart';
import 'package:pdf_nova/features/forms/forms_screen.dart';
import 'package:pdf_nova/features/pdf_tools/box_editor.dart';
import 'package:pdf_nova/features/pdf_tools/page_boxes_screens.dart';
import 'package:pdfrx/pdfrx.dart';

import 'screen_harness.dart';

const _size = Size(360, 780);
const _bars = EdgeInsets.only(top: 24, bottom: 20); // status bar + gesture bar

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

Future<Uint8List> _twoPages() {
  final doc = pw.Document();
  for (final n in [1, 2]) {
    doc.addPage(pw.Page(pageFormat: PdfPageFormat.a4, build: (_) => pw.Text('Page $n of the form')));
  }
  return doc.save();
}

/// The screen under a phone's system bars (pumpScreen's MediaQuery has none).
Future<void> _open(WidgetTester t, Uint8List bytes, Widget Function(String id) screen) async {
  late String id;
  await pumpScreen(
    t,
    Builder(
      builder: (context) => MediaQuery(
        data: MediaQuery.of(context).copyWith(padding: _bars, viewPadding: _bars),
        child: screen(id),
      ),
    ),
    size: _size,
    seed: (db, repo) async => id = (await repo.saveBytes(bytes, 'form.pdf', sourceType: SourceType.imported)).id,
  );
}

Future<void> _close(WidgetTester t) async {
  await t.pumpWidget(const SizedBox());
  await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 300)));
  await t.pump(const Duration(seconds: 2));
}

void main() {
  final pdfium = File('build/native_assets/windows/pdfium.dll');
  setUpAll(() async {
    Pdfrx.pdfiumModulePath = pdfium.absolute.path;
    await pdfrxInitialize();
  });

  testWidgets('Create form: full screen keeps the page, its page number and the field types; tabs and how-to go', (t) async {
    final bytes = await t.runAsync(_twoPages);
    await _open(t, bytes!, (id) => CreateFormScreen(docId: id));
    final page = find.byType(PageBoxEditor);
    await _idle(t, rounds: 80, until: page);
    await t.tap(find.byKey(const ValueKey('page-nav-next'))); // the side navigation on the page canvas (round 9 #4)
    await _idle(t, rounds: 8);
    final state = t.state(page);
    final before = t.getRect(page);
    expect(find.text('Form builder'), findsOneWidget, reason: 'the Fill / Build tabs');
    expect(find.textContaining('Drag on the page'), findsOneWidget);

    await t.tap(find.byKey(const Key('doc-focus')));
    await _idle(t, rounds: 8);
    expect(find.byKey(const Key('doc-focus')), findsNothing, reason: 'header hidden');
    expect(find.byKey(const Key('doc-focus-exit')), findsOneWidget);
    expect(find.byType(PdfNovaPrimaryButton), findsNothing, reason: 'action bar hidden');
    expect(find.text('Form builder'), findsNothing, reason: 'tabs step aside');
    expect(find.textContaining('Drag on the page'), findsNothing);
    expect(find.text('Text'), findsOneWidget, reason: 'the field types stay: they are the tool');
    expect(t.state(page), same(state), reason: 'the page is not rebuilt');
    expect(find.text('2 / 2'), findsOneWidget, reason: 'same page');
    final full = t.getRect(page);
    expect(full.height, greaterThan(before.height + 100), reason: 'the page gets the room');
    expect(t.getRect(find.text('Text')).top, greaterThanOrEqualTo(_bars.top), reason: 'off the status bar');
    expect(full.bottom, lessThanOrEqualTo(_size.height - _bars.bottom), reason: 'off the navigation bar');

    await t.tap(find.byKey(const Key('doc-focus-exit')));
    await pumpUntil(t, () => find.text('Form builder').evaluate().isNotEmpty);
    await _idle(t, rounds: 8);
    expect(find.text('Form builder'), findsOneWidget);
    expect(t.state(page), same(state));
    await _close(t);
  }, skip: !pdfium.existsSync());

  testWidgets('Fill forms: full screen shows the fields (typed values kept) without the document card, tabs and toolbox', (t) async {
    final bytes = await t.runAsync(() async => addFormFields(await _twoPages(), const [
      NewField(0, Rect.fromLTWH(60, 120, 200, 24), NewFieldKind.text, 'full_name'),
      NewField(1, Rect.fromLTWH(60, 120, 16, 16), NewFieldKind.checkbox, 'agree'),
    ]));
    await _open(t, Uint8List.fromList(bytes!), (id) => FormsScreen(docId: id));
    final name = find.byType(TextField, skipOffstage: false);
    await _idle(t, rounds: 80, until: name);
    await t.ensureVisible(name.first);
    await t.pump();
    await t.enterText(name.first, 'Ada Lovelace');
    await t.pump();
    await t.drag(find.byType(ListView).first, const Offset(0, 2000)); // back to the top
    await t.pump();
    expect(find.textContaining('AcroForm'), findsOneWidget, reason: 'the document card');
    expect(find.text('Export'), findsOneWidget, reason: 'the tabs');

    await t.tap(find.byKey(const Key('doc-focus')));
    await pumpUntil(t, () => find.byKey(const Key('doc-focus-exit')).evaluate().isNotEmpty);
    await _idle(t, rounds: 8);
    expect(find.byKey(const Key('doc-focus-exit')), findsOneWidget);
    expect(find.byType(PdfNovaPrimaryButton), findsNothing, reason: 'action bar hidden');
    expect(find.textContaining('AcroForm'), findsNothing);
    expect(find.text('Export'), findsNothing);
    expect(find.text('Form builder toolbox', skipOffstage: false), findsNothing);
    expect(find.text('1. full_name', skipOffstage: false), findsOneWidget, reason: 'the fields stay');
    expect(find.text('Ada Lovelace', skipOffstage: false), findsOneWidget, reason: 'typed value kept');
    final list = t.getRect(find.byType(ListView).first);
    expect(list.top, greaterThanOrEqualTo(_bars.top), reason: 'off the status bar');
    expect(list.bottom, lessThanOrEqualTo(_size.height - _bars.bottom), reason: 'off the navigation bar');

    await t.tap(find.byKey(const Key('doc-focus-exit')));
    await pumpUntil(t, () => find.textContaining('AcroForm').evaluate().isNotEmpty);
    await _idle(t, rounds: 8);
    expect(find.textContaining('AcroForm'), findsOneWidget);
    expect(find.text('Ada Lovelace', skipOffstage: false), findsOneWidget);
    await _close(t);
  });
}

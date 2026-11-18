// Round 9 (owner #1–6, #24, #34, #35) on the box / page tools of agent "boxes": a real change brings the primary action
// (and nothing before it), the page canvas carries the side navigation, the "n / N" counter and the full-screen control
// (Create form, OCR, Compare), a one-page document shows "1 / 1" without side navigation, and the process tools that
// need no choice (OCR) keep their action.
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pdf/pdf.dart' show PdfPageFormat;
import 'package:pdf/widgets.dart' as pw;
import 'package:pdf_nova/core/design_system/design_system.dart';
import 'package:pdf_nova/core/files/document_repository.dart';
import 'package:pdf_nova/core/pdf/sf_ops.dart' show NewField, NewFieldKind, addFormFields;
import 'package:pdf_nova/features/compare/compare_screen.dart';
import 'package:pdf_nova/features/forms/forms_screen.dart';
import 'package:pdf_nova/features/ocr/ocr_screen.dart';
import 'package:pdf_nova/features/page_organizer/crop_screen.dart';
import 'package:pdf_nova/features/pdf_tools/page_boxes_screens.dart';
import 'package:pdf_nova/features/pdf_tools/pdf_tools_screens.dart';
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

Future<Uint8List> _pdf(List<String> pages) {
  final doc = pw.Document();
  for (final text in pages) {
    doc.addPage(pw.Page(pageFormat: PdfPageFormat.a4, build: (_) => pw.Text(text)));
  }
  return doc.save();
}

const _size = Size(412, 915);
final _pane = find.byKey(const ValueKey('page-preview'));
final _next = find.byKey(const ValueKey('page-nav-next'));
final _action = find.byType(PdfNovaPrimaryButton);

Future<void> _open(WidgetTester t, Widget Function(String id) screen, {List<String> pages = const ['Page 1 of the report', 'Page 2 of the report'], Uint8List? bytes}) async {
  await loadRealFonts();
  final data = bytes ?? await t.runAsync(() => _pdf(pages));
  late String id;
  await pumpScreen(
    t,
    Builder(builder: (_) => screen(id)),
    size: _size,
    seed: (db, repo) async => id = (await repo.saveBytes(data!, 'report.pdf', sourceType: SourceType.imported)).id,
  );
}

Future<void> _close(WidgetTester t) async {
  await t.pumpWidget(const SizedBox());
  await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 300)));
  await t.pump(const Duration(seconds: 2));
}

Future<void> _tapSetting(WidgetTester t, Finder f) async {
  await t.ensureVisible(f);
  await t.pump();
  await t.tap(f);
  await _idle(t, rounds: 8);
}

void main() {
  setUpAll(() async {
    Pdfrx.pdfiumModulePath = File('build/native_assets/windows/pdfium.dll').absolute.path;
    await pdfrxInitialize();
  });

  group('a real change brings the action (round 9 #6 / #34)', () {
    testWidgets('Grayscale proof: tapping the preselected mode is an explicit choice', (t) async {
      await _open(t, (id) => RecolorScreen(docId: id));
      await _idle(t, rounds: 80, until: _next);
      expect(_action, findsNothing);
      await _tapSetting(t, find.ancestor(of: find.text('Grayscale'), matching: find.byType(InkWell)).first);
      expect(_action, findsOneWidget, reason: 'Apply slides in with the choice');
      await _close(t);
    }, timeout: const Timeout(Duration(minutes: 2)));

    testWidgets('Resize pages: tapping a format (the preselected A4) brings Apply; a family tab alone does not', (t) async {
      await _open(t, (id) => ResizePagesScreen(docId: id));
      await _idle(t, rounds: 80, until: _next);
      await _tapSetting(t, find.text('North America'));
      expect(_action, findsNothing, reason: 'a format family tab is not a choice');
      await _tapSetting(t, find.text('ISO standard'));
      await _tapSetting(t, find.ancestor(of: find.text('A4'), matching: find.byType(InkWell)).first);
      expect(_action, findsOneWidget);
      await _close(t);
    }, timeout: const Timeout(Duration(minutes: 2)));

    testWidgets('Crop: a preset changes the frame and brings Apply; the size / zoom row sits under the page', (t) async {
      await _open(t, (id) => CropScreen(docId: id));
      await _idle(t, rounds: 80, until: _next);
      expect(_action, findsNothing);
      final zoomIn = find.byTooltip('Zoom in');
      expect(t.getRect(zoomIn).top, greaterThan(t.getRect(_pane).bottom), reason: 'no row above the page any more');
      await _tapSetting(t, zoomIn);
      expect(_action, findsNothing, reason: 'zooming is not a change');
      // The presets row is in view right under the page (a scrolled preset would sit under the row's scroll cue).
      await t.tap(find.text('Freeform'));
      await _idle(t, rounds: 8);
      expect(_action, findsOneWidget);
      await _close(t);
    }, timeout: const Timeout(Duration(minutes: 2)));

    testWidgets('Add Link: a new link area brings Save; no "Page x of y" bar', (t) async {
      await _open(t, (id) => AddLinksScreen(docId: id));
      await _idle(t, rounds: 80, until: _next);
      expect(_action, findsNothing);
      expect(find.text('Page 1 of 2'), findsNothing);
      final page = find.descendant(of: _pane, matching: find.byType(PdfPageView));
      await _idle(t, rounds: 80, until: page);
      // Drag an area on the page (away from the text), then give it a web address.
      await t.dragFrom(t.getRect(page).center, const Offset(80, 30));
      await _idle(t, rounds: 10, until: find.byType(AlertDialog));
      await t.enterText(find.descendant(of: find.byType(AlertDialog), matching: find.byType(TextField)), 'example.com');
      await t.pump();
      await t.tap(find.text('Add'));
      await _idle(t, rounds: 10);
      expect(_action, findsOneWidget);
      await _close(t);
    }, timeout: const Timeout(Duration(minutes: 2)));

    testWidgets('Fill forms: no Save until a field is filled', (t) async {
      final bytes = await t.runAsync(() async => Uint8List.fromList(await addFormFields(await _pdf(['Form']), const [NewField(0, Rect.fromLTWH(60, 120, 200, 24), NewFieldKind.text, 'full_name')])));
      await _open(t, (id) => FormsScreen(docId: id), bytes: bytes);
      final field = find.byType(TextField, skipOffstage: false);
      await _idle(t, rounds: 80, until: field);
      expect(_action, findsNothing, reason: 'opening is not a change');
      await t.ensureVisible(field.first);
      await t.enterText(field.first, 'Ada Lovelace');
      await _idle(t, rounds: 8);
      expect(_action, findsOneWidget);
      await _close(t);
    }, timeout: const Timeout(Duration(minutes: 2)));
  });

  testWidgets('Create form: the page canvas (side navigation, counter, full screen); the first field brings Save', (t) async {
    await _open(t, (id) => CreateFormScreen(docId: id));
    await _idle(t, rounds: 80, until: find.descendant(of: _pane, matching: find.byType(PdfPageView)));
    expect(find.descendant(of: _pane, matching: _next), findsOneWidget);
    expect(find.descendant(of: _pane, matching: find.text('1 / 2')), findsOneWidget);
    expect(find.descendant(of: _pane, matching: find.byKey(const Key('doc-focus'))), findsOneWidget);
    expect(_action, findsNothing);
    final page = t.getRect(find.descendant(of: _pane, matching: find.byType(PdfPageView)));
    await t.dragFrom(page.center, const Offset(80, 30));
    await _idle(t, rounds: 10);
    expect(_action, findsOneWidget, reason: 'a field was drawn');
    await t.tap(_next);
    await pumpUntil(t, () => find.descendant(of: _pane, matching: find.text('2 / 2')).evaluate().isNotEmpty);
    await _idle(t, rounds: 8);
    expect(find.descendant(of: _pane, matching: find.text('2 / 2')), findsOneWidget);
    await _close(t);
  }, timeout: const Timeout(Duration(minutes: 2)));

  group('OCR: the page is the preview, in the canvas', () {
    testWidgets('two pages: side navigation picks the tested page; full screen; the action stays (a process, no choice)', (t) async {
      await _open(t, (id) => OcrScreen(docId: id));
      await _idle(t, rounds: 80, until: _next);
      expect(find.descendant(of: _pane, matching: find.text('1 / 2')), findsOneWidget);
      expect(find.text('Page 1 of 2'), findsNothing, reason: 'no "Page x of y" line');
      expect(find.text('Run on-device OCR'), findsOneWidget, reason: 'OCR runs on the opened file: always available');
      expect(find.text('Test page 1'), findsOneWidget);
      await t.tap(_next);
      await pumpUntil(t, () => find.descendant(of: _pane, matching: find.text('2 / 2')).evaluate().isNotEmpty);
      await _idle(t, rounds: 8);
      expect(find.descendant(of: _pane, matching: find.text('2 / 2')), findsOneWidget);
      expect(find.text('Test page 2'), findsOneWidget, reason: 'the canvas page is the page tested');
      await t.tap(find.byKey(const Key('doc-focus')));
      await _idle(t, rounds: 8);
      expect(find.byType(PdfNovaFlowHeader), findsNothing);
      expect(find.byKey(const Key('doc-focus-exit')), findsOneWidget);
      expect(t.getRect(_pane).height, greaterThan(_size.height * .85));
      await t.tap(find.byKey(const Key('doc-focus-exit')));
      await pumpUntil(t, () => find.byType(PdfNovaFlowHeader).evaluate().isNotEmpty);
      await _idle(t, rounds: 8);
      expect(find.byType(PdfNovaFlowHeader), findsOneWidget);
      await _close(t);
    }, timeout: const Timeout(Duration(minutes: 2)));

    testWidgets('one page: "1 / 1" and no side navigation', (t) async {
      await _open(t, (id) => OcrScreen(docId: id), pages: ['Only page']);
      await _idle(t, rounds: 80, until: find.text('1 / 1'));
      expect(find.descendant(of: _pane, matching: find.text('1 / 1')), findsOneWidget);
      expect(_next, findsNothing);
      expect(find.byKey(const ValueKey('page-nav-prev')), findsNothing);
      await _close(t);
    }, timeout: const Timeout(Duration(minutes: 2)));
  });

  group('Compare: the diff viewer is a page canvas', () {
    Future<void> compare(WidgetTester t, List<String> a, List<String> b) async {
      await loadRealFonts();
      final ba = await t.runAsync(() => _pdf(a)), bb = await t.runAsync(() => _pdf(b));
      late String ida, idb;
      await pumpScreen(
        t,
        Builder(builder: (_) => CompareScreen(initialDocId: ida, otherDocId: idb)),
        size: _size,
        seed: (db, repo) async {
          ida = (await repo.saveBytes(ba!, 'v1.pdf', sourceType: SourceType.imported)).id;
          idb = (await repo.saveBytes(bb!, 'v2.pdf', sourceType: SourceType.imported)).id;
        },
      );
      await _idle(t, rounds: 80, until: find.text('v2.pdf'));
      await t.tap(find.widgetWithText(PdfNovaPrimaryButton, 'Compare'));
      await _idle(t, rounds: 120, until: find.byKey(const Key('doc-focus')));
    }

    testWidgets('two pages: side navigation + "1 / 2" on the viewer, no page row; full screen keeps it, exit comes back', (t) async {
      await compare(t, ['The fee is 100 euros', 'Signed in Paris'], ['The fee is 200 euros', 'Signed in Tunis']);
      final focus = find.byKey(const Key('doc-focus'));
      await _idle(t, rounds: 40, until: focus);
      expect(_next, findsOneWidget);
      expect(find.text('1 / 2'), findsOneWidget);
      expect(find.text('Page 1 of 2'), findsNothing, reason: 'no "‹ Page x of y ›" row');
      expect(find.text('Page 1 / 2'), findsNothing, reason: 'no page title');
      // The side navigation is centred on the viewer's text, beside it.
      final viewer = find.ancestor(of: _next, matching: find.byType(Stack)).first;
      expect((t.getCenter(_next).dy - t.getRect(viewer).center.dy).abs(), lessThan(4));
      await t.tap(_next);
      await pumpUntil(t, () => find.text('2 / 2').evaluate().isNotEmpty);
      await _idle(t, rounds: 8);
      expect(find.text('2 / 2'), findsOneWidget);

      await t.tap(focus);
      await _idle(t, rounds: 8);
      expect(find.byType(PdfNovaFlowHeader), findsNothing, reason: 'header hidden');
      expect(find.text('v1.pdf'), findsNothing, reason: 'the file slots step aside');
      expect(find.byKey(const Key('doc-focus-exit')), findsOneWidget);
      expect(find.text('2 / 2'), findsOneWidget, reason: 'same page');
      expect(find.byKey(const ValueKey('page-nav-prev')), findsOneWidget);
      expect(t.getRect(find.ancestor(of: _next, matching: find.byType(Stack)).first).height, greaterThan(_size.height * .6));
      await t.tap(find.byKey(const Key('doc-focus-exit')));
      await pumpUntil(t, () => find.byType(PdfNovaFlowHeader).evaluate().isNotEmpty);
      await _idle(t, rounds: 8);
      expect(find.byType(PdfNovaFlowHeader), findsOneWidget);
      expect(find.text('v1.pdf'), findsOneWidget);
      await _close(t);
    }, timeout: const Timeout(Duration(minutes: 2)));

    testWidgets('one page: "1 / 1", no side navigation', (t) async {
      await compare(t, ['The fee is 100 euros'], ['The fee is 200 euros']);
      await _idle(t, rounds: 40, until: find.text('1 / 1'));
      expect(find.text('1 / 1'), findsOneWidget);
      expect(_next, findsNothing);
      expect(find.byKey(const Key('doc-focus')), findsOneWidget);
      await _close(t);
    }, timeout: const Timeout(Duration(minutes: 2)));
  });
}

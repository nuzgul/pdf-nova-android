// Round 8 #12 / #69: the remaining labelled toolbars are compact icon toolbars. Edit PDF / Annotate's tool tabs show
// only the tool in use by name (the others: 48 dp icons with a tooltip and a screen-reader label, a 50 dp bar instead
// of 52); Organize's selection bar (rotate, duplicate, extract, delete) is one 48 dp row of icons with tooltips and
// labels, disabled until a page is selected, Extract exposed as a toggle; its 36 dp pills answer in 48 dp rows (#69).
// Annotate's tool strip and Add Image's view buttons are icons with tooltips too.
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:pdf_nova/core/files/document_repository.dart';
import 'package:pdf_nova/features/page_organizer/organize_screen.dart';
import 'package:pdf_nova/features/pdf_editor/add_image_screen.dart';
import 'package:pdf_nova/features/pdf_editor/editor_workspace.dart';
import 'package:pdf_nova/features/pdf_editor/page_edit_canvas.dart';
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

/// What a screen reader's double tap does.
void _srTap(SemanticsNode n) => n.owner!.performAction(n.id, SemanticsAction.tap);

Future<void> _close(WidgetTester t) async {
  await t.pumpWidget(const SizedBox());
  await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 300)));
  await t.pump(const Duration(seconds: 10));
}

void main() {
  final pdfium = File('build/native_assets/windows/pdfium.dll');
  late List<int> pdf;
  setUpAll(() async {
    Pdfrx.pdfiumModulePath = pdfium.absolute.path;
    await pdfrxInitialize();
    final doc = pw.Document();
    for (final s in ['Page one', 'Page two']) {
      doc.addPage(pw.Page(pageFormat: PdfPageFormat.a4, build: (_) => pw.Text(s)));
    }
    pdf = await doc.save();
  });

  Future<void> open(WidgetTester t, Widget Function(String id) screen) async {
    late String id;
    await loadRealFonts();
    await pumpScreen(
      t,
      Builder(builder: (_) => screen(id)),
      seed: (db, repo) async => id = (await repo.saveBytes(pdf, 'contract.pdf', sourceType: SourceType.imported)).id,
    );
  }

  testWidgets('Edit PDF tool tabs: icons with tooltips, only the tool in use named, 48 dp', (t) async {
    final semantics = t.ensureSemantics();
    await open(t, (id) => EditorWorkspace(docId: id, mode: EditorMode.editor));
    await _idle(t, rounds: 80, until: find.byType(PageEditCanvas));
    final names = ['Edit text', 'Add text', 'Image', 'Erase', 'Shape'];
    for (final n in names) {
      expect(find.byTooltip(n), findsOneWidget, reason: '$n: tooltip / long press');
      expect(find.bySemanticsLabel(n), findsOneWidget, reason: '$n: screen-reader label');
      final r = t.getRect(find.byTooltip(n));
      expect(r.height, greaterThanOrEqualTo(48), reason: '$n: 48 dp target');
      expect(r.width, greaterThanOrEqualTo(48), reason: '$n: 48 dp target');
    }
    expect(find.text('Edit text'), findsOneWidget, reason: 'the tool in use is named');
    for (final n in names.skip(1)) {
      expect(find.text(n), findsNothing, reason: '$n: no permanent label');
    }
    final strip = t.getRect(find.ancestor(of: find.byTooltip('Shape'), matching: find.byType(ListView)));
    expect(strip.height, closeTo(48, .5), reason: 'less height: 48 inside the 1 dp border (was 50, items 44)');

    await t.tap(find.byTooltip('Shape'));
    await _idle(t, rounds: 4);
    expect(find.text('Shape'), findsOneWidget, reason: 'now in use: named');
    expect(find.text('Edit text'), findsNothing);
    expect(t.getSemantics(find.bySemanticsLabel('Shape')), isSemantics(isSelected: true, isButton: true));
    semantics.dispose();
    await _close(t);
  }, skip: !pdfium.existsSync());

  testWidgets('Organize selection bar: one 48 dp row of icons, tooltips + labels, disabled until a page is selected', (t) async {
    final semantics = t.ensureSemantics();
    await open(t, (id) => OrganizeScreen(docId: id));
    final bar = find.byWidgetPredicate((w) => w.runtimeType.toString() == '_SelectionBar');
    Finder tip(String n) => find.descendant(of: bar, matching: find.byTooltip(n));
    await _idle(t, rounds: 80, until: bar);
    final names = ['Rotate left', 'Rotate right', 'Duplicate', 'Extract', 'Delete'];
    for (final n in names) {
      expect(tip(n), findsOneWidget, reason: '$n: tooltip / long press');
      expect(find.text(n), findsNothing, reason: '$n: no permanent label');
      final r = t.getRect(tip(n));
      expect(r.height, greaterThanOrEqualTo(48), reason: '$n: 48 dp target');
      expect(r.width, greaterThanOrEqualTo(48), reason: '$n: 48 dp target');
      expect(r.height, lessThanOrEqualTo(48.5), reason: 'one compact row (was icon + label, ~60 dp)');
    }
    SemanticsNode node(String n) => t.getSemantics(find.descendant(of: bar, matching: find.bySemanticsLabel(n)));
    expect(node('Rotate right'), isSemantics(isButton: true, hasEnabledState: true, isEnabled: false), reason: 'nothing selected yet');
    expect(node('Extract'), isSemantics(hasToggledState: true, isToggled: false));

    for (final n in ['Select all', 'Save', 'Add files / merge', 'Insert blank page']) {
      expect(t.getRect(find.bySemanticsLabel(n)).height, greaterThanOrEqualTo(48), reason: '$n: 36 dp visual in a 48 dp target (#69)');
    }
    // Select all is an icon now (its name on the tooltip): a 36 dp square drawn in a 48 x 48 target.
    expect(find.text('Select all'), findsNothing);
    expect(find.byTooltip('Select all'), findsOneWidget);
    final sa = t.getRect(find.bySemanticsLabel('Select all'));
    expect(sa.width, greaterThanOrEqualTo(48));
    expect(t.getSize(find.descendant(of: find.byTooltip('Select all'), matching: find.byType(Material)).first), const Size(36, 36), reason: 'drawn small');
    // The band under the drawn button answers too.
    await t.tapAt(Offset(sa.center.dx, sa.bottom - 2));
    await t.pump();
    expect(find.byTooltip('Clear'), findsOneWidget, reason: 'a tap 4 dp under the drawn button selected all pages');
    await t.tapAt(Offset(sa.center.dx, sa.bottom - 2));
    await t.pump();
    expect(find.byTooltip('Select all'), findsOneWidget);
    // A screen reader's double tap reaches the action (the old pills' label came from their text only).
    _srTap(t.getSemantics(find.bySemanticsLabel('Select all')));
    await t.pump();
    expect(find.byTooltip('Clear'), findsOneWidget);
    await t.tap(find.byTooltip('Clear'));
    await t.pump();

    await t.tap(find.byTooltip('Select all'));
    await t.pump();
    expect(node('Rotate right'), isSemantics(isEnabled: true));
    await t.tap(tip('Rotate right'));
    await t.pump();
    expect(t.getSemantics(find.bySemanticsLabel('Undo')), isSemantics(isEnabled: true), reason: 'the rotation was applied');
    await t.tap(tip('Extract'));
    await t.pump();
    expect(node('Extract'), isSemantics(hasToggledState: true, isToggled: true));
    semantics.dispose();
    await _close(t);
  }, skip: !pdfium.existsSync());

  testWidgets('Annotate tool strip: icons with tooltips, only the tool in use named, 48 dp', (t) async {
    final semantics = t.ensureSemantics();
    await open(t, (id) => EditorWorkspace(docId: id, mode: EditorMode.annotate));
    final strip = find.ancestor(of: find.byTooltip('Underline'), matching: find.byType(ListView)).first;
    await _idle(t, rounds: 80, until: find.byTooltip('Underline'));
    Finder inStrip(Finder f) => find.descendant(of: strip, matching: f);
    final names = ['Highlight', 'Underline', 'Pen', 'Note'];
    for (final n in names) {
      expect(inStrip(find.byTooltip(n)), findsOneWidget, reason: '$n: tooltip / long press');
      expect(inStrip(find.bySemanticsLabel(n)), findsOneWidget, reason: '$n: screen-reader label');
      final r = t.getRect(inStrip(find.byTooltip(n)));
      expect(r.width >= 48 && r.height >= 48, isTrue, reason: '$n: 48 dp target, got ${r.size}');
    }
    expect(inStrip(find.text('Highlight')), findsOneWidget, reason: 'the tool in use is named');
    for (final n in names.skip(1)) {
      expect(inStrip(find.text(n)), findsNothing, reason: '$n: no permanent label');
    }
    expect(t.getRect(strip).height, closeTo(48, .5), reason: 'was 56 with an icon over a label');

    _srTap(t.getSemantics(inStrip(find.bySemanticsLabel('Pen'))));
    await _idle(t, rounds: 4);
    expect(inStrip(find.text('Pen')), findsOneWidget, reason: 'a screen-reader tap picks the tool');
    expect(inStrip(find.text('Highlight')), findsNothing);
    expect(t.getSemantics(inStrip(find.bySemanticsLabel('Pen'))), isSemantics(isSelected: true, isButton: true));
    semantics.dispose();
    await _close(t);
  }, skip: !pdfium.existsSync());

  testWidgets('Add Image view buttons: icons with tooltips in 48 dp targets, no text labels', (t) async {
    final semantics = t.ensureSemantics();
    await open(t, (id) => AddImageScreen(docId: id, pickOnOpen: false));
    await _idle(t, rounds: 80, until: find.byTooltip('Reset view'));
    for (final n in ['Reset view', 'Fit image']) {
      expect(find.byTooltip(n), findsOneWidget, reason: n);
      expect(find.text(n), findsNothing, reason: '$n: no permanent label');
      final r = t.getRect(find.bySemanticsLabel(n));
      expect(r.width >= 48 && r.height >= 48, isTrue, reason: '$n: 48 dp target, got ${r.size}');
    }
    expect(t.getSemantics(find.bySemanticsLabel('Fit image')), isSemantics(isButton: true, hasEnabledState: true, isEnabled: false), reason: 'no picture yet');
    expect(t.getSemantics(find.bySemanticsLabel('Reset view')), isSemantics(isButton: true, isEnabled: true, hasTapAction: true));
    semantics.dispose();
    await _close(t);
  }, skip: !pdfium.existsSync());
}

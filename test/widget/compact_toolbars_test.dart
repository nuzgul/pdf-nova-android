// Round 8 #12 / #69: the remaining labelled toolbars are compact icon toolbars. Edit PDF / Annotate's tool tabs show
// only the tool in use by name (the others: 48 dp icons with a tooltip and a screen-reader label, a 50 dp bar instead
// of 52); Organize's selection bar (rotate, duplicate, extract, delete) is one 48 dp row of icons with tooltips and
// labels, disabled until a page is selected, Extract exposed as a toggle.
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:pdf_nova/core/files/document_repository.dart';
import 'package:pdf_nova/features/page_organizer/organize_screen.dart';
import 'package:pdf_nova/features/pdf_editor/editor_workspace.dart';
import 'package:pdf_nova/features/pdf_editor/page_edit_canvas.dart';
import 'package:pdfrx/pdfrx.dart';

import 'screen_harness.dart';

Future<void> _idle(WidgetTester t, {int rounds = 30, Finder? until}) async {
  for (var i = 0; i < rounds; i++) {
    if (until != null && until.evaluate().isNotEmpty) return;
    await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 30)));
    await t.pump(const Duration(milliseconds: 60));
  }
}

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

    await t.tap(find.text('Select all'));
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
}

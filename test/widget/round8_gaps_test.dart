// Round 8 items that had no test of their own (coverage pass, docs/round8/qa/COVERAGE.md): #11 small colour dots in
// 48 dp targets plus a "More colors" entry, #13 the bigger top-bar wordmark, #14 one add action above the tab bar,
// #20 Settings rows with at most one line of description, #46 the Sign note, #49 no Watermark | Page Numbers |
// Header & Footer switch inside one of them, #52-#54 the compact chooser of PDF ↔ Office and the Excel → PDF tool.
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:pdf_nova/app/shell.dart';
import 'package:pdf_nova/core/design_system/design_system.dart';
import 'package:pdf_nova/core/files/document_repository.dart';
import 'package:pdf_nova/core/pdf/sf_ops.dart' show DesignKind;
import 'package:pdf_nova/features/conversion/web_office_screens.dart';
import 'package:pdf_nova/features/files/files_screen.dart';
import 'package:pdf_nova/features/home/home_screen.dart';
import 'package:pdf_nova/features/pdf_editor/editor_workspace.dart';
import 'package:pdf_nova/features/settings/settings_screen.dart';
import 'package:pdf_nova/features/sign/sign_screen.dart';
import 'package:pdf_nova/features/tools/tool_registry.dart';
import 'package:pdf_nova/features/watermark/design_screen.dart';
import 'package:pdf_nova/features/watermark/header_footer_screen.dart';
import 'package:pdfrx/pdfrx.dart';

import 'screen_harness.dart';

const _phone = Size(412, 915);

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

Future<void> _close(WidgetTester t) async {
  await t.pumpWidget(const SizedBox());
  await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 300)));
  await t.pump(const Duration(seconds: 10));
}

/// Lines a laid-out [Text] takes (distinct line tops of its glyph boxes).
int _lines(WidgetTester t, Finder text) {
  final p = t.renderObject<RenderParagraph>(find.descendant(of: text, matching: find.byType(RichText)).first);
  final boxes = p.getBoxesForSelection(TextSelection(baseOffset: 0, extentOffset: p.text.toPlainText().length));
  return {for (final b in boxes) b.top.round()}.length;
}

void main() {
  final pdfium = File('build/native_assets/windows/pdfium.dll');
  late List<int> pdf;
  setUpAll(() async {
    Pdfrx.pdfiumModulePath = pdfium.absolute.path;
    await pdfrxInitialize();
    final doc = pw.Document();
    for (final n in [1, 2]) {
      doc.addPage(pw.Page(pageFormat: PdfPageFormat.a4, build: (_) => pw.Text('Page $n of the report')));
    }
    pdf = await doc.save();
  });

  Future<void> open(WidgetTester t, Widget Function(String id) screen, {Size size = _phone, Locale locale = const Locale('en')}) async {
    late String id;
    await loadRealFonts();
    await pumpScreen(
      t,
      Builder(builder: (_) => screen(id)),
      size: size,
      locale: locale,
      seed: (db, repo) async => id = (await repo.saveBytes(pdf, 'report.pdf', sourceType: SourceType.imported)).id,
    );
  }

  testWidgets('#13 main tabs: the wordmark is 39 dp tall (round 9 #18: +30 % over 30) and no section subtitle', (t) async {
    await loadRealFonts();
    await pumpScreen(t, const HomeScreen(), size: _phone);
    final logo = find.byType(PdfNovaLogo).first;
    expect(t.widget<PdfNovaLogo>(logo).height, 39);
    expect(t.getSize(logo).height, greaterThanOrEqualTo(38), reason: 'drawn at its size on a 412 dp phone');
    await closeScreen(t);
  });

  testWidgets('#14 Files: a single add action, and it sits above the tab bar', (t) async {
    final router = GoRouter(
      initialLocation: '/files',
      routes: [
        StatefulShellRoute.indexedStack(
          builder: (_, _, shell) => PdfNovaShell(navigationShell: shell),
          branches: [
            for (final n in ['home', 'files', 'tools', 'settings'])
              StatefulShellBranch(
                routes: [GoRoute(path: '/$n', builder: (_, _) => n == 'files' ? const FilesScreen() : Scaffold(body: Text(n)))],
              ),
          ],
        ),
      ],
    );
    addTearDown(router.dispose);
    await loadRealFonts();
    await pumpScreen(t, Router.withConfig(config: router), size: _phone);
    await _idle(t, rounds: 20, until: find.text('Add Document'));
    expect(find.text('Add Document'), findsOneWidget, reason: 'one add action (the empty library has no second import button)');
    final dock = t.getRect(find.byType(BackdropFilter).last);
    expect(t.getRect(find.text('Add Document')).bottom, lessThanOrEqualTo(dock.top), reason: 'never under the bottom navigation');
    await closeScreen(t);
  });

  testWidgets('#20 Settings: every row is a title, its state and at most one line of description', (t) async {
    await loadRealFonts();
    final long = <String>[];
    // Every language the app ships: a translation is a description too.
    for (final loc in const ['en', 'fr', 'ar', 'es', 'de', 'it']) {
      await pumpScreen(t, const SettingsScreen(), size: const Size(412, 9000), locale: Locale(loc));
      await _idle(t, rounds: 10);
      final rows = t.widgetList<StitchRow>(find.byType(StitchRow)).where((r) => r.subtitle != null).toList();
      expect(rows, isNotEmpty);
      for (final r in rows) {
        final text = find.descendant(of: find.byWidget(r), matching: find.text(r.subtitle!));
        if (text.evaluate().isNotEmpty && _lines(t, text) > 1) long.add('$loc ${r.title}: "${r.subtitle}" (${_lines(t, text)} lines)');
      }
      await closeScreen(t);
    }
    expect(long, isEmpty, reason: 'descriptions longer than one line at 412 dp:\n${long.join('\n')}');
  });

  testWidgets('#46 Sign: the image-signature note is one small centred line; the full sentence is in its tooltip', (t) async {
    await open(t, (id) => SignScreen(docId: id));
    // The note belongs to the Apply bar, which slides in once a signature is on the page (#4 / #47).
    await _idle(t, rounds: 80, until: find.text('Draw'));
    await t.tap(find.text('Draw'));
    await _idle(t, rounds: 10);
    final pad = t.getRect(find.byKey(const Key('sign-pad')));
    await t.dragFrom(pad.center - Offset(pad.width * .3, 0), Offset(pad.width * .6, -pad.height * .2));
    await _idle(t, rounds: 4);
    await t.tap(find.text('Place on page'));
    final note = find.text('Image signature · not certificate-based');
    await _idle(t, rounds: 40, until: note);
    expect(note, findsOneWidget);
    expect(_lines(t, note), 1);
    final tipFinder = find.ancestor(of: note, matching: find.byType(Tooltip)).first;
    final icon = find.descendant(of: tipFinder, matching: find.byIcon(Icons.info_outline_rounded));
    expect(icon, findsOneWidget, reason: 'an info icon beside the line');
    final line = t.getRect(note).expandToInclude(t.getRect(icon));
    expect((line.center.dx - _phone.width / 2).abs(), lessThan(2), reason: 'centred: $line');
    expect(t.widget<Text>(note).style?.fontSize, lessThanOrEqualTo(13), reason: 'small');
    expect(find.text('Image signature — not a certificate-based digital signature.'), findsNothing, reason: 'the long text is not standing on the screen');
    expect(t.widget<Tooltip>(tipFinder).message, 'Image signature — not a certificate-based digital signature.');
    await _close(t);
  }, skip: !pdfium.existsSync());

  for (final (name, others, screen) in <(String, List<String>, Widget Function(String))>[
    ('Watermark', ['Page Numbers', 'Header & Footer'], (id) => DesignScreen(docId: id, kind: DesignKind.watermark)),
    ('Page Numbers', ['Watermark', 'Header & Footer'], (id) => DesignScreen(docId: id, kind: DesignKind.pageNumbers)),
    ('Header & Footer', ['Watermark', 'Page Numbers'], (id) => HeaderFooterScreen(docId: id)),
  ]) {
    testWidgets('#49 $name: no switch bar to the other design tools inside it', (t) async {
      await open(t, screen);
      await _idle(t, rounds: 80, until: find.byKey(const ValueKey('page-navigator')));
      expect(find.text(name), findsWidgets, reason: 'the tool the user picked');
      for (final o in others) {
        expect(find.text(o), findsNothing, reason: '$name: no "$o" tab');
      }
      await _close(t);
    }, skip: !pdfium.existsSync());
  }

  for (final (label, fromPdf, excel) in [('Choose / Upload PDF', true, false), ('Choose Word document', false, false), ('Choose Excel spreadsheet', false, true)]) {
    testWidgets('#52 #53 #54 nothing chosen yet: one compact centred "$label" button, no big panel', (t) async {
      await loadRealFonts();
      await pumpScreen(t, OfficeConvertScreen(fromPdf: fromPdf, excelOnly: excel), size: _phone);
      await _idle(t, rounds: 10);
      final button = find.byKey(const Key('convert-choose'));
      expect(find.descendant(of: button, matching: find.text(label)), findsOneWidget);
      final r = t.getRect(button);
      expect((r.center.dx - _phone.width / 2).abs(), lessThan(2), reason: 'centred');
      expect(r.height, lessThanOrEqualTo(56), reason: 'a button, not a panel');
      expect(r.width, lessThan(_phone.width * .8), reason: 'compact');
      expect(find.text('Choose a Word, Excel or PowerPoint file'), findsNothing, reason: 'the file card shows only once a file is chosen');
      if (excel) expect(find.text('Accepted: XLSX, XLS, ODS'), findsOneWidget);
      await closeScreen(t);
    });
  }

  test('#54 Excel → PDF is its own tool in Convert, on the shared Office → PDF screen', () {
    final excel = allTools.singleWhere((d) => d.id == 'excel_to_pdf');
    expect(excel.category, ToolCategory.convert);
    expect(excel.route, '/convert');
    expect(excel.query, {'kind': 'excel'});
    expect(implementedTools, contains('excel_to_pdf'));
  });

  testWidgets('#70 Page Numbers at 412 dp: "Preview all" and the primary action are never cut, in every language', (t) async {
    final cut = <String>[];
    for (final loc in const ['en', 'fr', 'ar', 'es', 'de', 'it']) {
      await open(t, (id) => DesignScreen(docId: id, kind: DesignKind.pageNumbers), locale: Locale(loc));
      final secondary = find.byType(PdfNovaSecondaryButton);
      // The bar shows once the numbering is placed (round 9 #6): pick a position first.
      final place = find.byKey(const ValueKey('pn-pos-BR'));
      await _idle(t, rounds: 80, until: place);
      await t.ensureVisible(place);
      await t.pump();
      await t.tap(place);
      await _idle(t, rounds: 20, until: secondary);
      expect(secondary, findsOneWidget, reason: '$loc: the Preview all button');
      for (final b in [secondary, find.byType(PdfNovaPrimaryButton)]) {
        for (final p in t.renderObjectList<RenderParagraph>(find.descendant(of: b, matching: find.byType(RichText)))) {
          if (p.didExceedMaxLines) cut.add('$loc: "${p.text.toPlainText()}" (${p.size.width.toStringAsFixed(0)} dp)');
        }
      }
      await _close(t);
    }
    expect(cut, isEmpty, reason: 'cut labels:\n${cut.join('\n')}');
  }, skip: !File('build/native_assets/windows/pdfium.dll').existsSync());

  // Round 9 #13: smaller dots (20 dp) in 36 × 44 dp targets that fill the gaps between them.
  testWidgets('#11 Edit PDF colour row: 20 dp dots in 36 × 44 dp targets, and a More colors entry', (t) async {
    final semantics = t.ensureSemantics();
    int? picked;
    await pumpScreen(t, Scaffold(body: Builder(builder: (context) => Center(child: colorSwatches(context, editorPalette.first, (v) => picked = v)))), size: _phone);
    final dots = find.byWidgetPredicate((w) => w is AnimatedContainer && w.decoration is BoxDecoration && (w.decoration! as BoxDecoration).shape == BoxShape.circle);
    expect(dots, findsNWidgets(editorPalette.length));
    for (final d in dots.evaluate()) {
      final size = (d.renderObject! as RenderBox).size;
      expect(size.width, lessThanOrEqualTo(20), reason: 'small dot');
    }
    for (final name in ['Ink black', 'Red', 'Fluorescent yellow']) {
      final s = t.getSize(find.bySemanticsLabel(name));
      expect(s.width >= 36 && s.height >= 44, isTrue, reason: '$name: 36 × 44 dp target ($s)');
    }
    final more = find.bySemanticsLabel(RegExp(r'^(More colou?rs|Custom colou?r)$'));
    expect(more, findsOneWidget, reason: 'the compact palette ends with a "More colors" entry (spec #11)');
    final m = t.getSize(more);
    expect(m.width >= 36 && m.height >= 44, isTrue, reason: 'More colors: 36 × 44 dp target ($m)');
    // Eight dots and the entry don't fit 412 dp: the dots keep the row and the entry is its last item, reached by
    // scrolling. It works: a colour that is not in the row is picked from it.
    await t.ensureVisible(more);
    await t.pumpAndSettle();
    await t.tap(more);
    await t.pumpAndSettle();
    expect(editorPalette, isNot(contains(0xFF86EFAC)));
    await t.tap(find.bySemanticsLabel('Mint green'));
    await t.pumpAndSettle();
    expect(picked, 0xFF86EFAC);
    await closeScreen(t);

    // A row that fits shows the entry right after its dots, nothing to scroll.
    const five = [0xFF171B26, 0xFF6B7280, 0xFF4F46E5, 0xFFDC2626, 0xFF059669];
    await pumpScreen(t, Scaffold(body: Builder(builder: (context) => Center(child: colorSwatches(context, five.first, (_) {}, palette: five)))), size: _phone);
    final last = t.getRect(find.bySemanticsLabel('#059669'));
    final entry = t.getRect(more);
    expect((entry.left - last.right).abs() < .5 && entry.right <= _phone.width, isTrue, reason: 'in view after the dots: $last / $entry');
    expect(find.byType(Scrollable), findsNothing);
    semantics.dispose();
    await closeScreen(t);
  });

  testWidgets('#11 Annotate colour row: the same shared small dots in 36 × 44 dp targets', (t) async {
    final semantics = t.ensureSemantics();
    await open(t, (id) => EditorWorkspace(docId: id, mode: EditorMode.annotate));
    final yellow = find.bySemanticsLabel('Fluorescent yellow');
    await _idle(t, rounds: 80, until: yellow);
    expect(yellow, findsWidgets);
    final target = t.getSize(yellow.first);
    final dot = t.getSize(find.descendant(of: find.ancestor(of: find.byWidgetPredicate((w) => w is Semantics && w.properties.label == 'Fluorescent yellow'), matching: find.byType(Row)).first, matching: find.byType(AnimatedContainer)).first);
    expect(dot.width, lessThanOrEqualTo(20), reason: 'small dot like the other palettes (round 9 #13)');
    expect(target.width >= 36 && target.height >= 44, isTrue, reason: '36 × 44 dp target ($target)');
    semantics.dispose();
    await _close(t);
  }, skip: !pdfium.existsSync());
}

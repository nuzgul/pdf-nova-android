// Round 9 on Watermark, Stamps, Page Numbers and Header & Footer: opening a tool changes nothing and offers nothing to
// apply (#6 / #10 / #34); the first real change brings Apply; placed objects carry the shared controls (#16);
// Header & Footer has compact [ Left ] [ Center ] [ Right ] tabs (#9); Page Numbers recognises the numbering PDF NOVA
// added before, preloads it and replaces it — proven on real files (#7).
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pdf/pdf.dart' show PdfPageFormat;
import 'package:pdf/widgets.dart' as pw;
import 'package:pdf_nova/core/design_system/design_system.dart';
import 'package:pdf_nova/core/files/document_repository.dart';
import 'package:pdf_nova/core/pdf/sf_ops.dart' show DesignKind;
import 'package:pdf_nova/features/tools/tool_scaffold.dart';
import 'package:pdf_nova/features/watermark/design_screen.dart';
import 'package:pdf_nova/features/watermark/header_footer_screen.dart';
import 'package:pdfrx/pdfrx.dart';

import '../e2e/e2e_helpers.dart' show texts, wordRect;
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

/// Three A4 pages whose own text has no digits, so every number in an output is a page number.
Future<Uint8List> _threePages() {
  final doc = pw.Document();
  for (final n in ['one', 'two', 'three']) {
    doc.addPage(pw.Page(pageFormat: PdfPageFormat.a4, build: (_) => pw.Text('Chapter $n of the report')));
  }
  return doc.save();
}

const _size = Size(412, 915);
final _apply = find.byType(PdfNovaPrimaryButton);

Future<void> _open(WidgetTester t, Uint8List bytes, Widget Function(String id) screen, {Finder? until}) async {
  await loadRealFonts();
  late String id;
  await pumpScreen(
    t,
    Builder(builder: (_) => screen(id)),
    size: _size,
    seed: (db, repo) async => id = (await repo.saveBytes(bytes, 'report.pdf', sourceType: SourceType.imported)).id,
  );
  await _idle(t, rounds: 120, until: until ?? find.byKey(const ValueKey('page-nav-next')));
}

Future<void> _tap(WidgetTester t, Finder f) async {
  // The settings list builds lazily: bring a control that scrolled far away back first.
  bool missing() {
    try {
      return f.evaluate().isEmpty;
    } on StateError {
      return true; // a `.first` finder with nothing to pick yet
    }
  }

  for (final dy in [300.0, -300.0]) {
    for (var i = 0; i < 12 && missing(); i++) {
      await t.drag(find.byType(ListView), Offset(0, dy));
      await t.pump();
    }
  }
  await t.ensureVisible(f);
  await t.pump();
  await t.tap(f);
  await _idle(t, rounds: 6);
}

/// The tool's own Apply, as the action bar runs it (without the save step): the output bytes.
Future<Uint8List> _run(WidgetTester t) async {
  final out = await t.runAsync(() => t.widget<ToolScaffold>(find.byType(ToolScaffold)).run(ToolProgress((_, _, _) {})));
  return Uint8List.fromList(out!.files.single.bytes!);
}

/// Every page's numbers (each page's own text has none).
Future<List<List<String>>> _numbers(WidgetTester t, Uint8List pdf) async => [for (final s in (await t.runAsync(() => texts(pdf)))!) RegExp(r'\d+').allMatches(s).map((m) => m[0]!).toList()];

void main() {
  late Uint8List three;
  setUpAll(() async {
    Pdfrx.pdfiumModulePath = File('build/native_assets/windows/pdfium.dll').absolute.path;
    await pdfrxInitialize();
    three = await _threePages();
  });

  testWidgets('Header & Footer opens with nothing inserted and no Apply; typing in the footer brings Apply, clearing it hides it (#10)', (t) async {
    await _open(t, three, (id) => HeaderFooterScreen(docId: id));
    HeaderFooterPreview preview() => t.widget<HeaderFooterPreview>(find.byType(HeaderFooterPreview));
    expect(preview().spec.isEmpty, isTrue, reason: 'opening inserts nothing (was: file name, Page X of Y, date in the footer)');
    expect(_apply, findsNothing, reason: 'nothing changed: no Apply, no reserved bar');
    expect(find.text('report.pdf'), findsNothing, reason: 'no file-name repetition under the page');
    expect(find.text('Changes show at once on every selected page'), findsNothing, reason: 'no description under the page');

    // [ Left ] [ Center ] [ Right ] side by side, the field below edits the chosen zone (#9).
    final tabs = find.byKey(const Key('hf-zone-tabs'));
    final labels = [
      for (final s in ['Left', 'Center', 'Right']) t.getCenter(find.descendant(of: tabs, matching: find.text(s))),
    ];
    expect(labels[0].dy, labels[1].dy, reason: 'one row');
    expect(labels[1].dy, labels[2].dy);
    expect(labels[0].dx < labels[1].dx && labels[1].dx < labels[2].dx, isTrue);
    expect(t.getSize(tabs).height, lessThan(56), reason: 'compact');
    expect(find.byType(TextField).evaluate().where((e) => (e.widget as TextField).decoration?.hintText == 'Enter footer text'), hasLength(1), reason: 'one field: the chosen zone');

    final field = find.byWidgetPredicate((w) => w is TextField && w.decoration?.hintText == 'Enter footer text');
    await t.ensureVisible(field);
    await t.enterText(field, 'Draft for review');
    await _idle(t, rounds: 10, until: _apply);
    expect(_apply, findsOneWidget, reason: 'a real change: Apply slides in');
    expect(preview().spec.footer[1].text, 'Draft for review', reason: 'the centre zone is edited first');

    await t.enterText(field, '');
    await _idle(t, rounds: 10);
    expect(_apply, findsNothing, reason: 'back to nothing: nothing to apply');

    await _tap(t, find.descendant(of: tabs, matching: find.text('Right')));
    await t.enterText(field, 'ACME');
    await _idle(t, rounds: 6);
    expect(preview().spec.footer.map((z) => z.text).toList(), ['', '', 'ACME'], reason: 'the Right tab edits the right zone');
    expect(_apply, findsOneWidget);
    await closeScreen(t);
  }, timeout: const Timeout(Duration(minutes: 2)));

  testWidgets('Watermark: nothing until a preset is chosen, then Apply and the object controls; deleting it hides Apply', (t) async {
    await _open(t, three, (id) => DesignScreen(docId: id, kind: DesignKind.watermark));
    expect(_apply, findsNothing);
    expect(find.byKey(const Key('object-delete')), findsNothing, reason: 'nothing placed on open');
    expect(find.text('report.pdf'), findsNothing, reason: 'no file-name row under the page');

    await _tap(t, find.text('CONFIDENTIAL').first);
    expect(_apply, findsOneWidget, reason: 'choosing the watermark is the change');
    for (final k in ['object-delete', 'object-resize', 'object-rotate']) {
      expect(find.byKey(Key(k)), findsOneWidget, reason: '$k on the watermark (#16)');
    }
    await t.tap(find.byKey(const Key('object-delete')));
    await _idle(t, rounds: 6);
    expect(find.byKey(const Key('object-delete')), findsNothing);
    expect(_apply, findsNothing, reason: 'no watermark left: nothing to apply');
    await closeScreen(t);
  }, timeout: const Timeout(Duration(minutes: 2)));

  testWidgets('Stamps: nothing placed on open; a stamp tile places it with delete / resize / tilt, and Apply appears', (t) async {
    await _open(t, three, (id) => DesignScreen(docId: id, kind: DesignKind.stamp));
    expect(_apply, findsNothing);
    expect(find.byKey(const Key('object-resize')), findsNothing);
    await _tap(t, find.bySemanticsLabel('APPROVED'));
    expect(_apply, findsOneWidget, reason: 'picking a stamp is the change');
    for (final k in ['object-delete', 'object-resize', 'object-rotate']) {
      expect(find.byKey(Key(k)), findsOneWidget, reason: '$k on the stamp (#16)');
    }
    await closeScreen(t);
  }, timeout: const Timeout(Duration(minutes: 2)));

  testWidgets('Page Numbers on a PDF numbered by another app: a notice, nothing selected as existing, nothing to apply (#8)', (t) async {
    final doc = pw.Document();
    for (var i = 1; i <= 3; i++) {
      doc.addPage(
        pw.Page(
          pageFormat: PdfPageFormat.a4,
          build: (_) => pw.Column(
            children: [
              pw.Text('Chapter text'),
              pw.Spacer(),
              pw.Center(child: pw.Text('- $i -')),
            ],
          ),
        ),
      );
    }
    await _open(t, await doc.save(), (id) => DesignScreen(docId: id, kind: DesignKind.pageNumbers));
    await _idle(t, rounds: 40, until: find.byKey(const ValueKey('pn-foreign')));
    expect(find.byKey(const ValueKey('pn-foreign')), findsOneWidget);
    expect(find.byKey(const ValueKey('pn-existing')), findsNothing, reason: 'not PDF NOVA numbering: nothing to replace');
    expect(_apply, findsNothing);
    await closeScreen(t);
  }, timeout: const Timeout(Duration(minutes: 2)));

  testWidgets('Page Numbers on a real 3-page PDF: numbered, reopened (found, preloaded, no Apply), moved top right from 5, replaced (#7)', (t) async {
    // 1. Number it with the tool: bottom left, from 3.
    await _open(t, three, (id) => DesignScreen(docId: id, kind: DesignKind.pageNumbers));
    expect(_apply, findsNothing, reason: 'opening is not a change');
    expect(find.byKey(const ValueKey('pn-existing')), findsNothing);
    await _tap(t, find.byKey(const ValueKey('pn-pos-BL')));
    expect(_apply, findsOneWidget, reason: 'placing the numbers is the change');
    await _tap(t, find.byKey(const ValueKey('stepper-plus')).first);
    await _tap(t, find.byKey(const ValueKey('stepper-plus')).first);
    final first = await _run(t);
    expect(await _numbers(t, first), [
      ['3'],
      ['4'],
      ['5'],
    ]);
    await closeScreen(t);

    // 2. Reopen the output: PDF NOVA's numbering is found and is what the tool edits; nothing to apply yet.
    await _open(
      t,
      first,
      (id) => DesignScreen(docId: id, kind: DesignKind.pageNumbers),
      until: find.byKey(const ValueKey('pn-existing')),
    );
    await _idle(t, rounds: 20, until: find.byKey(const ValueKey('page-nav-next')));
    expect(find.byKey(const ValueKey('pn-existing')), findsOneWidget, reason: 'existing numbering recognised');
    expect(_apply, findsNothing, reason: 'nothing changed yet');
    expect(find.text('Bottom left'), findsOneWidget, reason: 'its position preloaded');
    await t.dragUntilVisible(find.text('Start numbering from'), find.byType(ListView), const Offset(0, -150));
    await t.pump();
    final startStepper = find.ancestor(of: find.byKey(const ValueKey('stepper-plus')).first, matching: find.byType(Row)).first;
    expect(
      find.descendant(of: startStepper, matching: find.text('3')),
      findsOneWidget,
      reason: 'its starting number preloaded',
    );
    await _tap(t, find.byKey(const ValueKey('pn-pos-BL')));
    expect(_apply, findsNothing, reason: 'choosing the same position again is not a change');

    // 3. Top right, from 5: Apply replaces the old numbers.
    await _tap(t, find.byKey(const ValueKey('pn-pos-TR')));
    expect(_apply, findsOneWidget);
    await _tap(t, find.byKey(const ValueKey('stepper-plus')).first);
    await _tap(t, find.byKey(const ValueKey('stepper-plus')).first);
    final second = await _run(t);
    expect(await _numbers(t, second), [
      ['5'],
      ['6'],
      ['7'],
    ], reason: 'exactly one number per page, the new ones; the old 3, 4, 5 are gone');
    final r = (await t.runAsync(() => wordRect(second, '6', page: 1)))!;
    expect(r.left, greaterThan(595 * .75), reason: 'top right: $r');
    expect(r.top, lessThan(842 * .15));
    await closeScreen(t);
  }, timeout: const Timeout(Duration(minutes: 3)));
}

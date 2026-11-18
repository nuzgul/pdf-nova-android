// Round 8 #48 / #2, round 9 #1–6 on the page tools: the live preview comes first and big, the side page navigation
// (‹ 1 … 2 ›) and the "n / N" counter float on the page canvas (no row of their own), the full-screen control sits in
// the canvas's top-right corner, full screen gives the page the whole screen and keeps the page, and the primary
// action stays hidden until a real change.
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:pdf_nova/core/design_system/design_system.dart';
import 'package:pdf_nova/core/files/document_repository.dart';
import 'package:pdf_nova/core/pdf/sf_ops.dart' show DesignKind;
import 'package:pdf_nova/features/page_organizer/crop_screen.dart';
import 'package:pdf_nova/features/pdf_editor/add_image_screen.dart';
import 'package:pdf_nova/features/pdf_editor/whiteout_screen.dart';
import 'package:pdf_nova/features/pdf_tools/page_boxes_screens.dart';
import 'package:pdf_nova/features/pdf_tools/pdf_tools_screens.dart';
import 'package:pdf_nova/features/watermark/design_screen.dart';
import 'package:pdf_nova/features/watermark/header_footer_screen.dart';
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

Future<Uint8List> _twoPages() {
  final doc = pw.Document();
  for (final n in [1, 2]) {
    doc.addPage(pw.Page(pageFormat: PdfPageFormat.a4, build: (_) => pw.Text('Page $n of the report')));
  }
  return doc.save();
}

const _size = Size(412, 915);

Future<String> _open(WidgetTester t, Widget Function(String id) screen) async {
  await loadRealFonts(); // real text widths (the test font's boxes overflow tight tiles that fit on a phone)
  final bytes = await t.runAsync(_twoPages);
  late String id;
  await pumpScreen(
    t,
    Builder(builder: (_) => screen(id)),
    size: _size,
    seed: (db, repo) async => id = (await repo.saveBytes(bytes!, 'report.pdf', sourceType: SourceType.imported)).id,
  );
  return id;
}

Future<void> _close(WidgetTester t) async {
  await t.pumpWidget(const SizedBox());
  await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 300)));
  await t.pump(const Duration(seconds: 2));
}

void main() {
  setUpAll(() async {
    Pdfrx.pdfiumModulePath = File('build/native_assets/windows/pdfium.dll').absolute.path;
    await pdfrxInitialize();
  });

  // Every page tool: nothing to apply until the user changes something (round 9 #6 / #34).
  final cases = <({String name, Widget Function(String id) screen})>[
    (name: 'Watermark', screen: (id) => DesignScreen(docId: id, kind: DesignKind.watermark)),
    (name: 'Page Numbers', screen: (id) => DesignScreen(docId: id, kind: DesignKind.pageNumbers)),
    (name: 'Stamps', screen: (id) => DesignScreen(docId: id, kind: DesignKind.stamp)),
    (name: 'Header & Footer', screen: (id) => HeaderFooterScreen(docId: id)),
    (name: 'Letterhead', screen: (id) => LetterheadScreen(docId: id)),
    (name: 'Grayscale proof', screen: (id) => RecolorScreen(docId: id)),
    (name: 'Resize pages', screen: (id) => ResizePagesScreen(docId: id)),
    (name: 'Crop', screen: (id) => CropScreen(docId: id)),
    (name: 'Whiteout', screen: (id) => WhiteoutScreen(docId: id)),
    (name: 'Add Image', screen: (id) => AddImageScreen(docId: id, pickOnOpen: false)),
    (name: 'Add Link', screen: (id) => AddLinksScreen(docId: id)),
  ];

  for (final c in cases) {
    testWidgets('${c.name}: big page first, side navigation + counter + full-screen control on the canvas, no action before a change', (t) async {
      await _open(t, c.screen);
      final pane = find.byKey(const ValueKey('page-preview'));
      final next = find.descendant(of: pane, matching: find.byKey(const ValueKey('page-nav-next')));
      final prev = find.descendant(of: pane, matching: find.byKey(const ValueKey('page-nav-prev')));
      await _idle(t, rounds: 80, until: next);
      expect(next, findsOneWidget, reason: 'the side navigation floats on the page canvas');
      expect(prev, findsOneWidget);
      expect(find.byKey(const ValueKey('page-navigator')), findsNothing, reason: 'no navigation row any more');
      final p = t.getRect(pane);
      expect(p.top, lessThan(130), reason: 'the preview comes first, right under the header');
      expect(p.height, greaterThan(_size.height * .45), reason: 'a big page');
      // Vertically centred on the page's sides.
      expect((t.getCenter(next).dy - p.center.dy).abs(), lessThan(4));
      expect(t.getCenter(prev).dx, lessThan(p.center.dx));
      expect(t.getCenter(next).dx, greaterThan(p.center.dx));
      // Top-right corner of the canvas: counter + full-screen control.
      final focus = find.descendant(of: pane, matching: find.byKey(const Key('doc-focus')));
      expect(focus, findsOneWidget, reason: 'the full-screen control belongs to the page canvas');
      expect(t.getRect(focus).top, lessThan(p.top + 60));
      expect(t.getRect(focus).right, greaterThan(p.right - 60));
      expect(find.descendant(of: pane, matching: find.text('1 / 2')), findsOneWidget);
      expect(find.byType(PdfNovaPrimaryButton), findsNothing, reason: 'nothing to apply before a change');

      await t.tap(next);
      await pumpUntil(t, () => find.descendant(of: pane, matching: find.text('2 / 2')).evaluate().isNotEmpty);
      await _idle(t, rounds: 8);
      expect(find.descendant(of: pane, matching: find.text('2 / 2')), findsOneWidget);
      expect(find.byType(PdfNovaPrimaryButton), findsNothing, reason: 'turning a page is not a change');

      await t.tap(focus);
      await _idle(t, rounds: 8);
      expect(find.byType(PdfNovaFlowHeader), findsNothing, reason: 'header hidden');
      expect(find.byKey(const Key('doc-focus-exit')), findsOneWidget);
      expect(find.byType(PdfNovaPrimaryButton), findsNothing, reason: 'action bar hidden');
      expect(t.getRect(pane).height, greaterThan(_size.height * .85), reason: 'the page gets the whole screen');
      expect(find.text('2 / 2'), findsOneWidget, reason: 'same page');

      await t.tap(find.byKey(const Key('doc-focus-exit')));
      await _idle(t, rounds: 8);
      expect(find.byType(PdfNovaFlowHeader), findsOneWidget, reason: 'header back');
      expect(find.text('2 / 2'), findsOneWidget);
      await _close(t);
    }, timeout: const Timeout(Duration(minutes: 2)));
  }

  testWidgets('Letterhead: the named header is drawn behind the page live, and Apply appears with the name', (t) async {
    await _open(t, (id) => LetterheadScreen(docId: id));
    final preview = find.byKey(const ValueKey('letterhead-preview'));
    await _idle(t, rounds: 80, until: preview);
    expect(find.byType(PdfNovaPrimaryButton), findsNothing);
    await t.enterText(find.byType(TextField).first, 'ACME Corporation');
    // The generated letterhead page shows up behind the page (debounced, built off the UI thread).
    await _idle(
      t,
      rounds: 120,
      until: find.descendant(of: preview, matching: find.byType(PdfPageView)),
    );
    expect(
      find.descendant(of: preview, matching: find.byType(PdfPageView)),
      findsOneWidget,
      reason: 'letterhead layer',
    );
    await _idle(t, rounds: 20);
    final page = t.widget<RawImage>(find.descendant(of: preview, matching: find.byType(RawImage)).last);
    expect(page.image, isNotNull, reason: "the page's own content is drawn over it");
    expect(find.byType(PdfNovaPrimaryButton), findsOneWidget, reason: 'Apply slides in once there is a letterhead');
    await _close(t);
  }, timeout: const Timeout(Duration(minutes: 2)));

  testWidgets('Letterhead: a saved design (My designs) is Pro: Free sees PRO and the Pro offer, nothing applied', (t) async {
    await _open(t, (id) => LetterheadScreen(docId: id));
    await _idle(t, rounds: 80, until: find.byKey(const ValueKey('letterhead-preview')));
    final option = find.text('My designs');
    await t.ensureVisible(option);
    await t.pump();
    expect(find.text('A design saved in My designs, placed behind every page'), findsOneWidget);
    expect(find.text('PRO'), findsOneWidget);
    await t.tap(option);
    await t.pump();
    await t.pump(const Duration(milliseconds: 400));
    expect(find.text('My designs are Pro'), findsOneWidget);
    expect(find.byType(PdfNovaPrimaryButton), findsNWidgets(1), reason: "only the offer's button: Apply stays hidden");
    await _close(t);
  }, timeout: const Timeout(Duration(minutes: 2)));
}

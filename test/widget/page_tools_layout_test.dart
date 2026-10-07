// Round 8 #48 / #3 / #2 / #4 on the remaining page tools: the live preview comes first, the page navigator floats
// in the preview (no row of its own), full-screen focus gives the page the whole screen and keeps the page, and the
// primary action waits for a change only where the defaults are not already something to apply.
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
  for (var i = 0; i < rounds; i++) {
    if (until != null && until.evaluate().isNotEmpty) return;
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

  // hidden: the primary action waits for a first change (nothing to apply with the defaults).
  final cases = <({String name, Widget Function(String id) screen, bool hidden})>[
    (name: 'Watermark', screen: (id) => DesignScreen(docId: id, kind: DesignKind.watermark), hidden: false),
    (name: 'Page Numbers', screen: (id) => DesignScreen(docId: id, kind: DesignKind.pageNumbers), hidden: false),
    (name: 'Stamps', screen: (id) => DesignScreen(docId: id, kind: DesignKind.stamp), hidden: false),
    (name: 'Header & Footer', screen: (id) => HeaderFooterScreen(docId: id), hidden: false),
    (name: 'Letterhead', screen: (id) => LetterheadScreen(docId: id), hidden: true),
    (name: 'Grayscale proof', screen: (id) => RecolorScreen(docId: id), hidden: false),
    (name: 'Resize pages', screen: (id) => ResizePagesScreen(docId: id), hidden: false),
    (name: 'Crop', screen: (id) => CropScreen(docId: id), hidden: false),
    (name: 'Whiteout', screen: (id) => WhiteoutScreen(docId: id), hidden: true),
    (name: 'Add Image', screen: (id) => AddImageScreen(docId: id, pickOnOpen: false), hidden: true),
    (name: 'Add Link', screen: (id) => AddLinksScreen(docId: id), hidden: true),
  ];

  for (final c in cases) {
    testWidgets('${c.name}: preview first, navigator floating under the page, full screen keeps the page', (t) async {
      await _open(t, c.screen);
      final nav = find.byKey(const ValueKey('page-navigator'));
      await _idle(t, rounds: 80, until: nav);
      final pane = find.byKey(const ValueKey('page-preview'));
      expect(
        find.descendant(of: pane, matching: nav),
        findsOneWidget,
        reason: 'the navigator floats in the preview, no row of its own',
      );
      final p = t.getRect(pane);
      expect(p.top, lessThan(140), reason: 'the preview comes first, right under the header');
      expect(p.height, greaterThan(_size.height * .35), reason: 'a big page');
      expect(t.getRect(nav).bottom, lessThanOrEqualTo(p.bottom + .5));
      expect(find.byType(PdfNovaPrimaryButton), c.hidden ? findsNothing : findsOneWidget, reason: c.hidden ? 'nothing to apply before a change' : 'the defaults are already a valid action');

      await t.tap(find.descendant(of: nav, matching: find.byTooltip('Next page')));
      await _idle(t, rounds: 8);
      expect(find.descendant(of: nav, matching: find.text('2 / 2')), findsOneWidget);

      await t.tap(find.byKey(const Key('doc-focus')));
      await _idle(t, rounds: 8);
      expect(find.byKey(const Key('doc-focus')), findsNothing, reason: 'header hidden');
      expect(find.byKey(const Key('doc-focus-exit')), findsOneWidget);
      expect(find.byType(PdfNovaPrimaryButton), findsNothing, reason: 'action bar hidden');
      expect(t.getRect(pane).height, greaterThan(_size.height * .85), reason: 'the page gets the whole screen');
      expect(find.text('2 / 2'), findsOneWidget, reason: 'same page');

      await t.tap(find.byKey(const Key('doc-focus-exit')));
      await _idle(t, rounds: 8);
      expect(find.byKey(const Key('doc-focus')), findsOneWidget, reason: 'header back');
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

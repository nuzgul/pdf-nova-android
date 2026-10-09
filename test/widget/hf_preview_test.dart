import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pdf_nova/core/design_system/design_system.dart';
import 'package:pdf_nova/core/files/document_repository.dart';
import 'package:pdf_nova/core/pdf/header_footer.dart';
import 'package:pdf_nova/features/tools/workspace_ui.dart' show PinchZoomArea;
import 'package:pdf_nova/features/watermark/header_footer_screen.dart';
import 'package:pdf_nova/l10n/generated/app_localizations.dart';
import 'package:pdf/pdf.dart' show PdfPageFormat;
import 'package:pdf/widgets.dart' as pw;
import 'package:pdfrx/pdfrx.dart';

import 'screen_harness.dart';

void main() {
  final pdfium = File('build/native_assets/windows/pdfium.dll');
  late PdfDocument doc;
  late PdfDocument twoPages;
  late List<int> twoPageBytes;

  setUpAll(() async {
    Pdfrx.pdfiumModulePath = pdfium.absolute.path;
    await pdfrxInitialize();
    final pdf = pw.Document()..addPage(pw.Page(pageFormat: PdfPageFormat.a4, build: (_) => pw.Text('Body')));
    doc = await PdfDocument.openData(await pdf.save());
    final two = pw.Document();
    for (final n in [1, 2]) {
      two.addPage(pw.Page(pageFormat: PdfPageFormat.a4, build: (_) => pw.Text('Page $n')));
    }
    twoPageBytes = await two.save();
    twoPages = await PdfDocument.openData(Uint8List.fromList(twoPageBytes));
  });
  tearDownAll(() {
    doc.dispose();
    twoPages.dispose();
  });

  Widget preview({required bool header, required bool focused}) => MaterialApp(
    theme: buildPdfNovaTheme(Brightness.light),
    home: Scaffold(
      body: Align(
        alignment: Alignment.topLeft,
        child: SizedBox(
          key: const Key('box'),
          width: 360,
          height: 220,
          child: HeaderFooterPreview(pdf: doc, pageIndex: 0, spec: const HeaderFooterSpec(), header: header, zone: 1, focused: focused),
        ),
      ),
    ),
  );

  Rect page(WidgetTester t) => t.getRect(find.byType(PdfPageView));

  testWidgets('whole page by default; Header zooms to the top band at full width, Footer to the bottom, animated', (t) async {
    await t.pumpWidget(preview(header: true, focused: false));
    final box = t.getRect(find.byKey(const Key('box')));
    expect(page(t).height, closeTo(220, .5), reason: 'A4 portrait fits by its height');
    expect(page(t).width, lessThan(200));

    await t.pumpWidget(preview(header: true, focused: true));
    await t.pump(const Duration(milliseconds: 190));
    final mid = page(t);
    expect(mid.width, inExclusiveRange(160, 360), reason: 'zooming, not jumping');
    await t.pump(const Duration(milliseconds: 400));
    expect(page(t).width, closeTo(360, .5), reason: 'full page width: margins stay visible');
    expect(page(t).top, closeTo(box.top, .5), reason: 'the top of the page (header) is in view');

    await t.pumpWidget(preview(header: false, focused: true));
    await t.pump(const Duration(milliseconds: 600));
    expect(page(t).bottom, closeTo(box.bottom, .5), reason: 'the bottom of the page (footer) is in view');

    await t.pumpWidget(preview(header: false, focused: false));
    await t.pump(const Duration(milliseconds: 600));
    expect(page(t).height, closeTo(220, .5), reason: 'back to the whole page');
    await t.pumpWidget(const SizedBox());
    await t.pump(const Duration(seconds: 1));
  }, skip: !pdfium.existsSync());

  // Round 8 #51: the preview is interactive: a tap on a zone of the page picks it for editing.
  testWidgets('a tap on a header / footer zone picks it; 48 dp targets, labelled; mirrored pages map left and right', (t) async {
    final picked = <(bool, int)>[];
    Widget page(int index, {bool mirror = false}) => MaterialApp(
      theme: buildPdfNovaTheme(Brightness.light),
      localizationsDelegates: const [AppLocalizations.delegate],
      home: Scaffold(
        body: Align(
          alignment: Alignment.topLeft,
          child: SizedBox(
            width: 360,
            height: 440,
            child: HeaderFooterPreview(
              pdf: twoPages,
              pageIndex: index,
              spec: HeaderFooterSpec(mirrorEven: mirror),
              header: false,
              zone: 1,
              onZone: (h, z) => picked.add((h, z)),
            ),
          ),
        ),
      ),
    );
    final semantics = t.ensureSemantics();
    await t.pumpWidget(page(0));
    final sheet = t.getRect(find.byType(PdfPageView));
    Finder zone(bool h, int z) => find.byKey(ValueKey('hf-zone-${h ? 'header' : 'footer'}-$z'));
    for (final h in [true, false]) {
      for (var z = 0; z < 3; z++) {
        final r = t.getRect(zone(h, z));
        expect(r.height, greaterThanOrEqualTo(48), reason: 'finger-sized although the band is ~11 pt');
        expect(sheet.contains(r.topLeft) && sheet.contains(r.bottomRight - const Offset(.01, .01)), isTrue, reason: 'inside the page');
      }
    }
    expect(t.getRect(zone(true, 0)).center.dx, lessThan(t.getRect(zone(true, 2)).center.dx));
    expect(t.getRect(zone(true, 0)).top, closeTo(sheet.top, 1), reason: 'header band at the top');
    expect(t.getRect(zone(false, 1)).bottom, closeTo(sheet.bottom, 1), reason: 'footer band at the bottom');
    expect(t.getSemantics(zone(true, 2)).label, 'Header, Right slot');
    expect(t.getSemantics(zone(false, 1)), isSemantics(isSelected: true, isButton: true), reason: 'the zone being edited');

    await t.tap(find.byKey(const ValueKey('hf-zone-header-2')));
    await t.tapAt(t.getRect(zone(false, 0)).center);
    expect(picked, [(true, 2), (false, 0)]);

    // Page 2 of a mirrored layout: the left slot's content is drawn on the right, so is its target.
    picked.clear();
    await t.pumpWidget(page(1, mirror: true));
    expect(t.getRect(zone(true, 0)).center.dx, greaterThan(t.getRect(zone(true, 2)).center.dx));
    await t.tapAt(Offset(sheet.left + 20, t.getRect(zone(true, 0)).center.dy));
    expect(picked, [(true, 2)], reason: 'the left edge of an even mirrored page shows the right slot');
    semantics.dispose();
    await t.pumpWidget(const SizedBox());
    await t.pump(const Duration(seconds: 1));
  }, skip: !pdfium.existsSync());

  testWidgets('Header & Footer screen: big page, pinch area, tapping the page header picks Header + that slot', (t) async {
    late String id;
    const size = Size(412, 915);
    await pumpScreen(
      t,
      Builder(builder: (_) => HeaderFooterScreen(docId: id)),
      size: size,
      seed: (db, repo) async => id = (await repo.saveBytes(twoPageBytes, 'report.pdf', sourceType: SourceType.imported)).id,
    );
    final preview = find.byType(HeaderFooterPreview);
    for (var i = 0; i < 80 && preview.evaluate().isEmpty; i++) {
      await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 30)));
      await t.pump(const Duration(milliseconds: 60));
    }
    final pane = t.getRect(find.byKey(const ValueKey('page-preview')));
    expect(pane.height, greaterThan(size.height * .45), reason: 'the page takes most of the body');
    expect(find.ancestor(of: preview, matching: find.byType(PinchZoomArea)), findsOneWidget, reason: 'pinch to zoom, with the shared hint');
    expect(find.byKey(const ValueKey('page-nav-next')), findsOneWidget, reason: 'side page navigation on the canvas (round 9 #4)');
    HeaderFooterPreview hf() => t.widget<HeaderFooterPreview>(preview);
    expect((hf().header, hf().zone), (false, 1), reason: 'footer centre first');

    // The left zone: the canvas's corner controls (page counter, full screen) float over the top-right one (round 9 #1).
    await t.tap(find.byKey(const ValueKey('hf-zone-header-0')));
    for (var i = 0; i < 8; i++) {
      await t.pump(const Duration(milliseconds: 60));
    }
    expect((hf().header, hf().zone, hf().focused), (true, 0, true), reason: 'header left picked and zoomed to');
    expect(t.widget<PdfNovaSegmented<int>>(find.byKey(const Key('hf-zone-tabs'))).value, 0, reason: 'the Left slot settings');
    expect(t.widget<PdfNovaSegmented<int>>(find.byType(PdfNovaSegmented<int>).first).value, 0, reason: 'header settings in view');

    // The top-right zone under the page counter: the counter is information only, a tap there reaches the zone (round 10).
    await t.tap(find.byKey(const Key('hf-zone-tabs')).first); // settle the zoom back first
    final counter = t.getRect(find.byKey(const ValueKey('page-counter')));
    final right = t.getRect(find.byKey(const ValueKey('hf-zone-header-2')));
    expect(right.contains(counter.center), isTrue, reason: 'the counter floats over the header right zone: $counter in $right');
    await t.tapAt(counter.center);
    for (var i = 0; i < 8; i++) {
      await t.pump(const Duration(milliseconds: 60));
    }
    expect((hf().header, hf().zone), (true, 2), reason: 'a tap on the counter picks the header right zone under it');
    await t.pumpWidget(const SizedBox());
    await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 300)));
    await t.pump(const Duration(seconds: 2));
  }, skip: !pdfium.existsSync());
}

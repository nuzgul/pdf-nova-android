import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pdf_nova/core/design_system/design_system.dart';
import 'package:pdf_nova/core/pdf/header_footer.dart';
import 'package:pdf_nova/features/watermark/header_footer_screen.dart';
import 'package:pdf/pdf.dart' show PdfPageFormat;
import 'package:pdf/widgets.dart' as pw;
import 'package:pdfrx/pdfrx.dart';

void main() {
  final pdfium = File('build/native_assets/windows/pdfium.dll');
  late PdfDocument doc;

  setUpAll(() async {
    Pdfrx.pdfiumModulePath = pdfium.absolute.path;
    await pdfrxInitialize();
    final pdf = pw.Document()..addPage(pw.Page(pageFormat: PdfPageFormat.a4, build: (_) => pw.Text('Body')));
    doc = await PdfDocument.openData(await pdf.save());
  });
  tearDownAll(() => doc.dispose());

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
}

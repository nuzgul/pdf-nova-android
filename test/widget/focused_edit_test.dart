import 'dart:io';
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pdf_nova/core/design_system/design_system.dart';
import 'package:pdf_nova/core/files/document_repository.dart';
import 'package:pdf_nova/features/pdf_editor/edit_items.dart';
import 'package:pdf_nova/features/pdf_editor/editor_workspace.dart';
import 'package:pdf_nova/features/pdf_editor/page_edit_canvas.dart';
import 'package:pdf_nova/l10n/generated/app_localizations.dart';
import 'package:pdf/pdf.dart' show PdfPageFormat;
import 'package:pdf/widgets.dart' as pw;
import 'package:pdfrx/pdfrx.dart';

import 'screen_harness.dart';

/// Lets sheets and the focus animations finish (PdfPageView keeps rendering, so no pumpAndSettle).
Future<void> settle(WidgetTester t) async {
  for (var i = 0; i < 6; i++) {
    await t.pump(const Duration(milliseconds: 100));
  }
}

void main() {
  final pdfium = File('build/native_assets/windows/pdfium.dll');
  late PdfDocument doc;
  late List<int> a4;

  setUpAll(() async {
    Pdfrx.pdfiumModulePath = pdfium.absolute.path;
    await pdfrxInitialize();
    final pdf = pw.Document()..addPage(pw.Page(pageFormat: PdfPageFormat.a4, build: (_) => pw.Text('Body')));
    a4 = await pdf.save();
    doc = await PdfDocument.openData(Uint8List.fromList(a4));
  });
  tearDownAll(() => doc.dispose());

  group('zoomable canvas', () {
    late EditHistory history;
    late TransformationController view;
    late TextItem text;
    String? selected;
    String? focus;
    EditItem? tappedAgain;
    var height = 600.0;

    Widget canvas() => MaterialApp(
      theme: buildPdfNovaTheme(Brightness.light),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(
        body: Align(
          alignment: Alignment.topLeft,
          child: SizedBox(
            width: 360,
            height: height,
            child: StatefulBuilder(
              builder: (context, setState) => PageEditCanvas(
                doc: doc,
                pageIndex: 0,
                history: history,
                onChanged: () => setState(() {}),
                tool: CanvasTool.text,
                style: const ToolStyle(),
                selectedId: selected,
                onSelect: (id) => setState(() => selected = id),
                viewport: view,
                focusId: focus,
                panOffObject: focus != null,
                onTapSelected: (i) => tappedAgain = i,
              ),
            ),
          ),
        ),
      ),
    );

    setUp(() {
      history = EditHistory();
      view = TransformationController();
      text = TextItem(page: 0, box: const Rect.fromLTWH(100, 200, 120, 24), text: 'Test document', size: 16);
      history.add(text);
      selected = text.id;
      focus = null;
      tappedAgain = null;
      height = 600;
    });

    TextItem current() => history.items.whereType<TextItem>().single;

    testWidgets('focus zooms to small text, dragging it moves only the text, dragging elsewhere pans, unfocus zooms out', (t) async {
      await t.pumpWidget(canvas());
      expect(view.value.getMaxScaleOnAxis(), 1);

      focus = text.id;
      await t.pumpWidget(canvas());
      await t.pump(const Duration(milliseconds: 140));
      final mid = view.value.getMaxScaleOnAxis();
      await t.pump(const Duration(milliseconds: 300));
      final zoom = view.value.getMaxScaleOnAxis();
      expect(mid, inExclusiveRange(1, zoom), reason: 'animated, not a jump');
      expect(zoom, inInclusiveRange(2, 2.5), reason: '16 pt on a phone-wide A4 page reads at ~22 px; capped to keep page context');
      // The text is centred in the canvas.
      final k = 360 / PdfPageFormat.a4.width;
      final centre = MatrixUtils.transformPoint(view.value, text.box.center * k + Offset(0, (600 - PdfPageFormat.a4.height * k) / 2));
      expect((centre - const Offset(180, 300)).distance, lessThan(1));

      // Dragging the text moves it; the view stays put.
      final before = view.value.clone();
      await t.dragFrom(const Offset(180, 300), const Offset(80, 0));
      await t.pump();
      expect(current().box.left, greaterThan(text.box.left + 30));
      expect(current().box.top, closeTo(text.box.top, 1));
      expect(view.value, before);

      // Dragging off the text pans the page; the text stays where it is.
      final moved = current().box;
      await t.dragFrom(const Offset(40, 560), const Offset(0, -120));
      await t.pump();
      expect(current().box, moved);
      expect(view.value.getTranslation().y, lessThan(before.getTranslation().y - 60));
      expect(selected, text.id, reason: 'panning keeps the object selected');

      // A tap on the selected text asks to edit its words.
      final p = MatrixUtils.transformPoint(view.value, moved.center * k + Offset(0, (600 - PdfPageFormat.a4.height * k) / 2));
      await t.tapAt(p);
      await t.pump();
      expect(tappedAgain?.id, text.id);

      focus = null;
      await t.pumpWidget(canvas());
      await t.pump(const Duration(milliseconds: 500));
      expect(view.value.getMaxScaleOnAxis(), closeTo(1, 1e-6));
      expect(view.value.getTranslation().x, closeTo(0, 1e-6));
    });

    testWidgets('the focus zoom follows the canvas when it grows after the zoom ended (keyboard closing, device QA round 8)', (t) async {
      // Add Text: the sheet's keyboard still takes the bottom of the screen when the new text gets focus.
      height = 330;
      await t.pumpWidget(canvas());
      focus = text.id;
      await t.pumpWidget(canvas());
      await settle(t);
      expect(view.value.getMaxScaleOnAxis(), closeTo(2.5, 1e-6), reason: 'on the short canvas 16 pt needs the cap');
      // The keyboard goes after the 280 ms focus animation: the canvas grows.
      height = 600;
      await t.pumpWidget(canvas());
      await settle(t);
      final k = 360 / PdfPageFormat.a4.width;
      expect(view.value.getMaxScaleOnAxis(), closeTo(22 / (16 * k), .01), reason: 'the zoom of the grown canvas, not the cap of the short one');
      final centre = MatrixUtils.transformPoint(view.value, text.box.center * k + Offset(0, (600 - PdfPageFormat.a4.height * k) / 2));
      expect((centre - const Offset(180, 300)).distance, lessThan(1), reason: 'still centred on the text');
      // A view the person moved is theirs: a resize leaves it.
      await t.dragFrom(const Offset(40, 560), const Offset(0, -120));
      await t.pump();
      final mine = view.value.clone();
      height = 560;
      await t.pumpWidget(canvas());
      await settle(t);
      expect(view.value, mine);
    });

    testWidgets('two fingers pinch-zoom the page and never draw or move', (t) async {
      selected = null;
      await t.pumpWidget(canvas());
      final a = await t.startGesture(const Offset(150, 300), pointer: 1);
      final b = await t.startGesture(const Offset(210, 300), pointer: 2);
      await t.pump();
      for (var i = 1; i <= 5; i++) {
        await a.moveTo(Offset(150 - i * 12.0, 300));
        await b.moveTo(Offset(210 + i * 12.0, 300));
        await t.pump();
      }
      await a.up();
      await b.up();
      await t.pump();
      expect(view.value.getMaxScaleOnAxis(), greaterThan(1.5));
      expect(history.items, hasLength(1));
      expect(current().box, text.box);
    });
  });

  testWidgets('editor: Add Text → focused mode hides the chrome and grows the page; Done restores it; tapping the text returns', (t) async {
    late String id;
    await pumpScreen(
      t,
      Builder(
        builder: (_) => EditorWorkspace(docId: id, mode: EditorMode.editor),
      ),
      seed: (db, repo) async => id = (await repo.saveBytes(a4, 'contract.pdf', sourceType: SourceType.imported)).id,
    );
    for (var i = 0; i < 10 && find.byType(PageEditCanvas).evaluate().isEmpty; i++) {
      await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
      await t.pump(const Duration(milliseconds: 50));
    }
    expect(find.byType(PageEditCanvas), findsOneWidget);
    expect(find.byTooltip('Add text'), findsOneWidget);
    expect(find.text('Save as new PDF'), findsNothing, reason: 'no change yet: no Save bar (owner, round 8 #4)');

    await t.tap(find.byTooltip('Add text'));
    await settle(t);
    final normal = t.getSize(find.byType(PageEditCanvas)).height;
    await t.tapAt(t.getCenter(find.byType(PageEditCanvas)));
    await settle(t);
    await t.enterText(find.byType(TextField), 'Test document');
    await t.tap(find.text('Done'));
    await settle(t);

    // Focused: tool tabs, page bar, Save and the credit hint are gone; the page took the room; Done is floating.
    expect(find.byTooltip('Add text'), findsNothing);
    expect(find.text('Save as new PDF'), findsNothing);
    expect(find.textContaining('Page 1 of 1'), findsNothing);
    expect(find.byKey(const Key('focusBar')), findsOneWidget);
    expect(find.byKey(const Key('focusDone')), findsOneWidget);
    expect(t.getSize(find.byType(PageEditCanvas)).height, greaterThan(normal + 80));

    // Style from the toolbar: bigger, bold.
    await t.tap(find.byTooltip('Larger'));
    await t.tap(find.byTooltip('Bold'));
    await t.pump();

    await t.tap(find.byKey(const Key('focusDone')));
    await settle(t);
    expect(find.byTooltip('Add text'), findsOneWidget);
    expect(find.text('Save as new PDF'), findsOneWidget);
    expect(find.byKey(const Key('focusBar')), findsNothing);
    // Back to the normal layout, now with the Save bar (there is a change): the page gives that bar its room.
    expect(t.getSize(find.byType(PageEditCanvas)).height, lessThan(normal + 1));

    // The text kept its style; tapping it brings focused mode back.
    await t.tapAt(t.getCenter(find.byType(PageEditCanvas)) + const Offset(10, 2));
    await settle(t);
    expect(find.byKey(const Key('focusBar')), findsOneWidget);
    expect(find.byTooltip('Add text'), findsNothing);

    // Unmount so PDFium closes the file (the temp library is deleted after the test) and timers run out.
    await t.pumpWidget(const SizedBox());
    await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 300)));
    await t.pump(const Duration(seconds: 2));
  });

  testWidgets('editor: a pinch with both fingers on the selected text zooms; the text stays put (device QA, round 8)', (t) async {
    late String id;
    await pumpScreen(
      t,
      Builder(
        builder: (_) => EditorWorkspace(docId: id, mode: EditorMode.editor),
      ),
      seed: (db, repo) async => id = (await repo.saveBytes(a4, 'contract.pdf', sourceType: SourceType.imported)).id,
    );
    for (var i = 0; i < 10 && find.byType(PageEditCanvas).evaluate().isEmpty; i++) {
      await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
      await t.pump(const Duration(milliseconds: 50));
    }
    await t.tap(find.byTooltip('Add text'));
    await settle(t);
    await t.tapAt(t.getCenter(find.byType(PageEditCanvas)));
    await settle(t);
    await t.enterText(find.byType(TextField), 'Pinch on this text');
    await t.tap(find.text('Done'));
    await settle(t);
    PageEditCanvas canvas() => t.widget<PageEditCanvas>(find.byType(PageEditCanvas));
    final item = canvas().history.items.whereType<TextItem>().single;
    expect(canvas().selectedId, item.id);
    Offset at(Offset v) {
      final box = t.getRect(find.byType(PageEditCanvas));
      final page = canvas().doc.pages[0];
      final w = math.min(box.width, box.height * page.width / page.height), k = w / page.width;
      return box.topLeft + MatrixUtils.transformPoint(canvas().viewport!.value, Offset((box.width - w) / 2, (box.height - w * page.height / page.width) / 2) + v * k);
    }

    final c = at(item.box.center), half = (at(item.box.centerRight) - c).dx;
    for (final (from, to) in [(half * .7, half * .3), (half * .3, half * .7)]) {
      final s0 = canvas().viewport!.value.getMaxScaleOnAxis();
      final a = await t.startGesture(c - Offset(from, 0), pointer: 21);
      final b = await t.startGesture(c + Offset(from, 0), pointer: 22);
      await t.pump(const Duration(milliseconds: 700)); // the fingers rest a moment before they spread (long-press time)
      for (var i = 1; i <= 10; i++) {
        final d = from + (to - from) * i / 10;
        await a.moveTo(c - Offset(d, 0));
        await b.moveTo(c + Offset(d, 0));
        await t.pump(const Duration(milliseconds: 16));
      }
      await a.up();
      await b.up();
      await settle(t);
      final now = canvas().history.items.whereType<TextItem>().single;
      expect(now.box, item.box, reason: 'both fingers on the text ($from -> $to px): the text stays where it was');
      expect(canvas().viewport!.value.getMaxScaleOnAxis(), to < from ? lessThan(s0) : greaterThan(s0), reason: 'the page zoomed');
    }
    await t.pumpWidget(const SizedBox());
    await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 300)));
    await t.pump(const Duration(seconds: 2));
  });
}

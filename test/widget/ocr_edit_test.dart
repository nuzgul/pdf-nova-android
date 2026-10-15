// Edit PDF → Edit Text on a scanned (image-only) page: "No editable text detected" + Make text editable with OCR (only
// in Edit Text), the language / pages sheet, progress with Cancel, recognised lines outlined and editable through the
// usual inspector, the source file untouched until Save. A fake OCR engine (injected through ocrServiceProvider) returns
// the source PDF's true lines and boxes. Host PDFium: build/native_assets/windows/pdfium.dll.
import 'dart:io';
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pdf_nova/core/files/document_repository.dart';
import 'package:pdf_nova/core/fonts/bundled_fonts.dart';
import 'package:pdf_nova/core/ocr/ocr_service.dart';
import 'package:pdf_nova/core/pdf/pdf_fonts.dart' show PdfFontPack;
import 'package:pdf_nova/core/pdf/pdfium_edit.dart' show pdfiumRead;
import 'package:pdf_nova/features/pdf_editor/edit_items.dart';
import 'package:pdf_nova/features/pdf_editor/editor_workspace.dart';
import 'package:pdf_nova/features/pdf_editor/page_edit_canvas.dart';
import 'package:pdf_nova/features/scan_review/scan_export_screen.dart' show ocrServiceProvider;
import 'package:pdfrx/pdfrx.dart';

import '../core/ocr_edit_fixture.dart';
import 'screen_harness.dart';

Future<void> waitFor(WidgetTester t, bool Function() done, {int tries = 150}) async {
  for (var i = 0; i < tries && !done(); i++) {
    await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
    await t.pump(const Duration(milliseconds: 100));
  }
}

void main() {
  late Uint8List text, scan1, scan3;
  late List<({String text, Rect box})> boxes;

  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    Pdfrx.pdfiumModulePath = File('build/native_assets/windows/pdfium.dll').absolute.path;
    await pdfrxInitialize();
    final reg = await BundledFonts.load();
    await reg.ensureFlutterFamily(reg.resolve(family: 'Helvetica')!);
    await PdfFontPack.ready();
    text = await sourcePdf();
    boxes = await sourceBoxes(text);
    scan1 = await imageOnlyPdf(text);
    scan3 = await imageOnlyPdf(await sourcePdf(pages: 3));
  });

  Future<({String path, FakeOcrEngine fake, PageEditCanvas Function() canvas})> open(WidgetTester t, Uint8List pdf) async {
    late String id, path;
    final fake = FakeOcrEngine(boxes, dpi: 300);
    await pumpScreen(
      t,
      Builder(
        builder: (_) => EditorWorkspace(docId: id, mode: EditorMode.editor),
      ),
      overrides: [ocrServiceProvider.overrideWithValue(OcrService(latin: fake, arabic: fake))],
      seed: (db, repo) async {
        final d = await repo.saveBytes(pdf, 'scan.pdf', sourceType: SourceType.imported);
        id = d.id;
        path = d.path;
      },
    );
    PageEditCanvas canvas() => t.widget<PageEditCanvas>(find.byType(PageEditCanvas));
    await waitFor(t, () => find.byType(PageEditCanvas).evaluate().isNotEmpty && find.byKey(const Key('ocrEditCta')).evaluate().isNotEmpty, tries: 40);
    return (path: path, fake: fake, canvas: canvas);
  }

  Future<void> settle(WidgetTester t) async {
    await t.pumpWidget(const SizedBox());
    await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 300)));
    await t.pump(const Duration(seconds: 6));
  }

  Offset onScreen(WidgetTester t, PageEditCanvas canvas, Offset v) {
    final box = t.getRect(find.byType(PageEditCanvas));
    final page = canvas.doc.pages[canvas.pageIndex];
    final w = math.min(box.width, box.height * page.width / page.height), k = w / page.width;
    return box.topLeft + Offset((box.width - w) / 2, (box.height - w * page.height / page.width) / 2) + v * k;
  }

  testWidgets('the OCR call to action: Edit Text on a scan only, not in Add Text', (t) async {
    await open(t, scan1);
    expect(find.byKey(const Key('ocrEditCta')), findsOneWidget);
    expect(find.text('No editable text detected'), findsOneWidget);
    expect(find.text('Make text editable with OCR'), findsOneWidget);
    await t.tap(find.byTooltip('Add text'));
    await t.pump(const Duration(milliseconds: 300));
    expect(find.byKey(const Key('ocrEditCta')), findsNothing, reason: 'Add Text never offers OCR');
    await t.tap(find.byTooltip('Edit text'));
    await waitFor(t, () => find.byKey(const Key('ocrEditCta')).evaluate().isNotEmpty, tries: 10);
    expect(find.byKey(const Key('ocrEditCta')), findsOneWidget);
    await settle(t);
  });

  testWidgets('the text PDF the scan was made from: editable text, no OCR offer', (t) async {
    late String id;
    await pumpScreen(
      t,
      Builder(
        builder: (_) => EditorWorkspace(docId: id, mode: EditorMode.editor),
      ),
      seed: (db, repo) async => id = (await repo.saveBytes(text, 'text.pdf', sourceType: SourceType.imported)).id,
    );
    await waitFor(t, () => find.byType(PageEditCanvas).evaluate().isNotEmpty && t.widget<PageEditCanvas>(find.byType(PageEditCanvas)).existingText.isNotEmpty, tries: 40);
    expect(find.byKey(const Key('ocrEditCta')), findsNothing);
    await settle(t);
  });

  testWidgets('recognise → lines outlined in place → edit one in the inspector → saved into the scan with a search layer; the file is untouched until Save', (t) async {
    final (:path, :fake, :canvas) = await open(t, scan1);
    final before = File(path).readAsBytesSync();
    await t.tap(find.byKey(const Key('ocrEditStart')));
    await t.pump();
    await t.pump(const Duration(seconds: 1)); // the sheet slides in
    expect(find.text('Make text editable'), findsOneWidget);
    expect(find.text('Automatic'), findsOneWidget, reason: 'the language picker, Automatic preselected (settings default)');
    expect(find.byKey(const Key('ocrEditScope')), findsNothing, reason: 'one page: no page choice');
    await t.tap(find.text('English'));
    await t.pump();
    await t.ensureVisible(find.byKey(const Key('ocrEditRun')));
    await t.tap(find.byKey(const Key('ocrEditRun')));
    await t.pump(const Duration(milliseconds: 300));
    await waitFor(t, () => canvas().existingText.any((e) => e.ocr != null));
    expect(fake.calls, 1);
    final lines = canvas().existingText;
    expect(lines.map((e) => e.text), sourceLines.map((l) => l.text), reason: 'one editable object per line, in reading order');
    for (final (i, e) in lines.indexed) {
      expect(e.viewRect.left, closeTo(boxes[i].box.left, .5));
      expect(e.viewRect.top, closeTo(boxes[i].box.top, .5));
      expect(e.index, -(i + 1));
    }
    expect(find.byKey(const Key('ocrEditCta')), findsNothing);
    expect(find.text('Recognized text: tap a line to edit it, or drag it to move.'), findsOneWidget);
    expect(File(path).readAsBytesSync(), before, reason: 'recognition writes nothing');

    // Tap "The payment is due…": the inspector shows the estimated style, says it was recognised, and edits it.
    await t.pump(const Duration(seconds: 4)); // the "lines are now editable" snack goes away
    await t.tapAt(onScreen(t, canvas(), lines[1].viewRect.center));
    await waitFor(t, () => find.byKey(const Key('detectedFont')).evaluate().isNotEmpty, tries: 10);
    await t.pump(const Duration(seconds: 1));
    expect(find.textContaining('Detected: Helvetica · Regular ·'), findsOneWidget);
    expect(find.byKey(const Key('ocrDetected')), findsOneWidget);
    await t.enterText(find.byType(TextField), 'The payment is due within sixty days.');
    await t.pump(const Duration(milliseconds: 300));
    await waitFor(t, () => find.byKey(const Key('fontNote')).evaluate().isNotEmpty, tries: 200); // first measure loads the font pack + library catalog (slow when other test files share the machine)
    expect(find.text('Substitute: Helvetica (closest match)'), findsOneWidget);
    await t.tap(find.text('Apply'));
    await waitFor(t, () => find.byKey(const Key('detectedFont')).evaluate().isEmpty, tries: 10);
    final edit = canvas().history.items.whereType<TextObjectEdit>().single;
    expect([edit.index, edit.text, edit.ocr?.text], [-2, 'The payment is due within sixty days.', 'The payment is due within thirty days.']);
    expect(File(path).readAsBytesSync(), before, reason: 'nothing written before Save');

    // What Save writes: the scan, one patch over the edited line, and that line's words as (invisible) search text.
    final after = (await t.runAsync(() async {
      final out = '${Directory.systemTemp.path}/ocr_edit_${DateTime.now().microsecondsSinceEpoch}.pdf';
      File(out).writeAsBytesSync(await applyEdits(path, canvas().history.items));
      try {
        return (await readTextObjects(out, 0), await pdfiumRead(out, (e) => e.withPage(0, (p) => p.imageBounds())));
      } finally {
        File(out).deleteSync();
      }
    }))!;
    expect(after.$1.map((o) => o.text.trim()).join(' '), 'The payment is due within sixty days.', reason: 'one search object per word');
    expect(after.$1.first.viewRect.left, closeTo(lines[1].viewRect.left, 1));
    expect(after.$1.every((o) => o.style.source?.renderMode == 3), isTrue);
    expect(after.$2.where((r) => r.width > 590), hasLength(1), reason: 'the scan image is still there');
    expect(after.$2, hasLength(2), reason: 'plus one patch for the edited line');

    // Undo brings the document back to its original state (nothing to save).
    await t.tap(find.byTooltip('Undo'));
    await t.pump();
    expect(canvas().history.items, isEmpty);
    expect(File(path).readAsBytesSync(), before);
    await settle(t);
  });

  testWidgets('scope: selected pages only; Cancel leaves the editor as it was; a page read once is not read again', (t) async {
    final (:path, :fake, :canvas) = await open(t, scan3);
    await t.tap(find.byKey(const Key('ocrEditStart')));
    await t.pump();
    await t.pump(const Duration(seconds: 1)); // the sheet slides in
    expect(find.byKey(const Key('ocrEditScope')), findsOneWidget);
    await t.tap(find.text('Selected pages'));
    await t.pump();
    await t.enterText(find.byKey(const Key('ocrEditRange')), '2-3');
    await t.pump();
    await t.ensureVisible(find.byKey(const Key('ocrEditRun')));
    await t.tap(find.byKey(const Key('ocrEditRun')));
    await t.pump(const Duration(milliseconds: 300));
    await waitFor(t, () => canvas().existingText.any((e) => e.ocr != null), tries: 250);
    expect(fake.calls, 2, reason: 'pages 2 and 3 only');
    expect(canvas().pageIndex, 1, reason: 'shows the first recognised page');

    // Back to page 1: still a scan, still offered.
    await t.tap(find.byKey(const ValueKey('page-nav-prev'))); // the side navigation on the page (round 9 #4)
    await waitFor(t, () => find.byKey(const Key('ocrEditCta')).evaluate().isNotEmpty, tries: 20);
    expect(find.byKey(const Key('ocrEditCta')), findsOneWidget);

    // Whole document, cancelled while page 1 is being read (pages 2–3 come from the session cache).
    fake.delay = const Duration(seconds: 5);
    await t.tap(find.byKey(const Key('ocrEditStart')));
    await t.pump();
    await t.pump(const Duration(seconds: 1)); // the sheet slides in
    await t.tap(find.text('Whole document'));
    await t.pump();
    await t.ensureVisible(find.byKey(const Key('ocrEditRun')));
    await t.tap(find.byKey(const Key('ocrEditRun')));
    await t.pump(const Duration(milliseconds: 300));
    await waitFor(t, () => fake.calls == 3, tries: 60);
    expect(find.text('Recognizing text · Page 1 / 3'), findsOneWidget);
    await t.tap(find.byKey(const Key('ocrEditCancel')));
    await t.pump();
    await t.pump(const Duration(milliseconds: 500));
    expect(find.text('Recognition cancelled. Nothing was changed.'), findsOneWidget);
    expect(find.byKey(const Key('ocrEditProgress')), findsNothing);
    expect(canvas().existingText, isEmpty);
    expect(find.byKey(const Key('ocrEditCta')), findsOneWidget);
    expect(canvas().history.items, isEmpty);
    await t.pump(const Duration(seconds: 6)); // the cancelled page finishes and is dropped
    await waitFor(t, () => false, tries: 5);
    expect(canvas().existingText, isEmpty, reason: 'the late result is not applied');
    expect(fake.calls, 3, reason: 'pages 2 and 3 were served from the cache');
    await settle(t);
  });
}

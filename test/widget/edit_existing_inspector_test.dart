// Edit PDF → tap existing text: the sheet shows the detected font (family, weight / slant, size, colour), after typing
// the face the replacement resolves to and the Fit size · Expand · Wrap choice; applying writes the new text in the
// original font, inside the original box (SPEC §25 / §26 / §28). Host PDFium: build/native_assets/windows/pdfium.dll.
import 'dart:io';
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pdf_nova/core/files/document_repository.dart';
import 'package:pdf_nova/core/fonts/bundled_fonts.dart';
import 'package:pdf_nova/core/pdf/pdf_fonts.dart' show PdfFontPack;
import 'package:pdf_nova/core/pdf/pdfium_edit.dart' show TextFit;
import 'package:pdf_nova/features/pdf_editor/edit_items.dart';
import 'package:pdf_nova/features/pdf_editor/editor_workspace.dart';
import 'package:pdf_nova/features/pdf_editor/page_edit_canvas.dart';
import 'package:pdf/pdf.dart' show PdfColors, PdfPageFormat;
import 'package:pdf/widgets.dart' as pw;
import 'package:pdfrx/pdfrx.dart';

import 'screen_harness.dart';

/// Lets real async work (PDFium worker, font loading) finish while the fake clock advances.
Future<void> waitFor(WidgetTester t, bool Function() done, {int tries = 60}) async {
  for (var i = 0; i < tries && !done(); i++) {
    await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
    await t.pump(const Duration(milliseconds: 100));
  }
}

void main() {
  late Uint8List bytes;
  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    Pdfrx.pdfiumModulePath = File('build/native_assets/windows/pdfium.dll').absolute.path;
    await pdfrxInitialize();
    // The font caches hold futures once per process. Made inside one test's fake-async zone, they never complete for
    // the next test, so warm them here, in the real zone.
    final reg = await BundledFonts.load();
    await reg.ensureFlutterFamily(reg.resolve(family: 'Helvetica')!);
    await PdfFontPack.ready();
    final pdf = pw.Document()
      ..addPage(
        pw.Page(
          pageFormat: PdfPageFormat.a4,
          build: (_) => pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Text(
                'Invoice',
                style: pw.TextStyle(font: pw.Font.helveticaBold(), fontSize: 18, color: PdfColors.red),
              ),
              pw.SizedBox(height: 20),
              pw.Text('Draft', style: pw.TextStyle(font: pw.Font.timesItalic(), fontSize: 12)),
              pw.SizedBox(height: 20),
              // The pdf package draws one text object per word: Edit Text must show the line as one box (#41).
              pw.Text('Due in thirty days', style: pw.TextStyle(font: pw.Font.helvetica(), fontSize: 12)),
            ],
          ),
        ),
      );
    bytes = await pdf.save();
  });

  testWidgets('tap existing text → detected font, resolution note, fit choice; applied edit keeps the font and the box', (t) async {
    late String id, path;
    await pumpScreen(
      t,
      Builder(
        builder: (_) => EditorWorkspace(docId: id, mode: EditorMode.editor),
      ),
      seed: (db, repo) async {
        final d = await repo.saveBytes(bytes, 'invoice.pdf', sourceType: SourceType.imported);
        id = d.id;
        path = d.path;
      },
    );
    PageEditCanvas canvas() => t.widget<PageEditCanvas>(find.byType(PageEditCanvas));
    await waitFor(t, () => find.byType(PageEditCanvas).evaluate().isNotEmpty && canvas().existingText.isNotEmpty);
    final objs = canvas().existingText;
    final invoice = objs.firstWhere((o) => o.text.trim() == 'Invoice'), draft = objs.firstWhere((o) => o.text.trim() == 'Draft');

    // Screen point of a view-space point on the page (zoom 1: the page is fitted and centred in the canvas).
    Offset onScreen(Offset v) {
      final box = t.getRect(find.byType(PageEditCanvas));
      final page = canvas().doc.pages[0];
      final w = math.min(box.width, box.height * page.width / page.height), k = w / page.width;
      return box.topLeft + Offset((box.width - w) / 2, (box.height - w * page.height / page.width) / 2) + v * k;
    }

    // Times-Italic: family, slant and size detected.
    await t.tapAt(onScreen(draft.viewRect.center));
    await waitFor(t, () => find.byKey(const Key('detectedFont')).evaluate().isNotEmpty, tries: 10);
    expect(find.text('Detected: Times · Italic · 12 pt · #000000'), findsOneWidget);
    await t.tapAt(const Offset(5, 5)); // dismiss
    await waitFor(t, () => find.byKey(const Key('detectedFont')).evaluate().isEmpty, tries: 10);

    // Helvetica-Bold: detected line with a red swatch.
    await t.tapAt(onScreen(invoice.viewRect.center));
    await waitFor(t, () => find.byKey(const Key('detectedFont')).evaluate().isNotEmpty, tries: 10);
    expect(find.text('Detected: Helvetica · Bold · 18 pt · #F44336'), findsOneWidget);
    final swatch = t.widget<Container>(find.descendant(of: find.byKey(const Key('detectedFont')), matching: find.byType(Container)).first);
    expect((swatch.decoration! as BoxDecoration).color, const Color(0xFFF44336));
    expect(find.byKey(const Key('fitChoice')), findsNothing, reason: 'nothing typed yet');

    // A longer replacement: the note says the edit is exact (round 22: only this line's letters are rewritten, in its
    // own font), and Expand (exact size) is preselected.
    await t.enterText(find.byType(TextField), 'Invoices');
    await t.pump(const Duration(milliseconds: 300)); // debounce
    await waitFor(t, () => find.byKey(const Key('fontNote')).evaluate().isNotEmpty);
    expect(find.text('Exact edit: the rest of this line moves with the new width, nothing else changes.'), findsOneWidget);
    expect(find.byKey(const Key('fitChoice')), findsOneWidget);
    final seg = t.widget<SegmentedButton<TextFit>>(find.byKey(const Key('fitChoice')));
    expect(seg.selected, {TextFit.expand}, reason: 'exact size by default (owner, round 11)');
    expect(find.text('Fit size'), findsOneWidget);
    expect(find.text('Expand'), findsOneWidget);
    expect(find.text('Wrap'), findsOneWidget);
    await t.tap(find.text('Apply'));
    await waitFor(t, () => find.byKey(const Key('detectedFont')).evaluate().isEmpty, tries: 10);

    final edit = canvas().history.items.whereType<TextObjectEdit>().single;
    expect([edit.text, edit.fit, edit.previewFamily], ['Invoices', TextFit.expand, 'Nova LiberationSans']);
    expect(edit.overrides.isEmpty, isTrue, reason: 'untouched style controls send no override');

    // Write the PDF as Save does and read it back.
    final after = (await t.runAsync(() async {
      final out = '${Directory.systemTemp.path}/inspector_${DateTime.now().microsecondsSinceEpoch}.pdf';
      File(out).writeAsBytesSync(await applyEdits(path, canvas().history.items));
      try {
        return await readTextObjects(out, 0);
      } finally {
        File(out).deleteSync();
      }
    }))!;
    final neu = after.firstWhere((o) => o.text.trim() == 'Invoices');
    expect(neu.style.fontName, 'Helvetica-Bold');
    expect([neu.style.family, neu.style.bold, neu.style.color], ['Helvetica', true, 0xFFF44336]);
    expect(neu.viewRect.left, closeTo(invoice.viewRect.left, .5));
    // Exact size by default (owner, round 11): nothing sits to the right of the title, so the line grows instead of shrinking.
    expect(neu.viewRect.right, greaterThan(invoice.viewRect.right + .5), reason: 'expanded, not fitted');
    expect(neu.style.size, closeTo(18, .05), reason: 'the original size');

    await t.pumpWidget(const SizedBox());
    await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 300)));
    await t.pump(const Duration(seconds: 2));
  });

  /// Opens the editor on the invoice PDF at [size] and taps "Invoice" (Helvetica-Bold, red, 18 pt).
  Future<({PageEditCanvas Function() canvas, String path, ExistingText invoice})> openInvoice(WidgetTester t, {Size size = const Size(360, 800)}) async {
    late String id, path;
    await pumpScreen(
      t,
      Builder(
        builder: (_) => EditorWorkspace(docId: id, mode: EditorMode.editor),
      ),
      size: size,
      seed: (db, repo) async {
        final d = await repo.saveBytes(bytes, 'invoice.pdf', sourceType: SourceType.imported);
        id = d.id;
        path = d.path;
      },
    );
    PageEditCanvas canvas() => t.widget<PageEditCanvas>(find.byType(PageEditCanvas));
    await waitFor(t, () => find.byType(PageEditCanvas).evaluate().isNotEmpty && canvas().existingText.isNotEmpty);
    final invoice = canvas().existingText.firstWhere((o) => o.text.trim() == 'Invoice');
    final box = t.getRect(find.byType(PageEditCanvas));
    final page = canvas().doc.pages[0];
    final w = math.min(box.width, box.height * page.width / page.height), k = w / page.width;
    await t.tapAt(box.topLeft + Offset((box.width - w) / 2, (box.height - w * page.height / page.width) / 2) + invoice.viewRect.center * k);
    await waitFor(t, () => find.byKey(const Key('detectedFont')).evaluate().isNotEmpty, tries: 10);
    await t.pump(const Duration(seconds: 1)); // let the sheet finish sliding in before tapping its controls
    return (canvas: canvas, path: path, invoice: invoice);
  }

  Future<void> settle(WidgetTester t) async {
    await t.pumpWidget(const SizedBox());
    await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 300)));
    await t.pump(const Duration(seconds: 2));
  }

  Finder swatch(int argb) => find.byWidgetPredicate((w) => w is AnimatedContainer && (w.decoration as BoxDecoration?)?.color == Color(argb));
  String? note(WidgetTester t) => t.widget<Text>(find.byKey(const Key('fontNote'))).data;

  testWidgets('style overrides: size 14, blue, italic on Helvetica-Bold red 18 pt → applied, undoable, written in the face the note named', (t) async {
    final (:canvas, :path, :invoice) = await openInvoice(t);
    const blue = 0xFF1D4ED8;
    // Pre-filled with the detected style; the detected colour comes first and is selected.
    expect(t.widget<Text>(find.byKey(const Key('sizeValue'))).data, '18 pt');
    expect(t.widget<FilterChip>(find.byKey(const Key('boldToggle'))).selected, isTrue);
    expect(t.widget<FilterChip>(find.byKey(const Key('italicToggle'))).selected, isFalse);
    final detected = t.widget<AnimatedContainer>(swatch(0xFFF44336));
    expect(((detected.decoration! as BoxDecoration).border! as Border).top.width, 2, reason: 'selected ring (compact palette, round 8 #11)');
    expect(t.getRect(swatch(0xFFF44336)).left, lessThan(t.getRect(swatch(0xFF4B5563)).left), reason: 'detected colour first');
    expect(find.byKey(const Key('resetStyle')), findsNothing, reason: 'no override yet');
    expect(find.byKey(const Key('fontNote')), findsNothing);

    for (var i = 0; i < 8; i++) {
      await t.tap(find.byKey(const Key('sizeDown')));
      await t.pump();
    }
    expect(t.widget<Text>(find.byKey(const Key('sizeValue'))).data, '14 pt', reason: '0.5 pt steps');
    await t.tap(swatch(blue));
    await t.pump();
    await t.tap(find.byKey(const Key('italicToggle')));
    await t.pump(const Duration(milliseconds: 300)); // debounce
    await waitFor(t, () => find.byKey(const Key('fontNote')).evaluate().isNotEmpty, tries: 200); // first use loads the font pack (slow when other tests share the machine)
    expect(find.byKey(const Key('resetStyle')), findsOneWidget);
    // Helvetica is a standard-14 family: italic picks Helvetica-BoldOblique of the same family, which the note reports
    // as the original font (no substitution).
    expect(note(t), 'Original font');

    // Reset brings back the detected style (and hides itself); redo the overrides.
    await t.tap(find.byKey(const Key('resetStyle')));
    await t.pump();
    expect(t.widget<Text>(find.byKey(const Key('sizeValue'))).data, '18 pt');
    expect(t.widget<FilterChip>(find.byKey(const Key('italicToggle'))).selected, isFalse);
    expect(find.byKey(const Key('resetStyle')), findsNothing);
    for (var i = 0; i < 8; i++) {
      await t.tap(find.byKey(const Key('sizeDown')));
      await t.pump();
    }
    await t.tap(swatch(blue));
    await t.pump();
    await t.tap(find.byKey(const Key('italicToggle')));
    await t.pump(const Duration(milliseconds: 300));
    await waitFor(t, () => find.byKey(const Key('fontNote')).evaluate().isNotEmpty, tries: 200);
    final said = note(t);

    await t.tap(find.text('Apply'));
    await waitFor(t, () => find.byKey(const Key('detectedFont')).evaluate().isEmpty, tries: 10);
    final edit = canvas().history.items.whereType<TextObjectEdit>().single;
    expect(edit.text, 'Invoice', reason: 'style-only change rewrites the same text');
    expect([edit.overrides.size, edit.overrides.argb, edit.overrides.bold, edit.overrides.italic], [14, blue, null, true]);

    // Canvas preview of the edited object uses the overrides.
    final preview = t.widget<Text>(find.descendant(of: find.byType(PageEditCanvas), matching: find.text('Invoice')).last);
    expect([preview.style!.color, preview.style!.fontStyle, preview.style!.fontWeight], [const Color(blue), FontStyle.italic, FontWeight.w700]);

    // Undo / redo keep the overrides with the edit.
    final h = canvas().history;
    h.undo();
    expect(h.items.whereType<TextObjectEdit>(), isEmpty);
    h.redo();
    expect(h.items.whereType<TextObjectEdit>().single.overrides.italic, isTrue);

    final after = (await t.runAsync(() async {
      final out = '${Directory.systemTemp.path}/inspector_ov_${DateTime.now().microsecondsSinceEpoch}.pdf';
      File(out).writeAsBytesSync(await applyEdits(path, canvas().history.items));
      try {
        return await readTextObjects(out, 0);
      } finally {
        File(out).deleteSync();
      }
    }))!;
    final neu = after.firstWhere((o) => o.text.trim() == 'Invoice');
    expect(said, 'Original font');
    expect(neu.style.fontName, 'Helvetica-BoldOblique', reason: 'the note said "$said"');
    expect([neu.style.bold, neu.style.italic, neu.style.color], [true, true, blue]);
    expect(neu.style.size, closeTo(14, .2));
    expect(neu.viewRect.left, closeTo(invoice.viewRect.left, .5));
    await settle(t);
  });

  testWidgets('a line drawn word by word is one box: measured against the whole line, applied and saved as one line (#41)', (t) async {
    late String id, path;
    await pumpScreen(
      t,
      Builder(
        builder: (_) => EditorWorkspace(docId: id, mode: EditorMode.editor),
      ),
      seed: (db, repo) async {
        final d = await repo.saveBytes(bytes, 'invoice.pdf', sourceType: SourceType.imported);
        id = d.id;
        path = d.path;
      },
    );
    PageEditCanvas canvas() => t.widget<PageEditCanvas>(find.byType(PageEditCanvas));
    await waitFor(t, () => find.byType(PageEditCanvas).evaluate().isNotEmpty && canvas().existingText.isNotEmpty);
    final line = canvas().existingText.firstWhere((o) => o.text == 'Due in thirty days');
    expect(line.members, hasLength(3), reason: 'four word objects, one box');
    expect(canvas().existingText.where((o) => o.text.trim() == 'thirty'), isEmpty, reason: 'no word box of its own');

    final box = t.getRect(find.byType(PageEditCanvas));
    final page = canvas().doc.pages[0];
    final w = math.min(box.width, box.height * page.width / page.height), k = w / page.width;
    await t.tapAt(box.topLeft + Offset((box.width - w) / 2, (box.height - w * page.height / page.width) / 2) + line.viewRect.center * k);
    await waitFor(t, () => find.byKey(const Key('detectedFont')).evaluate().isNotEmpty, tries: 10);
    expect(t.widget<TextField>(find.byType(TextField)).controller!.text, 'Due in thirty days');
    await t.enterText(find.byType(TextField), 'Due in sixty days');
    await t.pump(const Duration(milliseconds: 300)); // debounce
    await waitFor(t, () => find.byKey(const Key('fontNote')).evaluate().isNotEmpty, tries: 200);
    expect(find.byKey(const Key('fitChoice')), findsNothing, reason: 'shorter than the line (it would not fit "Due" alone)');
    await t.tap(find.text('Apply'));
    await waitFor(t, () => find.byKey(const Key('detectedFont')).evaluate().isEmpty, tries: 10);
    final edit = canvas().history.items.whereType<TextObjectEdit>().single;
    expect([edit.index, edit.members, edit.text], [line.index, line.members, 'Due in sixty days']);

    final after = (await t.runAsync(() async {
      final out = '${Directory.systemTemp.path}/inspector_line_${DateTime.now().microsecondsSinceEpoch}.pdf';
      File(out).writeAsBytesSync(await applyEdits(path, canvas().history.items));
      try {
        return await readTextObjects(out, 0);
      } finally {
        File(out).deleteSync();
      }
    }))!;
    // Round 22: the word is changed in the line's own word-by-word objects; the editor reads it as one line again.
    expect(editableTextUnits(after).where((u) => u.text.trim() == 'Due in sixty days'), hasLength(1));
    expect(after.where((o) => o.text.trim() == 'thirty'), isEmpty, reason: 'the old word removed');
    await settle(t);
  });

  testWidgets('360 x 780: the style controls, reset link and fit choice lay out without overflow', (t) async {
    await openInvoice(t, size: const Size(360, 780));
    await t.tap(find.byKey(const Key('italicToggle')));
    await t.tap(find.byKey(const Key('sizeUp')));
    await t.enterText(find.byType(TextField), 'Invoice total due now');
    await t.pump(const Duration(milliseconds: 300));
    await waitFor(t, () => find.byKey(const Key('fitChoice')).evaluate().isNotEmpty, tries: 200);
    for (final k in ['detectedFont', 'styleControls', 'sizeUp', 'italicToggle', 'resetStyle', 'fontNote', 'fitChoice']) {
      final r = t.getRect(find.byKey(Key(k)));
      expect(r.left, greaterThanOrEqualTo(0), reason: k);
      expect(r.right, lessThanOrEqualTo(360), reason: k);
    }
    expect(t.takeException(), isNull, reason: 'no RenderFlex overflow');
    await settle(t);
  });
}

// Edit Text preview: once an existing text is changed, moved or deleted, its original words are hidden where they
// were (as the save removes them), so the preview never shows old and new text together (owner, round 8 #42).
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pdf/pdf.dart' show PdfPageFormat;
import 'package:pdf/widgets.dart' as pw;
import 'package:pdf_nova/core/design_system/design_system.dart';
import 'package:pdf_nova/core/pdf/pdfium_edit.dart' show LineAlign, TextFit;
import 'package:pdf_nova/features/pdf_editor/edit_items.dart';
import 'package:pdf_nova/features/pdf_editor/page_edit_canvas.dart';
import 'package:pdf_nova/l10n/generated/app_localizations.dart';
import 'package:pdfrx/pdfrx.dart';

void main() {
  late PdfDocument doc;
  setUpAll(() async {
    Pdfrx.pdfiumModulePath = File('build/native_assets/windows/pdfium.dll').absolute.path;
    await pdfrxInitialize();
    final pdf = pw.Document()..addPage(pw.Page(pageFormat: PdfPageFormat.a4, build: (_) => pw.Text('Ben Client')));
    doc = await PdfDocument.openData(Uint8List.fromList(await pdf.save()));
  });
  tearDownAll(() => doc.dispose());

  const original = Rect.fromLTWH(100, 100, 40, 10);
  const ben = ExistingText(5, 'Ben', original, SourceTextStyle());

  Future<EditHistory> pumpWith(WidgetTester t, TextObjectEdit? edit, {List<ExistingText> existing = const [ben]}) async {
    final history = EditHistory();
    if (edit != null) history.add(edit);
    await t.pumpWidget(
      MaterialApp(
        theme: buildPdfNovaTheme(Brightness.light),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: Align(
            alignment: Alignment.topLeft,
            child: SizedBox(
              width: 360,
              height: 600,
              child: PageEditCanvas(
                doc: doc,
                pageIndex: 0,
                history: history,
                onChanged: () {},
                tool: CanvasTool.editText,
                style: const ToolStyle(),
                selectedId: null,
                onSelect: (_) {},
                existingText: existing,
              ),
            ),
          ),
        ),
      ),
    );
    await t.pump(const Duration(milliseconds: 100));
    return history;
  }

  Iterable<ColoredBox> covers(WidgetTester t) => t.widgetList<ColoredBox>(find.byType(ColoredBox)).where((b) => b.color == const Color(0xFFFFFFFF));
  TextObjectEdit edit({String? text, Offset delta = Offset.zero, bool deleted = false}) =>
      TextObjectEdit(page: 0, index: ben.index, original: original, originalText: 'Ben', style: const SourceTextStyle(), text: text, delta: delta, deleted: deleted);

  testWidgets('untouched text: nothing hidden', (t) async {
    await pumpWith(t, null);
    expect(covers(t), isEmpty);
  });

  testWidgets('edited and moved: the original place is covered, the new words are drawn at the new place', (t) async {
    await pumpWith(t, edit(text: 'Benzarti', delta: const Offset(60, 40)));
    expect(covers(t), hasLength(1), reason: 'the old "Ben" is hidden where it was');
    expect(find.text('Benzarti'), findsOneWidget);
  });

  testWidgets('moved only: hidden where it was, its own words shown at the new place', (t) async {
    await pumpWith(t, edit(delta: const Offset(0, 80)));
    expect(covers(t), hasLength(1));
    expect(find.text('Ben'), findsOneWidget);
  });

  testWidgets('deleted: hidden, nothing drawn', (t) async {
    await pumpWith(t, edit(deleted: true));
    expect(covers(t), hasLength(1));
    expect(find.text('Ben'), findsNothing);
  });

  testWidgets('a line drawn word by word (#41) is dragged as one: the edit carries every member, one cover hides the whole line', (t) async {
    const line = ExistingText(5, 'Ben Client', Rect.fromLTWH(100, 100, 80, 10), SourceTextStyle(), members: [6]);
    final history = await pumpWith(t, null, existing: const [line]);
    final box = t.getRect(find.byType(PageEditCanvas));
    final page = doc.pages[0];
    final k = box.width / page.width; // 360 wide: the page is fitted to the width
    final start = box.topLeft + Offset(0, (box.height - page.height * k) / 2) + line.viewRect.center * k;
    await t.dragFrom(start, const Offset(0, 60));
    await t.pump(const Duration(milliseconds: 100));
    final e = history.items.whereType<TextObjectEdit>().single;
    expect(e.members, [6]);
    expect(e.delta.dy, greaterThan(40), reason: 'moved down with the finger');
    expect(covers(t), hasLength(1));
    expect(find.text('Ben Client'), findsOneWidget, reason: 'the line drawn once, at its new place');
  });

  testWidgets('a right-aligned / centred line keeps its edge in the preview; wrapped lines one paragraph pitch apart (#38)', (t) async {
    const box = Rect.fromLTWH(300, 100, 40, 10);
    for (final align in [LineAlign.right, LineAlign.center]) {
      final st = const SourceTextStyle().withParagraph(align, null);
      await pumpWith(
        t,
        TextObjectEdit(page: 0, index: 5, original: box, originalText: '100.00', style: st, text: '12,345.00 total', fit: TextFit.expand),
        existing: [ExistingText(5, '100.00', box, st)],
      );
      final canvas = t.getRect(find.byType(PageEditCanvas));
      final page = doc.pages[0];
      final k = canvas.width / page.width;
      final x0 = canvas.left;
      final shown = t.getRect(find.text('12,345.00 total'));
      expect(shown.width, greaterThan(box.width * k + 10), reason: 'longer than the original');
      if (align == LineAlign.right) {
        expect(shown.right, closeTo(x0 + box.right * k, 3), reason: 'grows to the left from the right edge');
      } else {
        expect(shown.center.dx, closeTo(x0 + box.center.dx * k, 3), reason: 'grows both ways from the centre');
      }
    }
    final para = const SourceTextStyle(size: 12).withParagraph(LineAlign.left, 18);
    await pumpWith(
      t,
      TextObjectEdit(page: 0, index: 5, original: box, originalText: 'Ben', style: para, text: 'Ben and a longer text', fit: TextFit.wrap),
      existing: [ExistingText(5, 'Ben', box, para)],
    );
    expect(t.widget<Text>(find.text('Ben and a longer text')).style!.height, closeTo(18 / 12, 1e-9), reason: 'the paragraph pitch');
  });

  test('twins: the same words drawn again in the same place are one editable box and edited together', () {
    const keys = [
      (index: 1, text: 'Total', bounds: Rect.fromLTWH(10, 10, 40, 10)),
      (index: 2, text: 'Total ', bounds: Rect.fromLTWH(10.3, 10, 40, 10)), // fake bold: drawn again 0.3 pt right
      (index: 3, text: 'Total', bounds: Rect.fromLTWH(10, 200, 40, 10)), // the same word elsewhere: not a twin
      (index: 4, text: 'Tota', bounds: Rect.fromLTWH(10, 10, 40, 10)), // other words in the same place: not a twin
    ];
    expect(textTwinsOf(keys[0], keys), [2]);
    expect(textTwinsOf(keys[2], keys), isEmpty);
    expect(withoutTextTwins(keys, (k) => k).map((k) => k.index), [2, 3, 4], reason: 'the copy drawn last stays listed');
  });
}

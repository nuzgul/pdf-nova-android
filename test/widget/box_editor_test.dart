import 'package:flutter/gestures.dart' show kLongPressTimeout;
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pdf_nova/core/design_system/design_system.dart';
import 'package:pdf_nova/features/pdf_editor/edit_items.dart' show Handle;
import 'package:pdf_nova/features/pdf_tools/box_editor.dart';
import 'package:pdf_nova/features/pdf_tools/page_boxes_screens.dart' show guessTarget;
import 'package:pdf_nova/l10n/generated/app_localizations.dart';

/// A 200 × 300 pt page shown at 2 px/pt, with editable boxes kept in the harness state.
class _Harness extends StatefulWidget {
  const _Harness({this.words, this.preview = false});
  final List<({String text, Rect box})>? words;
  final bool preview;
  @override
  State<_Harness> createState() => _HarnessState();
}

class _HarnessState extends State<_Harness> {
  final boxes = <String, Rect>{'a': const Rect.fromLTWH(20, 20, 50, 30)};
  String? selected;
  final textActions = <(List<Rect>, String)>[];
  var n = 0;

  @override
  Widget build(BuildContext context) => Center(
    child: SizedBox(
      width: 400,
      height: 600,
      child: PageBoxEditor(
        pageSize: const Size(200, 300),
        page: const ColoredBox(color: Colors.white),
        boxes: [for (final e in boxes.entries) EditableBox(e.key, e.value, preview: widget.preview)],
        selectedId: selected,
        onSelect: (id) => setState(() => selected = id),
        onCreate: (r) => setState(() => boxes['new${n++}'] = r),
        onUpdate: (id, r) => setState(() => boxes[id] = r),
        onDelete: (id) => setState(() => boxes.remove(id)),
        words: widget.words,
        textActions: (areas, text, clear) => [
          (
            icon: Icons.add_link,
            label: 'Add link',
            destructive: false,
            onTap: () {
              textActions.add((areas, text));
              clear();
            },
          ),
        ],
      ),
    ),
  );
}

Widget _app(Widget child) => MaterialApp(
  theme: buildPdfNovaTheme(Brightness.light),
  localizationsDelegates: AppLocalizations.localizationsDelegates,
  supportedLocales: AppLocalizations.supportedLocales,
  home: Scaffold(body: child),
);

void main() {
  const page = Size(200, 300);

  test('move stays on the page; resize keeps a minimum size and stays on the page', () {
    const r = Rect.fromLTWH(20, 20, 50, 30);
    expect(moveWithin(r, const Offset(10, 5), page), const Rect.fromLTWH(30, 25, 50, 30));
    expect(moveWithin(r, const Offset(-100, 400), page), const Rect.fromLTWH(0, 270, 50, 30));
    expect(resizeWithin(r, Handle.bottomRight, const Offset(120, 90), page), const Rect.fromLTRB(20, 20, 120, 90));
    expect(resizeWithin(r, Handle.bottomRight, const Offset(0, 0), page, min: 6), const Rect.fromLTRB(20, 20, 26, 26));
    expect(resizeWithin(r, Handle.topLeft, const Offset(-50, -50), page), const Rect.fromLTRB(0, 0, 70, 50));
    expect(resizeWithin(r, Handle.right, const Offset(500, 10), page).right, 200);
  });

  test('selected words become one area per line; the nearest word is found', () {
    const words = [(text: 'Visit', box: Rect.fromLTWH(10, 10, 30, 10)), (text: 'our', box: Rect.fromLTWH(45, 10, 20, 10)), (text: 'website', box: Rect.fromLTWH(10, 25, 45, 10))];
    expect(lineRects(words), [const Rect.fromLTRB(10, 10, 65, 20), const Rect.fromLTWH(10, 25, 45, 10)]);
    expect(wordAt(words, const Offset(50, 15)), 1);
    expect(wordAt(words, const Offset(58, 30)), 2, reason: 'within the slop');
    expect(wordAt(words, const Offset(190, 290)), -1);
  });

  test('selected text suggests the link target', () {
    expect(guessTarget('www.pdfnova.app'), (uri: 'https://www.pdfnova.app', toPage: null));
    expect(guessTarget('https://example.com/a.'), (uri: 'https://example.com/a', toPage: null));
    expect(guessTarget('hello@pdfnova.app'), (uri: 'mailto:hello@pdfnova.app', toPage: null));
    expect(guessTarget('+216 71 000 000'), (uri: 'tel:+21671000000', toPage: null));
    expect(guessTarget('Terms and conditions'), isNull);
  });

  testWidgets('draw a new box, then select it, move it, resize it and delete it', (t) async {
    await t.pumpWidget(_app(const _Harness(preview: true)));
    final st = t.state<_HarnessState>(find.byType(_Harness));
    final origin = t.getTopLeft(find.byType(PageBoxEditor)); // the page fills the 400 × 600 box: 2 px per pt
    Offset at(double x, double y) => origin + Offset(x * 2, y * 2);

    // Draw: drag on an empty area.
    await t.dragFrom(at(100, 150), const Offset(80, 60));
    await t.pump();
    final created = st.boxes.keys.firstWhere((k) => k.startsWith('new'));
    expect(st.boxes[created]!.left, closeTo(100, 1));
    expect(st.boxes[created]!.width, closeTo(40, 3));

    // Select the first box, then move it by dragging its body.
    await t.tapAt(at(45, 35));
    await t.pumpAndSettle();
    expect(st.selected, 'a');
    await t.dragFrom(at(45, 35), const Offset(40, 20));
    await t.pump();
    expect(st.boxes['a']!.topLeft.dx, closeTo(40, 1.5));
    expect(st.boxes['a']!.topLeft.dy, closeTo(30, 1.5));
    expect(st.boxes['a']!.size, const Size(50, 30), reason: 'moving keeps the size');

    // Resize from the bottom-right handle.
    final r = st.boxes['a']!;
    await t.dragFrom(at(r.right, r.bottom), const Offset(20, 10));
    await t.pump();
    expect(st.boxes['a']!.width, closeTo(60, 1.5));
    expect(st.boxes['a']!.height, closeTo(35, 1.5));
    expect(st.boxes['a']!.topLeft, r.topLeft, reason: 'the opposite corner stays put');

    // Delete from the box's X corner (no toolbar: nothing else to offer here).
    expect(find.byKey(const Key('object-delete')), findsOneWidget);
    expect(find.text('Delete'), findsNothing, reason: 'one delete control, not a second one in a toolbar');
    await t.tapAt(at(st.boxes['a']!.right, st.boxes['a']!.top)); // the X sits on the top-right corner of the box
    await t.pump();
    expect(st.boxes.containsKey('a'), isFalse);
  });

  testWidgets('phone scale (0.5 px per point): corner resizes the right way, the middle still moves', (t) async {
    t.view.physicalSize = const Size(400, 600);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    var rect = const Rect.fromLTRB(80, 120, 300, 165); // 45 pt tall: smaller than the 24 dp handle reach (48 pt here)
    await t.pumpWidget(
      _app(
        SizedBox(
          width: 300,
          height: 424,
          child: StatefulBuilder(
            builder: (c, set) => PageBoxEditor(
              pageSize: const Size(600, 848),
              page: const ColoredBox(color: Colors.white),
              boxes: [EditableBox('a', rect)],
              selectedId: 'a',
              onSelect: (_) {},
              onCreate: (_) {},
              onUpdate: (_, r) => set(() => rect = r),
            ),
          ),
        ),
      ),
    );
    final o = t.getTopLeft(find.byType(PageBoxEditor));
    Offset at(double x, double y) => o + Offset(x * .5, y * .5);
    await t.dragFrom(at(300, 165), const Offset(40, 20)); // bottom-right corner
    await t.pump();
    expect(rect.topLeft, const Offset(80, 120), reason: 'the top-left corner stays');
    expect(rect.bottomRight.dx, closeTo(380, 2));
    expect(rect.bottom, closeTo(205, 2), reason: 'height grows, it does not collapse');
    final size = rect.size;
    await t.dragFrom(at(rect.center.dx, rect.center.dy), const Offset(10, 30)); // middle
    await t.pump();
    expect(rect.size, size, reason: 'moved, not resized');
    expect(rect.top, closeTo(180, 2));
  });

  testWidgets('long-press selects a word, sliding extends it; the toolbar acts on the selection', (t) async {
    const words = [(text: 'Visit', box: Rect.fromLTWH(100, 200, 30, 10)), (text: 'our', box: Rect.fromLTWH(135, 200, 20, 10)), (text: 'website', box: Rect.fromLTWH(100, 215, 45, 10))];
    await t.pumpWidget(_app(const _Harness(words: words)));
    final st = t.state<_HarnessState>(find.byType(_Harness));
    final origin = t.getTopLeft(find.byType(PageBoxEditor));
    Offset at(double x, double y) => origin + Offset(x * 2, y * 2);

    final g = await t.startGesture(at(110, 205));
    await t.pump(kLongPressTimeout + const Duration(milliseconds: 50));
    await g.moveTo(at(120, 220));
    await t.pump();
    await g.up();
    await t.pump();
    expect(find.text('Add link'), findsOneWidget);
    await t.tap(find.text('Add link'));
    await t.pump();
    final (areas, text) = st.textActions.single;
    expect(text, 'Visit our website');
    expect(areas, hasLength(2), reason: 'one area per line');

    // Double-tap selects a single word.
    await t.tapAt(at(140, 205));
    await t.pump(const Duration(milliseconds: 50));
    await t.tapAt(at(140, 205));
    await t.pumpAndSettle();
    await t.tap(find.text('Add link'));
    await t.pump();
    expect(st.textActions.last.$2, 'our');
  });
}

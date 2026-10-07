import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pdf_nova/core/design_system/design_system.dart';
import 'package:pdf_nova/features/sign/sign_layout.dart';
import 'package:pdf_nova/features/sign/signature_capture.dart';

Widget _app(Widget child) => MaterialApp(
  theme: buildPdfNovaTheme(Brightness.light),
  home: Scaffold(body: child),
);

class _Stage extends StatefulWidget {
  const _Stage();
  @override
  State<_Stage> createState() => _StageState();
}

/// The signing panel's content: tabs (40 px) and, while Draw is open, a 200 px pad.
class _StageState extends State<_Stage> {
  bool placing = false;
  bool drawing = false;
  void place(bool v) => setState(() => placing = v);
  void draw(bool v) => setState(() => drawing = v);
  @override
  Widget build(BuildContext context) => SizedBox(
    height: 600,
    child: SignLayout(
      placing: placing,
      preview: const ColoredBox(key: Key('preview'), color: Colors.white),
      pageBar: const SizedBox(height: 48),
      full: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const SizedBox(key: Key('tabs'), height: 40),
          if (drawing) const SizedBox(key: Key('pad'), height: 200),
        ],
      ),
      compact: const SizedBox(key: Key('compact'), height: 70),
    ),
  );
}

void main() {
  testWidgets('drawing on the pad never scrolls the page around it, even straight down', (t) async {
    final pad = SignaturePadController();
    final scroll = ScrollController();
    await t.pumpWidget(
      _app(
        ListView(
          controller: scroll,
          children: [
            const SizedBox(height: 200),
            SizedBox(
              height: 300,
              child: SignaturePad(controller: pad, color: Colors.black, width: 3, semanticLabel: 'Signature pad'),
            ),
            const SizedBox(height: 1200),
          ],
        ),
      ),
    );
    final start = t.getCenter(find.byType(SignaturePad)) - const Offset(0, 100);
    final g = await t.startGesture(start);
    for (var i = 1; i <= 10; i++) {
      await g.moveTo(start + Offset(3.0 * i, 18.0 * i)); // a mostly vertical stroke
      await t.pump();
    }
    await g.up();
    await t.pump();
    expect(scroll.offset, 0, reason: 'the stroke belongs to the pad');
    expect(pad.strokes, hasLength(1));
    expect(pad.strokes.single.length, greaterThan(8));

    // Outside the pad the list still scrolls normally.
    await t.dragFrom(t.getTopLeft(find.byType(ListView)) + const Offset(100, 100), const Offset(0, -300));
    await t.pumpAndSettle();
    expect(scroll.offset, greaterThan(0));
  });

  testWidgets('a second finger on the pad is ignored', (t) async {
    final pad = SignaturePadController();
    await t.pumpWidget(
      _app(
        SizedBox(
          height: 300,
          child: SignaturePad(controller: pad, color: Colors.black, width: 3, semanticLabel: 'pad'),
        ),
      ),
    );
    final c = t.getCenter(find.byType(SignaturePad));
    final a = await t.startGesture(c);
    final b = await t.startGesture(c + const Offset(50, 0), pointer: 7);
    await b.moveBy(const Offset(10, 10));
    await a.moveBy(const Offset(20, 5));
    await a.up();
    await b.up();
    expect(pad.strokes, hasLength(1));
  });

  testWidgets('no space is kept for a closed pad; Draw grows the panel smoothly, the preview gives way', (t) async {
    await t.pumpWidget(_app(const _Stage()));
    double previewH() => t.getSize(find.byKey(const Key('preview'))).height;
    expect(find.byKey(const Key('pad')), findsNothing);
    expect(previewH(), closeTo(600 - 40, .5), reason: 'the panel is only as tall as the tabs; the page bar floats over the page (round 8 #45)');
    final closed = previewH();

    final st = t.state<_StageState>(find.byType(_Stage));
    st.draw(true);
    await t.pump();
    await t.pump(const Duration(milliseconds: 160));
    final mid = previewH();
    expect(mid, lessThan(closed), reason: 'animating, not jumping');
    await t.pumpAndSettle();
    expect(previewH(), closeTo(600 - 240, .5), reason: 'room made for the 200 px pad');
    expect(mid, greaterThan(previewH()));

    st.draw(false);
    await t.pumpAndSettle();
    expect(previewH(), closeTo(closed, .5), reason: 'closing the pad gives the room back');
  });

  testWidgets('placing: the panel contracts to its slim bar; deleting brings the signing panel back', (t) async {
    await t.pumpWidget(_app(const _Stage()));
    final st = t.state<_StageState>(find.byType(_Stage));
    st.draw(true);
    await t.pumpAndSettle();
    double previewH() => t.getSize(find.byKey(const Key('preview'))).height;
    final signing = previewH();
    st.place(true);
    await t.pumpAndSettle();
    expect(find.byKey(const Key('compact')), findsOneWidget);
    expect(find.byKey(const Key('pad')), findsNothing);
    expect(previewH(), closeTo(600 - 70, .5));
    st.place(false);
    await t.pumpAndSettle();
    expect(previewH(), closeTo(signing, .5));
  });

  testWidgets('on a short screen the panel stops growing and its content scrolls', (t) async {
    await t.pumpWidget(
      _app(
        SizedBox(
          height: 400,
          child: SignLayout(
            placing: false,
            preview: const ColoredBox(key: Key('preview'), color: Colors.white),
            pageBar: const SizedBox(height: 48),
            full: const SizedBox(height: 900),
            compact: const SizedBox(height: 70),
          ),
        ),
      ),
    );
    await t.pumpAndSettle();
    expect(t.getSize(find.byKey(const Key('preview'))).height, greaterThanOrEqualTo(140 - .5));
    expect(t.takeException(), isNull);
  });
}

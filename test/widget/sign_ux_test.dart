import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:paperly/core/design_system/design_system.dart';
import 'package:paperly/features/sign/sign_layout.dart';
import 'package:paperly/features/sign/signature_capture.dart';

Widget _app(Widget child) => MaterialApp(theme: buildPaperlyTheme(Brightness.light), home: Scaffold(body: child));

class _Stage extends StatefulWidget {
  const _Stage();
  @override
  State<_Stage> createState() => _StageState();
}

class _StageState extends State<_Stage> {
  bool placing = false;
  void place(bool v) => setState(() => placing = v);
  @override
  Widget build(BuildContext context) => SizedBox(
    height: 600,
    child: SignLayout(
      placing: placing,
      preview: const ColoredBox(key: Key('preview'), color: Colors.white),
      pageBar: const SizedBox(height: 48),
      full: const ColoredBox(key: Key('pad'), color: Colors.blue),
      compact: const ColoredBox(key: Key('compact'), color: Colors.green),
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
    await t.pumpWidget(_app(SizedBox(height: 300, child: SignaturePad(controller: pad, color: Colors.black, width: 3, semanticLabel: 'pad'))));
    final c = t.getCenter(find.byType(SignaturePad));
    final a = await t.startGesture(c);
    final b = await t.startGesture(c + const Offset(50, 0), pointer: 7);
    await b.moveBy(const Offset(10, 10));
    await a.moveBy(const Offset(20, 5));
    await a.up();
    await b.up();
    expect(pad.strokes, hasLength(1));
  });

  testWidgets('placing: the pad contracts while the preview expands; deleting brings the pad back', (t) async {
    await t.pumpWidget(_app(const _Stage()));
    double previewH() => t.getSize(find.byKey(const Key('preview'))).height;
    final signing = previewH();
    expect(t.getSize(find.byKey(const Key('pad'))).height, closeTo(SignLayout.fullHeightFor(600), .5));
    expect(SignLayout.fullHeightFor(600) / 600, greaterThan(.6), reason: 'a large pad');

    final st = t.state<_StageState>(find.byType(_Stage));
    st.place(true);
    await t.pump();
    await t.pump(const Duration(milliseconds: 160));
    final mid = previewH();
    expect(mid, greaterThan(signing), reason: 'animating, not jumping');
    await t.pumpAndSettle();
    final placed = previewH();
    expect(placed, greaterThan(mid));
    expect(placed, closeTo(600 - 48 - SignLayout.compactHeight, .5));
    expect(find.byKey(const Key('compact')), findsOneWidget);
    expect(find.byKey(const Key('pad')), findsNothing);

    st.place(false); // the placed signature was deleted
    await t.pump();
    await t.pump(const Duration(milliseconds: 160));
    expect(previewH(), lessThan(placed));
    await t.pumpAndSettle();
    expect(previewH(), closeTo(signing, .5));
    expect(find.byKey(const Key('pad')), findsOneWidget);
  });
}

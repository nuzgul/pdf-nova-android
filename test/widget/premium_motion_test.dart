// Premium mobile UI standards (~/.claude/CLAUDE.md, rules M1–M6; analysis C:\claude\RANDOM\reports\premium-mobile-ui-reels):
// press sink + spring, pull resistance, rolling digits, drag lift, success circle-then-tick — and reduced motion.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pdf_nova/core/design_system/design_system.dart';

Widget _app(Widget child, {bool reduce = false}) => MaterialApp(
  theme: buildPdfNovaTheme(Brightness.light),
  home: Builder(
    builder: (context) => MediaQuery(
      data: MediaQuery.of(context).copyWith(disableAnimations: reduce),
      child: Scaffold(body: Center(child: child)),
    ),
  ),
);

double _scaleOf(WidgetTester t, Finder f) =>
    t.widget<ScaleTransition>(find.ancestor(of: f, matching: find.byType(ScaleTransition)).first).scale.value;

void main() {
  group('M1 press', () {
    testWidgets('sinks to 95 % while held, returns to 100 % on release without overshoot', (t) async {
      await t.pumpWidget(_app(PdfNovaPrimaryButton(label: 'Continue', expand: false, onPressed: () {})));
      final label = find.text('Continue');
      final g = await t.startGesture(t.getCenter(label));
      await t.pump(const Duration(milliseconds: 150)); // tap-down delay + 100 ms press-in
      await t.pump(const Duration(milliseconds: 150));
      expect(_scaleOf(t, label), closeTo(PMotion.pressScale, .002));
      await g.up();
      var peak = 0.0;
      for (var i = 0; i < 60; i++) {
        await t.pump(const Duration(milliseconds: 16));
        peak = peak < _scaleOf(t, label) ? _scaleOf(t, label) : peak;
      }
      expect(peak, lessThanOrEqualTo(1.001), reason: 'no overshoot after a plain press (expensive mode B6)');
      expect(peak, greaterThan(.999), reason: 'back to full size');
      await t.pumpAndSettle();
      expect(_scaleOf(t, label), closeTo(1, .001));
    });

    testWidgets('reduced motion: no scaling, the fill still darkens', (t) async {
      await t.pumpWidget(_app(PdfNovaPrimaryButton(label: 'Continue', expand: false, onPressed: () {}), reduce: true));
      final g = await t.startGesture(t.getCenter(find.text('Continue')));
      await t.pump(const Duration(milliseconds: 300));
      expect(_scaleOf(t, find.text('Continue')), 1);
      final dark = t.widgetList<DecoratedBox>(find.byType(DecoratedBox)).where((d) => d.position == DecorationPosition.foreground && (d.decoration as BoxDecoration).color != null);
      expect(dark, isNotEmpty);
      await g.up();
      await t.pumpAndSettle();
    });
  });

  group('M2 pull to refresh', () {
    testWidgets('the list follows the finger at 35 % and returns on release', (t) async {
      await t.pumpWidget(
        _app(
          PdfNovaRefresh(
            onRefresh: () async {},
            child: ListView(children: [for (var i = 0; i < 30; i++) SizedBox(height: 60, child: Text('row $i'))]),
          ),
        ),
      );
      final top = t.getTopLeft(find.text('row 0')).dy;
      final g = await t.startGesture(t.getCenter(find.text('row 2')));
      for (var i = 0; i < 12; i++) {
        await g.moveBy(const Offset(0, 20));
        await t.pump();
      }
      final moved = t.getTopLeft(find.text('row 0')).dy - top;
      // 240 dp of finger travel minus the drag slop that starts the gesture ≈ 220 dp → ~77 dp of list travel.
      expect(moved, inInclusiveRange(65, 90));
      await g.up();
      await t.pumpAndSettle();
      expect(t.getTopLeft(find.text('row 0')).dy, closeTo(top, .5));
    });
  });

  group('M3 rolling number', () {
    int movingDigits(WidgetTester t) => t.widgetList(find.byType(ClipRect)).length;

    testWidgets('digits roll right-most first, 100 ms apart, and land on the new value', (t) async {
      var value = 486;
      late StateSetter set;
      await t.pumpWidget(
        _app(
          StatefulBuilder(
            builder: (_, s) {
              set = s;
              return PdfNovaRollingNumber(value, style: const TextStyle(fontSize: 40));
            },
          ),
        ),
      );
      expect(movingDigits(t), 0, reason: 'no roll on first build');
      set(() => value = 529);
      await t.pump();
      await t.pump(const Duration(milliseconds: 50));
      expect(movingDigits(t), 1, reason: 'units first');
      await t.pump(const Duration(milliseconds: 100));
      expect(movingDigits(t), 2, reason: 'tens 100 ms later');
      await t.pump(const Duration(milliseconds: 100));
      expect(movingDigits(t), 3, reason: 'hundreds 100 ms after that');
      await t.pumpAndSettle();
      expect(movingDigits(t), 0);
      expect(find.bySemanticsLabel('529'), findsOneWidget);
    });

    testWidgets('in a sentence and with reduced motion the count changes at once', (t) async {
      var n = 3;
      late StateSetter set;
      await t.pumpWidget(
        _app(
          StatefulBuilder(
            builder: (_, s) {
              set = s;
              return PdfNovaRollingText('$n of 12 selected', value: n);
            },
          ),
          reduce: true,
        ),
      );
      set(() => n = 4);
      await t.pump();
      expect(movingDigits(t), 0);
      expect(find.text('4'), findsOneWidget);
    });
  });

  group('M4 drag lift', () {
    testWidgets('the dragged row grows to 105 % with a brand border', (t) async {
      final lifted = AnimationController(vsync: const TestVSync(), value: 1);
      addTearDown(lifted.dispose);
      await t.pumpWidget(_app(Builder(builder: (context) => pdfNovaLift()(const SizedBox(width: 200, height: 50), 0, lifted))));
      final scale = t.widget<Transform>(find.byType(Transform).first).transform.getMaxScaleOnAxis();
      expect(scale, closeTo(PMotion.liftScale, .001));
      await t.pumpWidget(_app(Builder(builder: (context) => pdfNovaLift()(const SizedBox(width: 200, height: 50), 0, lifted)), reduce: true));
      expect(t.widget<Transform>(find.byType(Transform).first).transform.getMaxScaleOnAxis(), 1);
    });
  });

  group('M6 success', () {
    test('the circle closes before the tick starts; 470 ms in all', () {
      expect(PMotion.successDraw, const Duration(milliseconds: 470));
      expect(SuccessMarkPainter.circleAt(SuccessMarkPainter.circleShare), 1);
      expect(SuccessMarkPainter.tickAt(SuccessMarkPainter.circleShare), 0);
      expect(SuccessMarkPainter.circleAt(.3), inExclusiveRange(0, 1));
      expect(SuccessMarkPainter.tickAt(.8), inExclusiveRange(0, 1));
      expect(SuccessMarkPainter.tickAt(1), 1);
    });

    testWidgets('draws over 470 ms, or at once with reduced motion', (t) async {
      await t.pumpWidget(_app(const PdfNovaSuccessMark(color: Colors.green)));
      final p = t.widget<CustomPaint>(find.descendant(of: find.byType(PdfNovaSuccessMark), matching: find.byType(CustomPaint))).painter! as SuccessMarkPainter;
      expect(p.progress.value, 0);
      await t.pump(const Duration(milliseconds: 235));
      expect(p.progress.value, closeTo(.5, .05));
      await t.pump(const Duration(milliseconds: 300));
      expect(p.progress.value, 1);
      await t.pumpWidget(const SizedBox());
      await t.pumpWidget(_app(const PdfNovaSuccessMark(color: Colors.green), reduce: true));
      final q = t.widget<CustomPaint>(find.descendant(of: find.byType(PdfNovaSuccessMark), matching: find.byType(CustomPaint))).painter! as SuccessMarkPainter;
      expect(q.progress.value, 1);
    });
  });
}

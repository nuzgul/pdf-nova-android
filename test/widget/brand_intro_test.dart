import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:paperly/core/design_system/design_system.dart';

Widget _app(Widget child, {bool reduceMotion = false}) => MaterialApp(
  theme: buildPaperlyTheme(Brightness.light),
  home: MediaQuery(
    data: MediaQueryData(disableAnimations: reduceMotion),
    child: child,
  ),
);

Finder _masks() => find.descendant(of: find.byType(PaperlyWordmark), matching: find.byType(ShaderMask));
double _rise(WidgetTester t) => t.widget<Transform>(find.descendant(of: find.byType(PaperlyWordmark), matching: find.byType(Transform)).first).transform.getTranslation().y;

void main() {
  testWidgets('the app name reveals after the mark, then settles still', (t) async {
    var done = false;
    await t.pumpWidget(_app(PaperlyIntro(onDone: () => done = true)));
    await t.pump(const Duration(milliseconds: 300));
    expect(t.widget<PaperlyWordmark>(find.byType(PaperlyWordmark)).progress, 0, reason: 'the mark comes first');
    await t.pump(const Duration(milliseconds: 600)); // ~0.9 s: half-way through the name
    final mid = t.widget<PaperlyWordmark>(find.byType(PaperlyWordmark)).progress;
    expect(mid, inExclusiveRange(0.2, 0.8));
    expect(_masks(), findsWidgets, reason: 'soft left-to-right reveal in progress');
    expect(_rise(t), greaterThan(0), reason: 'still rising into place');
    await t.pump(const Duration(milliseconds: 460)); // ~1.36 s: animation complete
    expect(t.widget<PaperlyWordmark>(find.byType(PaperlyWordmark)).progress, 1);
    expect(_masks(), findsNothing, reason: 'the finished wordmark is plain text');
    expect(find.text('Paperly'), findsOneWidget);
    await t.pump(const Duration(milliseconds: 300)); // short hold, then the fade to the app
    await t.pumpAndSettle();
    expect(done, isTrue);
  });

  testWidgets('reduced motion: the name is shown still, no reveal', (t) async {
    await t.pumpWidget(_app(PaperlyIntro(onDone: () {}), reduceMotion: true));
    await t.pump();
    expect(t.widget<PaperlyWordmark>(find.byType(PaperlyWordmark)).progress, 1);
    expect(_masks(), findsNothing);
    await t.pump(const Duration(milliseconds: 400));
    await t.pumpAndSettle();
  });
}

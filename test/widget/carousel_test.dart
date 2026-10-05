import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pdf_nova/core/design_system/design_system.dart';

Widget _app(Widget child, {bool reduceMotion = false, TextDirection dir = TextDirection.ltr}) => MaterialApp(
  theme: buildPdfNovaTheme(Brightness.light),
  home: MediaQuery(
    data: MediaQueryData(size: const Size(360, 640), disableAnimations: reduceMotion),
    child: Directionality(
      textDirection: dir,
      child: Scaffold(body: Center(child: child)),
    ),
  ),
);

List<Widget> _chips(int n) => [for (var i = 0; i < n; i++) SizedBox(key: ValueKey(i), width: 100, height: 40, child: Text('Chip $i'))];

double _opacity(WidgetTester t, String key) => t.widget<AnimatedOpacity>(find.descendant(of: find.byKey(ValueKey(key)), matching: find.byType(AnimatedOpacity))).opacity;

ScrollPosition _pos(WidgetTester t) => t.state<ScrollableState>(find.byType(Scrollable)).position;

void main() {
  testWidgets('right arrow while more is hidden; left arrow once scrolled; each fades at its end', (t) async {
    await t.pumpWidget(_app(PdfNovaHScroll(children: _chips(10)), reduceMotion: true));
    await t.pump();
    expect(_opacity(t, 'hscroll-forward'), 1);
    expect(_opacity(t, 'hscroll-back'), 0);

    _pos(t).jumpTo(100);
    await t.pump();
    await t.pump();
    expect(_opacity(t, 'hscroll-back'), 1);
    expect(_opacity(t, 'hscroll-forward'), 1);

    await t.drag(find.byType(PdfNovaHScroll), const Offset(-3000, 0));
    await t.pumpAndSettle();
    expect(_pos(t).pixels, _pos(t).maxScrollExtent);
    expect(_opacity(t, 'hscroll-forward'), 0, reason: 'end reached');
    expect(_opacity(t, 'hscroll-back'), 1);

    await t.tap(find.byKey(const ValueKey('hscroll-back')));
    await t.pumpAndSettle();
    expect(_pos(t).pixels, lessThan(_pos(t).maxScrollExtent), reason: 'the arrow pages back');
  });

  testWidgets('everything fits: no arrows, no peek', (t) async {
    await t.pumpWidget(_app(PdfNovaHScroll(children: _chips(2))));
    await t.pump(const Duration(seconds: 2));
    expect(_opacity(t, 'hscroll-forward'), 0);
    expect(_opacity(t, 'hscroll-back'), 0);
    expect(_pos(t).pixels, 0);
  });

  testWidgets('first time on screen: a small peek that settles back to the start', (t) async {
    await t.pumpWidget(_app(PdfNovaHScroll(children: _chips(10))));
    await t.pump();
    expect(_pos(t).pixels, 0);
    await t.pump(const Duration(milliseconds: 500)); // the peek starts after a short pause
    await t.pump(const Duration(milliseconds: 300));
    final peak = _pos(t).pixels;
    expect(peak, greaterThan(4), reason: 'moved a little');
    expect(peak, lessThanOrEqualTo(18));
    await t.pumpAndSettle();
    expect(_pos(t).pixels, 0, reason: 'settled back');
    await t.pump(const Duration(seconds: 3));
    expect(_pos(t).pixels, 0, reason: 'only once');
  });

  testWidgets('reduced motion: no peek', (t) async {
    await t.pumpWidget(_app(PdfNovaHScroll(children: _chips(10)), reduceMotion: true));
    await t.pump(const Duration(seconds: 2));
    await t.pumpAndSettle();
    expect(_pos(t).pixels, 0);
  });

  testWidgets('two rows scroll together (Document Insights)', (t) async {
    await t.pumpWidget(_app(PdfNovaHScroll(rows: 2, children: _chips(8)), reduceMotion: true));
    await t.pump();
    final first = t.getTopLeft(find.byKey(const ValueKey(0)));
    final fifth = t.getTopLeft(find.byKey(const ValueKey(4)));
    expect(fifth.dy, greaterThan(first.dy), reason: 'chips 4-7 on the second row');
    expect(fifth.dx, first.dx);
    await t.drag(find.byType(PdfNovaHScroll), const Offset(-150, 0));
    await t.pumpAndSettle();
    expect(t.getTopLeft(find.byKey(const ValueKey(0))).dx, t.getTopLeft(find.byKey(const ValueKey(4))).dx, reason: 'both rows moved together');
  });

  testWidgets('right-to-left: the forward arrow is on the left', (t) async {
    await t.pumpWidget(_app(PdfNovaHScroll(children: _chips(10)), reduceMotion: true, dir: TextDirection.rtl));
    await t.pump();
    expect(_opacity(t, 'hscroll-forward'), 1);
    expect(t.getCenter(find.byKey(const ValueKey('hscroll-forward'))).dx, lessThan(180));
  });
}

// premium-ui "make it expensive" checks that a still cannot show (docs/ui-premium/AUDIT-expensive-2026-11-20.md):
// press feedback on touch-down, haptics only on the moments that matter, reduced motion for programmatic scrolls.
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pdf_nova/core/design_system/design_system.dart';

Widget _app(Widget child, {bool reduce = false}) => MaterialApp(
  theme: buildPdfNovaTheme(Brightness.light),
  home: Builder(
    builder: (context) => MediaQuery(
      data: MediaQuery.of(context).copyWith(disableAnimations: reduce),
      child: Scaffold(body: child),
    ),
  ),
);

bool _pressed(WidgetTester t) => t
    .widgetList<DecoratedBox>(find.byType(DecoratedBox))
    .any((d) => d.position == DecorationPosition.foreground && (d.decoration as BoxDecoration).color != null);

/// Milliseconds from touch-down to the first frame that shows the pressed layer (10 ms steps).
Future<int> _pressDelay(WidgetTester t, Finder target) async {
  final g = await t.startGesture(t.getCenter(target));
  var ms = 0;
  await t.pump();
  while (!_pressed(t) && ms < 400) {
    await t.pump(const Duration(milliseconds: 10));
    ms += 10;
  }
  await g.up();
  await t.pumpAndSettle();
  return ms;
}

List<String> _haptics(WidgetTester t) {
  final calls = <String>[];
  t.binding.defaultBinaryMessenger.setMockMethodCallHandler(SystemChannels.platform, (call) async {
    if (call.method == 'HapticFeedback.vibrate') calls.add('${call.arguments}');
    return null;
  });
  addTearDown(() => t.binding.defaultBinaryMessenger.setMockMethodCallHandler(SystemChannels.platform, null));
  return calls;
}

void main() {
  testWidgets('A1: press feedback on touch-down — at once alone, within 100 ms inside a scrolling list', (t) async {
    await t.pumpWidget(_app(Center(child: PdfNovaPrimaryButton(label: 'Alone', expand: false, onPressed: () {}))));
    final alone = await _pressDelay(t, find.text('Alone'));
    await t.pumpWidget(_app(ListView(children: [for (var i = 0; i < 3; i++) PdfNovaPrimaryButton(label: 'Row $i', onPressed: () {})])));
    final inList = await _pressDelay(t, find.text('Row 1'));
    // ignore: avoid_print
    print('press delay: alone $alone ms, in a scrolling list $inList ms');
    expect(alone, lessThanOrEqualTo(10));
    expect(inList, lessThanOrEqualTo(110), reason: 'Flutter (and Android) wait kPressTimeout = 100 ms inside a scrollable');
  });

  testWidgets('A5: an ordinary tap does not buzz; a real success and a switch flip do', (t) async {
    final calls = _haptics(t);
    await t.pumpWidget(_app(Center(child: PdfNovaPrimaryButton(label: 'Go', expand: false, onPressed: () {}))));
    await t.tap(find.text('Go'));
    await t.pumpAndSettle();
    final onTap = calls.length;
    var on = false;
    await t.pumpWidget(_app(Center(child: StatefulBuilder(builder: (_, set) => StitchToggle(value: on, onChanged: (v) => set(() => on = v))))));
    await t.tap(find.byType(StitchToggle));
    await t.pumpAndSettle();
    final onToggle = calls.length - onTap;
    await t.pumpWidget(_app(const Center(child: PdfNovaSuccessMark(color: Colors.green))));
    await t.pumpAndSettle();
    final onSuccess = calls.length - onTap - onToggle;
    // ignore: avoid_print
    print('haptics: tap $onTap, switch $onToggle, success $onSuccess ($calls)');
    expect(onTap, 0);
    expect(onToggle, 1);
    expect(onSuccess, 1);
  });

  testWidgets('B9: under reduced motion a programmatic scroll jumps in the same frame', (t) async {
    final c = ScrollController();
    addTearDown(c.dispose);
    late BuildContext ctx;
    await t.pumpWidget(
      _app(
        Builder(
          builder: (context) {
            ctx = context;
            return ListView(controller: c, children: [for (var i = 0; i < 50; i++) SizedBox(height: 80, child: Text('$i'))]);
          },
        ),
        reduce: true,
      ),
    );
    PMotion.scroll(ctx, c.position, 1200);
    await t.pump();
    expect(c.offset, 1200);
    await t.pumpWidget(_app(ListView(controller: c, children: [for (var i = 0; i < 50; i++) SizedBox(height: 80, child: Text('$i'))])));
    c.jumpTo(1200);
    await t.pump();
    PMotion.scroll(t.element(find.byType(ListView)), c.position, 0);
    await t.pump(const Duration(milliseconds: 50));
    expect(c.offset, greaterThan(0), reason: 'animates when motion is allowed');
    await t.pumpAndSettle();
    expect(c.offset, 0);
  });

  testWidgets('B9: under reduced motion movement is instant (switch knob, collapsing panel)', (t) async {
    Future<(AlignmentGeometry, AlignmentGeometry)> flip({required bool reduce}) async {
      var on = false;
      await t.pumpWidget(const SizedBox()); // a fresh switch: no animation left from the previous case
      await t.pumpWidget(_app(Center(child: StatefulBuilder(builder: (_, set) => StitchToggle(value: on, onChanged: (v) => set(() => on = v)))), reduce: reduce));
      AlignmentGeometry knob() => t.widget<Align>(find.descendant(of: find.byType(AnimatedAlign), matching: find.byType(Align)).first).alignment;
      await t.tap(find.byType(StitchToggle));
      await t.pump(); // the tap frame
      final first = knob();
      await t.pumpAndSettle();
      return (first, knob());
    }

    final still = await flip(reduce: true);
    expect(still.$1, still.$2, reason: 'the knob is at its end in the tap frame');
    final moving = await flip(reduce: false);
    expect(moving.$1, isNot(moving.$2), reason: 'the knob glides when motion is allowed');

    var open = true;
    await t.pumpWidget(
      _app(
        StatefulBuilder(
          builder: (context, set) => Column(
            children: [
              TextButton(onPressed: () => set(() => open = !open), child: const Text('fold')),
              AnimatedSize(duration: PMotion.size(context, PMotion.base), child: open ? const SizedBox(height: 200) : const SizedBox(width: double.infinity)),
            ],
          ),
        ),
        reduce: true,
      ),
    );
    await t.tap(find.text('fold'));
    await t.pump();
    await t.pump(const Duration(milliseconds: 16));
    expect(t.getSize(find.byType(AnimatedSize)).height, 0, reason: 'collapsed one frame after the tap');
  });
}

// Round 8 #10 / #69: "More options below" is a centred pill first; after a tap or a manual scroll it folds into an
// arrow-only disc on the end side that keeps a subtle motion (one cue every few seconds, nothing drawn in between,
// none with reduced motion) and scrolls the next hidden section to the top; 48 dp touch target, a screen-reader tap.
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pdf_nova/core/design_system/design_system.dart';
import 'package:pdf_nova/features/tools/workspace_ui.dart';
import 'package:pdf_nova/l10n/generated/app_localizations.dart';

const _size = Size(360, 640);
const _sections = [300.0, 250.0, 400.0, 350.0, 500.0, 300.0];

Widget _app({bool reduceMotion = false, TextDirection dir = TextDirection.ltr, bool column = true}) => MaterialApp(
  theme: buildPdfNovaTheme(Brightness.light),
  localizationsDelegates: const [AppLocalizations.delegate],
  home: Directionality(
    textDirection: dir,
    child: MediaQuery(
      data: MediaQueryData(size: _size, disableAnimations: reduceMotion),
      child: Scaffold(
        body: MoreBelowHint(
          child: column
              ? SingleChildScrollView(
                  child: Column(
                    children: [for (final (i, h) in _sections.indexed) SizedBox(key: ValueKey('s$i'), height: h, child: Text('Section $i'))],
                  ),
                )
              : ListView(children: [for (var i = 0; i < 30; i++) SizedBox(height: 100, child: Text('row $i'))]),
        ),
      ),
    ),
  ),
);

Finder get _control => find.byKey(const ValueKey('more-below'));
ScrollPosition _pos(WidgetTester t) => t.state<ScrollableState>(find.byType(Scrollable)).position;

Future<void> _show(WidgetTester t, Widget app) async {
  await t.binding.setSurfaceSize(_size);
  addTearDown(() => t.binding.setSurfaceSize(null));
  await t.pumpWidget(app);
  for (var i = 0; i < 25; i++) {
    await t.pump(const Duration(milliseconds: 200)); // the first cue plays and ends
  }
}

/// Lets the fold (320 ms), the glide and a scroll (520 ms) finish; well inside the resting pause.
Future<void> _settle(WidgetTester t) async {
  for (var i = 0; i < 8; i++) {
    await t.pump(const Duration(milliseconds: 100));
  }
}

void main() {
  testWidgets('centred pill first; a tap folds it into an arrow disc on the right that scrolls section by section', (t) async {
    await _show(t, _app());
    expect(find.text('More options below'), findsOneWidget);
    final pill = t.getRect(_control);
    expect(pill.center.dx, closeTo(_size.width / 2, 1), reason: 'centred');

    await t.tap(_control);
    await _settle(t);
    expect(find.text('More options below'), findsNothing);
    final disc = t.getRect(_control);
    expect(disc.size, const Size(40, 40));
    expect(disc.right, closeTo(_size.width - PSpace.margin, 1), reason: 'arrow-only on the end side');
    // The first hidden section (2: 550–950 dp) is brought to the top, 8 dp of the one before stay visible.
    expect(_pos(t).pixels, closeTo(550 - 8, .5));
    expect(t.getRect(find.byKey(const ValueKey('s2'))).top, closeTo(8, .5));

    await t.tap(_control);
    await _settle(t);
    expect(t.getRect(find.byKey(const ValueKey('s3'))).top, closeTo(8, .5), reason: 'the next hidden section');
  });

  testWidgets('a manual scroll also folds it to the right; RTL puts the disc on the left', (t) async {
    await _show(t, _app(dir: TextDirection.rtl, column: false));
    await t.drag(find.byType(ListView), const Offset(0, -200));
    await _settle(t);
    expect(find.text('More options below'), findsNothing);
    expect(t.getRect(_control).left, closeTo(PSpace.margin, 1));
  });

  testWidgets('the resting disc keeps a subtle motion: one short cue every few seconds, idle in between', (t) async {
    await _show(t, _app());
    expect(t.binding.hasScheduledFrame, isFalse, reason: 'the pill cue played and stopped');
    await t.drag(find.byType(SingleChildScrollView), const Offset(0, -60));
    await t.pump(const Duration(milliseconds: 400));
    await t.pump(const Duration(seconds: 2));
    expect(t.binding.hasScheduledFrame, isFalse, reason: 'nothing drawn while it rests');
    await t.pump(MoreBelowHint.rest);
    expect(t.binding.hasScheduledFrame, isTrue, reason: 'the arrow drops through its disc again');
    final arrow = find.descendant(of: _control, matching: find.byType(Opacity));
    await t.pump(const Duration(milliseconds: 300));
    expect(t.widget<Opacity>(arrow).opacity, lessThan(1), reason: 'the arrow moves');
    await t.pump(const Duration(seconds: 2));
    expect(t.binding.hasScheduledFrame, isFalse, reason: 'and rests again');
    await t.pump(MoreBelowHint.rest);
    await t.pump(const Duration(milliseconds: 300));
    expect(t.widget<Opacity>(arrow).opacity, lessThan(1), reason: 'again and again');
    await t.pumpWidget(const SizedBox());
  });

  testWidgets('reduced motion: no cue at all, still folds and scrolls', (t) async {
    await _show(t, _app(reduceMotion: true));
    await t.tap(_control);
    await _settle(t);
    await t.pump(MoreBelowHint.rest * 3);
    expect(t.binding.hasScheduledFrame, isFalse);
    expect(_pos(t).pixels, greaterThan(0));
  });

  testWidgets('48 dp touch target around the 40 dp disc and a screen-reader tap action', (t) async {
    final semantics = t.ensureSemantics();
    await _show(t, _app());
    await t.tap(_control);
    await _settle(t);
    final disc = t.getRect(_control);
    final before = _pos(t).pixels;
    await t.tapAt(disc.topLeft + const Offset(-3, -3)); // outside the disc, inside the 48 dp target
    await _settle(t);
    expect(_pos(t).pixels, greaterThan(before));

    final node = t.getSemantics(find.ancestor(of: _control, matching: find.byType(Semantics)).first);
    expect(node.label, 'More options below');
    expect(node.getSemanticsData().hasAction(SemanticsAction.tap), isTrue);
    expect(node.rect.size.shortestSide, greaterThanOrEqualTo(48));
    final at = _pos(t).pixels;
    node.owner!.performAction(node.id, SemanticsAction.tap);
    await _settle(t);
    expect(_pos(t).pixels, greaterThan(at), reason: 'TalkBack double tap scrolls on');
    semantics.dispose();
  });
}

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:paperly/core/design_system/design_system.dart';

void main() {
  Widget app({required bool reduceMotion, required VoidCallback onUpgrade}) => MaterialApp(
        theme: buildPaperlyTheme(Brightness.light),
        home: MediaQuery(
          data: MediaQueryData(size: const Size(360, 800), disableAnimations: reduceMotion),
          child: Scaffold(
            appBar: PaperlyTopBar(
              section: 'Home',
              cta: PaperlyUpgradeCta(label: 'UPGRADE', semanticLabel: 'Upgrade to Paperly Premium', onPressed: onUpgrade),
              onSearch: () {},
              onProfile: () {},
            ),
          ),
        ),
      );

  testWidgets('top bar shows the brand and UPGRADE, not the section name; CTA opens premium', (t) async {
    var taps = 0;
    await t.pumpWidget(app(reduceMotion: false, onUpgrade: () => taps++));
    expect(find.text('Paperly'), findsOneWidget);
    expect(find.text('Home'), findsNothing);
    expect(find.bySemanticsLabel('Paperly, Home'), findsOneWidget, reason: 'section stays the screen-reader heading');
    expect(t.getSize(find.byType(PaperlyUpgradeCta)).height, greaterThanOrEqualTo(48));
    await t.tap(find.text('UPGRADE'));
    expect(taps, 1);
    await t.pump(const Duration(seconds: 7)); // a sparkle burst runs without throwing
    await t.pump(const Duration(seconds: 2));
  });

  testWidgets('reduced motion: no sparkle timer, nothing left animating', (t) async {
    await t.pumpWidget(app(reduceMotion: true, onUpgrade: () {}));
    await t.pump(const Duration(seconds: 10));
    expect(t.binding.hasScheduledFrame, isFalse);
  });
}

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pdf_nova/core/design_system/design_system.dart';

void main() {
  Widget app({required bool reduceMotion, required VoidCallback onUpgrade}) => MaterialApp(
    theme: buildPdfNovaTheme(Brightness.light),
    home: MediaQuery(
      data: MediaQueryData(size: const Size(360, 800), disableAnimations: reduceMotion),
      child: Scaffold(
        appBar: PdfNovaTopBar(
          section: 'Home',
          cta: PdfNovaUpgradeCta(label: 'UPGRADE', semanticLabel: 'Upgrade to PDF NOVA Premium', onPressed: onUpgrade),
          onSearch: () {},
          onProfile: () {},
        ),
      ),
    ),
  );

  testWidgets('top bar shows the brand (no section subtitle: the bottom navigation names it) and UPGRADE; CTA opens premium', (t) async {
    var taps = 0;
    await t.pumpWidget(app(reduceMotion: false, onUpgrade: () => taps++));
    expect(find.byType(PdfNovaLogo), findsOneWidget, reason: 'the supplied wordmark, not a mark + text');
    expect(find.text('Home'), findsNothing, reason: 'no redundant section subtitle (owner, round 8 #13)');
    expect(find.bySemanticsLabel(RegExp('Home')), findsWidgets, reason: 'screen readers still hear the section');
    expect(find.bySemanticsLabel('PDF NOVA, Home'), findsOneWidget, reason: 'section stays the screen-reader heading');
    expect(t.getSize(find.byType(PdfNovaUpgradeCta)).height, greaterThanOrEqualTo(48));
    await t.tap(find.text('UPGRADE'));
    expect(taps, 1);
    await t.pump(const Duration(seconds: 1)); // the first burst + twinkle runs without throwing
    await t.pump(const Duration(seconds: 3));
    expect(t.binding.hasScheduledFrame, isFalse, reason: 'between bursts nothing animates (no endless 120 fps redraw, round 10)');
    await t.pump(const Duration(seconds: 9)); // the next burst comes back
    await t.pump(const Duration(seconds: 3));
  });

  testWidgets('reduced motion: no sparkle timer, nothing left animating', (t) async {
    await t.pumpWidget(app(reduceMotion: true, onUpgrade: () {}));
    await t.pump(const Duration(seconds: 10));
    expect(t.binding.hasScheduledFrame, isFalse);
  });
}

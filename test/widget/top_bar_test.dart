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
    // Restrained (round 11 P2): one soft sweep + a 1.5 % breath every 9–12 s, nothing else.
    double scale() => t.widget<Transform>(find.byKey(const ValueKey('upgrade-breath'))).transform.getMaxScaleOnAxis();
    expect(scale(), 1.0, reason: 'still until the first sweep');
    var peak = 1.0;
    await t.pump(const Duration(milliseconds: 2500)); // the first sweep starts
    for (var i = 0; i < 18; i++) {
      await t.pump(const Duration(milliseconds: 100));
      peak = peak > scale() ? peak : scale();
    }
    expect(peak, inInclusiveRange(1.005, PdfNovaUpgradeCta.maxScale + 1e-6), reason: 'a gentle breath, at most 1.015');
    expect(PdfNovaUpgradeCta.maxScale, lessThanOrEqualTo(1.015));
    expect(PdfNovaUpgradeCta.sweepAlpha, lessThanOrEqualTo(.25), reason: 'a faint highlight, no flash');
    await t.pump(const Duration(seconds: 1));
    expect(scale(), 1.0);
    expect(t.binding.hasScheduledFrame, isFalse, reason: 'between sweeps nothing animates (no endless redraw)');
    await t.pump(const Duration(seconds: 13)); // the next sweep comes back
    await t.pump(const Duration(seconds: 2));
  });

  testWidgets('reduced motion: no sweep timer, nothing left animating', (t) async {
    await t.pumpWidget(app(reduceMotion: true, onUpgrade: () {}));
    await t.pump(const Duration(seconds: 15));
    expect(t.widget<Transform>(find.byKey(const ValueKey('upgrade-breath'))).transform.getMaxScaleOnAxis(), 1.0);
    expect(t.binding.hasScheduledFrame, isFalse);
  });
}

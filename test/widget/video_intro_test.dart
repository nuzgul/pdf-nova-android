import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pdf_nova/core/design_system/design_system.dart';

Widget _app(Widget child, Brightness b) => MaterialApp(theme: buildPdfNovaTheme(b), home: child);

Color _bg(WidgetTester t) => t.widget<ColoredBox>(find.descendant(of: find.byType(PdfNovaVideoIntro), matching: find.byType(ColoredBox)).first).color;

void main() {
  for (final b in Brightness.values) {
    testWidgets('$b: intro sits on the matching background and never strands the user when the video fails', (t) async {
      var done = false;
      await t.pumpWidget(_app(PdfNovaVideoIntro(onDone: () => done = true), b));
      expect(_bg(t), b == Brightness.dark ? PdfNovaVideoIntro.darkBackground : PdfNovaVideoIntro.lightBackground);
      // No video plugin in widget tests: initialize() fails, the intro fades straight into the app.
      await t.pump(const Duration(milliseconds: 100));
      await t.pump(const Duration(milliseconds: 400));
      expect(done, isTrue);
    });
  }

  testWidgets('the wordmark follows the theme', (t) async {
    for (final b in Brightness.values) {
      await t.pumpWidget(_app(const PdfNovaLogo(), b));
      await t.pumpAndSettle(); // MaterialApp animates theme changes
      final img = t.widget<Image>(find.byType(Image)).image as ResizeImage;
      expect((img.imageProvider as AssetImage).assetName, 'assets/branding/logo_${b.name}.png');
    }
  });
}

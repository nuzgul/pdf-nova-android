// Settings order (owner, round 8 #20): Appearance first, then document & engine (viewer, scanner, OCR), cloud &
// storage & sync, processing / AI, security, account & plan, support.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pdf_nova/features/settings/settings_screen.dart';

import 'screen_harness.dart';

void main() {
  testWidgets('sections run Appearance → Document & Engine → Cloud → AI → Security → Support', (t) async {
    await pumpScreen(t, const SettingsScreen(), size: const Size(412, 9000));
    for (var i = 0; i < 10; i++) {
      await t.pump(const Duration(milliseconds: 100));
    }
    double y(String s) => t.getTopLeft(find.textContaining(s, findRichText: true).first).dy;
    final order = ['APP PREFERENCES', 'DOCUMENT & ENGINE', 'CLOUD STORAGE', 'AI FEATURES', 'DOCUMENT SECURITY', 'SUPPORT'];
    final ys = [for (final s in order) y(s)];
    for (var i = 1; i < ys.length; i++) {
      expect(ys[i], greaterThan(ys[i - 1]), reason: '${order[i]} comes after ${order[i - 1]}');
    }
    await closeScreen(t);
  });
}

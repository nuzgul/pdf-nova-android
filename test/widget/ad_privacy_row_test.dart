import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pdf_nova/features/settings/settings_screen.dart';

import 'screen_harness.dart';

/// UMP says a privacy options form is required (EEA / UK user).
class _Required extends FakeConsent {
  int shown = 0;
  @override
  Future<bool> privacyOptionsRequired() async => true;
  @override
  Future<void> showPrivacyOptions() async => shown++;
}

void main() {
  testWidgets('Settings → "Ad privacy choices": only when UMP requires it, never for Pro, opens the form', (t) async {
    final consent = _Required();
    await pumpScreen(t, const SettingsScreen(), size: const Size(412, 5000), consent: consent);
    expect(find.text('Ad privacy choices'), findsOneWidget);
    await t.tap(find.text('Ad privacy choices'));
    await t.pump();
    expect(consent.shown, 1);
    await closeScreen(t);

    await pumpScreen(t, const SettingsScreen(), size: const Size(412, 5000), consent: _Required(), premium: true);
    expect(find.text('Ad privacy choices'), findsNothing, reason: 'Pro: no ads, nothing to choose');
    await closeScreen(t);

    await pumpScreen(t, const SettingsScreen(), size: const Size(412, 5000)); // not required (outside EEA / UK)
    expect(find.text('Ad privacy choices'), findsNothing);
    await closeScreen(t);
  });
}

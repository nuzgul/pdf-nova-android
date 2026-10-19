// Round 19 phone test (Xiaomi, 3-button navigation, docs/round19/phone/5_privacy_button_under_navbar.png): bottom
// buttons were drawn under the navigation bar — tapping the Privacy page's "full policy" button hit Home, and the OCR
// sheet's "Recognize text" sat under it. Pumped with a 48 dp bottom inset, each button now ends above it.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pdf_nova/core/ocr/ocr_service.dart' show OcrLanguage;
import 'package:pdf_nova/features/pdf_editor/ocr_edit.dart';
import 'package:pdf_nova/features/settings/info_screens.dart';

import 'screen_harness.dart';

const _size = Size(393, 873), _nav = 48.0;

void main() {
  /// The device's navigation bar: on the root view (sheets) and on the pumped screen (the harness sets its own query).
  void navBar(WidgetTester t) {
    t.view.padding = FakeViewPadding(bottom: _nav * t.view.devicePixelRatio);
    t.view.viewPadding = FakeViewPadding(bottom: _nav * t.view.devicePixelRatio);
    addTearDown(t.view.resetPadding);
    addTearDown(t.view.resetViewPadding);
  }

  Widget withNavBar(Widget child) => Builder(
    builder: (ctx) => MediaQuery(
      data: MediaQuery.of(ctx).copyWith(padding: const EdgeInsets.only(bottom: _nav), viewPadding: const EdgeInsets.only(bottom: _nav)),
      child: child,
    ),
  );

  testWidgets('Privacy page: scrolled to the end, the full-policy button sits above the navigation bar', (t) async {
    navBar(t);
    await pumpScreen(t, withNavBar(const PrivacyScreen()), size: _size, textScale: 1.1, locale: const Locale('fr'));
    await t.drag(find.byType(ListView), const Offset(0, -3000));
    await t.pumpAndSettle();
    final button = find.byIcon(Icons.open_in_new_rounded);
    expect(t.getRect(button).bottom, lessThanOrEqualTo(_size.height - _nav));
    await closeScreen(t);
  });

  testWidgets('OCR sheet (every PDF NOVA sheet): Recognize text sits above the navigation bar', (t) async {
    navBar(t);
    await pumpScreen(
      t,
      Builder(
        builder: (ctx) => Scaffold(
          body: TextButton(onPressed: () => showOcrEditSheet(ctx, pageCount: 4, page: 0, language: OcrLanguage.fr), child: const Text('open')),
        ),
      ),
      size: _size,
      textScale: 1.1,
      locale: const Locale('fr'),
    );
    await t.tap(find.text('open'));
    await t.pumpAndSettle();
    await t.drag(find.byType(SingleChildScrollView).last, const Offset(0, -2000));
    await t.pumpAndSettle();
    expect(t.getRect(find.byKey(const Key('ocrEditRun'))).bottom, lessThanOrEqualTo(_size.height - _nav));
    Navigator.of(t.element(find.byKey(const Key('ocrEditRun')))).pop();
    await t.pumpAndSettle();
    await closeScreen(t);
  });
}

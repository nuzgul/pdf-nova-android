// Round 12 (owner): background and tint colours as ONE compact, horizontally scrolling row each, "Rose poudré" (blush)
// the default background, more presets, "More colours" opening a full picker, choices persisted; every accent keeps
// white text readable on its strong shade (WCAG AA 4.5:1) in both themes.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pdf_nova/core/database/database.dart';
import 'package:pdf_nova/core/design_system/design_system.dart';
import 'package:pdf_nova/core/settings/app_settings.dart';
import 'package:pdf_nova/features/settings/settings_screen.dart';

import 'screen_harness.dart';

Future<AppSettings> _saved(WidgetTester t, PdfNovaDatabase db) async {
  await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
  return (await t.runAsync(() => SettingsRepository(db).load()))!;
}

double _onWhite(Color c) => 1.05 / (c.computeLuminance() + .05);

void main() {
  test('blush ("Rose poudré") is the default; old profiles keep real choices', () {
    expect(const AppSettings().lightBackground, LightBackground.blush);
    expect(AppSettings.fromMap(const {}).lightBackground, LightBackground.blush, reason: 'nothing stored');
    expect(AppSettings.fromMap(const {'lightBackground': 'standard'}).lightBackground, LightBackground.blush, reason: 'the old always-written default');
    expect(AppSettings.fromMap(const {'lightBackground': 'mist'}).lightBackground, LightBackground.mist, reason: 'a real old choice');
    expect(AppSettings.fromMap(const {'lightBackground2': 'standard'}).lightBackground, LightBackground.standard, reason: 'a new explicit choice');
    final round = AppSettings.fromMap(const AppSettings(lightBackground: LightBackground.sage, accentCustom: 0xFF1A7F5A, lightBackgroundCustom: 0xFFF2EEF8).toMap());
    expect([round.lightBackground, round.accentCustom, round.lightBackgroundCustom], [LightBackground.sage, 0xFF1A7F5A, 0xFFF2EEF8]);
    expect(AppSettings.fromMap(round.copyWith(accentCustom: () => null).toMap()).accentCustom, isNull, reason: 'clearing a custom colour sticks');
  });

  test('every accent (presets and generated) keeps white text on brandStrong at AA in both themes', () {
    for (final a in PdfNovaAccent.values) {
      for (final set in [a.light, a.dark]) {
        expect(_onWhite(set.brandStrong), greaterThanOrEqualTo(4.5), reason: '${a.name} ${set.brandStrong}');
      }
    }
    for (final seed in const [Color(0xFFFFEB3B), Color(0xFF00E5FF), Color(0xFF111111), Color(0xFFFF00FF), Color(0xFF8BC34A)]) {
      for (final dark in [false, true]) {
        expect(_onWhite(accentSetFrom(seed, dark: dark).brandStrong), greaterThanOrEqualTo(4.5), reason: '$seed dark $dark');
      }
    }
    final custom = buildPdfNovaTheme(Brightness.light, customAccent: const Color(0xFF0D9488), customBackground: const Color(0xFFF0F4EE)).extension<PdfNovaColors>()!;
    expect(custom.canvas, const Color(0xFFF0F4EE));
    expect(custom.brand, isNot(PdfNovaColors.light.brand));
  });

  testWidgets('Settings: background and tint are one scrolling row each; blush selected by default; More colours saves a custom colour', (t) async {
    final db = await pumpScreen(
      t,
      const SettingsScreen(),
      size: const Size(360, 6000),
      settings: const AppSettings(onboardingDone: true, themeMode: ThemeMode.light),
    );
    expect(find.text('Background · Blush'), findsOneWidget, reason: 'the new default');
    final rows = find.byType(PdfNovaHScroll);
    for (final name in ['Blush', 'Ice blue', 'Warm ivory', 'Soft beige', 'Sage', 'Light gray', 'Twilight', 'Burgundy', 'Coral', 'Cyan', 'Teal', 'Amber', 'Graphite', 'PDF NOVA Red']) {
      final swatch = find.bySemanticsLabel(name);
      expect(swatch, findsOneWidget, reason: name);
      expect(
        find.ancestor(of: swatch, matching: rows),
        findsOneWidget,
        reason: '$name sits in a horizontal row',
      );
    }
    // One line each: every swatch of a row on the same baseline, 44 dp targets.
    final ice = t.getRect(find.bySemanticsLabel('Ice blue')), blush = t.getRect(find.bySemanticsLabel('Blush'));
    expect(ice.center.dy, blush.center.dy);
    expect(ice.height, 44);
    final teal = t.getRect(find.bySemanticsLabel('Teal')), red = t.getRect(find.bySemanticsLabel('PDF NOVA Red'));
    expect(teal.center.dy, red.center.dy);

    await t.ensureVisible(find.bySemanticsLabel('Sage'));
    await t.tap(find.bySemanticsLabel('Sage'));
    await t.pump();
    expect((await _saved(t, db)).lightBackground, LightBackground.sage);

    // More colours (the background row's +): the picker's Apply stores a custom light colour.
    final more = find.bySemanticsLabel('More colours');
    expect(more, findsNWidgets(2), reason: 'one at the end of each row');
    await t.ensureVisible(more.first);
    await t.tap(more.first);
    await t.pumpAndSettle();
    expect(find.byKey(const ValueKey('color-picker-preview')), findsOneWidget);
    await t.tap(find.text('Apply'));
    await t.pumpAndSettle();
    final s = await _saved(t, db);
    expect(s.lightBackgroundCustom, isNotNull);
    expect(HSLColor.fromColor(Color(s.lightBackgroundCustom!)).lightness, greaterThanOrEqualTo(.84), reason: 'a background stays a light tint');

    await t.ensureVisible(find.bySemanticsLabel('Teal'));
    await t.tap(find.bySemanticsLabel('Teal'));
    await t.pump();
    expect((await _saved(t, db)).accent, PdfNovaAccent.teal);
    await closeScreen(t);
  });
}

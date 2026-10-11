import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pdf_nova/core/database/database.dart';
import 'package:pdf_nova/core/design_system/design_system.dart';
import 'package:pdf_nova/core/settings/app_settings.dart';
import 'package:pdf_nova/features/files/files_screen.dart';
import 'package:pdf_nova/features/settings/settings_screen.dart';
import 'package:pdf_nova/features/templates/template_screens.dart';
import 'package:pdf_nova/features/tools/tool_registry.dart';
import 'package:pdf_nova/features/tools/tools_screen.dart';
import 'package:pdf_nova/l10n/generated/app_localizations.dart';

import 'screen_harness.dart';

AppLocalizations lookupEn() => lookupAppLocalizations(const Locale('en'));

Future<AppSettings> _saved(WidgetTester t, PdfNovaDatabase db) async {
  await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
  return (await t.runAsync(() => SettingsRepository(db).load()))!;
}

void main() {
  testWidgets('Tools: grid shows icon + name only (no search, no categories), PRO pills for free users, and is remembered', (t) async {
    final db = await pumpScreen(t, const ToolsScreen());
    expect(find.byType(TextField), findsOneWidget, reason: 'list view: Stitch search box');
    expect(find.text('Edit & Markup'), findsWidgets, reason: 'Edit & Markup leads the list');

    await t.tap(find.byTooltip('Grid view'));
    await t.pump(const Duration(milliseconds: 300));
    expect(find.byType(TextField), findsNothing);
    expect(find.byType(PdfNovaFilterChip), findsNothing);
    expect(find.byType(PdfNovaToolRow), findsNothing);
    expect((await _saved(t, db)).toolsGrid, isTrue);

    // Scroll to the AI tools: Ask PDF and AI Study (Pro only) carry the PRO pill for a free user.
    await t.scrollUntilVisible(find.text(toolTitle(lookupEn(), 'study')), 200, scrollable: find.byType(Scrollable).first);
    expect(find.widgetWithText(PdfNovaTierPill, 'PRO'), findsWidgets);
    await closeScreen(t);
  });

  testWidgets('Tools grid for a Pro user: no PRO pills', (t) async {
    await pumpScreen(t, const ToolsScreen(), premium: true, settings: const AppSettings(onboardingDone: true, toolsGrid: true));
    await t.scrollUntilVisible(find.text(toolTitle(lookupEn(), 'summarize')), 200, scrollable: find.byType(Scrollable).first);
    expect(find.byType(PdfNovaTierPill), findsNothing);
    await closeScreen(t);
  });

  testWidgets('Create PDF gallery: Free filter keeps only free templates; a Pro template asks to upgrade only on Use', (t) async {
    await pumpScreen(t, const CreatePdfScreen(), size: const Size(412, 900));
    expect(find.text('All templates'), findsOneWidget);
    await t.tap(find.text('Free').first);
    await t.pump();
    expect(find.widgetWithText(PdfNovaTierPill, 'PRO'), findsNothing);
    expect(find.widgetWithText(PdfNovaTierPill, 'FREE'), findsWidgets);
    await closeScreen(t);

    await pumpScreen(t, const TemplatePreviewScreen(id: 'invoice.modern'));
    expect(find.text('Upgrade to Pro'), findsNothing, reason: 'previewing is free');
    await t.tap(find.text('Use template'));
    await t.pump(const Duration(milliseconds: 400));
    expect(find.text('Pro template'), findsOneWidget);
    await closeScreen(t);
  });

  testWidgets('Template editor: Pro template locked for free users; free template fields are pre-filled', (t) async {
    await pumpScreen(t, const TemplateEditorScreen(id: 'invoice.modern'));
    expect(find.byType(TextField), findsNothing);
    expect(find.text('Upgrade to Pro'), findsOneWidget);
    await closeScreen(t);

    await pumpScreen(t, const TemplateEditorScreen(id: 'invoice.classic'), size: const Size(412, 2400));
    expect(find.text('Invoice number'), findsWidgets);
    expect(find.text('INV-2026-0042'), findsOneWidget);
    // Every template field has an input (line items add their own cells).
    expect(find.byType(TextField), findsAtLeastNWidgets(4));
    await closeScreen(t);
  });

  testWidgets('Round 8 templates: new Pro layout locked until the Pro entitlement, new free one open to everyone', (t) async {
    await pumpScreen(t, const TemplateEditorScreen(id: 'invoice.meridian'));
    expect(find.byType(TextField), findsNothing);
    expect(find.text('Upgrade to Pro'), findsOneWidget);
    await closeScreen(t);

    await pumpScreen(t, const TemplateEditorScreen(id: 'invoice.meridian'), premium: true, size: const Size(412, 2400));
    expect(find.text('Upgrade to Pro'), findsNothing);
    expect(find.text('INV-2026-0042'), findsOneWidget);
    await closeScreen(t);

    await pumpScreen(t, const TemplateEditorScreen(id: 'cv.slate'), size: const Size(412, 2400));
    expect(find.text('Upgrade to Pro'), findsNothing);
    expect(find.text('Alex Morgan'), findsOneWidget);
    await closeScreen(t);
  });

  testWidgets('Settings: background choices only for Light; the choice is saved', (t) async {
    var db = await pumpScreen(t, const SettingsScreen(), size: const Size(412, 6000));
    expect(find.text('Background'), findsNothing, reason: 'System theme: no background choices');
    await closeScreen(t);

    db = await pumpScreen(
      t,
      const SettingsScreen(),
      size: const Size(412, 6000),
      settings: const AppSettings(onboardingDone: true, themeMode: ThemeMode.light),
    );
    expect(find.text('Background · Blush'), findsOneWidget);
    for (final name in ['Default', 'Lavender', 'Mist blue', 'Pearl', 'Linen', 'Blush', 'Ice blue', 'Sage', 'Twilight']) {
      expect(find.bySemanticsLabel(name), findsOneWidget, reason: name);
    }
    await t.tap(find.bySemanticsLabel('Lavender'));
    await t.pump();
    expect((await _saved(t, db)).lightBackground, LightBackground.lavender);
    await closeScreen(t);
  });

  test('ProcessingMode: offline and cloud are one choice and survive a save/load round trip', () {
    for (final m in ProcessingMode.values) {
      final s = AppSettings.fromMap(const AppSettings().copyWith(processingMode: m).toMap());
      expect(s.processingMode, m);
      expect(s.offlineMode && s.cloudProcessing, isFalse, reason: 'never both ON');
      expect(s.offlineMode || s.cloudProcessing, isTrue);
    }
    expect(AppSettings.fromMap(const {'offlineMode': 'true'}).processingMode, ProcessingMode.offline, reason: 'legacy flag');
  });

  testWidgets('Settings: Offline and Cloud toggles are mutually exclusive and persisted', (t) async {
    final db = await pumpScreen(t, const SettingsScreen(), size: const Size(412, 6000));
    bool on(String k) => t.widget<StitchToggle>(find.byKey(Key(k))).value;
    expect(on('cloudToggle'), isTrue);
    expect(on('offlineToggle'), isFalse);

    await t.tap(find.byKey(const Key('offlineToggle')));
    await t.pump();
    expect(on('offlineToggle'), isTrue);
    expect(on('cloudToggle'), isFalse);
    expect((await _saved(t, db)).processingMode, ProcessingMode.offline);

    await t.tap(find.byKey(const Key('cloudToggle')));
    await t.pump();
    expect(on('cloudToggle'), isTrue);
    expect(on('offlineToggle'), isFalse);
    expect((await _saved(t, db)).processingMode, ProcessingMode.cloud);
    await closeScreen(t);
  });

  test('theme: light backgrounds colour app surfaces only; the gradient paints behind pages; dark ignores them', () {
    expect(buildPdfNovaTheme(Brightness.light, background: LightBackground.lavender).scaffoldBackgroundColor, const Color(0xFFE5DDF3));
    expect(buildPdfNovaTheme(Brightness.light, background: LightBackground.mist).extension<PdfNovaColors>()!.canvas, const Color(0xFFE3EAF4));
    expect(buildPdfNovaTheme(Brightness.light, background: LightBackground.twilight).scaffoldBackgroundColor, Colors.transparent);
    final light = buildPdfNovaTheme(Brightness.light, background: LightBackground.lavender).extension<PdfNovaColors>()!;
    expect(light.pageBackdrop, PdfNovaColors.light.pageBackdrop, reason: 'never behind document pages');
    expect(light.card, PdfNovaColors.light.card);
    expect(buildPdfNovaTheme(Brightness.dark, background: LightBackground.lavender).scaffoldBackgroundColor, PdfNovaColors.dark.canvas);
  });

  testWidgets('Files: cloud drives are free — no PRO pill or upgrade offer; no client id = a short Configuration required', (t) async {
    for (final premium in [false, true]) {
      await pumpScreen(t, const FilesScreen(), size: const Size(412, 1800), premium: premium);
      for (final d in ['Google Drive', 'Dropbox', 'OneDrive']) {
        expect(find.text(d), findsOneWidget);
      }
      expect(find.text('SharePoint'), findsNothing);
      expect(find.byType(PdfNovaTierPill), findsNothing);
      await t.tap(find.text('OneDrive'));
      await t.pump(const Duration(milliseconds: 400));
      expect(find.text('Cloud drives are Pro'), findsNothing);
      // No client ID in this build: a one-line status, never a fake account and never a dead-end dialog.
      expect(find.text('OneDrive · Configuration required'), findsOneWidget, reason: 'premium: $premium');
      expect(find.textContaining('has no OneDrive sign-in set up'), findsNothing);
      await closeScreen(t);
    }
  });
}

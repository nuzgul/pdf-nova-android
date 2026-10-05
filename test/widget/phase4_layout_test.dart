import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pdf_nova/core/settings/app_settings.dart';
import 'package:pdf_nova/features/files/cloud_storage_screen.dart';
import 'package:pdf_nova/features/files/files_screen.dart';
import 'package:pdf_nova/features/settings/settings_screen.dart';
import 'package:pdf_nova/features/templates/template_screens.dart';
import 'package:pdf_nova/features/tools/tools_screen.dart';

import 'screen_harness.dart';

/// The new screens on a small phone with large text and on a normal phone, in English, German (long words) and
/// Arabic (RTL): any overflow fails the test.
void main() {
  setUpAll(loadRealFonts);
  final screens = <String, (Widget, AppSettings, bool)>{
    'tools grid': (const ToolsScreen(), const AppSettings(onboardingDone: true, toolsGrid: true), false),
    'tools list': (const ToolsScreen(), const AppSettings(onboardingDone: true), false),
    'files + cloud': (const FilesScreen(), const AppSettings(onboardingDone: true), false),
    'cloud storage': (const CloudStorageScreen(), const AppSettings(onboardingDone: true), false),
    'create gallery': (const CreatePdfScreen(), const AppSettings(onboardingDone: true), false),
    'template preview': (const TemplatePreviewScreen(id: 'cv.executive'), const AppSettings(onboardingDone: true), false),
    'template editor': (const TemplateEditorScreen(id: 'invoice.modern'), const AppSettings(onboardingDone: true), true),
    'settings light': (const SettingsScreen(), const AppSettings(onboardingDone: true, themeMode: ThemeMode.light), false),
  };
  for (final MapEntry(key: name, value: (screen, settings, premium)) in screens.entries) {
    for (final lang in ['en', 'de', 'ar']) {
      for (final (size, scale) in [(const Size(320, 640), 1.6), (const Size(360, 780), 1.0)]) {
        testWidgets('$name · $lang · ${size.width.round()} dp × $scale', (t) async {
          await pumpScreen(t, screen, size: size, textScale: scale, locale: Locale(lang), settings: settings, premium: premium);
          expect(t.takeException(), isNull);
          await closeScreen(t);
        });
      }
    }
  }
}

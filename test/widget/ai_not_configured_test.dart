import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pdf_nova/core/design_system/design_system.dart';
import 'package:pdf_nova/features/ai/ai_assistant_screen.dart';
import 'package:pdf_nova/features/ai/translate_screen.dart';
import 'package:pdf_nova/l10n/generated/app_localizations.dart';

void main() {
  testWidgets('Translate without Cloud AI: on-device engine selected, the cloud cannot be chosen, nothing is sent', (t) async {
    await t.binding.setSurfaceSize(const Size(420, 3200)); // the whole screen is built: no scrolling needed
    addTearDown(() => t.binding.setSurfaceSize(null));
    await t.pumpWidget(
      ProviderScope(
        overrides: [cloudAiProvider.overrideWithValue(null)],
        child: MaterialApp(
          theme: buildPdfNovaTheme(Brightness.light),
          localizationsDelegates: const [AppLocalizations.delegate, GlobalMaterialLocalizations.delegate, GlobalWidgetsLocalizations.delegate, GlobalCupertinoLocalizations.delegate],
          supportedLocales: AppLocalizations.supportedLocales,
          home: const TranslateScreen(),
        ),
      ),
    );
    await t.pump();
    expect(t.widget<PdfNovaChoiceCard>(find.byKey(const Key('engineDevice'))).selected, isTrue, reason: 'translation stays on the phone');
    expect(t.widget<PdfNovaChoiceCard>(find.byKey(const Key('engineCloud'))).enabled, isFalse);
    expect(find.text('Cloud translation off'), findsOneWidget);
    // Round 20: "Preserve exact layout" needs a document (pasted text has no layout): off, and says why.
    expect(t.widget<PdfNovaSwitchRow>(find.byKey(const Key('translateKeepLayout'))).onChanged, isNull);
    expect(find.text('For a PDF translated on this phone: choose On-device and a page range or the whole document.'), findsOneWidget);
    // Engine cards: one sentence; the details behind (i), also on the disabled cloud card.
    expect(find.text('Private and offline: translated on this phone.'), findsOneWidget);
    await t.tap(find.descendant(of: find.byKey(const Key('engineCloud')), matching: find.byIcon(Icons.info_outline_rounded)));
    await t.pumpAndSettle();
    expect(find.textContaining('nothing is kept. Better for long, legal or technical texts'), findsOneWidget);
    await t.tap(find.text('Close'));
    await t.pumpAndSettle();
    // Target language: a menu with the six languages (Stitch language-direction card).
    await t.tap(find.byTooltip('Translate to'));
    await t.pumpAndSettle();
    for (final lang in ['English', 'French', 'Arabic', 'Spanish', 'German', 'Italian']) {
      expect(find.text(lang), findsWidgets);
    }
    await t.tap(find.text('French').last);
    await t.pumpAndSettle();
    await t.enterText(find.byType(TextField).first, 'Bonjour');
    await t.pump();
    // On-device: the French model is needed first (no ML Kit in host tests: the download fails, honestly).
    expect(find.byKey(const Key('modelStatus')), findsOneWidget);
    expect(find.text('French: model not downloaded (about 30 MB)'), findsOneWidget);
    await t.tap(find.byType(PdfNovaPrimaryButton));
    await t.pump();
    await t.pump(const Duration(milliseconds: 200));
    expect(find.text('Choose the source language: there is too little text to detect it.'), findsOneWidget, reason: 'one word: no guessing');
  });
}

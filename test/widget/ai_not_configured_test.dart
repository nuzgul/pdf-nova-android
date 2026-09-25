import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:paperly/core/design_system/design_system.dart';
import 'package:paperly/features/ai/ai_assistant_screen.dart';
import 'package:paperly/features/ai/translate_screen.dart';
import 'package:paperly/l10n/generated/app_localizations.dart';

void main() {
  testWidgets('Translate without Cloud AI: honest message, nothing can be sent', (t) async {
    await t.pumpWidget(
      ProviderScope(
        overrides: [cloudAiProvider.overrideWithValue(null)],
        child: MaterialApp(
          theme: buildPaperlyTheme(Brightness.light),
          localizationsDelegates: const [AppLocalizations.delegate, GlobalMaterialLocalizations.delegate, GlobalWidgetsLocalizations.delegate, GlobalCupertinoLocalizations.delegate],
          supportedLocales: AppLocalizations.supportedLocales,
          home: const TranslateScreen(),
        ),
      ),
    );
    await t.pump();
    expect(find.text("Cloud translation isn't configured yet."), findsOneWidget);
    for (final lang in ['English', 'French', 'Arabic', 'Spanish', 'German', 'Italian']) {
      expect(find.text(lang), findsOneWidget);
    }
    await t.enterText(find.byType(TextField), 'Bonjour');
    await t.pump();
    final button = t.widget<PaperlyPrimaryButton>(find.byType(PaperlyPrimaryButton));
    expect(button.onPressed, isNull, reason: 'no provider → the action is disabled, nothing is uploaded');
    expect(find.text('Configure'), findsOneWidget, reason: 'developer hint exists in debug builds only');
  });
}

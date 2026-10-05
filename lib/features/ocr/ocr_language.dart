import 'package:flutter/material.dart';

import '../../core/design_system/design_system.dart';
import '../../core/ocr/ocr_service.dart';
import '../../core/utilities/l10n_x.dart';
import '../../l10n/generated/app_localizations.dart';

String ocrLanguageLabel(AppLocalizations l, OcrLanguage lang) => switch (lang) {
  OcrLanguage.auto => l.ocrAuto,
  OcrLanguage.en => l.langEnglish,
  OcrLanguage.fr => l.langFrench,
  OcrLanguage.ar => l.langArabic,
  OcrLanguage.es => l.langSpanish,
  OcrLanguage.de => l.langGerman,
  OcrLanguage.it => l.langItalian,
};

/// Automatic and the six PDF NOVA languages, with a line saying which engine reads what.
class OcrLanguagePicker extends StatelessWidget {
  const OcrLanguagePicker({super.key, required this.value, required this.onChanged});
  final OcrLanguage value;
  final ValueChanged<OcrLanguage> onChanged;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final c = context.pc;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [for (final lg in OcrLanguage.values) PdfNovaFilterChip(label: ocrLanguageLabel(l, lg), selected: value == lg, onTap: () => onChanged(lg))],
        ),
        const SizedBox(height: 8),
        Text(value == OcrLanguage.auto ? l.ocrAutoNote : (value == OcrLanguage.ar ? l.ocrArabicNote : l.ocrLatinNote), style: PType.labelMd.copyWith(color: c.textTertiary)),
      ],
    );
  }
}

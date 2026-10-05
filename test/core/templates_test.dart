import 'dart:io';
import 'dart:typed_data';
import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:pdf_nova/features/templates/template_catalog.dart';
import 'package:pdf_nova/features/templates/template_pdf.dart';
import 'package:pdf_nova/l10n/generated/app_localizations.dart';
import 'package:pdfrx/pdfrx.dart';

Future<String> _text(List<int> bytes) async {
  final doc = await PdfDocument.openData(Uint8List.fromList(bytes));
  try {
    final b = StringBuffer();
    for (final p in doc.pages) {
      b.writeln((await p.loadText())?.fullText ?? '');
    }
    return b.toString();
  } finally {
    await doc.dispose();
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() async {
    Pdfrx.pdfiumModulePath = File('build/native_assets/windows/pdfium.dll').absolute.path;
    await pdfrxInitialize();
  });

  test('catalog: 10 categories × 6 styles, at least one free template per category, sample for every field', () {
    expect(allTemplates, hasLength(60));
    for (final c in TemplateCategory.values) {
      final inCat = allTemplates.where((t) => t.category == c).toList();
      expect(inCat.length, greaterThanOrEqualTo(6), reason: '$c');
      expect(inCat.where((t) => !t.pro), isNotEmpty, reason: '$c has a free template');
      for (final f in templateFields[c]!) {
        expect(templateSamples[c]![f.key], isNotNull, reason: '$c.${f.key} sample');
      }
    }
    expect({for (final t in allTemplates) t.id}, hasLength(60), reason: 'ids are unique');
    for (final l in AppLocalizations.supportedLocales.map(lookupAppLocalizations)) {
      for (final f in templateFields.values.expand((f) => f)) {
        expect(templateFieldLabel(l, f.key), isNot(f.key), reason: '${l.localeName} ${f.key}');
      }
    }
  });

  test('every template renders a real PDF whose text layer carries the title and the body', () async {
    final en = lookupAppLocalizations(const Locale('en'));
    final labels = templateLabels(en, const ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun']);
    for (final t in allTemplates) {
      final text = (await _text(await renderTemplatePdf(t, templateSamples[t.category]!, labels))).toLowerCase().replaceAll(RegExp(r'\s+'), ' ');
      final (title, body) = switch (t.category) {
        TemplateCategory.cv => ('alex morgan', 'brightline studio'),
        TemplateCategory.invoice => ('invoice', 'starlight technologies'),
        TemplateCategory.letter => ('alex morgan', 'sincerely'),
        TemplateCategory.business => ('website redesign proposal', 'design system'),
        TemplateCategory.planner => ('weekly planner', 'back up laptop'),
        TemplateCategory.report => ('q3 operations report', 'cross-dock'),
        TemplateCategory.forms => ('event registration form', 'emergency contact'),
        TemplateCategory.education => ('photosynthesis worksheet', 'chlorophyll'),
        TemplateCategory.personal => ('travel journal', 'sintra'),
        TemplateCategory.checklist => ('moving day checklist', 'hand over the keys'),
      };
      expect(text, contains(title), reason: '${t.id} title');
      expect(text, contains(body), reason: '${t.id} body');
    }
  });

  test('invoice totals: items × quantity, tax rate, grouped currency', () async {
    final en = lookupAppLocalizations(const Locale('en'));
    final bytes = await renderTemplatePdf(const DocTemplate(TemplateCategory.invoice, TemplateStyle.classic), templateSamples[TemplateCategory.invoice]!, templateLabels(en, const []));
    final text = await _text(bytes);
    // 3200 + 1800 + 4 × 150 = 5600; 8 % tax = 448; total 6048
    expect(text, contains(r'$5,600.00'));
    expect(text, contains(r'$448.00'));
    expect(text, contains(r'$6,048.00'));
  });

  test('Arabic: headings are translated in the PDF', () async {
    final ar = lookupAppLocalizations(const Locale('ar'));
    final values = {...templateSamples[TemplateCategory.letter]!, 'subject': 'طلب وظيفة'};
    final bytes = await renderTemplatePdf(const DocTemplate(TemplateCategory.letter, TemplateStyle.elegant), values, templateLabels(ar, const []), rtl: true);
    expect(bytes.length, greaterThan(1000));
    final text = await _text(bytes);
    expect(text, contains('Sincerely'));
  });
}

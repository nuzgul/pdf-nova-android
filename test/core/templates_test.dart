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

  test('catalog: 10 categories × 10 styles (3 free, 7 Pro); round 8 added 1 free + 3 Pro per category; sample for every field', () {
    expect(allTemplates, hasLength(100));
    for (final c in TemplateCategory.values) {
      final inCat = allTemplates.where((t) => t.category == c).toList();
      expect(inCat, hasLength(10), reason: '$c');
      expect(inCat.where((t) => !t.pro), hasLength(3), reason: '$c free');
      expect(inCat.where((t) => t.pro), hasLength(7), reason: '$c Pro');
      final added = inCat.where((t) => t.style.index >= TemplateStyle.slate.index).toList();
      expect(added.where((t) => !t.pro).map((t) => t.style), [TemplateStyle.slate], reason: '$c: one new free template');
      expect(added.where((t) => t.pro).map((t) => t.style), [TemplateStyle.atelier, TemplateStyle.meridian, TemplateStyle.folio], reason: '$c: three new Pro templates');
      for (final f in templateFields[c]!) {
        expect(templateSamples[c]![f.key], isNotNull, reason: '$c.${f.key} sample');
      }
    }
    expect({for (final t in allTemplates) t.id}, hasLength(100), reason: 'ids are unique');
    expect({for (final s in TemplateStyle.values) templateStyleName(s)}, hasLength(TemplateStyle.values.length), reason: 'style names are unique');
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

  test('premium layouts (Atelier, Meridian, Folio): page-numbered footer, header facts, invoice total up front, proposal sign-off', () async {
    final en = lookupAppLocalizations(const Locale('en'));
    final labels = templateLabels(en, const ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun']);
    Future<String> text(TemplateCategory c, TemplateStyle s) async => (await _text(await renderTemplatePdf(DocTemplate(c, s), templateSamples[c]!, labels))).replaceAll(RegExp(r'\s+'), ' ');
    for (final s in TemplateStyle.values) {
      final premium = const {TemplateStyle.atelier, TemplateStyle.meridian, TemplateStyle.folio}.contains(s);
      final invoice = await text(TemplateCategory.invoice, s);
      expect(invoice.contains('1 / 1'), premium, reason: '$s footer page number');
      if (!premium) continue;
      // The facts are labelled, and the grand total also sits with them: printed twice.
      expect(invoice, contains('INVOICE NUMBER INV-2026-0042'), reason: '$s');
      expect(r'$6,048.00'.allMatches(invoice), hasLength(2), reason: '$s total in the header facts and the total panel');
      final proposal = await text(TemplateCategory.business, s);
      expect(proposal, contains('Signature / Date'), reason: '$s acceptance block');
      expect(proposal, contains('PREPARED FOR'), reason: '$s');
      final letter = await text(TemplateCategory.letter, s);
      expect('October 24, 2026'.allMatches(letter), hasLength(1), reason: '$s letter date printed once');
    }
  });

  test('every template holds long content (page breaks inside sections and columns, premium footer counts pages); new ones render in Arabic', () async {
    final en = lookupAppLocalizations(const Locale('en'));
    final ar = lookupAppLocalizations(const Locale('ar'));
    const added = {TemplateStyle.slate, TemplateStyle.atelier, TemplateStyle.meridian, TemplateStyle.folio};
    for (final c in TemplateCategory.values) {
      // Every multi-line field repeated 10 times (30 line items, 20 jobs, 70 checklist rows…).
      final long = {
        for (final e in templateSamples[c]!.entries) e.key: e.value.contains('\n') ? List.filled(10, e.value).join(e.value.contains('|') ? '\n' : '\n\n') : e.value,
      };
      for (final s in TemplateStyle.values) {
        final doc = await PdfDocument.openData(await renderTemplatePdf(DocTemplate(c, s), long, templateLabels(en, const [])));
        final pages = doc.pages.length;
        final last = (await doc.pages.last.loadText())?.fullText ?? '';
        await doc.dispose();
        expect(pages, greaterThan(1), reason: '$c.$s');
        if (!added.contains(s)) continue;
        if (s != TemplateStyle.slate) expect(last, contains('$pages / $pages'), reason: '$c.$s footer');
        final rtl = await renderTemplatePdf(DocTemplate(c, s), templateSamples[c]!, templateLabels(ar, const []), rtl: true);
        expect(await _text(rtl), matches(RegExp('[؀-ۿﭐ-﷿ﹰ-﻿]')), reason: '$c.$s Arabic headings');
      }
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

  test('a block of text taller than a page flows on to the next pages (report body, letter body, CV entry)', () async {
    // Audit 2026-11-21: one text block taller than a page could not be split: release builds added empty pages until
    // memory ran out (the live preview re-rendered while typing), debug builds and the letter threw.
    final en = lookupAppLocalizations(const Locale('en'));
    final longLines = List.filled(140, 'A fairly long line of text written into the template body').join('\n');
    for (final (c, values) in [
      (TemplateCategory.report, {'body': 'Findings\n$longLines'}),
      (TemplateCategory.letter, {'body': 'word ' * 9000}),
      (TemplateCategory.cv, {'experience': 'Engineer at Nimbus\n$longLines'}),
    ]) {
      for (final s in [TemplateStyle.minimal, TemplateStyle.atelier]) {
        final doc = await PdfDocument.openData(await renderTemplatePdf(DocTemplate(c, s), {...templateSamples[c]!, ...values}, templateLabels(en, const [])));
        final pages = doc.pages.length;
        final last = (await doc.pages.last.loadText())?.fullText ?? '';
        await doc.dispose();
        expect(pages, inInclusiveRange(2, 30), reason: '$c.$s: $pages pages');
        expect(last.trim(), isNotEmpty, reason: '$c.$s: no empty pages at the end');
      }
    }
  });

  test('amounts typed with a decimal comma mean the same in the editor and in the PDF', () async {
    // Audit 2026-11-21: the PDF dropped commas ("19,99" → 1999, tax "8,5" → 85 %) while the editor's totals were right.
    expect(parseAmount('19,99'), 19.99);
    expect(parseAmount('8,5'), 8.5);
    expect(parseAmount('1.234,50'), 1234.5);
    expect(parseAmount('1 234,50 €'), 1234.5);
    expect(parseAmount('1,234.50'), 1234.5);
    expect(parseAmount(r'$1,234'), 1234);
    expect(parseAmount('1,234,567'), 1234567);
    expect(parseAmount('19.99'), 19.99);
    expect(parseAmount('0.125'), .125);
    expect(parseAmount('-12,5'), -12.5);
    expect(parseAmount('4'), 4);
    expect(parseAmount(''), isNull);
    expect(parseAmount('n/a'), isNull);
    final en = lookupAppLocalizations(const Locale('en'));
    final values = {...templateSamples[TemplateCategory.invoice]!, 'items': 'Consulting | 2 | 19,99', 'taxRate': '8,5'};
    final text = await _text(await renderTemplatePdf(const DocTemplate(TemplateCategory.invoice, TemplateStyle.classic), values, templateLabels(en, const [])));
    expect(text, contains(r'$39.98'), reason: '2 × 19.99');
    expect(text, contains(r'$3.40'), reason: '8.5 % tax');
    expect(text, contains(r'$43.38'));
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

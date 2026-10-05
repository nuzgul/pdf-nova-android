import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pdf_nova/core/design_system/design_system.dart';
import 'package:pdf_nova/features/tools/tool_info_sheet.dart';
import 'package:pdf_nova/features/tools/tool_registry.dart';
import 'package:pdf_nova/features/tools/tool_search.dart';
import 'package:pdf_nova/l10n/generated/app_localizations.dart';

Widget _app(Widget home) => ProviderScope(
  child: MaterialApp(
    theme: buildPdfNovaTheme(Brightness.light),
    localizationsDelegates: const [AppLocalizations.delegate, GlobalMaterialLocalizations.delegate, GlobalWidgetsLocalizations.delegate, GlobalCupertinoLocalizations.delegate],
    supportedLocales: AppLocalizations.supportedLocales,
    home: home,
  ),
);

void main() {
  test('every tool explains itself in every language', () {
    for (final locale in AppLocalizations.supportedLocales) {
      final l = lookupAppLocalizations(locale);
      for (final t in allTools) {
        expect(toolTitle(l, t.id), isNot(t.id), reason: '${locale.languageCode} ${t.id} title');
        expect(toolSubtitle(l, t.id), isNotEmpty, reason: '${locale.languageCode} ${t.id} subtitle');
        expect(l.toolAbout(t.id), isNotEmpty, reason: '${locale.languageCode} ${t.id} description');
        expect(l.toolUseCase(t.id), isNotEmpty, reason: '${locale.languageCode} ${t.id} typical use');
      }
    }
  });

  test('Popular Tools: Edit PDF, Scan to PDF, Find & Replace, Office to PDF first, all working', () {
    expect(popularToolIds.take(4), ['edit_text', 'scan', 'find_replace', 'office_to_pdf']);
    expect(popularToolIds, isNot(contains('compress')), reason: 'Compress and Split live in Tools only');
    expect(popularToolIds, isNot(contains('split')));
    expect(allTools.map((t) => t.id), containsAll(['compress', 'split', 'image_to_pdf', 'extract_pages']));
    final en = lookupAppLocalizations(const Locale('en'));
    expect([for (final id in popularToolIds.take(4)) toolTitle(en, id)], ['Edit PDF', 'Scan to PDF', 'Find & replace', 'Office to PDF']);
    for (final id in popularToolIds) {
      expect(availabilityOf(toolById(id)), ToolAvailability.ready, reason: id);
    }
  });

  test('new wording is searchable', () {
    final en = lookupAppLocalizations(const Locale('en'));
    List<String> ids(String q) => [for (final t in searchTools(en, q)) t.id];
    expect(ids('hyperlink').first, 'add_links');
    expect(ids('logo'), contains('header_footer'));
    expect(ids('flashcard').first, 'study');
    expect(ids('change words'), contains('find_replace'));
    expect(ids('edit pdf').first, 'edit_text');
  });

  testWidgets('tool row: tap opens the tool, the info button and long-press explain it', (t) async {
    final semantics = t.ensureSemantics();
    var opened = 0, info = 0;
    await t.pumpWidget(
      _app(
        Scaffold(
          body: PdfNovaToolRow(
            icon: Icons.view_day_outlined,
            color: Colors.indigo,
            title: 'Header & Footer',
            subtitle: 'Add text, logos, dates and page numbers to page headers or footers',
            infoTooltip: 'About Header & Footer',
            onTap: () => opened++,
            onInfo: () => info++,
          ),
        ),
      ),
    );
    await t.tap(find.text('Header & Footer'));
    expect((opened, info), (1, 0));
    await t.tap(find.byTooltip('About Header & Footer'));
    expect((opened, info), (1, 1));
    await t.longPress(find.text('Header & Footer'));
    expect((opened, info), (1, 2));
    final description = t.widget<Text>(find.textContaining('Add text, logos'));
    expect(description.maxLines, 2);
    expect(t.getSize(find.byTooltip('About Header & Footer')).width, greaterThanOrEqualTo(48));
    expect(find.bySemanticsLabel('About Header & Footer'), findsOneWidget);
    semantics.dispose();
  });

  testWidgets('info sheet: icon, name, full description, typical use, Open tool', (t) async {
    await t.pumpWidget(
      _app(
        Consumer(
          builder: (context, ref, _) => Scaffold(
            body: Center(
              child: TextButton(onPressed: () => showToolInfo(context, ref, toolById('letterhead')), child: const Text('info')),
            ),
          ),
        ),
      ),
    );
    await t.tap(find.text('info'));
    await t.pumpAndSettle();
    expect(find.text('Letterhead / Background'), findsOneWidget);
    expect(find.textContaining('behind every page'), findsOneWidget);
    expect(find.text('Typical use'), findsOneWidget);
    expect(find.text('Put a plain letter on company letterhead.'), findsOneWidget);
    expect(find.text('Open tool'), findsOneWidget);
    expect(find.byIcon(Icons.branding_watermark_outlined), findsOneWidget);
  });
}

import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:pdf_nova/core/search/search_text.dart';
import 'package:pdf_nova/features/tools/tool_registry.dart';
import 'package:pdf_nova/features/tools/tool_search.dart';
import 'package:pdf_nova/l10n/generated/app_localizations.dart';

void main() {
  final en = lookupAppLocalizations(const Locale('en'));
  final fr = lookupAppLocalizations(const Locale('fr'));
  List<String> ids(AppLocalizations l, String q) => [for (final t in searchTools(l, q)) t.id];

  test('folding is case, accent and Arabic-diacritic insensitive', () {
    expect(foldText('Résumé ÉTÉ Straße'), 'resume ete strasse');
    expect(foldText('إِعادة'), foldText('اعاده'));
    expect(matchesAll(queryTokens('RESUME 2024'), ['Résumé_2024.pdf']), isTrue);
    expect(matchesAll(queryTokens('resume 2023'), ['Résumé_2024.pdf']), isFalse, reason: 'every word must match');
  });

  test('keywords map everyday words to tools', () {
    expect(ids(en, 'merge').first, 'merge');
    expect(ids(en, 'combine').first, 'merge');
    expect(ids(en, 'shrink').first, 'compress');
    expect(ids(en, 'scan').first, 'scan');
    expect(ids(en, 'ocr').first, 'ocr');
    expect(ids(en, 'sign').first, 'sign');
    expect(ids(en, 'SIGNATURE'), contains('sign'));
    expect(ids(en, 'fusionner'), contains('merge'), reason: 'cross-language keywords');
    expect(ids(en, 'دمج'), contains('merge'));
    expect(ids(fr, 'resume'), contains('summarize'), reason: 'accent-free query finds "Résumé"');
  });

  test('no dead tools: every registered tool opens a real screen and has a title and keywords', () {
    for (final t in allTools) {
      expect(availabilityOf(t), ToolAvailability.ready, reason: '${t.id} would render as a disabled tile');
      expect(toolTitle(en, t.id), isNot(t.id), reason: '${t.id} has no localized title');
      expect(toolKeywords[t.id], isNotNull, reason: '${t.id} has no search keywords');
    }
  });

  test('title matches rank before keyword/subtitle matches', () {
    final r = ids(en, 'pdf to');
    expect(r.take(3), everyElement(startsWith('pdf_to')));
    expect(ids(en, 'zzzz'), isEmpty);
    expect(searchTools(en, '  ').length, allTools.length);
  });
}

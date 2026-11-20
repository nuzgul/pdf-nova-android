// Wall-clock budgets: tagged `perf`, run alone by tool/release_gate.sh (a stopwatch inside the parallel suite is noise).
@Tags(['perf'])
library;

import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:pdf_nova/core/ai/doc_index.dart';
import 'package:pdf_nova/core/ai/document_analyzer.dart';
import 'package:pdf_nova/core/ai/task_extractor.dart';
import 'package:pdf_nova/features/tools/tool_search.dart';
import 'package:pdf_nova/l10n/generated/app_localizations.dart';
import 'package:flutter/widgets.dart' show Locale;

/// Regression budgets for the heavy pure-Dart paths on a 200-page document. Host (JIT) numbers; devices run AOT.
/// Budgets are ~5× the measured time so CI noise doesn't flake, but an accidental O(n²) fails loudly.
void main() {
  final rnd = math.Random(1);
  const words = ['contract', 'payment', 'invoice', 'shall', 'deliver', 'report', 'within', 'days', 'client', 'provider', 'total', 'amount', 'the', 'of', 'and', 'notice', 'term', 'agreement'];
  String sentence() => '${[for (var i = 0; i < 14; i++) words[rnd.nextInt(words.length)]].join(' ')}.';
  final pages = [
    for (var p = 0; p < 200; p++)
      ['Section ${p + 1}', for (var s = 0; s < 14; s++) sentence(), 'The Provider shall deliver the report within 30 days.', 'Total due 1,${p.toString().padLeft(3, '0')}.00 EUR'].join('\n'),
  ];

  int ms(void Function() f) {
    final sw = Stopwatch()..start();
    f();
    return sw.elapsedMilliseconds;
  }

  test('200-page corpus: index, summary, tasks, search stay fast', () {
    late AiCorpus corpus;
    final tIndex = ms(() => corpus = AiCorpus(['big.pdf'], [pages]));
    final tSummary = ms(() => DocumentAnalyzer(corpus).summarize());
    final tTasks = ms(() => extractTasks(corpus));
    final tSearch = ms(() {
      for (var i = 0; i < 50; i++) {
        corpus.index.search('payment within days notice');
      }
    });
    // ignore: avoid_print
    print('perf: index ${tIndex}ms · summary ${tSummary}ms · tasks ${tTasks}ms · 50 searches ${tSearch}ms (${corpus.passages.length} passages)');
    expect(tIndex, lessThan(3000));
    expect(tSummary, lessThan(4000));
    expect(tTasks, lessThan(3000));
    expect(tSearch, lessThan(2000));
  });

  test('tool search per keystroke is instant', () {
    final l = lookupAppLocalizations(const Locale('en'));
    searchTools(l, 'warm');
    final t = ms(() {
      for (final q in ['m', 'me', 'mer', 'merg', 'merge', 'sh', 'shr', 'shrink', 'ocr', 'sign']) {
        searchTools(l, q);
      }
    });
    // ignore: avoid_print
    print('perf: 10 tool searches ${t}ms');
    expect(t, lessThan(250));
  });
}

import 'package:flutter_test/flutter_test.dart';
import 'package:google_mlkit_translation/google_mlkit_translation.dart';
import 'package:pdf_nova/core/ai/offline_translation.dart';
import 'package:pdf_nova/core/search/search_history.dart';

void main() {
  test('search history: newest first, no duplicates (queries case-insensitive), at most 10, JSON round trip', () {
    var h = <RecentSearch>[];
    for (var i = 0; i < 12; i++) {
      h = addRecent(h, RecentSearch(RecentKind.query, 'q$i'));
    }
    expect(h.length, 10);
    expect(h.first.value, 'q11');
    h = addRecent(h, const RecentSearch(RecentKind.query, 'Q5'));
    expect(h.first.value, 'Q5');
    expect(h.where((e) => e.value.toLowerCase() == 'q5').length, 1);
    h = addRecent(h, const RecentSearch(RecentKind.document, 'doc-1', label: 'Contract.pdf'));
    final back = RecentSearch.fromJson(h.first.toJson())!;
    expect((back.kind, back.value, back.label), (RecentKind.document, 'doc-1', 'Contract.pdf'));
    expect(RecentSearch.fromJson({'k': 'nope', 'v': 'x'}), isNull);
    expect(addRecent(h, const RecentSearch(RecentKind.query, '  ')), same(h), reason: 'blank queries are not kept');
  });

  test('on-device translation input: split at paragraphs (layout kept), long paragraphs at sentence ends', () {
    const text = 'First paragraph.\n\nSecond one. It has two sentences.\n\n\nThird.';
    final parts = splitForTranslation(text);
    expect(parts.map((p) => p.$1 + p.$2).join(), text, reason: 'nothing lost, separators kept');
    expect(parts.length, 3);
    final long = List.generate(60, (i) => 'Sentence number $i is long enough to matter.').join(' ');
    final pieces = splitForTranslation(long, max: 500);
    expect(pieces.length, greaterThan(4));
    expect(pieces.every((p) => p.$1.length <= 500), isTrue);
    expect(pieces.map((p) => p.$1).join(), long);
    expect(OfflineTranslation.languages, ['en', 'fr', 'ar', 'es', 'de', 'it']);
    for (final c in OfflineTranslation.languages) {
      expect(OfflineTranslation.language(c).bcpCode, c);
    }
  });
}

import 'package:flutter_test/flutter_test.dart';
import 'package:pdf_nova/core/ai/doc_index.dart';

void main() {
  final pages = [
    'Termination. Either party may terminate this agreement with thirty days written notice. Notice must be sent by registered mail.',
    'Payment terms. The client pays each invoice within 45 days. Late payments accrue interest of 2% per month on the outstanding invoice amount.',
    'Confidentiality. Both parties keep confidential information secret for five years after termination of the agreement.',
  ];
  final index = DocIndex([for (final (i, t) in pages.indexed) ...DocIndex.chunk(0, i, t)]);

  test('tokenize drops stop words and single letters, keeps Arabic', () {
    expect(tokenize('What is the Late payment?'), ['late', 'payment']);
    expect(tokenize('ما هي شروط الدفع'), ['هي', 'شروط', 'الدفع']);
  });

  test('search ranks the right page first with its page number', () {
    final r = index.search('when are late payments charged interest?');
    expect(r.first.passage.page, 1);
    expect(index.search('confidential information').first.passage.page, 2);
    expect(index.search('unicorn spaceship'), isEmpty);
  });

  test('chunk respects size and sentence boundaries', () {
    final long = List.generate(30, (i) => 'Sentence number $i has several words in it.').join(' ');
    final chunks = DocIndex.chunk(0, 3, long, size: 200);
    expect(chunks.length, greaterThan(3));
    expect(chunks.every((c) => c.page == 3 && c.text.length <= 250 && c.text.endsWith('.')), isTrue);
  });

  test('key sentences are quoted verbatim, in order, with pages', () {
    final ks = index.keySentences(k: 3);
    expect(ks, isNotEmpty);
    for (final s in ks) {
      expect(pages[s.passage.page], contains(s.sentence));
    }
    final order = ks.map((s) => s.passage.page).toList();
    expect(order, [...order]..sort());
  });
}

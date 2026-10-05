import 'package:flutter_test/flutter_test.dart';
import 'package:pdf_nova/core/tts/sentences.dart';

void main() {
  String cut(String t, (int, int) r) => t.substring(r.$1, r.$2);

  test('splits on sentence punctuation and keeps offsets', () {
    const t = 'First one. Second one! Third?  Fourth without end';
    final s = splitSentences(t);
    expect(s.map((r) => cut(t, r)), ['First one.', 'Second one!', 'Third?', 'Fourth without end']);
  });

  test('Arabic question mark and paragraph breaks', () {
    const t = 'مرحبا بكم؟ هذا نص.\n\nNew paragraph';
    expect(splitSentences(t).map((r) => cut(t, r)), ['مرحبا بكم؟', 'هذا نص.', 'New paragraph']);
    expect(speechLanguageFor('مرحبا', 'en-US'), 'ar');
    expect(speechLanguageFor('Hello', 'fr-FR'), 'fr-FR');
  });

  test('long runs are cut at whitespace, never empty', () {
    final t = List.filled(100, 'word').join(' ');
    final s = splitSentences(t, maxLen: 50);
    expect(s.every((r) => r.$2 - r.$1 <= 50 && r.$2 > r.$1), isTrue);
    expect(s.map((r) => cut(t, r)).join(' '), t);
  });

  test('short heading lines and section numbers', () {
    const t = 'Service Agreement\nSection 14. Execution & Representation\n14.0 Each party represents that it has full power and\nauthority to act. Done.';
    expect(splitSentences(t).map((r) => cut(t, r)), [
      'Service Agreement',
      'Section 14. Execution & Representation',
      '14.0 Each party represents that it has full power and\nauthority to act.',
      'Done.',
    ]);
  });

  test('decimals and blank text', () {
    expect(splitSentences('Total 12.50 due now.').length, 1);
    expect(splitSentences('   \n  '), isEmpty);
  });
}

import 'package:flutter_test/flutter_test.dart';
import 'package:pdf_nova/core/pdf/text_diff.dart';

void main() {
  test('a removal next to an addition is one replacement; lone edits stay added / removed', () {
    final s = diffSegments(diffWords('net 60 days upon receipt', 'net 15 days upon receipt today'));
    expect(s.where((x) => x.kind == ChangeKind.replaced).single, (kind: ChangeKind.replaced, before: '60', after: '15'));
    expect(s.where((x) => x.kind == ChangeKind.added).single.after, 'today');
    expect(diffSegments(diffWords('a b c', 'a c')).where((x) => x.kind != ChangeKind.same).single.kind, ChangeKind.removed);
  });

  test('ignoring formatting hides reflow and typographic variants; strict mode reports them', () {
    const a = 'The settle-\nment is “final” – today';
    const b = 'The settlement is "final" - today';
    expect(changeCount(diffWords(normalizeForDiff(a, ignoreFormatting: true), normalizeForDiff(b, ignoreFormatting: true))), 0);
    expect(changeCount(diffWords(normalizeForDiff(a, ignoreFormatting: false), normalizeForDiff(b, ignoreFormatting: false))), greaterThan(0));
  });
}

import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:pdf_nova/core/pdf/table_extract.dart';
import 'package:pdf_nova/core/pdf/text_diff.dart';

void main() {
  group('diffWords', () {
    test('identical texts', () {
      expect(diffWords('a b c', 'a  b\nc'), [(op: DiffOp.same, text: 'a b c')]);
    });

    test('insert, delete, replace', () {
      final d = diffWords('the quick brown fox', 'the slow brown fox jumps');
      expect(d.where((p) => p.op == DiffOp.removed).map((p) => p.text), ['quick']);
      expect(d.where((p) => p.op == DiffOp.added).map((p) => p.text), ['slow', 'jumps']);
      expect(changeCount(d), 3);
      // Reconstruct both sides from the parts.
      String side(DiffOp skip) => d.where((p) => p.op != skip).map((p) => p.text).join(' ');
      expect(side(DiffOp.added), 'the quick brown fox');
      expect(side(DiffOp.removed), 'the slow brown fox jumps');
    });

    test('empty sides', () {
      expect(diffWords('', ''), isEmpty);
      expect(diffWords('', 'new text'), [(op: DiffOp.added, text: 'new text')]);
      expect(diffWords('old', ''), [(op: DiffOp.removed, text: 'old')]);
    });

    test('edit budget falls back to full replace', () {
      final a = List.generate(50, (i) => 'a$i').join(' '), b = List.generate(50, (i) => 'b$i').join(' ');
      expect(diffWords(a, b, maxEdits: 10).map((p) => p.op), [DiffOp.removed, DiffOp.added]);
    });
    test('big page with scattered edits stays exact (linear-ish memory)', () {
      final a = List.generate(60000, (i) => 'w$i');
      final b = [...a]..removeAt(100)..removeAt(40000);
      b.insert(20000, 'new');
      final d = diffWords(a.join(' '), b.join(' '));
      expect(changeCount(d), 3);
      String side(DiffOp skip) => d.where((p) => p.op != skip).map((p) => p.text).join(' ');
      expect(side(DiffOp.added), a.join(' '));
      expect(side(DiffOp.removed), b.join(' '));
    });

    test('pages are aligned before diffing: an inserted cover page is one added page, not every page changed', () async {
      // Audit 2026-11-21: page i was diffed with page i.
      const a = ['Introduction to the annual report of the company', 'Revenue grew by ten percent this year overall', 'Outlook for next year remains positive'];
      final b = ['Confidential draft cover page', ...a];
      final r = await diffAligned(a, b, ignoreFormatting: true);
      expect([for (final x in r) (x.a, x.b)], [(null, 0), (0, 1), (1, 2), (2, 3)]);
      expect(r.where((x) => changeCount(x.parts) > 0), hasLength(1), reason: 'only the cover page differs');
      // A removed page and an edited one: the edited page still pairs with its old version.
      final c = [a[0], 'Revenue grew by twelve percent this year overall', a[2]];
      expect(alignPages(a, [c[0], c[1]]), [(0, 0), (1, 1), (2, null)]);
      expect(alignPages(a, c), [(0, 0), (1, 1), (2, 2)]);
    });

    test('diffPages runs off-isolate and matches diffWords', () async {
      final r = await diffPages(['a b c', 'x'], ['a c'], ignoreFormatting: true);
      expect(r.length, 2);
      expect(r[0], diffWords('a b c', 'a c'));
      expect(r[1], [(op: DiffOp.removed, text: 'x')]);
    });
  });

  group('extractTables', () {
    PositionedWord w(String t, double x, double y) => (text: t, box: Rect.fromLTWH(x, y, t.length * 6.0, 10));

    test('finds a 3-column table and pads missing cells', () {
      final words = [
        w('Invoice', 40, 20), // heading line with one cell: not a table
        w('Item', 40, 60), w('Qty', 200, 60), w('Price', 300, 60),
        w('Paper', 40, 80), w('A4', 76, 80), w('2', 200, 80), w('9.90', 300, 80),
        w('Ink', 40, 100), w('12.00', 300, 100),
        w('Thanks', 40, 160),
      ];
      final t = extractTables(words);
      expect(t, hasLength(1));
      expect(t.single, [
        ['Item', 'Qty', 'Price'],
        ['Paper A4', '2', '9.90'],
        ['Ink', '', '12.00'],
      ]);
    });

    test('centred header over left-aligned data keeps its columns', () {
      final words = [w('Region', 60, 60), w('Q1', 232, 60), w('Q2', 332, 60), w('North', 40, 80), w('1200', 190, 80), w('1350', 290, 80), w('South', 40, 100), w('980', 190, 100), w('1010', 290, 100)];
      expect(extractTables(words).single, [
        ['Region', 'Q1', 'Q2'],
        ['North', '1200', '1350'],
        ['South', '980', '1010'],
      ]);
    });

    test('plain paragraphs yield no tables', () {
      final words = [w('Just', 40, 20), w('a', 70, 20), w('sentence', 80, 20), w('Another', 40, 40), w('line', 90, 40)];
      expect(extractTables(words), isEmpty);
    });

    test('wordsFromChars groups by whitespace', () {
      const text = 'ab c';
      final rects = [const Rect.fromLTWH(0, 0, 5, 10), const Rect.fromLTWH(5, 0, 5, 10), Rect.zero, const Rect.fromLTWH(20, 0, 5, 10)];
      final ws = wordsFromChars(text, rects);
      expect(ws.map((e) => e.text), ['ab', 'c']);
      expect(ws.first.box, const Rect.fromLTWH(0, 0, 10, 10));
    });
  });
}

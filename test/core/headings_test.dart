import 'package:flutter_test/flutter_test.dart';
import 'package:pdf_nova/core/pdf/pdf_tools.dart';

void main() {
  test('headings are the runs clearly larger than the body text (or numbered bold ones)', () {
    ({int page, String text, double size, bool bold, double top}) run(int page, String text, double size, {bool bold = false, double top = 0}) =>
        (page: page, text: text, size: size, bold: bold, top: top);
    final body = [for (var i = 0; i < 20; i++) run(i ~/ 10, 'Body paragraph number $i with plenty of ordinary words in it.', 11, top: 100.0 + i)];
    final h = headingsFromRuns([
      ...body,
      run(0, 'Annual Report', 24, top: 10),
      run(0, '1. Overview', 14, top: 40),
      run(1, '2.1 Risks', 11, bold: true, top: 20),
      run(1, 'not a heading', 11, bold: true, top: 30),
      run(1, '42', 30, top: 5), // no letters
    ]);
    expect([for (final e in h) (e.title, e.page, e.level)], [('Annual Report', 0, 0), ('1. Overview', 0, 1), ('2.1 Risks', 1, 1)]);
    expect(headingsFromRuns(const []), isEmpty);
  });

  test('a heading written word by word is one entry', () {
    final h = headingsFromRuns([
      for (final (i, w) in ['Quarterly', 'Financial', 'Report'].indexed) (page: 0, text: w, size: 22, bold: false, top: 40.0 + i * .2),
      for (var i = 0; i < 6; i++) (page: 0, text: 'Body text line number $i of the page.', size: 10, bold: false, top: 80.0 + i * 14),
    ]);
    expect(h.map((e) => e.title), ['Quarterly Financial Report']);
  });
}

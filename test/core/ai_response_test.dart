import 'package:flutter_test/flutter_test.dart';
import 'package:paperly/core/ai/ai_service.dart';
import 'package:paperly/core/ai/doc_index.dart';
import 'package:paperly/core/errors/paperly_failure.dart';

void main() {
  const sent = [
    Passage(doc: 0, page: 4, text: 'Late payments accrue interest of 2% per month.'),
    Passage(doc: 1, page: 0, text: 'Notice must be sent by registered mail.'),
  ];

  test('valid citations map back to the pages that were sent', () {
    final a = parseAiResponse('{"answer":"2% per month.","citations":[{"id":0,"quote":"interest of 2% per month"},{"id":1}]}', sent);
    expect(a.text, '2% per month.');
    expect(a.generated, isTrue);
    expect(a.citations.map((c) => (c.doc, c.page)), [(0, 4), (1, 0)]);
    expect(a.citations.first.quote, 'interest of 2% per month');
  });

  test('invented ids are dropped and invented quotes are removed', () {
    final a = parseAiResponse('{"answer":"x","citations":[{"id":7},{"id":0,"quote":"not in the text"},"junk"]}', sent);
    expect(a.citations, hasLength(1));
    expect(a.citations.single.page, 4);
    expect(a.citations.single.quote, isNull);
  });

  test('empty or malformed replies are failures, never shown as answers', () {
    for (final body in ['', '{}', '{"answer":"  "}', '[1,2]']) {
      expect(() => parseAiResponse(body, sent), throwsA(isA<PaperlyFailure>().having((f) => f.kind, 'kind', FailureKind.aiUnavailable)));
    }
  });
}

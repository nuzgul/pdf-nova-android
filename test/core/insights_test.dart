import 'package:flutter_test/flutter_test.dart';
import 'package:pdf_nova/core/ai/ai_models.dart';
import 'package:pdf_nova/core/ai/ai_prompts.dart';
import 'package:pdf_nova/core/ai/ai_service.dart';
import 'package:pdf_nova/core/ai/ai_transports.dart';
import 'package:pdf_nova/core/ai/doc_index.dart';
import 'package:pdf_nova/core/errors/pdf_nova_failure.dart';

AiCorpus contract(int pages) => AiCorpus(
  ['contract.pdf'],
  [
    [for (var i = 0; i < pages; i++) 'Article ${i + 1}. On ${i + 1} March 2026 Acme Ltd shall pay Jane Doe the fee described in clause ${i + 1}, subject to notice and termination terms.'],
  ],
);

void main() {
  test('each insight kind has a prompt and a schema, like every other task', () {
    expect(aiTaskPrompts['insights'], allOf(contains('people'), contains('timeline'), contains('terms')));
    expect(aiSchemas['insights'], isNotNull);
  });

  test('a short document: one request with the kind; types and pages parsed, invented chunks get no page', () async {
    final t = MockAiTransport(
      (task, p) => {
        'items': [
          {'title': 'Acme Ltd', 'detail': 'Pays the fee.', 'type': 'organization', 'chunk': 1},
          {'title': 'Jane Doe', 'detail': 'Receives the fee.', 'type': 'Person', 'chunk': 0},
          {'title': 'Ghost Inc', 'detail': 'Not in the text.', 'type': 'organization', 'chunk': 99},
        ],
      },
    );
    final items = await CloudAiProvider(t).extractInsights(contract(3), InsightKind.people, locale: 'en');
    expect(t.calls.single.$1, 'insights');
    expect(t.calls.single.$2, containsPair('kind', 'people'));
    expect([for (final i in items) (i.title, i.type, i.source?.page)], [('Acme Ltd', 'organization', 1), ('Jane Doe', 'person', 0), ('Ghost Inc', 'organization', null)]);
  });

  test('a long document: every part is read, then one merge with the real pages (timeline in order)', () async {
    final t = MockAiTransport(
      (task, p) => p['partials'] == true
          ? {
              'items': [
                for (final c in (p['chunks'] as List).reversed) {'title': 'Date ${(c as Map)['page']}', 'detail': c['text'], 'type': null, 'chunk': c['id']},
              ],
            }
          : {
              'items': [
                {'title': 'Part date', 'detail': 'Something happens', 'type': null, 'chunk': 0},
              ],
            },
    );
    final items = await CloudAiProvider(t, maxChars: 2000).extractInsights(contract(120), InsightKind.timeline, locale: 'en');
    final parts = t.calls.where((c) => c.$2['partials'] == null).toList();
    expect(parts, hasLength(CloudAiProvider.studyParts));
    expect(t.calls.last.$2['partials'], isTrue);
    final lastPages = (parts.last.$2['chunks'] as List).map((c) => (c as Map)['page'] as int);
    expect(lastPages.reduce((a, b) => a > b ? a : b), greaterThan(100), reason: 'the end of the document is covered');
    expect(items.every((i) => i.source != null), isTrue, reason: 'merged items keep the pages they came from');
  });

  test('a document without any: an empty list, not an error', () async {
    final t = MockAiTransport((task, p) => {'items': []});
    expect(await CloudAiProvider(t).extractInsights(contract(2), InsightKind.people, locale: 'en'), isEmpty);
    expect(await CloudAiProvider(t, maxChars: 2000).extractInsights(contract(120), InsightKind.timeline, locale: 'en'), isEmpty);
  });

  test('offline: insights need the cloud model and say so', () {
    expect(
      () => const LocalAnalysisProvider().extractInsights(contract(2), InsightKind.terms, locale: 'en'),
      throwsA(isA<PdfNovaFailure>().having((f) => f.kind, 'kind', FailureKind.cloudNotConfigured)),
    );
  });
}

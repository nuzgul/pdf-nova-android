import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:pdf_nova/core/ai/ai_models.dart';
import 'package:pdf_nova/core/ai/ai_service.dart';
import 'package:pdf_nova/core/ai/ai_transports.dart';
import 'package:pdf_nova/core/ai/doc_index.dart';
import 'package:pdf_nova/core/errors/pdf_nova_failure.dart';

void main() {
  final contract = AiCorpus(
    ['contract.pdf'],
    [
      [
        'SERVICE AGREEMENT between Nimbus Labs SARL and Acme Trading Ltd. The Provider shall deliver the monthly report.',
        'Either party may terminate with 60 days notice. This Agreement is governed by the laws of Tunisia.',
      ],
    ],
  );

  test('summary: one request for a short document; bad chunk ids dropped, never invented', () async {
    final t = MockAiTransport(
      (task, p) => {
        'documentType': 'contract',
        'overview': 'A service agreement between two companies.',
        'fields': [
          {'key': 'parties', 'value': 'Nimbus Labs SARL · Acme Trading Ltd', 'chunk': 0},
          {'key': 'governingLaw', 'value': 'Tunisia', 'chunk': 1},
          {'key': 'term', 'value': null, 'chunk': null},
          {'key': 'termination', 'value': '60 days notice', 'chunk': 99},
        ],
        'keyPoints': [
          {'text': 'Monthly report is due from the Provider.', 'chunk': 0},
        ],
      },
    );
    final s = await CloudAiProvider(t).summarize(contract, locale: 'en');
    expect(t.calls.single.$1, 'summarize');
    expect((t.calls.single.$2['chunks'] as List).map((c) => (c as Map)['page']), [1, 2], reason: '1-based pages sent');
    expect(s.type, DocType.contract);
    expect(s.generated, isTrue);
    final byKey = {for (final f in s.fields) f.key: f};
    expect(byKey[FieldKey.governingLaw]!.source!.page, 1);
    expect(byKey[FieldKey.term]!.value, isNull);
    expect(byKey[FieldKey.termination]!.source, isNull, reason: 'chunk 99 was never sent');
    expect(s.fields.map((f) => f.key), summaryFieldsFor[DocType.contract], reason: 'every field of the type is listed');
  });

  test('long documents: map per part, then reduce over the partial points with their real pages', () async {
    final pages = [for (var i = 0; i < 12; i++) 'Page ${i + 1} discusses topic number ${i + 1} in considerable detail for testing purposes.'];
    final corpus = AiCorpus(['long.pdf'], [pages]);
    final t = MockAiTransport((task, p) {
      final chunks = p['chunks'] as List;
      if (p['partials'] == null) {
        return {
          'documentType': 'report',
          'overview': 'part',
          'fields': [],
          'keyPoints': [
            for (final c in chunks) {'text': 'Point from page ${(c as Map)['page']}', 'chunk': c['id']},
          ],
        };
      }
      return {
        'documentType': 'report',
        'overview': 'Whole document.',
        'fields': [],
        'keyPoints': [
          {'text': 'Merged', 'chunk': chunks.length - 1},
        ],
      };
    });
    final s = await CloudAiProvider(t, maxChars: 250).summarize(corpus, locale: 'en');
    final maps = t.calls.where((c) => c.$2['partials'] == null).length;
    expect(maps, greaterThan(2));
    expect(t.calls.last.$2['partials'], isA<List>());
    expect(s.overview, 'Whole document.');
    expect(s.keyPoints.single.source!.page, 11, reason: 'the last partial point came from page 12');
  });

  test('a very long document: summary and tasks stay within the hourly request budget (sampled evenly)', () async {
    // 400 pages of ~100 characters at 100 characters per request: one request per page would be 400 (the backend
    // allows 30 an hour, so the summary could never finish).
    final pages = [for (var i = 0; i < 400; i++) 'Page ${i + 1} covers subject ${i + 1} with enough distinct words to matter for the summary of it.'];
    final corpus = AiCorpus(['book.pdf'], [pages]);
    final t = MockAiTransport(
      (task, p) => task == 'tasks'
          ? {'tasks': []}
          : {
              'documentType': 'report',
              'overview': 'x',
              'fields': [],
              'keyPoints': [
                {'text': 'Point', 'chunk': 0},
              ],
            },
    );
    final ai = CloudAiProvider(t, maxChars: 100);
    await ai.summarize(corpus, locale: 'en');
    expect(t.calls.length, lessThanOrEqualTo(CloudAiProvider.summaryParts + 4), reason: 'map parts + one merge');
    final sent = [
      for (final c in t.calls.where((c) => c.$2['partials'] == null))
        for (final ch in c.$2['chunks'] as List) (ch as Map)['page'] as int,
    ];
    expect(sent.first, lessThan(40), reason: 'the beginning is read');
    expect(sent.last, greaterThan(360), reason: 'and the end as much as the beginning');
    t.calls.clear();
    await ai.extractTasks(corpus, locale: 'en');
    expect(t.calls.length, lessThanOrEqualTo(CloudAiProvider.summaryParts + 3));
  });

  test('tasks: deduplicated across parts; source only when the chunk was sent', () async {
    final t = MockAiTransport(
      (task, p) => {
        'tasks': [
          {'task': 'Deliver the monthly report', 'responsible': 'Provider', 'deadline': null, 'amount': null, 'chunk': 0, 'quote': 'The Provider shall deliver the monthly report.'},
          {'task': 'deliver the monthly report', 'responsible': null, 'deadline': null, 'amount': null, 'chunk': 5, 'quote': null},
        ],
      },
    );
    final tasks = await CloudAiProvider(t).extractTasks(contract, locale: 'en');
    expect(tasks, hasLength(1));
    expect(tasks.single.source!.page, 0);
    expect(tasks.single.source!.quote, contains('monthly report'));
  });

  test('ask: citations validated against the passages actually sent', () async {
    final t = MockAiTransport(
      (task, p) => {
        'answer': '60 days notice.',
        'citations': [
          {'id': 0, 'quote': '60 days notice'},
          {'id': 42, 'quote': null},
        ],
      },
    );
    final a = await CloudAiProvider(t).askDocument(contract, 'What notice is needed to terminate?', locale: 'en');
    expect(a.text, '60 days notice.');
    expect(a.citations.single.page, 1);
  });

  test('ask across documents: every matching document contributes passages and is named', () async {
    final corpus = AiCorpus(
      ['a.pdf', 'b.pdf'],
      [
        [for (var i = 0; i < 6; i++) 'Invoice total amount page $i of document A.'],
        ['Invoice total amount in document B.'],
      ],
    );
    final t = MockAiTransport((task, p) => {'answer': 'x', 'citations': []});
    await CloudAiProvider(t).askAcrossDocuments(corpus, 'invoice total', locale: 'en');
    final sent = t.calls.single.$2;
    expect(t.calls.single.$1, 'ask_across');
    expect((sent['chunks'] as List).map((c) => (c as Map)['doc']).toSet(), {0, 1});
    expect(sent['documents'], [
      {'id': 0, 'name': 'a.pdf'},
      {'id': 1, 'name': 'b.pdf'},
    ]);
  });

  test('translation of long text is split and reassembled in order', () async {
    final t = MockAiTransport((task, p) => {'translation': (p['text'] as String).toUpperCase()});
    final out = await CloudAiProvider(t, maxChars: 30).translate('first paragraph here\n\nsecond paragraph here\n\nthird', targetLanguage: 'fr');
    expect(t.calls.length, greaterThan(1));
    expect(out, 'FIRST PARAGRAPH HERE\n\nSECOND PARAGRAPH HERE\n\nTHIRD');
  });

  test('study: quiz items without a valid answer key are dropped', () async {
    final t = MockAiTransport(
      (task, p) => {
        'items': [
          {
            'front': 'Notice period?',
            'back': null,
            'options': ['30 days', '60 days'],
            'answer': 1,
            'chunk': 1,
          },
          {
            'front': 'Broken',
            'back': null,
            'options': ['a', 'b'],
            'answer': 7,
            'chunk': 0,
          },
        ],
      },
    );
    final m = await CloudAiProvider(t).generateStudyMaterial(contract, StudyKind.quiz, locale: 'en');
    expect(m.items.single.front, 'Notice period?');
    expect(m.items.single.options[m.items.single.answer!], '60 days');
  });

  test('malformed model output is an error, not an answer', () async {
    final t = MockAiTransport((task, p) => {'unexpected': true});
    expect(() => CloudAiProvider(t).askDocument(contract, 'x?', locale: 'en'), throwsA(isA<PdfNovaFailure>()));
    expect(() => decodeModelJson('Sure! Here you go'), throwsA(isA<PdfNovaFailure>()));
    expect(decodeModelJson('```json\n{"a": 1}\n```'), {'a': 1});
  });

  test('on-device provider: facts + passages; generative tasks say cloud is needed', () async {
    const local = LocalAnalysisProvider();
    final invoice = AiCorpus(
      ['inv.pdf'],
      [
        ['INVOICE\nInvoice No: INV-7\nTotal due 1,785.00 EUR\nDue date: 03/10/2026'],
      ],
    );
    final a = await local.askDocument(invoice, 'What is the total?', locale: 'en');
    expect(a.generated, isFalse);
    expect(a.fact!.value, '1,785.00');
    expect(a.passages, isNotEmpty);
    expect(() => local.translate('hi', targetLanguage: 'fr'), throwsA(isA<PdfNovaFailure>().having((f) => f.kind, 'kind', FailureKind.cloudNotConfigured)));
    expect(() => local.generateStudyMaterial(invoice, StudyKind.flashcards, locale: 'en'), throwsA(isA<PdfNovaFailure>()));
  });

  test('whole-document questions (Key Risks, contradictions) see every page, not only the word matches', () async {
    final corpus = AiCorpus(
      ['contract.pdf'],
      [
        ['Parties and scope of the services.', 'Late payments bear interest at 1.5% per month.', 'Liability is limited to 12 months of fees.'],
      ],
    );
    final t = MockAiTransport((task, p) => {'answer': 'x', 'citations': []});
    await CloudAiProvider(t).askDocument(corpus, 'What are the key risks of late payments?', locale: 'en');
    await CloudAiProvider(t).askDocument(corpus, 'What are the key risks of late payments?', locale: 'en', wholeDocument: true);
    List<Object?> pages(int i) => [for (final c in t.calls[i].$2['chunks'] as List) (c as Map)['page']];
    expect(pages(1), [1, 2, 3], reason: 'every page goes to the model');
    expect(pages(0).length, lessThan(3), reason: 'a plain question gets the passages that match it');
  });

  test('backend: one retry when the model fails a request (502), then an honest error', () async {
    var hits = 0;
    final flaky = MockClient((r) async => ++hits == 1 ? http.Response('{"error":"upstream failure"}', 502) : http.Response('{"answer":"ok","citations":[]}', 200));
    expect(await BackendTransport('https://x', client: flaky, retryDelay: Duration.zero).send('ask', {}), {'answer': 'ok', 'citations': []});
    expect(hits, 2);
    hits = 0;
    final down = MockClient((r) async => (++hits, http.Response('{"error":"upstream failure"}', 502)).$2);
    await expectLater(BackendTransport('https://x', client: down, retryDelay: Duration.zero).send('ask', {}), throwsA(isA<PdfNovaFailure>().having((f) => f.kind, 'kind', FailureKind.aiUnavailable)));
    expect(hits, 2, reason: 'one retry only');
    hits = 0;
    final limited = MockClient((r) async => (++hits, http.Response('{"error":"rate limited"}', 429)).$2);
    await expectLater(BackendTransport('https://x', client: limited, retryDelay: Duration.zero).send('ask', {}), throwsA(isA<PdfNovaFailure>()));
    expect(hits, 1, reason: 'a quota answer is not retried');
  });

  test('backend: Pro proof headers go with the request; 402 (Pro not verified by Google Play) is its own error', () async {
    final seen = <Map<String, String>>[];
    final pro = MockClient((r) async {
      seen.add(r.headers);
      return http.Response('{"error":"pro required"}', 402);
    });
    final t = BackendTransport('https://x', client: pro, proHeaders: () async => {'x-pdfnova-pro-product': 'pdf_nova_pro_yearly', 'x-pdfnova-pro-token': 'tok'});
    await expectLater(t.send('study', {}), throwsA(isA<PdfNovaFailure>().having((f) => (f.kind, f.detail), 'kind', (FailureKind.billingUnavailable, 'pro not verified'))));
    expect(seen.single['x-pdfnova-pro-token'], 'tok');
  });

  test('no credentials in tests/release: no cloud provider is created', () {
    expect(DevAiConfig.enabled, isFalse);
    expect(createCloudProvider(), isNull);
  });
}

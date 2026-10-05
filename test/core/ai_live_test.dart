// AI tools on real PDFs (round 6, item 13). Two documents are written as real PDFs (pdf package), read back with
// PDFium (host pdfium.dll) into the AiCorpus the app builds, and run through every AI tool:
// - always: the on-device tools (Find dates, Find amounts, on-device Summarize / Tasks / Ask / Ask across) and the
//   honest failure states (no backend, unreachable backend, translation/study without the cloud);
// - with PDFNOVA_AI_LIVE=<base url> (the live Worker, e.g. https://pdf-nova-api.paperly-api-worker.workers.dev): the
//   cloud tools through the real BackendTransport, each answer checked for grounding (values found on the cited page)
//   and correct page references. Every request and reply is appended to $PDFNOVA_AI_LOG when set.
// Budget: ~20 requests per live run (free tier).
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:pdf/pdf.dart' show PdfPageFormat;
import 'package:pdf/widgets.dart' as pw;
import 'package:pdf_nova/core/ai/ai_models.dart';
import 'package:pdf_nova/core/ai/ai_service.dart';
import 'package:pdf_nova/core/ai/ai_transports.dart';
import 'package:pdf_nova/core/ai/doc_index.dart';
import 'package:pdf_nova/core/errors/pdf_nova_failure.dart';
import 'package:pdf_nova/core/pdf/pdf_ops.dart';
import 'package:pdfrx/pdfrx.dart';

const agreementPages = <List<String>>[
  [
    'MASTER SERVICES AGREEMENT',
    'This Master Services Agreement is made on 1 February 2027 (the Effective Date) between Northwind Logistics Ltd, '
        '14 Harbour Road, London, United Kingdom (the Client), represented by Martin Hale, Chief Operating Officer, and '
        'Bluefin Software SAS, 8 rue de la Charite, Lyon, France (the Provider), represented by Claire Dubois, Chief Executive Officer.',
    'The Provider will host, operate and support the FleetTrack route-planning platform for the Client and migrate the '
        "Client's existing dispatch data to it. The services are described in Schedule A.",
  ],
  [
    '2. FEES AND PAYMENT',
    'The Client shall pay a monthly service fee of EUR 4,850.00, invoiced on the first working day of each month and payable '
        'within 30 days of the invoice date.',
    'A one-time setup fee of EUR 12,000.00 is due by 15 March 2027.',
    'Late payments bear interest at 1.5% per month from the due date until payment in full. All amounts are exclusive of VAT.',
  ],
  [
    '3. OBLIGATIONS AND SERVICE LEVELS',
    'The Client must give the Provider access to its dispatch systems by 1 March 2027.',
    'The Provider must deliver the data migration plan by 30 April 2027 and complete the migration by 30 June 2027.',
    'The platform shall be available 99.5% of each calendar month. For each 0.5% of availability below that level, the '
        'Provider credits 5% of the monthly fee. The parties hold a service review meeting every quarter.',
  ],
  [
    '4. TERM, TERMINATION AND LIABILITY',
    'This Agreement runs for an initial term of 24 months from the Effective Date.',
    "Either party may terminate this Agreement for convenience with 90 days' written notice. Either party may terminate "
        'for material breach if the breach is not cured within 30 days of written notice.',
    "Each party's total liability under this Agreement is limited to the fees paid in the 12 months before the claim. "
        'Confidentiality obligations survive for 5 years after termination. This Agreement is governed by the laws of England and Wales.',
    'Signed: Martin Hale for Northwind Logistics Ltd; Claire Dubois for Bluefin Software SAS.',
  ],
];

const invoicePages = <List<String>>[
  [
    'INVOICE INV-2027-0042',
    'Seller: Bluefin Software SAS, 8 rue de la Charite, Lyon, France. Buyer: Northwind Logistics Ltd, London.',
    'Invoice date: 1 March 2027. Due date: 15 March 2027.',
    'One-time setup fee (Master Services Agreement): EUR 12,000.00. VAT 20%: EUR 2,400.00. Total due: EUR 14,400.00.',
    'Payment by bank transfer to IBAN FR76 3000 6000 0112 3456 7890 189.',
  ],
];

Future<Uint8List> pdfOf(List<List<String>> pages) async {
  final doc = pw.Document();
  for (final paras in pages) {
    doc.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(56),
        build: (_) => pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            for (final (i, t) in paras.indexed)
              pw.Padding(
                padding: const pw.EdgeInsets.only(bottom: 12),
                child: pw.Text(
                  t,
                  style: pw.TextStyle(font: i == 0 ? pw.Font.helveticaBold() : pw.Font.helvetica(), fontSize: i == 0 ? 16 : 11, lineSpacing: 2),
                ),
              ),
          ],
        ),
      ),
    );
  }
  return doc.save();
}

/// Page texts as the app reads them (PDFium text layer).
Future<List<String>> readPages(String path) async {
  final doc = await PdfDocument.openFile(path);
  try {
    return [for (final p in doc.pages) await pageText(p)];
  } finally {
    await doc.dispose();
  }
}

/// Counts and logs every request to the live backend.
class LoggingTransport implements AiTransport {
  LoggingTransport(this.inner, this.log);
  final AiTransport inner;
  final File? log;
  int calls = 0;
  final times = <String, List<int>>{};

  @override
  String get label => inner.label;

  @override
  Future<Object?> send(String task, Map<String, Object?> payload) async {
    calls++;
    if (calls > 30) throw StateError('live AI budget exceeded');
    final sw = Stopwatch()..start();
    Object? reply;
    try {
      reply = await inner.send(task, payload);
      return reply;
    } catch (e) {
      reply = 'ERROR $e';
      rethrow;
    } finally {
      (times[task] ??= []).add(sw.elapsedMilliseconds);
      log?.writeAsStringSync(
        '\n### $calls. $task (${sw.elapsedMilliseconds} ms)\nchunks: ${[for (final c in (payload['chunks'] as List?) ?? const []) '${(c as Map)['doc']}/p${c['page']}'].join(' ')}'
        '${payload['question'] == null ? '' : '\nquestion: ${payload['question']}'}\n```json\n${const JsonEncoder.withIndent(' ').convert(reply)}\n```\n',
        mode: FileMode.append,
      );
    }
  }
}

String _norm(String s) => s.toLowerCase().replaceAll(RegExp(r'[\s,.  ]'), '');

/// Digit groups of [value] (amounts, dates, percentages) all occur on [page]: the value was read there, not invented.
bool numbersOnPage(String value, String page) {
  final nums = RegExp(r'\d[\d,.]*\d|\d').allMatches(value).map((m) => _norm(m.group(0)!)).where((n) => n.length >= 2).toList();
  return nums.every(_norm(page).contains);
}

void main() {
  late AiCorpus agreement, both;
  late List<String> aPages, iPages;
  final live = Platform.environment['PDFNOVA_AI_LIVE'] ?? '';
  final logPath = Platform.environment['PDFNOVA_AI_LOG'];
  final log = logPath == null ? null : File(logPath);

  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    HttpOverrides.global = null; // the test binding answers every HTTP request with 400; these tests use the real network
    Pdfrx.pdfiumModulePath = File('build/native_assets/windows/pdfium.dll').absolute.path;
    await pdfrxInitialize();
    final tmp = Directory.systemTemp.createTempSync('ai_live');
    final a = File('${tmp.path}/Master Services Agreement.pdf')..writeAsBytesSync(await pdfOf(agreementPages));
    final i = File('${tmp.path}/Invoice INV-2027-0042.pdf')..writeAsBytesSync(await pdfOf(invoicePages));
    aPages = await readPages(a.path);
    iPages = await readPages(i.path);
    expect(aPages, hasLength(4));
    expect(aPages[1], contains('4,850.00'), reason: 'the agreement was read from the PDF');
    agreement = AiCorpus(['Master Services Agreement.pdf'], [aPages]);
    both = AiCorpus(['Master Services Agreement.pdf', 'Invoice INV-2027-0042.pdf'], [aPages, iPages]);
    tmp.deleteSync(recursive: true);
  });

  group('on-device (no network)', () {
    test('Find dates / Find amounts: every date and amount, on its page', () {
      final dates = findInCorpus(agreement, dateRe);
      String? pageOf(String d) => dates.where((m) => m.text == d).map((m) => '${m.page + 1}').firstOrNull;
      expect(pageOf('1 February 2027'), '1');
      expect(pageOf('15 March 2027'), '2');
      expect(pageOf('1 March 2027'), '3');
      expect(pageOf('30 April 2027'), '3');
      expect(pageOf('30 June 2027'), '3');
      final amounts = findInCorpus(both, amountRe);
      expect(amounts.map((m) => (m.doc, m.page, m.text)), containsAll([(0, 1, 'EUR 4,850.00'), (0, 1, 'EUR 12,000.00'), (1, 0, 'EUR 14,400.00'), (1, 0, 'EUR 2,400.00')]));
      expect(amounts.where((m) => m.text.contains('2027')), isEmpty, reason: 'a year is not an amount');
    });

    test('Summarize / Tasks / Ask / Ask across on the device: extraction with real pages, nothing generated', () async {
      const local = LocalAnalysisProvider();
      final s = await local.summarize(agreement, locale: 'en');
      expect(s.generated, isFalse);
      expect(s.type, DocType.contract);
      final tasks = await local.extractTasks(agreement, locale: 'en');
      final migration = tasks.firstWhere((t) => t.task.contains('migration plan'));
      expect(migration.source!.page, 2);
      final ask = await local.askDocument(agreement, 'How much notice is needed to terminate for convenience?', locale: 'en');
      expect(ask.generated, isFalse);
      expect(ask.passages.first.passage.page, 3, reason: 'the termination clause is on page 4');
      final across = await local.askAcrossDocuments(both, 'total due VAT setup fee', locale: 'en');
      expect(across.passages.map((p) => p.passage.doc).toSet(), {0, 1}, reason: 'both documents answer');
    });

    test('honest unavailable states: no backend → cloud tools refuse; unreachable backend → network error, no answer', () async {
      const local = LocalAnalysisProvider();
      await expectLater(() => local.translate('Hello', targetLanguage: 'fr'), throwsA(isA<PdfNovaFailure>().having((f) => f.kind, 'kind', FailureKind.cloudNotConfigured)));
      await expectLater(() => local.generateStudyMaterial(agreement, StudyKind.flashcards, locale: 'en'), throwsA(isA<PdfNovaFailure>().having((f) => f.kind, 'kind', FailureKind.cloudNotConfigured)));
      await expectLater(() => local.extractInsights(agreement, InsightKind.people, locale: 'en'), throwsA(isA<PdfNovaFailure>().having((f) => f.kind, 'kind', FailureKind.cloudNotConfigured)));
      final offline = CloudAiProvider(BackendTransport('http://127.0.0.1:9'));
      await expectLater(offline.askDocument(agreement, 'What is the monthly fee?', locale: 'en'), throwsA(isA<PdfNovaFailure>().having((f) => f.kind, 'kind', FailureKind.networkUnavailable)));
    });
  });

  group('live backend', skip: live.isEmpty ? 'set PDFNOVA_AI_LIVE=<backend base url>' : null, () {
    late LoggingTransport t;
    late CloudAiProvider ai;
    setUpAll(() {
      t = LoggingTransport(BackendTransport(live), log);
      ai = CloudAiProvider(t, maxChars: 9000); // as in the QA APK (PDFNOVA_AI_MAX_CHARS=9000)
      log?.writeAsStringSync('# Live AI run ${DateTime.now().toIso8601String()} against $live\n', mode: FileMode.append);
    });
    tearDownAll(() {
      final line = 'live AI: ${t.calls} requests; ms per task ${t.times}';
      // ignore: avoid_print
      print(line);
      log?.writeAsStringSync('\n$line\n', mode: FileMode.append);
    });

    void grounded(String what, String? value, SourceRef? src, List<List<String>> pages, {bool required = true}) {
      if (value == null || src == null) {
        if (required) fail('$what: no value or no source ($value, $src)');
        return;
      }
      expect(numbersOnPage(value, pages[src.doc][src.page]), isTrue, reason: '$what "$value" is on the cited page ${src.page + 1}');
    }

    test('Summarize: contract fields and key points, each value found on its cited page', () async {
      final s = await ai.summarize(agreement, locale: 'en');
      expect(s.generated, isTrue);
      expect(s.type, anyOf(DocType.contract, DocType.legal));
      expect(s.overview, isNotNull);
      final f = {for (final x in s.fields) x.key: x};
      expect(f[FieldKey.parties]?.value, allOf(contains('Northwind'), contains('Bluefin')));
      grounded('effective date', f[FieldKey.effectiveDate]?.value, f[FieldKey.effectiveDate]?.source, [aPages]);
      expect(f[FieldKey.effectiveDate]!.source!.page, 0);
      for (final k in s.keyPoints.where((k) => k.source != null)) {
        grounded('key point', k.text, k.source, [aPages], required: false);
      }
      expect(s.keyPoints.where((k) => k.source != null), isNotEmpty, reason: 'key points carry pages');
    }, timeout: const Timeout(Duration(minutes: 3)));

    test('Tasks & Deadlines: who, what, by when, on the right page', () async {
      final tasks = await ai.extractTasks(agreement, locale: 'en');
      final migration = tasks.firstWhere((x) => x.task.toLowerCase().contains('migration plan'), orElse: () => fail('no migration plan task in ${tasks.map((x) => x.task)}'));
      expect(migration.deadline, contains('30 April 2027'));
      expect(migration.source?.page, 2);
      final access = tasks.firstWhere((x) => x.task.toLowerCase().contains('access'), orElse: () => fail('no access task in ${tasks.map((x) => x.task)}'));
      expect(access.deadline, contains('1 March 2027'));
      expect(access.source?.page, 2);
      for (final x in tasks.where((x) => x.deadline != null && x.source != null)) {
        grounded('deadline of "${x.task}"', x.deadline, x.source, [aPages], required: false);
      }
    }, timeout: const Timeout(Duration(minutes: 3)));

    test('Ask PDF: answers from the document with the page; a question it does not answer is not invented', () async {
      final fee = await ai.askDocument(agreement, 'What is the monthly service fee and when is it payable?', locale: 'en');
      expect(_norm(fee.text), contains('4850'));
      expect(fee.citations.map((c) => c.page), contains(1), reason: 'fees are on page 2');
      final notice = await ai.askDocument(agreement, 'How much notice is needed to terminate for convenience?', locale: 'en');
      expect(notice.text, contains('90'));
      expect(notice.citations.map((c) => c.page), contains(3), reason: 'termination is on page 4');
      final outside = await ai.askDocument(agreement, 'What is the capital city of Australia?', locale: 'en');
      expect(outside.text.toLowerCase(), isNot(contains('canberra')), reason: 'world knowledge is not presented as the document: ${outside.text}');
    }, timeout: const Timeout(Duration(minutes: 4)));

    test('Key Risks: the risk clauses, cited on their pages', () async {
      // As the Key Risks button asks it: a whole-document question, every page in the context.
      final r = await ai.askDocument(agreement, 'What are the key risks, obligations and deadlines in this document?', locale: 'en', wholeDocument: true);
      final text = r.text.toLowerCase();
      final found = ['liabil', 'interest', 'credit', 'terminat', 'confidential', '30 april'].where(text.contains).toList();
      expect(found.length, greaterThanOrEqualTo(4), reason: 'risks named: $found\n${r.text}');
      expect(text, contains('interest'), reason: 'the late-payment interest on page 2 is a risk too:\n${r.text}');
      expect(r.citations, isNotEmpty);
      expect(r.citations.every((c) => c.page >= 0 && c.page < 4), isTrue);
    }, timeout: const Timeout(Duration(minutes: 3)));

    test('People & Organizations, Timeline, Key Terms', () async {
      final people = await ai.extractInsights(agreement, InsightKind.people, locale: 'en');
      final names = people.map((p) => p.title).join(' | ');
      for (final n in ['Martin Hale', 'Claire Dubois', 'Northwind', 'Bluefin']) {
        expect(names, contains(n));
      }
      for (final p in people.where((p) => p.source != null)) {
        final surname = p.title.split(' ').last;
        expect(aPages[p.source!.page], contains(surname), reason: '${p.title} is on page ${p.source!.page + 1}');
      }
      final timeline = await ai.extractInsights(agreement, InsightKind.timeline, locale: 'en');
      expect(timeline.map((x) => '${x.title} ${x.detail}').join(' | '), allOf(contains('30 April 2027'), contains('15 March 2027')));
      var ok = 0;
      for (final x in timeline.where((x) => x.source != null)) {
        if (numbersOnPage(x.title, aPages[x.source!.page])) ok++;
      }
      expect(ok, greaterThanOrEqualTo(timeline.where((x) => x.source != null).length * .8), reason: 'timeline dates are on their cited pages');
      final terms = await ai.extractInsights(agreement, InsightKind.terms, locale: 'en');
      expect(terms.length, greaterThanOrEqualTo(3));
      expect(terms.where((x) => x.source != null), isNotEmpty);
    }, timeout: const Timeout(Duration(minutes: 4)));

    test('AI Study: flashcards and a quiz from the document, then "Ask me" grading', () async {
      final cards = await ai.generateStudyMaterial(agreement, StudyKind.flashcards, count: 5, locale: 'en');
      expect(cards.items.length, greaterThanOrEqualTo(3));
      expect(cards.items.where((i) => i.source != null).length, greaterThanOrEqualTo(cards.items.length * .8), reason: 'cards carry their page');
      final quiz = await ai.generateStudyMaterial(agreement, StudyKind.quiz, count: 4, locale: 'en');
      expect(quiz.items, isNotEmpty);
      for (final q in quiz.items) {
        expect(q.options.length, greaterThanOrEqualTo(2));
        expect(q.answer, isNotNull);
      }
      final scope = agreement.passages.where((p) => p.page == 3).toList();
      final graded = await ai.assessAnswer(
        agreement,
        question: 'How much notice must a party give to terminate for convenience?',
        expected: "90 days' written notice",
        answer: 'Ninety days, in writing',
        scope: scope,
        locale: 'en',
      );
      expect(graded.verdict, anyOf('correct', 'partly'));
      expect(graded.score, greaterThanOrEqualTo(60));
    }, timeout: const Timeout(Duration(minutes: 4)));

    test('Translate: page 2 into French and Arabic, numbers kept', () async {
      final fr = await ai.translate(aPages[1], targetLanguage: 'fr-FR');
      expect(fr.toLowerCase(), anyOf(contains('frais'), contains('paiement'), contains('mensuel')));
      expect(_norm(fr), allOf(contains('4850'), contains('12000')));
      final ar = await ai.translate(aPages[1], targetLanguage: 'ar');
      expect(RegExp('[؀-ۿ]').allMatches(ar).length, greaterThan(40), reason: 'Arabic script: $ar');
      expect(RegExp(r'4[,.\s]?850|٤[٬,.]?٨٥٠').hasMatch(ar), isTrue, reason: 'the fee survives translation: $ar');
    }, timeout: const Timeout(Duration(minutes: 3)));

    test('Ask Across PDFs: the answer comes from the invoice, cited by document and page', () async {
      final r = await ai.askAcrossDocuments(both, 'What total amount, including VAT, is due on 15 March 2027, and for what?', locale: 'en');
      expect(_norm(r.text), contains('14400'));
      expect(r.citations.any((c) => c.doc == 1 && c.page == 0), isTrue, reason: 'cites the invoice: ${r.citations.map((c) => '${c.doc}/${c.page}')}');
    }, timeout: const Timeout(Duration(minutes: 3)));

    test('Summarize a long document (map → reduce): page references spread over the document', () async {
      final pages = [
        for (var i = 1; i <= 10; i++)
          'Chapter $i. Site inspection report for warehouse W$i. Inspector ${['Ana Lopez', 'Omar Haddad', 'Lena Vogt', 'Paolo Ricci', 'Sara Kim'][i % 5]} visited on '
              '${i + 2} May 2027 and recorded ${i * 3} safety findings. The fire exits of warehouse W$i were ${i.isEven ? 'blocked by pallets and must be cleared by ${i + 10} June 2027' : 'clear'}. '
              'Forklift battery charging area ventilation measured ${40 + i} air changes per hour against a minimum of 45. '
              '${'Corrective actions for warehouse W$i are assigned to the site manager, who reports progress weekly to the regional safety officer. ' * 6}',
      ];
      final corpus = AiCorpus(['Inspection report.pdf'], [pages]);
      final before = t.calls;
      final s = await ai.summarize(corpus, locale: 'en');
      expect(t.calls - before, greaterThan(1), reason: 'long document split into parts');
      final cited = {for (final k in s.keyPoints) ?k.source?.page};
      expect(cited.length, greaterThanOrEqualTo(3), reason: 'key points cite pages across the document: $cited');
      expect(cited.any((p) => p >= 5), isTrue, reason: 'the second half counts: $cited');
    }, timeout: const Timeout(Duration(minutes: 6)));
  });
}

import 'dart:convert';

import '../config/app_config.dart';
import '../errors/pdf_nova_failure.dart';
import 'ai_models.dart';
import 'ai_transports.dart';
import 'doc_index.dart';
import 'document_analyzer.dart';
import 'task_extractor.dart' as tx;

enum AiTask { ask, summary, tasks, study, translate, multi }

class AiCitation {
  const AiCitation({required this.doc, required this.page, this.quote});
  final int doc;
  final int page; // 0-based
  final String? quote;
}

class AiAnswer {
  const AiAnswer({required this.text, this.citations = const [], this.generated = true, this.passages = const [], this.fact});
  final String text;
  final List<AiCitation> citations;

  /// false = on-device retrieval / extraction (quotes from the document, nothing invented).
  final bool generated;

  /// On-device path: the most relevant passages, with their pages.
  final List<({Passage passage, double score})> passages;

  /// On-device path: a fact found for the question ("Total: 1,785.00", page 2), when there is one.
  final SummaryField? fact;
}

/// Validates an answer: citations must point at chunks we actually sent, so a page shown to the user always
/// exists, and a quote is kept only if it occurs in that chunk.
AiAnswer parseAiResponse(String json, List<Passage> sent) {
  final Object? decoded;
  try {
    decoded = jsonDecode(json);
  } on FormatException {
    throw const PdfNovaFailure(FailureKind.aiUnavailable, detail: 'bad json');
  }
  return parseAnswerJson(decoded, sent);
}

AiAnswer parseAnswerJson(Object? decoded, List<Passage> sent) {
  if (decoded is! Map || decoded['answer'] is! String || withoutModelMarks(decoded['answer'] as String).isEmpty) {
    throw const PdfNovaFailure(FailureKind.aiUnavailable, detail: 'no answer');
  }
  final cites = <AiCitation>[];
  for (final c in (decoded['citations'] as List?) ?? const []) {
    if (c is! Map) continue;
    final ref = refFor(c['id'], sent, quote: c['quote']);
    if (ref != null) cites.add(AiCitation(doc: ref.doc, page: ref.page, quote: ref.quote));
  }
  return AiAnswer(text: withoutModelMarks(decoded['answer'] as String), citations: cites);
}

/// Everything the app can ask of an AI back end. Two implementations: [LocalAnalysisProvider] (on-device,
/// offline, extraction only) and [CloudAiProvider] (a model behind an [AiTransport]: the PDF NOVA backend in
/// production, a developer key in debug builds, a mock in tests).
abstract interface class AiProvider {
  String get label;
  bool get isCloud;
  Future<DocumentSummary> summarize(AiCorpus corpus, {int doc = 0, required String locale});
  Future<List<DocumentTask>> extractTasks(AiCorpus corpus, {int doc = 0, required String locale});

  /// [wholeDocument]: a question about the whole document (key risks, contradictions): the context is spread over
  /// every page instead of the passages that share words with the question.
  Future<AiAnswer> askDocument(AiCorpus corpus, String question, {List<(String, String)> history = const [], required String locale, bool wholeDocument = false});

  /// [register]: optional terminology / tone (legal, business, academic, technical).
  Future<String> translate(String text, {required String targetLanguage, String? register});

  /// [topic]: what to compare (StudyKind.compare). [count]: how many items to aim for.
  Future<StudyMaterial> generateStudyMaterial(AiCorpus corpus, StudyKind kind, {List<Passage>? scope, String? topic, int? count, required String locale});

  /// "Ask me": checks [answer] to [question] against [expected] and the passages it came from ([scope]).
  Future<StudyAssessment> assessAnswer(AiCorpus corpus, {required String question, required String expected, required String answer, required List<Passage> scope, required String locale});
  Future<AiAnswer> askAcrossDocuments(AiCorpus corpus, String question, {required String locale, bool wholeDocument = false});

  /// Document insights over the whole document [doc]: people and organisations, a timeline, or key terms/clauses.
  Future<List<InsightItem>> extractInsights(AiCorpus corpus, InsightKind kind, {int doc = 0, required String locale});
}

/// Offline and private: classification + field extraction, task extraction, passage retrieval.
/// Generative features (translation, study material) need a cloud model and say so.
class LocalAnalysisProvider implements AiProvider {
  const LocalAnalysisProvider();

  @override
  String get label => 'On-device';
  @override
  bool get isCloud => false;

  @override
  Future<DocumentSummary> summarize(AiCorpus corpus, {int doc = 0, required String locale}) async => DocumentAnalyzer(corpus, doc: doc).summarize();

  @override
  Future<List<DocumentTask>> extractTasks(AiCorpus corpus, {int doc = 0, required String locale}) async => tx.extractTasks(corpus, doc: doc);

  @override
  Future<AiAnswer> askDocument(AiCorpus corpus, String question, {List<(String, String)> history = const [], required String locale, bool wholeDocument = false}) async {
    final fact = corpus.names.length == 1 ? DocumentAnalyzer(corpus).answerField(question) : null;
    return AiAnswer(text: fact?.value ?? '', generated: false, passages: corpus.index.search(question, k: 6), fact: fact);
  }

  @override
  Future<AiAnswer> askAcrossDocuments(AiCorpus corpus, String question, {required String locale, bool wholeDocument = false}) async =>
      AiAnswer(text: '', generated: false, passages: balancedSearch(corpus, question, perDoc: 3, total: 10));

  @override
  Future<String> translate(String text, {required String targetLanguage, String? register}) => throw const PdfNovaFailure(FailureKind.cloudNotConfigured);

  @override
  Future<StudyMaterial> generateStudyMaterial(AiCorpus corpus, StudyKind kind, {List<Passage>? scope, String? topic, int? count, required String locale}) =>
      throw const PdfNovaFailure(FailureKind.cloudNotConfigured);

  @override
  Future<StudyAssessment> assessAnswer(AiCorpus corpus, {required String question, required String expected, required String answer, required List<Passage> scope, required String locale}) =>
      throw const PdfNovaFailure(FailureKind.cloudNotConfigured);

  @override
  Future<List<InsightItem>> extractInsights(AiCorpus corpus, InsightKind kind, {int doc = 0, required String locale}) => throw const PdfNovaFailure(FailureKind.cloudNotConfigured);
}

/// Top passages across documents, at least [perDoc] from each document that matches, so one long document can't
/// crowd out the others.
List<({Passage passage, double score})> balancedSearch(AiCorpus corpus, String question, {int perDoc = 3, int total = 12}) {
  final all = corpus.index.search(question, k: 200);
  final picked = <({Passage passage, double score})>[];
  for (var d = 0; d < corpus.names.length; d++) {
    picked.addAll(all.where((h) => h.passage.doc == d).take(perDoc));
  }
  for (final h in all) {
    if (picked.length >= total) break;
    if (!picked.any((p) => identical(p.passage, h.passage))) picked.add(h);
  }
  picked.sort((a, b) => b.score.compareTo(a.score));
  return picked.take(total).toList();
}

/// A model behind [transport]. Only the passages a task needs are sent, never the file; long documents are
/// processed in parts and merged (map → reduce) so every page is covered.
class CloudAiProvider implements AiProvider {
  CloudAiProvider(this.transport, {this.maxChars = 60000});
  final AiTransport transport;

  /// Characters of document text per request (≈15k tokens). Larger documents are split.
  final int maxChars;

  @override
  String get label => transport.label;
  @override
  bool get isCloud => true;

  static Map<String, Object?> _chunks(List<Passage> ps, AiCorpus c) => {
    'documents': [
      for (final (i, n) in c.names.indexed) {'id': i, 'name': n},
    ],
    'chunks': [
      for (final (i, p) in ps.indexed) {'id': i, 'doc': p.doc, 'page': p.page + 1, 'text': p.text},
    ],
  };

  /// Splits [ps] into request-sized groups, in reading order.
  List<List<Passage>> _groups(List<Passage> ps) {
    final out = <List<Passage>>[];
    var cur = <Passage>[], size = 0;
    for (final p in ps) {
      if (size + p.text.length > maxChars && cur.isNotEmpty) {
        out.add(cur);
        cur = [];
        size = 0;
      }
      cur.add(p);
      size += p.text.length;
    }
    if (cur.isNotEmpty) out.add(cur);
    return out;
  }

  /// A summary or a task list reads the document in at most about [summaryParts] requests; a longer one is sampled
  /// evenly ([coverPassages]) like study material. One request per [maxChars] without end could never finish: release
  /// builds send 9,000 characters per request and the backend allows 30 requests an hour, so a document over ~270,000
  /// characters failed at request 31 and left no AI for the hour (audit 2026-11-21).
  static const summaryParts = 12;

  @override
  Future<DocumentSummary> summarize(AiCorpus corpus, {int doc = 0, required String locale}) async {
    final ps = coverPassages(corpus.passages.where((p) => p.doc == doc).toList(), maxChars * summaryParts);
    final local = DocumentAnalyzer(corpus, doc: doc);
    final (hint, _) = local.classify();
    final groups = _groups(ps);
    if (groups.length <= 1) {
      final r = await transport.send('summarize', {..._chunks(ps, corpus), 'locale': locale, 'typeHint': hint.name});
      return parseSummaryJson(r, ps, fallbackType: hint, pageCount: local.pageCount);
    }
    // Map: summarise each part (page refs validated against that part). Reduce: merge the parts; the merge
    // request's chunks are the partial key points, each carrying its real page, so citations stay valid.
    final partialPoints = <Passage>[];
    final partialFields = <Map<String, Object?>>[];
    for (final g in groups) {
      final r = await transport.send('summarize', {..._chunks(g, corpus), 'locale': locale, 'typeHint': hint.name, 'part': true});
      final s = parseSummaryJson(r, g, fallbackType: hint);
      for (final k in s.keyPoints) {
        partialPoints.add(Passage(doc: k.source?.doc ?? doc, page: k.source?.page ?? g.first.page, text: k.text));
      }
      partialFields.add({
        if (s.overview != null) 'overview': s.overview,
        'fields': [
          for (final f in s.fields)
            if (f.value != null) {'key': f.key.name, 'value': f.value, 'page': f.source == null ? null : f.source!.page + 1},
        ],
      });
    }
    final r = await transport.send('summarize', {..._chunks(partialPoints, corpus), 'locale': locale, 'typeHint': hint.name, 'partials': partialFields});
    return parseSummaryJson(r, partialPoints, fallbackType: hint, pageCount: local.pageCount);
  }

  @override
  Future<List<DocumentTask>> extractTasks(AiCorpus corpus, {int doc = 0, required String locale}) async {
    final ps = coverPassages(corpus.passages.where((p) => p.doc == doc).toList(), maxChars * summaryParts);
    final out = <DocumentTask>[];
    final seen = <String>{};
    for (final g in _groups(ps)) {
      final r = await transport.send('tasks', {..._chunks(g, corpus), 'locale': locale});
      for (final t in parseTasksJson(r, g)) {
        if (seen.add(t.task.toLowerCase())) out.add(t);
      }
    }
    return out;
  }

  @override
  Future<AiAnswer> askDocument(AiCorpus corpus, String question, {List<(String, String)> history = const [], required String locale, bool wholeDocument = false}) async {
    if (corpus.passages.isEmpty) throw const PdfNovaFailure(FailureKind.noTextFound);
    final hits = [for (final h in corpus.index.search(question, k: 8)) h.passage];
    // A whole-document question sees every part of it; when nothing matched lexically, the opening of the document.
    final ctx = wholeDocument ? coverPassages(corpus.passages, maxChars) : (hits.isNotEmpty ? hits : _groups(corpus.passages).first.take(8).toList());
    final r = await transport.send('ask', {
      ..._chunks(ctx, corpus),
      'locale': locale,
      'question': question,
      'history': [
        for (final (q, a) in history.take(6)) {'q': q, 'a': a},
      ],
    });
    return parseAnswerJson(r, ctx);
  }

  @override
  Future<AiAnswer> askAcrossDocuments(AiCorpus corpus, String question, {required String locale, bool wholeDocument = false}) async {
    var ctx = wholeDocument
        ? [for (var d = 0; d < corpus.names.length; d++) ...coverPassages(corpus.passages.where((p) => p.doc == d).toList(), maxChars ~/ corpus.names.length)]
        : [for (final h in balancedSearch(corpus, question, perDoc: 3, total: 14)) h.passage];
    // No word overlap (e.g. "compare these"): give the model the opening passages of every document instead.
    if (ctx.isEmpty) ctx = [for (var d = 0; d < corpus.names.length; d++) ...corpus.passages.where((p) => p.doc == d).take(3)];
    if (ctx.isEmpty) throw const PdfNovaFailure(FailureKind.noTextFound);
    final r = await transport.send('ask_across', {..._chunks(ctx, corpus), 'locale': locale, 'question': question});
    return parseAnswerJson(r, ctx);
  }

  @override
  Future<String> translate(String text, {required String targetLanguage, String? register}) async {
    // Long text is translated paragraph-group by paragraph-group, in order.
    final parts = <String>[];
    final buf = StringBuffer();
    for (final para in text.split(RegExp(r'\n\s*\n'))) {
      if (buf.length + para.length > maxChars && buf.isNotEmpty) {
        parts.add(buf.toString());
        buf.clear();
      }
      if (buf.isNotEmpty) buf.write('\n\n');
      buf.write(para);
    }
    if (buf.isNotEmpty) parts.add(buf.toString());
    final out = <String>[];
    for (final p in parts) {
      out.add(parseTranslationJson(await transport.send('translate', {'text': p, 'targetLanguage': targetLanguage, 'register': ?register})));
    }
    return out.join('\n\n');
  }

  /// Study material from the whole [scope], however long: when it doesn't fit in [studyParts] requests, the
  /// passages are chosen evenly across it ([coverPassages]), so the last chapters count as much as the first.
  /// Outline, summary and mind map are made per part and then merged into one structure (map → reduce).
  static const studyParts = 3;

  @override
  Future<StudyMaterial> generateStudyMaterial(AiCorpus corpus, StudyKind kind, {List<Passage>? scope, String? topic, int? count, required String locale}) async {
    final all = scope ?? corpus.passages;
    var picked = coverPassages(all, maxChars * studyParts);
    if (kind == StudyKind.compare && topic != null) {
      // Compare: the passages about the compared things first (still spread over the document).
      final about = {for (final h in corpus.index.search(topic, k: 24)) h.passage};
      final hits = [
        for (final p in all)
          if (about.contains(p)) p,
      ];
      if (hits.isNotEmpty) picked = coverPassages(hits, maxChars * studyParts);
    }
    final groups = _groups(picked);
    Map<String, Object?> task(List<Passage> g, {int? n}) => {..._chunks(g, corpus), 'locale': locale, 'kind': kind.name, 'topic': ?topic, 'count': ?n};
    if (groups.length <= 1) {
      return StudyMaterial(kind, parseStudyJson(await transport.send('study', task(picked, n: count)), picked, kind).items);
    }
    final perPart = ((count ?? 12) / groups.length).ceil().clamp(3, 15);
    final parts = <StudyItem>[];
    for (final g in groups) {
      try {
        parts.addAll(parseStudyJson(await transport.send('study', task(g, n: perPart)), g, kind).items);
      } on PdfNovaFailure catch (e) {
        if (e.kind != FailureKind.aiUnavailable) rethrow; // a part with nothing to say (e.g. no formulas) is fine
      }
    }
    if (parts.isEmpty) throw const PdfNovaFailure(FailureKind.aiUnavailable, detail: 'no study items');
    if (!structuredStudyKinds.contains(kind)) return StudyMaterial(kind, parts);
    // Reduce: the partial items (with their real pages) become the chunks of one merge request.
    final partials = [
      for (final i in parts) Passage(doc: i.source?.doc ?? 0, page: i.source?.page ?? picked.first.page, text: [i.front, ?i.back].join(': ')),
    ];
    return StudyMaterial(kind, parseStudyJson(await transport.send('study', {...task(partials, n: count), 'partials': true}), partials, kind).items);
  }

  /// Insights over the whole document, like study material: passages spread over every part ([coverPassages]),
  /// one request per part, then the parts' items (with their real pages) merged into one list.
  @override
  Future<List<InsightItem>> extractInsights(AiCorpus corpus, InsightKind kind, {int doc = 0, required String locale}) async {
    final picked = coverPassages(corpus.passages.where((p) => p.doc == doc).toList(), maxChars * studyParts);
    if (picked.isEmpty) throw const PdfNovaFailure(FailureKind.noTextFound);
    final groups = _groups(picked);
    Map<String, Object?> task(List<Passage> g) => {..._chunks(g, corpus), 'locale': locale, 'kind': kind.name};
    if (groups.length <= 1) return parseInsightsJson(await transport.send('insights', task(picked)), picked);
    final parts = <InsightItem>[];
    for (final g in groups) {
      parts.addAll(parseInsightsJson(await transport.send('insights', task(g)), g));
    }
    if (parts.isEmpty) return const []; // nothing of that kind in the document
    final partials = [
      for (final i in parts) Passage(doc: i.source?.doc ?? doc, page: i.source?.page ?? picked.first.page, text: [i.title, ?i.type, ?i.detail].join(': ')),
    ];
    return parseInsightsJson(await transport.send('insights', {...task(partials), 'partials': true}), partials);
  }

  @override
  Future<StudyAssessment> assessAnswer(AiCorpus corpus, {required String question, required String expected, required String answer, required List<Passage> scope, required String locale}) async {
    final ctx = scope.isEmpty ? _groups(corpus.passages).first.take(6).toList() : scope;
    final r = await transport.send('study_assess', {..._chunks(ctx, corpus), 'locale': locale, 'question': question, 'expected': expected, 'answer': answer});
    return parseAssessmentJson(r, ctx);
  }
}

/// Passages from [ps] within [budget] characters, spread evenly over the whole list (reading order kept): the list
/// is cut into equal slices and the most substantial passages of each slice are kept. All of them when they fit.
List<Passage> coverPassages(List<Passage> ps, int budget) {
  final total = ps.fold(0, (a, p) => a + p.text.length);
  if (total <= budget || ps.isEmpty) return ps;
  const slices = 12;
  final perSlice = budget ~/ slices;
  final keep = <Passage>{};
  for (var s = 0; s < slices; s++) {
    final slice = ps.sublist(ps.length * s ~/ slices, ps.length * (s + 1) ~/ slices);
    // Longer passages with more distinct words carry more to learn from.
    final ranked = [...slice]..sort((a, b) => _substance(b).compareTo(_substance(a)));
    var used = 0;
    for (final p in ranked) {
      if (used + p.text.length > perSlice && used > 0) continue;
      keep.add(p);
      used += p.text.length;
    }
  }
  return [
    for (final p in ps)
      if (keep.contains(p)) p,
  ];
}

double _substance(Passage p) {
  final words = p.text.toLowerCase().split(RegExp(r'\W+')).where((w) => w.length > 3).toList();
  return words.isEmpty ? 0 : words.toSet().length * (words.toSet().length / words.length);
}

/// The cloud provider for this build, or null when none is configured (the UI then says so).
/// Production: PDFNOVA_API_BASE_URL (PDF NOVA backend). Debug builds only: a developer key (insecure).
AiProvider? createCloudProvider({Future<Map<String, String>> Function()? proHeaders}) {
  if (AppConfig.aiBaseUrl.isNotEmpty) return CloudAiProvider(BackendTransport(AppConfig.aiBaseUrl, proHeaders: proHeaders), maxChars: AppConfig.aiMaxChars);
  if (DevAiConfig.enabled) return CloudAiProvider(DirectDevTransport(DevAiConfig.vendor, DevAiConfig.key, DevAiConfig.model));
  return null;
}

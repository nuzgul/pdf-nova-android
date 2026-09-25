import 'dart:convert';

import '../config/app_config.dart';
import '../errors/paperly_failure.dart';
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
    throw const PaperlyFailure(FailureKind.aiUnavailable, detail: 'bad json');
  }
  return parseAnswerJson(decoded, sent);
}

AiAnswer parseAnswerJson(Object? decoded, List<Passage> sent) {
  if (decoded is! Map || decoded['answer'] is! String || (decoded['answer'] as String).trim().isEmpty) {
    throw const PaperlyFailure(FailureKind.aiUnavailable, detail: 'no answer');
  }
  final cites = <AiCitation>[];
  for (final c in (decoded['citations'] as List?) ?? const []) {
    if (c is! Map) continue;
    final ref = refFor(c['id'], sent, quote: c['quote']);
    if (ref != null) cites.add(AiCitation(doc: ref.doc, page: ref.page, quote: ref.quote));
  }
  return AiAnswer(text: (decoded['answer'] as String).trim(), citations: cites);
}

/// Everything the app can ask of an AI back end. Two implementations: [LocalAnalysisProvider] (on-device,
/// offline, extraction only) and [CloudAiProvider] (a model behind an [AiTransport]: the Paperly backend in
/// production, a developer key in debug builds, a mock in tests).
abstract interface class AiProvider {
  String get label;
  bool get isCloud;
  Future<DocumentSummary> summarize(AiCorpus corpus, {int doc = 0, required String locale});
  Future<List<DocumentTask>> extractTasks(AiCorpus corpus, {int doc = 0, required String locale});
  Future<AiAnswer> askDocument(AiCorpus corpus, String question, {List<(String, String)> history = const [], required String locale});
  Future<String> translate(String text, {required String targetLanguage});
  Future<StudyMaterial> generateStudyMaterial(AiCorpus corpus, StudyKind kind, {List<Passage>? scope, required String locale});
  Future<AiAnswer> askAcrossDocuments(AiCorpus corpus, String question, {required String locale});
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
  Future<AiAnswer> askDocument(AiCorpus corpus, String question, {List<(String, String)> history = const [], required String locale}) async {
    final fact = corpus.names.length == 1 ? DocumentAnalyzer(corpus).answerField(question) : null;
    return AiAnswer(text: fact?.value ?? '', generated: false, passages: corpus.index.search(question, k: 6), fact: fact);
  }

  @override
  Future<AiAnswer> askAcrossDocuments(AiCorpus corpus, String question, {required String locale}) async =>
      AiAnswer(text: '', generated: false, passages: balancedSearch(corpus, question, perDoc: 3, total: 10));

  @override
  Future<String> translate(String text, {required String targetLanguage}) => throw const PaperlyFailure(FailureKind.cloudNotConfigured);

  @override
  Future<StudyMaterial> generateStudyMaterial(AiCorpus corpus, StudyKind kind, {List<Passage>? scope, required String locale}) => throw const PaperlyFailure(FailureKind.cloudNotConfigured);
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

  @override
  Future<DocumentSummary> summarize(AiCorpus corpus, {int doc = 0, required String locale}) async {
    final ps = corpus.passages.where((p) => p.doc == doc).toList();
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
    final ps = corpus.passages.where((p) => p.doc == doc).toList();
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
  Future<AiAnswer> askDocument(AiCorpus corpus, String question, {List<(String, String)> history = const [], required String locale}) async {
    final hits = [for (final h in corpus.index.search(question, k: 8)) h.passage];
    // Nothing matched lexically: give the model the opening of the document rather than nothing.
    final ctx = hits.isNotEmpty ? hits : _groups(corpus.passages).first.take(8).toList();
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
  Future<AiAnswer> askAcrossDocuments(AiCorpus corpus, String question, {required String locale}) async {
    var ctx = [for (final h in balancedSearch(corpus, question, perDoc: 3, total: 14)) h.passage];
    // No word overlap (e.g. "compare these"): give the model the opening passages of every document instead.
    if (ctx.isEmpty) ctx = [for (var d = 0; d < corpus.names.length; d++) ...corpus.passages.where((p) => p.doc == d).take(3)];
    if (ctx.isEmpty) throw const PaperlyFailure(FailureKind.noTextFound, detail: 'no text layer');
    final r = await transport.send('ask_across', {..._chunks(ctx, corpus), 'locale': locale, 'question': question});
    return parseAnswerJson(r, ctx);
  }

  @override
  Future<String> translate(String text, {required String targetLanguage}) async {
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
      out.add(parseTranslationJson(await transport.send('translate', {'text': p, 'targetLanguage': targetLanguage})));
    }
    return out.join('\n\n');
  }

  @override
  Future<StudyMaterial> generateStudyMaterial(AiCorpus corpus, StudyKind kind, {List<Passage>? scope, required String locale}) async {
    final groups = _groups(scope ?? corpus.passages);
    final items = <StudyItem>[];
    // ponytail: at most 3 parts per request of study material; beyond that the set gets repetitive. Raise if users ask.
    for (final g in groups.take(3)) {
      items.addAll(parseStudyJson(await transport.send('study', {..._chunks(g, corpus), 'locale': locale, 'kind': kind.name}), g, kind).items);
    }
    return StudyMaterial(kind, items);
  }
}

/// The cloud provider for this build, or null when none is configured (the UI then says so).
/// Production: PAPERLY_API_BASE_URL (Paperly backend). Debug builds only: a developer key (insecure).
AiProvider? createCloudProvider() {
  if (AppConfig.aiBaseUrl.isNotEmpty) return CloudAiProvider(BackendTransport(AppConfig.aiBaseUrl), maxChars: AppConfig.aiMaxChars);
  if (DevAiConfig.enabled) return CloudAiProvider(DirectDevTransport(DevAiConfig.vendor, DevAiConfig.key, DevAiConfig.model));
  return null;
}

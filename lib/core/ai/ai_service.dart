import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import '../config/app_config.dart';
import '../errors/paperly_failure.dart';
import 'doc_index.dart';

enum AiTask { ask, summary, study, translate }

class AiCitation {
  const AiCitation({required this.doc, required this.page, this.quote});
  final int doc;
  final int page; // 0-based
  final String? quote;
}

class AiAnswer {
  const AiAnswer({required this.text, this.citations = const [], this.generated = true});
  final String text;
  final List<AiCitation> citations;

  /// false = on-device retrieval / extraction (quotes from the document, nothing invented).
  final bool generated;
}

/// Generative document assistant. The only implementation talks to the Paperly backend, which holds
/// the model provider key; the app never ships one. Callers must have the user's AI consent first.
abstract interface class AiDocumentService {
  Future<AiAnswer> run(AiTask task, {required List<Passage> passages, String? question, String? targetLanguage, List<(String, String)> history, required String locale});
}

class RemoteAiService implements AiDocumentService {
  RemoteAiService(this.baseUrl, {http.Client? client}) : _client = client ?? http.Client();
  final String baseUrl;
  final http.Client _client;

  /// Only the retrieved passages are uploaded (never the whole file), and only after consent.
  @override
  Future<AiAnswer> run(AiTask task, {required List<Passage> passages, String? question, String? targetLanguage, List<(String, String)> history = const [], required String locale}) async {
    final uri = Uri.parse('$baseUrl/v1/ai/${task.name}');
    final body = jsonEncode({
      'question': ?question,
      'targetLanguage': ?targetLanguage,
      'locale': locale,
      'history': [for (final (q, a) in history.take(6)) {'q': q, 'a': a}],
      'passages': [for (final (i, p) in passages.indexed) {'id': i, 'doc': p.doc, 'page': p.page + 1, 'text': p.text}],
    });
    final http.Response res;
    try {
      res = await _client.post(uri, headers: {'content-type': 'application/json'}, body: body).timeout(const Duration(seconds: 60));
    } on SocketException {
      throw const PaperlyFailure(FailureKind.networkUnavailable);
    } on TimeoutException {
      throw const PaperlyFailure(FailureKind.networkUnavailable, detail: 'timeout');
    } on http.ClientException {
      throw const PaperlyFailure(FailureKind.networkUnavailable);
    }
    if (res.statusCode != 200) throw PaperlyFailure(FailureKind.aiUnavailable, detail: 'HTTP ${res.statusCode}');
    return parseAiResponse(res.body, passages);
  }
}

/// Validates the backend reply: citations must point at passages we actually sent, so a page number
/// shown to the user always exists in the document.
AiAnswer parseAiResponse(String json, List<Passage> sent) {
  final Object? decoded;
  try {
    decoded = jsonDecode(json);
  } on FormatException {
    throw const PaperlyFailure(FailureKind.aiUnavailable, detail: 'bad json');
  }
  if (decoded is! Map || decoded['answer'] is! String || (decoded['answer'] as String).trim().isEmpty) {
    throw const PaperlyFailure(FailureKind.aiUnavailable, detail: 'no answer');
  }
  final cites = <AiCitation>[];
  for (final c in (decoded['citations'] as List?) ?? const []) {
    if (c is! Map || c['id'] is! int) continue;
    final id = c['id'] as int;
    if (id < 0 || id >= sent.length) continue;
    final p = sent[id];
    final quote = c['quote'] is String ? c['quote'] as String : null;
    // A quote must really occur in the cited passage, otherwise keep the page but drop the quote.
    final ok = quote != null && p.text.toLowerCase().contains(quote.toLowerCase().trim());
    cites.add(AiCitation(doc: p.doc, page: p.page, quote: ok ? quote : null));
  }
  return AiAnswer(text: (decoded['answer'] as String).trim(), citations: cites);
}

/// null when the backend isn't configured: generative features show an honest "not available" state.
AiDocumentService? createAiService() => FeatureFlags.enableAi ? RemoteAiService(AppConfig.aiBaseUrl) : null;

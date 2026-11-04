import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../auth/app_check.dart';
import '../config/app_config.dart';
import '../errors/pdf_nova_failure.dart';
import 'ai_prompts.dart';

/// Sends one AI task (see ai_prompts.dart for the contract) and returns the decoded JSON object.
abstract interface class AiTransport {
  /// Shown in Settings / diagnostics: "PDF NOVA Cloud", "Anthropic (developer key)", …
  String get label;
  Future<Object?> send(String task, Map<String, Object?> payload);
}

Future<http.Response> _post(http.Client c, Uri uri, Map<String, String> headers, Object body, {Duration timeout = const Duration(seconds: 90)}) async {
  try {
    return await c.post(uri, headers: {'content-type': 'application/json', ...headers}, body: jsonEncode(body)).timeout(timeout);
  } on SocketException {
    throw const PdfNovaFailure(FailureKind.networkUnavailable);
  } on TimeoutException {
    throw const PdfNovaFailure(FailureKind.networkUnavailable, detail: 'timeout');
  } on http.ClientException {
    throw const PdfNovaFailure(FailureKind.networkUnavailable);
  }
}

Object? _decode(String body, {String what = 'json'}) {
  try {
    return jsonDecode(body);
  } on FormatException {
    throw PdfNovaFailure(FailureKind.aiUnavailable, detail: 'bad $what');
  }
}

/// Models sometimes wrap JSON in prose or fences; take the outermost object.
Object? decodeModelJson(String text) {
  final start = text.indexOf('{'), end = text.lastIndexOf('}');
  if (start < 0 || end <= start) throw const PdfNovaFailure(FailureKind.aiUnavailable, detail: 'no json object');
  return _decode(text.substring(start, end + 1), what: 'model json');
}

/// Production path: App → HTTPS → PDF NOVA backend (holds the provider key) → model. See docs/CLOUD_SETUP.md.
class BackendTransport implements AiTransport {
  BackendTransport(this.baseUrl, {http.Client? client, this.appVersion = '', this.retryDelay = const Duration(seconds: 1), this.proHeaders}) : _client = client ?? WorkerClient();
  final String baseUrl;
  final String appVersion;
  final Duration retryDelay;
  final http.Client _client;

  /// Pro users' proof for the backend's Pro-only tasks (Ask PDF, AI Study): see proProofHeaders.
  final Future<Map<String, String>> Function()? proHeaders;

  @override
  String get label => 'PDF NOVA Cloud';

  @override
  Future<Object?> send(String task, Map<String, Object?> payload) async {
    final pro = await proHeaders?.call() ?? const <String, String>{};
    Future<http.Response> post() => _post(
      _client,
      Uri.parse('$baseUrl/v1/ai/$task'),
      {'x-pdfnova-client': 'android/$appVersion', if (AppConfig.appToken.isNotEmpty) 'x-pdfnova-app-token': AppConfig.appToken, ...pro},
      payload,
    );
    var res = await post();
    // The model occasionally fails one request (the backend answers 502 when its reply was not usable): one retry.
    if (res.statusCode >= 502 && res.statusCode <= 504) {
      await Future<void>.delayed(retryDelay);
      res = await post();
    }
    if (res.statusCode == 429) throw const PdfNovaFailure(FailureKind.aiUnavailable, detail: 'rate limited');
    // The backend could not verify Pro with Google Play for a Pro-only task (never decided by the app alone).
    if (res.statusCode == 402) throw const PdfNovaFailure(FailureKind.billingUnavailable, detail: 'pro not verified');
    if (res.statusCode == 413) throw const PdfNovaFailure(FailureKind.fileTooLarge, detail: 'payload too large');
    if (res.statusCode != 200) throw PdfNovaFailure(FailureKind.aiUnavailable, detail: 'HTTP ${res.statusCode}');
    return _decode(res.body);
  }
}

enum DevAiVendor { anthropic, openai, gemini }

/// ⚠ DEVELOPMENT ONLY — INSECURE FOR PRODUCTION. Calls a model vendor directly with a key passed at build time:
///   flutter run --dart-define=PDFNOVA_DEV_AI_PROVIDER=anthropic --dart-define=PDFNOVA_DEV_AI_KEY=…
/// Anything compiled into an APK can be extracted, so release builds ignore these defines entirely
/// ([DevAiConfig] is a compile-time constant that is empty outside debug builds: profile builds are release-like and must not carry it).
abstract final class DevAiConfig {
  static const key = !kDebugMode ? '' : String.fromEnvironment('PDFNOVA_DEV_AI_KEY');
  static const _vendor = !kDebugMode ? '' : String.fromEnvironment('PDFNOVA_DEV_AI_PROVIDER', defaultValue: 'anthropic');
  static const _model = !kDebugMode ? '' : String.fromEnvironment('PDFNOVA_DEV_AI_MODEL');

  static DevAiVendor get vendor => DevAiVendor.values.asNameMap()[_vendor] ?? DevAiVendor.anthropic;
  static String get model => _model.isNotEmpty
      ? _model
      : switch (vendor) {
          DevAiVendor.anthropic => 'claude-opus-5',
          DevAiVendor.openai => 'gpt-4.1-mini',
          DevAiVendor.gemini => 'gemini-2.5-flash',
        };
  static bool get enabled => kDebugMode && key.isNotEmpty;
}

class DirectDevTransport implements AiTransport {
  DirectDevTransport(this.vendor, this.key, this.model, {http.Client? client}) : _client = client ?? http.Client();
  final DevAiVendor vendor;
  final String key, model;
  final http.Client _client;

  @override
  String get label =>
      '${switch (vendor) {
        DevAiVendor.anthropic => 'Anthropic',
        DevAiVendor.openai => 'OpenAI',
        DevAiVendor.gemini => 'Gemini',
      }} (developer key — insecure)';

  @override
  Future<Object?> send(String task, Map<String, Object?> payload) async {
    final system = aiTaskPrompts[task] ?? (throw ArgumentError.value(task, 'task'));
    final user = jsonEncode(payload);
    final text = switch (vendor) {
      DevAiVendor.anthropic => await _anthropic(system, user),
      DevAiVendor.openai => await _openai(system, user),
      DevAiVendor.gemini => await _gemini(system, user),
    };
    return decodeModelJson(text);
  }

  void _check(http.Response r) {
    if (r.statusCode == 429) throw const PdfNovaFailure(FailureKind.aiUnavailable, detail: 'rate limited');
    if (r.statusCode != 200) throw PdfNovaFailure(FailureKind.aiUnavailable, detail: '${vendor.name} HTTP ${r.statusCode}');
  }

  /// Claude Messages API over raw HTTP (Dart has no official Anthropic SDK). Refusals are routed server-side to
  /// Anthropic's recommended fallback model (`fallbacks: "default"`); a remaining refusal is surfaced as an error.
  Future<String> _anthropic(String system, String user) async {
    final r = await _post(
      _client,
      Uri.parse('https://api.anthropic.com/v1/messages'),
      {'x-api-key': key, 'anthropic-version': '2023-06-01', 'anthropic-beta': 'server-side-fallback-2026-07-01'},
      {
        'model': model,
        'max_tokens': 16000,
        'system': system,
        'fallbacks': 'default',
        'messages': [
          {'role': 'user', 'content': user},
        ],
      },
      timeout: const Duration(minutes: 5),
    );
    _check(r);
    final m = _decode(r.body);
    if (m is! Map) throw const PdfNovaFailure(FailureKind.aiUnavailable, detail: 'anthropic shape');
    if (m['stop_reason'] == 'refusal') throw const PdfNovaFailure(FailureKind.aiUnavailable, detail: 'refusal');
    return [
      for (final b in (m['content'] as List?) ?? const [])
        if (b is Map && b['type'] == 'text') b['text'] as String,
    ].join();
  }

  Future<String> _openai(String system, String user) async {
    final r = await _post(
      _client,
      Uri.parse('https://api.openai.com/v1/chat/completions'),
      {'authorization': 'Bearer $key'},
      {
        'model': model,
        'response_format': {'type': 'json_object'},
        'messages': [
          {'role': 'system', 'content': system},
          {'role': 'user', 'content': user},
        ],
      },
    );
    _check(r);
    final m = _decode(r.body);
    final content = m is Map ? ((m['choices'] as List?)?.firstOrNull as Map?)?['message']?['content'] : null;
    if (content is! String) throw const PdfNovaFailure(FailureKind.aiUnavailable, detail: 'openai shape');
    return content;
  }

  Future<String> _gemini(String system, String user) async {
    // Key in a header, never in the URL (URLs end up in logs and proxies).
    final r = await _post(
      _client,
      Uri.parse('https://generativelanguage.googleapis.com/v1beta/models/$model:generateContent'),
      {'x-goog-api-key': key},
      {
        'systemInstruction': {
          'parts': [
            {'text': system},
          ],
        },
        'contents': [
          {
            'role': 'user',
            'parts': [
              {'text': user},
            ],
          },
        ],
        'generationConfig': {'responseMimeType': 'application/json'},
      },
    );
    _check(r);
    final m = _decode(r.body);
    final parts = m is Map ? ((((m['candidates'] as List?)?.firstOrNull as Map?)?['content'] as Map?)?['parts'] as List?) : null;
    final text = parts?.whereType<Map>().map((p) => p['text']).whereType<String>().join();
    if (text == null || text.isEmpty) throw const PdfNovaFailure(FailureKind.aiUnavailable, detail: 'gemini shape');
    return text;
  }
}

/// Deterministic transport for tests: returns canned JSON per task and records what was sent.
class MockAiTransport implements AiTransport {
  MockAiTransport(this.respond);
  final Object? Function(String task, Map<String, Object?> payload) respond;
  final calls = <(String, Map<String, Object?>)>[];

  @override
  String get label => 'Mock';

  @override
  Future<Object?> send(String task, Map<String, Object?> payload) async {
    calls.add((task, payload));
    return respond(task, payload);
  }
}

import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../auth/app_check.dart';
import '../config/app_config.dart';

/// Privacy-safe product events only: an event name and a tool id or plan, never a document name, path, text, OCR
/// output, password, signature or AI prompt.
enum AnalyticsEvent { appOpen, pdfOpened, scanCompleted, exportCompleted, mergeCompleted, compressionCompleted, ocrCompleted, aiFeatureOpened, rewardedAdCompleted, premiumScreenOpened, purchaseStarted, purchaseCompleted,
  // Ads (docs/ADS.md): the event name only, never an ad id, token, nonce or document.
  adRequest, adLoaded, adFailed, adImpression, rewardStarted, rewardClientCompleted, rewardSsvVerified, rewardRejected, documentCreditUsed, aiRewardProgress,
}

/// Anonymous usage counters (docs/PRIVACY.md "Logging and analytics"): events are only counted in memory, and the
/// counts ("exportCompleted:merge" → 2) are sent to the PDF NOVA server ([flush], POST /v1/events) when the app goes
/// to the background. No user, device or install id, no timestamps per event. Off unless [enabled]: the build allows
/// it (PDFNOVA_ANALYTICS), the server is configured, Settings → "Share anonymous usage statistics" is on and
/// Offline mode is off.
abstract final class Analytics {
  static const buildAllows = bool.fromEnvironment('PDFNOVA_ANALYTICS');
  static bool _enabled = false;
  static bool get enabled => _enabled;

  /// Turning it off also drops what was counted so far.
  static set enabled(bool v) {
    _enabled = v;
    if (!v) _counts.clear();
  }

  static final _counts = <String, int>{};

  @visibleForTesting
  static Map<String, int> get pending => Map.unmodifiable(_counts);

  static void log(AnalyticsEvent event, {String? toolId}) {
    if (kDebugMode) debugPrint('[analytics] ${event.name}${toolId == null ? '' : ' tool=$toolId'}');
    if (!enabled) return;
    final key = toolId == null || !RegExp(r'^[a-z0-9_]{1,40}$').hasMatch(toolId) ? event.name : '${event.name}:$toolId';
    if (_counts.length < 60 || _counts.containsKey(key)) _counts[key] = ((_counts[key] ?? 0) + 1).clamp(1, 1000);
  }

  /// Sends the counts and clears them. Best effort: a failed send drops them (ponytail: no retry queue; counts are
  /// statistics, a lost session barely moves them).
  static Future<void> flush({required String version, http.Client? client, String baseUrl = AppConfig.aiBaseUrl}) async {
    if (_counts.isEmpty) return;
    final body = jsonEncode({'v': version, 'c': _counts});
    _counts.clear();
    if (!enabled || baseUrl.isEmpty) return;
    final c = client ?? WorkerClient();
    try {
      await c
          .post(Uri.parse('$baseUrl/v1/events'), headers: {'content-type': 'application/json', if (AppConfig.appToken.isNotEmpty) 'x-pdfnova-app-token': AppConfig.appToken}, body: body)
          .timeout(const Duration(seconds: 10));
    } catch (_) {
      // offline or server down
    } finally {
      if (client == null) c.close();
    }
  }
}

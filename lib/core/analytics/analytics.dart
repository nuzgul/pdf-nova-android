import 'package:flutter/foundation.dart';

/// Privacy-safe product events only: an event name, never a document name, path, text, OCR output,
/// password, signature or AI prompt. No analytics SDK is bundled; wire one here after a privacy review.
enum AnalyticsEvent { appOpen, pdfOpened, scanCompleted, exportCompleted, mergeCompleted, compressionCompleted, ocrCompleted, aiFeatureOpened, rewardedAdCompleted, premiumScreenOpened,
  // Ads (docs/ADS.md): the event name only, never an ad id, token, nonce or document.
  adRequest, adLoaded, adFailed, adImpression, rewardStarted, rewardClientCompleted, rewardSsvVerified, rewardRejected, documentCreditUsed, aiRewardProgress,
}

abstract final class Analytics {
  static void log(AnalyticsEvent event, {String? toolId}) {
    if (kDebugMode) debugPrint('[analytics] ${event.name}${toolId == null ? '' : ' tool=$toolId'}');
  }
}

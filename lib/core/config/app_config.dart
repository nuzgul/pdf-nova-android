import 'package:flutter/foundation.dart';

import '../ai/ai_transports.dart';

/// Build-time configuration via --dart-define. Nothing secret lives in the APK:
/// the AI provider key stays on the Paperly backend (see docs/AI_ARCHITECTURE.md).
abstract final class AppConfig {
  /// HTTPS base URL of the Paperly backend. Empty = cloud AI/conversion unavailable (UI says so).
  static const aiBaseUrl = String.fromEnvironment('PAPERLY_API_BASE_URL');

  /// Optional backend token (`x-paperly-app-token`). NOT a secret — anything in an APK can be extracted; it only
  /// keeps casual scripts off the backend. Real protection: Play Integrity / App Check + rate limits (CLOUD_SETUP.md).
  static const appToken = String.fromEnvironment('PAPERLY_APP_TOKEN');

  /// Characters of document text per cloud AI request. 60k suits paid models; free tiers with small
  /// tokens-per-minute budgets (Groq free: 8K/min) need ~9k. Longer documents are split and merged either way.
  static const aiMaxChars = int.fromEnvironment('PAPERLY_AI_MAX_CHARS', defaultValue: 60000);

  /// Google Play subscription product ids. Empty = billing not configured (no fake prices).
  static const proMonthlyId = String.fromEnvironment('PAPERLY_PRO_MONTHLY_ID');
  static const proYearlyId = String.fromEnvironment('PAPERLY_PRO_YEARLY_ID');

  // Google's official test ad units. Release builds must supply real ids via dart-define;
  // if they don't, ads are disabled in release rather than serving test ads.
  static const _testRewarded = 'ca-app-pub-3940256099942544/5224354917';
  static const _testInterstitial = 'ca-app-pub-3940256099942544/1033173712';
  static const _rewarded = String.fromEnvironment('PAPERLY_ADMOB_REWARDED_ID');
  static const _interstitial = String.fromEnvironment('PAPERLY_ADMOB_INTERSTITIAL_ID');

  static String? get rewardedUnitId => _rewarded.isNotEmpty ? _rewarded : (kReleaseMode ? null : _testRewarded);
  static String? get interstitialUnitId => _interstitial.isNotEmpty ? _interstitial : (kReleaseMode ? null : _testInterstitial);
  static bool get usingTestAds => _rewarded.isEmpty;

  static const privacyPolicyUrl = String.fromEnvironment('PAPERLY_PRIVACY_URL', defaultValue: 'https://paperly.app/privacy');
  static const termsUrl = String.fromEnvironment('PAPERLY_TERMS_URL', defaultValue: 'https://paperly.app/terms');
  static const supportEmail = String.fromEnvironment('PAPERLY_SUPPORT_EMAIL', defaultValue: 'support@paperly.app');

  static const freeCreditsOnInstall = 3;
  static const creditsPerReward = 2;

  /// Guard against memory blow-ups: files above this are refused with a clear message.
  static const maxImportBytes = 512 * 1024 * 1024;
}

/// Ad schedule (docs/ADS.md). Local defaults; a remote config can override them later.
class MonetizationConfig {
  const MonetizationConfig({
    this.interstitialEnabled = true,
    this.sessionInterstitialAfter = const Duration(seconds: 30),
    this.firstCountInterstitialAt = 3,
    this.countInterstitialEvery = 2,
    this.minimumGapBetweenInterstitials = const Duration(seconds: 30),
    this.rewardedCooldown = const Duration(seconds: 90),
    this.rewardedEnabled = true,
  });
  final bool interstitialEnabled;

  /// Session rule: one interstitial becomes due after this much foreground time (shown at a safe transition).
  final Duration sessionInterstitialAfter;

  /// Count rule: due after modification #[firstCountInterstitialAt], then every [countInterstitialEvery] (3, 5, 7…).
  final int firstCountInterstitialAt;
  final int countInterstitialEvery;

  /// A due interstitial waits (it isn't dropped) while inside either gap.
  final Duration minimumGapBetweenInterstitials;
  final Duration rewardedCooldown;
  final bool rewardedEnabled;
}

/// Centralized feature flags. A flag that is off hides/disables the entry point; nothing pretends to work.
abstract final class FeatureFlags {
  static bool get enableAi => AppConfig.aiBaseUrl.isNotEmpty || DevAiConfig.enabled; // generative features need a cloud model
  static const enableLocalPassageFinder = true; // on-device retrieval, always honest about being non-AI
  static bool get enableCloudConversion => AppConfig.aiBaseUrl.isNotEmpty;
  static const enableComparePdf = true;
  static const enableTableExtraction = true;
  static const enableSmartCleanup = false; // needs a cloud model; not shipped
  static bool get enablePremium => AppConfig.proMonthlyId.isNotEmpty || AppConfig.proYearlyId.isNotEmpty;
  static const enableInterstitialAds = true;
  static const enableRewardedAds = true;
  static const enableCloudStorage = false; // provider interfaces only
  static const enableWebToPdf = true;
}

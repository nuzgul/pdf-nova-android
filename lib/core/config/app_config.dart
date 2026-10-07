import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart' show appFlavor;

import '../ai/ai_transports.dart';

/// Build-time configuration via --dart-define. Nothing secret lives in the APK:
/// the AI provider key stays on the PDF NOVA backend (see docs/AI_ARCHITECTURE.md).
abstract final class AppConfig {
  /// Product name in the UI (splash wordmark, semantics). Rebranding: change it here and in the launcher label.
  static const appName = 'PDF NOVA';

  /// Internal QA build (`flutter build apk --flavor qa`): Pro is unlocked so testers reach every Pro and AI screen
  /// without a Play purchase. Only the qa flavor sets [appFlavor] to 'qa' — it has its own application id and Gradle
  /// refuses to bundle it — so the production app (flavor prod) always uses the real Google Play entitlement.
  /// AI still needs the real backend: nothing is faked.
  static const qaPro = appFlavor == 'qa';

  /// The user-visible folder everything is saved to: `Documents/<this>/PDF`, `Scans`, `Word`… (docs/STORAGE.md).
  /// A new value moves the files PDF NOVA already saved there on the next launch.
  static const storageFolderName = String.fromEnvironment('PDFNOVA_STORAGE_FOLDER', defaultValue: appName);

  /// HTTPS base URL of the PDF NOVA backend. Empty = cloud AI/conversion unavailable (UI says so).
  static const aiBaseUrl = String.fromEnvironment('PDFNOVA_API_BASE_URL');

  /// Optional backend token (`x-pdfnova-app-token`). NOT a secret — anything in an APK can be extracted; it only
  /// keeps casual scripts off the backend. Real protection: Play Integrity / App Check + rate limits (CLOUD_SETUP.md).
  static const appToken = String.fromEnvironment('PDFNOVA_APP_TOKEN');

  /// Characters of document text per cloud AI request. 60k suits paid models; free tiers with small
  /// tokens-per-minute budgets (Groq free: 8K/min) need ~9k. Longer documents are split and merged either way.
  static const aiMaxChars = int.fromEnvironment('PDFNOVA_AI_MAX_CHARS', defaultValue: 60000);

  /// PDF NOVA Pro products in Google Play Console (docs/BILLING.md): two auto-renewing subscriptions and one
  /// one-time (non-consumable) product. Overridable per build; they must match Play Console exactly.
  static const proMonthlyId = String.fromEnvironment('PDFNOVA_PRO_MONTHLY_ID', defaultValue: 'pdf_nova_pro_monthly');
  static const proYearlyId = String.fromEnvironment('PDFNOVA_PRO_YEARLY_ID', defaultValue: 'pdf_nova_pro_yearly');
  static const proLifetimeId = String.fromEnvironment('PDFNOVA_PRO_LIFETIME_ID', defaultValue: 'pdf_nova_pro_lifetime');

  /// Launch offer: show the Lifetime plan (it also disappears by itself when Play doesn't return that product).
  static const offerLifetime = bool.fromEnvironment('PDFNOVA_OFFER_LIFETIME', defaultValue: true);

  /// List prices in USD, shown only until Google Play returns the localized prices (e.g. before the app is on
  /// Play). Whenever Play answers, its prices replace these.
  static const listPricesUsd = {proMonthlyId: 2.99, proYearlyId: 19.99, proLifetimeId: 39.99};

  /// Free plan: cloud AI actions per day (summaries, answers, translation, study). On-device features are unlimited.
  static const freeAiActionsPerDay = 10;

  // Google's official test ad units. Release builds must supply real ids via dart-define;
  // if they don't, ads are disabled in release rather than serving test ads.
  static const _testRewarded = 'ca-app-pub-3940256099942544/5224354917';
  static const _testInterstitial = 'ca-app-pub-3940256099942544/1033173712';
  static const _testNative = 'ca-app-pub-3940256099942544/2247696110';
  static const _rewarded = String.fromEnvironment('PDFNOVA_ADMOB_REWARDED_ID');
  static const _native = String.fromEnvironment('PDFNOVA_ADMOB_NATIVE_ID');
  static const _interstitial = String.fromEnvironment('PDFNOVA_ADMOB_INTERSTITIAL_ID');

  static String? get rewardedUnitId => _rewarded.isNotEmpty ? _rewarded : (kReleaseMode ? null : _testRewarded);
  static String? get interstitialUnitId => _interstitial.isNotEmpty ? _interstitial : (kReleaseMode ? null : _testInterstitial);

  /// Native ad unit for the compact, dismissible ad panel (Free plan only). Same rule: no id in release → no panel.
  static String? get nativeUnitId => _native.isNotEmpty ? _native : (kReleaseMode ? null : _testNative);
  static bool get usingTestAds => _rewarded.isEmpty;

  static const privacyPolicyUrl = String.fromEnvironment('PDFNOVA_PRIVACY_URL', defaultValue: 'https://pdfnova.app/privacy');
  static const termsUrl = String.fromEnvironment('PDFNOVA_TERMS_URL', defaultValue: 'https://pdfnova.app/terms');
  static const supportEmail = String.fromEnvironment('PDFNOVA_SUPPORT_EMAIL', defaultValue: 'support@pdfnova.app');

  static const freeCreditsOnInstall = 3;
  /// A rewarded ad resets the free allowance to this many successful saves / exports (owner, round 8 #65).
  static const creditsPerReward = 3;

  /// Guard against memory blow-ups: files above this are refused with a clear message.
  static const maxImportBytes = 512 * 1024 * 1024;
}

/// Ad schedule (docs/ADS.md). Local defaults; a remote config can override them later.
class MonetizationConfig {
  const MonetizationConfig({
    this.interstitialEnabled = true,
    this.sessionInterstitialAfter = const Duration(seconds: 15), // first ad after ~15 s of active use (round 8 #65)
    this.firstCountInterstitialAt = 3,
    this.countInterstitialEvery = 2,
    this.minimumGapBetweenInterstitials = const Duration(seconds: 30),
    this.rewardedCooldown = const Duration(seconds: 90),
    this.rewardedEnabled = true,
    this.panelAdEnabled = true,
    this.panelAdEvery = const Duration(minutes: 3),
    this.panelAdAfterFullScreen = const Duration(seconds: 60),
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

  /// Compact ad panel (docs/ADS.md): one becomes due after [panelAdEvery] of foreground use since the last one,
  /// and waits for a calm moment on a main tab. Never within [panelAdAfterFullScreen] of an interstitial/rewarded.
  final bool panelAdEnabled;
  final Duration panelAdEvery;
  final Duration panelAdAfterFullScreen;
}

/// Centralized feature flags. A flag that is off hides/disables the entry point; nothing pretends to work.
abstract final class FeatureFlags {
  static bool get enableAi => AppConfig.aiBaseUrl.isNotEmpty || DevAiConfig.enabled; // generative features need a cloud model
  static const enableLocalPassageFinder = true; // on-device retrieval, always honest about being non-AI
  static bool get enableCloudConversion => AppConfig.aiBaseUrl.isNotEmpty;
  static const enableComparePdf = true;
  static const enableTableExtraction = true;
  static const enableSmartCleanup = false; // needs a cloud model; not shipped
  static bool get enablePremium => AppConfig.proMonthlyId.isNotEmpty || AppConfig.proYearlyId.isNotEmpty || AppConfig.proLifetimeId.isNotEmpty;
  static const enableInterstitialAds = true;
  static const enableRewardedAds = true;
  static const enableWebToPdf = true;
}

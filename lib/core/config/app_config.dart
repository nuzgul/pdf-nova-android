import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart' show MethodChannel, appFlavor;

/// Build-time configuration via --dart-define. Nothing secret lives in the APK:
/// the AI provider key stays on the PDF NOVA backend (see docs/AI_ARCHITECTURE.md).
abstract final class AppConfig {
  /// Product name in the UI (splash wordmark, semantics). Rebranding: change it here and in the launcher label.
  static const appName = 'PDF NOVA';

  /// Internal QA build (`flutter build apk --flavor qa`): Pro is unlocked so testers reach every Pro and AI screen
  /// without a Play purchase. Only the qa flavor sets [appFlavor] to 'qa' — it has its own application id and Gradle
  /// refuses to bundle it — so the production app (flavor prod) always uses the real Google Play entitlement.
  /// AI still needs the real backend: nothing is faked.
  /// `--dart-define=PDFNOVA_QA_FREE=true` builds a QA app on the Free plan, to test ads, rewards and credits.
  static const qaPro = appFlavor == 'qa' && !bool.fromEnvironment('PDFNOVA_QA_FREE');

  /// Technical diagnostics (text edit, scanner) are for QA / debug builds only (owner, round 11 item 29).
  static bool get qaDiagnostics => kDebugMode || appFlavor == 'qa';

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

  static const privacyPolicyUrl = String.fromEnvironment('PDFNOVA_PRIVACY_URL', defaultValue: 'https://pdf-nova.com/privacy');
  static const termsUrl = String.fromEnvironment('PDFNOVA_TERMS_URL', defaultValue: 'https://pdf-nova.com/terms');
  static const supportEmail = String.fromEnvironment('PDFNOVA_SUPPORT_EMAIL', defaultValue: 'support@pdf-nova.com');

  static const freeCreditsOnInstall = 3;
  /// A rewarded ad resets the free allowance to this many successful saves / exports (owner, round 8 #65).
  static const creditsPerReward = 3;

  /// Guard against memory blow-ups: files above this are refused with a clear message.
  static const maxImportBytes = 512 * 1024 * 1024;
}

/// Which ad units a build uses (docs/ADS.md):
/// - [dev]: debug and profile builds → Google's sample units; the only place a reward may be granted on the client callback.
/// - [qa]: the qa flavor's release build → the real units (server-side verification works), always in AdMob test mode:
///   AdMob serves test ads on an emulator by itself, and every QA phone registers its own test id (the SDK's MD5 of
///   ANDROID_ID) in the request configuration, so it gets real ads labelled "Test Ad" — never invalid traffic. If the
///   id cannot be read, the sample units.
/// - [production]: the prod flavor's release build → the real units only, never a sample id.
enum AdEnvironment { dev, qa, production }

/// The ad unit ids of one build.
class AdIds {
  const AdIds({
    required this.slotId,
    required this.panelId,
    required this.documentRewardedId,
    required this.aiRewardedId,
    required this.interstitialId,
    required this.ocrInterstitialId,
  });

  /// Native unit of the reserved slot (Home, Files, Tools).
  final String? slotId;

  /// Native unit of the compact panel (Settings): its own unit so AdMob reports each placement apart.
  final String? panelId;
  final String? documentRewardedId;
  final String? aiRewardedId;

  /// Interstitial at safe transitions (session and count rules).
  final String? interstitialId;

  /// Interstitial before a user-started OCR (MonetizationCoordinator.beforeOcr): its own unit, reported apart.
  final String? ocrInterstitialId;

  List<String?> get all => [slotId, panelId, documentRewardedId, aiRewardedId, interstitialId, ocrInterstitialId];
}

/// Every AdMob id in one place: widgets and providers never hold an id.
abstract final class AdConfig {
  // ADMOB_REAL_IDS ─ AdMob console, account pub-5253905403745879, hanoonlabs (format ca-app-pub-XXXXXXXXXXXXXXXX/NNNNNNNNNN). An empty id turns that
  // ad type off in qa / production (never a sample id instead). A --dart-define still overrides each unit.
  /// The AdMob app id. The manifest takes it from android/app/build.gradle.kts `realAdmobAppId` (same marker); a test
  /// keeps the two equal.
  static const appId = 'ca-app-pub-5253905403745879~1499686366'; // ADMOB_REAL_IDS app id
  static const _realSlot = String.fromEnvironment('PDFNOVA_ADMOB_NATIVE_ID', defaultValue: 'ca-app-pub-5253905403745879/4251726809'); // ADMOB_REAL_IDS native slot (PDFNOVA_ANDROID_NATIVE_MAIN)
  static const _realDocumentRewarded = String.fromEnvironment('PDFNOVA_ADMOB_REWARDED_ID', defaultValue: 'ca-app-pub-5253905403745879/8866381352'); // ADMOB_REAL_IDS rewarded: documents (item "documents" x3)
  static const _realAiRewarded = String.fromEnvironment('PDFNOVA_ADMOB_REWARDED_AI_ID', defaultValue: 'ca-app-pub-5253905403745879/5048049137'); // ADMOB_REAL_IDS rewarded: AI (item "ai_step" x1)
  static const _realInterstitial = String.fromEnvironment('PDFNOVA_ADMOB_INTERSTITIAL_ID', defaultValue: 'ca-app-pub-5253905403745879/5487032836'); // ADMOB_REAL_IDS interstitial (PDFNOVA_ANDROID_INTERSTITIAL)
  static const _realPanel = String.fromEnvironment('PDFNOVA_ADMOB_NATIVE_PANEL_ID', defaultValue: 'ca-app-pub-5253905403745879/8499086823'); // ADMOB_REAL_IDS native panel (PDFNOVA_ANDROID_NATIVE_PANEL)
  static const _realOcrInterstitial = String.fromEnvironment('PDFNOVA_ADMOB_INTERSTITIAL_OCR_ID', defaultValue: 'ca-app-pub-5253905403745879/3522218621'); // ADMOB_REAL_IDS interstitial before OCR (PDFNOVA_ANDROID_INTERSTITIAL_OCR)
  // ─ end ADMOB_REAL_IDS

  /// Google's official sample units (dev, and qa on an unregistered phone).
  static const sample = AdIds(
    slotId: 'ca-app-pub-3940256099942544/2247696110',
    panelId: 'ca-app-pub-3940256099942544/2247696110',
    documentRewardedId: 'ca-app-pub-3940256099942544/5224354917',
    aiRewardedId: 'ca-app-pub-3940256099942544/5224354917',
    interstitialId: 'ca-app-pub-3940256099942544/1033173712',
    ocrInterstitialId: 'ca-app-pub-3940256099942544/1033173712',
  );
  static const real = AdIds(
    slotId: _realSlot == '' ? null : _realSlot,
    panelId: _realPanel == '' ? null : _realPanel,
    documentRewardedId: _realDocumentRewarded == '' ? null : _realDocumentRewarded,
    aiRewardedId: _realAiRewarded == '' ? null : _realAiRewarded,
    interstitialId: _realInterstitial == '' ? null : _realInterstitial,
    ocrInterstitialId: _realOcrInterstitial == '' ? null : _realOcrInterstitial,
  );

  /// qa only, `--dart-define=PDFNOVA_QA_SAMPLE_ADS=true`: Google's sample units and the reward granted on the SDK
  /// callback (sample ads cannot be verified by the server), so the whole ad flow can be tried while the real units
  /// serve nothing (AdMob account / app not approved yet). Never in production.
  static const qaSampleAds = bool.fromEnvironment('PDFNOVA_QA_SAMPLE_ADS');

  /// AdMob test device ids (the MD5 the SDK logs), comma separated: `--dart-define=PDFNOVA_ADMOB_TEST_DEVICES=ABC…,DEF…`.
  static final testDeviceIds = const String.fromEnvironment('PDFNOVA_ADMOB_TEST_DEVICES').split(',').map((s) => s.trim()).where((s) => s.isNotEmpty).toList();

  static AdEnvironment get environment => !kReleaseMode ? AdEnvironment.dev : (appFlavor == 'qa' ? AdEnvironment.qa : AdEnvironment.production);

  /// qa only: this device receives the real units in test mode (an emulator, or a phone whose own test id is
  /// registered). Set by [resolveDevice] before the first ad request; until then the sample units.
  static bool qaTestDevice = false;

  /// qa only: this phone's own AdMob test id, registered with the SDK by [requestTestDeviceIds].
  static String? qaOwnTestId;

  /// The test ids given to the Mobile Ads SDK: the build's [testDeviceIds] plus, in a QA build, this phone's own id
  /// (QA builds are only installed by the team: each install is a test device; owner, round 9 "real ads").
  static List<String> get requestTestDeviceIds => {...testDeviceIds, ?qaOwnTestId}.toList();

  /// Reads this device's AdMob test id (qa builds only; nothing else asks).
  static Future<void> resolveDevice() async {
    if (environment != AdEnvironment.qa) return;
    try {
      final m = await const MethodChannel('pdfnova/intent').invokeMapMethod<String, Object?>('adsDevice');
      final id = m?['testId'];
      qaOwnTestId = id is String && id.length == 32 ? id : null;
      qaTestDevice = m?['emulator'] == true || qaOwnTestId != null;
    } catch (_) {
      qaTestDevice = false;
    }
  }

  /// The units for [env]. Production never returns a sample id (test/core/ad_config_test.dart).
  static AdIds idsFor(AdEnvironment env, {bool testDevice = false, AdIds realIds = real}) {
    final ids = switch (env) {
      AdEnvironment.dev => sample,
      AdEnvironment.qa => testDevice && !qaSampleAds ? realIds : sample,
      // Even a sample id passed by mistake through a --dart-define is dropped (that ad type is then off).
      AdEnvironment.production => AdIds(
        slotId: _noSample(realIds.slotId),
        panelId: _noSample(realIds.panelId),
        documentRewardedId: _noSample(realIds.documentRewardedId),
        aiRewardedId: _noSample(realIds.aiRewardedId),
        interstitialId: _noSample(realIds.interstitialId),
        ocrInterstitialId: _noSample(realIds.ocrInterstitialId),
      ),
    };
    return ids;
  }

  static String? _noSample(String? id) => isSampleId(id) ? null : id;

  static AdIds get ids => idsFor(environment, testDevice: qaTestDevice);

  /// True for Google's sample publisher id (3940256099942544).
  static bool isSampleId(String? id) => id != null && id.contains('3940256099942544');

  /// Only builds on the sample units (dev, and qa with [qaSampleAds]: no server-side verification possible) grant a
  /// reward on the SDK callback alone. Production never does.
  static bool get clientGrantAllowed => environment == AdEnvironment.dev || (environment == AdEnvironment.qa && qaSampleAds);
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
  static bool get enableCloudConversion => AppConfig.aiBaseUrl.isNotEmpty;
  static bool get enablePremium => AppConfig.proMonthlyId.isNotEmpty || AppConfig.proYearlyId.isNotEmpty || AppConfig.proLifetimeId.isNotEmpty;
}

import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'ads/ad_provider.dart';
import 'ads/consent_service.dart';
import 'ads/monetization_coordinator.dart';
import 'ads/rewards.dart';
import 'auth/account_sync.dart';
import 'auth/auth_service.dart';
import 'billing/entitlement_service.dart';
import 'cloud/cloud_client_base.dart' show KeystoreSecureStore;
import 'config/app_config.dart';
import 'credits/credit_repository.dart';
import 'database/database.dart';
import 'files/document_repository.dart';
import 'settings/app_settings.dart';

/// Overridden in bootstrap (and in tests with an in-memory DB).
final databaseProvider = Provider<PdfNovaDatabase>((ref) => throw UnimplementedError('override in bootstrap'));

final documentRepositoryProvider = Provider((ref) => DocumentRepository(ref.watch(databaseProvider)));
final creditRepositoryProvider = Provider((ref) => CreditRepository(ref.watch(databaseProvider)));
final settingsRepositoryProvider = Provider((ref) => SettingsRepository(ref.watch(databaseProvider)));

final entitlementServiceProvider = Provider((ref) {
  final s = EntitlementService(ref.watch(databaseProvider));
  ref.onDispose(s.dispose);
  return s;
});

final consentServiceProvider = Provider((ref) => ConsentService());

final adProviderProvider = Provider<AdProvider>((ref) {
  final consent = ref.watch(consentServiceProvider);
  // Pro: no ad request of any kind (interstitial, rewarded, native), whoever asks.
  return AdMobProvider(canRequestAds: () => consent.canRequestAds, isPremium: () => ref.read(isPremiumProvider));
});

/// Rewarded-ad server-side verification (docs/ads/SSV_PROTOCOL.md): Firebase ID token when signed in, else a guest token.
final rewardsApiProvider = Provider(
  (ref) => RewardsApi(idToken: ({forceRefresh = false}) => ref.read(authServiceProvider.notifier).idToken(forceRefresh: forceRefresh), store: KeystoreSecureStore()),
);

/// One rewarded-ad flow per app session (it remembers an earned ad whose server callback is still on its way).
final rewardedFlowProvider = Provider(
  (ref) => RewardedFlow(
    ads: ref.watch(adProviderProvider),
    api: ref.watch(rewardsApiProvider),
    credits: () => ref.read(creditRepositoryProvider),
    onRewardedShown: () => ref.read(monetizationCoordinatorProvider).onRewardedShown(),
  ),
);

final monetizationConfigProvider = Provider((ref) => const MonetizationConfig());

/// One coordinator for the whole app session (it keeps the session clock and what's due).
final monetizationCoordinatorProvider = Provider(
  (ref) => MonetizationCoordinator(
    ads: ref.watch(adProviderProvider),
    config: () => ref.read(monetizationConfigProvider),
    isPremium: () => ref.read(isPremiumProvider),
    firstSession: !ref.read(initialSettingsProvider).onboardingDone, // onboarding shown at this launch = first session
  ),
);

/// Initial settings are loaded in bootstrap before the first frame and injected here.
final initialSettingsProvider = Provider<AppSettings>((ref) => const AppSettings());

class SettingsController extends Notifier<AppSettings> {
  @override
  AppSettings build() => ref.watch(initialSettingsProvider);

  Future<void> update(AppSettings Function(AppSettings s) change) async {
    state = change(state);
    await ref.read(settingsRepositoryProvider).save(state);
  }
}

final settingsProvider = NotifierProvider<SettingsController, AppSettings>(SettingsController.new);

final creditsProvider = StreamProvider<CreditSnapshot>((ref) => ref.watch(creditRepositoryProvider).watch());

/// This device's Google Play entitlement: Pro (and which product grants it) or Free, as [EntitlementService] reads
/// its cache (Play-confirmed, within the offline grace; never a local flag).
final entitlementProvider = StreamProvider<Entitlement>((ref) => ref.watch(entitlementServiceProvider).watch());

/// THE Pro gate: every Pro feature reads this and nothing else (interstitials, ad slots, rewarded unlocks, operation
/// credits, the two-ad AI unlock, Ask PDF / AI Study, Pro templates, My designs). false while loading. Sources, all
/// verified outside the app's own storage: the QA flavor (a separate application id Gradle refuses to bundle), the
/// Google Play purchase on this device, or the backend's Play check for the signed-in account ([accountProProvider]).
final isPremiumProvider = Provider<bool>((ref) => AppConfig.qaPro || (ref.watch(entitlementProvider).value?.isPremium ?? false) || ref.watch(accountProProvider));

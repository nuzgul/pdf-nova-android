import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'ads/ad_provider.dart';
import 'ads/consent_service.dart';
import 'ads/monetization_coordinator.dart';
import 'auth/account_sync.dart';
import 'billing/ai_quota.dart';
import 'billing/entitlement_service.dart';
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
  return AdMobProvider(canRequestAds: () => consent.canRequestAds);
});

final monetizationConfigProvider = Provider((ref) => const MonetizationConfig());

/// One coordinator for the whole app session (it keeps the session clock and what's due).
final monetizationCoordinatorProvider = Provider(
  (ref) => MonetizationCoordinator(ads: ref.watch(adProviderProvider), config: () => ref.read(monetizationConfigProvider), isPremium: () => ref.read(isPremiumProvider)),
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

/// The central Premium entitlement: Pro (and which product grants it) or Free. Everything gated by Pro reads this
/// (through [isPremiumProvider]): interstitials, rewarded unlocks, operation credits, the daily AI allowance.
final entitlementProvider = StreamProvider<Entitlement>((ref) => ref.watch(entitlementServiceProvider).watch());

final premiumProvider = StreamProvider<bool>((ref) => ref.watch(entitlementServiceProvider).watchPremium());

final aiQuotaProvider = Provider((ref) => AiQuota(ref.watch(databaseProvider)));

/// Convenience: premium state resolved synchronously (false while loading). Local Play entitlement first; the optional
/// account adds Pro only when the backend verified a purchase for it ([accountProProvider]).
final isPremiumProvider = Provider<bool>((ref) => AppConfig.qaPro || (ref.watch(premiumProvider).value ?? false) || ref.watch(accountProProvider));

import '../config/app_config.dart';
import '../credits/credit_repository.dart';

/// Decides whether an interstitial may be shown at a natural break (after a successful, already-saved export).
/// Default config = exactly one lifetime interstitial after the first export; never for Premium.
bool shouldShowInterstitial({
  required MonetizationConfig config,
  required CreditSnapshot credits,
  required bool premium,
  required int shownThisSession,
  required DateTime now,
}) {
  if (premium || !config.interstitialEnabled) return false;
  if (shownThisSession >= config.maximumInterstitialsPerSession) return false;
  if (!credits.hasSeenInitialInterstitial) {
    return config.initialInterstitialEnabled && credits.lifetimeExports >= 1;
  }
  final last = credits.lastInterstitialAt;
  if (last != null && now.difference(last).inMinutes < config.minimumMinutesBetweenInterstitials) return false;
  return credits.exportsSinceInterstitial >= config.minimumExportsBetweenInterstitials;
}

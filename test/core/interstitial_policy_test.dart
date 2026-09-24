import 'package:flutter_test/flutter_test.dart';
import 'package:paperly/core/ads/interstitial_policy.dart';
import 'package:paperly/core/config/app_config.dart';
import 'package:paperly/core/credits/credit_repository.dart';

CreditSnapshot snap({int exports = 1, bool seen = false, int since = 1, DateTime? last}) =>
    CreditSnapshot(credits: 2, lifetimeExports: exports, hasSeenInitialInterstitial: seen, exportsSinceInterstitial: since, lastInterstitialAt: last);

void main() {
  const cfg = MonetizationConfig();
  final now = DateTime(2026, 9, 24, 12);

  test('shows once after the first successful export', () {
    expect(shouldShowInterstitial(config: cfg, credits: snap(), premium: false, shownThisSession: 0, now: now), isTrue);
  });

  test('never before any export, never for premium, never twice by default', () {
    expect(shouldShowInterstitial(config: cfg, credits: snap(exports: 0), premium: false, shownThisSession: 0, now: now), isFalse);
    expect(shouldShowInterstitial(config: cfg, credits: snap(), premium: true, shownThisSession: 0, now: now), isFalse);
    expect(shouldShowInterstitial(config: cfg, credits: snap(exports: 40, seen: true, since: 39), premium: false, shownThisSession: 0, now: now), isFalse);
  });

  test('session cap and time spacing apply when more interstitials are configured', () {
    const loose = MonetizationConfig(minimumExportsBetweenInterstitials: 3, maximumInterstitialsPerSession: 2, minimumMinutesBetweenInterstitials: 30);
    expect(
      shouldShowInterstitial(
        config: loose,
        credits: snap(exports: 9, seen: true, since: 3, last: now.subtract(const Duration(hours: 1))),
        premium: false,
        shownThisSession: 0,
        now: now,
      ),
      isTrue,
    );
    expect(
      shouldShowInterstitial(
        config: loose,
        credits: snap(exports: 9, seen: true, since: 3, last: now.subtract(const Duration(minutes: 5))),
        premium: false,
        shownThisSession: 0,
        now: now,
      ),
      isFalse,
    );
    expect(shouldShowInterstitial(config: loose, credits: snap(exports: 9, seen: true, since: 3), premium: false, shownThisSession: 2, now: now), isFalse);
  });
}

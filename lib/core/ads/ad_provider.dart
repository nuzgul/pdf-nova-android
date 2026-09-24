import 'dart:async';

import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:uuid/uuid.dart';

import '../config/app_config.dart';

sealed class RewardOutcome {
  const RewardOutcome();
}

/// The SDK's onUserEarnedReward fired. [token] is unique per ad impression → idempotent grant.
class RewardEarned extends RewardOutcome {
  const RewardEarned(this.token);
  final String token;
}

/// Ad shown but closed before the reward callback.
class RewardDismissed extends RewardOutcome {
  const RewardDismissed();
}

/// No fill, network error, not configured, or consent does not allow requests.
class RewardUnavailable extends RewardOutcome {
  const RewardUnavailable(this.reason);
  final String reason;
}

/// Another ad is already loading/showing.
class RewardBusy extends RewardOutcome {
  const RewardBusy();
}

abstract class AdProvider {
  /// Loads (if needed) and shows a rewarded ad. Completes when the ad is dismissed or fails.
  Future<RewardOutcome> showRewarded();

  /// Shows an interstitial at a natural break. Returns true if one was actually shown.
  Future<bool> showInterstitial();

  /// Warm the cache without showing; safe to ignore failures.
  Future<void> preload() async {}
}

/// Google Mobile Ads implementation. Test unit ids in debug (AppConfig), never production ids in dev.
class AdMobProvider implements AdProvider {
  AdMobProvider({required this.canRequestAds});

  /// From the UMP consent flow; false → never request.
  final bool Function() canRequestAds;

  final _uuid = const Uuid();
  bool _busy = false;
  RewardedAd? _cachedRewarded;

  Future<RewardedAd?> _loadRewarded() {
    final id = AppConfig.rewardedUnitId;
    if (id == null) return Future.value(null);
    final c = Completer<RewardedAd?>();
    RewardedAd.load(
      adUnitId: id,
      request: const AdRequest(), // no keywords / content URLs: document content never reaches ad networks
      rewardedAdLoadCallback: RewardedAdLoadCallback(
        onAdLoaded: (ad) => c.complete(ad),
        onAdFailedToLoad: (_) => c.complete(null),
      ),
    );
    return c.future.timeout(const Duration(seconds: 20), onTimeout: () => null);
  }

  @override
  Future<void> preload() async {
    if (_busy || _cachedRewarded != null || !canRequestAds()) return;
    _cachedRewarded = await _loadRewarded();
  }

  @override
  Future<RewardOutcome> showRewarded() async {
    if (_busy) return const RewardBusy();
    if (!canRequestAds()) return const RewardUnavailable('consent');
    if (AppConfig.rewardedUnitId == null) return const RewardUnavailable('not_configured');
    _busy = true;
    try {
      final ad = _cachedRewarded ?? await _loadRewarded();
      _cachedRewarded = null;
      if (ad == null) return const RewardUnavailable('no_fill');

      final done = Completer<RewardOutcome>();
      final token = _uuid.v4(); // one token per impression
      var earned = false; // guards duplicate onUserEarnedReward callbacks
      ad.fullScreenContentCallback = FullScreenContentCallback(
        onAdDismissedFullScreenContent: (a) {
          a.dispose();
          if (!done.isCompleted) done.complete(earned ? RewardEarned(token) : const RewardDismissed());
        },
        onAdFailedToShowFullScreenContent: (a, _) {
          a.dispose();
          if (!done.isCompleted) done.complete(const RewardUnavailable('show_failed'));
        },
      );
      await ad.show(onUserEarnedReward: (_, _) => earned = true);
      return await done.future;
    } finally {
      _busy = false;
    }
  }

  @override
  Future<bool> showInterstitial() async {
    final id = AppConfig.interstitialUnitId;
    if (_busy || id == null || !canRequestAds()) return false;
    _busy = true;
    try {
      final c = Completer<InterstitialAd?>();
      InterstitialAd.load(
        adUnitId: id,
        request: const AdRequest(),
        adLoadCallback: InterstitialAdLoadCallback(onAdLoaded: c.complete, onAdFailedToLoad: (_) => c.complete(null)),
      );
      final ad = await c.future.timeout(const Duration(seconds: 10), onTimeout: () => null);
      if (ad == null) return false;
      final closed = Completer<bool>();
      ad.fullScreenContentCallback = FullScreenContentCallback(
        onAdDismissedFullScreenContent: (a) {
          a.dispose();
          if (!closed.isCompleted) closed.complete(true);
        },
        onAdFailedToShowFullScreenContent: (a, _) {
          a.dispose();
          if (!closed.isCompleted) closed.complete(false);
        },
      );
      await ad.show();
      return await closed.future;
    } finally {
      _busy = false;
    }
  }
}

/// Deterministic fake for unit/widget tests and design previews only. Never wired in production builds.
class TestAdProvider implements AdProvider {
  TestAdProvider({this.next = const RewardEarned('test')});
  RewardOutcome next;
  int rewardedShows = 0;
  int interstitialShows = 0;

  @override
  Future<RewardOutcome> showRewarded() async {
    rewardedShows++;
    final n = next;
    if (n is RewardEarned) return RewardEarned('${n.token}-$rewardedShows');
    return n;
  }

  @override
  Future<bool> showInterstitial() async {
    interstitialShows++;
    return true;
  }

  @override
  Future<void> preload() async {}
}

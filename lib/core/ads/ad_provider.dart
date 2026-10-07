import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:uuid/uuid.dart';

import '../config/app_config.dart';
import 'monetization_coordinator.dart' show adsLog;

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

/// A loaded native ad for the reserved ad slot: Google's own ad view (its "Ad" label, AdChoices) and how to free it.
class SlotAd {
  const SlotAd(this.view, this.dispose);
  final Widget view;
  final void Function() dispose;
}

abstract class AdProvider {
  /// Loads (if needed) and shows a rewarded ad. Completes when the ad is dismissed or fails.
  Future<RewardOutcome> showRewarded();

  /// Shows an already-loaded interstitial. Returns true if one was actually shown; never waits on the network
  /// (callers are at a transition the user is waiting on).
  Future<bool> showInterstitial();

  /// Warm the rewarded and interstitial caches without showing; safe to ignore failures.
  Future<void> preload() async {}

  /// Loads one native ad for the reserved ad slot (Home, Files, Tools); null = none to show (no fill, consent,
  /// no unit id), and the slot then takes no space.
  Future<SlotAd?> loadSlotAd(NativeTemplateStyle style);
}

/// Google Mobile Ads implementation. Test unit ids in debug (AppConfig), never production ids in dev.
class AdMobProvider implements AdProvider {
  AdMobProvider({required this.canRequestAds});

  /// From the UMP consent flow; false → never request.
  final bool Function() canRequestAds;

  final _uuid = const Uuid();
  bool _busy = false;
  RewardedAd? _cachedRewarded;
  InterstitialAd? _cachedInterstitial;
  bool _loadingInterstitial = false;

  Future<RewardedAd?> _loadRewarded() {
    final id = AppConfig.rewardedUnitId;
    if (id == null) return Future.value(null);
    final c = Completer<RewardedAd?>();
    RewardedAd.load(
      adUnitId: id,
      request: const AdRequest(), // no keywords / content URLs: document content never reaches ad networks
      rewardedAdLoadCallback: RewardedAdLoadCallback(
        onAdLoaded: (ad) {
          adsLog('rewarded loaded');
          c.complete(ad);
        },
        onAdFailedToLoad: (e) {
          adsLog('rewarded failed to load (code ${e.code})');
          c.complete(null);
        },
      ),
    );
    return c.future.timeout(const Duration(seconds: 20), onTimeout: () => null);
  }

  Future<void> _loadInterstitial() async {
    final id = AppConfig.interstitialUnitId;
    if (id == null || _cachedInterstitial != null || _loadingInterstitial || !canRequestAds()) return;
    _loadingInterstitial = true;
    final c = Completer<InterstitialAd?>();
    InterstitialAd.load(
      adUnitId: id,
      request: const AdRequest(), // no keywords / content URLs: document content never reaches ad networks
      adLoadCallback: InterstitialAdLoadCallback(
        onAdLoaded: (ad) {
          adsLog('interstitial loaded');
          c.complete(ad);
        },
        onAdFailedToLoad: (e) {
          adsLog('interstitial failed to load (code ${e.code})');
          c.complete(null);
        },
      ),
    );
    _cachedInterstitial = await c.future.timeout(const Duration(seconds: 30), onTimeout: () => null);
    _loadingInterstitial = false;
  }

  @override
  Future<void> preload() async {
    if (!canRequestAds()) {
      adsLog('preload skipped (consent does not allow ad requests)');
      return;
    }
    await Future.wait([_loadInterstitial(), if (!_busy && _cachedRewarded == null) _loadRewarded().then((ad) => _cachedRewarded ??= ad)]);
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
  Future<SlotAd?> loadSlotAd(NativeTemplateStyle style) {
    final id = AppConfig.nativeUnitId;
    if (id == null || !canRequestAds()) return Future.value(null);
    final c = Completer<SlotAd?>();
    NativeAd(
      adUnitId: id,
      request: const AdRequest(), // no keywords / content URLs: document content never reaches ad networks
      nativeAdOptions: NativeAdOptions(adChoicesPlacement: AdChoicesPlacement.topRightCorner),
      nativeTemplateStyle: style,
      listener: NativeAdListener(
        onAdLoaded: (ad) {
          adsLog('slot ad loaded');
          c.complete(SlotAd(AdWidget(ad: ad as NativeAd), ad.dispose));
        },
        onAdFailedToLoad: (ad, e) {
          adsLog('slot ad failed to load (code ${e.code})');
          ad.dispose();
          c.complete(null);
        },
      ),
    ).load();
    return c.future;
  }

  @override
  Future<bool> showInterstitial() async {
    final ad = _cachedInterstitial;
    if (_busy || ad == null || !canRequestAds()) return false;
    _cachedInterstitial = null;
    _busy = true;
    try {
      final closed = Completer<bool>();
      ad.fullScreenContentCallback = FullScreenContentCallback(
        onAdDismissedFullScreenContent: (a) {
          a.dispose();
          if (!closed.isCompleted) closed.complete(true);
        },
        onAdFailedToShowFullScreenContent: (a, e) {
          adsLog('interstitial failed to show (code ${e.code})');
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
  TestAdProvider({this.next = const RewardEarned('test'), this.interstitialLoaded = true, this.slotFill = false});
  RewardOutcome next;
  bool interstitialLoaded; // false = "no ad cached yet"
  bool slotFill; // true = the ad slot gets a plain test view (no platform view in widget tests)
  int slotLoads = 0;
  int rewardedShows = 0;
  int interstitialShows = 0;
  int preloads = 0;

  @override
  Future<RewardOutcome> showRewarded() async {
    rewardedShows++;
    final n = next;
    if (n is RewardEarned) return RewardEarned('${n.token}-$rewardedShows');
    return n;
  }

  @override
  Future<bool> showInterstitial() async {
    if (!interstitialLoaded) return false;
    interstitialShows++;
    return true;
  }

  @override
  Future<void> preload() async => preloads++;

  @override
  Future<SlotAd?> loadSlotAd(NativeTemplateStyle style) async {
    slotLoads++;
    return slotFill ? SlotAd(const SizedBox.expand(key: Key('test-slot-ad')), () {}) : null;
  }
}

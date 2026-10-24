import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:uuid/uuid.dart';

import '../analytics/analytics.dart';
import '../config/app_config.dart';
import 'monetization_coordinator.dart' show adsLog;
import 'rewards.dart' show RewardKind;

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

/// Server-side verification values set on a rewarded ad before it is shown (docs/ads/SSV_PROTOCOL.md).
typedef SsvOptions = ({String userId, String customData});

abstract class AdProvider {
  /// Loads (if needed) and shows the rewarded ad of [kind]. [ssv]: the intent's userId / nonce, set before show().
  /// Completes when the ad is dismissed or fails.
  Future<RewardOutcome> showRewarded({RewardKind kind = RewardKind.documents, SsvOptions? ssv});

  /// Loads the rewarded ad of [kind] ahead of time, when the user approaches a gated action (last free operation
  /// used, AI gate opened). Safe to ignore failures.
  Future<void> preloadRewarded(RewardKind kind) async {}

  /// Shows an already-loaded interstitial ([ocr]: the one before an OCR, its own unit). Returns true if one was
  /// actually shown; never waits on the network (callers are at a transition the user is waiting on).
  Future<bool> showInterstitial({bool ocr = false});

  /// Warm the interstitial cache without showing; safe to ignore failures.
  Future<void> preload() async {}

  /// Loads one native ad for the reserved ad slot (Home, Files, Tools) or the compact panel; null = none to show
  /// (no fill, consent, no unit id, Pro), and the slot then takes no space.
  Future<SlotAd?> loadSlotAd(NativeTemplateStyle style, {bool panel = false});
}

/// Google Mobile Ads implementation. Every unit id comes from [AdConfig.ids] (sample units in dev builds).
/// Pro ([isPremium]) or no consent ([canRequestAds]) = no ad request at all, whatever the caller asks.
class AdMobProvider implements AdProvider {
  AdMobProvider({required this.canRequestAds, bool Function()? isPremium, AdIds Function()? ids}) : isPremium = isPremium ?? (() => false), _ids = ids ?? (() => AdConfig.ids);

  /// From the UMP consent flow; false → never request.
  final bool Function() canRequestAds;
  final bool Function() isPremium;
  final AdIds Function() _ids;

  final _uuid = const Uuid();
  bool _busy = false;
  final _rewarded = <RewardKind, Future<RewardedAd?>>{}; // loaded or loading, one per kind
  final _rewardedAt = <RewardKind, DateTime>{};
  final _rewardedError = <RewardKind, int>{}; // last load error code (2 = network: Google's ad servers unreachable)
  // Interstitials by unit id (transitions and OCR have their own units; equal ids share one ad).
  final _interstitials = <String, ({InterstitialAd ad, DateTime at})>{};
  final _loadingInterstitials = <String>{};
  final _interstitialRetryAt = <String, DateTime>{};

  /// Google: a loaded ad expires after an hour (it then fails to show); an older one is dropped and loaded again.
  static const _adTtl = Duration(minutes: 55);

  /// Ads may be requested: Free plan and consent allows it.
  bool get _mayRequest => !isPremium() && canRequestAds();

  String? _rewardedId(RewardKind kind) => switch (kind) {
    RewardKind.documents => _ids().documentRewardedId,
    RewardKind.ai => _ids().aiRewardedId,
  };

  Future<RewardedAd?> _loadRewarded(RewardKind kind) {
    final id = _rewardedId(kind);
    if (id == null || !_mayRequest) return Future.value(null);
    final c = Completer<RewardedAd?>();
    Analytics.log(AnalyticsEvent.adRequest);
    RewardedAd.load(
      adUnitId: id,
      request: const AdRequest(), // no keywords / content URLs: document content never reaches ad networks
      rewardedAdLoadCallback: RewardedAdLoadCallback(
        onAdLoaded: (ad) {
          adsLog('rewarded (${kind.name}) loaded');
          Analytics.log(AnalyticsEvent.adLoaded);
          c.complete(ad);
        },
        onAdFailedToLoad: (e) {
          adsLog('rewarded (${kind.name}) failed to load (code ${e.code})');
          Analytics.log(AnalyticsEvent.adFailed);
          _rewardedError[kind] = e.code;
          c.complete(null);
        },
      ),
    );
    return c.future.timeout(
      const Duration(seconds: 20),
      onTimeout: () {
        c.future.then((late) => late?.dispose()); // loaded after we gave up: never shown, freed
        return null;
      },
    );
  }

  /// The cached (or loading) rewarded ad of [kind]; a failed load is forgotten so a later call asks again, and an
  /// ad older than [_adTtl] is replaced.
  Future<RewardedAd?> _rewardedFor(RewardKind kind) {
    final at = _rewardedAt[kind];
    if (at != null && DateTime.now().difference(at) > _adTtl) {
      _rewarded.remove(kind)?.then((old) => old?.dispose());
      _rewardedAt.remove(kind);
    }
    return _rewarded[kind] ??= _loadRewarded(kind).then((ad) {
      if (ad == null) {
        _rewarded.remove(kind);
      } else {
        _rewardedAt[kind] = DateTime.now();
      }
      return ad;
    });
  }

  @override
  Future<void> preloadRewarded(RewardKind kind) async {
    if (!_mayRequest || _rewardedId(kind) == null) return;
    await _rewardedFor(kind);
  }

  String? _interstitialId({required bool ocr}) => ocr ? (_ids().ocrInterstitialId ?? _ids().interstitialId) : _ids().interstitialId;

  Future<void> _loadInterstitial(String? id) async {
    if (id == null || _interstitials.containsKey(id) || _loadingInterstitials.contains(id) || !_mayRequest) return;
    if (_interstitialRetryAt[id]?.isAfter(DateTime.now()) ?? false) return; // a load just failed: not again at every transition
    _loadingInterstitials.add(id);
    final c = Completer<InterstitialAd?>();
    Analytics.log(AnalyticsEvent.adRequest);
    InterstitialAd.load(
      adUnitId: id,
      request: const AdRequest(), // no keywords / content URLs: document content never reaches ad networks
      adLoadCallback: InterstitialAdLoadCallback(
        onAdLoaded: (ad) {
          adsLog('interstitial loaded');
          Analytics.log(AnalyticsEvent.adLoaded);
          c.complete(ad);
        },
        onAdFailedToLoad: (e) {
          adsLog('interstitial failed to load (code ${e.code})');
          Analytics.log(AnalyticsEvent.adFailed);
          c.complete(null);
        },
      ),
    );
    final ad = await c.future.timeout(
      const Duration(seconds: 30),
      onTimeout: () {
        c.future.then((late) => late?.dispose()); // loaded after we gave up: never shown, freed
        return null;
      },
    );
    if (ad != null) {
      _interstitials[id] = (ad: ad, at: DateTime.now());
      _interstitialRetryAt.remove(id);
    } else {
      _interstitialRetryAt[id] = DateTime.now().add(const Duration(minutes: 1));
    }
    _loadingInterstitials.remove(id);
  }

  @override
  Future<void> preload() async {
    if (!_mayRequest) {
      adsLog('preload skipped (Pro, or consent does not allow ad requests)');
      return;
    }
    for (final id in {_interstitialId(ocr: false), _interstitialId(ocr: true)}) {
      await _loadInterstitial(id);
    }
  }

  @override
  Future<RewardOutcome> showRewarded({RewardKind kind = RewardKind.documents, SsvOptions? ssv}) async {
    if (_busy) return const RewardBusy();
    if (isPremium()) return const RewardUnavailable('premium');
    if (!canRequestAds()) return const RewardUnavailable('consent');
    if (_rewardedId(kind) == null) return const RewardUnavailable('not_configured');
    _busy = true;
    try {
      final ad = await _rewardedFor(kind);
      _rewarded.remove(kind); // one show per loaded ad
      _rewardedAt.remove(kind);
      // Network error = the device cannot reach Google's ad servers (typically a DNS / hosts ad blocker; truly offline
      // never gets here, the reward intent needs the server first). Anything else: AdMob had nothing to serve.
      if (ad == null) return RewardUnavailable(_rewardedError.remove(kind) == 2 ? 'network' : 'no_fill');
      if (ssv != null) await ad.setServerSideOptions(ServerSideVerificationOptions(userId: ssv.userId, customData: ssv.customData));

      final done = Completer<RewardOutcome>();
      final token = _uuid.v4(); // one token per impression
      var earned = false; // guards duplicate onUserEarnedReward callbacks
      ad.fullScreenContentCallback = FullScreenContentCallback(
        onAdImpression: (_) => Analytics.log(AnalyticsEvent.adImpression),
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
  Future<SlotAd?> loadSlotAd(NativeTemplateStyle style, {bool panel = false}) {
    final id = panel ? (_ids().panelId ?? _ids().slotId) : _ids().slotId;
    if (id == null || !_mayRequest) return Future.value(null);
    final c = Completer<SlotAd?>();
    Analytics.log(AnalyticsEvent.adRequest);
    NativeAd(
      adUnitId: id,
      request: const AdRequest(), // no keywords / content URLs: document content never reaches ad networks
      nativeAdOptions: NativeAdOptions(adChoicesPlacement: AdChoicesPlacement.topRightCorner),
      nativeTemplateStyle: style,
      listener: NativeAdListener(
        onAdLoaded: (ad) {
          adsLog('slot ad loaded');
          Analytics.log(AnalyticsEvent.adLoaded);
          c.complete(SlotAd(AdWidget(ad: ad as NativeAd), ad.dispose));
        },
        onAdImpression: (_) => Analytics.log(AnalyticsEvent.adImpression),
        onAdFailedToLoad: (ad, e) {
          adsLog('slot ad failed to load (code ${e.code})');
          Analytics.log(AnalyticsEvent.adFailed);
          ad.dispose();
          c.complete(null);
        },
      ),
    ).load();
    return c.future;
  }

  @override
  Future<bool> showInterstitial({bool ocr = false}) async {
    final id = _interstitialId(ocr: ocr);
    final cached = id == null ? null : _interstitials[id];
    if (_busy || cached == null || !_mayRequest) return false;
    _interstitials.remove(id);
    final ad = cached.ad;
    if (DateTime.now().difference(cached.at) > _adTtl) {
      ad.dispose(); // expired: the caller preloads a fresh one
      return false;
    }
    _busy = true;
    try {
      final closed = Completer<bool>();
      ad.fullScreenContentCallback = FullScreenContentCallback(
        onAdImpression: (_) => Analytics.log(AnalyticsEvent.adImpression),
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
  int ocrInterstitialShows = 0;
  int panelLoads = 0;
  int preloads = 0;
  final rewardedPreloads = <RewardKind>[];
  RewardKind? lastKind;
  SsvOptions? lastSsv;

  @override
  Future<RewardOutcome> showRewarded({RewardKind kind = RewardKind.documents, SsvOptions? ssv}) async {
    rewardedShows++;
    lastKind = kind;
    lastSsv = ssv;
    final n = next;
    if (n is RewardEarned) return RewardEarned('${n.token}-$rewardedShows');
    return n;
  }

  @override
  Future<bool> showInterstitial({bool ocr = false}) async {
    if (!interstitialLoaded) return false;
    interstitialShows++;
    if (ocr) ocrInterstitialShows++;
    return true;
  }

  @override
  Future<void> preload() async => preloads++;

  @override
  Future<void> preloadRewarded(RewardKind kind) async => rewardedPreloads.add(kind);

  @override
  Future<SlotAd?> loadSlotAd(NativeTemplateStyle style, {bool panel = false}) async {
    slotLoads++;
    if (panel) panelLoads++;
    return slotFill ? SlotAd(const SizedBox.expand(key: Key('test-slot-ad')), () {}) : null;
  }
}

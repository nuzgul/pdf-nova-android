import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart' show AppLifecycleState;

import '../config/app_config.dart';
import 'ad_provider.dart';

/// Debug-only ad logs. Release builds print nothing (and never include document data in any case).
void adsLog(String message) {
  if (kDebugMode) debugPrint('[ads] $message');
}

/// 3rd, 5th, 7th, … successful modification (with the default config).
bool countRuleDue(int count, MonetizationConfig c) => count >= c.firstCountInterstitialAt && (count - c.firstCountInterstitialAt) % c.countInterstitialEvery == 0;

/// The single place that decides whether an interstitial may appear (docs/ADS.md):
///
/// - **Session rule:** once the app has been in the foreground for [MonetizationConfig.sessionInterstitialAfter]
///   (15 s of active use), one interstitial becomes due; it's shown at the next safe transition, at most once per session.
/// - **Count rule:** after the 3rd, 5th, 7th… successful modification (a tool saved a new document and the
///   database committed it), one interstitial becomes due for the next safe transition.
/// - Never for Premium users or when interstitials are disabled; never within
///   [MonetizationConfig.rewardedCooldown] of a rewarded ad or [MonetizationConfig.minimumGapBetweenInterstitials]
///   of another interstitial (a due ad waits for a later transition instead of being lost).
/// - Never in the user's first session ([firstSession]: onboarding was shown at this launch): a new user sees the app
///   before any full-screen ad (audit 2026-11-05, AdMob "disruptive ads" policy). Panel and rewarded ads unaffected.
/// - Only at *safe transitions* (a finished tool's success screen being left, switching main tabs), never while
///   something is processing. Only preloaded ads are shown, so a transition never waits on the network.
class MonetizationCoordinator {
  MonetizationCoordinator({required this.ads, required this.config, required this.isPremium, this.firstSession = false, DateTime Function()? now})
    : _now = now ?? DateTime.now {
    _resumedAt = _now();
  }

  final AdProvider ads;
  final MonetizationConfig Function() config;
  final bool Function() isPremium;
  final bool firstSession;
  final DateTime Function() _now;

  Duration _activeBefore = Duration.zero; // foreground time accumulated before the current resume
  DateTime? _resumedAt; // null while in the background
  bool _sessionAdDone = false;
  bool _countAdDue = false;
  DateTime? _lastInterstitial, _lastRewarded;
  bool _showing = false;
  Duration _panelAt = Duration.zero; // foreground time when the last compact panel ad was shown

  /// Foreground time in this session.
  Duration get activeTime => _activeBefore + (_resumedAt == null ? Duration.zero : _now().difference(_resumedAt!));

  bool get sessionAdDue => !_sessionAdDone && activeTime >= config().sessionInterstitialAfter;
  bool get countAdDue => _countAdDue;

  void onLifecycle(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _resumedAt ??= _now();
    } else if (state == AppLifecycleState.paused || state == AppLifecycleState.hidden || state == AppLifecycleState.detached) {
      if (_resumedAt != null) _activeBefore += _now().difference(_resumedAt!);
      _resumedAt = null;
    }
  }

  /// When the last interstitial was shown (null = none this session). A tool compares it with the value it saw on
  /// opening to know whether this action already had its ad (e.g. before a long OCR).
  DateTime? get lastInterstitialAt => _lastInterstitial;

  /// A tool saved a new document and the database committed it. [lifetimeCount] = successful modifications so far.
  /// [adShownForIt]: an interstitial was already shown for this action (audit 2026-11-18: one ad per action, so an
  /// OCR over 30 s is not followed by a second ad on "Done").
  void onModificationCommitted(int lifetimeCount, {bool adShownForIt = false}) {
    if (isPremium()) return;
    if (adShownForIt) {
      adsLog('modification #$lifetimeCount → already had its interstitial');
    } else if (countRuleDue(lifetimeCount, config())) {
      _countAdDue = true;
      adsLog('modification #$lifetimeCount → interstitial due at the next safe transition');
    } else {
      adsLog('modification #$lifetimeCount → no interstitial for this one');
    }
  }

  /// A rewarded ad was shown (whatever the outcome): no interstitial right after it.
  void onRewardedShown() {
    _lastRewarded = _now();
    adsLog('rewarded shown → interstitials paused for ${config().rewardedCooldown.inSeconds}s');
  }

  /// Why an interstitial can't be shown now, or null when one may be.
  String? blockedReason() {
    final c = config();
    final now = _now();
    if (isPremium()) return 'premium';
    if (!c.interstitialEnabled) return 'disabled by config';
    if (firstSession) return 'first session';
    if (_showing) return 'another ad is showing';
    if (!_countAdDue && !sessionAdDue) return 'nothing due (active ${activeTime.inSeconds}s)';
    if (_lastRewarded != null && now.difference(_lastRewarded!) < c.rewardedCooldown) return 'rewarded cooldown';
    if (_lastInterstitial != null && now.difference(_lastInterstitial!) < c.minimumGapBetweenInterstitials) return 'too soon after the last interstitial';
    return null;
  }

  /// Why the compact panel ad can't appear now, or null when it may. [calm]: the caller's own check that the user
  /// is on a main tab with nothing on top (no tool, sheet, dialog, picker or purchase) and hasn't touched the
  /// screen for a moment. A due panel that isn't calm yet stays due.
  String? panelBlockedReason({required bool calm}) {
    final c = config();
    final now = _now();
    if (isPremium()) return 'premium';
    if (!c.panelAdEnabled) return 'disabled by config';
    if (_resumedAt == null) return 'in the background';
    if (activeTime - _panelAt < c.panelAdEvery) return 'not due (${(activeTime - _panelAt).inSeconds}s of ${c.panelAdEvery.inSeconds}s)';
    if (_showing) return 'a full-screen ad is showing';
    for (final t in [_lastInterstitial, _lastRewarded]) {
      if (t != null && now.difference(t) < c.panelAdAfterFullScreen) return 'just after a full-screen ad';
    }
    if (!calm) return 'waiting for a calm moment';
    return null;
  }

  /// The panel ad appeared: the next one is due [MonetizationConfig.panelAdEvery] of foreground use from now.
  void onPanelShown() {
    _panelAt = activeTime;
    adsLog('panel ad shown; next one after ${config().panelAdEvery.inMinutes} min of use');
  }

  /// No panel ad could be loaded (no fill, offline): try again after a minute of use, not on every check.
  void onPanelUnavailable() {
    _panelAt = activeTime - config().panelAdEvery + const Duration(minutes: 1);
    adsLog('panel ad unavailable; next try after 1 min of use');
  }

  /// Runs [flow] (Play's review sheet) with ads held: a due interstitial waits for the next safe transition after it.
  /// Skipped while an ad is on screen.
  Future<void> withAdsHeld(Future<void> Function() flow) async {
    if (_showing) return;
    _showing = true;
    try {
      await flow();
    } finally {
      _showing = false;
    }
  }

  /// Called at a safe transition ([where] is for logs). Shows a preloaded interstitial if one is due and allowed.
  Future<bool> atSafeTransition(String where) async {
    final blocked = blockedReason();
    if (blocked != null) {
      if (isPremium()) _countAdDue = false; // premium mid-session: forget anything that was due
      adsLog('$where: no interstitial ($blocked)');
      return false;
    }
    final reason = _countAdDue ? 'count rule' : 'session rule';
    _showing = true;
    try {
      final shown = await ads.showInterstitial();
      if (!shown) {
        adsLog('$where: $reason due but no ad loaded yet — kept for the next transition, preloading');
        ads.preload().ignore();
        return false;
      }
      _lastInterstitial = _now();
      _countAdDue = false;
      _sessionAdDone = true; // any interstitial satisfies the once-per-session rule
      adsLog('$where: interstitial shown ($reason)');
      ads.preload().ignore();
      return true;
    } finally {
      _showing = false;
    }
  }

  /// The user started an OCR (owner 2026-10-15: an OCR run shows an interstitial first). No "due" rule; Premium, the
  /// config switch, the first session, an ad already on screen, a rewarded ad just watched or another interstitial
  /// within [MonetizationConfig.minimumGapBetweenInterstitials] skip it (audit 2026-11-05: no back-to-back ads on
  /// repeated OCRs). Never waits on the network: no preloaded ad → the OCR starts at once. Counts as this session's
  /// interstitial.
  Future<bool> beforeOcr(String where) async {
    final c = config();
    final String? blocked = isPremium()
        ? 'premium'
        : !c.interstitialEnabled
        ? 'disabled by config'
        : firstSession
        ? 'first session'
        : _lastInterstitial != null && _now().difference(_lastInterstitial!) < c.minimumGapBetweenInterstitials
        ? 'too soon after the last interstitial'
        : _showing
        ? 'another ad is showing'
        : _lastRewarded != null && _now().difference(_lastRewarded!) < c.rewardedCooldown
        ? 'rewarded cooldown'
        : null;
    if (blocked != null) {
      adsLog('$where: no OCR interstitial ($blocked)');
      return false;
    }
    _showing = true;
    try {
      final shown = await ads.showInterstitial(ocr: true);
      ads.preload().ignore();
      if (!shown) {
        adsLog('$where: no OCR interstitial loaded yet — OCR starts now, preloading');
        return false;
      }
      _lastInterstitial = _now();
      _countAdDue = false; // any interstitial satisfies what was due, as at a safe transition
      _sessionAdDone = true;
      adsLog('$where: interstitial shown before OCR');
      return true;
    } finally {
      _showing = false;
    }
  }
}

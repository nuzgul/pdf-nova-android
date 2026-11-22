import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import '../analytics/analytics.dart';
import '../auth/app_check.dart';
import '../cloud/cloud_client_base.dart' show SecureStore;
import '../config/app_config.dart';
import '../credits/credit_repository.dart';
import 'ad_provider.dart';
import 'monetization_coordinator.dart' show adsLog;

/// What a rewarded ad unlocks: document operations, or one step of the two-ad AI unlock.
enum RewardKind { documents, ai }

/// The server can't be reached (offline, timeout, 5xx, no backend configured): nothing can be verified.
class RewardsOffline implements Exception {
  const RewardsOffline();
}

/// The server answered with an error (rate limit, bad request).
class RewardsApiError implements Exception {
  const RewardsApiError(this.status);
  final int status;
  @override
  String toString() => 'RewardsApiError($status)';
}

/// A claim answer (docs/ads/SSV_PROTOCOL.md §4): pending | granted | rejected | claimed. A retry of a claim whose
/// answer was lost gets the same "granted" again (the Worker replays it to the same subject).
class RewardClaim {
  const RewardClaim(this.status, {this.credits = 0, this.step = 0, this.unlocked = false});
  final String status;
  final int credits;
  final int step;
  final bool unlocked;
}

/// Client for /v1/rewards/* (docs/ads/SSV_PROTOCOL.md). Signed in: the Firebase ID token; otherwise a guest token the
/// Worker issued, kept in secure storage. The server is the authority: the app never sends a user id of its own.
class RewardsApi {
  RewardsApi({required this.idToken, required this.store, http.Client? client, String base = AppConfig.aiBaseUrl}) : _client = client ?? WorkerClient(), _base = base;

  /// The signed-in user's Firebase ID token, or null for a guest.
  final Future<String?> Function({bool forceRefresh}) idToken;
  final SecureStore store;
  final http.Client _client;
  final String _base;

  static const guestKey = 'rewards.guestToken';
  static const timeout = Duration(seconds: 15);

  Future<Map<String, dynamic>> _post(String path, Object? body, {String? auth}) async {
    if (_base.isEmpty) throw const RewardsOffline();
    final http.Response r;
    try {
      r = await _client
          .post(Uri.parse('$_base$path'), headers: {'content-type': 'application/json', 'authorization': ?auth}, body: body == null ? null : jsonEncode(body))
          .timeout(timeout);
    } on TimeoutException {
      throw const RewardsOffline();
    } on SocketException {
      throw const RewardsOffline();
    } on http.ClientException {
      throw const RewardsOffline();
    } on HandshakeException {
      throw const RewardsOffline();
    }
    if (r.statusCode >= 500) throw const RewardsOffline(); // server unreachable / down: the same honest message
    if (r.statusCode >= 400) throw RewardsApiError(r.statusCode);
    try {
      return (jsonDecode(r.body) as Map).cast<String, dynamic>();
    } catch (_) {
      throw RewardsApiError(r.statusCode);
    }
  }

  Future<String> _auth({required bool fresh}) async {
    final token = await idToken(forceRefresh: fresh);
    if (token != null) return 'Bearer $token';
    var guest = fresh ? null : await store.read(guestKey);
    if (guest == null) {
      guest = (await _post('/v1/rewards/guest', null))['guestToken'] as String?;
      if (guest == null) throw const RewardsApiError(200);
      await store.write(guestKey, guest);
    }
    return 'Guest $guest';
  }

  /// The identity this device earns AI unlocks under, for /v1/ai (the server finds the unlock by it). No network call:
  /// without a guest token nothing was earned as a guest, so nothing is sent.
  Future<Map<String, String>> identityHeaders() async {
    try {
      final token = await idToken(forceRefresh: false);
      if (token != null) return {'authorization': 'Bearer $token'};
    } catch (_) {
      // token refresh failed (offline): fall back to the guest token, if any
    }
    try {
      final guest = await store.read(guestKey);
      return guest == null ? const {} : {'authorization': 'Guest $guest'};
    } catch (_) {
      return const {}; // unreadable keystore: the AI call goes out anonymous rather than failing
    }
  }

  /// An authorised call; a 401 renews the token (Firebase) or the guest token once.
  Future<Map<String, dynamic>> _authed(String path, Object body) async {
    try {
      return await _post(path, body, auth: await _auth(fresh: false));
    } on RewardsApiError catch (e) {
      if (e.status != 401) rethrow;
      return _post(path, body, auth: await _auth(fresh: true));
    }
  }

  /// Step 1: a nonce for one rewarded ad of [kind] and the opaque userId to give AdMob.
  Future<({String nonce, String userId})> intent(RewardKind kind) async {
    final j = await _authed('/v1/rewards/intent', {'kind': kind.name});
    final nonce = j['nonce'], userId = j['userId'];
    if (nonce is! String || userId is! String) throw const RewardsApiError(200);
    return (nonce: nonce, userId: userId);
  }

  /// Step 4: did the server receive and verify AdMob's callback for [nonce]?
  Future<RewardClaim> claim(String nonce) async {
    final j = await _authed('/v1/rewards/claim', {'nonce': nonce});
    return RewardClaim(
      j['status'] as String? ?? 'rejected',
      credits: (j['credits'] as num?)?.toInt() ?? 0,
      step: (j['step'] as num?)?.toInt() ?? 0,
      unlocked: j['unlocked'] == true,
    );
  }
}

/// How one rewarded-ad attempt ended, for the sheets.
enum RewardStatus {
  /// Server said granted (documents: credits reset to 3; AI: see [RewardResult.step] / [RewardResult.unlocked]).
  granted,

  /// Closed before the reward: nothing.
  dismissed,

  /// Another ad is already running, or the server refused the intent: "Ad isn't available right now." + Retry.
  /// (No fill / load error / consent is a free pass instead: [RewardedFlow] grants as if the ad was watched.)
  unavailable,

  /// Server unreachable: "Internet connection is required to unlock this operation."
  offline,

  /// The server rejected the callback (expired intent, wrong user, wrong unit).
  rejected,

  /// The callback hasn't arrived after the polling window: tap again to check (the same ad, no new one).
  verifying,

  /// This reward was already claimed: nothing granted again.
  duplicate,
}

class RewardResult {
  const RewardResult(this.status, {this.step = 0, this.unlocked = false});
  final RewardStatus status;
  final int step; // AI: 1 or 2 ads verified in the current window
  final bool unlocked; // AI: the server created the unlock
}

/// One rewarded ad, end to end (docs/ads/SSV_PROTOCOL.md): intent → ad with SSV options → poll the claim → grant only
/// on "granted". Dev builds ([clientGrant], sample units, no SSV possible) grant on the SDK callback instead.
/// No ad to show (no fill, load / show error, no consent, no unit) is a free pass: the user is never blocked by ads
/// AdMob can't serve (owner, 2026-10-24). Offline still unlocks nothing: the intent needs the server first. Ads this
/// device blocks (network error: an ad blocker) get [blockedPassesPerDay] / [blockedAiPassesPerDay] passes a day, not
/// unlimited operations (audit ADS-3, owner 2026-10-24 "do all of that").
class RewardedFlow {
  RewardedFlow({
    required this.ads,
    required this.api,
    required this.credits,
    this.onRewardedShown,
    bool? clientGrant,
    this.pollEvery = const Duration(milliseconds: 1500),
    this.pollFor = const Duration(seconds: 30),
    Future<void> Function(Duration)? wait,
    DateTime Function()? now,
  }) : clientGrant = clientGrant ?? AdConfig.clientGrantAllowed,
       _wait = wait ?? Future<void>.delayed,
       _now = now ?? DateTime.now;

  final AdProvider ads;
  final RewardsApi api;
  final CreditRepository Function() credits; // read only when documents are granted

  /// A rewarded ad was on screen (interstitials then pause, docs/ADS.md).
  final void Function()? onRewardedShown;
  final bool clientGrant;
  final Duration pollEvery, pollFor;
  final Future<void> Function(Duration) _wait;
  final DateTime Function() _now;

  /// Free passes a rolling day when the device itself blocks ads (documents: 3 operations each; AI: one use each).
  static const blockedPassesPerDay = 3, blockedAiPassesPerDay = 1;

  final _pending = <RewardKind, String>{}; // an earned ad whose callback hasn't been seen yet: re-checked, not re-watched
  bool _running = false;
  int _passes = 0;

  /// AI ads verified towards the next unlock in this session (the AI sheet resumes at "Ad 2 of 2").
  int aiStep = 0;

  /// An AI unlock no AI action used yet (its sheet was closed while the ad ran): the next gate takes it, no ads
  /// again. Shorter-lived than the server's unlock (60 min, 1 use: SSV_PROTOCOL.md §4-5), which the AI call consumes.
  DateTime? _aiUnlockAt;
  static const aiUnlockLifetime = Duration(minutes: 55);

  DateTime? _aiUnlockTakenAt;

  /// True once per earned AI unlock.
  bool takeAiUnlock() {
    final at = _aiUnlockAt;
    _aiUnlockAt = null;
    final ok = at != null && _now().difference(at) < aiUnlockLifetime;
    if (ok) _aiUnlockTakenAt = at; // a gate that found none sends no AI call, so the last one taken stays returnable
    return ok;
  }

  /// The AI call that used the last unlock failed (network, rate limit, server): the server refunds its unlock in
  /// that case, so the app gives it back too instead of asking for two more ads. Same expiry as before.
  void returnAiUnlock() {
    if (_aiUnlockTakenAt == null) return;
    _aiUnlockAt = _aiUnlockTakenAt;
    _aiUnlockTakenAt = null;
  }

  Future<RewardResult> run(RewardKind kind) async {
    if (_running) return const RewardResult(RewardStatus.unavailable);
    _running = true;
    try {
      return await _run(kind);
    } finally {
      _running = false;
    }
  }

  Future<RewardResult> _run(RewardKind kind) async {
    final pending = _pending[kind];
    if (pending != null) return _poll(kind, pending); // "Check again": the same ad, never a new one
    if (clientGrant) {
      final outcome = await _show(kind, null);
      if (outcome is! RewardEarned) return _notEarned(kind, outcome);
      final step = aiStep + 1; // dev: this device counts the two AI ads itself
      return _grant(kind, outcome.token, RewardClaim('granted', credits: AppConfig.creditsPerReward, step: step, unlocked: step >= 2));
    }
    final ({String nonce, String userId}) intent;
    try {
      intent = await api.intent(kind);
    } on RewardsOffline {
      return const RewardResult(RewardStatus.offline);
    } on RewardsApiError catch (e) {
      adsLog('reward intent refused (${e.status})');
      return const RewardResult(RewardStatus.unavailable);
    }
    Analytics.log(AnalyticsEvent.rewardStarted);
    final outcome = await _show(kind, (userId: intent.userId, customData: intent.nonce));
    if (outcome is! RewardEarned) return _notEarned(kind, outcome);
    Analytics.log(AnalyticsEvent.rewardClientCompleted);
    _pending[kind] = intent.nonce;
    return _poll(kind, intent.nonce);
  }

  Future<RewardOutcome> _show(RewardKind kind, SsvOptions? ssv) async {
    final outcome = await ads.showRewarded(kind: kind, ssv: ssv);
    if (outcome is RewardEarned || outcome is RewardDismissed) onRewardedShown?.call();
    return outcome;
  }

  Future<RewardResult> _notEarned(RewardKind kind, RewardOutcome outcome) async {
    if (outcome is RewardDismissed) return const RewardResult(RewardStatus.dismissed);
    if (outcome is RewardBusy) return const RewardResult(RewardStatus.unavailable); // an ad is already on screen: no pass
    if (outcome is RewardUnavailable && outcome.reason == 'network' && !await _blockedPassLeft(kind)) {
      adsLog('rewarded ad blocked on this device: today\'s free passes are used');
      return const RewardResult(RewardStatus.unavailable);
    }
    // ponytail: a client-side pass; if the Worker ever enforces AI unlocks (REQUIRE_AI_UNLOCK), it needs a matching
    // server rule (intent with no SSV callback = pass) or AI calls after a pass will be refused.
    adsLog('no rewarded ad (${outcome is RewardUnavailable ? outcome.reason : outcome}): free pass');
    final pass = 'nofill:${_now().microsecondsSinceEpoch}:${_passes++}'; // unique: grantReward is idempotent per token
    return _grant(kind, pass, RewardClaim('granted', credits: AppConfig.creditsPerReward, step: 2, unlocked: true));
  }

  /// Counts one blocked-ad pass of [kind] in the last 24 h (kept in secure storage); false when none is left.
  Future<bool> _blockedPassLeft(RewardKind kind) async {
    final key = 'rewards.blockedPasses.${kind.name}';
    final now = _now().millisecondsSinceEpoch;
    final recent = ((await api.store.read(key)) ?? '').split(',').map(int.tryParse).whereType<int>().where((t) => now - t < Duration.millisecondsPerDay).toList();
    if (recent.length >= (kind == RewardKind.ai ? blockedAiPassesPerDay : blockedPassesPerDay)) return false;
    await api.store.write(key, [...recent, now].join(','));
    return true;
  }

  /// Polls the claim every [pollEvery] for at most [pollFor]; grants only on "granted".
  Future<RewardResult> _poll(RewardKind kind, String nonce) async {
    final end = _now().add(pollFor);
    while (true) {
      final RewardClaim c;
      try {
        c = await api.claim(nonce);
      } on RewardsOffline {
        return const RewardResult(RewardStatus.offline); // kept pending: checked again on the next try
      } on RewardsApiError catch (e) {
        adsLog('reward claim refused (${e.status})');
        // 401 (token / App Check), 403, 429 (rate limit), an unreadable answer: the server still holds the verified
        // reward, so the claim stays pending and is checked again; forgetting it lost the reward (audit 2026-11-21).
        if (e.status != 400 && e.status != 404) return const RewardResult(RewardStatus.verifying);
        _pending.remove(kind);
        Analytics.log(AnalyticsEvent.rewardRejected);
        return const RewardResult(RewardStatus.rejected);
      }
      switch (c.status) {
        case 'pending':
          if (!_now().isBefore(end)) return const RewardResult(RewardStatus.verifying);
          await _wait(pollEvery);
          continue;
        case 'granted':
          _pending.remove(kind);
          Analytics.log(AnalyticsEvent.rewardSsvVerified);
          return _grant(kind, nonce, c);
        case 'claimed':
          // An older Worker's answer to the retry of a lost "granted" (current ones replay the grant): this subject's
          // ad was verified, and documents are idempotent per nonce here. AI has no step / unlock to replay.
          _pending.remove(kind);
          if (kind == RewardKind.documents) return _grant(kind, nonce, c);
          return const RewardResult(RewardStatus.duplicate);
        default:
          _pending.remove(kind);
          Analytics.log(AnalyticsEvent.rewardRejected);
          return const RewardResult(RewardStatus.rejected);
      }
    }
  }

  Future<RewardResult> _grant(RewardKind kind, String token, RewardClaim c) async {
    switch (kind) {
      case RewardKind.documents:
        // Idempotent per token (the nonce): a repeated answer can never grant twice on this device either.
        final fresh = await credits().grantReward(token, amount: c.credits > 0 ? c.credits : AppConfig.creditsPerReward);
        Analytics.log(AnalyticsEvent.rewardedAdCompleted);
        return RewardResult(fresh ? RewardStatus.granted : RewardStatus.duplicate);
      case RewardKind.ai:
        Analytics.log(AnalyticsEvent.aiRewardProgress);
        aiStep = c.unlocked ? 0 : c.step;
        if (c.unlocked) _aiUnlockAt = _now();
        return RewardResult(RewardStatus.granted, step: c.step, unlocked: c.unlocked);
    }
  }
}

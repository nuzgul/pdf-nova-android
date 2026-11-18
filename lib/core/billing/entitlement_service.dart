import 'dart:async';

import 'package:drift/drift.dart';
import 'package:flutter/foundation.dart';
import 'package:in_app_purchase/in_app_purchase.dart';
import 'package:in_app_purchase_android/billing_client_wrappers.dart' show BillingResponse, BillingResultWrapper, ReplacementMode;
import 'package:in_app_purchase_android/in_app_purchase_android.dart';

import '../analytics/analytics.dart';
import '../config/app_config.dart';
import '../database/database.dart';

/// [pending]: the Play purchase sheet is open (or a restore is running). [awaitingPayment]: Play accepted the order
/// but the payment is not settled yet (slow card, cash): Pro starts when Play confirms it, even after a restart.
enum PurchaseFlowState { idle, pending, awaitingPayment, success, failed, cancelled, restored, nothingToRestore }

enum ProPlan { monthly, yearly, lifetime }

/// Why a device that had Pro is Free now: Play no longer reports the plan (expired, cancelled, refunded, on hold), or
/// Play could not be asked for longer than [EntitlementService.offlineGrace].
enum ProLapse { ended, unconfirmed }

/// The one Premium entitlement the whole app reads (ads, rewarded unlocks, operation limits, AI, Pro templates).
class Entitlement {
  const Entitlement(this.isPremium, [this.productId, this.verifiedAt, this.lapse]);
  final bool isPremium;

  /// Pro: the product granting it ('debug' = developer simulation in debug builds). Free: the plan that lapsed, if any.
  final String? productId;

  /// When Google Play last confirmed the purchase (Pro from Play only).
  final DateTime? verifiedAt;
  final ProLapse? lapse;

  ProPlan? get plan => planOf(productId);
  static const free = Entitlement(false);
}

ProPlan? planOf(String? productId) => switch (productId) {
  AppConfig.proMonthlyId => ProPlan.monthly,
  AppConfig.proYearlyId => ProPlan.yearly,
  AppConfig.proLifetimeId => ProPlan.lifetime,
  _ => null,
};

/// The strongest of several owned products: lifetime, then yearly, then monthly.
String? bestProduct(Iterable<String?> owned) {
  for (final id in [AppConfig.proLifetimeId, AppConfig.proYearlyId, AppConfig.proMonthlyId]) {
    if (owned.contains(id)) return id;
  }
  return null;
}

/// Google Play returns one ProductDetails per subscription offer (base plan, free-trial offer, …). Keeps the
/// base plan of each product, so a trial phase ("Free") is never shown as the plan's price.
List<ProductDetails> basePlans(List<ProductDetails> all) {
  final out = <String, ProductDetails>{};
  for (final p in all) {
    final isBase = p is! GooglePlayProductDetails || p.subscriptionIndex == null || p.productDetails.subscriptionOfferDetails?[p.subscriptionIndex!].offerId == null;
    out[p.id] = isBase ? p : (out[p.id] ?? p);
  }
  return out.values.toList();
}

/// An introductory offer the card can describe: a free trial of [trialDays], or a first year at [firstYear].
typedef IntroTerms = ({int? trialDays, ProductDetails offer, String? firstYear});

/// The introductory offer of each subscription (Play Console: an offer on the base plan, e.g. a free trial or a
/// discounted first year). Google Play only lists offers this user is eligible for, so a returning subscriber gets
/// none. Of several, the cheapest first phase wins. Shapes other than "N days / weeks free" or "one discounted
/// year" are ignored (the base plan is sold instead).
Map<String, IntroTerms> introOffers(List<ProductDetails> all) {
  final out = <String, IntroTerms>{};
  for (final p in all) {
    if (p is! GooglePlayProductDetails || p.subscriptionIndex == null) continue;
    final offer = p.productDetails.subscriptionOfferDetails?[p.subscriptionIndex!];
    if (offer?.offerId == null || offer!.pricingPhases.length < 2) continue;
    final first = offer.pricingPhases.first;
    final m = RegExp(r'^P(\d+)([DWY])$').firstMatch(first.billingPeriod);
    if (m == null) continue;
    final n = int.parse(m[1]!) * (first.billingCycleCount > 0 ? first.billingCycleCount : 1);
    final IntroTerms terms;
    if (first.priceAmountMicros == 0 && m[2] != 'Y') {
      terms = (trialDays: m[2] == 'W' ? n * 7 : n, offer: p, firstYear: null);
    } else if (first.priceAmountMicros > 0 && m[2] == 'Y' && n == 1) {
      terms = (trialDays: null, offer: p, firstYear: first.formattedPrice);
    } else {
      continue;
    }
    final had = out[p.id];
    if (had == null || p.rawPrice < had.offer.rawPrice) out[p.id] = terms;
  }
  return out;
}

/// Free vs Pro. Source of truth is Google Play; the PremiumState row only caches Play's last answer so the app knows
/// the state offline. It is re-checked with Play at every launch and resume ([refresh]): an expired, cancelled or
/// refunded plan turns Pro off. The cache is never trusted on its own: a row Play did not confirm within
/// [offlineGrace], a product id that is not a Pro product, or the developer simulation outside debug builds all
/// read as Free (a locally edited database grants nothing). Losing Pro only brings back ads and limits.
///
/// Server resources (Ask PDF, AI Study) are additionally checked by the backend with the Play Developer API
/// ([proofHeaders], backend/worker/src/play.ts). See docs/BILLING.md.
class EntitlementService {
  EntitlementService(this._db, {InAppPurchase? iap, DateTime Function()? now, bool allowDebug = kDebugMode})
    : _iapOverride = iap,
      _now = now ?? DateTime.now,
      _allowDebug = allowDebug;
  final PdfNovaDatabase _db;
  final InAppPurchase? _iapOverride;
  final DateTime Function() _now;
  final bool _allowDebug;
  InAppPurchase get _iap => _iapOverride ?? InAppPurchase.instance;

  /// How long Pro lasts on the cached answer while Google Play cannot be asked (offline, Play unavailable or failing).
  static const offlineGrace = Duration(days: 14);

  StreamSubscription<List<PurchaseDetails>>? _sub;
  final _flow = StreamController<PurchaseFlowState>.broadcast();
  Stream<PurchaseFlowState> get flow => _flow.stream;
  ({String productId, String token})? _proof;

  Set<String> get productIds => [AppConfig.proMonthlyId, AppConfig.proYearlyId, AppConfig.proLifetimeId].where((e) => e.isNotEmpty).toSet();
  bool get configured => productIds.isNotEmpty;

  /// The Play purchase behind Pro, for the backend to verify with Google (Pro-only AI). Empty without one.
  Map<String, String> get proofHeaders => switch (_proof) {
    (:final productId, :final token) => {'x-pdfnova-pro-product': productId, 'x-pdfnova-pro-token': token},
    null => const {},
  };

  SimpleSelectStatement<$PremiumStateTable, PremiumStateData> get _query => _db.select(_db.premiumState)..where((t) => t.id.equals(1));

  /// What a cached row is worth: see the class comment.
  Entitlement _of(PremiumStateData? r) {
    if (r == null) return Entitlement.free;
    if (r.productId == 'debug') return r.isPremium && _allowDebug ? const Entitlement(true, 'debug') : Entitlement.free;
    if (planOf(r.productId) == null) return Entitlement.free;
    if (!r.isPremium) return Entitlement(false, r.productId, null, ProLapse.ended);
    if (_now().difference(r.updatedAt) > offlineGrace) return Entitlement(false, r.productId, r.updatedAt, ProLapse.unconfirmed);
    return Entitlement(true, r.productId, r.updatedAt);
  }

  Stream<Entitlement> watch() => _query.watchSingleOrNull().map(_of);

  Future<Entitlement> read() async => _of(await _query.getSingleOrNull());

  Future<bool> isPremium() async => (await read()).isPremium;

  /// [value] true = Google Play confirmed [productId] now (restarts the offline grace); false = Free, [productId] =
  /// the plan that ended.
  Future<void> _setPremium(bool value, {String? productId}) =>
      _db.into(_db.premiumState).insertOnConflictUpdate(PremiumStateCompanion.insert(id: const Value(1), isPremium: value, productId: Value(productId), updatedAt: _now()));

  /// Listens to Play's purchase stream for the whole session (purchases can complete later, e.g. pending payments).
  Future<void> start() async {
    if (!configured) return;
    if (!await _iap.isAvailable()) return;
    _sub ??= _iap.purchaseStream.listen(_onPurchases, onError: (_) => _flow.add(PurchaseFlowState.failed));
  }

  /// Re-checks ownership with Google Play: active subscriptions (grace period included) and the lifetime product
  /// keep Pro; nothing owned turns it off. Unacknowledged purchases are acknowledged (Play refunds them after
  /// 3 days otherwise). Offline, without Play, or on error the cached state is kept, for [offlineGrace] at most.
  /// Only settled purchases count: a pending payment is not Pro. false when Play could not be asked.
  Future<bool> refresh() async {
    if (defaultTargetPlatform != TargetPlatform.android || !configured || !await _iap.isAvailable()) return false;
    final r = await _iap.getPlatformAddition<InAppPurchaseAndroidPlatformAddition>().queryPastPurchases();
    if (r.error != null) return false;
    final owned = <String, String>{};
    var ackFailed = false;
    for (final p in r.pastPurchases) {
      if (!productIds.contains(p.productID) || (p.status != PurchaseStatus.purchased && p.status != PurchaseStatus.restored)) continue;
      owned[p.productID] = p.verificationData.serverVerificationData;
      if (p.pendingCompletePurchase && !await _acknowledge(p)) ackFailed = true;
    }
    await applyOwnership(owned.keys.toSet());
    final best = bestProduct(owned.keys);
    _proof = best == null ? null : (productId: best, token: owned[best]!);
    if (ackFailed) _retryAcknowledge();
    return true;
  }

  /// Acknowledges [p] and says whether Play accepted it. The plugin's facade drops Play's answer (it is typed
  /// `Future<void>`), but on Android the value is a [BillingResultWrapper]: a network / service error there used to
  /// go unnoticed until the next launch, and Play refunds a purchase still unacknowledged after 3 days.
  Future<bool> _acknowledge(PurchaseDetails p) async {
    try {
      final Object? r = await (_iap.completePurchase(p) as Future<Object?>);
      return r is! BillingResultWrapper || r.responseCode == BillingResponse.ok;
    } catch (_) {
      return false;
    }
  }

  bool _ackRetrying = false;

  @visibleForTesting
  static List<Duration> ackRetryDelays = const [Duration(seconds: 15), Duration(minutes: 1), Duration(minutes: 5), Duration(minutes: 20)];

  /// Retries the acknowledgement in the background (one loop at a time); launch / resume refreshes remain the
  /// fallback after the last attempt.
  void _retryAcknowledge() {
    if (_ackRetrying) return;
    _ackRetrying = true;
    unawaited(() async {
      try {
        for (final wait in ackRetryDelays) {
          await Future<void>.delayed(wait);
          if (await _acknowledgeOutstanding()) return;
        }
      } finally {
        _ackRetrying = false;
      }
    }());
  }

  /// Acknowledges every settled purchase Play still reports unacknowledged; true when none is left.
  Future<bool> _acknowledgeOutstanding() async {
    try {
      final r = await _iap.getPlatformAddition<InAppPurchaseAndroidPlatformAddition>().queryPastPurchases();
      if (r.error != null) return false;
      var ok = true;
      for (final p in r.pastPurchases) {
        if (!productIds.contains(p.productID) || !p.pendingCompletePurchase) continue;
        if (p.status != PurchaseStatus.purchased && p.status != PurchaseStatus.restored) continue;
        if (!await _acknowledge(p)) ok = false;
      }
      return ok;
    } catch (_) {
      return false;
    }
  }

  /// Sets Pro from the products Google Play says are owned right now (the strongest wins; none = Free). Every
  /// confirmation is recorded, so the offline grace counts from Play's last answer.
  @visibleForTesting
  Future<void> applyOwnership(Set<String> owned) async {
    final current = await _query.getSingleOrNull();
    if (current?.productId == 'debug' && _allowDebug) return; // developer simulation (debug builds) is left alone
    final best = bestProduct(owned);
    if (best != null) {
      await _setPremium(true, productId: best);
    } else if (current?.isPremium == true) {
      await _setPremium(false, productId: planOf(current!.productId) == null ? null : current.productId);
    }
  }

  /// The Pro products as Google Play sells them (localized prices): one entry per base plan and per offer this user
  /// is eligible for ([basePlans], [introOffers]). Empty when Play isn't reachable or the products don't exist yet.
  Future<List<ProductDetails>> loadProducts() async {
    if (!configured || !await _iap.isAvailable()) return const [];
    return (await _iap.queryProductDetails(productIds)).productDetails;
  }

  /// Subscriptions and the one-time Lifetime product are both non-consumable purchases in Play Billing. Monthly →
  /// Yearly replaces the running subscription (the unused month is credited as extra time), so nobody pays twice.
  Future<void> buy(ProductDetails product) async {
    _flow.add(PurchaseFlowState.pending);
    try {
      final current = await read();
      final upgrade = current.isPremium && current.plan == ProPlan.monthly && planOf(product.id) == ProPlan.yearly;
      final old = upgrade ? await _ownedPurchase(current.productId!) : null;
      if (upgrade && old == null) return _flow.add(PurchaseFlowState.failed); // never a second subscription beside the first
      final param = old == null
          ? PurchaseParam(productDetails: product)
          : GooglePlayPurchaseParam(productDetails: product, changeSubscriptionParam: ChangeSubscriptionParam(oldPurchaseDetails: old, replacementMode: ReplacementMode.withTimeProration));
      Analytics.log(AnalyticsEvent.purchaseStarted, toolId: upgrade ? 'upgrade_yearly' : planOf(product.id)?.name);
      final ok = await _iap.buyNonConsumable(purchaseParam: param);
      if (!ok) _flow.add(PurchaseFlowState.failed);
    } catch (_) {
      _flow.add(PurchaseFlowState.failed);
    }
  }

  Future<GooglePlayPurchaseDetails?> _ownedPurchase(String productId) async {
    if (defaultTargetPlatform != TargetPlatform.android) return null;
    final r = await _iap.getPlatformAddition<InAppPurchaseAndroidPlatformAddition>().queryPastPurchases();
    return r.pastPurchases.where((p) => p.productID == productId).firstOrNull;
  }

  /// Asks Google Play what this account owns right now ([refresh]) and reports it: [PurchaseFlowState.restored],
  /// [PurchaseFlowState.nothingToRestore], or [PurchaseFlowState.failed] when Play could not be asked. Not the
  /// plugin's restorePurchases: it reports every purchase as restored, an unpaid pending one included.
  Future<void> restore() async {
    if (!configured || !await _iap.isAvailable()) {
      _flow.add(PurchaseFlowState.nothingToRestore);
      return;
    }
    _flow.add(PurchaseFlowState.pending);
    try {
      if (!await refresh()) return _flow.add(PurchaseFlowState.failed);
      _flow.add((await read()).isPremium ? PurchaseFlowState.restored : PurchaseFlowState.nothingToRestore);
    } catch (_) {
      _flow.add(PurchaseFlowState.failed);
    }
  }

  @visibleForTesting
  Future<void> onPurchases(List<PurchaseDetails> list) => _onPurchases(list);

  Future<void> _onPurchases(List<PurchaseDetails> list) async {
    for (final p in list) {
      // Play reports a closed sheet or a failed order with no purchase in it under an empty product id.
      final noPurchase = p.productID.isEmpty && (p.status == PurchaseStatus.canceled || p.status == PurchaseStatus.error);
      if (!productIds.contains(p.productID) && !noPurchase) continue;
      switch (p.status) {
        case PurchaseStatus.pending:
          _flow.add(PurchaseFlowState.awaitingPayment); // e.g. cash payment: Pro starts when Play confirms it
        case PurchaseStatus.purchased || PurchaseStatus.restored:
          final current = await read();
          final best = bestProduct([p.productID, if (current.isPremium) current.productId])!;
          await _setPremium(true, productId: best);
          if (best == p.productID) _proof = (productId: p.productID, token: p.verificationData.serverVerificationData);
          if (p.status == PurchaseStatus.purchased) Analytics.log(AnalyticsEvent.purchaseCompleted, toolId: planOf(p.productID)?.name);
          _flow.add(p.status == PurchaseStatus.restored ? PurchaseFlowState.restored : PurchaseFlowState.success);
        case PurchaseStatus.error:
          _flow.add(PurchaseFlowState.failed);
          unawaited(refresh().catchError((_) => false)); // "already owned" and similar: Play knows best
        case PurchaseStatus.canceled:
          _flow.add(PurchaseFlowState.cancelled);
      }
      // A pending payment cannot be acknowledged yet: Play delivers it again once paid.
      if (p.pendingCompletePurchase && p.status != PurchaseStatus.pending && !await _acknowledge(p) && p.status != PurchaseStatus.canceled && p.status != PurchaseStatus.error) {
        _retryAcknowledge();
      }
    }
  }

  /// Debug builds only: lets QA exercise premium UI without a Play account. A no-op (and such a row reads as Free)
  /// in profile / release builds.
  Future<void> debugSetPremium(bool v) async {
    if (!_allowDebug) return;
    await _setPremium(v, productId: v ? 'debug' : null);
  }

  void dispose() {
    _sub?.cancel();
    _flow.close();
  }
}

import 'dart:async';

import 'package:drift/drift.dart';
import 'package:flutter/foundation.dart';
import 'package:in_app_purchase/in_app_purchase.dart';
import 'package:in_app_purchase_android/in_app_purchase_android.dart';

import '../config/app_config.dart';
import '../database/database.dart';

enum PurchaseFlowState { idle, pending, success, failed, cancelled, restored, nothingToRestore }

enum ProPlan { monthly, yearly, lifetime }

/// The one Premium entitlement the whole app reads (ads, rewarded unlocks, operation limits, AI quota).
class Entitlement {
  const Entitlement(this.isPremium, [this.productId]);
  final bool isPremium;
  final String? productId; // which product grants it ('debug' = developer simulation in debug builds)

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

/// Free vs Pro. Source of truth is Google Play; the PremiumState row is a cache so the app knows the state
/// offline, re-checked with Play at every launch and resume ([refresh]) so an expired or refunded subscription
/// turns Pro off again. Losing Pro only brings back ads and limits: documents are never touched.
///
/// NOTE for production: purchase tokens should also be verified server-side (Play Developer API) before granting
/// server resources. See docs/BILLING.md.
class EntitlementService {
  EntitlementService(this._db, {InAppPurchase? iap}) : _iapOverride = iap;
  final PdfNovaDatabase _db;
  final InAppPurchase? _iapOverride;
  InAppPurchase get _iap => _iapOverride ?? InAppPurchase.instance;

  StreamSubscription<List<PurchaseDetails>>? _sub;
  final _flow = StreamController<PurchaseFlowState>.broadcast();
  Stream<PurchaseFlowState> get flow => _flow.stream;
  bool _restoring = false;
  bool _restoredSomething = false;

  Set<String> get productIds => [AppConfig.proMonthlyId, AppConfig.proYearlyId, AppConfig.proLifetimeId].where((e) => e.isNotEmpty).toSet();
  bool get configured => productIds.isNotEmpty;

  Stream<Entitlement> watch() =>
      (_db.select(_db.premiumState)..where((t) => t.id.equals(1))).watchSingleOrNull().map((r) => r == null || !r.isPremium ? Entitlement.free : Entitlement(true, r.productId));

  Stream<bool> watchPremium() => watch().map((e) => e.isPremium);

  Future<Entitlement> read() async {
    final r = await (_db.select(_db.premiumState)..where((t) => t.id.equals(1))).getSingleOrNull();
    return r == null || !r.isPremium ? Entitlement.free : Entitlement(true, r.productId);
  }

  Future<bool> isPremium() async => (await read()).isPremium;

  Future<void> _setPremium(bool value, {String? productId}) =>
      _db.into(_db.premiumState).insertOnConflictUpdate(PremiumStateCompanion.insert(id: const Value(1), isPremium: value, productId: Value(productId), updatedAt: DateTime.now()));

  /// Listens to Play's purchase stream for the whole session (purchases can complete later, e.g. pending payments).
  Future<void> start() async {
    if (!configured) return;
    if (!await _iap.isAvailable()) return;
    _sub ??= _iap.purchaseStream.listen(_onPurchases, onError: (_) => _flow.add(PurchaseFlowState.failed));
  }

  /// Re-checks ownership with Google Play: active subscriptions (grace period included) and the lifetime product
  /// keep Pro; nothing owned turns it off. Unacknowledged purchases are acknowledged (Play refunds them after
  /// 3 days otherwise). Offline, without Play, or on error the cached state is kept.
  Future<void> refresh() async {
    if (defaultTargetPlatform != TargetPlatform.android || !configured || !await _iap.isAvailable()) return;
    final r = await _iap.getPlatformAddition<InAppPurchaseAndroidPlatformAddition>().queryPastPurchases();
    if (r.error != null) return;
    final owned = <String>{};
    for (final p in r.pastPurchases) {
      if (!productIds.contains(p.productID) || (p.status != PurchaseStatus.purchased && p.status != PurchaseStatus.restored)) continue;
      owned.add(p.productID);
      if (p.pendingCompletePurchase) await _iap.completePurchase(p);
    }
    await applyOwnership(owned);
  }

  /// Sets Pro from the products Google Play says are owned right now (the strongest wins; none = Free).
  @visibleForTesting
  Future<void> applyOwnership(Set<String> owned) async {
    final current = await (_db.select(_db.premiumState)..where((t) => t.id.equals(1))).getSingleOrNull();
    if (current?.productId == 'debug') return; // developer simulation (debug builds) is left alone
    final best = bestProduct(owned);
    if (best != null) {
      if (current?.isPremium != true || current?.productId != best) await _setPremium(true, productId: best);
    } else if (current?.isPremium == true) {
      await _setPremium(false);
    }
  }

  /// The Pro products as Google Play sells them (localized prices), base plans only. Empty when Play isn't
  /// reachable or the products don't exist yet.
  Future<List<ProductDetails>> loadProducts() async {
    if (!configured || !await _iap.isAvailable()) return const [];
    final r = await _iap.queryProductDetails(productIds);
    return basePlans(r.productDetails);
  }

  /// Subscriptions and the one-time Lifetime product are both non-consumable purchases in Play Billing.
  Future<void> buy(ProductDetails product) async {
    _flow.add(PurchaseFlowState.pending);
    try {
      final ok = await _iap.buyNonConsumable(purchaseParam: PurchaseParam(productDetails: product));
      if (!ok) _flow.add(PurchaseFlowState.failed);
    } catch (_) {
      _flow.add(PurchaseFlowState.failed);
    }
  }

  Future<void> restore() async {
    if (!configured || !await _iap.isAvailable()) {
      _flow.add(PurchaseFlowState.nothingToRestore);
      return;
    }
    _restoring = true;
    _restoredSomething = false;
    _flow.add(PurchaseFlowState.pending);
    await _iap.restorePurchases();
    // Play delivers restored purchases on the stream; if none arrive shortly, report nothing found.
    Future.delayed(const Duration(seconds: 6), () {
      if (_restoring && !_restoredSomething) _flow.add(PurchaseFlowState.nothingToRestore);
      _restoring = false;
    });
  }

  Future<void> _onPurchases(List<PurchaseDetails> list) async {
    for (final p in list) {
      if (!productIds.contains(p.productID)) continue;
      switch (p.status) {
        case PurchaseStatus.pending:
          _flow.add(PurchaseFlowState.pending); // e.g. cash payment: Pro starts when Play confirms it
        case PurchaseStatus.purchased:
          await _setPremium(true, productId: bestProduct([p.productID, (await read()).productId]));
          _flow.add(PurchaseFlowState.success);
        case PurchaseStatus.restored:
          _restoredSomething = true;
          await _setPremium(true, productId: bestProduct([p.productID, (await read()).productId]));
          _flow.add(PurchaseFlowState.restored);
        case PurchaseStatus.error:
          _flow.add(PurchaseFlowState.failed);
          unawaited(refresh().catchError((_) {})); // "already owned" and similar: Play knows best
        case PurchaseStatus.canceled:
          _flow.add(PurchaseFlowState.cancelled);
      }
      if (p.pendingCompletePurchase) await _iap.completePurchase(p);
    }
  }

  /// Debug builds only: lets QA exercise premium UI without a Play account. Compiled out of release logic.
  Future<void> debugSetPremium(bool v) async {
    if (!kDebugMode) return;
    await _setPremium(v, productId: v ? 'debug' : null);
  }

  void dispose() {
    _sub?.cancel();
    _flow.close();
  }
}

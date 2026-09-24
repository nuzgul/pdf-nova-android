import 'dart:async';

import 'package:drift/drift.dart';
import 'package:flutter/foundation.dart';
import 'package:in_app_purchase/in_app_purchase.dart';

import '../config/app_config.dart';
import '../database/database.dart';

enum PurchaseFlowState { idle, pending, success, failed, cancelled, restored, nothingToRestore }

/// Free vs Premium. Source of truth is Google Play purchases; the DB row is a cache so the app
/// knows the state offline. Product ids come from dart-defines (AppConfig) — none are invented.
///
/// NOTE for production: purchase tokens should be verified server-side (Play Developer API) by the
/// Paperly backend before granting long-lived entitlement. See docs/BILLING.md.
class EntitlementService {
  EntitlementService(this._db, {InAppPurchase? iap}) : _iapOverride = iap;
  final PaperlyDatabase _db;
  final InAppPurchase? _iapOverride;
  InAppPurchase get _iap => _iapOverride ?? InAppPurchase.instance;

  StreamSubscription<List<PurchaseDetails>>? _sub;
  final _flow = StreamController<PurchaseFlowState>.broadcast();
  Stream<PurchaseFlowState> get flow => _flow.stream;
  bool _restoring = false;
  bool _restoredSomething = false;

  Set<String> get productIds => [AppConfig.proMonthlyId, AppConfig.proYearlyId].where((e) => e.isNotEmpty).toSet();
  bool get configured => productIds.isNotEmpty;

  Stream<bool> watchPremium() => (_db.select(_db.premiumState)..where((t) => t.id.equals(1))).watchSingleOrNull().map((r) => r?.isPremium ?? false);

  Future<bool> isPremium() async => (await (_db.select(_db.premiumState)..where((t) => t.id.equals(1))).getSingleOrNull())?.isPremium ?? false;

  Future<void> _setPremium(bool value, {String? productId}) => _db.into(_db.premiumState).insertOnConflictUpdate(
        PremiumStateCompanion.insert(id: const Value(1), isPremium: value, productId: Value(productId), updatedAt: DateTime.now()),
      );

  Future<void> start() async {
    if (!configured) return;
    if (!await _iap.isAvailable()) return;
    _sub ??= _iap.purchaseStream.listen(_onPurchases, onError: (_) => _flow.add(PurchaseFlowState.failed));
  }

  Future<List<ProductDetails>> loadProducts() async {
    if (!configured || !await _iap.isAvailable()) return const [];
    final r = await _iap.queryProductDetails(productIds);
    return r.productDetails;
  }

  Future<void> buy(ProductDetails product) async {
    _flow.add(PurchaseFlowState.pending);
    final ok = await _iap.buyNonConsumable(purchaseParam: PurchaseParam(productDetails: product));
    if (!ok) _flow.add(PurchaseFlowState.failed);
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
          _flow.add(PurchaseFlowState.pending);
        case PurchaseStatus.purchased:
          await _setPremium(true, productId: p.productID);
          _flow.add(PurchaseFlowState.success);
        case PurchaseStatus.restored:
          _restoredSomething = true;
          await _setPremium(true, productId: p.productID);
          _flow.add(PurchaseFlowState.restored);
        case PurchaseStatus.error:
          _flow.add(PurchaseFlowState.failed);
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

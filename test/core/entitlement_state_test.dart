import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:in_app_purchase/in_app_purchase.dart';
import 'package:in_app_purchase_android/billing_client_wrappers.dart';
import 'package:in_app_purchase_android/in_app_purchase_android.dart';
import 'package:pdf_nova/core/auth/account_sync.dart';
import 'package:pdf_nova/core/billing/entitlement_service.dart';
import 'package:pdf_nova/core/database/database.dart';
import 'package:pdf_nova/core/providers.dart';

/// Google Play as the entitlement sees it: available or not, what queryPastPurchases answers, what got acknowledged.
class _Play implements InAppPurchase {
  final addition = _Addition();
  bool available = true;
  final completed = <String>[];
  /// What Play answers to each acknowledgement, in order (empty = OK).
  final ackAnswers = <BillingResponse>[];
  @override
  Future<bool> isAvailable() async => available;
  @override
  Future<void> completePurchase(PurchaseDetails p) {
    completed.add(p.productID);
    final code = ackAnswers.isEmpty ? BillingResponse.ok : ackAnswers.removeAt(0);
    return Future<Object?>.value(BillingResultWrapper(responseCode: code));
  }
  @override
  dynamic noSuchMethod(Invocation invocation) => invocation.memberName == #getPlatformAddition ? addition : super.noSuchMethod(invocation);
}

class _Addition implements InAppPurchaseAndroidPlatformAddition {
  QueryPurchaseDetailsResponse answer = QueryPurchaseDetailsResponse(pastPurchases: const []);
  @override
  Future<QueryPurchaseDetailsResponse> queryPastPurchases({String? applicationUserName}) async => answer;
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

PurchaseVerificationData _token(String t) => PurchaseVerificationData(localVerificationData: '{}', serverVerificationData: t, source: 'google_play');

GooglePlayPurchaseDetails _owned(String id, {String token = 'tok', bool acknowledged = true}) => GooglePlayPurchaseDetails(
  productID: id,
  verificationData: _token(token),
  transactionDate: '0',
  status: PurchaseStatus.purchased,
  billingClientPurchase: PurchaseWrapper(
    orderId: 'o-$id',
    packageName: 'com.pdfnova.app',
    purchaseTime: 0,
    purchaseToken: token,
    signature: '',
    products: [id],
    isAutoRenewing: true,
    originalJson: '{}',
    isAcknowledged: acknowledged,
    purchaseState: PurchaseStateWrapper.purchased,
  ),
);

PurchaseDetails _event(String id, PurchaseStatus status, {String token = 'tok'}) => PurchaseDetails(productID: id, verificationData: _token(token), transactionDate: '0', status: status);

const _monthly = 'pdf_nova_pro_monthly', _yearly = 'pdf_nova_pro_yearly', _lifetime = 'pdf_nova_pro_lifetime';

void main() {
  late PdfNovaDatabase db;
  late DateTime now;
  late _Play play;
  late EntitlementService svc;
  late List<PurchaseFlowState> flow;

  setUp(() {
    db = PdfNovaDatabase(NativeDatabase.memory());
    now = DateTime(2026, 10, 1, 12);
    play = _Play();
    svc = EntitlementService(db, iap: play, now: () => now, allowDebug: false);
    flow = [];
    svc.flow.listen(flow.add);
  });
  tearDown(() async {
    svc.dispose();
    await db.close();
  });

  /// refresh() only asks Play on Android.
  Future<void> refreshOnAndroid() async {
    debugDefaultTargetPlatformOverride = TargetPlatform.android;
    try {
      await svc.refresh();
    } finally {
      debugDefaultTargetPlatformOverride = null;
    }
  }

  Future<void> forgeRow({required bool premium, String? productId, DateTime? at}) =>
      db.into(db.premiumState).insertOnConflictUpdate(PremiumStateCompanion.insert(id: const Value(1), isPremium: premium, productId: Value(productId), updatedAt: at ?? now));

  test('buy: pending payment stays Free (awaitingPayment), Play confirms -> Pro + success + proof for the server', () async {
    await svc.onPurchases([_event(_yearly, PurchaseStatus.pending)]);
    await pumpEventQueue();
    expect(flow, [PurchaseFlowState.awaitingPayment]);
    expect(await svc.isPremium(), isFalse, reason: 'unpaid order grants nothing');
    expect(svc.proofHeaders, isEmpty);

    await svc.onPurchases([_event(_yearly, PurchaseStatus.purchased, token: 'play-token')]);
    await pumpEventQueue();
    expect(flow.last, PurchaseFlowState.success);
    final e = await svc.read();
    expect((e.isPremium, e.plan, e.verifiedAt), (true, ProPlan.yearly, now));
    expect(svc.proofHeaders, {'x-pdfnova-pro-product': _yearly, 'x-pdfnova-pro-token': 'play-token'});
  });

  test('cancelled sheet and errors keep Free; restore finds the purchase -> Pro (restored)', () async {
    // in_app_purchase_android sends a closed sheet / failed order with no purchase under productID '' (build 5 on a
    // phone: ignoring it left the button on "Processing…").
    await svc.onPurchases([_event('', PurchaseStatus.canceled)]);
    await svc.onPurchases([_event('', PurchaseStatus.error)]);
    await svc.onPurchases([_event(_monthly, PurchaseStatus.canceled)]);
    await pumpEventQueue();
    expect(flow.take(3), [PurchaseFlowState.cancelled, PurchaseFlowState.failed, PurchaseFlowState.cancelled]);
    expect(await svc.isPremium(), isFalse);

    await svc.onPurchases([_event(_lifetime, PurchaseStatus.restored)]);
    await pumpEventQueue();
    expect(flow.last, PurchaseFlowState.restored);
    expect((await svc.read()).plan, ProPlan.lifetime);
    // A weaker plan restored later never downgrades the lifetime purchase.
    await svc.onPurchases([_event(_monthly, PurchaseStatus.restored)]);
    expect((await svc.read()).plan, ProPlan.lifetime);
  });

  test('products of other apps / unknown ids are ignored', () async {
    await svc.onPurchases([_event('free_coins', PurchaseStatus.purchased)]);
    await svc.onPurchases([_event('free_coins', PurchaseStatus.canceled)]);
    await svc.onPurchases([_event('', PurchaseStatus.purchased)]);
    await pumpEventQueue();
    expect(flow, isEmpty);
    expect(await svc.isPremium(), isFalse);
  });

  test('refresh: Play owns it -> Pro (unacknowledged purchase acknowledged); refunded / expired -> Free with lapse "ended"', () async {
    play.addition.answer = QueryPurchaseDetailsResponse(pastPurchases: [_owned(_monthly, token: 't1', acknowledged: false)]);
    await refreshOnAndroid();
    expect((await svc.read()).plan, ProPlan.monthly);
    expect(play.completed, [_monthly], reason: 'Play refunds unacknowledged purchases after 3 days');
    expect(svc.proofHeaders['x-pdfnova-pro-token'], 't1');

    play.addition.answer = QueryPurchaseDetailsResponse(pastPurchases: const []); // refunded, expired or cancelled + lapsed
    now = now.add(const Duration(days: 1));
    await refreshOnAndroid();
    final e = await svc.read();
    expect((e.isPremium, e.lapse, e.productId), (false, ProLapse.ended, _monthly));
    expect(svc.proofHeaders, isEmpty, reason: 'nothing for the server to verify any more');
  });

  test('a failed acknowledgement is retried until Play accepts it (else Play refunds after 3 days)', () async {
    final saved = EntitlementService.ackRetryDelays;
    EntitlementService.ackRetryDelays = const [Duration(milliseconds: 1), Duration(milliseconds: 1), Duration(milliseconds: 1)];
    addTearDown(() => EntitlementService.ackRetryDelays = saved);
    play.ackAnswers.addAll([BillingResponse.serviceUnavailable, BillingResponse.networkError]);
    play.addition.answer = QueryPurchaseDetailsResponse(pastPurchases: [_owned(_yearly, acknowledged: false)]);
    debugDefaultTargetPlatformOverride = TargetPlatform.android;
    try {
      await svc.refresh();
      expect((await svc.read()).plan, ProPlan.yearly, reason: 'Pro is granted even while the acknowledgement is retried');
      for (var i = 0; i < 20 && play.completed.length < 3; i++) {
        await Future<void>.delayed(const Duration(milliseconds: 5));
      }
    } finally {
      debugDefaultTargetPlatformOverride = null;
    }
    expect(play.completed, [_yearly, _yearly, _yearly], reason: 'two failures, then the third attempt is accepted');
    await Future<void>.delayed(const Duration(milliseconds: 20));
    expect(play.completed.length, 3, reason: 'no further attempts once Play accepted it');
  });

  test('offline grace: Play unreachable keeps Pro 14 days from its last answer, then Free ("unconfirmed") until Play answers', () async {
    play.addition.answer = QueryPurchaseDetailsResponse(pastPurchases: [_owned(_yearly)]);
    await refreshOnAndroid();
    final confirmed = now;

    play.available = false; // offline / Play missing: the cache is kept...
    now = confirmed.add(const Duration(days: 13));
    await refreshOnAndroid();
    expect(await svc.isPremium(), isTrue);

    play.available = true; // ...and a Play error too
    play.addition.answer = QueryPurchaseDetailsResponse(
      pastPurchases: const [],
      error: IAPError(source: 'google_play', code: 'service_unavailable', message: 'offline'),
    );
    now = confirmed.add(const Duration(days: 15));
    await refreshOnAndroid();
    final e = await svc.read();
    expect((e.isPremium, e.lapse, e.verifiedAt), (false, ProLapse.unconfirmed, confirmed), reason: '...but only for the grace');

    play.addition.answer = QueryPurchaseDetailsResponse(pastPurchases: [_owned(_yearly)]);
    await refreshOnAndroid();
    expect(await svc.isPremium(), isTrue, reason: 'Play answered again');
  });

  test('restore asks Play itself: an unpaid pending purchase is not Pro, Play failing reports failed (audit BILL-3, BILL-4)', () async {
    debugDefaultTargetPlatformOverride = TargetPlatform.android;
    try {
      play.addition.answer = QueryPurchaseDetailsResponse(pastPurchases: [_owned(_lifetime)..status = PurchaseStatus.pending]);
      await svc.restore();
      await pumpEventQueue();
      expect(flow, [PurchaseFlowState.pending, PurchaseFlowState.nothingToRestore]);
      expect(await svc.isPremium(), isFalse, reason: 'the plugin restore used to mark it restored = Pro');

      flow.clear();
      play.addition.answer = QueryPurchaseDetailsResponse(pastPurchases: const [], error: IAPError(source: 'google_play', code: 'service_unavailable', message: 'x'));
      await svc.restore();
      await pumpEventQueue();
      expect(flow, [PurchaseFlowState.pending, PurchaseFlowState.failed], reason: 'never left on "Processing…"');

      flow.clear();
      play.addition.answer = QueryPurchaseDetailsResponse(pastPurchases: [_owned(_lifetime)]);
      await svc.restore();
      await pumpEventQueue();
      expect(flow, [PurchaseFlowState.pending, PurchaseFlowState.restored]);
      expect((await svc.read()).plan, ProPlan.lifetime);
    } finally {
      debugDefaultTargetPlatformOverride = null;
    }
  });

  test('a pending payment is not acknowledged (Play delivers it again once paid)', () async {
    await svc.onPurchases([_event(_yearly, PurchaseStatus.pending)..pendingCompletePurchase = true]);
    expect(play.completed, isEmpty);
  });

  group('no Pro gate can be bypassed by local state', () {
    Future<ProviderContainer> container() async {
      final c = ProviderContainer(
        overrides: [
          databaseProvider.overrideWithValue(db),
          entitlementServiceProvider.overrideWithValue(svc),
          accountProProvider.overrideWithValue(false), // no account; the account source has its own server tests
        ],
      );
      addTearDown(c.dispose);
      c.listen(isPremiumProvider, (_, _) {});
      await c.read(entitlementProvider.future);
      await pumpEventQueue();
      return c;
    }

    for (final (name, premium, productId, age) in [
      ('developer simulation row in a release build', true, 'debug', Duration.zero),
      ('row naming a product that is not Pro', true, 'hacked_pro', Duration.zero),
      ('real product, but Play has not confirmed it for 30 days (clock / row edited)', true, _lifetime, const Duration(days: 30)),
      ('no product at all', true, null, Duration.zero),
    ]) {
      test(name, () async {
        await forgeRow(premium: premium, productId: productId, at: now.subtract(age));
        final c = await container();
        expect(c.read(isPremiumProvider), isFalse, reason: 'the one gate every Pro feature reads');
        expect(c.read(monetizationCoordinatorProvider).isPremium(), isFalse, reason: 'ads and rewarded unlocks still on');
        expect(await svc.isPremium(), isFalse);
      });
    }

    test('the debug switch is a no-op outside debug builds', () async {
      await svc.debugSetPremium(true);
      final c = await container();
      expect(c.read(isPremiumProvider), isFalse);
      expect(await db.select(db.premiumState).get(), isEmpty, reason: 'nothing written');
    });

    test('a forged Pro row is overwritten by Play\'s answer at the next check', () async {
      await forgeRow(premium: true, productId: _yearly);
      final c = await container();
      expect(c.read(isPremiumProvider), isTrue, reason: 'within the grace a cached answer is believed (offline use)...');
      await refreshOnAndroid();
      await pumpEventQueue();
      expect(c.read(isPremiumProvider), isFalse, reason: '...until Play, which owns nothing, answers');
      expect(svc.proofHeaders, isEmpty, reason: 'and the server-side Pro tasks never had a proof to accept');
    });
  });
}

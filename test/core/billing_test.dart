import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:in_app_purchase/in_app_purchase.dart';
import 'package:in_app_purchase_android/billing_client_wrappers.dart';
import 'package:in_app_purchase_android/in_app_purchase_android.dart';
import 'package:pdf_nova/core/billing/entitlement_service.dart';
import 'package:pdf_nova/core/config/app_config.dart';
import 'package:pdf_nova/core/database/database.dart';

PricingPhaseWrapper _phase(String price, int micros, String period) =>
    PricingPhaseWrapper(billingCycleCount: 1, billingPeriod: period, formattedPrice: price, priceAmountMicros: micros, priceCurrencyCode: 'EUR', recurrenceMode: RecurrenceMode.infiniteRecurring);

/// Play reachable; the purchase history can't be read (getPlatformAddition is not faked) and sheets are counted.
class _CountingPlay implements InAppPurchase {
  int sheets = 0;
  @override
  Future<bool> isAvailable() async => true;
  @override
  Future<bool> buyNonConsumable({required PurchaseParam purchaseParam}) async => (++sheets, true).$2;
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  test('product ids match what Play Console must contain', () {
    expect(AppConfig.proMonthlyId, 'pdf_nova_pro_monthly');
    expect(AppConfig.proYearlyId, 'pdf_nova_pro_yearly');
    expect(AppConfig.proLifetimeId, 'pdf_nova_pro_lifetime');
    expect(planOf('pdf_nova_pro_yearly'), ProPlan.yearly);
    expect(planOf('something_else'), isNull);
  });

  test('owning several products: lifetime beats yearly beats monthly', () {
    expect(bestProduct(['pdf_nova_pro_monthly', 'pdf_nova_pro_lifetime', 'pdf_nova_pro_yearly']), 'pdf_nova_pro_lifetime');
    expect(bestProduct(['pdf_nova_pro_monthly', 'pdf_nova_pro_yearly']), 'pdf_nova_pro_yearly');
    expect(bestProduct(['other']), isNull);
  });

  test('a free-trial offer never replaces the base-plan price', () {
    final yearly = ProductDetailsWrapper(
      description: '',
      name: 'PDF NOVA Pro yearly',
      productId: 'pdf_nova_pro_yearly',
      productType: ProductType.subs,
      title: 'PDF NOVA Pro',
      subscriptionOfferDetails: [
        SubscriptionOfferDetailsWrapper(basePlanId: 'yearly', offerId: 'trial', offerTags: const [], offerIdToken: 't', pricingPhases: [_phase('Free', 0, 'P1W')]),
        SubscriptionOfferDetailsWrapper(basePlanId: 'yearly', offerTags: const [], offerIdToken: 'b', pricingPhases: [_phase('€19.99', 19990000, 'P1Y')]),
      ],
    );
    final fromPlay = GooglePlayProductDetails.fromProductDetails(yearly);
    expect(fromPlay, hasLength(2), reason: 'Play returns one entry per offer');
    final plans = basePlans(fromPlay);
    expect(plans.single.price, '€19.99');
  });

  test('introductory offers: a free trial or one discounted year is found; other shapes are ignored', () {
    SubscriptionOfferDetailsWrapper offer(String id, List<PricingPhaseWrapper> phases) =>
        SubscriptionOfferDetailsWrapper(basePlanId: 'yearly', offerId: id, offerTags: const [], offerIdToken: id, pricingPhases: phases);
    final yearly = ProductDetailsWrapper(
      description: '',
      name: 'PDF NOVA Pro yearly',
      productId: 'pdf_nova_pro_yearly',
      productType: ProductType.subs,
      title: 'PDF NOVA Pro',
      subscriptionOfferDetails: [
        SubscriptionOfferDetailsWrapper(basePlanId: 'yearly', offerTags: const [], offerIdToken: 'base', pricingPhases: [_phase('€19.99', 19990000, 'P1Y')]),
        offer('trial', [_phase('Free', 0, 'P1W'), _phase('€19.99', 19990000, 'P1Y')]),
        offer('odd', [_phase('€1.00', 1000000, 'P3M'), _phase('€19.99', 19990000, 'P1Y')]),
      ],
    );
    final intro = introOffers(GooglePlayProductDetails.fromProductDetails(yearly))['pdf_nova_pro_yearly']!;
    expect(intro.trialDays, 7);
    expect((intro.offer as GooglePlayProductDetails).offerToken, 'trial', reason: 'the buy sells the offer, not the base plan');

    final discounted = ProductDetailsWrapper(
      description: '',
      name: 'PDF NOVA Pro yearly',
      productId: 'pdf_nova_pro_yearly',
      productType: ProductType.subs,
      title: 'PDF NOVA Pro',
      subscriptionOfferDetails: [
        SubscriptionOfferDetailsWrapper(basePlanId: 'yearly', offerTags: const [], offerIdToken: 'base', pricingPhases: [_phase('€19.99', 19990000, 'P1Y')]),
        offer('intro', [_phase('€9.99', 9990000, 'P1Y'), _phase('€19.99', 19990000, 'P1Y')]),
      ],
    );
    final first = introOffers(GooglePlayProductDetails.fromProductDetails(discounted))['pdf_nova_pro_yearly']!;
    expect((first.trialDays, first.firstYear), (null, '€9.99'));
    expect(introOffers(GooglePlayProductDetails.fromProductDetails(ProductDetailsWrapper(description: '', name: '', productId: 'pdf_nova_pro_yearly', productType: ProductType.subs, title: '', subscriptionOfferDetails: [SubscriptionOfferDetailsWrapper(basePlanId: 'yearly', offerTags: const [], offerIdToken: 'base', pricingPhases: [_phase('€19.99', 19990000, 'P1Y')])]))), isEmpty, reason: 'no offer (returning subscriber): base plan only');
  });

  test('Monthly → Yearly: without the running purchase to replace, nothing is bought (never two subscriptions)', () async {
    final db = PdfNovaDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    final iap = _CountingPlay();
    final svc = EntitlementService(db, iap: iap);
    await svc.applyOwnership({'pdf_nova_pro_monthly'});
    final states = <PurchaseFlowState>[];
    svc.flow.listen(states.add);
    final yearly = GooglePlayProductDetails.fromProductDetails(
      ProductDetailsWrapper(description: '', name: '', productId: 'pdf_nova_pro_yearly', productType: ProductType.subs, title: '', subscriptionOfferDetails: [SubscriptionOfferDetailsWrapper(basePlanId: 'yearly', offerTags: const [], offerIdToken: 'base', pricingPhases: [_phase('€19.99', 19990000, 'P1Y')])]),
    ).single;
    await svc.buy(yearly);
    await Future<void>.delayed(Duration.zero);
    expect(iap.sheets, 0);
    expect(states.last, PurchaseFlowState.failed);
  });

  test('expiry: when Play no longer reports the subscription, Pro turns off (nothing else is touched)', () async {
    final db = PdfNovaDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    final svc = EntitlementService(db);
    await svc.applyOwnership({'pdf_nova_pro_monthly'});
    expect((await svc.read()).plan, ProPlan.monthly);
    await svc.applyOwnership({'pdf_nova_pro_monthly', 'pdf_nova_pro_lifetime'});
    expect((await svc.read()).plan, ProPlan.lifetime);
    await svc.applyOwnership({});
    expect(await svc.isPremium(), isFalse, reason: 'expired / refunded / cancelled: Free again');
  });
}

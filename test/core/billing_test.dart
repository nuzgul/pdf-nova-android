import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:in_app_purchase_android/billing_client_wrappers.dart';
import 'package:in_app_purchase_android/in_app_purchase_android.dart';
import 'package:pdf_nova/core/billing/ai_quota.dart';
import 'package:pdf_nova/core/billing/entitlement_service.dart';
import 'package:pdf_nova/core/config/app_config.dart';
import 'package:pdf_nova/core/database/database.dart';

PricingPhaseWrapper _phase(String price, int micros, String period) =>
    PricingPhaseWrapper(billingCycleCount: 1, billingPeriod: period, formattedPrice: price, priceAmountMicros: micros, priceCurrencyCode: 'EUR', recurrenceMode: RecurrenceMode.infiniteRecurring);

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

  test('free AI allowance: counted per action, resets the next day', () async {
    final db = PdfNovaDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    var now = DateTime(2026, 9, 25, 10);
    final q = AiQuota(db, now: () => now);
    for (var i = 0; i < 3; i++) {
      expect(await q.tryUse(limit: 3), isTrue);
    }
    expect(await q.tryUse(limit: 3), isFalse);
    expect(await q.usedToday(), 3);
    now = DateTime(2026, 9, 26, 8);
    expect(await q.usedToday(), 0);
    expect(await q.tryUse(limit: 3), isTrue);
  });
}

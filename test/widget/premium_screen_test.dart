import 'dart:async';

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:in_app_purchase/in_app_purchase.dart';
import 'package:in_app_purchase_android/billing_client_wrappers.dart';
import 'package:in_app_purchase_android/in_app_purchase_android.dart';
import 'package:intl/intl.dart';
import 'package:pdf_nova/core/auth/account_sync.dart';
import 'package:pdf_nova/core/auth/auth_service.dart';
import 'package:pdf_nova/core/billing/entitlement_service.dart';
import 'package:pdf_nova/core/config/app_config.dart';
import 'package:pdf_nova/core/database/database.dart';
import 'package:pdf_nova/core/design_system/design_system.dart';
import 'package:pdf_nova/core/providers.dart';
import 'package:pdf_nova/features/premium/premium_screen.dart';
import 'package:pdf_nova/l10n/generated/app_localizations.dart';

/// Google Play not reachable (no Play account / app not published yet).
class _NoPlay implements InAppPurchase {
  @override
  Future<bool> isAvailable() async => false;
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

/// Google Play reachable, with a purchase sheet that stays open until the test answers through [EntitlementService.onPurchases].
class _Play implements InAppPurchase {
  bool available = true;
  int sheets = 0;
  @override
  Future<bool> isAvailable() async => available;
  @override
  Stream<List<PurchaseDetails>> get purchaseStream => const Stream.empty();
  PurchaseParam? last;
  @override
  Future<bool> buyNonConsumable({required PurchaseParam purchaseParam}) async => (last = purchaseParam, ++sheets, true).$3;
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _Auth extends AuthService {
  _Auth(this.initial);
  final AuthState initial;
  @override
  AuthState build() => initial;
}

const _signedIn = AuthSignedIn(AccountUser(uid: 'u1', email: 'a@b.c'));

PurchaseDetails _event(PurchaseStatus status, {String? id}) => PurchaseDetails(
  productID: id ?? AppConfig.proYearlyId,
  verificationData: PurchaseVerificationData(localVerificationData: '{}', serverVerificationData: 'tok', source: 'google_play'),
  transactionDate: '0',
  status: status,
);

Future<void> _pump(
  WidgetTester t,
  Entitlement? fixed, {
  EntitlementService? service,
  Stream<Entitlement>? entitlement,
  List<ProductDetails> products = const [],
  AuthState auth = const AuthSignedOut(),
  bool accountPro = false,
}) async {
  final db = PdfNovaDatabase(NativeDatabase.memory());
  addTearDown(db.close);
  await t.binding.setSurfaceSize(const Size(420, 2400));
  addTearDown(() => t.binding.setSurfaceSize(null));
  await t.pumpWidget(
    ProviderScope(
      key: UniqueKey(), // a second _pump in one test starts from fresh providers
      overrides: [
        entitlementServiceProvider.overrideWithValue(service ?? EntitlementService(db, iap: _NoPlay())),
        entitlementProvider.overrideWith((ref) => entitlement ?? Stream.value(fixed!)),
        premiumProductsProvider.overrideWith((ref) async => products),
        authServiceProvider.overrideWith(() => _Auth(auth)),
        accountProProvider.overrideWithValue(accountPro),
      ],
      child: MaterialApp(
        theme: buildPdfNovaTheme(Brightness.light),
        locale: const Locale('en'),
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: const [AppLocalizations.delegate, GlobalMaterialLocalizations.delegate, GlobalWidgetsLocalizations.delegate, GlobalCupertinoLocalizations.delegate],
        home: const MediaQuery(
          data: MediaQueryData(size: Size(420, 2400), disableAnimations: true),
          child: PremiumScreen(),
        ),
      ),
    ),
  );
  await t.pump();
  await t.pump();
}

void main() {
  testWidgets('Free user, Play not connected yet: plans with list prices, Yearly first and selected, nothing buyable', (t) async {
    await _pump(t, Entitlement.free);
    expect(find.text('PDF NOVA Pro'), findsOneWidget);
    expect(find.text('Unlock the complete document workspace.'), findsOneWidget);
    for (final b in ['No ads', 'Unlimited PDF operations', 'Unlimited signing', 'OCR & searchable PDFs', 'All AI features', 'Conversion & editing tools']) {
      expect(find.text(b), findsOneWidget, reason: b);
    }
    expect(find.text(r'$19.99 / year'), findsOneWidget);
    expect(find.text(r'$2.99 / month'), findsOneWidget);
    expect(find.text(r'$39.99 one-time'), findsOneWidget);
    expect(find.text('BEST VALUE'), findsOneWidget);
    expect(find.text('LAUNCH OFFER'), findsOneWidget);
    expect(find.textContaining('SAVE 44%'), findsOneWidget, reason: r'19.99 vs 12 × 2.99');
    expect(t.getTopLeft(find.text('Yearly')).dy, lessThan(t.getTopLeft(find.text('Monthly')).dy), reason: 'Yearly listed first');
    expect(find.byKey(const Key('premium-store-unavailable')), findsOneWidget);
    expect(find.text('Try again'), findsOneWidget, reason: 'Play not answering: a retry, not a dead end');
    final buy = t.widget<PdfNovaPrimaryButton>(find.widgetWithText(PdfNovaPrimaryButton, 'Get PDF NOVA Pro'));
    expect(buy.onPressed, isNull, reason: 'no fake purchase without Google Play');
    expect(find.text('Free vs Pro'), findsOneWidget);
    expect(find.text('2 ads each'), findsOneWidget, reason: 'free AI: two rewarded ads per use, shown honestly');
    expect(find.text('Ask PDF & AI Study'), findsOneWidget, reason: 'Pro-only AI tools listed');
    expect(find.text('Restore Purchases'), findsNothing, reason: 'owner rule (round 19): guests never see Restore');
  });

  testWidgets('signed in: Restore Purchases shown (audit BILL-9)', (t) async {
    await _pump(t, Entitlement.free, auth: _signedIn);
    expect(find.text('Restore Purchases'), findsWidgets);
  });

  testWidgets('Pro through the signed-in account (bought on another device): active card, no plans to pay twice (audit BILL-5)', (t) async {
    await _pump(t, Entitlement.free, auth: _signedIn, accountPro: true);
    expect(find.text("You're Pro"), findsOneWidget);
    expect(find.text('Get PDF NOVA Pro'), findsNothing);
    expect(find.text(r'$2.99 / month'), findsNothing);
  });

  testWidgets('Pro (yearly): active card with Manage subscription, no plans or buy button', (t) async {
    await _pump(t, const Entitlement(true, 'pdf_nova_pro_yearly'));
    expect(find.text("You're Pro"), findsOneWidget);
    expect(find.text('Manage subscription'), findsOneWidget);
    expect(find.text('Get PDF NOVA Pro'), findsNothing);
    expect(find.text(r'$2.99 / month'), findsNothing);
  });

  testWidgets('Pro (lifetime): no subscription to manage', (t) async {
    await _pump(t, const Entitlement(true, 'pdf_nova_pro_lifetime'));
    expect(find.text("You're Pro"), findsOneWidget);
    expect(find.text('Manage subscription'), findsNothing);
  });

  testWidgets('Pro turned off by Google Play: the reason is said (ended / not confirmed for 14 days), plans offered again', (t) async {
    await _pump(t, const Entitlement(false, 'pdf_nova_pro_monthly', null, ProLapse.ended));
    expect(find.byKey(const Key('premium-lapsed')), findsOneWidget);
    expect(find.textContaining('Your Pro plan has ended'), findsOneWidget);
    expect(find.text('Get PDF NOVA Pro'), findsOneWidget);
    await _pump(t, Entitlement(false, 'pdf_nova_pro_yearly', DateTime(2026), ProLapse.unconfirmed));
    expect(find.textContaining('Pro is paused'), findsOneWidget);
  });

  testWidgets('Pro on the cached answer (offline): says when Play last confirmed it and until when Pro lasts', (t) async {
    final at = DateTime.now().subtract(const Duration(days: 3));
    await _pump(t, Entitlement(true, 'pdf_nova_pro_yearly', at));
    expect(find.byKey(const Key('premium-offline-grace')), findsOneWidget);
    expect(find.textContaining(DateFormat.yMMMd('en').format(at.add(EntitlementService.offlineGrace))), findsOneWidget);
    await _pump(t, Entitlement(true, 'pdf_nova_pro_yearly', DateTime.now()));
    expect(find.byKey(const Key('premium-offline-grace')), findsNothing, reason: 'confirmed today: nothing to say');
  });

  testWidgets('purchase states: sheet open (Processing, no second buy), payment pending, cancelled, nothing to restore', (t) async {
    final db = PdfNovaDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    final play = _Play();
    final svc = EntitlementService(db, iap: play);
    final yearly = ProductDetails(id: AppConfig.proYearlyId, title: 'Pro', description: '', price: '€19.99', rawPrice: 19.99, currencyCode: 'EUR');
    await _pump(t, Entitlement.free, service: svc, products: [yearly], auth: _signedIn);
    PdfNovaPrimaryButton buy() => t.widget<PdfNovaPrimaryButton>(find.byType(PdfNovaPrimaryButton));

    await t.tap(find.text('Get PDF NOVA Pro'));
    await t.pump();
    expect(play.sheets, 1);
    expect(find.text('Processing…'), findsOneWidget);
    expect(buy().onPressed, isNull, reason: 'one purchase at a time');

    await svc.onPurchases([_event(PurchaseStatus.pending)]);
    await t.pump();
    expect(find.byKey(const Key('premium-awaiting-payment')), findsOneWidget);
    expect(buy().onPressed, isNull, reason: 'the order exists; Pro starts when Play confirms the payment');

    await svc.onPurchases([_event(PurchaseStatus.canceled, id: '')]); // as the Play plugin sends a closed sheet
    await t.pump();
    expect(find.text('Purchase cancelled.'), findsOneWidget);
    expect(buy().onPressed, isNotNull, reason: 'can try again');
    expect(await svc.isPremium(), isFalse);

    play.available = false;
    await t.tap(find.text('Restore Purchases').first);
    await t.pump();
    expect(find.text('No previous purchase was found for this Google account.'), findsOneWidget);
  });

  testWidgets('Play confirms the purchase: the stored entitlement turns Pro and the welcome screen shows', (t) async {
    final db = PdfNovaDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    final svc = EntitlementService(db, iap: _Play());
    final stored = StreamController<Entitlement>();
    addTearDown(stored.close);
    await _pump(t, null, service: svc, entitlement: stored.stream);
    stored.add(Entitlement.free);
    await t.pump();
    expect(find.text('Get PDF NOVA Pro'), findsOneWidget);
    await t.runAsync(() => svc.onPurchases([_event(PurchaseStatus.purchased)]));
    stored.add(await t.runAsync(svc.read) ?? Entitlement.free); // what the database stream would emit
    await t.pump();
    await t.pump();
    expect(find.text('Welcome to PDF NOVA Pro'), findsOneWidget);
  });

  testWidgets('introductory offer (Play lists it only for eligible users): shown on the card and sold by the buy button', (t) async {
    final db = PdfNovaDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    final play = _Play();
    final svc = EntitlementService(db, iap: play);
    PricingPhaseWrapper phase(String price, int micros, String period) =>
        PricingPhaseWrapper(billingCycleCount: 1, billingPeriod: period, formattedPrice: price, priceAmountMicros: micros, priceCurrencyCode: 'EUR', recurrenceMode: RecurrenceMode.infiniteRecurring);
    final products = GooglePlayProductDetails.fromProductDetails(
      ProductDetailsWrapper(
        description: '',
        name: 'Pro',
        productId: AppConfig.proYearlyId,
        productType: ProductType.subs,
        title: 'Pro',
        subscriptionOfferDetails: [
          SubscriptionOfferDetailsWrapper(basePlanId: 'yearly', offerTags: const [], offerIdToken: 'base', pricingPhases: [phase('€19.99', 19990000, 'P1Y')]),
          SubscriptionOfferDetailsWrapper(basePlanId: 'yearly', offerId: 'trial', offerTags: const [], offerIdToken: 'trial', pricingPhases: [phase('Free', 0, 'P1W'), phase('€19.99', 19990000, 'P1Y')]),
        ],
      ),
    );
    await _pump(t, Entitlement.free, service: svc, products: products);
    expect(find.text('7-day free trial'), findsOneWidget);
    expect(find.text('then €19.99 / year'), findsOneWidget, reason: 'the regular price, never "Free / year"');
    expect(find.text('Charged €19.99 / year when the trial ends unless you cancel before in Google Play.'), findsOneWidget, reason: 'when the first payment happens');
    await t.tap(find.text('Get PDF NOVA Pro'));
    await t.pump();
    expect((play.last!.productDetails as GooglePlayProductDetails).offerToken, 'trial');
  });

  testWidgets('Pro (monthly): Switch to Yearly offered with the saving; Yearly and Lifetime users never see it', (t) async {
    final monthly = ProductDetails(id: AppConfig.proMonthlyId, title: 'Pro', description: '', price: '€2.99', rawPrice: 2.99, currencyCode: 'EUR');
    final yearly = ProductDetails(id: AppConfig.proYearlyId, title: 'Pro', description: '', price: '€19.99', rawPrice: 19.99, currencyCode: 'EUR');
    await _pump(t, const Entitlement(true, 'pdf_nova_pro_monthly'), products: [monthly, yearly]);
    expect(find.byKey(const Key('premium-switch-yearly')), findsOneWidget);
    expect(find.text('Switch to Yearly • SAVE 44%'), findsOneWidget);
    await _pump(t, const Entitlement(true, 'pdf_nova_pro_yearly'), products: [monthly, yearly]);
    expect(find.byKey(const Key('premium-switch-yearly')), findsNothing);
  });
}

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:in_app_purchase/in_app_purchase.dart';
import 'package:pdf_nova/core/billing/entitlement_service.dart';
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

Future<void> _pump(WidgetTester t, Entitlement entitlement) async {
  final db = PdfNovaDatabase(NativeDatabase.memory());
  addTearDown(db.close);
  await t.binding.setSurfaceSize(const Size(420, 2400));
  addTearDown(() => t.binding.setSurfaceSize(null));
  await t.pumpWidget(
    ProviderScope(
      overrides: [
        entitlementServiceProvider.overrideWithValue(EntitlementService(db, iap: _NoPlay())),
        entitlementProvider.overrideWith((ref) => Stream.value(entitlement)),
        premiumProductsProvider.overrideWith((ref) async => const <ProductDetails>[]),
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
    expect(find.textContaining('Purchases open as soon as PDF NOVA is on Google Play'), findsOneWidget);
    final buy = t.widget<PdfNovaPrimaryButton>(find.widgetWithText(PdfNovaPrimaryButton, 'Get PDF NOVA Pro'));
    expect(buy.onPressed, isNull, reason: 'no fake purchase without Google Play');
    expect(find.text('Free vs Pro'), findsOneWidget);
    expect(find.text('2 ads each'), findsOneWidget, reason: 'free AI: two rewarded ads per use, shown honestly');
    expect(find.text('Ask PDF & AI Study'), findsOneWidget, reason: 'Pro-only AI tools listed');
    expect(find.text('Restore Purchases'), findsWidgets);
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
}

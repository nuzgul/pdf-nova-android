import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:in_app_purchase/in_app_purchase.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/analytics/analytics.dart';
import '../../core/auth/auth_service.dart';
import '../../core/billing/entitlement_service.dart';
import '../../core/config/app_config.dart';
import '../../core/design_system/design_system.dart';
import '../../core/providers.dart';
import '../../core/utilities/l10n_x.dart';
import '../../core/utilities/legal_links.dart';
import '../../l10n/generated/app_localizations.dart';

/// Pro products as Google Play sells them (localized prices). Empty until the app is on Play with these products.
final premiumProductsProvider = FutureProvider.autoDispose<List<ProductDetails>>((ref) async {
  try {
    return await ref.watch(entitlementServiceProvider).loadProducts();
  } catch (_) {
    return const [];
  }
});

/// One plan card: Google Play's product and localized price when available, else the list price in USD (shown
/// only until Play answers; nothing can be bought without Play).
class PlanOffer {
  const PlanOffer(this.plan, this.id, this.product, this.rawPrice, this.currency, this.price, [this.intro]);
  final ProPlan plan;
  final String id;
  final ProductDetails? product;
  final double rawPrice;
  final String currency;
  final String price; // the regular price (base plan), also when an introductory offer is sold first
  final IntroTerms? intro;

  /// What the buy button sells: the introductory offer when this user is eligible, else the base plan.
  ProductDetails? get toBuy => intro?.offer ?? product;

  static List<PlanOffer> build(List<ProductDetails> store, String locale) {
    final byId = {for (final p in basePlans(store)) p.id: p};
    final intros = introOffers(store);
    final fromStore = store.isNotEmpty;
    return [
      for (final (plan, id) in [(ProPlan.yearly, AppConfig.proYearlyId), (ProPlan.monthly, AppConfig.proMonthlyId), if (AppConfig.offerLifetime) (ProPlan.lifetime, AppConfig.proLifetimeId)])
        if (byId[id] case final p?)
          PlanOffer(plan, id, p, p.rawPrice, p.currencyCode, p.price, intros[id])
        else if (!fromStore) // Play not reachable yet: list price; once Play answers, a product it doesn't return isn't offered
          PlanOffer(plan, id, null, AppConfig.listPricesUsd[id]!, 'USD', NumberFormat.simpleCurrency(name: 'USD', locale: locale).format(AppConfig.listPricesUsd[id])),
    ];
  }
}

/// PDF NOVA Pro: benefits, plans (Yearly highlighted), Free vs Pro, Restore Purchases. Buying always goes through
/// Google Play; this screen never marks Pro active by itself.
class PremiumScreen extends ConsumerStatefulWidget {
  const PremiumScreen({super.key});
  @override
  ConsumerState<PremiumScreen> createState() => _PremiumScreenState();
}

class _PremiumScreenState extends ConsumerState<PremiumScreen> {
  ProPlan _selected = ProPlan.yearly;
  PurchaseFlowState _flow = PurchaseFlowState.idle;
  StreamSubscription<PurchaseFlowState>? _sub;

  @override
  void initState() {
    super.initState();
    final svc = ref.read(entitlementServiceProvider);
    svc.start();
    Analytics.log(AnalyticsEvent.premiumScreenOpened);
    _sub = svc.flow.listen((s) => setState(() => _flow = s));
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final c = context.pc;
    final entitlement = ref.watch(entitlementProvider).value ?? Entitlement.free;
    // Pro may also come from the signed-in account (bought on another device): never offer plans to pay twice.
    final pro = entitlement.isPremium || ref.watch(isPremiumProvider);
    // Owner rule (round 19): Restore Purchases only for a signed-in account.
    final canRestore = ref.watch(authServiceProvider) is AuthSignedIn;
    final products = ref.watch(premiumProductsProvider);
    final locale = Localizations.localeOf(context).toLanguageTag();
    final offers = PlanOffer.build(products.value ?? const [], locale);
    final byPlan = {for (final o in offers) o.plan: o};
    final chosen = byPlan[_selected] ?? offers.firstOrNull;
    final yearly = byPlan[ProPlan.yearly], monthly = byPlan[ProPlan.monthly];
    int? savePercent;
    if (yearly != null && monthly != null && yearly.currency == monthly.currency && monthly.rawPrice > 0) {
      final pct = ((1 - yearly.rawPrice / (monthly.rawPrice * 12)) * 100).round();
      if (pct >= 1) savePercent = pct;
    }
    final storeReady = offers.any((o) => o.product != null);

    if (entitlement.isPremium && (_flow == PurchaseFlowState.success || _flow == PurchaseFlowState.restored)) {
      return Scaffold(
        body: SafeArea(
          child: PdfNovaSuccessState(
            title: l.premiumWelcome,
            message: l.premiumWelcomeBody,
            actions: [PdfNovaPrimaryButton(label: l.commonContinue, onPressed: () => Navigator.of(context).maybePop())],
          ),
        ),
      );
    }

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            // Close and Restore stay put in their own bar; the page scrolls under nothing.
            Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(8, 4, PSpace.md, 0),
              child: Row(
                children: [
                  PdfNovaIconButton(icon: Icons.close_rounded, tooltip: l.commonClose, color: c.textPrimary, onPressed: () => Navigator.of(context).maybePop()),
                  const Spacer(),
                  if (canRestore)
                    Flexible(
                      flex: 4,
                      child: TextButton(
                        onPressed: _flow == PurchaseFlowState.pending ? null : () => ref.read(entitlementServiceProvider).restore(),
                        child: PdfNovaFitText(l.premiumRestore, style: PType.labelLg.copyWith(fontWeight: FontWeight.w600)),
                      ),
                    ),
                ],
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(PSpace.margin, PSpace.sm, PSpace.margin, PSpace.xl),
                children: [
                  const Center(child: _ProHero()),
                  const SizedBox(height: PSpace.md),
                  Text(
                    l.proTitle,
                    textAlign: TextAlign.center,
                    style: PType.displayLg.copyWith(color: c.textPrimary, fontSize: 34, height: 1.15),
                  ),
                  const SizedBox(height: PSpace.sm),
                  Text(
                    l.proSubtitle,
                    textAlign: TextAlign.center,
                    style: PType.bodyLg.copyWith(color: c.textSecondary),
                  ),
                  const SizedBox(height: PSpace.lg),
                  _Benefits(items: [l.proBenefitNoAds, l.proBenefitOperations, l.proBenefitSigning, l.proBenefitOcr, l.proBenefitAi, l.proBenefitTools]),
                  const SizedBox(height: PSpace.lg),
                  if (pro)
                    _ProActiveCard(
                      entitlement: entitlement.isPremium ? entitlement : const Entitlement(true),
                      // Monthly → Yearly in place (Play credits the unused month); only for a plan bought on this Play account.
                      upgradeLabel: entitlement.isPremium && entitlement.plan == ProPlan.monthly && yearly?.product != null
                          ? [l.proSwitchYearly, if (savePercent != null) l.premiumSave(savePercent)].join(' • ')
                          : null,
                      busy: _flow == PurchaseFlowState.pending,
                      onUpgrade: () => ref.read(entitlementServiceProvider).buy(yearly!.product!),
                    )
                  else ...[
                    // Pro turned off by Google Play's answer (or its silence beyond the offline grace).
                    if (entitlement.lapse case final lapse?) ...[
                      _Note(
                        key: const Key('premium-lapsed'),
                        icon: Icons.history_rounded,
                        text: lapse == ProLapse.ended ? l.premiumLapsedEnded : l.premiumLapsedUnconfirmed,
                      ),
                      const SizedBox(height: PSpace.sm),
                    ],
                    if (products.isLoading)
                      const Padding(
                        padding: EdgeInsets.all(PSpace.lg),
                        child: Center(child: CircularProgressIndicator()),
                      )
                    else
                      for (final o in offers) ...[
                        _PlanCard(
                          offer: o,
                          selected: chosen?.plan == o.plan,
                          savePercent: o.plan == ProPlan.yearly ? savePercent : null,
                          locale: locale,
                          onTap: () => setState(() => _selected = o.plan),
                        ),
                        const SizedBox(height: PSpace.gutterSm),
                      ],
                    if (!products.isLoading && !storeReady) ...[
                      _Note(key: const Key('premium-store-unavailable'), icon: Icons.info_outline_rounded, text: '${l.proStoreSoon} ${l.proUsdNote}'),
                      Center(child: TextButton(onPressed: () => ref.invalidate(premiumProductsProvider), child: Text(l.commonRetry))),
                    ],
                    const SizedBox(height: PSpace.md),
                    PdfNovaPrimaryButton(
                      label: _flow == PurchaseFlowState.pending ? l.premiumProcessing : l.proGet,
                      loading: _flow == PurchaseFlowState.pending,
                      trailing: const Icon(Icons.arrow_forward_rounded, color: Colors.white),
                      onPressed: chosen?.product == null || _flow == PurchaseFlowState.pending || _flow == PurchaseFlowState.awaitingPayment
                          ? null
                          : () => ref.read(entitlementServiceProvider).buy(chosen!.toBuy!),
                    ),
                    if (_flow == PurchaseFlowState.awaitingPayment) _Note(key: const Key('premium-awaiting-payment'), icon: Icons.hourglass_top_rounded, text: l.premiumAwaitingPayment),
                    if (_flow == PurchaseFlowState.failed || _flow == PurchaseFlowState.cancelled || _flow == PurchaseFlowState.nothingToRestore)
                      Padding(
                        padding: const EdgeInsets.only(top: PSpace.sm),
                        child: Text(
                          switch (_flow) {
                            PurchaseFlowState.cancelled => l.premiumCancelled,
                            PurchaseFlowState.nothingToRestore => l.premiumNothingToRestore,
                            _ => l.premiumFailed,
                          },
                          textAlign: TextAlign.center,
                          style: PType.bodySm.copyWith(color: c.error),
                        ),
                      ),
                    const SizedBox(height: PSpace.sm),
                    Text(
                      l.proRenewal,
                      textAlign: TextAlign.center,
                      style: PType.labelMd.copyWith(color: c.textTertiary),
                    ),
                  ],
                  const SizedBox(height: PSpace.lg),
                  _Comparison(l: l),
                  const SizedBox(height: PSpace.md),
                  Wrap(
                    alignment: WrapAlignment.center,
                    children: [
                      if (canRestore) TextButton(onPressed: _flow == PurchaseFlowState.pending ? null : () => ref.read(entitlementServiceProvider).restore(), child: Text(l.premiumRestore)),
                      TextButton(
                        onPressed: () => openLegalPage(context, LegalPage.terms),
                        child: Text(l.settingsTerms),
                      ),
                      TextButton(
                        onPressed: () => openLegalPage(context, LegalPage.privacy),
                        child: Text(l.settingsPrivacyPolicy),
                      ),
                    ],
                  ),
                  if (!pro)
                    TextButton(
                      onPressed: () => Navigator.of(context).maybePop(),
                      child: Text(l.premiumContinueFree, style: PType.labelLg.copyWith(color: c.textPrimary)),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

String planName(AppLocalizations l, ProPlan p) => switch (p) {
  ProPlan.monthly => l.premiumMonthly,
  ProPlan.yearly => l.premiumYearly,
  ProPlan.lifetime => l.proPlanLifetime,
};

/// The logo with a slow glow and twinkling sparkles (still with reduced motion).
class _ProHero extends StatefulWidget {
  const _ProHero();
  @override
  State<_ProHero> createState() => _ProHeroState();
}

class _ProHeroState extends State<_ProHero> with SingleTickerProviderStateMixin {
  late final _t = AnimationController(vsync: this, duration: const Duration(seconds: 3));

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    MediaQuery.disableAnimationsOf(context) ? _t.stop() : _t.repeat();
  }

  @override
  void dispose() {
    _t.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.pc;
    return SizedBox(
      width: 150,
      height: 120,
      child: AnimatedBuilder(
        animation: _t,
        builder: (context, child) {
          final glow = .35 + .25 * (0.5 - (_t.value - .5).abs()) * 2;
          return CustomPaint(
            painter: _TwinklePainter(_t.value, c.iris),
            child: Center(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  shape: BoxShape.circle, // a soft halo behind the (transparent) mark
                  boxShadow: [BoxShadow(color: c.brand.withValues(alpha: glow), blurRadius: 28, spreadRadius: 2)],
                ),
                child: child,
              ),
            ),
          );
        },
        child: const PdfNovaBrandMark(size: 96),
      ),
    );
  }
}

class _TwinklePainter extends CustomPainter {
  _TwinklePainter(this.t, this.color);
  final double t;
  final Color color;
  static const _stars = [(.06, .2, 7.0, 0.0), (.92, .12, 6.0, .3), (.98, .7, 5.0, .55), (.03, .78, 5.0, .75), (.5, .02, 4.0, .15)];

  @override
  void paint(Canvas canvas, Size size) {
    for (final (x, y, r, phase) in _stars) {
      final a = ((t + phase) % 1.0);
      final k = a < .5 ? a * 2 : (1 - a) * 2; // 0 → 1 → 0
      canvas.save();
      canvas.translate(x * size.width, y * size.height);
      canvas.drawPath(sparklePath(r * (.5 + .5 * k)), Paint()..color = color.withValues(alpha: .25 + .7 * k));
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(_TwinklePainter old) => old.t != t;
}

class _Benefits extends StatelessWidget {
  const _Benefits({required this.items});
  final List<String> items;
  @override
  Widget build(BuildContext context) {
    final c = context.pc;
    return PdfNovaCard(
      padding: const EdgeInsets.symmetric(horizontal: PSpace.md, vertical: PSpace.sm),
      child: Column(
        children: [
          for (final b in items)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 7),
              child: Row(
                children: [
                  Container(
                    width: 24,
                    height: 24,
                    decoration: BoxDecoration(color: c.success.withValues(alpha: .14), shape: BoxShape.circle),
                    child: Icon(Icons.check_rounded, size: 16, color: c.success),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: PdfNovaFitText(b, maxLines: 3, minScale: .8, style: PType.titleMd.copyWith(color: c.textPrimary)),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _PlanCard extends StatelessWidget {
  const _PlanCard({required this.offer, required this.selected, required this.onTap, required this.locale, this.savePercent});
  final PlanOffer offer;
  final bool selected;
  final VoidCallback onTap;
  final String locale;
  final int? savePercent;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final c = context.pc;
    final yearly = offer.plan == ProPlan.yearly;
    final (price, detail) = switch (offer.plan) {
      ProPlan.yearly => (
        l.premiumPerYear(offer.price),
        [l.proPerMonthEquivalent(NumberFormat.simpleCurrency(name: offer.currency, locale: locale).format(offer.rawPrice / 12)), if (savePercent != null) l.premiumSave(savePercent!)].join(' • '),
      ),
      ProPlan.monthly => (l.premiumPerMonth(offer.price), null),
      ProPlan.lifetime => (l.proOneTime(offer.price), null),
    };
    final badge = switch (offer.plan) {
      ProPlan.yearly => l.proBestValue,
      ProPlan.lifetime => l.proLaunchOffer,
      _ => null,
    };
    final card = AnimatedContainer(
      duration: PMotion.base,
      padding: const EdgeInsets.all(PSpace.md + 2),
      decoration: BoxDecoration(
        color: selected ? c.card : c.container,
        borderRadius: BorderRadius.circular(PRadius.card),
        border: Border.all(color: selected ? c.brand : (yearly ? c.brand.withValues(alpha: .35) : c.border), width: selected ? 2 : 1),
        boxShadow: selected ? PShadow.bloom(c) : null,
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // The badge moves under the plan name when both don't fit on one line.
                Wrap(
                  spacing: 8,
                  runSpacing: 4,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    PdfNovaFitText(planName(l, offer.plan), style: PType.headlineSm.copyWith(color: c.textPrimary, fontSize: 19)),
                    if (badge != null) PdfNovaTag(badge, tone: yearly ? TagTone.success : TagTone.premium, solid: yearly),
                  ],
                ),
                const SizedBox(height: 4),
                if (offer.intro case final intro?) ...[
                  Text(
                    intro.trialDays != null ? l.proIntroTrial(intro.trialDays!) : l.proIntroFirstYear(intro.firstYear!),
                    key: const Key('premium-intro-offer'),
                    style: PType.titleMd.copyWith(color: c.success, fontSize: 17),
                  ),
                  const SizedBox(height: 2),
                ],
                Text(offer.intro == null ? price : l.proIntroThen(price), style: PType.titleMd.copyWith(color: yearly ? c.brand : c.textPrimary, fontSize: offer.intro == null ? 17 : 15)),
                if (detail != null) ...[const SizedBox(height: 2), Text(detail, style: PType.labelMd.copyWith(color: c.textSecondary))],
                if (offer.intro?.trialDays != null) ...[
                  const SizedBox(height: 2),
                  Text(l.proIntroTrialCharge(price), key: const Key('premium-trial-charge'), style: PType.labelMd.copyWith(color: c.textSecondary)),
                ],
              ],
            ),
          ),
          AnimatedContainer(
            duration: PMotion.base,
            width: 28,
            height: 28,
            decoration: BoxDecoration(shape: BoxShape.circle, color: selected ? c.brandStrong : c.containerHigh),
            child: selected ? const Icon(Icons.check_rounded, color: Colors.white, size: 18) : null,
          ),
        ],
      ),
    );
    return Semantics(
      selected: selected,
      inMutuallyExclusiveGroup: true,
      button: true,
      child: GestureDetector(onTap: onTap, behavior: HitTestBehavior.opaque, child: card),
    );
  }
}

class _ProActiveCard extends StatelessWidget {
  const _ProActiveCard({required this.entitlement, this.upgradeLabel, this.busy = false, required this.onUpgrade});
  final Entitlement entitlement;
  final String? upgradeLabel; // null = no upgrade offered
  final bool busy;
  final VoidCallback onUpgrade;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final c = context.pc;
    final plan = entitlement.plan;
    return PdfNovaCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.verified_rounded, color: c.success),
              const SizedBox(width: 12),
              Expanded(
                child: Text(l.proActive, style: PType.headlineSm.copyWith(color: c.textPrimary)),
              ),
              if (plan != null) PdfNovaTag(planName(l, plan), tone: TagTone.premium),
            ],
          ),
          const SizedBox(height: 6),
          Text(l.settingsPremiumActive, style: PType.bodyMd.copyWith(color: c.textSecondary)),
          // Offline grace: say how long Pro lasts without a new answer from Google Play.
          if (entitlement.verifiedAt case final at? when DateTime.now().difference(at) > const Duration(days: 1))
            _Note(
              key: const Key('premium-offline-grace'),
              icon: Icons.cloud_off_rounded,
              text: l.premiumOfflineGrace(
                DateFormat.yMMMd(Localizations.localeOf(context).toLanguageTag()).format(at),
                DateFormat.yMMMd(Localizations.localeOf(context).toLanguageTag()).format(at.add(EntitlementService.offlineGrace)),
              ),
            ),
          if (upgradeLabel != null)
            Padding(
              padding: const EdgeInsets.only(top: PSpace.sm),
              child: PdfNovaPrimaryButton(key: const Key('premium-switch-yearly'), label: upgradeLabel!, loading: busy, onPressed: busy ? null : onUpgrade),
            ),
          // Subscriptions are managed (cancelled, switched) in Google Play.
          if (plan == ProPlan.monthly || plan == ProPlan.yearly)
            Padding(
              padding: const EdgeInsets.only(top: PSpace.sm),
              child: PdfNovaSecondaryButton(
                label: l.proManage,
                icon: Icons.open_in_new_rounded,
                onPressed: () => launchUrl(Uri.parse('https://play.google.com/store/account/subscriptions?sku=${entitlement.productId}&package=com.pdfnova.android'), mode: LaunchMode.externalApplication),
              ),
            ),
        ],
      ),
    );
  }
}

class _Note extends StatelessWidget {
  const _Note({super.key, required this.icon, required this.text});
  final IconData icon;
  final String text;
  @override
  Widget build(BuildContext context) {
    final c = context.pc;
    return Padding(
      padding: const EdgeInsets.only(top: PSpace.xs),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 16, color: c.textTertiary),
          const SizedBox(width: 8),
          Expanded(
            child: Text(text, style: PType.labelMd.copyWith(color: c.textTertiary)),
          ),
        ],
      ),
    );
  }
}

/// Free vs PDF NOVA Pro, row by row. The Free column describes what the app does today: every tool works, with
/// the operation credits (rewarded ads add more); AI tools unlock with two rewarded ads per use, except Ask PDF and
/// AI Study (Pro only).
class _Comparison extends StatelessWidget {
  const _Comparison({required this.l});
  final AppLocalizations l;

  @override
  Widget build(BuildContext context) {
    final c = context.pc;
    final rows = [
      (l.proRowBasics, l.proCellIncluded, l.proCellIncluded, false),
      (l.proRowAds, l.proCellShown, l.proCellNone, true),
      (l.proRowOperations, l.proCellLimited, l.proCellUnlimited, true),
      (l.proRowRewarded, l.proCellRequired, l.proCellNever, true),
      (l.proRowSigning, l.proCellLimited, l.proCellUnlimited, true),
      (l.proRowOcr, l.proCellLimited, l.proCellUnlimited, true),
      (l.proRowAi, l.proCellAiAds, l.proCellUnlimited, true),
      (l.proRowAiPro, l.proCellNone, l.proCellIncluded, true),
      (l.proRowTools, l.proCellLimited, l.proCellUnlimited, true),
      (l.proRowScanner, l.proCellLimited, l.proCellUnlimited, true),
    ];
    final freeStyle = PType.labelMd.copyWith(color: c.textSecondary, fontWeight: FontWeight.w500);
    final proStyle = PType.labelMd.copyWith(color: c.brand, fontWeight: FontWeight.w700);
    Widget cell(String text, {required bool pro, required bool better}) => Padding(
      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          if (pro && better) ...[Icon(Icons.check_circle_rounded, size: 13, color: c.brand), const SizedBox(width: 3)],
          Flexible(
            child: PdfNovaFitText(text, minScale: .72, textAlign: TextAlign.center, style: pro ? proStyle : freeStyle),
          ),
        ],
      ),
    );
    return PdfNovaCard(
      padding: const EdgeInsets.fromLTRB(PSpace.md, PSpace.md, PSpace.md, PSpace.sm),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(l.proCompareTitle, style: PType.headlineSm.copyWith(color: c.textPrimary)),
          const SizedBox(height: PSpace.sm),
          LayoutBuilder(
            builder: (context, box) {
              // Free and Pro columns are as wide as their longest value ("Unlimited", "2 ads each") at the current text
              // size, up to 26 % / 36 % of the table (Pro is the column people read); the feature column gets the rest
              // and wraps between words.
              final scaler = MediaQuery.textScalerOf(context);
              double widest(Iterable<String> texts, TextStyle style, double extra) =>
                  texts
                      .map(
                        (t) => (TextPainter(
                          text: TextSpan(text: t, style: style),
                          textDirection: Directionality.of(context),
                          textScaler: scaler,
                          maxLines: 1,
                        )..layout()).width,
                      )
                      .fold(0.0, (a, b) => a > b ? a : b) +
                  extra;
              final free = widest([l.proColFree, for (final r in rows) r.$2], freeStyle, 14).clamp(52.0, box.maxWidth * .26);
              final pro = widest([l.proColPro, for (final r in rows) r.$3], proStyle, 30).clamp(64.0, box.maxWidth * .36);
              return Table(
                columnWidths: {0: const FlexColumnWidth(), 1: FixedColumnWidth(free), 2: FixedColumnWidth(pro)},
                defaultVerticalAlignment: TableCellVerticalAlignment.middle,
                children: [
                  TableRow(
                    children: [
                      const SizedBox(),
                      PdfNovaFitText(
                        l.proColFree,
                        textAlign: TextAlign.center,
                        style: PType.labelLg.copyWith(color: c.textSecondary),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(vertical: 6),
                        decoration: BoxDecoration(
                          color: c.brandTint,
                          borderRadius: const BorderRadius.vertical(top: Radius.circular(10)),
                        ),
                        child: PdfNovaFitText(
                          l.proColPro,
                          textAlign: TextAlign.center,
                          style: PType.labelLg.copyWith(color: c.brand, fontWeight: FontWeight.w700),
                        ),
                      ),
                    ],
                  ),
                  for (final (i, (label, free, pro, better)) in rows.indexed)
                    TableRow(
                      decoration: BoxDecoration(
                        border: Border(top: BorderSide(color: c.divider)),
                      ),
                      children: [
                        Padding(
                          padding: const EdgeInsetsDirectional.fromSTEB(0, 10, 6, 10),
                          child: PdfNovaFitText(label, maxLines: 4, minScale: .72, style: PType.bodyMd.copyWith(color: c.textPrimary)),
                        ),
                        cell(free, pro: false, better: better),
                        DecoratedBox(
                          decoration: BoxDecoration(
                            color: c.brandTint,
                            borderRadius: i == rows.length - 1 ? const BorderRadius.vertical(bottom: Radius.circular(10)) : BorderRadius.zero,
                          ),
                          child: cell(pro, pro: true, better: better),
                        ),
                      ],
                    ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}

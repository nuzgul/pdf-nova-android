import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:in_app_purchase/in_app_purchase.dart';

import '../../core/billing/entitlement_service.dart';
import '../../core/config/app_config.dart';
import '../../core/design_system/design_system.dart';
import '../../core/providers.dart';
import '../../core/utilities/l10n_x.dart';

final _productsProvider = FutureProvider.autoDispose<List<ProductDetails>>((ref) async {
  try {
    return await ref.watch(entitlementServiceProvider).loadProducts();
  } catch (_) {
    return const [];
  }
});

/// Stitch "Premium Pro Upgrade". Prices only ever come from Google Play; with no configured products the
/// plans show as unavailable and nothing can be "bought".
class PremiumScreen extends ConsumerStatefulWidget {
  const PremiumScreen({super.key});
  @override
  ConsumerState<PremiumScreen> createState() => _PremiumScreenState();
}

class _PremiumScreenState extends ConsumerState<PremiumScreen> {
  String? _selectedId;
  PurchaseFlowState _flow = PurchaseFlowState.idle;
  StreamSubscription<PurchaseFlowState>? _sub;

  @override
  void initState() {
    super.initState();
    final svc = ref.read(entitlementServiceProvider);
    svc.start();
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
    final premium = ref.watch(isPremiumProvider);
    final products = ref.watch(_productsProvider);
    final list = products.value ?? const <ProductDetails>[];
    final yearly = list.where((p) => p.id == AppConfig.proYearlyId).firstOrNull;
    final monthly = list.where((p) => p.id == AppConfig.proMonthlyId).firstOrNull;
    _selectedId ??= yearly?.id ?? monthly?.id;
    final selected = list.where((p) => p.id == _selectedId).firstOrNull;

    // Savings are computed from real store prices only.
    int? savePercent;
    if (yearly != null && monthly != null && monthly.rawPrice > 0) {
      final pct = (1 - yearly.rawPrice / (monthly.rawPrice * 12)) * 100;
      if (pct >= 1) savePercent = pct.round();
    }

    if (premium && (_flow == PurchaseFlowState.success || _flow == PurchaseFlowState.restored)) {
      return Scaffold(
        body: SafeArea(
          child: PaperlySuccessState(
            title: l.premiumWelcome,
            message: l.premiumWelcomeBody,
            actions: [PaperlyPrimaryButton(label: l.commonContinue, onPressed: () => Navigator.of(context).maybePop())],
          ),
        ),
      );
    }

    final benefits = [
      (Icons.block_rounded, l.premiumBenefitNoAds, l.premiumBenefitNoAdsBody),
      (Icons.all_inclusive_rounded, l.premiumBenefitUnlimited, l.premiumBenefitUnlimitedBody),
      (Icons.psychology_outlined, l.premiumBenefitAi, l.premiumBenefitAiBody),
      (Icons.document_scanner_outlined, l.premiumBenefitOcr, l.premiumBenefitOcrBody),
      (Icons.draw_outlined, l.premiumBenefitSign, l.premiumBenefitSignBody),
    ];

    return Scaffold(
      body: SafeArea(
        child: Stack(
          children: [
            ListView(
              padding: const EdgeInsets.fromLTRB(PSpace.margin, 64, PSpace.margin, PSpace.xl),
              children: [
                Center(
                  child: Container(
                    width: 96,
                    height: 96,
                    decoration: BoxDecoration(color: c.brandStrong, shape: BoxShape.circle, boxShadow: PShadow.bloom(c)),
                    child: const Icon(Icons.workspace_premium_outlined, color: Colors.white, size: 48),
                  ),
                ),
                const SizedBox(height: PSpace.md),
                Center(
                  child: PaperlyTag(l.premiumAccess, icon: Icons.auto_awesome, tone: TagTone.ai),
                ),
                const SizedBox(height: PSpace.md),
                Text(
                  l.premiumHeadline,
                  textAlign: TextAlign.center,
                  style: PType.displayLg.copyWith(color: c.textPrimary, fontSize: 34, height: 1.15),
                ),
                const SizedBox(height: PSpace.sm),
                Text(
                  l.premiumSub,
                  textAlign: TextAlign.center,
                  style: PType.bodyLg.copyWith(color: c.textSecondary),
                ),
                const SizedBox(height: PSpace.lg),
                for (final (icon, title, body) in benefits)
                  Padding(
                    padding: const EdgeInsets.only(bottom: PSpace.gutterSm),
                    child: PaperlyCard(
                      padding: const EdgeInsets.all(PSpace.md + 2),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          PaperlyIconTile(icon: icon, color: c.brand, size: 48),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Flexible(
                                      child: Text(title, style: PType.titleMd.copyWith(color: c.textPrimary, fontSize: 17)),
                                    ),
                                    const SizedBox(width: 6),
                                    Icon(Icons.check_circle_outline_rounded, size: 18, color: c.brand),
                                  ],
                                ),
                                const SizedBox(height: 4),
                                Text(body, style: PType.bodyMd.copyWith(color: c.textSecondary)),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                const SizedBox(height: PSpace.md),
                if (premium)
                  PaperlyCard(
                    child: Row(
                      children: [
                        Icon(Icons.verified_rounded, color: c.success),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(l.settingsPremiumActive, style: PType.titleMd.copyWith(color: c.textPrimary)),
                        ),
                      ],
                    ),
                  )
                else if (products.isLoading)
                  const Padding(
                    padding: EdgeInsets.all(24),
                    child: Center(child: CircularProgressIndicator()),
                  )
                else if (list.isEmpty)
                  PaperlyCard(
                    color: c.container,
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(Icons.info_outline_rounded, color: c.textSecondary),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(l.premiumUnavailable, style: PType.bodyMd.copyWith(color: c.textSecondary)),
                        ),
                      ],
                    ),
                  )
                else ...[
                  if (yearly != null)
                    _PlanCard(
                      title: l.premiumYearly,
                      price: l.premiumPerYear(yearly.price),
                      badge: savePercent == null ? null : l.premiumSave(savePercent),
                      selected: _selectedId == yearly.id,
                      onTap: () => setState(() => _selectedId = yearly.id),
                    ),
                  if (monthly != null) ...[
                    const SizedBox(height: PSpace.gutterSm),
                    _PlanCard(title: l.premiumMonthly, price: l.premiumPerMonth(monthly.price), selected: _selectedId == monthly.id, onTap: () => setState(() => _selectedId = monthly.id)),
                  ],
                ],
                const SizedBox(height: PSpace.md),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.shield_outlined, size: 16, color: c.textTertiary),
                    const SizedBox(width: 8),
                    Flexible(
                      child: Text(
                        l.premiumCancelAnytime,
                        textAlign: TextAlign.center,
                        style: PType.labelMd.copyWith(color: c.textTertiary),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: PSpace.lg),
                if (!premium)
                  PaperlyPrimaryButton(
                    label: _flow == PurchaseFlowState.pending ? l.premiumProcessing : l.premiumSubscribe,
                    loading: _flow == PurchaseFlowState.pending,
                    trailing: const Icon(Icons.arrow_forward_rounded, color: Colors.white),
                    onPressed: selected == null ? null : () => ref.read(entitlementServiceProvider).buy(selected),
                  ),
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
                TextButton(
                  onPressed: () => Navigator.of(context).maybePop(),
                  child: Text(premium ? l.commonClose : l.premiumContinueFree, style: PType.labelLg.copyWith(color: c.textPrimary)),
                ),
              ],
            ),
            Positioned(
              top: 4,
              left: 8,
              right: PSpace.md,
              child: Row(
                children: [
                  PaperlyIconButton(icon: Icons.close_rounded, tooltip: l.commonClose, color: c.textPrimary, onPressed: () => Navigator.of(context).maybePop()),
                  const Spacer(),
                  TextButton(onPressed: _flow == PurchaseFlowState.pending ? null : () => ref.read(entitlementServiceProvider).restore(), child: Text(l.premiumRestore)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PlanCard extends StatelessWidget {
  const _PlanCard({required this.title, required this.price, required this.selected, required this.onTap, this.badge});
  final String title;
  final String price;
  final String? badge;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.pc;
    return Semantics(
      selected: selected,
      inMutuallyExclusiveGroup: true,
      child: PaperlyCard(
        onTap: onTap,
        selected: selected,
        color: selected ? c.card : c.container,
        padding: const EdgeInsets.all(PSpace.md + 4),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(title, style: PType.headlineSm.copyWith(color: c.textPrimary, fontSize: 20)),
                      if (badge != null) ...[const SizedBox(width: 8), PaperlyTag(badge!, tone: TagTone.success, solid: true)],
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(price, style: PType.bodyMd.copyWith(color: c.textSecondary)),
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
      ),
    );
  }
}

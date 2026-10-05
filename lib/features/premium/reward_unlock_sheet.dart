import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/ads/ad_provider.dart';
import '../../core/analytics/analytics.dart';
import '../../core/config/app_config.dart';
import '../../core/design_system/design_system.dart';
import '../../core/providers.dart';
import '../../core/utilities/l10n_x.dart';

enum _Phase { offer, loading, granted, dismissed, unavailable }

/// PDF NOVA's UX around a rewarded ad (Stitch "30-Sec In-App Interstitial" reference). The ad itself —
/// duration, skip timing, close button — belongs to Google Mobile Ads; this sheet never simulates it.
/// Credits are granted only from the SDK's onUserEarnedReward via an idempotent token.
/// Returns true when the user now has credits and the pending export can continue.
Future<bool> showRewardUnlock(BuildContext context) async {
  final r = await showPdfNovaSheet<bool>(context, builder: (_) => const _RewardUnlockSheet());
  return r ?? false;
}

class _RewardUnlockSheet extends ConsumerStatefulWidget {
  const _RewardUnlockSheet();
  @override
  ConsumerState<_RewardUnlockSheet> createState() => _RewardUnlockSheetState();
}

class _RewardUnlockSheetState extends ConsumerState<_RewardUnlockSheet> {
  _Phase _phase = _Phase.offer;

  Future<void> _watch() async {
    if (_phase == _Phase.loading) return; // one ad request at a time
    setState(() => _phase = _Phase.loading);
    final consent = ref.read(consentServiceProvider);
    if (!consent.canRequestAds) {
      try {
        await consent.gatherAndInitialize();
      } catch (_) {}
    }
    final outcome = await ref.read(adProviderProvider).showRewarded();
    // An interstitial must not follow a rewarded ad straight away (docs/ADS.md).
    if (outcome is RewardEarned || outcome is RewardDismissed) ref.read(monetizationCoordinatorProvider).onRewardedShown();
    if (!mounted) return;
    switch (outcome) {
      case RewardEarned(:final token):
        await ref.read(creditRepositoryProvider).grantReward(token);
        Analytics.log(AnalyticsEvent.rewardedAdCompleted);
        if (mounted) setState(() => _phase = _Phase.granted);
      case RewardDismissed():
        setState(() => _phase = _Phase.dismissed);
      case RewardUnavailable():
        setState(() => _phase = _Phase.unavailable);
      case RewardBusy():
        setState(() => _phase = _Phase.loading);
    }
  }

  void _premium() {
    Navigator.pop(context, false);
    context.push('/premium');
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final c = context.pc;
    final adFootnote = Container(
      margin: const EdgeInsets.only(top: PSpace.md),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(color: c.container, borderRadius: BorderRadius.circular(PRadius.pill)),
      child: Row(
        children: [
          Icon(Icons.lock_outline_rounded, size: 18, color: c.brand),
          const SizedBox(width: 10),
          Expanded(
            child: Text(l.rewardFootnote, style: PType.labelMd.copyWith(color: c.textSecondary)),
          ),
        ],
      ),
    );
    return switch (_phase) {
      _Phase.offer => PdfNovaSheetBody(
        icon: Icons.lock_open_rounded,
        title: l.rewardTitle,
        message: l.rewardBody(AppConfig.creditsPerReward),
        child: adFootnote,
        primary: PdfNovaPrimaryButton(label: l.rewardWatch(AppConfig.creditsPerReward), icon: Icons.play_circle_outline_rounded, onPressed: _watch),
        secondary: Row(
          children: [
            Expanded(
              child: PdfNovaSecondaryButton(label: l.rewardViewPremium, icon: Icons.workspace_premium_outlined, onPressed: _premium),
            ),
            const SizedBox(width: PSpace.sm),
            Expanded(
              child: PdfNovaSecondaryButton(label: l.commonCancel, onPressed: () => Navigator.pop(context, false)),
            ),
          ],
        ),
      ),
      _Phase.loading => SizedBox(
        height: 280,
        child: PdfNovaProgressView(title: l.rewardLoading, detail: l.rewardLoadingBody),
      ),
      _Phase.granted => PdfNovaSheetBody(
        icon: Icons.celebration_outlined,
        iconColor: c.success,
        title: l.rewardGranted(AppConfig.creditsPerReward),
        message: l.rewardGrantedBody,
        primary: PdfNovaPrimaryButton(label: l.commonContinue, onPressed: () => Navigator.pop(context, true)),
      ),
      _Phase.dismissed => PdfNovaSheetBody(
        icon: Icons.info_outline_rounded,
        title: l.rewardDismissed,
        message: l.rewardDismissedBody,
        primary: PdfNovaPrimaryButton(label: l.commonRetry, onPressed: _watch),
        secondary: PdfNovaSecondaryButton(label: l.commonCancel, onPressed: () => Navigator.pop(context, false)),
      ),
      _Phase.unavailable => PdfNovaSheetBody(
        icon: Icons.signal_wifi_statusbar_connected_no_internet_4_outlined,
        iconColor: c.warning,
        title: l.errAdUnavailable,
        message: l.rewardUnavailableBody,
        primary: PdfNovaPrimaryButton(label: l.commonRetry, onPressed: _watch),
        secondary: Row(
          children: [
            Expanded(
              child: PdfNovaSecondaryButton(label: l.rewardViewPremium, onPressed: _premium),
            ),
            const SizedBox(width: PSpace.sm),
            Expanded(
              child: PdfNovaSecondaryButton(label: l.commonCancel, onPressed: () => Navigator.pop(context, false)),
            ),
          ],
        ),
      ),
    };
  }
}

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/ads/rewards.dart';
import '../../core/config/app_config.dart';
import '../../core/design_system/design_system.dart';
import '../../core/providers.dart';
import '../../core/utilities/l10n_x.dart';

/// PDF NOVA's UX around a rewarded ad (Stitch "30-Sec In-App Interstitial" reference). The ad itself —
/// duration, skip timing, close button — belongs to Google Mobile Ads; this sheet never simulates it.
/// Operations are granted only when the server verified AdMob's callback for this ad ([RewardedFlow],
/// docs/ads/SSV_PROTOCOL.md): the free allowance is then reset to 3.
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
  RewardStatus? _result; // null = the offer
  bool _loading = false;
  bool _retryWait = false; // after a no-fill: Retry waits out the backoff (no request spam)
  Timer? _retryTimer;

  @override
  void dispose() {
    _retryTimer?.cancel();
    super.dispose();
  }

  Future<void> _watch() async {
    if (_loading) return; // one ad request at a time
    setState(() => _loading = true);
    final consent = ref.read(consentServiceProvider);
    if (!consent.canRequestAds) {
      try {
        await consent.gatherAndInitialize();
      } catch (_) {}
    }
    final flow = ref.read(rewardedFlowProvider);
    final r = await flow.run(RewardKind.documents);
    if (!mounted) return;
    final wait = flow.retryIn(RewardKind.documents);
    setState(() {
      _loading = false;
      _result = r.status;
      _retryWait = wait > Duration.zero;
    });
    _retryTimer?.cancel();
    if (_retryWait) _retryTimer = Timer(wait, () => mounted ? setState(() => _retryWait = false) : null);
  }

  void _premium() {
    Navigator.pop(context, false);
    context.push('/premium');
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final c = context.pc;
    const n = AppConfig.creditsPerReward;
    if (_loading) {
      return SizedBox(
        height: 280,
        child: PdfNovaProgressView(title: l.rewardLoading, detail: l.rewardLoadingBody),
      );
    }
    final cancelRow = Row(
      children: [
        Expanded(
          child: PdfNovaSecondaryButton(label: l.rewardViewPremium, icon: Icons.workspace_premium_outlined, onPressed: _premium),
        ),
        const SizedBox(width: PSpace.sm),
        Expanded(
          child: PdfNovaSecondaryButton(label: l.commonCancel, onPressed: () => Navigator.pop(context, false)),
        ),
      ],
    );
    final result = _result;
    if (result == null) {
      return PdfNovaSheetBody(
        icon: Icons.lock_open_rounded,
        title: l.rewardTitle,
        message: l.rewardOfferDocs(n),
        child: Container(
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
        ),
        primary: PdfNovaPrimaryButton(label: l.rewardWatch(n), icon: Icons.play_circle_outline_rounded, onPressed: _watch),
        secondary: cancelRow,
      );
    }
    if (result == RewardStatus.granted) {
      return PdfNovaSheetBody(
        icon: Icons.celebration_outlined,
        iconColor: c.success,
        title: l.rewardDocsUnlocked(n),
        message: l.rewardGrantedBody,
        primary: PdfNovaPrimaryButton(label: l.commonContinue, onPressed: () => Navigator.pop(context, true)),
      );
    }
    final (icon, title, message) = switch (result) {
      RewardStatus.dismissed => (Icons.info_outline_rounded, l.rewardDismissed, l.rewardDismissedBody),
      RewardStatus.offline => (Icons.wifi_off_rounded, l.rewardOffline, null),
      RewardStatus.verifying => (Icons.hourglass_top_rounded, l.rewardVerifying, null),
      RewardStatus.rejected || RewardStatus.duplicate => (Icons.info_outline_rounded, l.rewardRejected, null),
      _ => (Icons.signal_wifi_statusbar_connected_no_internet_4_outlined, l.rewardAdNotNow, l.rewardUnavailableBody),
    };
    return PdfNovaSheetBody(
      icon: icon,
      iconColor: result == RewardStatus.dismissed ? null : c.warning,
      title: title,
      message: message,
      primary: PdfNovaPrimaryButton(label: result == RewardStatus.verifying ? l.rewardCheckAgain : l.commonRetry, onPressed: _retryWait ? null : _watch),
      secondary: cancelRow,
    );
  }
}

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/config/app_config.dart';
import '../../core/design_system/design_system.dart';
import '../../core/providers.dart';
import '../../core/utilities/l10n_x.dart';

/// "Your Paperly": there is no account (spec §62) — this shows plan, remaining free operations and the
/// privacy promise, with a path to Premium.
Future<void> showProfileSheet(BuildContext context, WidgetRef ref) {
  return showPaperlySheet<void>(context, builder: (ctx) => const _ProfileSheet());
}

class _ProfileSheet extends ConsumerWidget {
  const _ProfileSheet();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final c = context.pc;
    final premium = ref.watch(isPremiumProvider);
    final credits = ref.watch(creditsProvider).value?.credits ?? AppConfig.freeCreditsOnInstall;
    return PaperlySheetBody(
      title: l.profileTitle,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          PaperlyCard(
            child: Row(
              children: [
                const PaperlyBrandMark(size: 48),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text(premium ? l.profilePlanPremium : l.profilePlanFree, style: PType.titleMd.copyWith(color: c.textPrimary)),
                          if (premium) ...[const SizedBox(width: 8), const PaperlyPremiumBadge()],
                        ],
                      ),
                      const SizedBox(height: 2),
                      Text(premium ? l.settingsPremiumActive : l.profileCredits(credits), style: PType.bodySm.copyWith(color: c.textSecondary)),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: PSpace.md),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(Icons.verified_user_outlined, color: c.success, size: 20),
              const SizedBox(width: 10),
              Expanded(
                child: Text(l.profileNoAccount, style: PType.bodyMd.copyWith(color: c.textSecondary)),
              ),
            ],
          ),
        ],
      ),
      primary: premium
          ? null
          : PaperlyPrimaryButton(
              label: l.settingsUpgrade,
              icon: Icons.workspace_premium_outlined,
              onPressed: () {
                Navigator.pop(context);
                context.push('/premium');
              },
            ),
      secondary: PaperlySecondaryButton(label: l.commonClose, onPressed: () => Navigator.pop(context)),
    );
  }
}

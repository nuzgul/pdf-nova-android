import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/design_system/design_system.dart';
import '../../core/providers.dart';
import '../../core/utilities/l10n_x.dart';
import 'profile_sheet.dart';

/// Top bar of the four main tabs: brand, ✦ UPGRADE (free) or PRO badge (Premium), search, profile.
class MainTopBar extends ConsumerWidget implements PreferredSizeWidget {
  const MainTopBar({super.key, required this.section});
  final String section;

  @override
  Size get preferredSize => const Size.fromHeight(64);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final premium = ref.watch(isPremiumProvider);
    return PaperlyTopBar(
      section: section,
      cta: premium
          ? Semantics(label: l.settingsPremiumActive, excludeSemantics: true, child: const PaperlyPremiumBadge())
          : PaperlyUpgradeCta(label: l.topUpgrade, semanticLabel: l.topUpgradeSemantics, onPressed: () => context.push('/premium')),
      profileTooltip: l.profileTooltip,
      onSearch: () => context.push('/search'),
      onProfile: () => showProfileSheet(context, ref),
    );
  }
}

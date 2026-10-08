import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../core/design_system/design_system.dart';
import '../core/providers.dart';
import '../core/utilities/l10n_x.dart';
import '../features/ads/ad_slot.dart';
import '../features/ads/compact_ad_panel.dart';

/// Home / Files / Tools / Settings. Phones: frosted bottom dock (Stitch). ≥840dp: navigation rail
/// so the bar never stretches across a tablet.
class PdfNovaShell extends ConsumerWidget {
  const PdfNovaShell({super.key, required this.navigationShell});
  final StatefulNavigationShell navigationShell;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    void go(int i) {
      final switching = i != navigationShell.currentIndex;
      navigationShell.goBranch(i, initialLocation: !switching);
      // Moving between main tabs is a safe transition: nothing is being processed or edited there. Not while the
      // keyboard is up (the user is typing, e.g. a search): a due ad then waits for the next transition.
      if (switching && MediaQuery.viewInsetsOf(context).bottom == 0) ref.read(monetizationCoordinatorProvider).atSafeTransition('tab').ignore();
    }

    final l = context.l10n;
    final items = [
      (Icons.grid_view_outlined, Icons.grid_view_rounded, l.navHome),
      (Icons.folder_copy_outlined, Icons.folder_copy_rounded, l.navFiles),
      (Icons.auto_fix_high_outlined, Icons.auto_fix_high_rounded, l.navTools),
      (Icons.tune_outlined, Icons.tune_rounded, l.navSettings),
    ];
    final wide = MediaQuery.sizeOf(context).width >= 840;
    if (wide) {
      return Scaffold(
        body: Row(
          children: [
            SafeArea(
              child: NavigationRail(
                selectedIndex: navigationShell.currentIndex,
                onDestinationSelected: go,
                labelType: NavigationRailLabelType.all,
                leading: const Padding(padding: EdgeInsets.symmetric(vertical: 16), child: PdfNovaBrandMark(size: 40)),
                destinations: [for (final (icon, sel, label) in items) NavigationRailDestination(icon: Icon(icon), selectedIcon: Icon(sel), label: Text(label))],
              ),
            ),
            VerticalDivider(width: 1, color: context.pc.divider),
            Expanded(child: navigationShell),
          ],
        ),
      );
    }
    // Free plan: the reserved ad slot of Home, Files and Tools (round 8 #64) and, on Settings only, the compact ad
    // panel sit above the dock, never over it; while either shows, the page ends above it instead of scrolling under
    // it, so the ad never covers content. Pro: neither, and the page runs under the glass dock as designed.
    final premium = ref.watch(isPremiumProvider);
    final slotTab = navigationShell.currentIndex < 3;
    final slotShown = !premium && slotTab && ref.watch(adSlotFilledProvider);
    return ValueListenableBuilder<bool>(
      valueListenable: compactAdVisible,
      builder: (context, adShown, _) => Scaffold(
        extendBody: !adShown && !slotShown,
        body: Listener(onPointerDown: (_) => noteUserActivity(), onPointerMove: (_) => noteUserActivity(), child: navigationShell),
        bottomNavigationBar: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (!premium) AdSlot(show: slotTab),
            if (!premium) CompactAdPanel(enabled: !slotTab),
            _GlassDock(index: navigationShell.currentIndex, onTap: go, items: items),
          ],
        ),
      ),
    );
  }
}

class _GlassDock extends StatelessWidget {
  const _GlassDock({required this.index, required this.onTap, required this.items});
  final int index;
  final ValueChanged<int> onTap;
  final List<(IconData, IconData, String)> items;

  @override
  Widget build(BuildContext context) {
    final c = context.pc;
    return ClipRect(
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
        child: Container(
          decoration: BoxDecoration(
            color: c.glass,
            border: Border(top: BorderSide(color: c.border)),
          ),
          child: SafeArea(
            top: false,
            child: SizedBox(
              height: 68,
              child: Row(
                children: [
                  for (var i = 0; i < items.length; i++)
                    Expanded(
                      child: Semantics(
                        selected: i == index,
                        button: true,
                        label: items[i].$3,
                        excludeSemantics: true,
                        onTap: () => onTap(i),
                        child: InkResponse(
                          onTap: () => onTap(i),
                          radius: 40,
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              AnimatedSwitcher(
                                duration: PMotion.fast,
                                child: Icon(i == index ? items[i].$2 : items[i].$1, key: ValueKey(i == index), color: i == index ? c.brand : c.textSecondary, size: 26),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                items[i].$3,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: PType.labelMd.copyWith(fontSize: 13, color: i == index ? c.brand : c.textSecondary, fontWeight: i == index ? FontWeight.w600 : FontWeight.w500),
                              ),
                              const SizedBox(height: 3),
                              AnimatedContainer(
                                duration: PMotion.base,
                                width: i == index ? 16 : 0,
                                height: 3,
                                decoration: BoxDecoration(color: c.brand, borderRadius: BorderRadius.circular(PRadius.pill)),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

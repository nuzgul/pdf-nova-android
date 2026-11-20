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

  /// Height of the floating capsule (N1); the dock adds [_margin] around it.
  static const height = 70.0;
  static const _margin = EdgeInsets.fromLTRB(12, 4, 12, 6);

  @override
  Widget build(BuildContext context) {
    final c = context.pc;
    const shape = BorderRadius.all(Radius.circular(PRadius.pill));
    // N1: a frosted capsule floating above the phone's own navigation area, inset from the edges, with a shadow tinted
    // by the brand colour. N2: one translucent rounded square (with a dot under the label) slides to the active tab.
    // V11 fallback on Android: a live blur under the dock cost ~15 ms of raster on every frame where Home moves
    // (Redmi Note 13, 2026-11-20: back to Home 22.7 -> 8.3 ms, 34 of 36 frames over budget -> 5 of 51), so Android
    // gets a 98 % opaque fill (94 % let text scrolled under it ghost behind the labels); iOS keeps the frosted glass.
    final frosted = Theme.of(context).platform == TargetPlatform.iOS;
    return SafeArea(
      top: false,
      child: Padding(
        padding: _margin,
        child: DecoratedBox(
          decoration: BoxDecoration(
            borderRadius: shape,
            boxShadow: [
              BoxShadow(color: c.brand.withValues(alpha: .18), blurRadius: 24, offset: const Offset(0, 8), spreadRadius: -4),
              BoxShadow(color: c.shadow.withValues(alpha: .08), blurRadius: 6, offset: const Offset(0, 2)),
            ],
          ),
          child: ClipRRect(
            borderRadius: shape,
            child: BackdropFilter(
              enabled: frosted,
              filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
              child: Container(
                height: height,
                decoration: BoxDecoration(color: frosted ? c.glass : c.glass.withValues(alpha: .98), borderRadius: shape, border: Border.all(color: c.border)),
                child: LayoutBuilder(
                  builder: (context, box) {
                    final slot = box.maxWidth / items.length;
                    return Stack(
                      children: [
                        AnimatedPositionedDirectional(
                          key: const Key('dockIndicator'),
                          duration: PMotion.of(context, PMotion.tabSlide),
                          curve: Curves.easeOutCubic,
                          start: slot * index + 5,
                          width: slot - 10,
                          top: 5,
                          bottom: 5,
                          child: DecoratedBox(
                            decoration: BoxDecoration(color: c.brand.withValues(alpha: .12), borderRadius: BorderRadius.circular(22)),
                            child: Align(
                              alignment: const Alignment(0, 1),
                              child: Padding(
                                padding: const EdgeInsets.only(bottom: 3),
                                child: Container(width: 4, height: 4, decoration: BoxDecoration(color: c.brand, shape: BoxShape.circle)),
                              ),
                            ),
                          ),
                        ),
                        Row(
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
                                        const SizedBox(height: 3),
                                        Text(
                                          items[i].$3,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: PType.labelMd.copyWith(fontSize: 13, color: i == index ? c.brand : c.textSecondary, fontWeight: i == index ? FontWeight.w600 : FontWeight.w500),
                                        ),
                                        const SizedBox(height: 7),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ],
                    );
                  },
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

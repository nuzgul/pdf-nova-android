import 'package:flutter/material.dart';

import '../../core/design_system/design_system.dart';
import '../../core/utilities/l10n_x.dart';
import 'tool_scaffold.dart' show DocumentFocus;

/// The page area of every page tool (owner, round 9 #1–5, #33): the page gets all the room, everything else floats
/// over it and reserves no height —
/// - top-right corner: the page counter ("4 / 12", "1 / 1") and the [DocumentFullscreenControl];
/// - multi-page documents: the side navigation, vertically centred on the left and right edges: "‹ 3" goes back,
///   "5 ›" goes forward, the direction that is not available is faint (no row under the page any more).
/// [child] is the page itself (usually a PinchZoomArea); its pinch hint parks below the corner controls.
class DocumentCanvas extends StatelessWidget {
  const DocumentCanvas({super.key, required this.child, this.page = 0, this.count = 1, this.onPage, this.counter = true, this.expand = true});

  final Widget child;

  /// Zero-based page shown, and the document's page count.
  final int page;
  final int count;

  /// Null: no navigation (the tool shows a single page or scrolls through them itself).
  final ValueChanged<int>? onPage;

  /// The "n / N" chip in the top-right corner.
  final bool counter;

  /// True: the canvas fills the space it is given (a page area). False: it takes [child]'s height, for a page of text in
  /// a scrolling list (Compare); the side navigation stays centred on it.
  final bool expand;

  @override
  Widget build(BuildContext context) {
    final nav = onPage != null && count > 1;
    final p = count <= 0 ? 0 : page.clamp(0, count - 1);
    return Stack(
      fit: expand ? StackFit.expand : StackFit.loose,
      children: [
        // The page is drawn in page points: text previews on it (Add Text, stamps, page numbers, headers…) must not grow
        // with the system font size, or they stop matching the export (QA-007: 15 % wider at 1.15× font).
        MediaQuery.withNoTextScaling(child: child),
        if (nav) ...[
          Positioned.fill(
            child: Align(
              alignment: AlignmentDirectional.centerStart,
              child: _SideNav(key: const ValueKey('page-nav-prev'), forward: false, number: p < 1 ? 1 : p, enabled: p > 0, onTap: () => onPage!(p - 1)),
            ),
          ),
          Positioned.fill(
            child: Align(
              alignment: AlignmentDirectional.centerEnd,
              child: _SideNav(key: const ValueKey('page-nav-next'), forward: true, number: p + 2 > count ? count : p + 2, enabled: p < count - 1, onTap: () => onPage!(p + 1)),
            ),
          ),
        ],
        PositionedDirectional(
          top: 4,
          end: 4,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Information only: touches pass through to the page (Header & Footer's top-right zone sits under it).
              if (counter && count > 0) IgnorePointer(child: _CounterChip(page: p, count: count)),
              const DocumentFullscreenControl(),
            ],
          ),
        ),
      ],
    );
  }
}

/// The one full-screen / exit control of the page tools (owner, round 9 #1): it sits on the page canvas, top-right,
/// and stays there in full screen as the way out. Hidden when the enclosing tool has no full-screen mode.
class DocumentFullscreenControl extends StatelessWidget {
  const DocumentFullscreenControl({super.key});

  @override
  Widget build(BuildContext context) {
    final focus = DocumentFocus.of(context);
    final toggle = focus?.onToggle;
    if (toggle == null) return const SizedBox.shrink();
    final active = focus!.active;
    final l = context.l10n;
    final c = context.pc;
    return Semantics(
      button: true,
      label: active ? l.docFocusExit : l.docFocusEnter,
      excludeSemantics: true,
      onTap: toggle,
      child: Tooltip(
        message: active ? l.docFocusExit : l.docFocusEnter,
        child: GestureDetector(
          key: Key(active ? 'doc-focus-exit' : 'doc-focus'),
          behavior: HitTestBehavior.opaque,
          onTap: toggle,
          // A 34 dp disc in a 48 dp target (the app's a11y minimum).
          child: Padding(
            padding: const EdgeInsets.all(7),
            child: DecoratedBox(
              decoration: BoxDecoration(color: c.card.withValues(alpha: .9), shape: BoxShape.circle, border: Border.all(color: c.border), boxShadow: PShadow.raised(c)),
              child: SizedBox.square(
                dimension: 34,
                child: Icon(active ? Icons.fullscreen_exit_rounded : Icons.fullscreen_rounded, size: 22, color: c.textPrimary),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _CounterChip extends StatelessWidget {
  const _CounterChip({required this.page, required this.count});
  final int page, count;

  @override
  Widget build(BuildContext context) {
    final c = context.pc;
    return Semantics(
      label: context.l10n.commonPageOf(page + 1, count),
      excludeSemantics: true,
      child: Container(
        key: const ValueKey('page-counter'),
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
        decoration: BoxDecoration(color: c.card.withValues(alpha: .85), borderRadius: BorderRadius.circular(PRadius.pill), border: Border.all(color: c.border)),
        child: Text(
          '${page + 1} / $count',
          style: PType.labelSm.copyWith(color: c.textSecondary, fontWeight: FontWeight.w600, fontFeatures: const [FontFeature.tabularFigures()]),
        ),
      ),
    );
  }
}

/// "‹ 3" / "5 ›": a compact floating tab on the page's edge, full opacity when that page exists, faint when not.
class _SideNav extends StatelessWidget {
  const _SideNav({super.key, required this.forward, required this.number, required this.enabled, required this.onTap});
  final bool forward;
  final int number;
  final bool enabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final c = context.pc;
    final rtl = Directionality.of(context) == TextDirection.rtl;
    // Chevrons point the way the page turns on screen: start side = previous.
    final icon = Icon(forward != rtl ? Icons.chevron_right_rounded : Icons.chevron_left_rounded, size: 20, color: c.brandStrong);
    final label = Text(
      '$number',
      style: PType.labelLg.copyWith(color: c.textPrimary, fontWeight: FontWeight.w700, fontFeatures: const [FontFeature.tabularFigures()]),
    );
    return Semantics(
      button: true,
      enabled: enabled,
      label: '${forward ? l.editNextPage : l.editPrevPage}, $number',
      excludeSemantics: true,
      onTap: enabled ? onTap : null,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: enabled ? onTap : null,
        // Drawn ~30 × 40 dp, touched 44 × 56 dp.
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
          child: AnimatedOpacity(
            opacity: enabled ? 1 : .35,
            duration: PMotion.fast,
            child: Container(
              padding: EdgeInsetsDirectional.only(start: forward ? 8 : 2, end: forward ? 2 : 8, top: 8, bottom: 8),
              decoration: BoxDecoration(
                color: c.card.withValues(alpha: .88),
                borderRadius: BorderRadius.circular(PRadius.pill),
                border: Border.all(color: c.border),
                boxShadow: enabled ? PShadow.raised(c) : null,
              ),
              child: Row(mainAxisSize: MainAxisSize.min, children: forward ? [label, icon] : [icon, label]),
            ),
          ),
        ),
      ),
    );
  }
}

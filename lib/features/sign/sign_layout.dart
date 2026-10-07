import 'package:flutter/material.dart';

import '../../core/design_system/design_system.dart';
import '../tools/tool_scaffold.dart' show DocumentFocus;

/// Sign PDF's layout: the page preview on top, the signing panel below it.
/// - The panel is exactly as tall as what it shows: no space is kept for a signature pad that isn't open. Opening
///   the pad (or any taller content) grows the panel smoothly and the preview gives up that room; closing it gives
///   the room back.
/// - Placing ([placing]): the panel contracts to a slim bar ([compact]) so the page preview is as large as possible.
/// - On short screens the panel stops at [maxPanelFor] and its content scrolls (the pad itself never scrolls:
///   strokes belong to the pad).
class SignLayout extends StatelessWidget {
  const SignLayout({super.key, required this.placing, required this.preview, required this.pageBar, required this.full, required this.compact, this.duration = const Duration(milliseconds: 320)});

  final bool placing;
  final Widget preview;
  final Widget pageBar;
  final Widget full;
  final Widget compact;
  final Duration duration;

  /// Tallest the panel gets in a body of height [h]: the page preview with its page bar keeps about 30 % of [h],
  /// between 140 and 220 px (a small phone with large text still gets a usable panel).
  static double maxPanelFor(double h) => (h - (h * .3).clamp(140.0, 220.0)).clamp(100.0, double.infinity);

  @override
  Widget build(BuildContext context) {
    final c = context.pc;
    // Reduced motion: a 1 ms resize is instant to the eye; a zero duration makes AnimatedSize jump inside its own layout
    // (a framework assertion) when the panel changes size.
    final t = MediaQuery.disableAnimationsOf(context) ? const Duration(milliseconds: 1) : duration;
    return LayoutBuilder(
      builder: (context, box) => Column(
        children: [
          // The page navigator floats over the bottom of the page instead of taking a row (owner, round 8 #45).
          Expanded(
            child: Stack(
              children: [
                Positioned.fill(child: preview),
                Positioned(left: 0, right: 0, bottom: 4, child: pageBar),
              ],
            ),
          ),
          if (!DocumentFocus.activeOf(context))
          ConstrainedBox(
            constraints: BoxConstraints(maxHeight: maxPanelFor(box.maxHeight)),
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: c.card,
                boxShadow: PShadow.modal(c),
                borderRadius: const BorderRadius.vertical(top: Radius.circular(PRadius.sheet)),
              ),
              child: ClipRRect(
                borderRadius: const BorderRadius.vertical(top: Radius.circular(PRadius.sheet)),
                child: AnimatedSize(
                  duration: t,
                  curve: Curves.easeInOutCubic,
                  alignment: Alignment.topCenter,
                  child: SingleChildScrollView(
                    physics: const ClampingScrollPhysics(),
                    child: AnimatedSwitcher(
                      duration: t,
                      switchInCurve: Curves.easeOut,
                      switchOutCurve: Curves.easeIn,
                      layoutBuilder: (current, previous) => Stack(alignment: Alignment.topCenter, children: [...previous, ?current]),
                      child: KeyedSubtree(key: ValueKey(placing ? 'sign-layout-compact' : 'sign-layout-full'), child: placing ? compact : full),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

import 'package:flutter/material.dart';

import '../../core/design_system/design_system.dart';

/// Sign PDF's two layouts, with a smooth hand-over between them.
/// - Signing: the page preview is small and the signing panel ([full]) takes about two thirds of the space, so the
///   signature pad is large enough for a finger or stylus.
/// - Placing ([placing]): the panel contracts to a slim bar ([compact]) while the page preview expands to show the
///   placed signature with its handles.
/// The panel's height animates ([duration]); the outgoing content fades while it's clipped, so nothing jumps.
class SignLayout extends StatelessWidget {
  const SignLayout({
    super.key,
    required this.placing,
    required this.preview,
    required this.pageBar,
    required this.full,
    required this.compact,
    this.duration = const Duration(milliseconds: 320),
  });

  final bool placing;
  final Widget preview;
  final Widget pageBar;
  final Widget full;
  final Widget compact;
  final Duration duration;

  static const compactHeight = 86.0;

  /// Height of the signing panel for a body of height [h]: ~68 %, leaving at least 150 for the page and its bar.
  static double fullHeightFor(double h) => (h * .68).clamp(0.0, (h - 150).clamp(0.0, double.infinity)).toDouble();

  @override
  Widget build(BuildContext context) {
    final c = context.pc;
    final t = MediaQuery.disableAnimationsOf(context) ? Duration.zero : duration;
    return LayoutBuilder(
      builder: (context, box) {
        final fullH = fullHeightFor(box.maxHeight);
        final height = placing ? compactHeight : fullH;
        Widget pinned(Widget child, double h, String key) => KeyedSubtree(
          key: ValueKey(key),
          // Laid out at its own final height and clipped by the panel, so the content never squeezes mid-animation.
          child: OverflowBox(alignment: Alignment.topCenter, minHeight: h, maxHeight: h, child: child),
        );
        return Column(
          children: [
            Expanded(child: preview),
            pageBar,
            AnimatedContainer(
              duration: t,
              curve: Curves.easeInOutCubic,
              height: height,
              clipBehavior: Clip.antiAlias,
              decoration: BoxDecoration(
                color: c.card,
                boxShadow: PShadow.modal(c),
                borderRadius: const BorderRadius.vertical(top: Radius.circular(PRadius.sheet)),
              ),
              child: AnimatedSwitcher(
                duration: t,
                switchInCurve: Curves.easeOut,
                switchOutCurve: Curves.easeIn,
                layoutBuilder: (current, previous) => Stack(alignment: Alignment.topCenter, children: [...previous, ?current]),
                child: placing ? pinned(compact, compactHeight, 'sign-layout-compact') : pinned(full, fullH, 'sign-layout-full'),
              ),
            ),
          ],
        );
      },
    );
  }
}

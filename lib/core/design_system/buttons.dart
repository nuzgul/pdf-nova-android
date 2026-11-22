import 'package:flutter/material.dart';
import 'package:flutter/physics.dart';

import 'fit_text.dart';
import 'tokens.dart';

/// Premium press (M1): sinks to 95 % and darkens slightly while the finger is down, then springs back to 100 % on release
/// without overshoot ([PMotion.pressSpring]). With reduced motion only the darkening stays.
class Pressable extends StatefulWidget {
  const Pressable({super.key, required this.child, this.onTap, this.onLongPress, this.borderRadius, this.semanticLabel});
  final Widget child;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;
  final BorderRadius? borderRadius;
  final String? semanticLabel;

  @override
  State<Pressable> createState() => _PressableState();
}

class _PressableState extends State<Pressable> with SingleTickerProviderStateMixin {
  late final _scale = AnimationController.unbounded(vsync: this, value: 1);
  bool _down = false;

  void _press(bool down) {
    if (down == _down) return;
    setState(() => _down = down);
    if (MediaQuery.disableAnimationsOf(context)) {
      _scale.value = 1;
    } else if (down) {
      _scale.animateTo(PMotion.pressScale, duration: PMotion.pressIn, curve: Curves.easeOut);
    } else {
      _scale.animateWith(SpringSimulation(PMotion.pressSpring, _scale.value, 1, 0));
    }
  }

  @override
  void dispose() {
    _scale.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final enabled = widget.onTap != null || widget.onLongPress != null;
    return Semantics(
      button: enabled,
      label: widget.semanticLabel,
      child: ScaleTransition(
        scale: _scale,
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            borderRadius: widget.borderRadius,
            // No haptic on an ordinary tap: the platform click and the press motion answer it. Haptics are kept for the few
            // moments that matter (a switch flips, a job really finished: StitchToggle, PdfNovaSuccessMark).
            onTap: widget.onTap,
            onLongPress: widget.onLongPress,
            onHighlightChanged: _press,
            // An 8 % layer of the text colour while pressed (an opaque child hides the InkWell's own highlight): it
            // darkens on light and lifts on dark, where a black layer was invisible on the dark cards.
            child: DecoratedBox(
              position: DecorationPosition.foreground,
              decoration: BoxDecoration(
                color: _down ? (Theme.of(context).extension<PdfNovaColors>()?.textPrimary ?? const Color(0xFF000000)).withValues(alpha: .08) : null,
                borderRadius: widget.borderRadius,
              ),
              child: widget.child,
            ),
          ),
        ),
      ),
    );
  }
}

class PdfNovaPrimaryButton extends StatelessWidget {
  const PdfNovaPrimaryButton({super.key, required this.label, this.onPressed, this.icon, this.loading = false, this.expand = true, this.trailing, this.destructive = false});

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final bool loading;
  final bool expand;
  final Widget? trailing;
  final bool destructive;

  @override
  Widget build(BuildContext context) {
    final c = context.pc;
    final enabled = onPressed != null && !loading;
    final bg = destructive ? c.errorStrong : c.brandStrong;
    final child = Row(
      mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (loading) const SizedBox.square(dimension: 18, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white)) else if (icon != null) Icon(icon, size: 20, color: Colors.white),
        if (loading || icon != null) const SizedBox(width: 8),
        Flexible(
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: PType.labelMd.copyWith(color: Colors.white, fontWeight: FontWeight.w600),
          ),
        ),
        if (trailing != null) ...[const SizedBox(width: 10), trailing!],
      ],
    );
    return Semantics(
      button: true,
      enabled: enabled,
      label: label,
      excludeSemantics: true,
      onTap: enabled ? onPressed : null,
      child: Pressable(
        onTap: enabled ? onPressed : null,
        borderRadius: BorderRadius.circular(PRadius.button),
        child: AnimatedContainer(
          duration: PMotion.base,
          // Stitch primary: h-12, rounded-xl, bg-primary, label-md semibold, shadow-md.
          constraints: const BoxConstraints(minHeight: 48),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            color: enabled ? bg : c.disabled,
            borderRadius: BorderRadius.circular(PRadius.button),
            boxShadow: enabled && !destructive
                ? [
                    BoxShadow(color: c.shadow.withValues(alpha: .10), blurRadius: 6, offset: const Offset(0, 4), spreadRadius: -1),
                    BoxShadow(color: c.shadow.withValues(alpha: .10), blurRadius: 4, offset: const Offset(0, 2), spreadRadius: -2),
                  ]
                : null,
          ),
          child: child,
        ),
      ),
    );
  }
}

class PdfNovaSecondaryButton extends StatelessWidget {
  const PdfNovaSecondaryButton({super.key, required this.label, this.onPressed, this.icon, this.expand = true, this.foreground});
  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final bool expand;
  final Color? foreground;

  @override
  Widget build(BuildContext context) {
    final c = context.pc;
    final fg = onPressed == null ? c.disabled : (foreground ?? c.textPrimary);
    return Semantics(
      button: true,
      enabled: onPressed != null,
      label: label,
      excludeSemantics: true,
      onTap: onPressed,
      child: Pressable(
        onTap: onPressed,
        borderRadius: BorderRadius.circular(PRadius.button),
        child: Container(
          // Stitch secondary: h-12, rounded-xl, bg-surface-container-high, label-md semibold.
          constraints: const BoxConstraints(minHeight: 48),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(color: c.containerHigh, borderRadius: BorderRadius.circular(PRadius.button)),
          child: Row(
            mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (icon != null) ...[Icon(icon, size: 20, color: fg), const SizedBox(width: 6)],
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: PType.labelMd.copyWith(color: fg, fontWeight: FontWeight.w600),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Circular 44px icon button on a soft container (header back/search/actions).
class PdfNovaIconButton extends StatelessWidget {
  const PdfNovaIconButton({super.key, required this.icon, required this.tooltip, this.onPressed, this.filled = false, this.tinted = false, this.size = 44, this.color, this.glyph});
  final IconData icon;
  final Widget Function(Color color, double size)? glyph; // drawn instead of [icon] (e.g. PdfNovaSearchGlyph)
  final String tooltip;
  final VoidCallback? onPressed;
  final bool filled; // solid brand circle (e.g. header avatar)
  final bool tinted; // soft container circle
  final double size;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final c = context.pc;
    final bg = filled ? c.brandStrong : (tinted ? c.container : Colors.transparent);
    final fg = onPressed == null ? c.disabled : (color ?? (filled ? Colors.white : c.textSecondary));
    return Tooltip(
      message: tooltip,
      child: Semantics(
        button: true,
        enabled: onPressed != null,
        label: tooltip,
        onTap: onPressed, // the action itself: excludeSemantics drops the InkWell's
        excludeSemantics: true,
        // A smaller circle still answers in the whole 48 dp box around it (round 8 #69): the ring outside the circle
        // is tappable too (no ripple there; the circle's own InkWell wins inside it).
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: onPressed,
          excludeFromSemantics: true,
          child: SizedBox.square(
          dimension: size < 48 ? 48 : size,
          child: Center(
            child: Material(
              color: bg,
              shape: const CircleBorder(),
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                onTap: onPressed,
                child: SizedBox.square(
                  dimension: size,
                  child: Center(
                    child: glyph?.call(fg, size * .52) ?? Icon(icon, color: fg, size: size * .52),
                  ),
                ),
              ),
            ),
          ),
        ),
        ),
      ),
    );
  }
}

/// PDF NOVA's search mark: a 2 dp ring with a short rounded handle, drawn on the 24 dp grid of the outlined icons
/// it sits next to (same stroke weight), without the heavy ring of the filled Material glyph.
class PdfNovaSearchGlyph extends StatelessWidget {
  const PdfNovaSearchGlyph({super.key, this.size = 24, this.color});
  final double size;
  final Color? color;

  @override
  Widget build(BuildContext context) => CustomPaint(size: Size.square(size), painter: _SearchGlyphPainter(color ?? IconTheme.of(context).color ?? const Color(0xFF464555)));
}

class _SearchGlyphPainter extends CustomPainter {
  _SearchGlyphPainter(this.color);
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final k = size.width / 24;
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2 * k
      ..strokeCap = StrokeCap.round;
    canvas.drawCircle(Offset(10.75 * k, 10.75 * k), 6.5 * k, paint);
    canvas.drawLine(Offset(15.6 * k, 15.6 * k), Offset(20 * k, 20 * k), paint);
  }

  @override
  bool shouldRepaint(_SearchGlyphPainter old) => old.color != color;
}

/// N3: Home's search bar morphs into the search screen's field (one shared element that moves and resizes to the top)
/// instead of a plain page push, and back on return. The flight draws Home's read-only bar, so nothing types mid-air.
class PdfNovaSearchHero extends StatelessWidget {
  const PdfNovaSearchHero({super.key, required this.child});
  final Widget child;
  static const tag = 'pdfnova-search-field';

  @override
  // Home kept offstage under another tab still takes part in Hero flights: not then (audit 2026-11-21).
  Widget build(BuildContext context) => HeroMode(
    enabled: TickerMode.valuesOf(context).enabled,
    child: Hero(
    tag: tag,
    flightShuttleBuilder: (_, _, direction, from, to) => Material(
      type: MaterialType.transparency,
      child: IgnorePointer(child: ((direction == HeroFlightDirection.push ? from : to).widget as Hero).child),
    ),
    child: child,
  ),
  );
}

class PdfNovaSearchField extends StatelessWidget {
  const PdfNovaSearchField({
    super.key,
    required this.hint,
    this.controller,
    this.onChanged,
    this.onSubmitted,
    this.onFilter,
    this.onTap,
    this.autofocus = false,
    this.readOnly = false,
    this.focusNode,
  });
  final String hint;
  final TextEditingController? controller;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final VoidCallback? onFilter;
  final VoidCallback? onTap;
  final bool autofocus;
  final bool readOnly;
  final FocusNode? focusNode;

  @override
  Widget build(BuildContext context) {
    final c = context.pc;
    // The PDF NOVA surface (white, hairline, soft lift) so the field stands off the page like the cards.
    return DecoratedBox(
      decoration: PdfNovaSurface.of(c),
      child: TextField(
        controller: controller,
        focusNode: focusNode,
        onChanged: onChanged,
        onSubmitted: onSubmitted,
        onTap: onTap,
        readOnly: readOnly,
        autofocus: autofocus,
        textInputAction: TextInputAction.search,
        style: PType.bodyLg.copyWith(color: c.textPrimary),
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: PType.bodyLg.copyWith(color: c.textTertiary),
          fillColor: c.card,
          prefixIcon: Center(widthFactor: 1, child: PdfNovaSearchGlyph(color: c.textSecondary, size: 22)),
          suffixIcon: onFilter == null
              ? null
              : IconButton(
                  tooltip: MaterialLocalizations.of(context).searchFieldLabel,
                  icon: Icon(Icons.tune_rounded, color: c.textTertiary),
                  onPressed: onFilter,
                ),
          contentPadding: const EdgeInsets.symmetric(vertical: 16),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(PRadius.card), borderSide: BorderSide.none),
          enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(PRadius.card), borderSide: BorderSide.none),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(PRadius.card),
            borderSide: BorderSide(color: c.brand, width: 2),
          ),
        ),
      ),
    );
  }
}

/// Pill filter chip with optional count bubble (Files / Tools category rows).
class PdfNovaFilterChip extends StatelessWidget {
  const PdfNovaFilterChip({super.key, required this.label, required this.selected, required this.onTap, this.count, this.icon});
  final String label;
  final bool selected;
  final VoidCallback onTap;
  final int? count;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final c = context.pc;
    final fg = selected ? Colors.white : c.textSecondary;
    return Semantics(
      selected: selected,
      button: true,
      label: count == null ? label : '$label, $count',
      excludeSemantics: true,
      onTap: onTap,
      // The pill is drawn 40 dp tall but answers in a 48 dp box (the band around it is tappable, without a ripple).
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        excludeFromSemantics: true,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 48),
          child: Align(widthFactor: 1, heightFactor: 1, child: _pill(c, fg)),
        ),
      ),
    );
  }

  Widget _pill(PdfNovaColors c, Color fg) => Pressable(
        onTap: onTap,
        borderRadius: BorderRadius.circular(PRadius.pill),
        child: AnimatedContainer(
          duration: PMotion.base,
          // Stitch pill: rounded-full, label-md; primary when chosen, surface-container otherwise.
          constraints: const BoxConstraints(minHeight: 40),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          // One surface with the cards (white, hairline, soft lift); the chosen one filled with the primary.
          // Selected: red fill with the normal surface lift, no red glow (restrained depth, premium-ui B5).
          decoration: selected ? BoxDecoration(color: c.brandStrong, borderRadius: BorderRadius.circular(PRadius.pill), boxShadow: PShadow.card(c)) : PdfNovaSurface.of(c, radius: PRadius.pill),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (icon != null) ...[Icon(icon, size: 16, color: selected ? Colors.white : c.brandInk), const SizedBox(width: 6)],
              Text(
                label,
                style: PType.labelMd.copyWith(color: fg, fontWeight: selected ? FontWeight.w600 : FontWeight.w500),
              ),
              if (count != null) ...[
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 1),
                  decoration: BoxDecoration(color: selected ? Colors.white.withValues(alpha: .22) : c.containerHigh, borderRadius: BorderRadius.circular(PRadius.pill)),
                  child: Text(
                    '$count',
                    style: PType.labelMd.copyWith(color: fg, fontWeight: FontWeight.w600),
                  ),
                ),
              ],
            ],
          ),
        ),
      );
}

/// Segmented control used for theme picker / list-grid toggle.
class PdfNovaSegmented<T> extends StatelessWidget {
  const PdfNovaSegmented({super.key, required this.segments, required this.value, required this.onChanged});
  final List<({T value, String label, IconData? icon})> segments;
  final T value;
  final ValueChanged<T> onChanged;

  @override
  Widget build(BuildContext context) {
    final c = context.pc;
    // Each segment answers in the bar's full 48 dp height; the selected pill is drawn 40 dp tall inside it, as before
    // (round 8 #69).
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      decoration: BoxDecoration(color: c.surfaceContainer.withValues(alpha: .7), borderRadius: BorderRadius.circular(PRadius.input)),
      child: Row(
        children: [
          for (final s in segments)
            Expanded(
              child: Semantics(
                selected: s.value == value,
                button: true,
                label: s.label,
                excludeSemantics: true,
                onTap: () => onChanged(s.value),
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => onChanged(s.value),
                  child: AnimatedContainer(
                    duration: PMotion.base,
                    height: 40,
                    margin: const EdgeInsets.symmetric(vertical: 4),
                    decoration: BoxDecoration(
                      color: s.value == value ? c.card : Colors.transparent,
                      borderRadius: BorderRadius.circular(PRadius.sm),
                      boxShadow: s.value == value ? PShadow.card(c) : null,
                    ),
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    // Narrow segments drop the icon first; the label shrinks a little rather than breaking a word.
                    child: LayoutBuilder(
                      builder: (context, box) => Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          if (s.icon != null && box.maxWidth >= 84) ...[Icon(s.icon, size: 18, color: s.value == value ? c.brandInk : c.textSecondary), const SizedBox(width: 6)],
                          Flexible(
                            child: PdfNovaFitText(
                              s.label,
                              style: PType.labelMd.copyWith(color: s.value == value ? c.brandInk : c.textSecondary, fontWeight: s.value == value ? FontWeight.w600 : FontWeight.w500),
                            ),
                          ),
                        ],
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

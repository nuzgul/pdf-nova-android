import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'fit_text.dart';
import 'tokens.dart';

/// Scales to 0.98 while pressed (spec: "Under active press, scales down to 0.98").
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

class _PressableState extends State<Pressable> {
  bool _down = false;

  @override
  Widget build(BuildContext context) {
    final enabled = widget.onTap != null || widget.onLongPress != null;
    return Semantics(
      button: enabled,
      label: widget.semanticLabel,
      child: AnimatedScale(
        scale: _down ? PMotion.pressScale : 1,
        duration: PMotion.fast,
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            borderRadius: widget.borderRadius,
            onTap: widget.onTap == null
                ? null
                : () {
                    HapticFeedback.selectionClick();
                    widget.onTap!();
                  },
            onLongPress: widget.onLongPress,
            onHighlightChanged: (v) => setState(() => _down = v),
            child: widget.child,
          ),
        ),
      ),
    );
  }
}

class PaperlyPrimaryButton extends StatelessWidget {
  const PaperlyPrimaryButton({super.key, required this.label, this.onPressed, this.icon, this.loading = false, this.expand = true, this.trailing, this.destructive = false});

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
    final bg = destructive ? c.error : c.brandStrong;
    final child = Row(
      mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (loading) const SizedBox.square(dimension: 18, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white)) else if (icon != null) Icon(icon, size: 20, color: Colors.white),
        if (loading || icon != null) const SizedBox(width: 10),
        Flexible(
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: PType.titleMd.copyWith(color: Colors.white, fontSize: 15),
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
      child: Pressable(
        onTap: enabled ? onPressed : null,
        borderRadius: BorderRadius.circular(PRadius.button),
        child: AnimatedContainer(
          duration: PMotion.base,
          constraints: const BoxConstraints(minHeight: 52),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          decoration: BoxDecoration(
            color: enabled ? bg : c.disabled,
            borderRadius: BorderRadius.circular(PRadius.button),
            boxShadow: enabled && !destructive ? PShadow.bloom(c) : null,
            border: const Border(top: BorderSide(color: Color(0x33FFFFFF), width: 1)), // inset highlight
          ),
          child: child,
        ),
      ),
    );
  }
}

class PaperlySecondaryButton extends StatelessWidget {
  const PaperlySecondaryButton({super.key, required this.label, this.onPressed, this.icon, this.expand = true, this.foreground});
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
      child: Pressable(
        onTap: onPressed,
        borderRadius: BorderRadius.circular(PRadius.button),
        child: Container(
          constraints: const BoxConstraints(minHeight: 48),
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
          decoration: BoxDecoration(color: c.container, borderRadius: BorderRadius.circular(PRadius.button)),
          child: Row(
            mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (icon != null) ...[Icon(icon, size: 20, color: fg), const SizedBox(width: 8)],
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: PType.labelLg.copyWith(color: fg, fontWeight: FontWeight.w600),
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
class PaperlyIconButton extends StatelessWidget {
  const PaperlyIconButton({super.key, required this.icon, required this.tooltip, this.onPressed, this.filled = false, this.tinted = false, this.size = 44, this.color, this.glyph});
  final IconData icon;
  final Widget Function(Color color, double size)? glyph; // drawn instead of [icon] (e.g. PaperlySearchGlyph)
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
        excludeSemantics: true,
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
    );
  }
}

/// Paperly's search mark: a 2 dp ring with a short rounded handle, drawn on the 24 dp grid of the outlined icons
/// it sits next to (same stroke weight), without the heavy ring of the filled Material glyph.
class PaperlySearchGlyph extends StatelessWidget {
  const PaperlySearchGlyph({super.key, this.size = 24, this.color});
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

class PaperlySearchField extends StatelessWidget {
  const PaperlySearchField({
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
    return TextField(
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
        prefixIcon: Center(widthFactor: 1, child: PaperlySearchGlyph(color: c.textSecondary, size: 22)),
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
    );
  }
}

/// Pill filter chip with optional count bubble (Files / Tools category rows).
class PaperlyFilterChip extends StatelessWidget {
  const PaperlyFilterChip({super.key, required this.label, required this.selected, required this.onTap, this.count, this.icon});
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
      child: Pressable(
        onTap: onTap,
        borderRadius: BorderRadius.circular(PRadius.pill),
        child: AnimatedContainer(
          duration: PMotion.base,
          constraints: const BoxConstraints(minHeight: 44),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          decoration: BoxDecoration(color: selected ? c.brandStrong : c.containerHigh.withValues(alpha: .7), borderRadius: BorderRadius.circular(PRadius.pill)),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (icon != null) ...[Icon(icon, size: 16, color: selected ? Colors.white : c.warning), const SizedBox(width: 6)],
              Text(
                label,
                style: PType.labelLg.copyWith(color: fg, fontWeight: FontWeight.w600),
              ),
              if (count != null) ...[
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 1),
                  decoration: BoxDecoration(color: selected ? Colors.white.withValues(alpha: .22) : c.card.withValues(alpha: .6), borderRadius: BorderRadius.circular(PRadius.pill)),
                  child: Text(
                    '$count',
                    style: PType.labelMd.copyWith(color: fg, fontWeight: FontWeight.w600),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// Segmented control used for theme picker / list-grid toggle.
class PaperlySegmented<T> extends StatelessWidget {
  const PaperlySegmented({super.key, required this.segments, required this.value, required this.onChanged});
  final List<({T value, String label, IconData? icon})> segments;
  final T value;
  final ValueChanged<T> onChanged;

  @override
  Widget build(BuildContext context) {
    final c = context.pc;
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(color: c.container, borderRadius: BorderRadius.circular(PRadius.input)),
      child: Row(
        children: [
          for (final s in segments)
            Expanded(
              child: Semantics(
                selected: s.value == value,
                button: true,
                label: s.label,
                excludeSemantics: true,
                child: GestureDetector(
                  onTap: () => onChanged(s.value),
                  child: AnimatedContainer(
                    duration: PMotion.base,
                    height: 44,
                    decoration: BoxDecoration(
                      color: s.value == value ? c.card : Colors.transparent,
                      borderRadius: BorderRadius.circular(PRadius.sm + 2),
                      boxShadow: s.value == value ? PShadow.card(c) : null,
                    ),
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    // Narrow segments drop the icon first; the label shrinks a little rather than breaking a word.
                    child: LayoutBuilder(
                      builder: (context, box) => Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          if (s.icon != null && box.maxWidth >= 84) ...[Icon(s.icon, size: 18, color: s.value == value ? c.brand : c.textSecondary), const SizedBox(width: 6)],
                          Flexible(
                            child: PaperlyFitText(
                              s.label,
                              style: PType.labelLg.copyWith(color: s.value == value ? c.textPrimary : c.textSecondary, fontWeight: s.value == value ? FontWeight.w600 : FontWeight.w500),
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

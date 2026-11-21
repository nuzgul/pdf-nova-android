import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'clamped_description.dart';
import 'fit_text.dart';
import 'tokens.dart';

/// Building blocks of the Stitch screens (design_reference/v2), sized from their Tailwind classes:
/// cards `rounded-xl` (12) with an `outline-variant/30` hairline and `shadow-sm`, rows `p-space-md` (12) with a
/// 36 px `rounded-lg` icon tile on `surface-container`, `title-sm` titles and `body-sm` subtitles.

/// "CLOUD STORAGE & SYNC ................ ● Vault Live Sync" above a group.
class StitchSectionLabel extends StatelessWidget {
  const StitchSectionLabel(this.title, {super.key, this.trailing, this.trailingIcon, this.trailingColor, this.dot = false});
  final String title;
  final String? trailing;
  final IconData? trailingIcon;
  final Color? trailingColor;
  final bool dot;

  @override
  Widget build(BuildContext context) {
    final c = context.pc;
    final tc = trailingColor ?? c.textSecondary;
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 0, 4, 6),
      child: Row(
        children: [
          Expanded(
            child: Semantics(
              header: true,
              child: PdfNovaFitText(title.toUpperCase(), maxLines: 2, style: PType.sectionHeader.copyWith(color: c.textSecondary)),
            ),
          ),
          if (trailing != null) ...[
            const SizedBox(width: 8),
            ConstrainedBox(
              constraints: BoxConstraints(maxWidth: MediaQuery.sizeOf(context).width * .42),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (dot)
                    Container(
                      width: 6,
                      height: 6,
                      margin: const EdgeInsetsDirectional.only(end: 4),
                      decoration: BoxDecoration(color: tc, shape: BoxShape.circle),
                    ),
                  if (trailingIcon != null)
                    Padding(
                      padding: const EdgeInsetsDirectional.only(end: 4),
                      child: Icon(trailingIcon, size: 13, color: tc),
                    ),
                  Flexible(
                    child: Text(
                      trailing!,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: PType.labelSm.copyWith(color: tc),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// A Stitch card: white, 12 radius, hairline border, shadow-sm. [divided] puts `divide-surface-container` lines
/// between the children (settings groups).
class StitchCard extends StatelessWidget {
  const StitchCard({super.key, required this.children, this.divided = true, this.padding = EdgeInsets.zero, this.glow = false, this.color});
  final List<Widget> children;
  final bool divided;
  final EdgeInsetsGeometry padding;
  final bool glow; // hero cards: soft brand-coloured shadow
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final c = context.pc;
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: color ?? c.card,
        borderRadius: BorderRadius.circular(PRadius.card),
        border: Border.all(color: c.border),
        boxShadow: glow ? PShadow.glow(c) : PShadow.card(c),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final (i, w) in children.indexed) ...[if (divided && i > 0) Divider(height: 1, thickness: 1, color: c.divider), w],
        ],
      ),
    );
  }
}

/// Small rounded label: "E2EE", "Local-First", "4 Connected", "Pro".
enum StitchBadgeTone { tertiary, neutral, brand, error }

class StitchBadge extends StatelessWidget {
  const StitchBadge(this.label, {super.key, this.icon, this.tone = StitchBadgeTone.tertiary, this.pill = false});
  final String label;
  final IconData? icon;
  final StitchBadgeTone tone;
  final bool pill;

  @override
  Widget build(BuildContext context) {
    final c = context.pc;
    final (bg, fg) = switch (tone) {
      StitchBadgeTone.tertiary => (c.tertiary.withValues(alpha: .10), c.tertiary),
      StitchBadgeTone.neutral => (c.containerHigh, c.textPrimary),
      StitchBadgeTone.brand => (c.brandTint, c.brandStrong),
      StitchBadgeTone.error => (c.errorTint, c.error),
    };
    return Container(
      padding: EdgeInsets.symmetric(horizontal: pill ? 8 : 6, vertical: 2),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(pill ? PRadius.pill : 4)),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[Icon(icon, size: 12, color: fg), const SizedBox(width: 2)],
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: PType.labelSm.copyWith(color: fg, fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }
}

/// The Stitch switch: a 48 × 28 track (primary when on) with a 20 px white knob. Off, the track carries a 2 px
/// [PdfNovaColors.outline] edge (≥ 3:1 on the card; the bare track was 1.7:1); it answers in a 48 dp tall box.
class StitchToggle extends StatelessWidget {
  const StitchToggle({super.key, required this.value, required this.onChanged, this.semanticLabel});
  final bool value;
  final ValueChanged<bool>? onChanged;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final c = context.pc;
    final enabled = onChanged != null;
    return Semantics(
      toggled: value,
      enabled: enabled,
      label: semanticLabel,
      button: true,
      child: GestureDetector(
        onTap: enabled
            ? () {
                HapticFeedback.selectionClick(); // a state change: felt in the same frame the knob starts to move
                onChanged!(!value);
              }
            : null,
        behavior: HitTestBehavior.opaque,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 10), // 48 dp touch height
          child: Opacity(
            opacity: enabled ? 1 : .45,
            child: AnimatedContainer(
              duration: PMotion.of(context, PMotion.fast),
              width: 48,
              height: 28,
              padding: EdgeInsets.all(value ? 4 : 2), // + the 2 px edge when off: the knob keeps its place and size
              decoration: BoxDecoration(
                color: value ? c.brandStrong : c.outlineVariant,
                borderRadius: BorderRadius.circular(PRadius.pill),
                border: value ? null : Border.all(color: c.outline, width: 2),
              ),
              child: AnimatedAlign(
                duration: PMotion.of(context, PMotion.fast),
                curve: PMotion.curve,
                alignment: value ? AlignmentDirectional.centerEnd : AlignmentDirectional.centerStart,
                child: Container(
                  width: 20,
                  height: 20,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                    boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: .12), blurRadius: 2, offset: const Offset(0, 1))],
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

/// Right side of a row: "ISO A4 (210×297mm) ⇕" or "2 Certs ›".
class StitchValue extends StatelessWidget {
  const StitchValue(this.value, {super.key, this.icon = Icons.chevron_right_rounded, this.color});
  final String value;
  final IconData? icon;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final c = context.pc;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        // One line: a long value (a folder path) ends with an ellipsis instead of wrapping.
        Flexible(
          child: Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.end,
            style: PType.labelMd.copyWith(color: color ?? c.brandInk),
          ),
        ),
        if (icon != null) ...[const SizedBox(width: 4), Icon(icon, size: 18, color: c.textSecondary)],
      ],
    );
  }
}

/// A settings/list row. Top line: icon tile · title ········ value / control. Below it, across the card: the
/// badge (status) and the description, then optional content. The title keeps the room it needs on one line
/// (up to 60 % of the row); the control gets the rest, so values end with an ellipsis rather than squeezing the
/// description into a narrow column.
class StitchRow extends StatelessWidget {
  const StitchRow({super.key, required this.icon, required this.title, this.subtitle, this.badge, this.trailing, this.onTap, this.below, this.iconColor, this.iconBackground, this.enabled = true});
  final IconData icon;
  final String title;
  final String? subtitle;
  final Widget? badge;
  final Widget? trailing;
  final VoidCallback? onTap;
  final Widget? below;
  final Color? iconColor;
  final Color? iconBackground;
  final bool enabled;

  /// A title that does not fit on one line breaks after its first two words ("Default viewer / mode"), never
  /// one word per line; short titles stay as they are.
  static String balancedTitle(String title, TextStyle style, double maxWidth, TextScaler scaler, TextDirection direction) {
    final words = title.trim().split(RegExp(r'\s+'));
    if (words.length <= 2 || !maxWidth.isFinite) return title;
    final one = TextPainter(
      text: TextSpan(text: title, style: style),
      maxLines: 1,
      textScaler: scaler,
      textDirection: direction,
    )..layout();
    if (one.width <= maxWidth - .5) return title;
    return '${words.take(2).join(' ')}\n${words.skip(2).join(' ')}';
  }

  @override
  Widget build(BuildContext context) {
    final c = context.pc;
    final titleStyle = PType.titleSm.copyWith(color: c.textPrimary);
    final top = LayoutBuilder(
      builder: (context, box) {
        final avail = box.maxWidth - 48; // icon tile + gap
        final titleWidth = (TextPainter(
          text: TextSpan(text: title, style: DefaultTextStyle.of(context).style.merge(titleStyle)),
          maxLines: 1,
          textScaler: MediaQuery.textScalerOf(context),
          textDirection: Directionality.of(context),
        )..layout()).width;
        final trailingMax = (avail - titleWidth - 12).clamp(avail * .4, avail * .7);
        return Row(
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(color: iconBackground ?? c.surfaceContainer, borderRadius: BorderRadius.circular(PRadius.sm)),
              child: Icon(icon, size: 20, color: iconColor ?? c.brandInk),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: LayoutBuilder(
                builder: (context, b) => PdfNovaFitText(
                  balancedTitle(title, DefaultTextStyle.of(context).style.merge(titleStyle), b.maxWidth, MediaQuery.textScalerOf(context), Directionality.of(context)),
                  maxLines: 3,
                  style: titleStyle,
                ),
              ),
            ),
            if (trailing != null) ...[
              const SizedBox(width: 12),
              ConstrainedBox(
                constraints: BoxConstraints(maxWidth: trailingMax.toDouble()),
                child: trailing,
              ),
            ],
          ],
        );
      },
    );
    final body = Padding(
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          top,
          if (badge != null || subtitle != null)
            Padding(
              padding: const EdgeInsetsDirectional.only(start: 48, top: 4),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (badge != null) Padding(padding: const EdgeInsets.only(bottom: 4), child: badge),
                  // At most two lines; longer text gets an (i) that opens the full text (owner, round 9 #28).
                  if (subtitle != null) ClampedDescription(subtitle!, title: title, icon: icon),
                ],
              ),
            ),
          if (below != null) ...[const SizedBox(height: 8), below!],
        ],
      ),
    );
    return Opacity(
      opacity: enabled ? 1 : .55,
      child: onTap == null ? body : InkWell(onTap: enabled ? onTap : null, child: body),
    );
  }
}

/// Stitch 3-way segmented control: `grid grid-cols-3 p-1 bg-surface-container-low rounded-lg`, the selected
/// segment lifted on white with primary text.
class StitchSegmented<T> extends StatelessWidget {
  const StitchSegmented({super.key, required this.value, required this.onChanged, required this.segments});
  final T value;
  final ValueChanged<T> onChanged;
  final List<({T value, String label, IconData? icon})> segments;

  @override
  Widget build(BuildContext context) {
    final c = context.pc;
    return Container(
      decoration: BoxDecoration(
        color: c.container,
        borderRadius: BorderRadius.circular(PRadius.sm),
        border: Border.all(color: c.outlineVariant.withValues(alpha: .2)),
      ),
      child: Row(
        children: [
          for (final (i, s) in segments.indexed)
            Expanded(
              child: Semantics(
                button: true,
                selected: s.value == value,
                label: s.label,
                excludeSemantics: true,
                onTap: () => onChanged(s.value),
                // The bar's padding belongs to the segments, so each one answers in a 48 dp tall target (round 23
                // audit: the pill alone was 36 dp, under Android's 48 dp minimum).
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => onChanged(s.value),
                  child: Padding(
                    padding: EdgeInsets.fromLTRB(i == 0 ? 4 : 3, 4, i == segments.length - 1 ? 4 : 3, 4),
                    child: AnimatedContainer(
                      duration: PMotion.fast,
                      constraints: const BoxConstraints(minHeight: 40),
                      padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 4),
                      decoration: BoxDecoration(color: s.value == value ? c.card : Colors.transparent, borderRadius: BorderRadius.circular(6), boxShadow: s.value == value ? PShadow.card(c) : null),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          if (s.icon != null) ...[Icon(s.icon, size: 16, color: s.value == value ? c.brandInk : c.textSecondary), const SizedBox(width: 4)],
                          Flexible(
                            child: PdfNovaFitText(
                              s.label,
                              minScale: .8,
                              style: PType.bodySm.copyWith(color: s.value == value ? c.brandInk : c.textSecondary, fontWeight: s.value == value ? FontWeight.w600 : FontWeight.w500),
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

/// Status chip with a dot: "● G-Drive: 12.8 GB".
class StitchStatusChip extends StatelessWidget {
  const StitchStatusChip(this.label, {super.key, this.active = false});
  final String label;
  final bool active;

  @override
  Widget build(BuildContext context) {
    final c = context.pc;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: c.container,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: c.outlineVariant.withValues(alpha: .2)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(color: active ? c.tertiary : c.outline, shape: BoxShape.circle),
          ),
          const SizedBox(width: 6),
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: PType.labelSm.copyWith(color: active ? c.textPrimary : c.textSecondary),
            ),
          ),
        ],
      ),
    );
  }
}

/// Stitch small secondary button: `px-space-sm h-8 rounded-lg bg-surface-container text-primary border`.
class StitchSmallButton extends StatelessWidget {
  const StitchSmallButton({super.key, required this.label, this.icon, this.trailingIcon, required this.onPressed});
  final String label;
  final IconData? icon, trailingIcon;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final c = context.pc;
    return Material(
      color: c.surfaceContainer,
      borderRadius: BorderRadius.circular(PRadius.sm),
      child: InkWell(
        onTap: onPressed,
        borderRadius: BorderRadius.circular(PRadius.sm),
        child: Container(
          constraints: const BoxConstraints(minHeight: 32),
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(PRadius.sm),
            border: Border.all(color: c.border),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (icon != null) ...[Icon(icon, size: 15, color: c.brandInk), const SizedBox(width: 4)],
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: PType.labelMd.copyWith(color: c.brandInk),
                ),
              ),
              if (trailingIcon != null) ...[const SizedBox(width: 2), Icon(trailingIcon, size: 16, color: c.brandInk)],
            ],
          ),
        ),
      ),
    );
  }
}

/// Stitch screen title row inside the body: "Protect Document" + a status pill on the right.
class StitchPageTitle extends StatelessWidget {
  const StitchPageTitle(this.title, {super.key, this.trailing, this.subtitle});
  final String title;
  final String? subtitle;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final c = context.pc;
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Semantics(
                  header: true,
                  child: PdfNovaFitText(title, maxLines: 2, minScale: .8, style: PType.headlineSm.copyWith(color: c.textPrimary)),
                ),
                if (subtitle != null) Text(subtitle!, style: PType.bodySm.copyWith(color: c.textSecondary)),
              ],
            ),
          ),
          if (trailing != null) ...[const SizedBox(width: 8), trailing!],
        ],
      ),
    );
  }
}

/// Stitch pill: `rounded-full bg-primary-fixed text-primary label-sm` with an optional icon ("AES-256 Standard").
class StitchPill extends StatelessWidget {
  const StitchPill(this.label, {super.key, this.icon, this.color, this.background});
  final String label;
  final IconData? icon;
  final Color? color;
  final Color? background;

  @override
  Widget build(BuildContext context) {
    final c = context.pc;
    final fg = color ?? c.brandStrong;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(color: background ?? c.brandTint, borderRadius: BorderRadius.circular(PRadius.pill)),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[Icon(icon, size: 13, color: fg), const SizedBox(width: 4)],
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: PType.labelSm.copyWith(color: fg, fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }
}

/// Stitch form field: the label sits above the input (label-md), an optional helper line below.
class StitchField extends StatelessWidget {
  const StitchField({super.key, required this.label, required this.child, this.helper, this.trailing});
  final String label;
  final Widget child;
  final String? helper;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final c = context.pc;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(label, style: PType.labelMd.copyWith(color: c.textSecondary)),
            ),
            ?trailing,
          ],
        ),
        const SizedBox(height: 6),
        child,
        if (helper != null) ...[const SizedBox(height: 6), Text(helper!, style: PType.bodySm.copyWith(color: c.textSecondary))],
      ],
    );
  }
}

/// Stitch inline select: a white rounded-lg button showing the value + chevron; opens a menu.
class StitchDropdown<T> extends StatelessWidget {
  const StitchDropdown({super.key, required this.value, required this.items, required this.onChanged, this.filled = false, this.expanded = false});
  final T value;
  final List<({T value, String label})> items;
  final ValueChanged<T>? onChanged;

  /// On a white card the button takes the input fill; on a tinted row it stays white.
  final bool filled;
  final bool expanded;

  @override
  Widget build(BuildContext context) {
    final c = context.pc;
    final label = items.firstWhere((i) => i.value == value, orElse: () => items.first).label;
    final text = Text(
      label,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: PType.labelMd.copyWith(color: filled ? c.textPrimary : c.brandInk, fontWeight: filled ? FontWeight.w500 : FontWeight.w600),
    );
    return PopupMenuButton<T>(
      initialValue: value,
      enabled: onChanged != null,
      onSelected: onChanged,
      tooltip: label,
      position: PopupMenuPosition.under,
      itemBuilder: (_) => [for (final i in items) PopupMenuItem(value: i.value, child: Text(i.label))],
      child: Container(
        constraints: const BoxConstraints(minHeight: 36),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: filled ? c.container : c.card,
          borderRadius: BorderRadius.circular(PRadius.sm),
          border: filled ? null : Border.all(color: c.outlineVariant.withValues(alpha: .3)),
        ),
        child: Row(
          mainAxisSize: expanded ? MainAxisSize.max : MainAxisSize.min,
          children: [
            if (expanded) Expanded(child: text) else Flexible(child: text),
            const SizedBox(width: 4),
            Icon(Icons.keyboard_arrow_down_rounded, size: 18, color: filled ? c.textSecondary : c.brandInk),
          ],
        ),
      ),
    );
  }
}

/// Stitch option row on a soft tile: title + subtitle on the left, any control on the right.
class StitchTile extends StatelessWidget {
  const StitchTile({super.key, required this.title, this.subtitle, this.trailing, this.icon, this.onTap});
  final String title;
  final String? subtitle;
  final Widget? trailing;
  final IconData? icon;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.pc;
    return Padding(
      padding: const EdgeInsets.only(bottom: PSpace.sm),
      child: Material(
        color: c.surfaceContainer.withValues(alpha: .5),
        borderRadius: BorderRadius.circular(PRadius.input),
        child: InkWell(
          borderRadius: BorderRadius.circular(PRadius.input),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(12, 10, 10, 10),
            child: Row(
              children: [
                if (icon != null) ...[Icon(icon, size: 20, color: c.brandInk), const SizedBox(width: 12)],
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      PdfNovaFitText(title, maxLines: 3, style: PType.titleSm.copyWith(color: c.textPrimary)),
                      if (subtitle != null) PdfNovaFitText(subtitle!, maxLines: 4, style: PType.bodySm.copyWith(color: c.textSecondary)),
                    ],
                  ),
                ),
                if (trailing != null) ...[const SizedBox(width: 8), trailing!],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

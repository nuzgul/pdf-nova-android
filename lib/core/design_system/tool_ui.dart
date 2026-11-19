import 'package:flutter/material.dart';

import 'buttons.dart';
import 'fit_text.dart';
import 'surfaces.dart';
import 'stitch_ui.dart';
import 'tokens.dart';

/// Building blocks of the Stitch tool screens (phase 1 refresh): the document summary on top, titled section
/// cards, selectable option cards, switch rows and a note card. Every tool screen composes these so the tools
/// look like one product.

/// The document a tool works on: icon tile, name, "12 pages • 2.4 MB" and an optional status tag.
class PdfNovaDocSummary extends StatelessWidget {
  const PdfNovaDocSummary({super.key, required this.name, required this.meta, this.icon = Icons.description_outlined, this.status, this.statusTone = TagTone.brand, this.badgeIcon, this.trailing});
  final String name;
  final String meta;
  final IconData icon;
  final String? status;
  final TagTone statusTone;
  final IconData? badgeIcon; // a small corner badge on the icon tile (e.g. a lock)
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final c = context.pc;
    // Stitch document card: white rounded-xl p-space-md shadow-sm; 40 px rounded-lg icon tile on
    // surface-container-high; title-sm name, body-sm meta; the status as a pill on the right.
    final (pillBg, pillFg) = switch (statusTone) {
      TagTone.success => (const Color(0xFF85F8C4).withValues(alpha: .6), const Color(0xFF002114)),
      TagTone.warning => (c.warningTint, c.warningOn),
      TagTone.error => (c.errorTint, c.error),
      TagTone.neutral => (c.containerHigh, c.textSecondary),
      _ => (c.brandTint, c.brandStrong),
    };
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: c.card,
        borderRadius: BorderRadius.circular(PRadius.card),
        border: Border.all(color: c.border),
        boxShadow: PShadow.card(c),
      ),
      child: Row(
        children: [
          Stack(
            clipBehavior: Clip.none,
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(color: c.containerHigh, borderRadius: BorderRadius.circular(PRadius.sm)),
                child: Icon(icon, size: 24, color: c.brandInk),
              ),
              if (badgeIcon != null)
                Positioned(
                  top: -4,
                  right: -4,
                  child: Container(
                    padding: const EdgeInsets.all(3),
                    decoration: BoxDecoration(
                      color: c.warning,
                      shape: BoxShape.circle,
                      border: Border.all(color: c.card, width: 2),
                    ),
                    child: Icon(badgeIcon, size: 10, color: Colors.white),
                  ),
                ),
            ],
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // A file name without spaces is one "word": ellipsize it on one line rather than break it mid-word.
                Text(
                  name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: PType.titleSm.copyWith(color: c.textPrimary, height: 1.25),
                ),
                const SizedBox(height: 4),
                Text(
                  meta,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: PType.bodySm.copyWith(color: c.textSecondary),
                ),
              ],
            ),
          ),
          if (status != null) ...[
            const SizedBox(width: 8),
            ConstrainedBox(
              constraints: BoxConstraints(maxWidth: MediaQuery.sizeOf(context).width * .34),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(color: pillBg, borderRadius: BorderRadius.circular(PRadius.pill)),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(statusTone == TagTone.success ? Icons.verified_rounded : Icons.info_outline_rounded, size: 14, color: pillFg),
                    const SizedBox(width: 4),
                    Flexible(
                      child: Text(
                        status!,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: PType.labelSm.copyWith(color: pillFg, fontWeight: FontWeight.w600),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
          if (trailing != null) ...[const SizedBox(width: 4), trailing!],
        ],
      ),
    );
  }
}

/// "ENCRYPTION STANDARD" style caps label above a group.
class PdfNovaCapsLabel extends StatelessWidget {
  const PdfNovaCapsLabel(this.text, {super.key, this.trailing});
  final String text;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final c = context.pc;
    return Padding(
      padding: const EdgeInsets.fromLTRB(2, PSpace.md, 2, PSpace.sm),
      child: Row(
        children: [
          Expanded(
            child: Semantics(
              header: true,
              child: PdfNovaFitText(text.toUpperCase(), maxLines: 2, minScale: .8, style: PType.sectionHeader.copyWith(color: c.textSecondary)),
            ),
          ),
          ?trailing,
        ],
      ),
    );
  }
}

/// A card section with an icon + title header ("Document Open Password", "Engine Settings").
class PdfNovaSection extends StatelessWidget {
  const PdfNovaSection({super.key, required this.title, required this.children, this.icon, this.subtitle, this.trailing, this.padding = const EdgeInsets.all(12)});
  final String title;
  final IconData? icon;
  final String? subtitle;
  final Widget? trailing;
  final List<Widget> children;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final c = context.pc;
    return Container(
      padding: padding,
      decoration: BoxDecoration(color: c.card, borderRadius: BorderRadius.circular(PRadius.card), boxShadow: PShadow.card(c)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              if (icon != null) ...[Icon(icon, size: 20, color: c.brandInk), const SizedBox(width: 8)],
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Semantics(
                      header: true,
                      child: PdfNovaFitText(title, maxLines: 2, minScale: .85, style: PType.titleSm.copyWith(color: c.textPrimary)),
                    ),
                    if (subtitle != null) ...[const SizedBox(height: 2), PdfNovaFitText(subtitle!, maxLines: 6, style: PType.bodySm.copyWith(color: c.textSecondary))],
                  ],
                ),
              ),
              if (trailing != null) ...[const SizedBox(width: 8), trailing!],
            ],
          ),
          if (children.isNotEmpty) const SizedBox(height: 12),
          ...children,
        ],
      ),
    );
  }
}

/// One option among several (radio card): selected = tinted with a filled dot; a badge such as "RECOMMENDED".
class PdfNovaChoiceCard extends StatelessWidget {
  const PdfNovaChoiceCard({
    super.key,
    required this.title,
    required this.selected,
    required this.onTap,
    this.subtitle,
    this.icon,
    this.badge,
    this.trailingIcon,
    this.multi = false,
    this.enabled = true,
    this.onInfo,
    this.infoTooltip,
  });
  final String title;
  final String? subtitle;
  final IconData? icon; // leading icon tile (format cards); without it a radio dot leads
  final String? badge;
  final IconData? trailingIcon; // replaces the selection dot (e.g. a chevron for cards that open another tool)
  final bool selected;
  final bool multi; // checkbox look (several can be on)
  final bool enabled;
  final VoidCallback onTap;

  /// An (i) at the card's top right, outside its tap target (also when disabled): the details in a sheet, as on tool cards.
  final VoidCallback? onInfo;
  final String? infoTooltip;

  @override
  Widget build(BuildContext context) {
    final card = _card(context);
    if (onInfo == null) return card;
    return Stack(
      children: [
        card,
        Positioned(
          top: 0,
          right: 0,
          child: PdfNovaIconButton(icon: Icons.info_outline_rounded, tooltip: infoTooltip ?? title, onPressed: onInfo, color: context.pc.textTertiary, size: 40),
        ),
      ],
    );
  }

  Widget _card(BuildContext context) {
    final c = context.pc;
    final dot = AnimatedContainer(
      duration: PMotion.fast,
      width: 20,
      height: 20,
      decoration: BoxDecoration(
        shape: multi ? BoxShape.rectangle : BoxShape.circle,
        borderRadius: multi ? BorderRadius.circular(5) : null,
        color: selected ? c.brandStrong : Colors.transparent,
        border: Border.all(color: selected ? c.brandStrong : c.outlineVariant, width: 2),
      ),
      child: selected ? Icon(multi ? Icons.check_rounded : Icons.circle, size: multi ? 14 : 7, color: Colors.white) : null,
    );
    return Semantics(
      selected: selected,
      button: true,
      enabled: enabled,
      inMutuallyExclusiveGroup: !multi,
      label: [title, ?subtitle, ?badge].join('. '),
      excludeSemantics: true,
      onTap: enabled ? onTap : null,
      child: Opacity(
        opacity: enabled ? 1 : .5,
        child: Pressable(
          onTap: enabled ? onTap : null,
          borderRadius: BorderRadius.circular(PRadius.card),
          child: AnimatedContainer(
            duration: PMotion.base,
            // Stitch option card: white, rounded-xl; the chosen one on a primary tint with a 2 px primary ring.
            padding: EdgeInsets.fromLTRB(12, 12, onInfo == null ? 12 : 40, 12),
            decoration: BoxDecoration(
              color: selected ? c.brandTint.withValues(alpha: .4) : c.card,
              borderRadius: BorderRadius.circular(PRadius.card),
              border: Border.all(color: selected ? c.brandStrong : c.border, width: selected ? 2 : 1),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (icon != null) ...[
                  PdfNovaIconTile(icon: icon!, color: c.brand, size: 40),
                  const SizedBox(width: 12),
                ] else ...[
                  Padding(padding: const EdgeInsets.only(top: 1), child: dot),
                  const SizedBox(width: 12),
                ],
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Wrap(
                        spacing: 8,
                        runSpacing: 4,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          Text(title, style: PType.titleSm.copyWith(color: selected ? c.brandInk : c.textPrimary)),
                          if (badge != null)
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
                              decoration: BoxDecoration(color: selected ? c.brandStrong : c.brandTint, borderRadius: BorderRadius.circular(PRadius.pill)),
                              child: Text(
                                badge!.toUpperCase(),
                                style: PType.labelSm.copyWith(fontSize: 10, color: selected ? Colors.white : c.brandStrong, fontWeight: FontWeight.w700, letterSpacing: .4),
                              ),
                            ),
                        ],
                      ),
                      if (subtitle != null) ...[const SizedBox(height: 3), PdfNovaFitText(subtitle!, maxLines: 6, style: PType.bodySm.copyWith(color: c.textSecondary))],
                    ],
                  ),
                ),
                if (trailingIcon != null) ...[const SizedBox(width: 8), Icon(trailingIcon, size: 20, color: c.textTertiary)] else if (icon != null) ...[const SizedBox(width: 8), dot],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Title + subtitle + switch, on a soft tile (inside sections).
class PdfNovaSwitchRow extends StatelessWidget {
  const PdfNovaSwitchRow({super.key, required this.title, required this.value, required this.onChanged, this.subtitle, this.icon, this.tinted = true});
  final String title;
  final String? subtitle;
  final IconData? icon;
  final bool value;
  final ValueChanged<bool>? onChanged;
  final bool tinted;

  @override
  Widget build(BuildContext context) {
    final c = context.pc;
    return Padding(
      padding: const EdgeInsets.only(bottom: PSpace.sm),
      child: Material(
        color: tinted ? c.surfaceContainer.withValues(alpha: .5) : Colors.transparent,
        borderRadius: BorderRadius.circular(PRadius.input),
        child: InkWell(
          borderRadius: BorderRadius.circular(PRadius.input),
          onTap: onChanged == null ? null : () => onChanged!(!value),
          child: Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(12, 10, 10, 10),
            child: Row(
              children: [
                if (icon != null) ...[Icon(icon, size: 20, color: c.brandInk), const SizedBox(width: 12)],
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      PdfNovaFitText(title, maxLines: 3, style: PType.titleSm.copyWith(color: onChanged == null ? c.textTertiary : c.textPrimary)),
                      if (subtitle != null) ...[const SizedBox(height: 2), PdfNovaFitText(subtitle!, maxLines: 6, style: PType.bodySm.copyWith(color: c.textSecondary))],
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                ExcludeSemantics(
                  child: StitchToggle(value: value, onChanged: onChanged ?? (_) {}, semanticLabel: title),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Soft note card ("100 % on-device processing", "Redaction is irreversible").
class PdfNovaNoteCard extends StatelessWidget {
  const PdfNovaNoteCard({super.key, required this.title, this.body, this.icon = Icons.lock_outline_rounded, this.tone = TagTone.brand});
  final String title;
  final String? body;
  final IconData icon;
  final TagTone tone;

  @override
  Widget build(BuildContext context) {
    final c = context.pc;
    final (bg, fg) = switch (tone) {
      TagTone.warning => (c.warningTint, c.warningOn),
      TagTone.error => (c.errorTint, c.error),
      TagTone.success => (c.successTint.withValues(alpha: .35), c.successOn),
      _ => (c.surfaceContainer.withValues(alpha: .6), c.brandStrong),
    };
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(PRadius.card)),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(color: c.card, borderRadius: BorderRadius.circular(PRadius.input)),
            child: Icon(icon, size: 20, color: fg),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: PType.titleSm.copyWith(color: tone == TagTone.brand ? c.textPrimary : fg)),
                if (body != null) ...[const SizedBox(height: 3), Text(body!, style: PType.bodySm.copyWith(color: tone == TagTone.brand ? c.textSecondary : fg))],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Tiles in rows of [columns], each at least [aspect] (width / height) tall: the look of a fixed-ratio grid, without
/// the overflow when a small phone, a long word or large text needs more height (round 8 #70); such a tile grows
/// alone (its neighbours keep the minimum). Not lazy: for a handful of option tiles.
class PdfNovaGridRows extends StatelessWidget {
  const PdfNovaGridRows({super.key, required this.columns, required this.aspect, required this.children, this.spacing = 8});
  final int columns;
  final double aspect;
  final double spacing;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final minHeight = (box.maxWidth - spacing * (columns - 1)) / columns / aspect;
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (var r = 0; r * columns < children.length; r++)
            Padding(
              padding: EdgeInsets.only(top: r == 0 ? 0 : spacing),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (var i = r * columns; i < r * columns + columns; i++) ...[
                    if (i > r * columns) SizedBox(width: spacing),
                    Expanded(
                      child: i < children.length ? ConstrainedBox(constraints: BoxConstraints(minHeight: minHeight), child: children[i]) : const SizedBox(),
                    ),
                  ],
                ],
              ),
            ),
        ],
      );
    },
  );
}

/// [child] (a title block) with [trailing] (a pill, a tag, buttons) at its end, or under it when the space is
/// narrower than [minWidth] dp of 100 % text (it grows with the text size): on a small phone or with large text the
/// title keeps its room instead of breaking words (round 8 #70). Standard phones keep the one-row look.
class PdfNovaEndOrBelow extends StatelessWidget {
  const PdfNovaEndOrBelow({super.key, required this.child, required this.trailing, this.minWidth = 220, this.crossAxisAlignment = CrossAxisAlignment.center});
  final Widget child;
  final Widget trailing;
  final double minWidth;
  final CrossAxisAlignment crossAxisAlignment;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) => box.maxWidth >= MediaQuery.textScalerOf(context).scale(minWidth)
        ? Row(crossAxisAlignment: crossAxisAlignment, children: [Expanded(child: child), const SizedBox(width: 8), trailing])
        : Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [child, const SizedBox(height: 6), trailing],
          ),
  );
}

/// List / grid switch (Files, Tools): two icons on a container track, the chosen one lifted on a card.
class PdfNovaViewToggle extends StatelessWidget {
  const PdfNovaViewToggle({super.key, required this.grid, required this.onChanged, required this.listTooltip, required this.gridTooltip});
  final bool grid;
  final ValueChanged<bool> onChanged;
  final String listTooltip, gridTooltip;

  @override
  Widget build(BuildContext context) {
    final c = context.pc;
    Widget option(IconData icon, String tip, bool isGrid) {
      final selected = grid == isGrid;
      return Tooltip(
        message: tip,
        child: Semantics(
          button: true,
          selected: selected,
          label: tip,
          excludeSemantics: true,
          onTap: () => onChanged(isGrid),
          child: InkWell(
            onTap: () => onChanged(isGrid),
            borderRadius: BorderRadius.circular(PRadius.input),
            child: AnimatedContainer(
              duration: PMotion.fast,
              width: 48,
              height: 48, // Android's minimum touch target (round 23 audit: 44)
              decoration: BoxDecoration(color: selected ? c.card : Colors.transparent, borderRadius: BorderRadius.circular(PRadius.input), boxShadow: selected ? PShadow.card(c) : null),
              child: Icon(icon, color: selected ? c.brand : c.textSecondary),
            ),
          ),
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(color: c.container, borderRadius: BorderRadius.circular(PRadius.card)),
      child: Row(mainAxisSize: MainAxisSize.min, children: [option(Icons.view_list_rounded, listTooltip, false), option(Icons.grid_view_rounded, gridTooltip, true)]),
    );
  }
}

/// Tiny corner pill for cards and grid tiles: "PRO" (solid brand) or "FREE" (soft green).
class PdfNovaTierPill extends StatelessWidget {
  const PdfNovaTierPill({super.key, required this.pro, required this.label});
  final bool pro;
  final String label;

  @override
  Widget build(BuildContext context) {
    final c = context.pc;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        gradient: pro ? LinearGradient(colors: [c.brandStrong, c.brandDeep]) : null,
        color: pro ? null : c.successTint.withValues(alpha: .6),
        borderRadius: BorderRadius.circular(PRadius.badge),
      ),
      child: Text(
        label,
        style: PType.labelSm.copyWith(fontSize: 9.5, height: 1.2, fontWeight: FontWeight.w800, letterSpacing: .6, color: pro ? Colors.white : c.successOn),
      ),
    );
  }
}

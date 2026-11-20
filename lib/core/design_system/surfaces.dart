import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../config/app_config.dart';

import 'brand_mark.dart';
import 'buttons.dart';
import 'fit_text.dart';
import 'tokens.dart';

/// `proxyDecorator` of every reorderable list (M4): the dragged row lifts — grows to 105 %, gains a deep shadow and a
/// brand border — and settles back on drop while Flutter slides the other rows out of its way. [inset] is the row's own
/// outer spacing (the border hugs the card, not its gap); [radius] the card's corners. Reduced motion: no growth.
ReorderItemProxyDecorator pdfNovaLift({EdgeInsetsGeometry inset = EdgeInsets.zero, double radius = PRadius.card}) =>
    (child, index, animation) => AnimatedBuilder(
      animation: animation,
      child: child,
      builder: (context, child) {
        final c = context.pc;
        final t = Curves.easeOut.transform(animation.value);
        final shape = BorderRadius.circular(radius);
        Widget frame(Decoration d) => Positioned.fill(child: IgnorePointer(child: Padding(padding: inset, child: DecoratedBox(decoration: d))));
        return Transform.scale(
          scale: MediaQuery.disableAnimationsOf(context) ? 1.0 : 1 + (PMotion.liftScale - 1) * t,
          child: Material(
            type: MaterialType.transparency,
            child: Stack(
              children: [
                frame(BoxDecoration(borderRadius: shape, boxShadow: [BoxShadow(color: c.brand.withValues(alpha: .24 * t), blurRadius: 18 * t, offset: Offset(0, 8 * t))])),
                child!,
                frame(BoxDecoration(borderRadius: shape, border: Border.all(color: c.brand.withValues(alpha: t), width: 1.5))),
              ],
            ),
          ),
        );
      },
    );

/// Level-1 card: the [PdfNovaSurface] (white, 12 px radius, hairline border, soft lift).
class PdfNovaCard extends StatelessWidget {
  const PdfNovaCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(PSpace.md),
    this.onTap,
    this.onLongPress,
    this.color,
    this.semanticLabel,
    this.selected = false,
    this.raised = false,
  });
  final Widget child;

  /// A soft lift ([PShadow.raised]) for cards that should stand off the page (tool cards).
  final bool raised;
  final EdgeInsetsGeometry padding;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;
  final Color? color;
  final String? semanticLabel;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    final c = context.pc;
    final body = AnimatedContainer(
      duration: PMotion.base,
      padding: padding,
      decoration: PdfNovaSurface.of(c, color: color, selected: selected, raised: raised),
      // Ink (ListTile, InkWell) inside the card paints on the card, not hidden under its decoration.
      child: Material(type: MaterialType.transparency, child: child),
    );
    if (onTap == null && onLongPress == null) return body;
    return Pressable(onTap: onTap, onLongPress: onLongPress, borderRadius: BorderRadius.circular(PRadius.card), semanticLabel: semanticLabel, child: body);
  }
}

enum TagTone { neutral, brand, success, warning, error, ai, premium }

/// Micro badges: "Encrypted", "Signed", "OCR Ready", "PDF", "-80%", "AI Copilot".
class PdfNovaTag extends StatelessWidget {
  const PdfNovaTag(this.label, {super.key, this.icon, this.tone = TagTone.neutral, this.solid = false});
  final String label;
  final IconData? icon;
  final TagTone tone;
  final bool solid;

  @override
  Widget build(BuildContext context) {
    final c = context.pc;
    final (bg, fg) = switch (tone) {
      TagTone.neutral => (c.containerHigh, c.textSecondary),
      TagTone.brand => (c.brandTint.withValues(alpha: .7), c.brandStrong == c.brand ? c.brand : c.brand),
      TagTone.success => (c.successTint, c.successOn),
      TagTone.warning => (c.warningTint, c.warningOn),
      TagTone.error => (c.errorTint, c.error),
      TagTone.ai => (c.aiTint, c.aiOn),
      TagTone.premium => (c.premiumTint, c.premium),
    };
    final background = solid ? fg : bg;
    // Solid: the tone's ink becomes the fill. On dark those inks are light (lavender, coral, mint), so the label turns
    // dark on any fill lighter than the white/black crossover (white on the dark AI Copilot badge read at 1.6:1).
    final foreground = solid ? (background.computeLuminance() > .18 ? PdfNovaColors.dark.canvas : Colors.white) : fg;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(color: background, borderRadius: BorderRadius.circular(PRadius.badge)),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[Icon(icon, size: 12, color: foreground), const SizedBox(width: 4)],
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              softWrap: false,
              overflow: TextOverflow.ellipsis,
              style: PType.labelSm.copyWith(color: foreground),
            ),
          ),
        ],
      ),
    );
  }
}

class PdfNovaAiBadge extends StatelessWidget {
  const PdfNovaAiBadge({super.key, this.label = 'AI Copilot', this.solid = false});
  final String label;
  final bool solid;
  @override
  Widget build(BuildContext context) => PdfNovaTag(label, icon: Icons.auto_awesome, tone: TagTone.ai, solid: solid);
}

class PdfNovaPremiumBadge extends StatelessWidget {
  const PdfNovaPremiumBadge({super.key, this.label = 'PRO'});
  final String label;
  @override
  Widget build(BuildContext context) => PdfNovaTag(label, icon: Icons.workspace_premium_outlined, tone: TagTone.premium);
}

/// "Recent Documents (14) ........ See all"
class PdfNovaSectionHeader extends StatelessWidget {
  const PdfNovaSectionHeader({super.key, required this.title, this.count, this.actionLabel, this.onAction, this.caps = false, this.dotColor, this.leadingIcon, this.trailingText});
  final String title;
  final int? count;
  final String? actionLabel;
  final VoidCallback? onAction;
  final bool caps; // "QUICK ACTIONS" style
  final Color? dotColor; // Tools suite category dot
  final IconData? leadingIcon;
  final String? trailingText;

  @override
  Widget build(BuildContext context) {
    final c = context.pc;
    final style = caps ? PType.labelMd.copyWith(color: c.textTertiary, letterSpacing: 1.2, fontWeight: FontWeight.w600) : PType.headlineSm.copyWith(color: c.textPrimary);
    return Semantics(
      header: true,
      child: Padding(
        padding: const EdgeInsets.only(bottom: PSpace.gutterSm),
        child: Row(
          children: [
            if (dotColor != null) ...[
              Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(color: dotColor, shape: BoxShape.circle),
              ),
              const SizedBox(width: 10),
            ],
            if (leadingIcon != null) ...[Icon(leadingIcon, size: 18, color: c.brand), const SizedBox(width: 8)],
            Expanded(
              child: Row(
                children: [
                  Flexible(child: PdfNovaFitText(caps ? title.toUpperCase() : title, maxLines: 2, minScale: .8, style: style)),
                  if (count != null) ...[
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                      decoration: BoxDecoration(color: c.containerHigh, borderRadius: BorderRadius.circular(PRadius.pill)),
                      child: Text(
                        '$count',
                        style: PType.labelMd.copyWith(color: c.textSecondary, fontWeight: FontWeight.w600),
                      ),
                    ),
                  ],
                ],
              ),
            ),
            if (trailingText != null) Text(trailingText!, style: PType.micro.copyWith(color: c.textTertiary, letterSpacing: 1)),
            if (actionLabel != null) TextButton(onPressed: onAction, child: Text(actionLabel!)),
          ],
        ),
      ),
    );
  }
}

/// Square rounded tile holding a tool icon on a tinted background.
class PdfNovaIconTile extends StatelessWidget {
  const PdfNovaIconTile({super.key, required this.icon, this.color, this.background, this.size = 48, this.iconSize});
  final IconData icon;
  final Color? color;
  final Color? background;
  final double size;
  final double? iconSize;

  @override
  Widget build(BuildContext context) {
    final c = context.pc;
    final fg = color ?? c.brand;
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(color: background ?? fg.withValues(alpha: .10), borderRadius: BorderRadius.circular(size * .28)),
      child: Icon(icon, color: fg, size: iconSize ?? size * .48),
    );
  }
}

/// Header: [mark] PDF NOVA ..... [cta] search (avatar). The section name is not shown (the bottom nav already
/// says where you are) but stays the screen-reader heading.
class PdfNovaTopBar extends StatelessWidget implements PreferredSizeWidget {
  const PdfNovaTopBar({super.key, required this.section, this.cta, this.onSearch, this.onProfile, this.profileTooltip = 'Your ${AppConfig.appName}', this.breadcrumb = false, this.proChip = false});
  final String section;
  final bool breadcrumb; // Stitch Settings header: "PDF NOVA › Settings"
  final bool proChip; // Premium: a PRO chip beside the name (Stitch main-tab header)
  final Widget? cta; // ✦ UPGRADE, or the PRO badge for Premium users
  final VoidCallback? onSearch;
  final VoidCallback? onProfile;
  final String profileTooltip;

  @override
  Size get preferredSize => const Size.fromHeight(64);

  @override
  Widget build(BuildContext context) {
    final c = context.pc;
    // No backdrop blur: the tab screens never scroll under this bar, so it would only blur the flat page background
    // (same pixels) while costing a full-width blur pass on every frame of every main tab.
    return ClipRect(
      child: Container(
        decoration: BoxDecoration(
          color: c.glass,
          boxShadow: [BoxShadow(color: c.shadow.withValues(alpha: .04), blurRadius: 12, offset: const Offset(0, 4))],
        ),
        child: SafeArea(
          bottom: false,
          child: SizedBox(
            height: 64,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: PSpace.margin - 4),
              child: MediaQuery.withClampedTextScaling(
                maxScaleFactor: 1.2,
                child: Row(
                  children: [
                    Expanded(
                      child: Semantics(
                        header: true,
                        label: '${AppConfig.appName}, $section',
                        excludeSemantics: true,
                        child: Align(
                          alignment: AlignmentDirectional.centerStart,
                          child: breadcrumb
                              ? Row(
                                  children: [
                                    const Flexible(child: PdfNovaLogo(height: 39)), // the supplied wordmark carries the name; scales down, never clips
                                    Padding(
                                      padding: const EdgeInsets.symmetric(horizontal: 4),
                                      child: Icon(Icons.chevron_right_rounded, size: 16, color: c.outline),
                                    ),
                                    Flexible(
                                      child: Text(
                                        section,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: PType.bodyMd.copyWith(color: c.textSecondary),
                                      ),
                                    ),
                                  ],
                                )
                              // Main tabs: the wordmark (+ PRO) only — the bottom navigation already names the section (#13).
                              : Column(
                                  mainAxisSize: MainAxisSize.min,
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        const Flexible(child: PdfNovaLogo(height: 39)), // the supplied wordmark carries the name; scales down, never clips
                                        if (proChip) ...[
                                          const SizedBox(width: 6),
                                          Container(
                                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                            decoration: BoxDecoration(color: c.brandTint, borderRadius: BorderRadius.circular(PRadius.pill)),
                                            child: Text(
                                              'PRO',
                                              style: PType.labelSm.copyWith(color: c.brandInk, fontWeight: FontWeight.w600),
                                            ),
                                          ),
                                        ],
                                      ],
                                    ),
                                  ],
                                ),
                        ),
                      ),
                    ),
                    if (cta != null) Padding(padding: const EdgeInsetsDirectional.only(end: 4), child: cta),
                    if (onSearch != null)
                      PdfNovaIconButton(
                        icon: Icons.search_rounded,
                        glyph: (color, size) => PdfNovaSearchGlyph(color: color, size: size),
                        tooltip: MaterialLocalizations.of(context).searchFieldLabel,
                        onPressed: onSearch,
                      ),
                    if (onProfile != null) PdfNovaProfileButton(tooltip: profileTooltip, onTap: onProfile!),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Screen header for pushed flows: back • title/subtitle • actions.
/// Stitch: a 32 px primary avatar inside a 44 px touch target (main tabs and tool headers).
class PdfNovaProfileButton extends StatelessWidget {
  const PdfNovaProfileButton({super.key, required this.tooltip, required this.onTap});
  final String tooltip;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    label: tooltip,
    excludeSemantics: true,
    onTap: onTap,
    child: Tooltip(
      message: tooltip,
      child: InkResponse(
        onTap: onTap,
        radius: 24,
        child: SizedBox.square(
          dimension: 48, // the 32 dp avatar in a 48 dp target (round 8 #69)
          child: Center(
            child: Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(color: context.pc.brandStrong, shape: BoxShape.circle),
              child: const Icon(Icons.person_rounded, size: 18, color: Colors.white),
            ),
          ),
        ),
      ),
    ),
  );
}

class PdfNovaFlowHeader extends StatelessWidget implements PreferredSizeWidget {
  const PdfNovaFlowHeader({
    super.key,
    required this.title,
    this.subtitle,
    this.actions = const [],
    this.onBack,
    this.backIcon = Icons.arrow_back_rounded,
    this.titleBadge,
    this.overline,
    this.showLogo = true,
  });
  final String title;
  final Widget? subtitle;
  final List<Widget> actions;
  final VoidCallback? onBack;
  final IconData backIcon;
  final Widget? titleBadge;
  final String? overline; // Stitch: small primary caps above the title (the tool's family)
  final bool showLogo;

  bool get _tall => subtitle != null && overline != null;

  @override
  Size get preferredSize => Size.fromHeight(_tall ? 64 : 52);

  @override
  Widget build(BuildContext context) {
    final c = context.pc;
    // Stitch tool header: h-14, back · logo · overline + title-md · actions, on a frosted surface with a hairline shadow.
    return Container(
      decoration: BoxDecoration(
        color: c.canvas.withValues(alpha: .96),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: .04), blurRadius: 8, offset: const Offset(0, 1))],
      ),
      child: Material(
        type: MaterialType.transparency,
        child: SafeArea(
          bottom: false,
          child: SizedBox(
            height: _tall ? 64 : 52, // compact (owner, round 9 #32): 48 dp targets, less padding
            child: Padding(
              padding: const EdgeInsetsDirectional.only(start: 4, end: 8),
              child: Row(
                children: [
                  PdfNovaIconButton(icon: backIcon, tooltip: MaterialLocalizations.of(context).backButtonTooltip, color: c.textSecondary, onPressed: onBack ?? () => Navigator.of(context).maybePop()),
                  // The wordmark is ~3x wider than the old square mark: with three or more actions it gives its room to the title.
                  if (showLogo && actions.length < 3) ...[const PdfNovaLogo(height: 26), const SizedBox(width: 8)] else const SizedBox(width: 4),
                  Expanded(
                    // Title lines stop growing at 130 % text (the body keeps the user's full size) so the bar never overflows.
                    child: MediaQuery.withClampedTextScaling(
                      maxScaleFactor: 1.3,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (overline != null)
                            Text(
                              overline!.toUpperCase(),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: PType.labelSm.copyWith(color: c.brandInk, letterSpacing: .8, height: 1.2),
                            ),
                          Row(
                            children: [
                              Flexible(
                                child: Semantics(
                                  header: true,
                                  child: Text(
                                    title,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: PType.titleMd.copyWith(color: c.textPrimary, height: 1.25),
                                  ),
                                ),
                              ),
                              if (titleBadge != null) ...[const SizedBox(width: 8), titleBadge!],
                            ],
                          ),
                          if (subtitle != null) Padding(padding: const EdgeInsets.only(top: 1), child: subtitle!),
                        ],
                      ),
                    ),
                  ),
                  ...actions,
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Stylised page thumbnail from Stitch: tinted top band, text lines, "PDF" footer label.
/// Used as placeholder until (or instead of) a real rendered page.
class PdfNovaThumbPlaceholder extends StatelessWidget {
  const PdfNovaThumbPlaceholder({super.key, this.accent, this.width = 56, this.height = 64, this.label = 'PDF'});
  final Color? accent;
  final double width;
  final double height;
  final String label;

  @override
  Widget build(BuildContext context) {
    final c = context.pc;
    final a = accent ?? c.iris;
    Widget line(double w) => Container(
      width: width * w,
      height: 3,
      margin: const EdgeInsets.only(top: 5),
      decoration: BoxDecoration(color: c.containerHigh, borderRadius: BorderRadius.circular(2)),
    );
    return Container(
      width: width,
      height: height,
      padding: const EdgeInsets.fromLTRB(8, 8, 8, 6),
      decoration: BoxDecoration(color: c.container, borderRadius: BorderRadius.circular(PRadius.badge)),
      // A Stack, not a Spacer in the Column: squeezed below its design size (the 44 × 52 slot of the document menu)
      // the label overlaps the lines instead of overflowing; at the design size it sits exactly where it did.
      child: Stack(
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                height: 8,
                decoration: BoxDecoration(color: a.withValues(alpha: .7), borderRadius: BorderRadius.circular(3)),
              ),
              line(.6),
              line(.5),
              line(.35),
            ],
          ),
          Positioned(
            right: 0,
            bottom: 0,
            child: Text(label, style: PType.micro.copyWith(color: c.brand)),
          ),
        ],
      ),
    );
  }
}

/// Document list row: thumbnail • title • meta • tags • star • more.
class PdfNovaDocumentRow extends StatelessWidget {
  const PdfNovaDocumentRow({
    super.key,
    required this.title,
    required this.meta,
    required this.thumbnail,
    this.tags = const [],
    this.favorite = false,
    this.onTap,
    this.onFavorite,
    this.onMore,
    this.onLongPress,
    this.selected = false,
    this.favoriteTooltip = 'Favorite',
    this.moreTooltip = 'More options',
  });
  final String title;
  final String meta;
  final Widget thumbnail;
  final List<Widget> tags;
  final bool favorite;
  final VoidCallback? onTap;
  final VoidCallback? onFavorite;
  final VoidCallback? onMore;
  final VoidCallback? onLongPress;
  final bool selected;
  final String favoriteTooltip;
  final String moreTooltip;

  @override
  Widget build(BuildContext context) {
    final c = context.pc;
    return PdfNovaCard(
      onTap: onTap,
      onLongPress: onLongPress,
      selected: selected,
      semanticLabel: '$title. $meta',
      padding: const EdgeInsetsDirectional.fromSTEB(PSpace.md, 14, 4, 14),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(PRadius.badge),
            child: SizedBox(width: 56, height: 64, child: thumbnail),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: PType.titleMd.copyWith(color: c.textPrimary, fontSize: 17),
                ),
                const SizedBox(height: 3),
                Text(
                  meta,
                  maxLines: 2, // pages • size • date: the date is the useful part and was cut on phones
                  overflow: TextOverflow.ellipsis,
                  style: PType.bodySm.copyWith(color: c.textSecondary, fontSize: 14),
                ),
                if (tags.isNotEmpty) ...[const SizedBox(height: 6), Wrap(spacing: 6, runSpacing: 4, children: tags)],
              ],
            ),
          ),
          if (onFavorite != null)
            PdfNovaIconButton(
              icon: favorite ? Icons.star_rounded : Icons.star_outline_rounded,
              tooltip: favoriteTooltip,
              color: favorite ? c.premium : c.textTertiary, // premium amber: 3.2:1 on the white card (warning was 2.2:1)
              onPressed: onFavorite,
              size: 40,
            ),
          if (onMore != null) PdfNovaIconButton(icon: Icons.more_vert_rounded, tooltip: moreTooltip, onPressed: onMore, size: 40),
        ],
      ),
    );
  }
}

/// Grid card variant of a document (Files grid mode).
class PdfNovaDocumentCard extends StatelessWidget {
  const PdfNovaDocumentCard({
    super.key,
    required this.title,
    required this.meta,
    required this.thumbnail,
    this.favorite = false,
    this.onTap,
    this.onMore,
    this.onLongPress,
    this.selected = false,
    this.moreTooltip = 'More options',
  });
  final String moreTooltip;
  final String title;
  final String meta;
  final Widget thumbnail;
  final bool favorite;
  final VoidCallback? onTap;
  final VoidCallback? onMore;
  final VoidCallback? onLongPress;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    final c = context.pc;
    return PdfNovaCard(
      onTap: onTap,
      onLongPress: onLongPress,
      selected: selected,
      semanticLabel: '$title. $meta',
      padding: const EdgeInsets.all(10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Stack(
              children: [
                Positioned.fill(
                  child: ClipRRect(borderRadius: BorderRadius.circular(PRadius.sm), child: thumbnail),
                ),
                if (favorite) Positioned(top: 6, right: 6, child: Icon(Icons.star_rounded, color: c.premium, size: 20)),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: PType.labelLg.copyWith(color: c.textPrimary, fontWeight: FontWeight.w600),
                    ),
                    Text(
                      meta,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: PType.labelMd.copyWith(color: c.textTertiary),
                    ),
                  ],
                ),
              ),
              if (onMore != null) PdfNovaIconButton(icon: Icons.more_vert_rounded, tooltip: moreTooltip, onPressed: onMore, size: 36),
            ],
          ),
        ],
      ),
    );
  }
}

/// Tools-suite row: icon tile • title (+badge) • two-line description • info button. Tapping the row opens the
/// tool; the info button (and long-press) explain it.
class PdfNovaToolRow extends StatelessWidget {
  const PdfNovaToolRow({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.color,
    this.badge,
    this.onTap,
    this.onInfo,
    this.infoTooltip,
    this.enabled = true,
    this.disabledReason,
  });
  final IconData icon;
  final String title;
  final String subtitle;
  final Color color;
  final Widget? badge;
  final VoidCallback? onTap;
  final VoidCallback? onInfo;
  final String? infoTooltip;
  final bool enabled;
  final String? disabledReason;

  @override
  Widget build(BuildContext context) {
    final c = context.pc;
    return Opacity(
      opacity: enabled ? 1 : .5,
      child: PdfNovaCard(
        onTap: onTap,
        onLongPress: onInfo,
        semanticLabel: enabled ? '$title. $subtitle' : '$title. ${disabledReason ?? ''}',
        padding: EdgeInsetsDirectional.fromSTEB(PSpace.md, 14, onInfo != null ? 4 : PSpace.md, 14),
        child: Row(
          children: [
            PdfNovaIconTile(icon: icon, color: color, size: 48),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Flexible(
                        child: Text(
                          title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: PType.titleMd.copyWith(color: c.textPrimary),
                        ),
                      ),
                      if (badge != null) ...[const SizedBox(width: 8), badge!],
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(
                    enabled ? subtitle : (disabledReason ?? subtitle),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: PType.bodySm.copyWith(color: c.textSecondary),
                  ),
                ],
              ),
            ),
            if (!enabled)
              Padding(
                padding: const EdgeInsetsDirectional.only(start: 8),
                child: Icon(Icons.lock_outline_rounded, color: c.disabled),
              )
            else if (onInfo != null)
              // Its own node: TalkBack can reach "About …" separately from the row (which opens the tool).
              Semantics(
                container: true,
                child: PdfNovaIconButton(icon: Icons.info_outline_rounded, tooltip: infoTooltip ?? title, onPressed: onInfo, color: c.textTertiary),
              )
            else
              Icon(Icons.chevron_right_rounded, color: c.disabled),
          ],
        ),
      ),
    );
  }
}

/// Popular-tools grid card (Home): icon, badge and info button on top, then the title and a two-line description.
class PdfNovaToolCard extends StatelessWidget {
  const PdfNovaToolCard({super.key, required this.icon, required this.title, required this.subtitle, required this.color, this.badge, this.onTap, this.onInfo, this.infoTooltip});
  final IconData icon;
  final String title;
  final String subtitle;
  final Color color;
  final Widget? badge;
  final VoidCallback? onTap;
  final VoidCallback? onInfo;
  final String? infoTooltip;

  /// Height the card needs at the current text size (grid cells use it, so a description never gets cut).
  static double extentFor(BuildContext context) {
    final t = MediaQuery.textScalerOf(context);
    return PSpace.md * 2 + 48 + 12 + t.scale(17) * 1.3 + 2 + t.scale(13) * (18 / 13) * 2 + 6;
  }

  @override
  Widget build(BuildContext context) {
    final c = context.pc;
    return PdfNovaCard(
      raised: true,
      onTap: onTap,
      onLongPress: onInfo,
      semanticLabel: '$title. $subtitle',
      padding: const EdgeInsets.all(PSpace.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            height: 48,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                PdfNovaIconTile(icon: icon, color: color, size: 48),
                Expanded(
                  child: Align(
                    alignment: AlignmentDirectional.topEnd,
                    // A long badge shrinks rather than running under the info button.
                    child: Padding(
                      padding: const EdgeInsetsDirectional.only(start: 6, top: 4),
                      child: badge == null ? null : FittedBox(fit: BoxFit.scaleDown, alignment: AlignmentDirectional.topEnd, child: badge),
                    ),
                  ),
                ),
                if (onInfo != null)
                  Transform.translate(
                    offset: Offset(Directionality.of(context) == TextDirection.rtl ? -10 : 10, -10), // the 48 dp target reaches into the padding
                    child: Semantics(
                      container: true,
                      child: PdfNovaIconButton(icon: Icons.info_outline_rounded, tooltip: infoTooltip ?? title, onPressed: onInfo, color: c.textTertiary),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Text(
            title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: PType.titleMd.copyWith(color: c.textPrimary, fontSize: 17),
          ),
          const SizedBox(height: 2),
          Text(
            subtitle,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: PType.bodySm.copyWith(color: c.textSecondary),
          ),
        ],
      ),
    );
  }
}

/// Home Quick Actions card (2×2 grid): icon tile, title, one-line subtitle. [primary] = the emphasised Scan card,
/// filled with the accent.
class PdfNovaActionCard extends StatelessWidget {
  const PdfNovaActionCard({super.key, required this.icon, required this.title, required this.subtitle, required this.onTap, this.primary = false});
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;
  final bool primary;

  static final _title = PType.titleMd.copyWith(fontWeight: FontWeight.w700, fontSize: 16.5);
  static final _subtitle = PType.bodySm;

  /// Height of a card [width] wide showing [title] and [subtitle] (one or two lines) at the current text size, so
  /// the two cards of a row can share the taller one's height.
  static double heightFor(BuildContext context, String title, String subtitle, double width) {
    TextPainter measure(String s, TextStyle style, int lines) => TextPainter(
      text: TextSpan(text: s, style: style),
      textDirection: Directionality.of(context),
      textScaler: MediaQuery.textScalerOf(context),
      maxLines: lines,
    )..layout(maxWidth: math.max(1, width - 32)); // padding 26 + border 2, and a margin: a line too few overflows
    return 14 + 40 + 14 + measure(title, _title, 1).height + 2 + measure(subtitle, _subtitle, 2).height + 14 + 2;
  }

  @override
  Widget build(BuildContext context) {
    final c = context.pc;
    final fg = primary ? Colors.white : c.textPrimary;
    return Semantics(
      button: true,
      label: '$title. $subtitle',
      excludeSemantics: true,
      onTap: onTap,
      child: Pressable(
        onTap: onTap,
        borderRadius: BorderRadius.circular(PRadius.card + 2),
        child: Container(
          padding: const EdgeInsetsDirectional.fromSTEB(14, 14, 12, 14),
          decoration: BoxDecoration(
            color: primary ? null : c.card,
            gradient: primary ? LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [c.brandStrong, Color.lerp(c.brandStrong, c.brandDeep, .6)!]) : null,
            borderRadius: BorderRadius.circular(PRadius.card + 2),
            border: primary ? null : Border.all(color: c.border),
            boxShadow: primary ? PShadow.bloom(c) : PShadow.raised(c),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(color: primary ? Colors.white.withValues(alpha: .18) : c.brandTint.withValues(alpha: .8), borderRadius: BorderRadius.circular(PRadius.input)),
                child: Icon(icon, size: 22, color: primary ? Colors.white : c.brand),
              ),
              const SizedBox(height: 14),
              PdfNovaFitText(title, style: _title.copyWith(color: fg)),
              const SizedBox(height: 2),
              PdfNovaFitText(subtitle, maxLines: 2, style: _subtitle.copyWith(color: primary ? Colors.white.withValues(alpha: .78) : c.textSecondary)),
            ],
          ),
        ),
      ),
    );
  }
}

/// Settings group card with dividers between children.
class PdfNovaSettingsGroup extends StatelessWidget {
  const PdfNovaSettingsGroup({super.key, required this.children});
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return PdfNovaCard(
      padding: EdgeInsets.zero,
      child: Column(
        children: [
          for (var i = 0; i < children.length; i++) ...[if (i > 0) const Divider(indent: PSpace.md, endIndent: PSpace.md), children[i]],
        ],
      ),
    );
  }
}

class PdfNovaSettingsTile extends StatelessWidget {
  const PdfNovaSettingsTile({super.key, required this.icon, required this.title, this.subtitle, this.trailing, this.onTap, this.iconColor, this.value});
  final IconData icon;
  final String title;
  final String? subtitle;
  final Widget? trailing;
  final VoidCallback? onTap;
  final Color? iconColor;
  final String? value;

  @override
  Widget build(BuildContext context) {
    final c = context.pc;
    final valueStyle = PType.bodyMd.copyWith(color: c.textSecondary);
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(PRadius.card),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 60),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: PSpace.md, vertical: 12),
          child: LayoutBuilder(
            builder: (context, box) {
              // Title and value share the line when both fit (the title's longest word included); otherwise the
              // value goes under the title, so neither is squeezed into broken words.
              final scaler = MediaQuery.textScalerOf(context);
              final dir = Directionality.of(context);
              double w(String s, TextStyle st) => (TextPainter(
                text: TextSpan(text: s, style: st),
                textDirection: dir,
                textScaler: scaler,
                maxLines: 1,
              )..layout()).width;
              final side = 50.0 + (trailing != null || onTap != null ? 36 : 0);
              final stacked = value != null && w(value!, valueStyle) + 8 + side + w(title.split(' ').reduce((a, b) => a.length >= b.length ? a : b), PType.titleMd) * 1.6 > box.maxWidth;
              return Row(
                children: [
                  PdfNovaIconTile(icon: icon, size: 36, color: iconColor ?? c.textSecondary, background: (iconColor ?? c.brand).withValues(alpha: .08)),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        PdfNovaFitText(title, maxLines: 3, minScale: .85, style: PType.titleMd.copyWith(color: c.textPrimary)),
                        if (subtitle != null) ...[const SizedBox(height: 2), PdfNovaFitText(subtitle!, maxLines: 6, minScale: .9, style: PType.bodySm.copyWith(color: c.textSecondary))],
                        if (stacked) ...[
                          const SizedBox(height: 2),
                          Text(
                            value!,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: valueStyle.copyWith(color: c.brand),
                          ),
                        ],
                      ],
                    ),
                  ),
                  if (value != null && !stacked) ...[
                    const SizedBox(width: 8),
                    ConstrainedBox(
                      constraints: BoxConstraints(maxWidth: box.maxWidth * .45),
                      child: Text(value!, textAlign: TextAlign.end, maxLines: 1, overflow: TextOverflow.ellipsis, softWrap: false, style: valueStyle),
                    ),
                  ],
                  if (trailing != null) ...[const SizedBox(width: 8), trailing!] else if (onTap != null) Icon(Icons.chevron_right_rounded, color: c.disabled),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

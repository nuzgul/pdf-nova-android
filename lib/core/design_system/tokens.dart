import 'dart:math' as math;

import 'package:flutter/material.dart';

/// PDF NOVA design tokens, taken from the Stitch "Luminous Utility" design system
/// (project 3398896760604376403, asset 0d9828d0a9934c81a94082127f02343f).
/// See design_reference/design_system/DESIGN.md for the source values.
@immutable
class PdfNovaColors extends ThemeExtension<PdfNovaColors> {
  const PdfNovaColors({
    required this.canvas,
    required this.card,
    required this.container,
    required this.containerHigh,
    required this.border,
    required this.divider,
    required this.textPrimary,
    required this.textSecondary,
    required this.textTertiary,
    required this.disabled,
    required this.brand,
    required this.brandStrong,
    required this.brandOn,
    required this.iris,
    required this.brandTint,
    required this.aiTint,
    required this.aiOn,
    required this.success,
    required this.successTint,
    required this.successOn,
    required this.warning,
    required this.warningTint,
    required this.warningOn,
    required this.error,
    required this.errorTint,
    required this.errorStrong,
    required this.premium,
    required this.premiumTint,
    required this.glass,
    required this.glassBorder,
    required this.shadow,
    required this.scrim,
    required this.pageBackdrop,
    required this.surfaceContainer,
    required this.outline,
    required this.outlineVariant,
    required this.tertiary,
  });

  final Color canvas; // Level 0
  final Color card; // Level 1
  final Color container; // search fields, secondary buttons
  final Color containerHigh; // pressed / segmented track
  final Color border;
  final Color divider;
  final Color textPrimary;
  final Color textSecondary;
  final Color textTertiary;
  final Color disabled;
  final Color brand; // primary accent: text, icons, outlines (default PDF NOVA crimson)
  final Color brandStrong; // primary fills with white text / icons (CTAs, selected controls)
  final Color brandOn;
  final Color iris; // #7C6EE6 Electric Iris
  final Color brandTint;
  final Color aiTint;
  final Color aiOn;
  final Color success;
  final Color successTint;
  final Color successOn;
  final Color warning;
  final Color warningTint;
  final Color warningOn;
  final Color error;
  final Color errorTint;
  final Color errorStrong; // destructive fills with white text (error is a text / icon colour: light on dark)
  final Color premium;
  final Color premiumTint;
  final Color glass; // Level 2 frosted bars
  final Color glassBorder;
  final Color shadow;
  final Color scrim;
  final Color pageBackdrop; // behind PDF pages in the viewer
  // Stitch roles: surface-container (icon tiles, tracks), outline, outline-variant (hairlines), tertiary (positive).
  final Color surfaceContainer;
  final Color outline;
  final Color outlineVariant;
  final Color tertiary;

  /// The accent as a text / icon colour: [brandStrong] in light, [brand] in dark (the dark [brandStrong] is a fill for
  /// white labels and read at 2.6–4:1 as text on the dark surfaces), its lightness moved just enough to reach 4.5:1 on
  /// every surface of the palette (some optional accents did not: round 23 audit). Computed once per palette.
  Color get brandInk => _ink[this] ??= readable(card.computeLuminance() < .2 ? brand : brandStrong, [canvas, card, container, containerHigh, surfaceContainer, pageBackdrop]);

  static final _ink = Expando<Color>();

  /// [color] with its lightness moved just enough to reach 4.5:1 on every one of [surfaces] (lighter on dark ones).
  static Color readable(Color color, List<Color> surfaces) {
    double ratio(Color a, Color b) {
      final la = a.computeLuminance(), lb = b.computeLuminance();
      return (math.max(la, lb) + .05) / (math.min(la, lb) + .05);
    }

    final lighter = surfaces.first.computeLuminance() < .2;
    var hsl = HSLColor.fromColor(color);
    while (surfaces.any((s) => ratio(hsl.toColor(), s) < 4.5) && hsl.lightness > .02 && hsl.lightness < .98) {
      hsl = hsl.withLightness((hsl.lightness + (lighter ? .01 : -.01)).clamp(0, 1));
    }
    return hsl.toColor();
  }

  static const light = PdfNovaColors(
    canvas: Color(0xFFFAF8FF),
    card: Color(0xFFFFFFFF),
    container: Color(0xFFF3F3F8), // neutral greys (not lavender) so the red primary reads clean
    containerHigh: Color(0xFFE8E8F0),
    border: Color(0x80C7C4D8), // the surface hairline (outline-variant at 50 %)
    divider: Color(0xFFECECF3),
    textPrimary: Color(0xFF171B26),
    textSecondary: Color(0xFF464555),
    textTertiary: Color(0xFF5A6679), // ≥ 4.77:1 on every light surface (was #64748B: 3.9:1 on containerHigh)
    disabled: Color(0xFFC7C4D8),
    brand: Color(0xFFC62839), // PDF NOVA crimson (white on it 5.6:1)
    brandStrong: Color(0xFFB3243A), // filled CTAs (white on it 6.5:1)
    brandOn: Color(0xFFFFFFFF),
    iris: Color(0xFF7C6EE6), // supporting indigo-iris (AI, secondary)
    brandTint: Color(0xFFFCE4E8),
    aiTint: Color(0xFFEEF2FF),
    aiOn: Color(0xFF4F46E5),
    success: Color(0xFF10B981),
    successTint: Color(0xFF6FFBBE),
    successOn: Color(0xFF005338),
    warning: Color(0xFFF59E0B),
    warningTint: Color(0xFFFEF3C7),
    warningOn: Color(0xFF92400E),
    error: Color(0xFFBA1A1A),
    errorTint: Color(0xFFFFDAD6),
    errorStrong: Color(0xFFBA1A1A), // white on it 6.5:1
    premium: Color(0xFFD97706),
    premiumTint: Color(0xFFFFF4E0),
    glass: Color(0xD9FFFFFF), // rgba(255,255,255,.85)
    glassBorder: Color(0x33FFFFFF),
    shadow: Color(0xFF0F172A),
    scrim: Color(0x990B0F19),
    pageBackdrop: Color(0xFFEEF0FA),
    surfaceContainer: Color(0xFFEDEDF3),
    outline: Color(0xFF777587),
    outlineVariant: Color(0xFFC7C4D8),
    tertiary: Color(0xFF005338),
  );

  /// Dark mode from the spec's dark surfaces (obsidian #0B0F19, slate #131A29, midnight #1E2738), with a lifted
  /// coral-red accent for contrast on dark.
  static const dark = PdfNovaColors(
    canvas: Color(0xFF0B0F19),
    card: Color(0xFF1E2738),
    container: Color(0xFF131A29),
    containerHigh: Color(0xFF2A3447),
    border: Color(0x1CFFFFFF), // rgba(255,255,255,.11): on dark the hairline carries the separation
    divider: Color(0x1AFFFFFF),
    textPrimary: Color(0xFFEEF0FF),
    textSecondary: Color(0xFFC7C4D8),
    textTertiary: Color(0xFF94A3B8),
    disabled: Color(0xFF464555),
    brand: Color(0xFFFF7A8A), // coral red for text / icons on dark (7.7:1 on the canvas)
    brandStrong: Color(0xFFD0384C), // filled CTAs (white on it 4.8:1)
    brandOn: Color(0xFFFFFFFF),
    iris: Color(0xFF9D92FF),
    brandTint: Color(0xFF4A1622),
    aiTint: Color(0x265B4DFF), // rgba(91,77,255,.15)
    aiOn: Color(0xFFC3C0FF),
    success: Color(0xFF34D399),
    successTint: Color(0xFF064E3B),
    successOn: Color(0xFF6FFBBE),
    warning: Color(0xFFFBBF24),
    warningTint: Color(0xFF3F2E0A),
    warningOn: Color(0xFFFDE68A),
    error: Color(0xFFFF8A80),
    errorTint: Color(0xFF4A1515),
    errorStrong: Color(0xFFD32F2F), // white on it 5.0:1 (white on error #FF8A80 was 2.3:1)
    premium: Color(0xFFFBBF24),
    premiumTint: Color(0xFF3A2A10),
    glass: Color(0xD1131A29), // rgba(19,26,41,.82)
    glassBorder: Color(0x0FFFFFFF),
    shadow: Color(0xFF000000),
    scrim: Color(0xB3000000),
    pageBackdrop: Color(0xFF131A29),
    surfaceContainer: Color(0xFF252F42),
    outline: Color(0xFF8E8CA0),
    outlineVariant: Color(0xFF3A4256),
    tertiary: Color(0xFF4ADE9B),
  );

  /// The far end of the primary gradients (Upgrade, the Explore banner, the Scan card): the primary deepened
  /// towards plum, so white text stays readable along the whole gradient in both themes.
  /// Fill of any floating bar that content scrolls under without a blur (the main dock on Android, the viewer dock
  /// and page scrubber): 98 %, the owner's measured value — at 94 % or less text under it ghosts through (2026-11-20).
  Color get barFill => glass.withValues(alpha: .98);

  Color get brandDeep => Color.lerp(brandStrong, const Color(0xFF3B1E5E), .5)!;

  /// The same palette with another accent (Settings → Appearance → Accent tint). Only the interface accent
  /// changes (buttons, selection, chips, icons, switches, highlights); document content is never recoloured.
  PdfNovaColors withAccent(PdfNovaAccent a) {
    if (a == PdfNovaAccent.crimson) return this;
    return withAccentSet(identical(this, dark) || canvas == dark.canvas ? a.dark : a.light);
  }

  /// [withAccent] for any accent set (a generated one: Settings → More colours, [accentSetFrom]).
  PdfNovaColors withAccentSet(AccentSet v) {
    return PdfNovaColors(
      canvas: canvas,
      card: card,
      container: container,
      containerHigh: containerHigh,
      border: border,
      divider: divider,
      textPrimary: textPrimary,
      textSecondary: textSecondary,
      textTertiary: textTertiary,
      disabled: disabled,
      brand: v.brand,
      brandStrong: v.brandStrong,
      brandOn: brandOn,
      iris: v.iris,
      brandTint: v.brandTint,
      aiTint: v.aiTint,
      aiOn: v.aiOn,
      success: success,
      successTint: successTint,
      successOn: successOn,
      warning: warning,
      warningTint: warningTint,
      warningOn: warningOn,
      error: error,
      errorTint: errorTint,
      errorStrong: errorStrong,
      premium: premium,
      premiumTint: premiumTint,
      glass: glass,
      glassBorder: glassBorder,
      shadow: shadow,
      scrim: scrim,
      pageBackdrop: pageBackdrop,
      surfaceContainer: surfaceContainer,
      outline: outline,
      outlineVariant: outlineVariant,
      tertiary: tertiary,
    );
  }

  /// The same palette on another app background (Light theme → Background). Cards stay white.
  PdfNovaColors withCanvas(Color canvas) => PdfNovaColors(
    canvas: canvas,
    card: card,
    container: container,
    containerHigh: containerHigh,
    border: border,
    divider: divider,
    textPrimary: textPrimary,
    textSecondary: textSecondary,
    textTertiary: textTertiary,
    disabled: disabled,
    brand: brand,
    brandStrong: brandStrong,
    brandOn: brandOn,
    iris: iris,
    brandTint: brandTint,
    aiTint: aiTint,
    aiOn: aiOn,
    success: success,
    successTint: successTint,
    successOn: successOn,
    warning: warning,
    warningTint: warningTint,
    warningOn: warningOn,
    error: error,
    errorTint: errorTint,
    errorStrong: errorStrong,
    premium: premium,
    premiumTint: premiumTint,
    glass: glass,
    glassBorder: glassBorder,
    shadow: shadow,
    scrim: scrim,
    pageBackdrop: pageBackdrop,
    surfaceContainer: surfaceContainer,
    outline: outline,
    outlineVariant: outlineVariant,
    tertiary: tertiary,
  );

  @override
  PdfNovaColors copyWith() => this;

  @override
  PdfNovaColors lerp(PdfNovaColors? other, double t) => t < .5 ? this : (other ?? this);
}

/// Light theme app backgrounds (Settings → Appearance → Light). Soft, low-saturation tints only; they colour app
/// screens, never document pages. [gradient]: painted behind every page (each route carries its own copy, so page
/// transitions stay clean); [canvas] is its top colour for bars and panels.
enum LightBackground {
  standard(Color(0xFFFAF8FF)),
  lavender(Color(0xFFE5DDF3)),
  mist(Color(0xFFE3EAF4)),
  pearl(Color(0xFFF1F1F5)),
  linen(Color(0xFFF4F0E9)),
  blush(Color(0xFFF3EAF0)), // "Rose poudré": the default (owner, round 12)
  ice(Color(0xFFE6F0F7)),
  ivory(Color(0xFFFAF6EC)),
  beige(Color(0xFFF0E8DA)),
  sage(Color(0xFFE6EDE5)),
  gray(Color(0xFFECEDEF)),
  twilight(
    Color(0xFFE3EAF4),
    gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0xFFE3EAF4), Color(0xFFE8E3F5), Color(0xFFF2EDF7)]),
  );

  const LightBackground(this.canvas, {this.gradient});
  final Color canvas;
  final Gradient? gradient;
}

typedef AccentSet = ({Color brand, Color brandStrong, Color iris, Color brandTint, Color aiTint, Color aiOn});

/// Interface accents. Crimson is PDF NOVA's own (the default); the others keep the same contrast steps (600/700 on
/// light, 400/600 on dark) so text and controls stay readable in both themes. White on every brandStrong passes
/// WCAG AA (4.5:1). Indigo / iris stay the supporting AI colours (aiTint / aiOn) of the crimson palette.
enum PdfNovaAccent {
  crimson(
    light: (brand: Color(0xFFC62839), brandStrong: Color(0xFFB3243A), iris: Color(0xFF7C6EE6), brandTint: Color(0xFFFCE4E8), aiTint: Color(0xFFEEF2FF), aiOn: Color(0xFF4F46E5)),
    dark: (brand: Color(0xFFFF7A8A), brandStrong: Color(0xFFD0384C), iris: Color(0xFF9D92FF), brandTint: Color(0xFF4A1622), aiTint: Color(0x265B4DFF), aiOn: Color(0xFFC3C0FF)),
  ),
  indigo(
    light: (brand: Color(0xFF4F46E5), brandStrong: Color(0xFF3525CD), iris: Color(0xFF7C6EE6), brandTint: Color(0xFFE2DFFF), aiTint: Color(0xFFEEF2FF), aiOn: Color(0xFF4F46E5)),
    dark: (brand: Color(0xFF8B85FF), brandStrong: Color(0xFF4F46E5), iris: Color(0xFF9D92FF), brandTint: Color(0xFF2B2870), aiTint: Color(0x265B4DFF), aiOn: Color(0xFFC3C0FF)),
  ),
  violet(
    light: (brand: Color(0xFF7C3AED), brandStrong: Color(0xFF6D28D9), iris: Color(0xFFA78BFA), brandTint: Color(0xFFEDE9FE), aiTint: Color(0xFFF5F3FF), aiOn: Color(0xFF6D28D9)),
    dark: (brand: Color(0xFFA78BFA), brandStrong: Color(0xFF7C3AED), iris: Color(0xFFC4B5FD), brandTint: Color(0xFF3B2A6B), aiTint: Color(0x267C3AED), aiOn: Color(0xFFDDD6FE)),
  ),
  emerald(
    light: (brand: Color(0xFF059669), brandStrong: Color(0xFF047857), iris: Color(0xFF34D399), brandTint: Color(0xFFD1FAE5), aiTint: Color(0xFFECFDF5), aiOn: Color(0xFF047857)),
    dark: (brand: Color(0xFF34D399), brandStrong: Color(0xFF047857), iris: Color(0xFF6EE7B7), brandTint: Color(0xFF064E3B), aiTint: Color(0x26059669), aiOn: Color(0xFFA7F3D0)),
  ),
  blue(
    light: (brand: Color(0xFF2563EB), brandStrong: Color(0xFF1D4ED8), iris: Color(0xFF60A5FA), brandTint: Color(0xFFDBEAFE), aiTint: Color(0xFFEFF6FF), aiOn: Color(0xFF1D4ED8)),
    dark: (brand: Color(0xFF60A5FA), brandStrong: Color(0xFF2563EB), iris: Color(0xFF93C5FD), brandTint: Color(0xFF1E3A8A), aiTint: Color(0x262563EB), aiOn: Color(0xFFBFDBFE)),
  ),
  rose(
    light: (brand: Color(0xFFE11D48), brandStrong: Color(0xFFBE123C), iris: Color(0xFFFB7185), brandTint: Color(0xFFFFE4E6), aiTint: Color(0xFFFFF1F2), aiOn: Color(0xFFBE123C)),
    dark: (brand: Color(0xFFFB7185), brandStrong: Color(0xFFE11D48), iris: Color(0xFFFDA4AF), brandTint: Color(0xFF4C0519), aiTint: Color(0x26E11D48), aiOn: Color(0xFFFECDD3)),
  ),
  // Round 12: generated from one colour each with the same contrast rules ([accentSetFrom]).
  burgundy.seeded(Color(0xFF9F1239)),
  coral.seeded(Color(0xFFE5604D)),
  cyan.seeded(Color(0xFF0891B2)),
  teal.seeded(Color(0xFF0D9488)),
  amber.seeded(Color(0xFFD97706)),
  graphite.seeded(Color(0xFF4B5563));

  const PdfNovaAccent({required AccentSet light, required AccentSet dark}) : _light = light, _dark = dark, seed = null;
  const PdfNovaAccent.seeded(Color this.seed) : _light = null, _dark = null;
  final AccentSet? _light, _dark;

  /// The colour a generated preset comes from (null for the hand-tuned ones).
  final Color? seed;
  AccentSet get light => _light ?? accentSetFrom(seed!, dark: false);
  AccentSet get dark => _dark ?? accentSetFrom(seed!, dark: true);
}

/// A full accent set from one colour (the newer presets and Settings → More colours), on the steps of the hand-tuned
/// presets. Light: brand darkened until it reaches 3:1 against white (controls, WCAG 1.4.11), brandStrong until white
/// text on it reaches 4.5:1 (AA). Dark: a light brand for the dark canvas, brandStrong again ≥ 4.5:1 under white.
AccentSet accentSetFrom(Color seed, {required bool dark}) {
  final h = HSLColor.fromColor(seed), s = h.saturation;
  double onWhite(HSLColor c) => 1.05 / (c.toColor().computeLuminance() + .05);
  HSLColor darken(HSLColor c, double ratio) {
    while (onWhite(c) < ratio && c.lightness > .05) {
      c = c.withLightness(c.lightness - .02);
    }
    return c;
  }

  Color tone(double saturation, double lightness) => HSLColor.fromAHSL(1, h.hue, saturation.clamp(0.0, 1.0), lightness).toColor();
  if (!dark) {
    final brand = darken(h.withLightness(h.lightness.clamp(.3, .52)), 3);
    final strong = darken(brand.withLightness(brand.lightness - .04), 4.5).toColor();
    return (brand: brand.toColor(), brandStrong: strong, iris: tone(s, .66), brandTint: tone(s * .6, .93), aiTint: tone(s * .5, .97), aiOn: strong);
  }
  return (
    brand: tone(math.min(s, .85), .68),
    brandStrong: darken(h.withLightness(.5), 4.5).toColor(),
    iris: tone(s, .8),
    brandTint: tone(s * .6, .18),
    aiTint: seed.withValues(alpha: .15),
    aiOn: tone(s, .86),
  );
}

/// 4px sub-grid, 8px rhythm.
abstract final class PSpace {
  static const xs = 4.0;
  static const sm = 8.0;
  static const gutterSm = 12.0;
  static const md = 16.0;
  static const margin = 16.0; // Stitch px-margin
  static const lg = 24.0;
  static const xl = 32.0;
}

abstract final class PRadius {
  static const badge = 6.0;
  static const sm = 8.0;
  static const input = 12.0;
  static const button = 12.0;
  static const card = 12.0; // Stitch rounded-xl
  static const sheet = 24.0;
  static const pill = 999.0;
}

abstract final class PMotion {
  static const fast = Duration(milliseconds: 120);
  static const base = Duration(milliseconds: 220);
  static const slow = Duration(milliseconds: 360);
  static const curve = Curves.easeOutCubic;
  static const spring = Curves.easeOutBack;

  // Premium motion standards (~/.claude/CLAUDE.md "Premium mobile UI standards", M1–M6 / N2).
  /// M1: a pressed control sinks to 95 % in 100 ms, then springs back to 100 % on release — critically damped, no
  /// overshoot (premium-ui expensive mode B6, owner 2026-11-21: overshoot only after a flick).
  static const pressScale = 0.95;
  static const pressIn = Duration(milliseconds: 100);
  static const pressSpring = SpringDescription(mass: 1, stiffness: 400, damping: 40); // ratio 1.0: no overshoot, rests in ~0.3 s (was 16: 1.3 % overshoot)
  /// M3: the digits of a changing number start 100 ms apart; each rolls in 350 ms.
  static const digitStagger = Duration(milliseconds: 100);
  static const digitRoll = Duration(milliseconds: 350);
  /// M4: a lifted row grows to 105 % (the others slide out of its way: Flutter's reorderable list).
  static const liftScale = 1.05;
  /// M5: a card that expands in place grows fast, then slows: ease-out in 350 ms.
  static const expand = Duration(milliseconds: 350);
  static const expandCurve = Curves.easeOutCubic;
  /// M6: the success mark draws its circle, then its tick: 470 ms in all.
  static const successDraw = Duration(milliseconds: 470);
  /// N2: the active-tab indicator slides to the new tab.
  static const tabSlide = Duration(milliseconds: 200);

  /// Reduced motion (Android "Remove animations"): the animation becomes instant.
  static Duration of(BuildContext context, Duration d) => MediaQuery.disableAnimationsOf(context) ? Duration.zero : d;

  /// [AnimatedSize] under reduced motion: 1 ms, instant to the eye (a zero duration makes it resize inside its own
  /// layout, a framework assertion).
  static Duration size(BuildContext context, Duration d) => MediaQuery.disableAnimationsOf(context) ? const Duration(milliseconds: 1) : d;

  /// A programmatic scroll (jump to a match, a section, a page): glides, or jumps under reduced motion — scrolling is
  /// motion too. [ScrollPosition.animateTo] refuses a zero duration, hence the jump.
  static Future<void> scroll(BuildContext context, ScrollPosition p, double to, {Duration duration = base, Curve curve = Curves.easeOutCubic}) {
    if (!MediaQuery.disableAnimationsOf(context)) return p.animateTo(to, duration: duration, curve: curve);
    p.jumpTo(to);
    return Future.value();
  }
}

/// Type scale (Inter). Negative tracking ≥16px, positive on micro labels, per spec.
abstract final class PType {
  static const family = 'Inter';
  static const _tnum = [FontFeature.tabularFigures()];

  static const displayLg = TextStyle(fontFamily: family, fontSize: 30, height: 38 / 30, fontWeight: FontWeight.w700, letterSpacing: -0.6);
  // Stitch type scale (design_reference/v2 tailwind config): headline-lg 28/36, headline-md 22/30, headline-sm 18/26,
  // title-md 16/24, title-sm 14/20, body 16/24 · 14/21 · 12/18, label 13/18 · 11/16, section-header 11/16 caps.
  static const headlineLg = TextStyle(fontFamily: family, fontSize: 28, height: 36 / 28, fontWeight: FontWeight.w600, letterSpacing: -0.56);
  static const headlineMd = TextStyle(fontFamily: family, fontSize: 22, height: 30 / 22, fontWeight: FontWeight.w600, letterSpacing: -0.33);
  static const headlineSm = TextStyle(fontFamily: family, fontSize: 18, height: 26 / 18, fontWeight: FontWeight.w600, letterSpacing: -0.18);
  static const titleMd = TextStyle(fontFamily: family, fontSize: 16, height: 24 / 16, fontWeight: FontWeight.w600, letterSpacing: -0.16);
  static const titleSm = TextStyle(fontFamily: family, fontSize: 14, height: 20 / 14, fontWeight: FontWeight.w600);
  static const bodyLg = TextStyle(fontFamily: family, fontSize: 16, height: 24 / 16, fontWeight: FontWeight.w400);
  static const bodyMd = TextStyle(fontFamily: family, fontSize: 14, height: 21 / 14, fontWeight: FontWeight.w400);
  static const bodySm = TextStyle(fontFamily: family, fontSize: 12, height: 18 / 12, fontWeight: FontWeight.w400, fontFeatures: _tnum);
  static const labelLg = TextStyle(fontFamily: family, fontSize: 14, height: 20 / 14, fontWeight: FontWeight.w500, letterSpacing: 0.14);
  static const labelMd = TextStyle(fontFamily: family, fontSize: 13, height: 18 / 13, fontWeight: FontWeight.w500, letterSpacing: 0.13);
  static const labelSm = TextStyle(fontFamily: family, fontSize: 11, height: 16 / 11, fontWeight: FontWeight.w500, letterSpacing: 0.22);
  static const sectionHeader = TextStyle(fontFamily: family, fontSize: 11, height: 16 / 11, fontWeight: FontWeight.w600, letterSpacing: 0.55);
  // Floor: no interface text under 11 px (premium-ui B4).
  static const micro = TextStyle(fontFamily: family, fontSize: 11, height: 14 / 11, fontWeight: FontWeight.w600, letterSpacing: 0.4);
  static const metric = TextStyle(fontFamily: family, fontWeight: FontWeight.w700, fontFeatures: _tnum);
}

abstract final class PShadow {
  static bool _dark(PdfNovaColors c) => c.shadow == PdfNovaColors.dark.shadow;

  /// The PDF NOVA surface lift (cards, chips, filter pills, option bars): a soft ambient drop plus a 1 px contact
  /// shadow — clear separation from the background, never heavy. On dark the hairline border does most of the work.
  static List<BoxShadow> card(PdfNovaColors c) => [
    BoxShadow(
      color: c.shadow.withValues(alpha: _dark(c) ? .30 : .065),
      blurRadius: 14,
      offset: const Offset(0, 4),
      spreadRadius: -3,
    ),
    BoxShadow(
      color: c.shadow.withValues(alpha: _dark(c) ? .22 : .05),
      blurRadius: 2,
      offset: const Offset(0, 1),
    ),
  ];

  /// Stitch shadow-md (0 4 6 -1 / 0 2 4 -2, black 10 %): raised page cards.
  static List<BoxShadow> md(PdfNovaColors c) => [
    BoxShadow(color: c.shadow.withValues(alpha: .10), blurRadius: 6, offset: const Offset(0, 4), spreadRadius: -1),
    BoxShadow(color: c.shadow.withValues(alpha: .10), blurRadius: 4, offset: const Offset(0, 2), spreadRadius: -2),
  ];

  /// Toolbars, option bars, tool cards and floating controls: one step above [card].
  static List<BoxShadow> raised(PdfNovaColors c) => [
    BoxShadow(
      color: c.shadow.withValues(alpha: _dark(c) ? .38 : .09),
      blurRadius: 20,
      offset: const Offset(0, 6),
      spreadRadius: -4,
    ),
    BoxShadow(
      color: c.shadow.withValues(alpha: _dark(c) ? .24 : .05),
      blurRadius: 2,
      offset: const Offset(0, 1),
    ),
  ];
  static List<BoxShadow> glow(PdfNovaColors c) => [BoxShadow(color: c.brand.withValues(alpha: .06), blurRadius: 20, offset: const Offset(0, 4))];
  static List<BoxShadow> modal(PdfNovaColors c) => [BoxShadow(color: c.shadow.withValues(alpha: .16), blurRadius: 36, offset: const Offset(0, 16), spreadRadius: -8)];
  static List<BoxShadow> bloom(PdfNovaColors c) => [BoxShadow(color: c.brand.withValues(alpha: .35), blurRadius: 20, offset: const Offset(0, 8), spreadRadius: -4)];
}

/// The one PDF NOVA surface: the [PdfNovaColors.card] tone, a hairline [PdfNovaColors.border] and the soft
/// [PShadow.card] lift ([PShadow.raised] for floating pieces and tool cards). Cards, chips, filter pills, option
/// bars, search fields and floating controls all use it, so everything separates from the background the same way.
abstract final class PdfNovaSurface {
  static BoxDecoration of(PdfNovaColors c, {double radius = PRadius.card, Color? color, bool selected = false, bool raised = false, bool circle = false, Gradient? gradient}) => BoxDecoration(
    color: gradient == null ? (color ?? c.card) : null,
    gradient: gradient,
    shape: circle ? BoxShape.circle : BoxShape.rectangle,
    borderRadius: circle ? null : BorderRadius.circular(radius),
    border: Border.all(color: selected ? c.brand : c.border, width: selected ? 2 : 1),
    boxShadow: raised ? PShadow.raised(c) : PShadow.card(c),
  );
}

extension PdfNovaThemeX on BuildContext {
  PdfNovaColors get pc => Theme.of(this).extension<PdfNovaColors>()!;
}

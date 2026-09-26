import 'package:flutter/material.dart';

/// Paperly design tokens, taken from the Stitch "Luminous Utility" design system
/// (project 3398896760604376403, asset 0d9828d0a9934c81a94082127f02343f).
/// See design_reference/design_system/DESIGN.md for the source values.
@immutable
class PaperlyColors extends ThemeExtension<PaperlyColors> {
  const PaperlyColors({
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
    required this.premium,
    required this.premiumTint,
    required this.glass,
    required this.glassBorder,
    required this.shadow,
    required this.scrim,
    required this.pageBackdrop,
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
  final Color brand; // #4F46E5 Deep Indigo
  final Color brandStrong; // #3525CD filled CTAs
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
  final Color premium;
  final Color premiumTint;
  final Color glass; // Level 2 frosted bars
  final Color glassBorder;
  final Color shadow;
  final Color scrim;
  final Color pageBackdrop; // behind PDF pages in the viewer

  static const light = PaperlyColors(
    canvas: Color(0xFFFAF8FF),
    card: Color(0xFFFFFFFF),
    container: Color(0xFFF2F3FF),
    containerHigh: Color(0xFFE5E7F6),
    border: Color(0x0F0F172A), // rgba(15,23,42,.06)
    divider: Color(0x140F172A),
    textPrimary: Color(0xFF171B26),
    textSecondary: Color(0xFF464555),
    textTertiary: Color(0xFF64748B),
    disabled: Color(0xFFC7C4D8),
    brand: Color(0xFF4F46E5),
    brandStrong: Color(0xFF3525CD),
    brandOn: Color(0xFFFFFFFF),
    iris: Color(0xFF7C6EE6),
    brandTint: Color(0xFFE2DFFF),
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
    premium: Color(0xFFD97706),
    premiumTint: Color(0xFFFFF4E0),
    glass: Color(0xD9FFFFFF), // rgba(255,255,255,.85)
    glassBorder: Color(0x33FFFFFF),
    shadow: Color(0xFF0F172A),
    scrim: Color(0x990B0F19),
    pageBackdrop: Color(0xFFEEF0FA),
  );

  /// Dark mode from the spec's dark surfaces (obsidian #0B0F19, slate #131A29, midnight #1E2738),
  /// keeping indigo as the focal accent with lifted tints for contrast on dark.
  static const dark = PaperlyColors(
    canvas: Color(0xFF0B0F19),
    card: Color(0xFF1E2738),
    container: Color(0xFF131A29),
    containerHigh: Color(0xFF2A3447),
    border: Color(0x14FFFFFF), // rgba(255,255,255,.08)
    divider: Color(0x1AFFFFFF),
    textPrimary: Color(0xFFEEF0FF),
    textSecondary: Color(0xFFC7C4D8),
    textTertiary: Color(0xFF94A3B8),
    disabled: Color(0xFF464555),
    brand: Color(0xFF8B85FF),
    brandStrong: Color(0xFF4F46E5),
    brandOn: Color(0xFFFFFFFF),
    iris: Color(0xFF9D92FF),
    brandTint: Color(0xFF2B2870),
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
    premium: Color(0xFFFBBF24),
    premiumTint: Color(0xFF3A2A10),
    glass: Color(0xD1131A29), // rgba(19,26,41,.82)
    glassBorder: Color(0x0FFFFFFF),
    shadow: Color(0xFF000000),
    scrim: Color(0xB3000000),
    pageBackdrop: Color(0xFF131A29),
  );

  /// The same palette with another accent (Settings → Appearance → Accent tint). Only the interface accent
  /// changes (buttons, selection, chips, icons, switches, highlights); document content is never recoloured.
  PaperlyColors withAccent(PaperlyAccent a) {
    if (a == PaperlyAccent.indigo) return this;
    final v = identical(this, dark) || canvas == dark.canvas ? a.dark : a.light;
    return PaperlyColors(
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
      premium: premium,
      premiumTint: premiumTint,
      glass: glass,
      glassBorder: glassBorder,
      shadow: shadow,
      scrim: scrim,
      pageBackdrop: pageBackdrop,
    );
  }

  @override
  PaperlyColors copyWith() => this;

  @override
  PaperlyColors lerp(PaperlyColors? other, double t) => t < .5 ? this : (other ?? this);
}

typedef AccentSet = ({Color brand, Color brandStrong, Color iris, Color brandTint, Color aiTint, Color aiOn});

/// Interface accents. Indigo is Paperly's own; the others keep the same contrast steps (600/700 on light,
/// 400/600 on dark) so text and controls stay readable in both themes.
enum PaperlyAccent {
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
    dark: (brand: Color(0xFF34D399), brandStrong: Color(0xFF059669), iris: Color(0xFF6EE7B7), brandTint: Color(0xFF064E3B), aiTint: Color(0x26059669), aiOn: Color(0xFFA7F3D0)),
  ),
  blue(
    light: (brand: Color(0xFF2563EB), brandStrong: Color(0xFF1D4ED8), iris: Color(0xFF60A5FA), brandTint: Color(0xFFDBEAFE), aiTint: Color(0xFFEFF6FF), aiOn: Color(0xFF1D4ED8)),
    dark: (brand: Color(0xFF60A5FA), brandStrong: Color(0xFF2563EB), iris: Color(0xFF93C5FD), brandTint: Color(0xFF1E3A8A), aiTint: Color(0x262563EB), aiOn: Color(0xFFBFDBFE)),
  ),
  rose(
    light: (brand: Color(0xFFE11D48), brandStrong: Color(0xFFBE123C), iris: Color(0xFFFB7185), brandTint: Color(0xFFFFE4E6), aiTint: Color(0xFFFFF1F2), aiOn: Color(0xFFBE123C)),
    dark: (brand: Color(0xFFFB7185), brandStrong: Color(0xFFE11D48), iris: Color(0xFFFDA4AF), brandTint: Color(0xFF4C0519), aiTint: Color(0x26E11D48), aiOn: Color(0xFFFECDD3)),
  );

  const PaperlyAccent({required this.light, required this.dark});
  final AccentSet light;
  final AccentSet dark;
}

/// 4px sub-grid, 8px rhythm.
abstract final class PSpace {
  static const xs = 4.0;
  static const sm = 8.0;
  static const gutterSm = 12.0;
  static const md = 16.0;
  static const margin = 20.0;
  static const lg = 24.0;
  static const xl = 32.0;
}

abstract final class PRadius {
  static const badge = 6.0;
  static const sm = 8.0;
  static const input = 12.0;
  static const button = 14.0;
  static const card = 16.0;
  static const sheet = 24.0;
  static const pill = 999.0;
}

abstract final class PMotion {
  static const fast = Duration(milliseconds: 120);
  static const base = Duration(milliseconds: 220);
  static const slow = Duration(milliseconds: 360);
  static const curve = Curves.easeOutCubic;
  static const spring = Curves.easeOutBack;
  static const pressScale = 0.98;
}

/// Type scale (Inter). Negative tracking ≥16px, positive on micro labels, per spec.
abstract final class PType {
  static const family = 'Inter';
  static const _tnum = [FontFeature.tabularFigures()];

  static const displayLg = TextStyle(fontFamily: family, fontSize: 30, height: 38 / 30, fontWeight: FontWeight.w700, letterSpacing: -0.6);
  static const headlineLg = TextStyle(fontFamily: family, fontSize: 26, height: 34 / 26, fontWeight: FontWeight.w600, letterSpacing: -0.52);
  static const headlineMd = TextStyle(fontFamily: family, fontSize: 22, height: 28 / 22, fontWeight: FontWeight.w600, letterSpacing: -0.33);
  static const headlineSm = TextStyle(fontFamily: family, fontSize: 18, height: 24 / 18, fontWeight: FontWeight.w600, letterSpacing: -0.18);
  static const titleMd = TextStyle(fontFamily: family, fontSize: 16, height: 22 / 16, fontWeight: FontWeight.w600, letterSpacing: -0.16);
  static const bodyLg = TextStyle(fontFamily: family, fontSize: 16, height: 24 / 16, fontWeight: FontWeight.w400);
  static const bodyMd = TextStyle(fontFamily: family, fontSize: 14, height: 20 / 14, fontWeight: FontWeight.w400);
  static const bodySm = TextStyle(fontFamily: family, fontSize: 13, height: 18 / 13, fontWeight: FontWeight.w400, letterSpacing: 0.07, fontFeatures: _tnum);
  static const labelLg = TextStyle(fontFamily: family, fontSize: 14, height: 20 / 14, fontWeight: FontWeight.w500, letterSpacing: 0.14);
  static const labelMd = TextStyle(fontFamily: family, fontSize: 12, height: 16 / 12, fontWeight: FontWeight.w500, letterSpacing: 0.24);
  static const labelSm = TextStyle(fontFamily: family, fontSize: 11, height: 14 / 11, fontWeight: FontWeight.w600, letterSpacing: 0.33);
  static const micro = TextStyle(fontFamily: family, fontSize: 10, height: 12 / 10, fontWeight: FontWeight.w600, letterSpacing: 0.4);
  static const metric = TextStyle(fontFamily: family, fontWeight: FontWeight.w700, fontFeatures: _tnum);
}

abstract final class PShadow {
  static List<BoxShadow> card(PaperlyColors c) => [
    BoxShadow(color: c.shadow.withValues(alpha: .04), blurRadius: 8, offset: const Offset(0, 2), spreadRadius: -2),
    BoxShadow(color: c.shadow.withValues(alpha: .06), blurRadius: 24, offset: const Offset(0, 8), spreadRadius: -4),
  ];
  static List<BoxShadow> modal(PaperlyColors c) => [BoxShadow(color: c.shadow.withValues(alpha: .16), blurRadius: 36, offset: const Offset(0, 16), spreadRadius: -8)];
  static List<BoxShadow> bloom(PaperlyColors c) => [BoxShadow(color: c.brand.withValues(alpha: .35), blurRadius: 20, offset: const Offset(0, 8), spreadRadius: -4)];
}

extension PaperlyThemeX on BuildContext {
  PaperlyColors get pc => Theme.of(this).extension<PaperlyColors>()!;
}

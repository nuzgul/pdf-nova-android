import 'package:flutter/cupertino.dart' show CupertinoPageTransitionsBuilder;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'tokens.dart';

/// [customAccent] / [customBackground] (Settings → More colours) win over [accent] / [background]; the background is
/// the Light theme's only.
ThemeData buildPdfNovaTheme(
  Brightness brightness, {
  PdfNovaAccent accent = PdfNovaAccent.crimson,
  LightBackground background = LightBackground.standard,
  Color? customAccent,
  Color? customBackground,
}) {
  final light = brightness == Brightness.light;
  final bg = light ? background : LightBackground.standard;
  final base = light ? PdfNovaColors.light : PdfNovaColors.dark;
  var c = customAccent == null ? base.withAccent(accent) : base.withAccentSet(accentSetFrom(customAccent, dark: !light));
  final custom = light ? customBackground : null;
  if (custom != null) {
    c = c.withCanvas(custom);
  } else if (bg != LightBackground.standard) {
    c = c.withCanvas(bg.canvas);
  }
  final gradient = custom == null ? bg.gradient : null;
  final scheme = ColorScheme(
    brightness: brightness,
    primary: c.brandStrong,
    onPrimary: c.brandOn,
    primaryContainer: c.brandTint,
    onPrimaryContainer: c.textPrimary,
    secondary: c.iris,
    onSecondary: Colors.white,
    tertiary: c.success,
    onTertiary: Colors.white,
    error: c.error,
    onError: Colors.white,
    errorContainer: c.errorTint,
    surface: c.canvas,
    onSurface: c.textPrimary,
    onSurfaceVariant: c.textSecondary,
    surfaceContainerLowest: c.card,
    surfaceContainerLow: c.container,
    surfaceContainer: c.container,
    surfaceContainerHigh: c.containerHigh,
    surfaceContainerHighest: c.containerHigh,
    outline: c.textTertiary,
    outlineVariant: c.divider,
    shadow: c.shadow,
    scrim: c.scrim,
  );
  TextStyle t(TextStyle s, [Color? col]) => s.copyWith(color: col ?? c.textPrimary);
  final text = TextTheme(
    displayLarge: t(PType.displayLg),
    displayMedium: t(PType.displayLg),
    headlineLarge: t(PType.headlineLg),
    headlineMedium: t(PType.headlineMd),
    headlineSmall: t(PType.headlineSm),
    titleLarge: t(PType.headlineSm),
    titleMedium: t(PType.titleMd),
    titleSmall: t(PType.labelLg),
    bodyLarge: t(PType.bodyLg),
    bodyMedium: t(PType.bodyMd),
    bodySmall: t(PType.bodySm, c.textSecondary),
    labelLarge: t(PType.labelLg),
    labelMedium: t(PType.labelMd, c.textSecondary),
    labelSmall: t(PType.labelSm, c.textSecondary),
  );
  final buttonShape = RoundedRectangleBorder(borderRadius: BorderRadius.circular(PRadius.button));
  return ThemeData(
    useMaterial3: true,
    brightness: brightness,
    colorScheme: scheme,
    fontFamily: PType.family,
    textTheme: text,
    scaffoldBackgroundColor: gradient == null ? c.canvas : Colors.transparent,
    extensions: [c],
    splashFactory: InkSparkle.splashFactory,
    materialTapTargetSize: MaterialTapTargetSize.padded,
    visualDensity: VisualDensity.standard,
    appBarTheme: AppBarTheme(
      backgroundColor: c.canvas,
      foregroundColor: c.textPrimary,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: false,
      titleTextStyle: t(PType.headlineSm),
      systemOverlayStyle: brightness == Brightness.light ? SystemUiOverlayStyle.dark : SystemUiOverlayStyle.light,
    ),
    cardTheme: CardThemeData(
      color: c.card,
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(PRadius.card),
        side: BorderSide(color: c.border),
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: c.brandStrong,
        foregroundColor: c.brandOn,
        minimumSize: const Size(64, 48),
        shape: buttonShape,
        textStyle: PType.labelLg.copyWith(fontWeight: FontWeight.w600),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: c.brand,
        minimumSize: const Size(48, 44),
        textStyle: PType.labelLg.copyWith(fontWeight: FontWeight.w600),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: c.textPrimary,
        minimumSize: const Size(64, 48),
        shape: buttonShape,
        side: BorderSide(color: c.divider),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: c.container,
      hintStyle: PType.bodyMd.copyWith(color: c.textTertiary),
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10), // Stitch inputs: h-11 (44 px)
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(PRadius.input), borderSide: BorderSide.none),
      enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(PRadius.input), borderSide: BorderSide.none),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(PRadius.input),
        borderSide: BorderSide(color: c.brand, width: 2),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(PRadius.input),
        borderSide: BorderSide(color: c.error, width: 1.5),
      ),
    ),
    switchTheme: SwitchThemeData(
      thumbColor: WidgetStateProperty.resolveWith((s) => s.contains(WidgetState.selected) ? Colors.white : c.card),
      trackColor: WidgetStateProperty.resolveWith((s) => s.contains(WidgetState.selected) ? c.brandStrong : c.containerHigh),
      // Off: a 2 px outline edge so the track reads at 3:1+ on the card (the bare containerHigh track was 1.2:1).
      trackOutlineColor: WidgetStateProperty.resolveWith((s) => s.contains(WidgetState.selected) ? Colors.transparent : c.outline),
    ),
    sliderTheme: SliderThemeData(activeTrackColor: c.brand, thumbColor: c.brand, inactiveTrackColor: c.containerHigh),
    progressIndicatorTheme: ProgressIndicatorThemeData(color: c.brand, linearTrackColor: c.containerHigh),
    dividerTheme: DividerThemeData(color: c.divider, thickness: 1, space: 1),
    bottomSheetTheme: BottomSheetThemeData(
      backgroundColor: c.card,
      surfaceTintColor: Colors.transparent,
      showDragHandle: true,
      dragHandleColor: c.disabled,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(PRadius.sheet))),
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: c.card,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(PRadius.sheet)),
      titleTextStyle: t(PType.headlineSm),
      contentTextStyle: t(PType.bodyMd, c.textSecondary),
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: brightness == Brightness.light ? const Color(0xFF2C303B) : c.containerHigh,
      contentTextStyle: PType.bodyMd.copyWith(color: Colors.white),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(PRadius.input)),
    ),
    popupMenuTheme: PopupMenuThemeData(
      color: c.card,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(PRadius.card)),
      textStyle: t(PType.bodyMd),
    ),
    navigationRailTheme: NavigationRailThemeData(
      backgroundColor: c.canvas,
      indicatorColor: c.brandTint,
      selectedIconTheme: IconThemeData(color: c.brand),
      unselectedIconTheme: IconThemeData(color: c.textTertiary),
      selectedLabelTextStyle: PType.labelMd.copyWith(color: c.brand, fontWeight: FontWeight.w600),
      unselectedLabelTextStyle: PType.labelMd.copyWith(color: c.textTertiary),
    ),
    checkboxTheme: CheckboxThemeData(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
      fillColor: WidgetStateProperty.resolveWith((s) => s.contains(WidgetState.selected) ? c.brandStrong : Colors.transparent),
      side: BorderSide(color: c.outlineVariant, width: 2),
    ),
    iconTheme: IconThemeData(color: c.textSecondary, size: 24),
    pageTransitionsTheme: gradient == null
        ? const PageTransitionsTheme(builders: {TargetPlatform.android: PredictiveBackPageTransitionsBuilder(), TargetPlatform.iOS: CupertinoPageTransitionsBuilder()})
        : PageTransitionsTheme(
            builders: {
              TargetPlatform.android: _GradientPages(const PredictiveBackPageTransitionsBuilder(), gradient),
              TargetPlatform.iOS: _GradientPages(const CupertinoPageTransitionsBuilder(), gradient),
            },
          ),
  );
}

/// Paints the gradient background behind each page, so every route is opaque (transitions never show the page
/// underneath) while scaffolds stay transparent over it.
class _GradientPages extends PageTransitionsBuilder {
  const _GradientPages(this.inner, this.gradient);
  final PageTransitionsBuilder inner;
  final Gradient gradient;

  @override
  Widget buildTransitions<T>(PageRoute<T> route, BuildContext context, Animation<double> animation, Animation<double> secondaryAnimation, Widget child) => inner.buildTransitions(
    route,
    context,
    animation,
    secondaryAnimation,
    DecoratedBox(
      decoration: BoxDecoration(gradient: gradient),
      child: child,
    ),
  );
}

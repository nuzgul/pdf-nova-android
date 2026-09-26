import 'package:flutter/cupertino.dart' show CupertinoPageTransitionsBuilder;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'tokens.dart';

ThemeData buildPaperlyTheme(Brightness brightness, {PaperlyAccent accent = PaperlyAccent.indigo}) {
  final c = (brightness == Brightness.light ? PaperlyColors.light : PaperlyColors.dark).withAccent(accent);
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
    scaffoldBackgroundColor: c.canvas,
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
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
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
      trackOutlineColor: WidgetStateProperty.all(Colors.transparent),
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
      shape: const CircleBorder(),
      fillColor: WidgetStateProperty.resolveWith((s) => s.contains(WidgetState.selected) ? c.brand : Colors.transparent),
      side: BorderSide(color: c.textTertiary.withValues(alpha: .5), width: 2),
    ),
    iconTheme: IconThemeData(color: c.textSecondary, size: 24),
    pageTransitionsTheme: const PageTransitionsTheme(builders: {TargetPlatform.android: PredictiveBackPageTransitionsBuilder(), TargetPlatform.iOS: CupertinoPageTransitionsBuilder()}),
  );
}

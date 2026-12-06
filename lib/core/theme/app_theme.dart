import 'package:animations/animations.dart';
import 'package:flutter/material.dart';

import 'pad_colors.dart';

/// Carbon-copy report pad theme: paper sheets, ruled boxes, carbon-blue ink.
abstract final class AppTheme {
  static const fontFamily = 'PublicSans';

  /// Corner radius of everything printed on the pad.
  static const radius = 2.0;

  static const _light = ColorScheme(
    brightness: Brightness.light,
    primary: Color(0xFF1F3A93),
    onPrimary: Color(0xFFFFFFFF),
    primaryContainer: Color(0xFFDCE3F7),
    onPrimaryContainer: Color(0xFF0E1F5C),
    secondary: Color(0xFF5A6170),
    onSecondary: Color(0xFFFFFFFF),
    secondaryContainer: Color(0xFFE4E7EC),
    onSecondaryContainer: Color(0xFF23272F),
    tertiary: Color(0xFF8E3A5A),
    onTertiary: Color(0xFFFFFFFF),
    tertiaryContainer: Color(0xFFF2B8C6),
    onTertiaryContainer: Color(0xFF3B0F22),
    error: Color(0xFFB3261E),
    onError: Color(0xFFFFFFFF),
    errorContainer: Color(0xFFF9DEDC),
    onErrorContainer: Color(0xFF410E0B),
    surface: Color(0xFFFBFCFD),
    onSurface: Color(0xFF23272F),
    onSurfaceVariant: Color(0xFF5A6170),
    surfaceContainerLowest: Color(0xFFFFFFFF),
    surfaceContainerLow: Color(0xFFF4F6F8),
    surfaceContainer: Color(0xFFEEF1F4),
    surfaceContainerHigh: Color(0xFFE8EBEF),
    surfaceContainerHighest: Color(0xFFE1E5EA),
    outline: Color(0xFF8A93A3),
    outlineVariant: Color(0xFFCBD1DA),
    inverseSurface: Color(0xFF23272F),
    onInverseSurface: Color(0xFFF1F3F6),
    inversePrimary: Color(0xFFA9BEFF),
    shadow: Color(0xFF000000),
    scrim: Color(0xFF000000),
    surfaceTint: Color(0x00000000),
  );

  static const _dark = ColorScheme(
    brightness: Brightness.dark,
    primary: Color(0xFFA9BEFF),
    onPrimary: Color(0xFF0D1A4A),
    primaryContainer: Color(0xFF263F8F),
    onPrimaryContainer: Color(0xFFDCE3FF),
    secondary: Color(0xFFA3ABBB),
    onSecondary: Color(0xFF1B2030),
    secondaryContainer: Color(0xFF2A3245),
    onSecondaryContainer: Color(0xFFDDE2EC),
    tertiary: Color(0xFFF2B8C6),
    onTertiary: Color(0xFF4A1426),
    tertiaryContainer: Color(0xFF5E2B3B),
    onTertiaryContainer: Color(0xFFFFD9E2),
    error: Color(0xFFF2B8B5),
    onError: Color(0xFF601410),
    errorContainer: Color(0xFF8C1D18),
    onErrorContainer: Color(0xFFF9DEDC),
    surface: Color(0xFF151B2B),
    onSurface: Color(0xFFE6E9F0),
    onSurfaceVariant: Color(0xFFA3ABBB),
    surfaceContainerLowest: Color(0xFF0F1422),
    surfaceContainerLow: Color(0xFF1A2133),
    surfaceContainer: Color(0xFF1E2638),
    surfaceContainerHigh: Color(0xFF242C40),
    surfaceContainerHighest: Color(0xFF2B3449),
    outline: Color(0xFF6E7890),
    outlineVariant: Color(0xFF39425A),
    inverseSurface: Color(0xFFE6E9F0),
    onInverseSurface: Color(0xFF23272F),
    inversePrimary: Color(0xFF1F3A93),
    shadow: Color(0xFF000000),
    scrim: Color(0xFF000000),
    surfaceTint: Color(0x00000000),
  );

  static ThemeData get light => _build(_light, PadColors.light);
  static ThemeData get dark => _build(_dark, PadColors.dark);

  static ThemeData _build(ColorScheme scheme, PadColors pad) {
    final base = ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      fontFamily: fontFamily,
    );
    final text = base.textTheme.copyWith(
      headlineMedium: base.textTheme.headlineMedium?.copyWith(
        fontWeight: FontWeight.w600,
        letterSpacing: -0.4,
        height: 1.15,
      ),
      headlineSmall: base.textTheme.headlineSmall?.copyWith(
        fontWeight: FontWeight.w600,
        letterSpacing: -0.3,
        height: 1.2,
      ),
      titleMedium: base.textTheme.titleMedium?.copyWith(
        fontWeight: FontWeight.w600,
      ),
      titleSmall: base.textTheme.titleSmall?.copyWith(
        fontWeight: FontWeight.w600,
        letterSpacing: 0.1,
      ),
      bodyLarge: base.textTheme.bodyLarge?.copyWith(height: 1.4),
      bodyMedium: base.textTheme.bodyMedium?.copyWith(
        height: 1.45,
        color: scheme.onSurfaceVariant,
      ),
      labelLarge: base.textTheme.labelLarge?.copyWith(
        fontWeight: FontWeight.w600,
        letterSpacing: 0.2,
      ),
      labelSmall: base.textTheme.labelSmall?.copyWith(
        fontWeight: FontWeight.w600,
        letterSpacing: 0.9,
      ),
    );

    const shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.all(Radius.circular(radius)),
    );

    return base.copyWith(
      textTheme: text,
      scaffoldBackgroundColor: pad.desk,
      extensions: [pad],
      splashFactory: InkSparkle.splashFactory,
      textSelectionTheme: TextSelectionThemeData(
        cursorColor: pad.ink,
        selectionColor: pad.ink.withValues(alpha: 0.25),
        selectionHandleColor: pad.ink,
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size.fromHeight(56),
          shape: shape,
          textStyle: text.titleMedium,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(48, 48),
          shape: shape,
          foregroundColor: scheme.onSurface,
          side: BorderSide(color: pad.rule),
          textStyle: text.labelLarge,
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          minimumSize: const Size(48, 48),
          foregroundColor: pad.ink,
          shape: shape,
          textStyle: text.labelLarge,
        ),
      ),
      iconButtonTheme: IconButtonThemeData(
        style: IconButton.styleFrom(
          minimumSize: const Size(48, 48),
          foregroundColor: scheme.onSurface,
        ),
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(
        color: pad.ink,
        linearTrackColor: pad.ruleSoft,
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: scheme.inverseSurface,
        contentTextStyle: text.bodyMedium?.copyWith(
          color: scheme.onInverseSurface,
        ),
        actionTextColor: scheme.inversePrimary,
        shape: shape,
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: pad.paper,
        shape: shape,
        titleTextStyle: text.titleLarge?.copyWith(
          fontWeight: FontWeight.w600,
          color: scheme.onSurface,
        ),
        contentTextStyle: text.bodyMedium,
      ),
      tooltipTheme: TooltipThemeData(
        decoration: BoxDecoration(
          color: scheme.inverseSurface,
          borderRadius: const BorderRadius.all(Radius.circular(radius)),
        ),
        textStyle: text.bodySmall?.copyWith(color: scheme.onInverseSurface),
      ),
      pageTransitionsTheme: PageTransitionsTheme(
        builders: {
          TargetPlatform.android: SharedAxisPageTransitionsBuilder(
            transitionType: SharedAxisTransitionType.horizontal,
            fillColor: pad.desk,
          ),
        },
      ),
    );
  }
}

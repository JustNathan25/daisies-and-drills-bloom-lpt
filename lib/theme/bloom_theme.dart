import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';

/// Official design tokens from Google Stitch:
/// "Daisies & Drills: Bloom LPT - Design System"
abstract final class BloomColors {
  // Primary (Sunflower Yellow)
  static const Color primary = Color(0xFFFFC815);
  static const Color onPrimary = Color(0xFF251A00);
  static const Color primaryContainer = Color(0xFFFFEFD0);
  static const Color onPrimaryContainer = Color(0xFF3E2E00);

  // Secondary (Logo Espresso)
  static const Color secondary = Color(0xFF3A1D0C);
  static const Color onSecondary = Color(0xFFFFFFFF);
  static const Color secondaryContainer = Color(0xFFFFEDE6);
  static const Color onSecondaryContainer = Color(0xFF2F1405);

  // Warm Paper-White Surfaces (Light)
  static const Color surface = Color(0xFFFEFCF7);
  static const Color surfaceContainerLowest = Color(0xFFFFFFFF);
  static const Color surfaceContainerLow = Color(0xFFF9F7F2);
  static const Color surfaceContainer = Color(0xFFF2F1EC);
  static const Color surfaceContainerHigh = Color(0xFFE4E2DD);

  // Ink & Outlines (Light)
  static const Color onSurface = Color(0xFF1B1C19);
  static const Color onSurfaceVariant = Color(0xFF474744);
  static const Color outline = Color(0xFF777773);
  static const Color outlineVariant = Color(0xFFE4E2DD);

  // Warm Espresso Surfaces (Dark Mode)
  static const Color darkSurface = Color(0xFF171411);
  static const Color darkSurfaceCard = Color(0xFF211D18);
  static const Color darkSurfaceLow = Color(0xFF2A241E);
  static const Color darkSurfaceContainer = Color(0xFF322B24);
  static const Color darkOnSurface = Color(0xFFF5F1EA);
  static const Color darkOnSurfaceVariant = Color(0xFFC5BDB2);
  static const Color darkOutlineVariant = Color(0xFF3D352D);

  // Semantic Status
  static const Color success = Color(0xFF2B5000);
  static const Color successContainer = Color(0xFFD1FFA2);
  static const Color onSuccessContainer = Color(0xFF0E2000);

  static const Color error = Color(0xFFBA1A1A);
  static const Color onError = Color(0xFFFFFFFF);
  static const Color errorContainer = Color(0xFFFFDAD6);
  static const Color onErrorContainer = Color(0xFF410002);

  // Ambient shadow (warm espresso tint at 4% opacity)
  static const Color warmShadow = Color(0x0A3A1D0C);
}

abstract final class BloomSpacing {
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 24;
  static const double section = 32;
  static const double pageMargin = 16;
}

abstract final class BloomRadius {
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 20;
  static const double full = 9999;
}

abstract final class BloomTypography {
  // Cached base GoogleFonts styles avoid repeated font-map allocations per frame
  // on low-end devices.
  static final TextStyle _displayLgBase = GoogleFonts.instrumentSans(
    fontSize: 36,
    fontWeight: FontWeight.w700,
    height: 42 / 36,
    letterSpacing: -0.5,
  );
  static final TextStyle _displayLgMobileBase = GoogleFonts.instrumentSans(
    fontSize: 28,
    fontWeight: FontWeight.w700,
    height: 34 / 28,
    letterSpacing: -0.25,
  );
  static final TextStyle _headlineLgBase = GoogleFonts.instrumentSans(
    fontSize: 24,
    fontWeight: FontWeight.w700,
    height: 30 / 24,
    letterSpacing: -0.25,
  );
  static final TextStyle _headlineMdBase = GoogleFonts.instrumentSans(
    fontSize: 20,
    fontWeight: FontWeight.w600,
    height: 26 / 20,
    letterSpacing: -0.15,
  );
  static final TextStyle _titleLgBase = GoogleFonts.instrumentSans(
    fontSize: 17,
    fontWeight: FontWeight.w600,
    height: 22 / 17,
  );
  static final TextStyle _titleMdBase = GoogleFonts.instrumentSans(
    fontSize: 15,
    fontWeight: FontWeight.w600,
    height: 20 / 15,
  );
  static final TextStyle _bodyLgBase = GoogleFonts.alata(
    fontSize: 16,
    fontWeight: FontWeight.w400,
    height: 24 / 16,
  );
  static final TextStyle _bodyMdBase = GoogleFonts.alata(
    fontSize: 14,
    fontWeight: FontWeight.w400,
    height: 20 / 14,
  );
  static final TextStyle _labelLgBase = GoogleFonts.instrumentSans(
    fontSize: 14,
    fontWeight: FontWeight.w600,
    height: 18 / 14,
    letterSpacing: 0.1,
  );
  static final TextStyle _labelMdBase = GoogleFonts.instrumentSans(
    fontSize: 12,
    fontWeight: FontWeight.w600,
    height: 16 / 12,
    letterSpacing: 0.2,
  );
  static final TextStyle _labelSmBase = GoogleFonts.instrumentSans(
    fontSize: 11,
    fontWeight: FontWeight.w500,
    height: 14 / 11,
    letterSpacing: 0.2,
  );
  static final TextStyle _metricLgBase = GoogleFonts.sourceCodePro(
    fontSize: 24,
    fontWeight: FontWeight.w700,
    height: 28 / 24,
    letterSpacing: -0.5,
    fontFeatures: const [FontFeature.tabularFigures()],
  );
  static final TextStyle _metricMdBase = GoogleFonts.sourceCodePro(
    fontSize: 15,
    fontWeight: FontWeight.w600,
    height: 20 / 15,
    fontFeatures: const [FontFeature.tabularFigures()],
  );

  static TextStyle displayLg({Color? color}) =>
      color == null ? _displayLgBase : _displayLgBase.copyWith(color: color);

  static TextStyle displayLgMobile({Color? color}) => color == null
      ? _displayLgMobileBase
      : _displayLgMobileBase.copyWith(color: color);

  static TextStyle headlineLg({Color? color}) =>
      color == null ? _headlineLgBase : _headlineLgBase.copyWith(color: color);

  static TextStyle headlineMd({Color? color}) =>
      color == null ? _headlineMdBase : _headlineMdBase.copyWith(color: color);

  static TextStyle titleLg({Color? color}) =>
      color == null ? _titleLgBase : _titleLgBase.copyWith(color: color);

  static TextStyle titleMd({Color? color}) =>
      color == null ? _titleMdBase : _titleMdBase.copyWith(color: color);

  static TextStyle bodyLg({Color? color}) =>
      color == null ? _bodyLgBase : _bodyLgBase.copyWith(color: color);

  static TextStyle bodyMd({Color? color}) =>
      color == null ? _bodyMdBase : _bodyMdBase.copyWith(color: color);

  static TextStyle labelLg({Color? color}) =>
      color == null ? _labelLgBase : _labelLgBase.copyWith(color: color);

  static TextStyle labelMd({Color? color}) =>
      color == null ? _labelMdBase : _labelMdBase.copyWith(color: color);

  static TextStyle labelSm({Color? color}) =>
      color == null ? _labelSmBase : _labelSmBase.copyWith(color: color);

  static TextStyle metricLg({Color? color}) =>
      color == null ? _metricLgBase : _metricLgBase.copyWith(color: color);

  static TextStyle metricMd({Color? color}) =>
      color == null ? _metricMdBase : _metricMdBase.copyWith(color: color);
}

const _bloomPageTransitionsTheme = PageTransitionsTheme(
  builders: {
    TargetPlatform.android: FadeUpwardsPageTransitionsBuilder(),
    TargetPlatform.iOS: FadeUpwardsPageTransitionsBuilder(),
    TargetPlatform.macOS: FadeUpwardsPageTransitionsBuilder(),
    TargetPlatform.windows: FadeUpwardsPageTransitionsBuilder(),
    TargetPlatform.linux: FadeUpwardsPageTransitionsBuilder(),
  },
);

ThemeData? _cachedLightTheme;
ThemeData? _cachedDarkTheme;

ThemeData buildBloomTheme() {
  if (_cachedLightTheme != null) return _cachedLightTheme!;
  const colorScheme = ColorScheme(
    brightness: Brightness.light,
    primary: BloomColors.primary,
    onPrimary: BloomColors.onPrimary,
    primaryContainer: BloomColors.primaryContainer,
    onPrimaryContainer: BloomColors.onPrimaryContainer,
    secondary: BloomColors.secondary,
    onSecondary: BloomColors.onSecondary,
    secondaryContainer: BloomColors.secondaryContainer,
    onSecondaryContainer: BloomColors.onSecondaryContainer,
    error: BloomColors.error,
    onError: BloomColors.onError,
    errorContainer: BloomColors.errorContainer,
    onErrorContainer: BloomColors.onErrorContainer,
    surface: BloomColors.surface,
    onSurface: BloomColors.onSurface,
    onSurfaceVariant: BloomColors.onSurfaceVariant,
    outline: BloomColors.outline,
    outlineVariant: BloomColors.outlineVariant,
    surfaceContainerLowest: BloomColors.surfaceContainerLowest,
    surfaceContainerLow: BloomColors.surfaceContainerLow,
    surfaceContainer: BloomColors.surfaceContainer,
    surfaceContainerHigh: BloomColors.surfaceContainerHigh,
  );

  return _cachedLightTheme = ThemeData(
    useMaterial3: true,
    colorScheme: colorScheme,
    pageTransitionsTheme: _bloomPageTransitionsTheme,
    scaffoldBackgroundColor: BloomColors.surface,
    cardColor: BloomColors.surfaceContainerLowest,
    dividerColor: BloomColors.outlineVariant,
    appBarTheme: const AppBarTheme(
      backgroundColor: BloomColors.surface,
      foregroundColor: BloomColors.secondary,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: false,
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: BloomColors.surfaceContainerLowest,
      hintStyle: BloomTypography.bodyMd(color: BloomColors.outline),
      contentPadding: const EdgeInsets.symmetric(
        horizontal: BloomSpacing.lg,
        vertical: BloomSpacing.md,
      ),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(BloomRadius.md),
        borderSide: const BorderSide(color: BloomColors.outlineVariant),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(BloomRadius.md),
        borderSide: const BorderSide(color: BloomColors.outlineVariant),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(BloomRadius.md),
        borderSide: const BorderSide(color: BloomColors.secondary, width: 1.5),
      ),
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: BloomColors.secondary,
      contentTextStyle: BloomTypography.bodyMd(color: BloomColors.surface),
      actionTextColor: BloomColors.primary,
      closeIconColor: BloomColors.primary,
      elevation: 6,
      insetPadding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(BloomRadius.lg),
        side: BorderSide(
          color: BloomColors.primary.withValues(alpha: 0.45),
        ),
      ),
    ),
  );
}

ThemeData buildBloomDarkTheme() {
  if (_cachedDarkTheme != null) return _cachedDarkTheme!;
  const colorScheme = ColorScheme(
    brightness: Brightness.dark,
    primary: BloomColors.primary,
    onPrimary: BloomColors.onPrimary,
    primaryContainer: Color(0xFF473706),
    onPrimaryContainer: Color(0xFFFFE594),
    secondary: Color(0xFFFFD873),
    onSecondary: Color(0xFF2B1800),
    secondaryContainer: Color(0xFF3E2918),
    onSecondaryContainer: Color(0xFFFFE2CC),
    error: Color(0xFFFFB4AB),
    onError: Color(0xFF690005),
    errorContainer: Color(0xFF5D1313),
    onErrorContainer: Color(0xFFFFDAD6),
    surface: BloomColors.darkSurface,
    onSurface: BloomColors.darkOnSurface,
    onSurfaceVariant: BloomColors.darkOnSurfaceVariant,
    outline: Color(0xFF8C8276),
    outlineVariant: BloomColors.darkOutlineVariant,
    surfaceContainerLowest: BloomColors.darkSurfaceCard,
    surfaceContainerLow: BloomColors.darkSurfaceLow,
    surfaceContainer: BloomColors.darkSurfaceContainer,
    surfaceContainerHigh: Color(0xFF3E362E),
  );

  return _cachedDarkTheme = ThemeData(
    useMaterial3: true,
    colorScheme: colorScheme,
    pageTransitionsTheme: _bloomPageTransitionsTheme,
    scaffoldBackgroundColor: BloomColors.darkSurface,
    cardColor: BloomColors.darkSurfaceCard,
    dividerColor: BloomColors.darkOutlineVariant,
    appBarTheme: const AppBarTheme(
      backgroundColor: BloomColors.darkSurface,
      foregroundColor: BloomColors.darkOnSurface,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: false,
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: BloomColors.darkSurfaceCard,
      hintStyle: BloomTypography.bodyMd(color: BloomColors.darkOnSurfaceVariant),
      contentPadding: const EdgeInsets.symmetric(
        horizontal: BloomSpacing.lg,
        vertical: BloomSpacing.md,
      ),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(BloomRadius.md),
        borderSide: const BorderSide(color: BloomColors.darkOutlineVariant),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(BloomRadius.md),
        borderSide: const BorderSide(color: BloomColors.darkOutlineVariant),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(BloomRadius.md),
        borderSide: const BorderSide(color: BloomColors.primary, width: 1.5),
      ),
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: const Color(0xFF2E261E),
      contentTextStyle: BloomTypography.bodyMd(color: BloomColors.darkOnSurface),
      actionTextColor: BloomColors.primary,
      closeIconColor: BloomColors.primary,
      elevation: 6,
      insetPadding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(BloomRadius.lg),
        side: BorderSide(
          color: BloomColors.primary.withValues(alpha: 0.5),
        ),
      ),
    ),
  );
}

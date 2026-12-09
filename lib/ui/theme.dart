import 'package:flutter/material.dart';

/// Design tokens. Layout, spacing, radii and type scale come from the original
/// (private) design mockups; the colours come from the TeamHub logo (docs/brand/): deep
/// forest-green surfaces, cream text and a fresh light-green brand colour
/// sampled from the mark. Status colours keep their semantic hues.

/// Spacing tokens (rem * 16).
abstract final class AppSpacing {
  static const double xxs = 2; // space-2xs
  static const double xs = 4; // space-xs
  static const double sm = 8; // space-sm
  static const double md = 12; // space-md
  static const double base = 16; // space-base / gutter / margin
  static const double lg = 24; // space-lg
  static const double xl = 32; // space-xl
  static const double xxl = 48; // space-2xl
}

/// Radius tokens.
abstract final class AppRadii {
  static const double base = 4; // DEFAULT
  static const double lg = 8;
  static const double xl = 12;
  static const double full = 9999;
}

/// Colours that have no Material [ColorScheme] role (status, brand, borders and
/// the dark/light surface ladder). Widgets read them via
/// `Theme.of(context).extension<AppColors>()!` (or `context.appColors`).
@immutable
class AppColors extends ThemeExtension<AppColors> {
  const AppColors({
    required this.background,
    required this.surface1,
    required this.surface2,
    required this.surface3,
    required this.surfaceContainerLowest,
    required this.surfaceContainerLow,
    required this.surfaceContainer,
    required this.surfaceContainerHigh,
    required this.surfaceContainerHighest,
    required this.textPrimary,
    required this.textSecondary,
    required this.textMuted,
    required this.borderSubtle,
    required this.borderBrand,
    required this.brand,
    required this.brandDeep,
    required this.brandGlow,
    required this.statusCompleted,
    required this.statusInProgress,
    required this.statusCritical,
    required this.statusSync,
    required this.tertiary,
    required this.secondary,
  });

  final Color background;
  final Color surface1;
  final Color surface2;
  final Color surface3;
  final Color surfaceContainerLowest;
  final Color surfaceContainerLow;
  final Color surfaceContainer;
  final Color surfaceContainerHigh;
  final Color surfaceContainerHighest;
  final Color textPrimary;
  final Color textSecondary;
  final Color textMuted;
  final Color borderSubtle;
  final Color borderBrand;
  final Color brand;
  final Color brandDeep;
  final Color brandGlow;
  final Color statusCompleted;
  final Color statusInProgress;
  final Color statusCritical;
  final Color statusSync;
  final Color tertiary;
  final Color secondary;

  /// Dark palette: the logo's forest-green gradient (#163C32 at the top to
  /// #051813 at the bottom) as the surface ladder, cream text (#F3F5E8) and
  /// the mark's light green (#9ED37A) as the brand colour.
  static const AppColors dark = AppColors(
    background: Color(0xFF071A14),
    surface1: Color(0xFF0C2620),
    surface2: Color(0xFF123128),
    surface3: Color(0xFF183D32),
    surfaceContainerLowest: Color(0xFF05140F),
    surfaceContainerLow: Color(0xFF0D241D),
    surfaceContainer: Color(0xFF112C24),
    surfaceContainerHigh: Color(0xFF173A2F),
    surfaceContainerHighest: Color(0xFF1E4A3C),
    textPrimary: Color(0xFFF3F5E8),
    textSecondary: Color(0xFFA9BDB1),
    textMuted: Color(0xFF6F8A7D),
    borderSubtle: Color(0x14F3F5E8), // cream at 8%
    borderBrand: Color(0x479ED37A), // brand at 28%
    brand: Color(0xFF9ED37A),
    brandDeep: Color(0xFF5FA04B),
    brandGlow: Color(0xFFC8E8A8),
    statusCompleted: Color(0xFF10B981),
    statusInProgress: Color(0xFFF59E0B),
    statusCritical: Color(0xFFEF4444),
    statusSync: Color(0xFF06B6D4),
    tertiary: Color(0xFF54DDFC),
    secondary: Color(0xFF4EDEA3),
  );

  /// Light palette: pale green-tinted surfaces and a deeper brand green
  /// (#2F7A45, 5.4:1 on white) so brand-coloured text stays readable.
  static const AppColors light = AppColors(
    background: Color(0xFFF4F8F4),
    surface1: Color(0xFFFFFFFF),
    surface2: Color(0xFFEAF1EA),
    surface3: Color(0xFFDDE8DD),
    surfaceContainerLowest: Color(0xFFFFFFFF),
    surfaceContainerLow: Color(0xFFF4F8F4),
    surfaceContainer: Color(0xFFEAF1EA),
    surfaceContainerHigh: Color(0xFFDDE8DD),
    surfaceContainerHighest: Color(0xFFD0DED0),
    textPrimary: Color(0xFF10261B),
    textSecondary: Color(0xFF3F5A4B),
    textMuted: Color(0xFF7C9487),
    borderSubtle: Color(0x14000000),
    borderBrand: Color(0x592F7A45), // brand at 35%
    brand: Color(0xFF2F7A45),
    brandDeep: Color(0xFF1F5B34),
    brandGlow: Color(0xFFA9D88A),
    statusCompleted: Color(0xFF10B981),
    statusInProgress: Color(0xFFD97706), // deeper amber for contrast on white
    statusCritical: Color(0xFFEF4444),
    statusSync: Color(0xFF06B6D4),
    tertiary: Color(0xFF29C1DF),
    secondary: Color(0xFF00A572),
  );

  @override
  AppColors copyWith({
    Color? background,
    Color? surface1,
    Color? surface2,
    Color? surface3,
    Color? surfaceContainerLowest,
    Color? surfaceContainerLow,
    Color? surfaceContainer,
    Color? surfaceContainerHigh,
    Color? surfaceContainerHighest,
    Color? textPrimary,
    Color? textSecondary,
    Color? textMuted,
    Color? borderSubtle,
    Color? borderBrand,
    Color? brand,
    Color? brandDeep,
    Color? brandGlow,
    Color? statusCompleted,
    Color? statusInProgress,
    Color? statusCritical,
    Color? statusSync,
    Color? tertiary,
    Color? secondary,
  }) {
    return AppColors(
      background: background ?? this.background,
      surface1: surface1 ?? this.surface1,
      surface2: surface2 ?? this.surface2,
      surface3: surface3 ?? this.surface3,
      surfaceContainerLowest:
          surfaceContainerLowest ?? this.surfaceContainerLowest,
      surfaceContainerLow: surfaceContainerLow ?? this.surfaceContainerLow,
      surfaceContainer: surfaceContainer ?? this.surfaceContainer,
      surfaceContainerHigh: surfaceContainerHigh ?? this.surfaceContainerHigh,
      surfaceContainerHighest:
          surfaceContainerHighest ?? this.surfaceContainerHighest,
      textPrimary: textPrimary ?? this.textPrimary,
      textSecondary: textSecondary ?? this.textSecondary,
      textMuted: textMuted ?? this.textMuted,
      borderSubtle: borderSubtle ?? this.borderSubtle,
      borderBrand: borderBrand ?? this.borderBrand,
      brand: brand ?? this.brand,
      brandDeep: brandDeep ?? this.brandDeep,
      brandGlow: brandGlow ?? this.brandGlow,
      statusCompleted: statusCompleted ?? this.statusCompleted,
      statusInProgress: statusInProgress ?? this.statusInProgress,
      statusCritical: statusCritical ?? this.statusCritical,
      statusSync: statusSync ?? this.statusSync,
      tertiary: tertiary ?? this.tertiary,
      secondary: secondary ?? this.secondary,
    );
  }

  @override
  AppColors lerp(ThemeExtension<AppColors>? other, double t) {
    if (other is! AppColors) return this;
    Color l(Color a, Color b) => Color.lerp(a, b, t)!;
    return AppColors(
      background: l(background, other.background),
      surface1: l(surface1, other.surface1),
      surface2: l(surface2, other.surface2),
      surface3: l(surface3, other.surface3),
      surfaceContainerLowest: l(
        surfaceContainerLowest,
        other.surfaceContainerLowest,
      ),
      surfaceContainerLow: l(surfaceContainerLow, other.surfaceContainerLow),
      surfaceContainer: l(surfaceContainer, other.surfaceContainer),
      surfaceContainerHigh: l(surfaceContainerHigh, other.surfaceContainerHigh),
      surfaceContainerHighest: l(
        surfaceContainerHighest,
        other.surfaceContainerHighest,
      ),
      textPrimary: l(textPrimary, other.textPrimary),
      textSecondary: l(textSecondary, other.textSecondary),
      textMuted: l(textMuted, other.textMuted),
      borderSubtle: l(borderSubtle, other.borderSubtle),
      borderBrand: l(borderBrand, other.borderBrand),
      brand: l(brand, other.brand),
      brandDeep: l(brandDeep, other.brandDeep),
      brandGlow: l(brandGlow, other.brandGlow),
      statusCompleted: l(statusCompleted, other.statusCompleted),
      statusInProgress: l(statusInProgress, other.statusInProgress),
      statusCritical: l(statusCritical, other.statusCritical),
      statusSync: l(statusSync, other.statusSync),
      tertiary: l(tertiary, other.tertiary),
      secondary: l(secondary, other.secondary),
    );
  }
}

extension AppThemeContext on BuildContext {
  AppColors get appColors => Theme.of(this).extension<AppColors>()!;
}

/// Mockup font sizes / weights / line heights (Tailwind `fontSize` tokens).
/// Colours are intentionally not set here; widgets get them from the theme.
abstract final class AppText {
  static const String fontFamily = 'Vazirmatn';

  static TextStyle _s(
    double size,
    double lineHeight,
    FontWeight w, {
    double letterSpacing = 0,
  }) => TextStyle(
    fontFamily: fontFamily,
    fontSize: size,
    height: lineHeight / size,
    fontWeight: w,
    letterSpacing: letterSpacing,
  );

  static final TextStyle headlineXl = _s(36, 52, FontWeight.w800);
  static final TextStyle headlineXlMobile = _s(28, 40, FontWeight.w800);
  static final TextStyle headlineLg = _s(28, 40, FontWeight.w700);
  static final TextStyle headlineLgMobile = _s(22, 32, FontWeight.w700);
  static final TextStyle headlineMd = _s(20, 30, FontWeight.w600);
  static final TextStyle headlineSm = _s(17, 26, FontWeight.w600);
  static final TextStyle bodyLg = _s(16, 28, FontWeight.w400);
  static final TextStyle bodyMd = _s(14, 24, FontWeight.w400);
  static final TextStyle bodySm = _s(12, 20, FontWeight.w400);
  static final TextStyle badgeLabel = _s(11, 16, FontWeight.w500);
  // The mockup uses Plus Jakarta Sans for codes; Vazirmatn is used instead.
  static final TextStyle labelCode = _s(
    13,
    18,
    FontWeight.w600,
    letterSpacing: 0.26,
  );

  /// Material text theme mapped from the mockup tokens.
  static final TextTheme textTheme = TextTheme(
    displayLarge: headlineXl,
    displayMedium: headlineXlMobile,
    displaySmall: headlineLg,
    headlineLarge: headlineLgMobile,
    headlineMedium: headlineMd,
    headlineSmall: headlineSm,
    titleLarge: headlineMd,
    titleMedium: headlineSm,
    titleSmall: bodyMd.copyWith(fontWeight: FontWeight.w600),
    bodyLarge: bodyLg,
    bodyMedium: bodyMd,
    bodySmall: bodySm,
    labelLarge: labelCode,
    labelMedium: badgeLabel,
    labelSmall: badgeLabel.copyWith(fontSize: 10, height: 1.4),
  );
}

ColorScheme _darkScheme() => const ColorScheme(
  brightness: Brightness.dark,
  primary: Color(0xFFA8DB86),
  onPrimary: Color(0xFF0B2A1F),
  primaryContainer: Color(0xFF9ED37A),
  onPrimaryContainer: Color(0xFF0B2A1F),
  primaryFixed: Color(0xFFC8E8A8),
  primaryFixedDim: Color(0xFF9ED37A),
  onPrimaryFixed: Color(0xFF0B2A1F),
  onPrimaryFixedVariant: Color(0xFF1F5B34),
  secondary: Color(0xFF4EDEA3),
  onSecondary: Color(0xFF003824),
  secondaryContainer: Color(0xFF00A572),
  onSecondaryContainer: Color(0xFF00311F),
  secondaryFixed: Color(0xFF6FFBBE),
  secondaryFixedDim: Color(0xFF4EDEA3),
  onSecondaryFixed: Color(0xFF002113),
  onSecondaryFixedVariant: Color(0xFF005236),
  tertiary: Color(0xFF54DDFC),
  onTertiary: Color(0xFF003640),
  tertiaryContainer: Color(0xFF29C1DF),
  onTertiaryContainer: Color(0xFF004B58),
  tertiaryFixed: Color(0xFFACEDFF),
  tertiaryFixedDim: Color(0xFF4CD7F6),
  onTertiaryFixed: Color(0xFF001F26),
  onTertiaryFixedVariant: Color(0xFF004E5C),
  error: Color(0xFFFFB4AB),
  onError: Color(0xFF690005),
  errorContainer: Color(0xFF93000A),
  onErrorContainer: Color(0xFFFFDAD6),
  surface: Color(0xFF0C2620),
  onSurface: Color(0xFFF3F5E8),
  onSurfaceVariant: Color(0xFFA9BDB1),
  surfaceDim: Color(0xFF071A14),
  surfaceBright: Color(0xFF1E4A3C),
  surfaceContainerLowest: Color(0xFF05140F),
  surfaceContainerLow: Color(0xFF0D241D),
  surfaceContainer: Color(0xFF112C24),
  surfaceContainerHigh: Color(0xFF173A2F),
  surfaceContainerHighest: Color(0xFF1E4A3C),
  outline: Color(0xFF6F8A7D),
  outlineVariant: Color(0xFF1E4A3C),
  inverseSurface: Color(0xFFF3F5E8),
  onInverseSurface: Color(0xFF10261B),
  inversePrimary: Color(0xFF2F7A45),
  surfaceTint: Color(0xFF9ED37A),
  scrim: Color(0xFF000000),
  shadow: Color(0xFF000000),
);

/// Light scheme: same logo green, deepened for contrast on light surfaces.
ColorScheme _lightScheme() => const ColorScheme(
  brightness: Brightness.light,
  primary: Color(0xFF2F7A45),
  onPrimary: Color(0xFFFFFFFF),
  primaryContainer: Color(0xFF2F7A45),
  onPrimaryContainer: Color(0xFFFFFFFF),
  primaryFixed: Color(0xFFC8E8A8),
  primaryFixedDim: Color(0xFF9ED37A),
  onPrimaryFixed: Color(0xFF0B2A1F),
  onPrimaryFixedVariant: Color(0xFF1F5B34),
  secondary: Color(0xFF00A572),
  onSecondary: Color(0xFFFFFFFF),
  secondaryContainer: Color(0xFF6FFBBE),
  onSecondaryContainer: Color(0xFF00311F),
  secondaryFixed: Color(0xFF6FFBBE),
  secondaryFixedDim: Color(0xFF4EDEA3),
  onSecondaryFixed: Color(0xFF002113),
  onSecondaryFixedVariant: Color(0xFF005236),
  tertiary: Color(0xFF006B7F),
  onTertiary: Color(0xFFFFFFFF),
  tertiaryContainer: Color(0xFFACEDFF),
  onTertiaryContainer: Color(0xFF001F26),
  tertiaryFixed: Color(0xFFACEDFF),
  tertiaryFixedDim: Color(0xFF4CD7F6),
  onTertiaryFixed: Color(0xFF001F26),
  onTertiaryFixedVariant: Color(0xFF004E5C),
  error: Color(0xFFBA1A1A),
  onError: Color(0xFFFFFFFF),
  errorContainer: Color(0xFFFFDAD6),
  onErrorContainer: Color(0xFF93000A),
  surface: Color(0xFFFFFFFF),
  onSurface: Color(0xFF10261B),
  onSurfaceVariant: Color(0xFF3F5A4B),
  surfaceDim: Color(0xFFDDE8DD),
  surfaceBright: Color(0xFFFFFFFF),
  surfaceContainerLowest: Color(0xFFFFFFFF),
  surfaceContainerLow: Color(0xFFF4F8F4),
  surfaceContainer: Color(0xFFEAF1EA),
  surfaceContainerHigh: Color(0xFFDDE8DD),
  surfaceContainerHighest: Color(0xFFD0DED0),
  outline: Color(0xFF7C9487),
  outlineVariant: Color(0x14000000),
  inverseSurface: Color(0xFF123127),
  onInverseSurface: Color(0xFFF3F5E8),
  inversePrimary: Color(0xFF9ED37A),
  surfaceTint: Color(0xFF2F7A45),
  scrim: Color(0xFF000000),
  shadow: Color(0xFF000000),
);

ThemeData _build(ColorScheme scheme, AppColors colors) {
  final base = ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    fontFamily: AppText.fontFamily,
    textTheme: AppText.textTheme.apply(
      bodyColor: colors.textPrimary,
      displayColor: colors.textPrimary,
    ),
    scaffoldBackgroundColor: colors.background,
    extensions: <ThemeExtension<dynamic>>[colors],
  );
  return base.copyWith(
    appBarTheme: AppBarTheme(
      backgroundColor: scheme.surface.withValues(alpha: 0.85),
      foregroundColor: colors.textPrimary,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: false,
      titleTextStyle: AppText.headlineSm.copyWith(color: colors.textPrimary),
    ),
    navigationBarTheme: NavigationBarThemeData(
      height: 64,
      backgroundColor: scheme.surface.withValues(alpha: 0.9),
      indicatorColor: Colors.transparent,
      surfaceTintColor: Colors.transparent,
      iconTheme: WidgetStateProperty.resolveWith(
        (states) => IconThemeData(
          size: 22,
          color: states.contains(WidgetState.selected)
              ? colors.brand
              : colors.textMuted,
        ),
      ),
      labelTextStyle: WidgetStateProperty.resolveWith(
        (states) => AppText.badgeLabel.copyWith(
          color: states.contains(WidgetState.selected)
              ? colors.brand
              : colors.textMuted,
          fontWeight: states.contains(WidgetState.selected)
              ? FontWeight.w600
              : FontWeight.w500,
        ),
      ),
    ),
    cardTheme: CardThemeData(
      color: colors.surfaceContainerLow,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadii.xl),
      ),
    ),
    dividerTheme: DividerThemeData(color: colors.borderSubtle, space: 1),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: colors.brand,
        foregroundColor: scheme.onPrimaryContainer,
        textStyle: AppText.headlineSm,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadii.xl),
        ),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: colors.surfaceContainer,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppRadii.xl),
        borderSide: BorderSide.none,
      ),
      hintStyle: AppText.bodyMd.copyWith(color: colors.textMuted),
    ),
  );
}

/// Dark and light themes built from the mockup tokens.
abstract final class AppTheme {
  static final ThemeData dark = _build(_darkScheme(), AppColors.dark);
  static final ThemeData light = _build(_lightScheme(), AppColors.light);
}

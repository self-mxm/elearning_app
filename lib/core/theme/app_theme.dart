import 'package:material_ui/material_ui.dart';
import 'package:google_fonts/google_fonts.dart';

import 'app_colors.dart';

/// Themes FormaFlow (sombre de reference, clair avec les memes roles).
abstract final class AppTheme {
  static ThemeData get dark =>
      _build(_darkScheme, AppColors.dark, Brightness.dark);

  static ThemeData get light =>
      _build(_lightScheme, AppColors.light, Brightness.light);

  static const ColorScheme _darkScheme = ColorScheme(
    brightness: Brightness.dark,
    primary: Color(0xFFD9EE43),
    onPrimary: Color(0xFF1A1E00),
    primaryContainer: Color(0xFFD9EE43),
    onPrimaryContainer: Color(0xFF1A1E00),
    secondary: Color(0xFFC3CD80),
    onSecondary: Color(0xFF2D3400),
    secondaryContainer: Color(0xFF434B0B),
    onSecondaryContainer: Color(0xFFEEF7A6),
    tertiary: Color(0xFF91D1DE),
    onTertiary: Color(0xFF00363E),
    tertiaryContainer: Color(0xFF004E5A),
    onTertiaryContainer: Color(0xFFD4F7FF),
    error: Color(0xFFFFB4AB),
    onError: Color(0xFF690005),
    errorContainer: Color(0xFF93000A),
    onErrorContainer: Color(0xFFFFDAD6),
    surface: Color(0xFF13140A),
    onSurface: Color(0xFFE4E3D2),
    surfaceDim: Color(0xFF13140A),
    surfaceBright: Color(0xFF393A2E),
    surfaceContainerLowest: Color(0xFF0E0F06),
    surfaceContainerLow: Color(0xFF1B1C12),
    surfaceContainer: Color(0xFF1F2015),
    surfaceContainerHigh: Color(0xFF2A2B1F),
    surfaceContainerHighest: Color(0xFF35362A),
    onSurfaceVariant: Color(0xFFC7C8AE),
    outline: Color(0xFF91927B),
    outlineVariant: Color(0xFF464835),
    inverseSurface: Color(0xFFE4E3D2),
    onInverseSurface: Color(0xFF303125),
    inversePrimary: Color(0xFF596400),
  );

  static const ColorScheme _lightScheme = ColorScheme(
    brightness: Brightness.light,
    primary: Color(0xFF596400),
    onPrimary: Color(0xFFFFFFFF),
    primaryContainer: Color(0xFFDDF247),
    onPrimaryContainer: Color(0xFF2D3400),
    secondary: Color(0xFF5B6322),
    onSecondary: Color(0xFFFFFFFF),
    secondaryContainer: Color(0xFFDFE999),
    onSecondaryContainer: Color(0xFF2D3400),
    tertiary: Color(0xFF226773),
    onTertiary: Color(0xFFFFFFFF),
    tertiaryContainer: Color(0xFFB1F1FF),
    onTertiaryContainer: Color(0xFF00363E),
    error: Color(0xFFBA1A1A),
    onError: Color(0xFFFFFFFF),
    errorContainer: Color(0xFFFFDAD6),
    onErrorContainer: Color(0xFF93000A),
    surface: Color(0xFFFBFAE8),
    onSurface: Color(0xFF1B1C12),
    surfaceDim: Color(0xFFDCDBC9),
    surfaceBright: Color(0xFFFBFAE8),
    surfaceContainerLowest: Color(0xFFFFFFFF),
    surfaceContainerLow: Color(0xFFF5F4E2),
    surfaceContainer: Color(0xFFF0EFDD),
    surfaceContainerHigh: Color(0xFFEAE9D7),
    surfaceContainerHighest: Color(0xFFE4E3D2),
    onSurfaceVariant: Color(0xFF464835),
    outline: Color(0xFF777962),
    outlineVariant: Color(0xFFC7C8AE),
    inverseSurface: Color(0xFF303125),
    onInverseSurface: Color(0xFFF3F2E0),
    inversePrimary: Color(0xFFBDD124),
  );

  static ThemeData _build(
    ColorScheme scheme,
    AppColors colors,
    Brightness brightness,
  ) {
    return ThemeData(
      brightness: brightness,
      colorScheme: scheme,
      scaffoldBackgroundColor: scheme.surface,
      textTheme: _textTheme(),
      extensions: <ThemeExtension<dynamic>>[colors],
    );
  }

  static TextTheme _textTheme() {
    return TextTheme(
      displayLarge: GoogleFonts.instrumentSans(
        fontSize: 28,
        height: 34 / 28,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.25,
      ),
      headlineLarge: GoogleFonts.instrumentSans(
        fontSize: 24,
        height: 30 / 24,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.25,
      ),
      headlineMedium: GoogleFonts.instrumentSans(
        fontSize: 20,
        height: 26 / 20,
        fontWeight: FontWeight.w600,
        letterSpacing: -0.15,
      ),
      titleLarge: GoogleFonts.instrumentSans(
        fontSize: 18,
        height: 24 / 18,
        fontWeight: FontWeight.w600,
      ),
      titleMedium: GoogleFonts.instrumentSans(
        fontSize: 16,
        height: 22 / 16,
        fontWeight: FontWeight.w600,
      ),
      bodyLarge: GoogleFonts.alata(
        fontSize: 16,
        height: 24 / 16,
        fontWeight: FontWeight.w400,
      ),
      bodyMedium: GoogleFonts.alata(
        fontSize: 14,
        height: 20 / 14,
        fontWeight: FontWeight.w400,
      ),
      labelLarge: GoogleFonts.instrumentSans(
        fontSize: 14,
        height: 18 / 14,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.1,
      ),
      labelMedium: GoogleFonts.instrumentSans(
        fontSize: 12,
        height: 16 / 12,
        fontWeight: FontWeight.w500,
        letterSpacing: 0.2,
      ),
      labelSmall: GoogleFonts.sourceCodePro(
        fontSize: 12,
        height: 14 / 12,
        fontWeight: FontWeight.w500,
        letterSpacing: 0.2,
      ),
    );
  }
}

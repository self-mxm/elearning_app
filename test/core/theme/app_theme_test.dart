import 'package:elearning_app/core/theme/app_colors.dart';
import 'package:elearning_app/core/theme/app_theme.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  group('AppTheme.dark', () {
    test('utilise les roles de couleur sombre de ui-context', () {
      final theme = AppTheme.dark;
      final scheme = theme.colorScheme;

      expect(theme.brightness, Brightness.dark);
      expect(scheme.surface, const Color(0xFF13140A));
      expect(scheme.surfaceContainer, const Color(0xFF1F2015));
      expect(scheme.surfaceContainerHigh, const Color(0xFF2A2B1F));
      expect(scheme.surfaceContainerHighest, const Color(0xFF35362A));
      expect(scheme.onSurface, const Color(0xFFE4E3D2));
      expect(scheme.onSurfaceVariant, const Color(0xFFC7C8AE));
      expect(scheme.primary, const Color(0xFFD9EE43));
      expect(scheme.onPrimary, const Color(0xFF1A1E00));
      expect(scheme.outlineVariant, const Color(0xFF464835));
      expect(scheme.error, const Color(0xFFFFB4AB));
      expect(theme.scaffoldBackgroundColor, scheme.surface);
    });

    test('expose AppColors dans les extensions', () {
      final colors = AppTheme.dark.extension<AppColors>();

      expect(colors, isNotNull);
      expect(colors!.accent, const Color(0xFFDDF247));
      expect(colors.success, const Color(0xFF4ADE80));
      expect(colors.warning, const Color(0xFFF59E0B));
      expect(colors.warningContainer, const Color(0xFF3B2806));
    });
  });

  group('AppTheme.light', () {
    test('utilise les roles de couleur clair de ui-context', () {
      final theme = AppTheme.light;
      final scheme = theme.colorScheme;

      expect(theme.brightness, Brightness.light);
      expect(scheme.surface, const Color(0xFFFBFAE8));
      expect(scheme.surfaceContainer, const Color(0xFFF0EFDD));
      expect(scheme.surfaceContainerHigh, const Color(0xFFEAE9D7));
      expect(scheme.surfaceContainerHighest, const Color(0xFFE4E3D2));
      expect(scheme.onSurface, const Color(0xFF1B1C12));
      expect(scheme.onSurfaceVariant, const Color(0xFF464835));
      expect(scheme.primary, const Color(0xFF596400));
      expect(scheme.onPrimary, const Color(0xFFFFFFFF));
      expect(scheme.outlineVariant, const Color(0xFFC7C8AE));
      expect(scheme.error, const Color(0xFFBA1A1A));
      expect(theme.extension<AppColors>()?.accent, const Color(0xFFDDF247));
    });
  });

  group('Typographie', () {
    test('les 10 styles ont la taille et la graisse attendues', () {
      final text = AppTheme.dark.textTheme;

      expect(text.displayLarge?.fontSize, 28);
      expect(text.displayLarge?.fontWeight, FontWeight.w700);
      expect(text.headlineLarge?.fontSize, 24);
      expect(text.headlineLarge?.fontWeight, FontWeight.w700);
      expect(text.headlineMedium?.fontSize, 20);
      expect(text.headlineMedium?.fontWeight, FontWeight.w600);
      expect(text.titleLarge?.fontSize, 18);
      expect(text.titleLarge?.fontWeight, FontWeight.w600);
      expect(text.titleMedium?.fontSize, 16);
      expect(text.titleMedium?.fontWeight, FontWeight.w600);
      expect(text.bodyLarge?.fontSize, 16);
      expect(text.bodyLarge?.fontWeight, FontWeight.w400);
      expect(text.bodyMedium?.fontSize, 14);
      expect(text.bodyMedium?.fontWeight, FontWeight.w400);
      expect(text.labelLarge?.fontSize, 14);
      expect(text.labelLarge?.fontWeight, FontWeight.w600);
      expect(text.labelMedium?.fontSize, 12);
      expect(text.labelMedium?.fontWeight, FontWeight.w500);
      expect(text.labelSmall?.fontSize, 12);
      expect(text.labelSmall?.fontWeight, FontWeight.w500);
    });
  });
}

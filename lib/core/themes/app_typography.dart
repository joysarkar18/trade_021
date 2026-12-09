import 'package:material_ui/material_ui.dart';
import 'app_colors.dart';

/// Centralized typography definitions for the application.
class AppTypography {
  AppTypography._();

  // ==========================================
  // Font Weights & Tracking
  // ==========================================
  static const FontWeight regular = FontWeight.w400;
  static const FontWeight medium = FontWeight.w500;
  static const FontWeight semiBold = FontWeight.w600;
  static const FontWeight bold = FontWeight.w700;

  // ==========================================
  // Base Text Styles (Color-agnostic)
  // ==========================================
  static const TextStyle displayLarge = TextStyle(
    fontSize: 32,
    fontWeight: bold,
    letterSpacing: -0.5,
    height: 1.2,
  );

  static const TextStyle headlineLarge = TextStyle(
    fontSize: 28,
    fontWeight: bold,
    letterSpacing: -0.4,
    height: 1.25,
  );

  static const TextStyle headlineMedium = TextStyle(
    fontSize: 22,
    fontWeight: bold,
    letterSpacing: -0.2,
    height: 1.3,
  );

  static const TextStyle titleMedium = TextStyle(
    fontSize: 16,
    fontWeight: semiBold,
    letterSpacing: 0.1,
    height: 1.35,
  );

  static const TextStyle bodyLarge = TextStyle(
    fontSize: 15,
    fontWeight: regular,
    height: 1.45,
  );

  static const TextStyle bodyMedium = TextStyle(
    fontSize: 14,
    fontWeight: regular,
    height: 1.45,
  );

  static const TextStyle bodySmall = TextStyle(
    fontSize: 12,
    fontWeight: regular,
    height: 1.4,
  );

  static const TextStyle labelLarge = TextStyle(
    fontSize: 16,
    fontWeight: semiBold,
    letterSpacing: 0.15,
    height: 1.25,
  );

  static const TextStyle labelMedium = TextStyle(
    fontSize: 14,
    fontWeight: semiBold,
    letterSpacing: 0.1,
    height: 1.3,
  );

  static const TextStyle labelSmall = TextStyle(
    fontSize: 13,
    fontWeight: medium,
    height: 1.3,
  );

  static const TextStyle navLabel = TextStyle(
    fontSize: 10.5,
    fontWeight: medium,
    letterSpacing: 0.1,
    height: 1.2,
  );

  static const TextStyle numericLarge = TextStyle(
    fontSize: 17.5,
    fontWeight: bold,
    letterSpacing: -0.3,
    height: 1.2,
    fontFeatures: <FontFeature>[FontFeature.tabularFigures()],
  );

  static const TextStyle numericMedium = TextStyle(
    fontSize: 13,
    fontWeight: semiBold,
    height: 1.25,
    fontFeatures: <FontFeature>[FontFeature.tabularFigures()],
  );

  static const TextStyle numericSmall = TextStyle(
    fontSize: 11,
    fontWeight: medium,
    height: 1.25,
    fontFeatures: <FontFeature>[FontFeature.tabularFigures()],
  );

  /// Builds the Material [TextTheme] wired to [AppThemeColors].
  static TextTheme buildTextTheme(AppThemeColors colors) {
    return TextTheme(
      displayLarge: displayLarge.copyWith(color: colors.textPrimary),
      headlineLarge: headlineLarge.copyWith(color: colors.textPrimary),
      headlineMedium: headlineMedium.copyWith(color: colors.textPrimary),
      titleMedium: titleMedium.copyWith(color: colors.textPrimary),
      bodyLarge: bodyLarge.copyWith(color: colors.textPrimary),
      bodyMedium: bodyMedium.copyWith(color: colors.textSecondary),
      bodySmall: bodySmall.copyWith(color: colors.textDisabled),
      labelLarge: labelLarge.copyWith(color: colors.buttonText),
      labelMedium: labelMedium.copyWith(color: colors.accentText),
      labelSmall: labelSmall.copyWith(color: colors.accentText),
    );
  }
}

/// Convenience accessor for [TextTheme] from [BuildContext].
extension AppTypographyContextExtension on BuildContext {
  TextTheme get textStyles => Theme.of(this).textTheme;
}

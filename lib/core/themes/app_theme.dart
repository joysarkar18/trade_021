import 'package:material_ui/material_ui.dart';
import 'app_colors.dart';

class AppTheme {
  AppTheme._();

  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      primaryColor: AppColors.primary,
      scaffoldBackgroundColor: AppColors.light.background,
      colorScheme: ColorScheme.light(
        primary: AppColors.primary,
        secondary: AppColors.secondary,
        surface: AppColors.light.surface,
        error: AppColors.error,
        onPrimary: AppColors.white,
        onSecondary: AppColors.white,
        onSurface: AppColors.light.textPrimary,
        onError: AppColors.white,
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: AppColors.light.appBar,
        foregroundColor: AppColors.light.textPrimary,
        elevation: 0,
        centerTitle: true,
        iconTheme: IconThemeData(color: AppColors.light.icon),
      ),
      cardTheme: CardThemeData(
        color: AppColors.light.card,
        elevation: 1,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(color: AppColors.light.border, width: 1),
        ),
      ),
      dividerTheme: DividerThemeData(
        color: AppColors.light.divider,
        thickness: 1,
      ),
      iconTheme: IconThemeData(
        color: AppColors.light.icon,
      ),
      textTheme: TextTheme(
        headlineLarge: TextStyle(color: AppColors.light.textPrimary, fontWeight: FontWeight.bold),
        headlineMedium: TextStyle(color: AppColors.light.textPrimary, fontWeight: FontWeight.bold),
        bodyLarge: TextStyle(color: AppColors.light.textPrimary),
        bodyMedium: TextStyle(color: AppColors.light.textSecondary),
        bodySmall: TextStyle(color: AppColors.light.textDisabled),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primary,
          foregroundColor: AppColors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
          ),
        ),
      ),
    );
  }

  static ThemeData get darkTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      primaryColor: AppColors.primaryLight,
      scaffoldBackgroundColor: AppColors.dark.background,
      colorScheme: ColorScheme.dark(
        primary: AppColors.primaryLight,
        secondary: AppColors.secondaryLight,
        surface: AppColors.dark.surface,
        error: AppColors.error,
        onPrimary: AppColors.dark.background,
        onSecondary: AppColors.dark.background,
        onSurface: AppColors.dark.textPrimary,
        onError: AppColors.white,
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: AppColors.dark.appBar,
        foregroundColor: AppColors.dark.textPrimary,
        elevation: 0,
        centerTitle: true,
        iconTheme: IconThemeData(color: AppColors.dark.icon),
      ),
      cardTheme: CardThemeData(
        color: AppColors.dark.card,
        elevation: 1,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(color: AppColors.dark.border, width: 1),
        ),
      ),
      dividerTheme: DividerThemeData(
        color: AppColors.dark.divider,
        thickness: 1,
      ),
      iconTheme: IconThemeData(
        color: AppColors.dark.icon,
      ),
      textTheme: TextTheme(
        headlineLarge: TextStyle(color: AppColors.dark.textPrimary, fontWeight: FontWeight.bold),
        headlineMedium: TextStyle(color: AppColors.dark.textPrimary, fontWeight: FontWeight.bold),
        bodyLarge: TextStyle(color: AppColors.dark.textPrimary),
        bodyMedium: TextStyle(color: AppColors.dark.textSecondary),
        bodySmall: TextStyle(color: AppColors.dark.textDisabled),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primaryLight,
          foregroundColor: AppColors.dark.background,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
          ),
        ),
      ),
    );
  }
}

import 'package:material_ui/material_ui.dart';

/// Application Colors palette with light (bright) and dark theme divisions.
class AppColors {
  AppColors._();

  // ==========================================
  // Brand & Accent Colors (Common)
  // ==========================================
  static Color get primary => const Color(0xFF2563EB); // Royal Blue
  static Color get primaryLight => const Color(0xFF60A5FA);
  static Color get primaryDark => const Color(0xFF1D4ED8);
  static Color get secondary => const Color(0xFF7C3AED); // Purple
  static Color get secondaryLight => const Color(0xFFA78BFA);
  static Color get secondaryDark => const Color(0xFF5B21B6);
  static Color get accent => const Color(0xFF06B6D4); // Cyan

  // ==========================================
  // Semantic Colors
  // ==========================================
  static Color get success => const Color(0xFF10B981);
  static Color get successLight => const Color(0xFFD1FAE5);
  static Color get warning => const Color(0xFFF59E0B);
  static Color get warningLight => const Color(0xFFFEF3C7);
  static Color get error => const Color(0xFFEF4444);
  static Color get errorLight => const Color(0xFFFEE2E2);
  static Color get info => const Color(0xFF3B82F6);
  static Color get infoLight => const Color(0xFFDBEAFE);

  // ==========================================
  // Neutral Colors
  // ==========================================
  static Color get white => const Color(0xFFFFFFFF);
  static Color get black => const Color(0xFF000000);
  static Color get transparent => const Color(0x00000000);
  static Color get grey50 => const Color(0xFFF9FAFB);
  static Color get grey100 => const Color(0xFFF3F4F6);
  static Color get grey200 => const Color(0xFFE5E7EB);
  static Color get grey300 => const Color(0xFFD1D5DB);
  static Color get grey400 => const Color(0xFF9CA3AF);
  static Color get grey500 => const Color(0xFF6B7280);
  static Color get grey600 => const Color(0xFF4B5563);
  static Color get grey700 => const Color(0xFF374151);
  static Color get grey800 => const Color(0xFF1F2937);
  static Color get grey900 => const Color(0xFF111827);

  // ==========================================
  // Bright / Light Theme Colors
  // ==========================================
  static Color get lightBackground => const Color(0xFFF8FAFC);
  static Color get lightSurface => const Color(0xFFFFFFFF);
  static Color get lightCard => const Color(0xFFFFFFFF);
  static Color get lightTextPrimary => const Color(0xFF0F172A);
  static Color get lightTextSecondary => const Color(0xFF64748B);
  static Color get lightTextDisabled => const Color(0xFF94A3B8);
  static Color get lightBorder => const Color(0xFFE2E8F0);
  static Color get lightDivider => const Color(0xFFE2E8F0);
  static Color get lightIcon => const Color(0xFF334155);
  static Color get lightAppBar => const Color(0xFFFFFFFF);

  // ==========================================
  // Dark Theme Colors
  // ==========================================
  static Color get darkBackground => const Color(0xFF0F172A);
  static Color get darkSurface => const Color(0xFF1E293B);
  static Color get darkCard => const Color(0xFF1E293B);
  static Color get darkTextPrimary => const Color(0xFFF8FAFC);
  static Color get darkTextSecondary => const Color(0xFF94A3B8);
  static Color get darkTextDisabled => const Color(0xFF64748B);
  static Color get darkBorder => const Color(0xFF334155);
  static Color get darkDivider => const Color(0xFF334155);
  static Color get darkIcon => const Color(0xFF94A3B8);
  static Color get darkAppBar => const Color(0xFF1E293B);

  // ==========================================
  // Divided Theme Accessors
  // ==========================================
  static final AppThemeColors light = AppThemeColors(
    background: lightBackground,
    surface: lightSurface,
    card: lightCard,
    textPrimary: lightTextPrimary,
    textSecondary: lightTextSecondary,
    textDisabled: lightTextDisabled,
    border: lightBorder,
    divider: lightDivider,
    icon: lightIcon,
    appBar: lightAppBar,
  );

  static final AppThemeColors dark = AppThemeColors(
    background: darkBackground,
    surface: darkSurface,
    card: darkCard,
    textPrimary: darkTextPrimary,
    textSecondary: darkTextSecondary,
    textDisabled: darkTextDisabled,
    border: darkBorder,
    divider: darkDivider,
    icon: darkIcon,
    appBar: darkAppBar,
  );
}

/// Theme-specific color mapping for light and dark modes.
class AppThemeColors {
  final Color background;
  final Color surface;
  final Color card;
  final Color textPrimary;
  final Color textSecondary;
  final Color textDisabled;
  final Color border;
  final Color divider;
  final Color icon;
  final Color appBar;

  const AppThemeColors({
    required this.background,
    required this.surface,
    required this.card,
    required this.textPrimary,
    required this.textSecondary,
    required this.textDisabled,
    required this.border,
    required this.divider,
    required this.icon,
    required this.appBar,
  });
}

import 'package:material_ui/material_ui.dart';

/// Centralized application color palette with light and dark theme extensions.
class AppColors {
  AppColors._();

  // ==========================================
  // Brand & Gold Accent Palette
  // ==========================================
  static const Color goldBright = Color(0xFFF9DC7A);
  static const Color goldLight = Color(0xFFF3C95B);
  static const Color gold = Color(0xFFE5B43B);
  static const Color goldDark = Color(0xFFC98F1E);
  static const Color goldDeep = Color(0xFF9C6B10);

  /// Richer gold tone for text/links on light backgrounds to preserve contrast.
  static const Color goldAccessibleLight = Color(0xFFB57C0E);

  // ==========================================
  // Semantic Colors
  // ==========================================
  static const Color success = Color(0xFF10B981);
  static const Color successLight = Color(0xFFD1FAE5);
  static const Color warning = Color(0xFFF59E0B);
  static const Color warningLight = Color(0xFFFEF3C7);
  static const Color error = Color(0xFFEF4444);
  static const Color errorLight = Color(0xFFFEE2E2);
  static const Color info = Color(0xFF3B82F6);
  static const Color infoLight = Color(0xFFDBEAFE);

  // ==========================================
  // Neutral Colors
  // ==========================================
  static const Color white = Color(0xFFFFFFFF);
  static const Color black = Color(0xFF000000);
  static const Color transparent = Color(0x00000000);
  static const Color grey50 = Color(0xFFFAFAFC);
  static const Color grey100 = Color(0xFFF4F4F6);
  static const Color grey200 = Color(0xFFE4E4E7);
  static const Color grey300 = Color(0xFFD4D4D8);
  static const Color grey400 = Color(0xFFA1A1AA);
  static const Color grey500 = Color(0xFF71717A);
  static const Color grey600 = Color(0xFF52525B);
  static const Color grey700 = Color(0xFF2C2C32);
  static const Color grey800 = Color(0xFF18181B);
  static const Color grey900 = Color(0xFF0A0A0C);

  // ==========================================
  // Light Theme Palette
  // ==========================================
  static const AppThemeColors light = AppThemeColors(
    background: Color(0xFFFFFFFF),
    surface: Color(0xFFFAFAFC),
    card: Color(0xFFFFFFFF),
    inputFill: Color(0xFFF4F4F6),
    inputBorder: Color(0xFFE4E4E7),
    inputFocusedBorder: goldDark,
    textPrimary: Color(0xFF111114),
    textSecondary: Color(0xFF52525B),
    textDisabled: Color(0xFFA1A1AA),
    accent: goldDark,
    accentText: goldAccessibleLight,
    buttonGradientStart: goldBright,
    buttonGradientMiddle: gold,
    buttonGradientEnd: goldDark,
    buttonText: Color(0xFF111114),
    logoGradientTop: goldLight,
    logoGradientBottom: goldDark,
    waveStroke: Color(0xFFD99F26),
    waveFillStart: Color(0x2EE5B43B),
    waveFillEnd: Color(0x00E5B43B),
    navBarBackground: Color(0xFFFFFFFF),
    navBarBorder: Color(0xFFE4E4E7),
    navBarActiveItem: goldAccessibleLight,
    navBarInactiveItem: Color(0xFF52525B),
    positive: Color(0xFF16A34A),
    negative: Color(0xFFDC2626),
    stockCardBackground: Color(0xFFFFFFFF),
    border: Color(0xFFE4E4E7),
    divider: Color(0xFFE4E4E7),
    icon: Color(0xFF71717A),
    appBar: Color(0xFFFFFFFF),
  );

  // ==========================================
  // Dark Theme Palette
  // ==========================================
  static const AppThemeColors dark = AppThemeColors(
    background: Color(0xFF09090B),
    surface: Color(0xFF141417),
    card: Color(0xFF161619),
    inputFill: Color(0xFF161619),
    inputBorder: Color(0xFF2A2A30),
    inputFocusedBorder: gold,
    textPrimary: Color(0xFFFFFFFF),
    textSecondary: Color(0xFFA1A1AA),
    textDisabled: Color(0xFF71717A),
    accent: gold,
    accentText: goldLight,
    buttonGradientStart: goldBright,
    buttonGradientMiddle: gold,
    buttonGradientEnd: goldDark,
    buttonText: Color(0xFF111114),
    logoGradientTop: goldBright,
    logoGradientBottom: goldDeep,
    waveStroke: goldLight,
    waveFillStart: Color(0x38D69B24),
    waveFillEnd: Color(0x0009090B),
    navBarBackground: Color(0xFF131210),
    navBarBorder: Color(0xFF2B2822),
    navBarActiveItem: Color(0xFFF6C43B),
    navBarInactiveItem: Color(0xFFEDEDEF),
    positive: Color(0xFF22C55E),
    negative: Color(0xFFEF4444),
    stockCardBackground: Color(0xFF151518),
    border: Color(0xFF2A2A30),
    divider: Color(0xFF27272A),
    icon: Color(0xFFA1A1AA),
    appBar: Color(0xFF141417),
  );
}

/// Theme-specific color tokens exposed as a [ThemeExtension].
class AppThemeColors extends ThemeExtension<AppThemeColors> {
  final Color background;
  final Color surface;
  final Color card;
  final Color inputFill;
  final Color inputBorder;
  final Color inputFocusedBorder;
  final Color textPrimary;
  final Color textSecondary;
  final Color textDisabled;
  final Color accent;
  final Color accentText;
  final Color buttonGradientStart;
  final Color buttonGradientMiddle;
  final Color buttonGradientEnd;
  final Color buttonText;
  final Color logoGradientTop;
  final Color logoGradientBottom;
  final Color waveStroke;
  final Color waveFillStart;
  final Color waveFillEnd;
  final Color navBarBackground;
  final Color navBarBorder;
  final Color navBarActiveItem;
  final Color navBarInactiveItem;
  final Color positive;
  final Color negative;
  final Color stockCardBackground;
  final Color border;
  final Color divider;
  final Color icon;
  final Color appBar;

  const AppThemeColors({
    required this.background,
    required this.surface,
    required this.card,
    required this.inputFill,
    required this.inputBorder,
    required this.inputFocusedBorder,
    required this.textPrimary,
    required this.textSecondary,
    required this.textDisabled,
    required this.accent,
    required this.accentText,
    required this.buttonGradientStart,
    required this.buttonGradientMiddle,
    required this.buttonGradientEnd,
    required this.buttonText,
    required this.logoGradientTop,
    required this.logoGradientBottom,
    required this.waveStroke,
    required this.waveFillStart,
    required this.waveFillEnd,
    required this.navBarBackground,
    required this.navBarBorder,
    required this.navBarActiveItem,
    required this.navBarInactiveItem,
    required this.positive,
    required this.negative,
    required this.stockCardBackground,
    required this.border,
    required this.divider,
    required this.icon,
    required this.appBar,
  });

  @override
  AppThemeColors copyWith({
    Color? background,
    Color? surface,
    Color? card,
    Color? inputFill,
    Color? inputBorder,
    Color? inputFocusedBorder,
    Color? textPrimary,
    Color? textSecondary,
    Color? textDisabled,
    Color? accent,
    Color? accentText,
    Color? buttonGradientStart,
    Color? buttonGradientMiddle,
    Color? buttonGradientEnd,
    Color? buttonText,
    Color? logoGradientTop,
    Color? logoGradientBottom,
    Color? waveStroke,
    Color? waveFillStart,
    Color? waveFillEnd,
    Color? navBarBackground,
    Color? navBarBorder,
    Color? navBarActiveItem,
    Color? navBarInactiveItem,
    Color? positive,
    Color? negative,
    Color? stockCardBackground,
    Color? border,
    Color? divider,
    Color? icon,
    Color? appBar,
  }) {
    return AppThemeColors(
      background: background ?? this.background,
      surface: surface ?? this.surface,
      card: card ?? this.card,
      inputFill: inputFill ?? this.inputFill,
      inputBorder: inputBorder ?? this.inputBorder,
      inputFocusedBorder: inputFocusedBorder ?? this.inputFocusedBorder,
      textPrimary: textPrimary ?? this.textPrimary,
      textSecondary: textSecondary ?? this.textSecondary,
      textDisabled: textDisabled ?? this.textDisabled,
      accent: accent ?? this.accent,
      accentText: accentText ?? this.accentText,
      buttonGradientStart: buttonGradientStart ?? this.buttonGradientStart,
      buttonGradientMiddle: buttonGradientMiddle ?? this.buttonGradientMiddle,
      buttonGradientEnd: buttonGradientEnd ?? this.buttonGradientEnd,
      buttonText: buttonText ?? this.buttonText,
      logoGradientTop: logoGradientTop ?? this.logoGradientTop,
      logoGradientBottom: logoGradientBottom ?? this.logoGradientBottom,
      waveStroke: waveStroke ?? this.waveStroke,
      waveFillStart: waveFillStart ?? this.waveFillStart,
      waveFillEnd: waveFillEnd ?? this.waveFillEnd,
      navBarBackground: navBarBackground ?? this.navBarBackground,
      navBarBorder: navBarBorder ?? this.navBarBorder,
      navBarActiveItem: navBarActiveItem ?? this.navBarActiveItem,
      navBarInactiveItem: navBarInactiveItem ?? this.navBarInactiveItem,
      positive: positive ?? this.positive,
      negative: negative ?? this.negative,
      stockCardBackground: stockCardBackground ?? this.stockCardBackground,
      border: border ?? this.border,
      divider: divider ?? this.divider,
      icon: icon ?? this.icon,
      appBar: appBar ?? this.appBar,
    );
  }

  @override
  AppThemeColors lerp(ThemeExtension<AppThemeColors>? other, double t) {
    if (other is! AppThemeColors) return this;
    return AppThemeColors(
      background: Color.lerp(background, other.background, t)!,
      surface: Color.lerp(surface, other.surface, t)!,
      card: Color.lerp(card, other.card, t)!,
      inputFill: Color.lerp(inputFill, other.inputFill, t)!,
      inputBorder: Color.lerp(inputBorder, other.inputBorder, t)!,
      inputFocusedBorder: Color.lerp(inputFocusedBorder, other.inputFocusedBorder, t)!,
      textPrimary: Color.lerp(textPrimary, other.textPrimary, t)!,
      textSecondary: Color.lerp(textSecondary, other.textSecondary, t)!,
      textDisabled: Color.lerp(textDisabled, other.textDisabled, t)!,
      accent: Color.lerp(accent, other.accent, t)!,
      accentText: Color.lerp(accentText, other.accentText, t)!,
      buttonGradientStart: Color.lerp(buttonGradientStart, other.buttonGradientStart, t)!,
      buttonGradientMiddle: Color.lerp(buttonGradientMiddle, other.buttonGradientMiddle, t)!,
      buttonGradientEnd: Color.lerp(buttonGradientEnd, other.buttonGradientEnd, t)!,
      buttonText: Color.lerp(buttonText, other.buttonText, t)!,
      logoGradientTop: Color.lerp(logoGradientTop, other.logoGradientTop, t)!,
      logoGradientBottom: Color.lerp(logoGradientBottom, other.logoGradientBottom, t)!,
      waveStroke: Color.lerp(waveStroke, other.waveStroke, t)!,
      waveFillStart: Color.lerp(waveFillStart, other.waveFillStart, t)!,
      waveFillEnd: Color.lerp(waveFillEnd, other.waveFillEnd, t)!,
      navBarBackground: Color.lerp(navBarBackground, other.navBarBackground, t)!,
      navBarBorder: Color.lerp(navBarBorder, other.navBarBorder, t)!,
      navBarActiveItem: Color.lerp(navBarActiveItem, other.navBarActiveItem, t)!,
      navBarInactiveItem: Color.lerp(navBarInactiveItem, other.navBarInactiveItem, t)!,
      positive: Color.lerp(positive, other.positive, t)!,
      negative: Color.lerp(negative, other.negative, t)!,
      stockCardBackground: Color.lerp(stockCardBackground, other.stockCardBackground, t)!,
      border: Color.lerp(border, other.border, t)!,
      divider: Color.lerp(divider, other.divider, t)!,
      icon: Color.lerp(icon, other.icon, t)!,
      appBar: Color.lerp(appBar, other.appBar, t)!,
    );
  }
}

/// Convenience accessor for [AppThemeColors] from [BuildContext].
extension AppColorsContextExtension on BuildContext {
  AppThemeColors get colors {
    final ext = Theme.of(this).extension<AppThemeColors>();
    if (ext != null) return ext;
    return Theme.of(this).brightness == Brightness.dark
        ? AppColors.dark
        : AppColors.light;
  }
}

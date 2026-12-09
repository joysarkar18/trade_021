import 'package:material_ui/material_ui.dart';
import 'package:trade_021/core/themes/app_colors.dart';
import 'package:trade_021/core/themes/app_typography.dart';
import 'package:trade_021/features/auth/presentation/widgets/brand_logo.dart';
import 'package:trade_021/generated/assets.dart';

/// Top branding row with Search icon, Notification icon, and Profile badge,
/// expanding into a compact inline search input when Search is active.
class HomeHeader extends StatelessWidget {
  final bool isSearching;
  final TextEditingController searchController;
  final ValueChanged<String> onSearchChanged;
  final VoidCallback onSearchToggle;
  final VoidCallback onThemeToggle;
  final VoidCallback onNotificationTap;
  final VoidCallback onAvatarTap;

  const HomeHeader({
    super.key,
    required this.isSearching,
    required this.searchController,
    required this.onSearchChanged,
    required this.onSearchToggle,
    required this.onThemeToggle,
    required this.onNotificationTap,
    required this.onAvatarTap,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final textStyles = context.textStyles;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    if (isSearching) {
      return SizedBox(
        height: 42,
        child: TextField(
          controller: searchController,
          autofocus: true,
          onChanged: onSearchChanged,
          textInputAction: TextInputAction.search,
          style: AppTypography.bodyMedium.copyWith(color: colors.textPrimary),
          decoration: InputDecoration(
            hintText: 'Search stocks...',
            hintStyle: AppTypography.bodyMedium.copyWith(
              color: colors.textDisabled,
            ),
            prefixIcon: Icon(
              Icons.search_rounded,
              color: colors.icon,
              size: 19,
            ),
            suffixIcon: IconButton(
              onPressed: onSearchToggle,
              tooltip: 'Close search',
              icon: Icon(
                Icons.close_rounded,
                color: colors.icon,
                size: 18,
              ),
            ),
            filled: true,
            fillColor: colors.inputFill,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 14,
              vertical: 8,
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(22),
              borderSide: BorderSide(color: colors.inputBorder, width: 1),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(22),
              borderSide: BorderSide(color: colors.inputBorder, width: 1),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(22),
              borderSide: BorderSide(
                color: colors.inputFocusedBorder,
                width: 1.3,
              ),
            ),
          ),
        ),
      );
    }

    return SizedBox(
      height: 42,
      child: Row(
        children: [
          const BrandLogo(size: 26),
          const SizedBox(width: 8),
          Text(
            '021 Trade',
            style: textStyles.headlineMedium?.copyWith(fontSize: 18),
          ),
          const Spacer(),
          _HeaderIconButton(
            icon: Icons.search_rounded,
            tooltip: 'Search stocks',
            onTap: onSearchToggle,
          ),
          const SizedBox(width: 2),
          _HeaderIconButton(
            icon: isDark
                ? Icons.light_mode_outlined
                : Icons.dark_mode_outlined,
            tooltip: isDark ? 'Switch to light mode' : 'Switch to dark mode',
            onTap: onThemeToggle,
          ),
          const SizedBox(width: 2),
          _HeaderIconButton(
            icon: Icons.notifications_none_rounded,
            tooltip: 'Notifications',
            showBadgeDot: true,
            onTap: onNotificationTap,
          ),
          const SizedBox(width: 6),
          Tooltip(
            message: 'Profile & settings',
            child: Material(
              color: AppColors.transparent,
              child: InkWell(
                key: const ValueKey('home_profile_avatar'),
                onTap: onAvatarTap,
                customBorder: const CircleBorder(),
                child: Container(
                  width: 34,
                  height: 34,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: colors.surface,
                    border: Border.all(
                      color: colors.accent.withValues(alpha: 0.65),
                      width: 1.2,
                    ),
                  ),
                  child: ClipOval(
                    child: Image.asset(
                      Assets.imagesPerson,
                      width: 32,
                      height: 32,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) => Icon(
                        Icons.person_rounded,
                        size: 18,
                        color: colors.textPrimary,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _HeaderIconButton extends StatelessWidget {
  final IconData icon;
  final String tooltip;
  final bool showBadgeDot;
  final VoidCallback onTap;

  const _HeaderIconButton({
    required this.icon,
    required this.tooltip,
    this.showBadgeDot = false,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Tooltip(
      message: tooltip,
      child: Material(
        color: AppColors.transparent,
        child: InkWell(
          onTap: onTap,
          customBorder: const CircleBorder(),
          child: SizedBox(
            width: 38,
            height: 38,
            child: Center(
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  Icon(icon, size: 24, color: colors.textPrimary),
                  if (showBadgeDot)
                    Positioned(
                      right: 0,
                      top: 0,
                      child: Container(
                        width: 7,
                        height: 7,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: colors.accent,
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

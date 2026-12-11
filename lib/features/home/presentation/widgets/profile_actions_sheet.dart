import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:trade_021/core/auth/session_cubit.dart';
import 'package:trade_021/core/market_data/market_worker_messages.dart';
import 'package:trade_021/core/themes/app_colors.dart';
import 'package:trade_021/core/themes/app_typography.dart';
import 'package:trade_021/features/auth/presentation/widgets/gold_gradient_button.dart';
import 'package:trade_021/generated/assets.dart';

/// Action selected from [ProfileActionsSheet].
enum ProfileSheetAction {
  resetData,
  logout,
}

/// Bottom sheet opened when tapping the profile avatar in [HomeHeader].
///
/// Consumes [SessionCubit] state and dispatches session actions without
/// touching storage or engine services directly.
class ProfileActionsSheet extends StatelessWidget {
  const ProfileActionsSheet({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final textStyles = context.textStyles;

    return BlocBuilder<SessionCubit, SessionState>(
      builder: (context, sessionState) {
        final email = sessionState.userEmail ?? 'Local Trader';

        return Container(
          decoration: BoxDecoration(
            color: colors.surface,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
            border: Border(top: BorderSide(color: colors.border, width: 1)),
          ),
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: colors.border,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const SizedBox(height: 18),
                Row(
                  children: [
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: colors.accent.withValues(alpha: 0.65),
                          width: 1.5,
                        ),
                      ),
                      child: ClipOval(
                        child: Image.asset(
                          Assets.imagesPerson,
                          fit: BoxFit.cover,
                          errorBuilder: (context, _, _) => Icon(
                            Icons.person_rounded,
                            color: colors.accentText,
                            size: 24,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            email,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: textStyles.headlineMedium
                                ?.copyWith(fontSize: 16),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'Local DB: Hive • Session persisted',
                            style: textStyles.bodySmall?.copyWith(
                              color: colors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: colors.card,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: colors.border),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text(
                            'Market Feed Rate',
                            style: textStyles.labelLarge?.copyWith(
                              fontSize: 13,
                              color: colors.textPrimary,
                            ),
                          ),
                          const Spacer(),
                          Text(
                            sessionState.feedStatus.name.toUpperCase(),
                            style: AppTypography.labelSmall.copyWith(
                              color: sessionState.feedStatus ==
                                      MarketFeedStatus.running
                                  ? colors.positive
                                  : colors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: [1, 5, 10].map((rate) {
                          final selected = sessionState.tickRate == rate;
                          return Expanded(
                            child: Padding(
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 4),
                              child: OutlinedButton(
                                style: OutlinedButton.styleFrom(
                                  backgroundColor: selected
                                      ? colors.accent.withValues(alpha: 0.16)
                                      : null,
                                  side: BorderSide(
                                    color: selected
                                        ? colors.accent
                                        : colors.border,
                                  ),
                                  padding:
                                      const EdgeInsets.symmetric(vertical: 8),
                                ),
                                onPressed: () => context
                                    .read<SessionCubit>()
                                    .setTickRate(rate),
                                child: Text(
                                  '${rate}x',
                                  style: AppTypography.labelMedium.copyWith(
                                    color: selected
                                        ? colors.accentText
                                        : colors.textPrimary,
                                  ),
                                ),
                              ),
                            ),
                          );
                        }).toList(growable: false),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                _SheetActionTile(
                  key: const ValueKey('profile_reset_data_tile'),
                  icon: Icons.restart_alt_rounded,
                  title: 'Reset Data',
                  subtitle:
                      'Restore default watchlists, added stocks, and trades',
                  iconColor: colors.accentText,
                  onTap: () =>
                      Navigator.of(context).pop(ProfileSheetAction.resetData),
                ),
                const SizedBox(height: 10),
                _SheetActionTile(
                  key: const ValueKey('profile_logout_tile'),
                  icon: Icons.logout_rounded,
                  title: 'Log Out',
                  subtitle: 'Clear login state and return to login screen',
                  iconColor: colors.negative,
                  titleColor: colors.negative,
                  onTap: () =>
                      Navigator.of(context).pop(ProfileSheetAction.logout),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

/// Confirmation bottom sheet for resetting all Hive local app state.
class ConfirmResetDataSheet extends StatelessWidget {
  const ConfirmResetDataSheet({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final textStyles = context.textStyles;

    return Container(
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        border: Border(top: BorderSide(color: colors.border, width: 1)),
      ),
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: colors.border,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 18),
            Text(
              'Reset Local Data?',
              style: textStyles.headlineMedium?.copyWith(fontSize: 18),
            ),
            const SizedBox(height: 8),
            Text(
              'This resets your saved watchlists, added stocks, holdings, order history, and wallet balance back to defaults.',
              style: textStyles.bodyMedium?.copyWith(
                color: colors.textSecondary,
              ),
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size.fromHeight(48),
                      side: BorderSide(color: colors.border),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    onPressed: () => Navigator.of(context).pop(false),
                    child: Text(
                      'Cancel',
                      style: textStyles.labelLarge?.copyWith(
                        color: colors.textPrimary,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: GoldGradientButton(
                    key: const ValueKey('confirm_reset_data_button'),
                    label: 'Reset Data',
                    onPressed: () => Navigator.of(context).pop(true),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _SheetActionTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final Color iconColor;
  final Color? titleColor;
  final VoidCallback onTap;

  const _SheetActionTile({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.iconColor,
    required this.onTap,
    this.titleColor,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final textStyles = context.textStyles;

    return Material(
      color: AppColors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(
            color: colors.card,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: colors.border),
          ),
          child: Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: iconColor.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, color: iconColor, size: 20),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: textStyles.labelLarge?.copyWith(
                        fontSize: 14,
                        color: titleColor ?? colors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: textStyles.bodySmall?.copyWith(
                        color: colors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(
                Icons.chevron_right_rounded,
                color: colors.textSecondary,
                size: 20,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

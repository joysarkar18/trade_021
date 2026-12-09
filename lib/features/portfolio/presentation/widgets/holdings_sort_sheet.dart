import 'package:material_ui/material_ui.dart';
import 'package:trade_021/core/themes/app_colors.dart';
import 'package:trade_021/core/themes/app_typography.dart';
import 'package:trade_021/features/portfolio/domain/entities/portfolio_sort.dart';

/// Bottom sheet allowing the user to pick how Portfolio holdings are sorted.
class HoldingsSortSheet extends StatelessWidget {
  final PortfolioSort currentSort;

  const HoldingsSortSheet({
    super.key,
    required this.currentSort,
  });

  static Future<PortfolioSort?> show(
    BuildContext context, {
    required PortfolioSort currentSort,
  }) {
    return showModalBottomSheet<PortfolioSort>(
      context: context,
      useRootNavigator: true,
      backgroundColor: AppColors.transparent,
      builder: (_) => HoldingsSortSheet(currentSort: currentSort),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Container(
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        border: Border(top: BorderSide(color: colors.border, width: 1)),
      ),
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 26),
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
            const SizedBox(height: 16),
            Text(
              'Sort Holdings',
              style: context.textStyles.headlineMedium?.copyWith(fontSize: 18),
            ),
            const SizedBox(height: 12),
            for (final option in PortfolioSort.values)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Material(
                  color: AppColors.transparent,
                  child: InkWell(
                    onTap: () => Navigator.of(context).pop(option),
                    borderRadius: BorderRadius.circular(12),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 12,
                      ),
                      decoration: BoxDecoration(
                        color: option == currentSort
                            ? colors.accent.withValues(alpha: 0.12)
                            : colors.card,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: option == currentSort
                              ? colors.accent
                              : colors.border,
                        ),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              option.label,
                              style: AppTypography.bodyMedium.copyWith(
                                fontSize: 13.5,
                                fontWeight: option == currentSort
                                    ? AppTypography.semiBold
                                    : AppTypography.regular,
                                color: option == currentSort
                                    ? colors.accentText
                                    : colors.textPrimary,
                              ),
                            ),
                          ),
                          if (option == currentSort)
                            Icon(
                              Icons.check_circle_rounded,
                              size: 18,
                              color: colors.accentText,
                            ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

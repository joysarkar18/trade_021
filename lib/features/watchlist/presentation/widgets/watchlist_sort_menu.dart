import 'package:material_ui/material_ui.dart';
import 'package:trade_021/core/themes/app_colors.dart';
import 'package:trade_021/core/themes/app_typography.dart';
import 'package:trade_021/features/watchlist/domain/entities/watchlist.dart';

/// Compact sort selector menu supporting custom manual order and 8 computed sorts.
class WatchlistSortMenu extends StatelessWidget {
  final WatchlistSortOption selectedOption;
  final ValueChanged<WatchlistSortOption> onSelected;

  const WatchlistSortMenu({
    super.key,
    required this.selectedOption,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return PopupMenuButton<WatchlistSortOption>(
      initialValue: selectedOption,
      color: colors.surface,
      onSelected: onSelected,
      itemBuilder: (context) {
        return WatchlistSortOption.values
            .map((option) {
              final isSelected = option == selectedOption;
              return PopupMenuItem<WatchlistSortOption>(
                value: option,
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        option.label,
                        style: AppTypography.bodyMedium.copyWith(
                          fontSize: 12.5,
                          color: isSelected
                              ? colors.accentText
                              : colors.textPrimary,
                          fontWeight: isSelected
                              ? AppTypography.semiBold
                              : AppTypography.regular,
                        ),
                      ),
                    ),
                    if (isSelected)
                      Icon(
                        Icons.check_rounded,
                        size: 16,
                        color: colors.accentText,
                      ),
                  ],
                ),
              );
            })
            .toList(growable: false);
      },
      child: Container(
        width: 152,
        height: 32,
        padding: const EdgeInsets.symmetric(horizontal: 10),
        decoration: BoxDecoration(
          color: colors.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: colors.border, width: 1),
        ),
        child: Row(
          children: [
            Icon(
              Icons.swap_vert_rounded,
              size: 14,
              color: colors.accentText,
            ),
            const SizedBox(width: 4),
            Expanded(
              child: Text(
                selectedOption.label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTypography.bodySmall.copyWith(
                  fontSize: 11.5,
                  color: colors.textPrimary,
                  fontWeight: AppTypography.medium,
                ),
              ),
            ),
            const SizedBox(width: 2),
            Icon(
              Icons.keyboard_arrow_down_rounded,
              size: 15,
              color: colors.textSecondary,
            ),
          ],
        ),
      ),
    );
  }
}

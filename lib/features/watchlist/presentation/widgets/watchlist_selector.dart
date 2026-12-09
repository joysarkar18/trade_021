import 'package:material_ui/material_ui.dart';
import 'package:trade_021/core/themes/app_colors.dart';
import 'package:trade_021/core/themes/app_typography.dart';
import 'package:trade_021/features/watchlist/domain/entities/watchlist.dart';

/// Horizontally scrollable selector chips for switching between watchlists
/// or creating a new list.
class WatchlistSelector extends StatelessWidget {
  final List<Watchlist> watchlists;
  final String? selectedWatchlistId;
  final ValueChanged<String> onSelect;
  final VoidCallback onCreateTap;

  const WatchlistSelector({
    super.key,
    required this.watchlists,
    required this.selectedWatchlistId,
    required this.onSelect,
    required this.onCreateTap,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return SizedBox(
      height: 36,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: watchlists.length + 1,
        separatorBuilder: (_, _) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          if (index == watchlists.length) {
            return Material(
              color: AppColors.transparent,
              child: InkWell(
                onTap: onCreateTap,
                borderRadius: BorderRadius.circular(18),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: colors.surface,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: colors.border, width: 1),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.add_rounded,
                        size: 16,
                        color: colors.accentText,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        'New list',
                        style: AppTypography.labelSmall.copyWith(
                          fontSize: 12,
                          color: colors.accentText,
                          fontWeight: AppTypography.semiBold,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          }

          final list = watchlists[index];
          final isSelected = list.id == selectedWatchlistId;

          return Material(
            color: AppColors.transparent,
            child: InkWell(
              onTap: () => onSelect(list.id),
              borderRadius: BorderRadius.circular(18),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 160),
                padding: const EdgeInsets.symmetric(horizontal: 14),
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: isSelected
                      ? colors.accent.withValues(alpha: 0.14)
                      : colors.surface,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(
                    color: isSelected ? colors.accent : colors.border,
                    width: isSelected ? 1.2 : 1,
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      list.name,
                      style: AppTypography.labelSmall.copyWith(
                        fontSize: 12.5,
                        color:
                            isSelected ? colors.accentText : colors.textPrimary,
                        fontWeight: isSelected
                            ? AppTypography.semiBold
                            : AppTypography.medium,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      '${list.symbols.length}',
                      style: AppTypography.numericSmall.copyWith(
                        fontSize: 11,
                        color: isSelected
                            ? colors.accentText
                            : colors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

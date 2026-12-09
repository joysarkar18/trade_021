import 'package:material_ui/material_ui.dart';
import 'package:trade_021/core/themes/app_colors.dart';
import 'package:trade_021/core/themes/app_typography.dart';
import 'package:trade_021/features/watchlist/domain/entities/watchlist.dart';

/// Fixed-width sort button opening a bottom sheet with custom manual order and
/// 8 computed sort modes.
class WatchlistSortMenu extends StatelessWidget {
  final WatchlistSortOption selectedOption;
  final ValueChanged<WatchlistSortOption> onSelected;

  const WatchlistSortMenu({
    super.key,
    required this.selectedOption,
    required this.onSelected,
  });

  Future<void> _openSortSheet(BuildContext context) async {
    final chosen = await showModalBottomSheet<WatchlistSortOption>(
      context: context,
      useRootNavigator: true,
      isScrollControlled: true,
      backgroundColor: AppColors.transparent,
      builder: (_) => _WatchlistSortSheet(selectedOption: selectedOption),
    );
    if (chosen != null && chosen != selectedOption) {
      onSelected(chosen);
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Material(
      color: AppColors.transparent,
      child: InkWell(
        onTap: () => _openSortSheet(context),
        borderRadius: BorderRadius.circular(8),
        child: Container(
          width: 154,
          height: 30,
          padding: const EdgeInsets.symmetric(horizontal: 10),
          decoration: BoxDecoration(
            color: colors.surface,
            borderRadius: BorderRadius.circular(8),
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
      ),
    );
  }
}

class _WatchlistSortSheet extends StatelessWidget {
  final WatchlistSortOption selectedOption;

  const _WatchlistSortSheet({required this.selectedOption});

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Container(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.sizeOf(context).height * 0.72,
      ),
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 24),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        border: Border(top: BorderSide(color: colors.border, width: 1)),
      ),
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
            'Sort stocks',
            style: context.textStyles.headlineMedium?.copyWith(fontSize: 18),
          ),
          const SizedBox(height: 12),
          Flexible(
            child: ListView.separated(
              shrinkWrap: true,
              itemCount: WatchlistSortOption.values.length,
              separatorBuilder: (_, _) => const SizedBox(height: 6),
              itemBuilder: (context, index) {
                final option = WatchlistSortOption.values[index];
                final isSelected = option == selectedOption;

                return Material(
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
                        color: isSelected
                            ? colors.accent.withValues(alpha: 0.12)
                            : colors.stockCardBackground,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: isSelected ? colors.accent : colors.border,
                        ),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              option.label,
                              style: AppTypography.bodyMedium.copyWith(
                                fontSize: 13.5,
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
                              size: 18,
                              color: colors.accentText,
                            ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

import 'package:material_ui/material_ui.dart';
import 'package:trade_021/core/themes/app_colors.dart';
import 'package:trade_021/core/themes/app_typography.dart';
import 'package:trade_021/features/watchlist/domain/entities/watchlist.dart';

/// Sleek underline-style watchlist tab strip with a full-width hairline divider
/// and a "+ New" action anchored cleanly on the right edge.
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

    return Container(
      height: 40,
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(color: colors.divider, width: 1),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.only(left: 16, right: 8),
              itemCount: watchlists.length,
              separatorBuilder: (_, _) => const SizedBox(width: 18),
              itemBuilder: (context, index) {
                final list = watchlists[index];
                final isSelected = list.id == selectedWatchlistId;

                return InkWell(
                  onTap: () => onSelect(list.id),
                  splashColor: colors.accent.withValues(alpha: 0.08),
                  highlightColor: AppColors.transparent,
                  child: Container(
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      border: Border(
                        bottom: BorderSide(
                          color: isSelected
                              ? colors.accent
                              : AppColors.transparent,
                          width: 2.2,
                        ),
                      ),
                    ),
                    child: Text(
                      list.name,
                      style: AppTypography.labelSmall.copyWith(
                        fontSize: 13,
                        color: isSelected
                            ? colors.accentText
                            : colors.textSecondary,
                        fontWeight: isSelected
                            ? AppTypography.semiBold
                            : AppTypography.medium,
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          InkWell(
            onTap: onCreateTap,
            splashColor: colors.accent.withValues(alpha: 0.08),
            highlightColor: AppColors.transparent,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.add_rounded,
                    size: 16,
                    color: colors.accentText,
                  ),
                  const SizedBox(width: 3),
                  Text(
                    'New',
                    style: AppTypography.labelSmall.copyWith(
                      fontSize: 12.5,
                      color: colors.accentText,
                      fontWeight: AppTypography.semiBold,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

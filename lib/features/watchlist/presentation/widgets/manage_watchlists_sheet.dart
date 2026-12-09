import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:trade_021/core/themes/app_colors.dart';
import 'package:trade_021/core/themes/app_typography.dart';
import 'package:trade_021/features/watchlist/presentation/bloc/watchlist_bloc.dart';
import 'package:trade_021/features/watchlist/presentation/bloc/watchlist_event.dart';
import 'package:trade_021/features/watchlist/presentation/bloc/watchlist_state.dart';
import 'watchlist_dialogs.dart';

/// Bottom sheet for viewing, creating, renaming, and deleting watchlists.
class ManageWatchlistsSheet extends StatelessWidget {
  const ManageWatchlistsSheet({super.key});

  static Future<void> show(
    BuildContext context, {
    required WatchlistBloc bloc,
  }) {
    return showModalBottomSheet<void>(
      context: context,
      useRootNavigator: true,
      isScrollControlled: true,
      backgroundColor: AppColors.transparent,
      builder: (_) => BlocProvider<WatchlistBloc>.value(
        value: bloc,
        child: const ManageWatchlistsSheet(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Container(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.sizeOf(context).height * 0.72,
      ),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        border: Border(top: BorderSide(color: colors.border, width: 1)),
      ),
      child: BlocBuilder<WatchlistBloc, WatchlistState>(
        builder: (context, state) {
          final bloc = context.read<WatchlistBloc>();

          return Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SizedBox(height: 12),
              Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: colors.border,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 14, 16, 10),
                child: Row(
                  children: [
                    Text(
                      'Manage Watchlists',
                      style: context.textStyles.headlineMedium
                          ?.copyWith(fontSize: 18),
                    ),
                    const Spacer(),
                    TextButton.icon(
                      onPressed: () async {
                        final name = await WatchlistNameDialog.show(
                          context,
                          title: 'Create watchlist',
                          submitLabel: 'Create',
                          existingWatchlists: state.watchlists,
                        );
                        if (name != null) {
                          bloc.add(WatchlistCreated(name));
                        }
                      },
                      icon: Icon(
                        Icons.add_rounded,
                        size: 18,
                        color: colors.accentText,
                      ),
                      label: Text(
                        'Create',
                        style: AppTypography.labelMedium.copyWith(
                          color: colors.accentText,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              if (state.watchlists.isEmpty)
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
                  child: Text(
                    'No watchlists yet. Tap Create to add your first list.',
                    style: context.textStyles.bodyMedium,
                  ),
                )
              else
                Flexible(
                  child: ListView.separated(
                    shrinkWrap: true,
                    padding: const EdgeInsets.fromLTRB(20, 4, 20, 28),
                    itemCount: state.watchlists.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 8),
                    itemBuilder: (context, index) {
                      final list = state.watchlists[index];
                      final isSelected = list.id == state.selectedWatchlistId;
                      final countLabel = list.symbols.length == 1
                          ? '1 stock'
                          : '${list.symbols.length} stocks';

                      return Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 10,
                        ),
                        decoration: BoxDecoration(
                          color: colors.stockCardBackground,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: isSelected ? colors.accent : colors.border,
                          ),
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: InkWell(
                                onTap: () {
                                  bloc.add(WatchlistSelected(list.id));
                                  Navigator.of(context).pop();
                                },
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      list.name,
                                      style: AppTypography.titleMedium.copyWith(
                                        fontSize: 14,
                                        color: isSelected
                                            ? colors.accentText
                                            : colors.textPrimary,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      countLabel,
                                      style: AppTypography.bodySmall.copyWith(
                                        fontSize: 11.5,
                                        color: colors.textSecondary,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            IconButton(
                              tooltip: 'Rename',
                              onPressed: () async {
                                final newName = await WatchlistNameDialog.show(
                                  context,
                                  title: 'Rename watchlist',
                                  submitLabel: 'Save',
                                  initialName: list.name,
                                  existingWatchlists: state.watchlists,
                                  ignoreId: list.id,
                                );
                                if (newName != null) {
                                  bloc.add(
                                    WatchlistRenamed(
                                      watchlistId: list.id,
                                      newName: newName,
                                    ),
                                  );
                                }
                              },
                              icon: Icon(
                                Icons.edit_outlined,
                                size: 19,
                                color: colors.textSecondary,
                              ),
                            ),
                            IconButton(
                              tooltip: 'Delete',
                              onPressed: () async {
                                final confirmed =
                                    await DeleteWatchlistDialog.confirm(
                                  context,
                                  watchlistName: list.name,
                                );
                                if (confirmed) {
                                  bloc.add(WatchlistDeleted(list.id));
                                }
                              },
                              icon: Icon(
                                Icons.delete_outline_rounded,
                                size: 20,
                                color: colors.negative,
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}

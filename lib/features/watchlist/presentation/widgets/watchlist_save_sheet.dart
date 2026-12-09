import 'package:material_ui/material_ui.dart';
import 'package:trade_021/core/instruments/instrument_definition.dart';
import 'package:trade_021/core/themes/app_colors.dart';
import 'package:trade_021/core/themes/app_typography.dart';
import 'package:trade_021/features/watchlist/domain/entities/watchlist.dart';
import 'package:trade_021/features/watchlist/domain/repositories/watchlist_repository.dart';
import 'watchlist_dialogs.dart';

/// Handles adding/removing a stock from Home's bookmark button, toggling
/// immediately when a single watchlist exists or opening a picker sheet
/// when multiple watchlists exist.
class WatchlistBookmarkHandler {
  WatchlistBookmarkHandler._();

  static Future<void> handleTap(
    BuildContext context, {
    required InstrumentDefinition instrument,
    required WatchlistRepository repository,
  }) async {
    var snapshot = repository.snapshotListenable.value;
    if (snapshot == null) {
      final loaded = await repository.loadSnapshot();
      if (!context.mounted) return;
      loaded.fold(
        (failure) {
          _showSnack(context, failure.message);
        },
        (snap) => snapshot = snap,
      );
      if (snapshot == null) return;
    }

    final watchlists = snapshot!.watchlists;
    if (watchlists.isEmpty) {
      final name = await WatchlistNameDialog.show(
        context,
        title: 'Create watchlist',
        submitLabel: 'Create',
        existingWatchlists: const [],
      );
      if (!context.mounted || name == null) return;

      final created = await repository.createWatchlist(name);
      if (!context.mounted) return;
      await created.fold(
        (failure) async => _showSnack(context, failure.message),
        (next) async {
          final createdId = next.selectedWatchlist?.id;
          if (createdId == null) return;
          final added = await repository.addStock(
            watchlistId: createdId,
            symbol: instrument.symbol,
          );
          if (!context.mounted) return;
          added.fold(
            (f) => _showSnack(context, f.message),
            (_) => _showSnack(context, 'Added ${instrument.symbol} to $name'),
          );
        },
      );
      return;
    }

    if (watchlists.length == 1) {
      final single = watchlists.first;
      final alreadyAdded = single.symbols.contains(instrument.symbol);
      final result = alreadyAdded
          ? await repository.removeStock(
              watchlistId: single.id,
              symbol: instrument.symbol,
            )
          : await repository.addStock(
              watchlistId: single.id,
              symbol: instrument.symbol,
            );
      if (!context.mounted) return;
      result.fold(
        (f) => _showSnack(context, f.message),
        (_) => _showSnack(
          context,
          alreadyAdded
              ? 'Removed ${instrument.symbol} from ${single.name}'
              : 'Added ${instrument.symbol} to ${single.name}',
        ),
      );
      return;
    }

    await WatchlistSaveSheet.show(
      context,
      instrument: instrument,
      repository: repository,
    );
  }

  static void _showSnack(BuildContext context, String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }
}

/// Bottom sheet shown from Home when multiple watchlists exist so the user
/// can toggle which watchlists contain [instrument.symbol].
class WatchlistSaveSheet extends StatelessWidget {
  final InstrumentDefinition instrument;
  final WatchlistRepository repository;

  const WatchlistSaveSheet({
    super.key,
    required this.instrument,
    required this.repository,
  });

  static Future<void> show(
    BuildContext context, {
    required InstrumentDefinition instrument,
    required WatchlistRepository repository,
  }) {
    return showModalBottomSheet<void>(
      context: context,
      useRootNavigator: true,
      isScrollControlled: true,
      backgroundColor: AppColors.transparent,
      builder: (_) => WatchlistSaveSheet(
        instrument: instrument,
        repository: repository,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Container(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.sizeOf(context).height * 0.70,
      ),
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 24),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        border: Border(top: BorderSide(color: colors.border, width: 1)),
      ),
      child: ValueListenableBuilder<WatchlistsSnapshot?>(
        valueListenable: repository.snapshotListenable,
        builder: (context, snapshot, _) {
          final lists = snapshot?.watchlists ?? const <Watchlist>[];

          return Column(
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
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Save ${instrument.symbol}',
                          style: context.textStyles.headlineMedium
                              ?.copyWith(fontSize: 18),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'Select watchlists for ${instrument.displayName}',
                          style: context.textStyles.bodySmall?.copyWith(
                            fontSize: 12,
                            color: colors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  TextButton.icon(
                    onPressed: () async {
                      final name = await WatchlistNameDialog.show(
                        context,
                        title: 'Create watchlist',
                        submitLabel: 'Create',
                        existingWatchlists: lists,
                      );
                      if (name == null) return;
                      final created = await repository.createWatchlist(name);
                      created.fold((_) {}, (next) {
                        final id = next.selectedWatchlist?.id;
                        if (id != null) {
                          repository.addStock(
                            watchlistId: id,
                            symbol: instrument.symbol,
                          );
                        }
                      });
                    },
                    icon: Icon(
                      Icons.add_rounded,
                      size: 17,
                      color: colors.accentText,
                    ),
                    label: Text(
                      'New',
                      style: AppTypography.labelSmall.copyWith(
                        color: colors.accentText,
                        fontWeight: AppTypography.semiBold,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Flexible(
                child: ListView.separated(
                  shrinkWrap: true,
                  itemCount: lists.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 8),
                  itemBuilder: (context, index) {
                    final list = lists[index];
                    final isAdded = list.symbols.contains(instrument.symbol);

                    return Material(
                      color: AppColors.transparent,
                      child: InkWell(
                        onTap: () {
                          if (isAdded) {
                            repository.removeStock(
                              watchlistId: list.id,
                              symbol: instrument.symbol,
                            );
                          } else {
                            repository.addStock(
                              watchlistId: list.id,
                              symbol: instrument.symbol,
                            );
                          }
                        },
                        borderRadius: BorderRadius.circular(12),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 12,
                          ),
                          decoration: BoxDecoration(
                            color: isAdded
                                ? colors.accent.withValues(alpha: 0.10)
                                : colors.stockCardBackground,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: isAdded ? colors.accent : colors.border,
                            ),
                          ),
                          child: Row(
                            children: [
                              Expanded(
                                child: Text(
                                  list.name,
                                  style: AppTypography.titleMedium.copyWith(
                                    fontSize: 13.5,
                                    color: isAdded
                                        ? colors.accentText
                                        : colors.textPrimary,
                                  ),
                                ),
                              ),
                              Text(
                                '${list.symbols.length}',
                                style: AppTypography.numericSmall.copyWith(
                                  color: colors.textSecondary,
                                ),
                              ),
                              const SizedBox(width: 10),
                              Icon(
                                isAdded
                                    ? Icons.bookmark_rounded
                                    : Icons.bookmark_add_outlined,
                                size: 20,
                                color: isAdded
                                    ? colors.accentText
                                    : colors.textSecondary,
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
          );
        },
      ),
    );
  }
}

import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:trade_021/core/dependency_injection/injection_container.dart';
import 'package:trade_021/core/instruments/instrument_catalog.dart';
import 'package:trade_021/core/market_data/market_data_repository.dart';
import 'package:trade_021/core/money/money_formatter.dart';
import 'package:trade_021/core/themes/app_colors.dart';
import 'package:trade_021/core/themes/app_typography.dart';
import 'package:trade_021/core/trading/order_ticket_sheet.dart';
import 'package:trade_021/core/trading/trading_repository.dart';
import 'package:trade_021/features/watchlist/domain/entities/watchlist.dart';

import '../bloc/watchlist_bloc.dart';
import '../bloc/watchlist_event.dart';
import '../bloc/watchlist_state.dart';
import '../widgets/add_stocks_sheet.dart';
import '../widgets/manage_watchlists_sheet.dart';
import '../widgets/watchlist_dialogs.dart';
import '../widgets/watchlist_empty_state.dart';
import '../widgets/watchlist_selector.dart';
import '../widgets/watchlist_sort_menu.dart';
import '../widgets/watchlist_stock_row.dart';

enum _WatchlistOverflowAction { create, rename, manage, delete }

/// Watchlist feature screen supporting multiple persisted watchlists, live
/// per-symbol prices from [MarketDataRepository], drag reorder, and trading tickets.
class WatchlistPage extends StatelessWidget {
  const WatchlistPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider<WatchlistBloc>(
      create: (_) => sl<WatchlistBloc>()..add(const WatchlistLoaded()),
      child: const WatchlistView(),
    );
  }
}

class WatchlistView extends StatefulWidget {
  const WatchlistView({super.key});

  @override
  State<WatchlistView> createState() => _WatchlistViewState();
}

class _WatchlistViewState extends State<WatchlistView> {
  final _searchController = TextEditingController();
  bool _isSearching = false;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _toggleSearch(WatchlistBloc bloc) {
    setState(() {
      _isSearching = !_isSearching;
      if (!_isSearching) {
        _searchController.clear();
        bloc.add(const WatchlistSearchChanged(''));
      }
    });
  }

  Future<void> _openCreateDialog(
    BuildContext context,
    WatchlistBloc bloc,
    WatchlistState state,
  ) async {
    final name = await WatchlistNameDialog.show(
      context,
      title: 'Create watchlist',
      submitLabel: 'Create',
      existingWatchlists: state.watchlists,
    );
    if (!mounted || name == null) return;
    bloc.add(WatchlistCreated(name));
  }

  Future<void> _openRenameDialog(
    BuildContext context,
    WatchlistBloc bloc,
    WatchlistState state,
  ) async {
    final selected = state.selectedWatchlist;
    if (selected == null) return;

    final newName = await WatchlistNameDialog.show(
      context,
      title: 'Rename watchlist',
      submitLabel: 'Save',
      initialName: selected.name,
      existingWatchlists: state.watchlists,
      ignoreId: selected.id,
    );
    if (!mounted || newName == null) return;
    bloc.add(WatchlistRenamed(watchlistId: selected.id, newName: newName));
  }

  Future<void> _confirmDelete(
    BuildContext context,
    WatchlistBloc bloc,
    WatchlistState state,
  ) async {
    final selected = state.selectedWatchlist;
    if (selected == null) return;

    final confirmed = await DeleteWatchlistDialog.confirm(
      context,
      watchlistName: selected.name,
    );
    if (!mounted || !confirmed) return;
    bloc.add(WatchlistDeleted(selected.id));
  }

  Future<void> _openWatchlistActionsSheet(
    BuildContext context, {
    required WatchlistBloc bloc,
    required WatchlistState state,
  }) async {
    final hasSelected = state.selectedWatchlist != null;
    final action = await showModalBottomSheet<_WatchlistOverflowAction>(
      context: context,
      useRootNavigator: true,
      backgroundColor: AppColors.transparent,
      builder: (_) => _WatchlistActionsSheet(hasSelectedList: hasSelected),
    );
    if (!context.mounted || action == null) return;

    switch (action) {
      case _WatchlistOverflowAction.create:
        await _openCreateDialog(context, bloc, state);
      case _WatchlistOverflowAction.rename:
        await _openRenameDialog(context, bloc, state);
      case _WatchlistOverflowAction.manage:
        await ManageWatchlistsSheet.show(context, bloc: bloc);
      case _WatchlistOverflowAction.delete:
        await _confirmDelete(context, bloc, state);
    }
  }

  Future<void> _openOrderTicket(BuildContext context, String symbol) async {
    final catalog = sl<InstrumentCatalog>();
    final marketData = sl<MarketDataRepository>();
    final tradingRepository = sl<TradingRepository>();

    final order = await OrderTicketSheet.show(
      context,
      instrument: catalog.getBySymbol(symbol),
      marketData: marketData,
      tradingRepository: tradingRepository,
      initialSide: OrderSide.buy,
    );

    if (!context.mounted || order == null) return;
    final sideLabel = order.side == OrderSide.buy ? 'Bought' : 'Sold';
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            '$sideLabel ${order.quantity} ${order.symbol} @ ${MoneyFormatter.formatPaise(order.executionPricePaise)}',
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final catalog = sl<InstrumentCatalog>();
    final marketData = sl<MarketDataRepository>();

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: isDark ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark,
      child: BlocConsumer<WatchlistBloc, WatchlistState>(
        listenWhen: (prev, curr) =>
            prev.actionMessage != curr.actionMessage ||
            prev.lastRemovedStock != curr.lastRemovedStock,
        listener: (context, state) {
          final bloc = context.read<WatchlistBloc>();
          if (state.actionMessage != null) {
            ScaffoldMessenger.of(context)
              ..hideCurrentSnackBar()
              ..showSnackBar(SnackBar(content: Text(state.actionMessage!)));
            bloc.add(const WatchlistMessageCleared());
          } else if (state.lastRemovedStock != null) {
            final removed = state.lastRemovedStock!;
            ScaffoldMessenger.of(context)
              ..hideCurrentSnackBar()
              ..showSnackBar(
                SnackBar(
                  content: Text('Removed ${removed.symbol} from watchlist'),
                  action: SnackBarAction(
                    label: 'Undo',
                    textColor: colors.accentText,
                    onPressed: () => bloc.add(const WatchlistUndoRemoved()),
                  ),
                ),
              );
          }
        },
        builder: (context, state) {
          final bloc = context.read<WatchlistBloc>();
          final selectedList = state.selectedWatchlist;

          return Scaffold(
            backgroundColor: colors.background,
            body: SafeArea(
              bottom: false,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _WatchlistTopBar(
                    isSearching: _isSearching,
                    searchController: _searchController,
                    hasSelectedList: selectedList != null,
                    onSearchToggle: () => _toggleSearch(bloc),
                    onSearchChanged: (value) =>
                        bloc.add(WatchlistSearchChanged(value)),
                    onMenuTap: () => _openWatchlistActionsSheet(
                      context,
                      bloc: bloc,
                      state: state,
                    ),
                  ),
                  if (state.status == WatchlistLoadStatus.ready &&
                      state.watchlists.isNotEmpty) ...[
                    const SizedBox(height: 6),
                    WatchlistSelector(
                      watchlists: state.watchlists,
                      selectedWatchlistId: selectedList?.id,
                      onSelect: (id) => bloc.add(WatchlistSelected(id)),
                      onCreateTap: () =>
                          _openCreateDialog(context, bloc, state),
                    ),
                  ],
                  if (selectedList != null) ...[
                    const SizedBox(height: 10),
                    _ListControlsBar(
                      stockCount: selectedList.symbols.length,
                      isEditMode: state.isEditMode,
                      sortOption: state.sortOption,
                      onEditToggle: () =>
                          bloc.add(const WatchlistEditModeToggled()),
                      onAddTap: () => AddStocksSheet.show(
                        context,
                        bloc: bloc,
                        catalog: catalog,
                        marketData: marketData,
                      ),
                      onSortSelected: (option) =>
                          bloc.add(WatchlistSortChanged(option)),
                    ),
                    if (state.isEditMode && !state.isCustomOrder)
                      Padding(
                        padding: const EdgeInsets.fromLTRB(16, 6, 16, 0),
                        child: Text(
                          'Switch to Custom order to rearrange stocks',
                          style: AppTypography.bodySmall.copyWith(
                            fontSize: 11,
                            color: colors.accentText,
                          ),
                        ),
                      ),
                  ],
                  if (state.displayedSymbols.isNotEmpty) ...[
                    const SizedBox(height: 10),
                    _ColumnLabelsRow(
                      stockCount: selectedList!.symbols.length,
                      isEditMode: state.isEditMode,
                    ),
                    const SizedBox(height: 6),
                  ],
                  Expanded(
                    child: _buildBody(
                      context: context,
                      bloc: bloc,
                      state: state,
                      catalog: catalog,
                      marketData: marketData,
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildBody({
    required BuildContext context,
    required WatchlistBloc bloc,
    required WatchlistState state,
    required InstrumentCatalog catalog,
    required MarketDataRepository marketData,
  }) {
    final colors = context.colors;

    if (state.status == WatchlistLoadStatus.loading) {
      return Center(child: CircularProgressIndicator(color: colors.accent));
    }

    if (state.status == WatchlistLoadStatus.error) {
      return WatchlistEmptyState(
        icon: Icons.error_outline_rounded,
        title: 'Unable to load watchlists',
        body: state.errorMessage ?? 'Please retry or restore default lists.',
        primaryLabel: 'Retry',
        onPrimaryTap: () => bloc.add(const WatchlistLoaded()),
        secondaryLabel: 'Reset to defaults',
        onSecondaryTap: () => bloc.add(const WatchlistResetRequested()),
      );
    }

    final selectedList = state.selectedWatchlist;
    if (selectedList == null) {
      return WatchlistEmptyState(
        icon: Icons.bookmark_add_outlined,
        title: 'Create your first watchlist',
        body: 'Organise the stocks you want to follow.',
        primaryLabel: 'Create watchlist',
        onPrimaryTap: () => _openCreateDialog(context, bloc, state),
      );
    }

    if (selectedList.symbols.isEmpty) {
      return WatchlistEmptyState(
        icon: Icons.playlist_add_rounded,
        title: 'No stocks yet',
        body: 'Add stocks to follow their live prices here.',
        primaryLabel: 'Add stocks',
        onPrimaryTap: () => AddStocksSheet.show(
          context,
          bloc: bloc,
          catalog: catalog,
          marketData: marketData,
        ),
      );
    }

    if (state.displayedSymbols.isEmpty) {
      return WatchlistEmptyState(
        icon: Icons.search_off_rounded,
        title: 'No stocks found',
        body: 'No stocks match "${state.searchQuery}" in ${selectedList.name}.',
        primaryLabel: 'Clear search',
        onPrimaryTap: () {
          _searchController.clear();
          bloc.add(const WatchlistSearchChanged(''));
        },
      );
    }

    if (state.canDragReorder) {
      return ReorderableListView.builder(
        buildDefaultDragHandles: false,
        padding: const EdgeInsets.fromLTRB(16, 2, 16, 110),
        itemCount: state.displayedSymbols.length,
        onReorderItem: (oldIndex, newIndex) => bloc.add(
          WatchlistStocksReordered(
            watchlistId: selectedList.id,
            oldIndex: oldIndex,
            newIndex: newIndex,
          ),
        ),
        itemBuilder: (context, index) {
          final symbol = state.displayedSymbols[index];
          final instrument = catalog.getBySymbol(symbol);
          return Padding(
            key: ValueKey(symbol),
            padding: const EdgeInsets.only(bottom: 8),
            child: WatchlistStockRow(
              instrument: instrument,
              marketData: marketData,
              listIndex: index,
              isEditMode: true,
              canDragReorder: true,
              onTap: () {},
              onRemove: () => bloc.add(
                WatchlistStockRemoved(
                  watchlistId: selectedList.id,
                  symbol: symbol,
                ),
              ),
            ),
          );
        },
      );
    }

    return ListView.separated(
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      padding: const EdgeInsets.fromLTRB(16, 2, 16, 110),
      itemCount: state.displayedSymbols.length,
      separatorBuilder: (_, _) => const SizedBox(height: 8),
      itemBuilder: (context, index) {
        final symbol = state.displayedSymbols[index];
        final instrument = catalog.getBySymbol(symbol);
        return WatchlistStockRow(
          key: ValueKey(symbol),
          instrument: instrument,
          marketData: marketData,
          listIndex: index,
          isEditMode: state.isEditMode,
          canDragReorder: false,
          onTap: () => _openOrderTicket(context, symbol),
          onRemove: () => bloc.add(
            WatchlistStockRemoved(watchlistId: selectedList.id, symbol: symbol),
          ),
        );
      },
    );
  }
}

class _WatchlistTopBar extends StatelessWidget {
  final bool isSearching;
  final TextEditingController searchController;
  final bool hasSelectedList;
  final VoidCallback onSearchToggle;
  final ValueChanged<String> onSearchChanged;
  final VoidCallback onMenuTap;

  const _WatchlistTopBar({
    required this.isSearching,
    required this.searchController,
    required this.hasSelectedList,
    required this.onSearchToggle,
    required this.onSearchChanged,
    required this.onMenuTap,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    if (isSearching) {
      return Padding(
        padding: const EdgeInsets.fromLTRB(16, 10, 16, 6),
        child: SizedBox(
          height: 42,
          child: TextField(
            controller: searchController,
            autofocus: true,
            onChanged: onSearchChanged,
            textInputAction: TextInputAction.search,
            style: AppTypography.bodyMedium.copyWith(color: colors.textPrimary),
            decoration: InputDecoration(
              hintText: 'Filter watchlist stocks...',
              prefixIcon: const Icon(Icons.search_rounded, size: 19),
              suffixIcon: IconButton(
                onPressed: onSearchToggle,
                tooltip: 'Close search',
                icon: const Icon(Icons.close_rounded, size: 18),
              ),
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 14,
                vertical: 8,
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(22),
                borderSide: BorderSide(color: colors.inputBorder),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(22),
                borderSide: BorderSide(color: colors.inputBorder),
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
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 10, 8, 0),
      child: SizedBox(
        height: 42,
        child: Row(
          children: [
            Text(
              'Watchlist',
              style: context.textStyles.headlineMedium?.copyWith(fontSize: 20),
            ),
            const Spacer(),
            if (hasSelectedList)
              IconButton(
                onPressed: onSearchToggle,
                tooltip: 'Search watchlist',
                icon: Icon(
                  Icons.search_rounded,
                  size: 22,
                  color: colors.textPrimary,
                ),
              ),
            IconButton(
              onPressed: onMenuTap,
              tooltip: 'Manage watchlists',
              icon: Icon(
                Icons.more_vert_rounded,
                size: 22,
                color: colors.textPrimary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _WatchlistActionsSheet extends StatelessWidget {
  final bool hasSelectedList;

  const _WatchlistActionsSheet({required this.hasSelectedList});

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Container(
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 28),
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
            'Watchlist options',
            style: context.textStyles.headlineMedium?.copyWith(fontSize: 18),
          ),
          const SizedBox(height: 12),
          _ActionSheetTile(
            icon: Icons.add_rounded,
            label: 'Create new watchlist',
            color: colors.accentText,
            onTap: () =>
                Navigator.of(context).pop(_WatchlistOverflowAction.create),
          ),
          if (hasSelectedList) ...[
            const SizedBox(height: 8),
            _ActionSheetTile(
              icon: Icons.edit_outlined,
              label: 'Rename watchlist',
              color: colors.textPrimary,
              onTap: () =>
                  Navigator.of(context).pop(_WatchlistOverflowAction.rename),
            ),
          ],
          const SizedBox(height: 8),
          _ActionSheetTile(
            icon: Icons.tune_rounded,
            label: 'Manage watchlists',
            color: colors.textPrimary,
            onTap: () =>
                Navigator.of(context).pop(_WatchlistOverflowAction.manage),
          ),
          if (hasSelectedList) ...[
            const SizedBox(height: 8),
            _ActionSheetTile(
              icon: Icons.delete_outline_rounded,
              label: 'Delete watchlist',
              color: colors.negative,
              onTap: () =>
                  Navigator.of(context).pop(_WatchlistOverflowAction.delete),
            ),
          ],
        ],
      ),
    );
  }
}

class _ActionSheetTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  const _ActionSheetTile({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Material(
      color: AppColors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
          decoration: BoxDecoration(
            color: colors.stockCardBackground,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: colors.border),
          ),
          child: Row(
            children: [
              Icon(icon, size: 20, color: color),
              const SizedBox(width: 12),
              Text(
                label,
                style: AppTypography.bodyMedium.copyWith(
                  fontSize: 13.5,
                  color: color,
                  fontWeight: AppTypography.medium,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ListControlsBar extends StatelessWidget {
  final int stockCount;
  final bool isEditMode;
  final WatchlistSortOption sortOption;
  final VoidCallback onEditToggle;
  final VoidCallback onAddTap;
  final ValueChanged<WatchlistSortOption> onSortSelected;

  const _ListControlsBar({
    required this.stockCount,
    required this.isEditMode,
    required this.sortOption,
    required this.onEditToggle,
    required this.onAddTap,
    required this.onSortSelected,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: [
          if (stockCount > 0) ...[
            SizedBox(
              width: 72,
              height: 30,
              child: Material(
                color: AppColors.transparent,
                child: InkWell(
                  onTap: onEditToggle,
                  borderRadius: BorderRadius.circular(8),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                    decoration: BoxDecoration(
                      color: isEditMode
                          ? colors.accent.withValues(alpha: 0.14)
                          : colors.surface,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: isEditMode ? colors.accent : colors.border,
                        width: 1,
                      ),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          isEditMode
                              ? Icons.check_rounded
                              : Icons.edit_outlined,
                          size: 14,
                          color: isEditMode
                              ? colors.accentText
                              : colors.textSecondary,
                        ),
                        const SizedBox(width: 5),
                        Text(
                          isEditMode ? 'Done' : 'Edit',
                          style: AppTypography.labelSmall.copyWith(
                            fontSize: 11.5,
                            color: isEditMode
                                ? colors.accentText
                                : colors.textPrimary,
                            fontWeight: AppTypography.semiBold,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 8),
            Tooltip(
              message: 'Add stocks',
              child: SizedBox(
                width: 34,
                height: 30,
                child: Material(
                  color: AppColors.transparent,
                  child: InkWell(
                    onTap: onAddTap,
                    borderRadius: BorderRadius.circular(8),
                    child: Container(
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: colors.surface,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: colors.border, width: 1),
                      ),
                      child: Icon(
                        Icons.add_rounded,
                        size: 17,
                        color: colors.accentText,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ] else
            const SizedBox(width: 114, height: 30),
          const Spacer(),
          WatchlistSortMenu(
            selectedOption: sortOption,
            onSelected: onSortSelected,
          ),
        ],
      ),
    );
  }
}

class _ColumnLabelsRow extends StatelessWidget {
  final int stockCount;
  final bool isEditMode;

  const _ColumnLabelsRow({required this.stockCount, required this.isEditMode});

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final labelStyle = AppTypography.bodySmall.copyWith(
      fontSize: 10.5,
      color: colors.textDisabled,
      fontWeight: AppTypography.semiBold,
      letterSpacing: 0.6,
    );

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 28),
      child: Row(
        children: [
          if (isEditMode) const SizedBox(width: 30),
          Expanded(
            flex: 5,
            child: Text('STOCKS ($stockCount)', style: labelStyle),
          ),
          const SizedBox(width: 8),
          Expanded(
            flex: 5,
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    'LTP',
                    textAlign: TextAlign.right,
                    style: labelStyle,
                  ),
                ),
                const SizedBox(width: 10),
                Text('CHANGE', textAlign: TextAlign.right, style: labelStyle),
              ],
            ),
          ),
          if (isEditMode) const SizedBox(width: 38),
        ],
      ),
    );
  }
}

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:trade_021/core/instruments/instrument_catalog.dart';
import 'package:trade_021/core/market_data/market_data_repository.dart';
import 'package:trade_021/core/themes/app_colors.dart';
import 'package:trade_021/core/themes/app_typography.dart';
import 'package:trade_021/features/home/presentation/widgets/stock_price_row.dart';
import 'package:trade_021/features/watchlist/presentation/bloc/watchlist_bloc.dart';
import 'package:trade_021/features/watchlist/presentation/bloc/watchlist_event.dart';
import 'package:trade_021/features/watchlist/presentation/bloc/watchlist_state.dart';

/// Bottom-sheet picker displaying all 10 supported [InstrumentCatalog] stocks
/// using the same card layout and bookmark toggle button as the Home screen.
class AddStocksSheet extends StatefulWidget {
  final InstrumentCatalog catalog;
  final MarketDataRepository marketData;

  const AddStocksSheet({
    super.key,
    required this.catalog,
    required this.marketData,
  });

  static Future<void> show(
    BuildContext context, {
    required WatchlistBloc bloc,
    required InstrumentCatalog catalog,
    required MarketDataRepository marketData,
  }) {
    return showModalBottomSheet<void>(
      context: context,
      useRootNavigator: true,
      isScrollControlled: true,
      backgroundColor: AppColors.transparent,
      builder: (_) => BlocProvider<WatchlistBloc>.value(
        value: bloc,
        child: AddStocksSheet(catalog: catalog, marketData: marketData),
      ),
    );
  }

  @override
  State<AddStocksSheet> createState() => _AddStocksSheetState();
}

class _AddStocksSheetState extends State<AddStocksSheet> {
  final _searchController = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _toggleStock(
    BuildContext context, {
    required String watchlistId,
    required String symbol,
    required bool isAdded,
  }) {
    final bloc = context.read<WatchlistBloc>();
    if (isAdded) {
      bloc.add(
        WatchlistStockRemoved(watchlistId: watchlistId, symbol: symbol),
      );
    } else {
      bloc.add(
        WatchlistStockAdded(watchlistId: watchlistId, symbol: symbol),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;
    final sheetHeight = MediaQuery.sizeOf(context).height * 0.80;

    return Container(
      height: sheetHeight,
      padding: EdgeInsets.only(bottom: bottomInset),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        border: Border(top: BorderSide(color: colors.border, width: 1)),
      ),
      child: BlocBuilder<WatchlistBloc, WatchlistState>(
        builder: (context, state) {
          final selectedList = state.selectedWatchlist;
          if (selectedList == null) return const SizedBox.shrink();

          final allInstruments = widget.catalog.all;
          final currentSymbols = selectedList.symbols.toSet();
          final allAdded = currentSymbols.length >= allInstruments.length;

          final normalized = _query.trim().toLowerCase();
          final filtered = allInstruments.where((inst) {
            if (normalized.isEmpty) return true;
            return inst.symbol.toLowerCase().contains(normalized) ||
                inst.displayName.toLowerCase().contains(normalized) ||
                inst.homePrimaryTitle.toLowerCase().contains(normalized);
          }).toList(growable: false);

          return Column(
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
                padding: const EdgeInsets.fromLTRB(20, 14, 12, 8),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Add stocks',
                            style: context.textStyles.headlineMedium
                                ?.copyWith(fontSize: 18),
                          ),
                          Text(
                            selectedList.name,
                            style: context.textStyles.bodySmall?.copyWith(
                              fontSize: 12,
                              color: colors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    TextButton(
                      onPressed: () => Navigator.of(context).pop(),
                      child: Text(
                        'Done',
                        style: AppTypography.labelMedium.copyWith(
                          color: colors.accentText,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: TextField(
                  controller: _searchController,
                  onChanged: (value) => setState(() => _query = value),
                  textInputAction: TextInputAction.search,
                  style: context.textStyles.bodyMedium?.copyWith(
                    color: colors.textPrimary,
                  ),
                  decoration: InputDecoration(
                    hintText: 'Search by symbol or company...',
                    prefixIcon: const Icon(Icons.search_rounded, size: 20),
                    suffixIcon: _query.isNotEmpty
                        ? IconButton(
                            onPressed: () {
                              _searchController.clear();
                              setState(() => _query = '');
                            },
                            icon: const Icon(Icons.close_rounded, size: 18),
                          )
                        : null,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 12,
                    ),
                  ),
                ),
              ),
              if (allAdded)
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: colors.accent.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: colors.accent.withValues(alpha: 0.35),
                      ),
                    ),
                    child: Text(
                      'All available stocks are already in this watchlist.',
                      style: AppTypography.bodySmall.copyWith(
                        color: colors.accentText,
                        fontWeight: AppTypography.medium,
                      ),
                    ),
                  ),
                ),
              const SizedBox(height: 10),
              Expanded(
                child: filtered.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              'No stocks found',
                              style: context.textStyles.titleMedium,
                            ),
                            const SizedBox(height: 8),
                            TextButton(
                              onPressed: () {
                                _searchController.clear();
                                setState(() => _query = '');
                              },
                              child: Text(
                                'Clear search',
                                style: AppTypography.labelMedium.copyWith(
                                  color: colors.accentText,
                                ),
                              ),
                            ),
                          ],
                        ),
                      )
                    : ListView.separated(
                        padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                        itemCount: filtered.length,
                        separatorBuilder: (_, _) => const SizedBox(height: 8),
                        itemBuilder: (context, index) {
                          final inst = filtered[index];
                          final isAdded = currentSymbols.contains(inst.symbol);
                          return StockPriceRow(
                            key: ValueKey('picker-${inst.symbol}'),
                            instrument: inst,
                            marketData: widget.marketData,
                            isBookmarked: isAdded,
                            onBookmarkTap: () => _toggleStock(
                              context,
                              watchlistId: selectedList.id,
                              symbol: inst.symbol,
                              isAdded: isAdded,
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

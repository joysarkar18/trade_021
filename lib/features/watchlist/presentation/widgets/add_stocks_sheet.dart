import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:trade_021/core/instruments/instrument_catalog.dart';
import 'package:trade_021/core/instruments/instrument_definition.dart';
import 'package:trade_021/core/market_data/market_data_repository.dart';
import 'package:trade_021/core/market_data/stock_quote.dart';
import 'package:trade_021/core/money/money_formatter.dart';
import 'package:trade_021/core/themes/app_colors.dart';
import 'package:trade_021/core/themes/app_typography.dart';
import 'package:trade_021/features/watchlist/presentation/bloc/watchlist_bloc.dart';
import 'package:trade_021/features/watchlist/presentation/bloc/watchlist_event.dart';
import 'package:trade_021/features/watchlist/presentation/bloc/watchlist_state.dart';

/// Bottom-sheet picker displaying all 10 supported [InstrumentCatalog] stocks
/// with live quotes and Add / Added states for the currently selected watchlist.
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
                inst.displayName.toLowerCase().contains(normalized);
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
                padding: const EdgeInsets.symmetric(horizontal: 20),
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
                  padding: const EdgeInsets.fromLTRB(20, 10, 20, 0),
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
                        padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
                        itemCount: filtered.length,
                        separatorBuilder: (_, _) => const SizedBox(height: 8),
                        itemBuilder: (context, index) {
                          final inst = filtered[index];
                          final isAdded = currentSymbols.contains(inst.symbol);
                          return _PickerStockRow(
                            key: ValueKey('picker-${inst.symbol}'),
                            instrument: inst,
                            marketData: widget.marketData,
                            isAdded: isAdded,
                            onAdd: () => context.read<WatchlistBloc>().add(
                                  WatchlistStockAdded(
                                    watchlistId: selectedList.id,
                                    symbol: inst.symbol,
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

class _PickerStockRow extends StatelessWidget {
  final InstrumentDefinition instrument;
  final MarketDataRepository marketData;
  final bool isAdded;
  final VoidCallback onAdd;

  const _PickerStockRow({
    super.key,
    required this.instrument,
    required this.marketData,
    required this.isAdded,
    required this.onAdd,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: colors.stockCardBackground,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: colors.border),
      ),
      child: Row(
        children: [
          Expanded(
            flex: 5,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  instrument.symbol,
                  style: AppTypography.titleMedium.copyWith(
                    fontSize: 13.5,
                    color: colors.textPrimary,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  instrument.displayName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.bodySmall.copyWith(
                    fontSize: 11,
                    color: colors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            flex: 4,
            child: ValueListenableBuilder<StockQuote>(
              valueListenable: marketData.quoteFor(instrument.symbol),
              builder: (context, quote, _) {
                final changePaise = quote.changePaise;
                final changeColor = changePaise > 0
                    ? colors.positive
                    : changePaise < 0
                        ? colors.negative
                        : colors.textSecondary;

                return Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      MoneyFormatter.formatPaise(quote.lastPricePaise),
                      style: AppTypography.numericMedium.copyWith(
                        fontSize: 13,
                        color: colors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${MoneyFormatter.formatSignedPaise(changePaise)} (${MoneyFormatter.formatSignedPercent(quote.changePercent)})',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.numericSmall.copyWith(
                        fontSize: 10.5,
                        color: changeColor,
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
          const SizedBox(width: 10),
          isAdded
              ? Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: colors.surface,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: colors.border),
                  ),
                  child: Text(
                    'Added',
                    style: AppTypography.labelSmall.copyWith(
                      fontSize: 11.5,
                      color: colors.textDisabled,
                    ),
                  ),
                )
              : OutlinedButton(
                  onPressed: onAdd,
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size(64, 32),
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    backgroundColor: colors.accent.withValues(alpha: 0.14),
                    side: BorderSide(color: colors.accent),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(18),
                    ),
                  ),
                  child: Text(
                    'Add',
                    style: AppTypography.labelSmall.copyWith(
                      fontSize: 11.5,
                      color: colors.accentText,
                      fontWeight: AppTypography.semiBold,
                    ),
                  ),
                ),
        ],
      ),
    );
  }
}

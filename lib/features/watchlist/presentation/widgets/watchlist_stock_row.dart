import 'package:material_ui/material_ui.dart';
import 'package:trade_021/core/instruments/instrument_definition.dart';
import 'package:trade_021/core/market_data/market_data_repository.dart';
import 'package:trade_021/core/market_data/stock_quote.dart';
import 'package:trade_021/core/money/money_formatter.dart';
import 'package:trade_021/core/themes/app_colors.dart';
import 'package:trade_021/core/themes/app_typography.dart';
import 'package:trade_021/shared/widgets/price_flash_container.dart';
import 'package:trade_021/shared/widgets/stock_logo.dart';

/// Per-symbol Watchlist row subscribing solely to [MarketDataRepository.quoteFor]
/// for [instrument.symbol], keeping static identity outside the quote builder.
class WatchlistStockRow extends StatelessWidget {
  final InstrumentDefinition instrument;
  final MarketDataRepository marketData;
  final int listIndex;
  final bool isEditMode;
  final bool canDragReorder;
  final VoidCallback onTap;
  final VoidCallback onRemove;

  const WatchlistStockRow({
    super.key,
    required this.instrument,
    required this.marketData,
    required this.listIndex,
    required this.isEditMode,
    required this.canDragReorder,
    required this.onTap,
    required this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    final staticIdentity = Row(
      children: [
        StockLogo(instrument: instrument, size: 34, borderRadius: 9),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                instrument.symbol,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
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
      ],
    );

    return Material(
      color: AppColors.transparent,
      child: InkWell(
        onTap: isEditMode ? null : onTap,
        borderRadius: BorderRadius.circular(14),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
          decoration: BoxDecoration(
            color: colors.stockCardBackground,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: colors.border, width: 1),
          ),
          child: Row(
            children: [
              if (isEditMode) ...[
                if (canDragReorder)
                  ReorderableDragStartListener(
                    index: listIndex,
                    child: Padding(
                      padding: const EdgeInsets.only(right: 10),
                      child: Icon(
                        Icons.drag_handle_rounded,
                        size: 20,
                        color: colors.textSecondary,
                      ),
                    ),
                  )
                else
                  Padding(
                    padding: const EdgeInsets.only(right: 10),
                    child: Icon(
                      Icons.drag_handle_rounded,
                      size: 20,
                      color: colors.textDisabled.withValues(alpha: 0.45),
                    ),
                  ),
              ],
              Expanded(
                flex: 5,
                child: staticIdentity,
              ),
              const SizedBox(width: 8),
              Expanded(
                flex: 5,
                child: ValueListenableBuilder<StockQuote>(
                  valueListenable: marketData.quoteFor(instrument.symbol),
                  builder: (context, quote, _) {
                    return _LiveWatchlistPriceArea(quote: quote);
                  },
                ),
              ),
              if (isEditMode) ...[
                const SizedBox(width: 8),
                IconButton(
                  onPressed: onRemove,
                  tooltip: 'Remove ${instrument.symbol}',
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(
                    minWidth: 30,
                    minHeight: 30,
                  ),
                  icon: Icon(
                    Icons.close_rounded,
                    size: 18,
                    color: colors.negative,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _LiveWatchlistPriceArea extends StatelessWidget {
  final StockQuote quote;

  const _LiveWatchlistPriceArea({required this.quote});

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final changePaise = quote.changePaise;
    final changeColor = changePaise > 0
        ? colors.positive
        : changePaise < 0
            ? colors.negative
            : colors.textSecondary;

    return Row(
      children: [
        Expanded(
          child: Align(
            alignment: Alignment.centerRight,
            child: PriceFlashContainer(
              pricePaise: quote.lastPricePaise,
              child: Text(
                MoneyFormatter.formatPaise(quote.lastPricePaise),
                textAlign: TextAlign.right,
                style: AppTypography.numericMedium.copyWith(
                  fontSize: 13.5,
                  color: colors.textPrimary,
                ),
              ),
            ),
          ),
        ),
        const SizedBox(width: 10),
        Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              MoneyFormatter.formatSignedPaise(changePaise),
              style: AppTypography.numericSmall.copyWith(
                fontSize: 11.5,
                color: changeColor,
                fontWeight: AppTypography.semiBold,
              ),
            ),
            const SizedBox(height: 1),
            Text(
              MoneyFormatter.formatSignedPercent(quote.changePercent),
              style: AppTypography.numericSmall.copyWith(
                fontSize: 10.5,
                color: changeColor,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

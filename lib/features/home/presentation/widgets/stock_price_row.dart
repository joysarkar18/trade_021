import 'package:material_ui/material_ui.dart';
import 'package:trade_021/core/instruments/instrument_definition.dart';
import 'package:trade_021/core/market_data/market_data_repository.dart';
import 'package:trade_021/core/market_data/stock_quote.dart';
import 'package:trade_021/core/money/money_formatter.dart';
import 'package:trade_021/core/themes/app_colors.dart';
import 'package:trade_021/core/themes/app_typography.dart';
import 'package:trade_021/shared/widgets/price_flash_container.dart';
import 'package:trade_021/shared/widgets/stock_logo.dart';

import 'stock_sparkline.dart';

/// Reusable per-symbol stock row subscribing exclusively to its symbol's
/// [ValueNotifier<StockQuote>] so unrelated rows do not rebuild on price ticks.
class StockPriceRow extends StatelessWidget {
  final InstrumentDefinition instrument;
  final MarketDataRepository marketData;
  final bool isBookmarked;
  final VoidCallback? onBookmarkTap;
  final VoidCallback? onTap;

  const StockPriceRow({
    super.key,
    required this.instrument,
    required this.marketData,
    this.isBookmarked = false,
    this.onBookmarkTap,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    final staticLeading = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        StockLogo(instrument: instrument, size: 38),
        const SizedBox(width: 10),
        SizedBox(
          width: 88,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                instrument.homePrimaryTitle,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTypography.titleMedium.copyWith(
                  fontSize: 13.5,
                  color: colors.textPrimary,
                ),
              ),
              if (instrument.homeSubtitle != null) ...[
                const SizedBox(height: 2),
                Text(
                  instrument.homeSubtitle!,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.bodySmall.copyWith(
                    fontSize: 10,
                    height: 1.2,
                    color: colors.textSecondary,
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );

    final rowCard = Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
      decoration: BoxDecoration(
        color: colors.stockCardBackground,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: colors.border, width: 1),
      ),
      child: Row(
        children: [
          staticLeading,
          const SizedBox(width: 6),
          Expanded(
            child: ValueListenableBuilder<StockQuote>(
              valueListenable: marketData.quoteFor(instrument.symbol),
              builder: (context, quote, _) {
                return _LiveQuoteMetrics(quote: quote);
              },
            ),
          ),
          const SizedBox(width: 8),
          _WatchlistIconButton(
            isBookmarked: isBookmarked,
            onTap: onBookmarkTap,
          ),
        ],
      ),
    );

    if (onTap == null) return rowCard;

    return Material(
      color: AppColors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(15),
        child: rowCard,
      ),
    );
  }
}

class _LiveQuoteMetrics extends StatelessWidget {
  final StockQuote quote;

  const _LiveQuoteMetrics({required this.quote});

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final isPositive = quote.changePaise >= 0;
    final trendColor = isPositive ? colors.positive : colors.negative;

    return Row(
      children: [
        Expanded(
          child: Center(
            child: StockSparkline(
              pricesPaise: quote.recentPricesPaise,
              color: trendColor,
              width: 50,
              height: 22,
            ),
          ),
        ),
        const SizedBox(width: 6),
        Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          mainAxisSize: MainAxisSize.min,
          children: [
            PriceFlashContainer(
              pricePaise: quote.lastPricePaise,
              child: Text(
                MoneyFormatter.formatPaise(quote.lastPricePaise),
                style: AppTypography.numericMedium.copyWith(
                  color: colors.textPrimary,
                ),
              ),
            ),
            const SizedBox(height: 2),
            Text(
              MoneyFormatter.formatSignedPercent(quote.changePercent),
              style: AppTypography.numericSmall.copyWith(color: trendColor),
            ),
          ],
        ),
      ],
    );
  }
}

class _WatchlistIconButton extends StatelessWidget {
  final bool isBookmarked;
  final VoidCallback? onTap;

  const _WatchlistIconButton({required this.isBookmarked, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Tooltip(
      message: isBookmarked ? 'Added to watchlist' : 'Add to watchlist',
      child: Material(
        color: AppColors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(10),
          child: Container(
            width: 34,
            height: 34,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: isBookmarked
                  ? colors.accent.withValues(alpha: 0.14)
                  : colors.surface,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                color: isBookmarked ? colors.accent : colors.border,
                width: 1,
              ),
            ),
            child: Icon(
              isBookmarked
                  ? Icons.bookmark_rounded
                  : Icons.bookmark_add_outlined,
              size: 18,
              color: colors.accentText,
            ),
          ),
        ),
      ),
    );
  }
}

import 'package:material_ui/material_ui.dart';
import 'package:trade_021/core/instruments/instrument_definition.dart';
import 'package:trade_021/core/market_data/market_data_repository.dart';
import 'package:trade_021/core/market_data/stock_quote.dart';
import 'package:trade_021/core/money/money_formatter.dart';
import 'package:trade_021/core/themes/app_colors.dart';
import 'package:trade_021/core/themes/app_typography.dart';
import 'package:trade_021/core/trading/trading_repository.dart';
import 'package:trade_021/features/portfolio/domain/services/portfolio_calculator.dart';
import 'package:trade_021/shared/widgets/price_flash_container.dart';
import 'package:trade_021/shared/widgets/stock_logo.dart';

/// Per-holding row subscribing exclusively to `marketData.maybeQuoteFor(symbol)`
/// so LTP, Current Value, and P&L update in place without rebuilding sibling rows.
class HoldingRow extends StatelessWidget {
  final HoldingPosition holding;
  final InstrumentDefinition? instrument;
  final MarketDataRepository marketData;
  final VoidCallback onTap;

  const HoldingRow({
    super.key,
    required this.holding,
    required this.instrument,
    required this.marketData,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final quoteListenable = marketData.maybeQuoteFor(holding.symbol);

    final leading = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        _buildLogo(colors),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Flexible(
                    child: Text(
                      holding.symbol,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.titleMedium.copyWith(
                        fontSize: 14,
                        color: colors.textPrimary,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 1),
              Text(
                instrument?.displayName ?? holding.symbol,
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
        onTap: onTap,
        borderRadius: BorderRadius.circular(15),
        child: Container(
          constraints: const BoxConstraints(minHeight: 74),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
          decoration: BoxDecoration(
            color: colors.stockCardBackground,
            borderRadius: BorderRadius.circular(15),
            border: Border.all(color: colors.border),
          ),
          child: quoteListenable == null
              ? _buildMetricsContent(
                  context,
                  leading: leading,
                  ltpPaise: holding.averageCostPaise,
                  hasLiveQuote: false,
                )
              : ValueListenableBuilder<StockQuote>(
                  valueListenable: quoteListenable,
                  builder: (context, quote, _) {
                    return _buildMetricsContent(
                      context,
                      leading: leading,
                      ltpPaise: quote.lastPricePaise,
                      hasLiveQuote: true,
                    );
                  },
                ),
        ),
      ),
    );
  }

  Widget _buildLogo(AppThemeColors colors) {
    final inst = instrument;
    if (inst != null) {
      return StockLogo(instrument: inst, size: 36);
    }
    final shortLabel = holding.symbol.length >= 2
        ? holding.symbol.substring(0, 2)
        : holding.symbol;
    return Container(
      width: 36,
      height: 36,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: colors.border),
      ),
      child: Text(
        shortLabel,
        style: AppTypography.labelSmall.copyWith(
          color: colors.accentText,
          fontWeight: AppTypography.bold,
        ),
      ),
    );
  }

  Widget _buildMetricsContent(
    BuildContext context, {
    required Widget leading,
    required int ltpPaise,
    required bool hasLiveQuote,
  }) {
    final colors = context.colors;
    final view = PortfolioCalculator.computeHolding(
      holding: holding,
      ltpPaise: ltpPaise,
      hasLiveQuote: hasLiveQuote,
    );
    final isProfit = view.pnlPaise >= 0;
    final pnlColor = isProfit ? colors.positive : colors.negative;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Expanded(child: leading),
            const SizedBox(width: 8),
            PriceFlashContainer(
              pricePaise: ltpPaise,
              child: Text(
                MoneyFormatter.formatPaise(view.currentValuePaise),
                style: AppTypography.numericMedium.copyWith(
                  fontSize: 13.5,
                  color: colors.textPrimary,
                ),
              ),
            ),
            const SizedBox(width: 2),
            Icon(
              Icons.chevron_right_rounded,
              size: 18,
              color: colors.textSecondary,
            ),
          ],
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: Text(
                hasLiveQuote
                    ? 'Qty ${view.quantity} · Avg. ${MoneyFormatter.formatPaise(view.averageCostPaise)} · LTP ${MoneyFormatter.formatPaise(view.ltpPaise)}'
                    : 'Qty ${view.quantity} · Avg. ${MoneyFormatter.formatPaise(view.averageCostPaise)} · Waiting for prices',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTypography.numericSmall.copyWith(
                  fontSize: 11,
                  color: colors.textSecondary,
                ),
              ),
            ),
            const SizedBox(width: 8),
            Text(
              '${MoneyFormatter.formatSignedPaise(view.pnlPaise)} (${MoneyFormatter.formatBasisPoints(view.pnlBasisPoints)})',
              style: AppTypography.numericSmall.copyWith(
                fontSize: 11,
                fontWeight: AppTypography.semiBold,
                color: pnlColor,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

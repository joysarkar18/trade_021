import 'dart:math' as math;

import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:trade_021/core/market_data/stock_quote.dart';
import 'package:trade_021/core/money/money_formatter.dart';
import 'package:trade_021/core/themes/app_colors.dart';
import 'package:trade_021/core/themes/app_typography.dart';
import 'package:trade_021/core/trading/trading_repository.dart';
import 'package:trade_021/features/stock_detail/domain/entities/stock_candle.dart';

/// Displays concise OHLC breakdown for either the scrubbed or latest candle.
class CandleOhlcStrip extends StatelessWidget {
  final StockCandle? candle;
  final ChartTimeframe timeframe;
  final bool isScrubbing;

  const CandleOhlcStrip({
    super.key,
    required this.candle,
    required this.timeframe,
    required this.isScrubbing,
  });

  String _formatTimestamp(DateTime dt) {
    final pattern = switch (timeframe) {
      ChartTimeframe.oneDay => 'HH:mm',
      ChartTimeframe.oneWeek => 'd MMM HH:mm',
      ChartTimeframe.oneMonth => 'd MMM',
      ChartTimeframe.threeMonths => 'd MMM',
      ChartTimeframe.oneYear => 'MMM yyyy',
    };
    return DateFormat(pattern).format(dt.toLocal());
  }

  @override
  Widget build(BuildContext context) {
    final c = candle;
    if (c == null) return const SizedBox.shrink();

    final colors = context.colors;
    final trendColor = c.isBullish ? colors.positive : colors.negative;

    return Row(
      children: [
        Expanded(
          child: Wrap(
            spacing: 10,
            runSpacing: 4,
            children: [
              _OhlcChip(
                label: 'O',
                value: MoneyFormatter.formatPaise(c.openPaise),
                valueColor: trendColor,
              ),
              _OhlcChip(
                label: 'H',
                value: MoneyFormatter.formatPaise(c.highPaise),
                valueColor: trendColor,
              ),
              _OhlcChip(
                label: 'L',
                value: MoneyFormatter.formatPaise(c.lowPaise),
                valueColor: trendColor,
              ),
              _OhlcChip(
                label: 'C',
                value: MoneyFormatter.formatPaise(c.closePaise),
                valueColor: trendColor,
              ),
            ],
          ),
        ),
        if (isScrubbing)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
            decoration: BoxDecoration(
              color: colors.accent.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(6),
            ),
            child: Text(
              _formatTimestamp(c.timestamp),
              style: AppTypography.numericSmall.copyWith(
                fontSize: 10,
                color: colors.accentText,
              ),
            ),
          ),
      ],
    );
  }
}

class _OhlcChip extends StatelessWidget {
  final String label;
  final String value;
  final Color valueColor;

  const _OhlcChip({
    required this.label,
    required this.value,
    required this.valueColor,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return RichText(
      text: TextSpan(
        children: [
          TextSpan(
            text: '$label ',
            style: AppTypography.numericSmall.copyWith(
              fontSize: 10.5,
              color: colors.textSecondary,
            ),
          ),
          TextSpan(
            text: value,
            style: AppTypography.numericSmall.copyWith(
              fontSize: 10.5,
              fontWeight: AppTypography.semiBold,
              color: valueColor,
            ),
          ),
        ],
      ),
    );
  }
}

/// Compact held position card shown only when shares are currently held.
class PositionSummaryCard extends StatelessWidget {
  final String symbol;
  final StockQuote quote;
  final TradingRepository tradingRepository;

  const PositionSummaryCard({
    super.key,
    required this.symbol,
    required this.quote,
    required this.tradingRepository,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return ValueListenableBuilder<TradingState>(
      valueListenable: tradingRepository.state,
      builder: (context, tradingState, _) {
        final holding = tradingState.holdings[symbol];
        if (holding == null) {
          return const SizedBox.shrink();
        }

        final currentValuePaise = holding.quantity * quote.lastPricePaise;
        final pnlPaise = currentValuePaise - holding.costBasisPaise;
        final pnlPct = holding.costBasisPaise <= 0
            ? 0.0
            : (pnlPaise / holding.costBasisPaise) * 100.0;
        final isProfit = pnlPaise >= 0;
        final pnlColor = isProfit ? colors.positive : colors.negative;

        return Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: colors.stockCardBackground,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: colors.border),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      '${holding.quantity} Shares',
                      style: context.textStyles.titleMedium?.copyWith(
                        fontSize: 13.5,
                      ),
                    ),
                    const Spacer(),
                    Text(
                      '${MoneyFormatter.formatSignedPaise(pnlPaise)} (${isProfit ? '+' : ''}${pnlPct.toStringAsFixed(2)}%)',
                      style: AppTypography.numericMedium.copyWith(
                        fontSize: 12.5,
                        color: pnlColor,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: _StatCell(
                        label: 'Avg',
                        value: MoneyFormatter.formatPaise(
                          holding.averageCostPaise,
                        ),
                      ),
                    ),
                    Expanded(
                      child: _StatCell(
                        label: 'Value',
                        value: MoneyFormatter.formatPaise(currentValuePaise),
                        alignEnd: true,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

/// Concise Day's Range & 4 key OHLC values (`Open`, `Prev Close`, `High`, `Low`).
class MarketStatsCard extends StatelessWidget {
  final StockQuote quote;
  final StockMarketMeta meta;

  const MarketStatsCard({
    super.key,
    required this.quote,
    required this.meta,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: colors.stockCardBackground,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: colors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _PriceRangeBar(
            title: "Day's Range",
            lowPaise: meta.dayLowPaise,
            highPaise: meta.dayHighPaise,
            currentPaise: quote.lastPricePaise,
          ),
          const SizedBox(height: 12),
          Divider(color: colors.divider, height: 1),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: _StatCell(
                  label: 'Open',
                  value: MoneyFormatter.formatPaise(meta.dayOpenPaise),
                ),
              ),
              Expanded(
                child: _StatCell(
                  label: 'Prev. Close',
                  value: MoneyFormatter.formatPaise(quote.previousClosePaise),
                ),
              ),
              Expanded(
                child: _StatCell(
                  label: 'High',
                  value: MoneyFormatter.formatPaise(meta.dayHighPaise),
                ),
              ),
              Expanded(
                child: _StatCell(
                  label: 'Low',
                  value: MoneyFormatter.formatPaise(meta.dayLowPaise),
                  alignEnd: true,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _PriceRangeBar extends StatelessWidget {
  final String title;
  final int lowPaise;
  final int highPaise;
  final int currentPaise;

  const _PriceRangeBar({
    required this.title,
    required this.lowPaise,
    required this.highPaise,
    required this.currentPaise,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final span = math.max(1, highPaise - lowPaise);
    final ratio = ((currentPaise - lowPaise) / span).clamp(0.0, 1.0);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              MoneyFormatter.formatPaise(lowPaise),
              style: AppTypography.numericSmall.copyWith(
                fontSize: 11.5,
                color: colors.textSecondary,
              ),
            ),
            const Spacer(),
            Text(
              title,
              style: context.textStyles.bodySmall?.copyWith(
                color: colors.textSecondary,
                fontWeight: AppTypography.medium,
              ),
            ),
            const Spacer(),
            Text(
              MoneyFormatter.formatPaise(highPaise),
              style: AppTypography.numericSmall.copyWith(
                fontSize: 11.5,
                color: colors.textSecondary,
              ),
            ),
          ],
        ),
        const SizedBox(height: 7),
        LayoutBuilder(
          builder: (context, constraints) {
            final width = constraints.maxWidth;
            final markerLeft = (width - 10) * ratio;

            return SizedBox(
              height: 12,
              child: Stack(
                alignment: Alignment.centerLeft,
                children: [
                  Container(
                    height: 4,
                    width: width,
                    decoration: BoxDecoration(
                      color: colors.border,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                  Container(
                    height: 4,
                    width: width * ratio,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          colors.accent.withValues(alpha: 0.45),
                          colors.accent,
                        ],
                      ),
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                  Positioned(
                    left: markerLeft,
                    child: Container(
                      width: 10,
                      height: 10,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: colors.accent,
                        border: Border.all(color: colors.surface, width: 1.5),
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ],
    );
  }
}

class _StatCell extends StatelessWidget {
  final String label;
  final String value;
  final bool alignEnd;

  const _StatCell({
    required this.label,
    required this.value,
    this.alignEnd = false,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Column(
      crossAxisAlignment:
          alignEnd ? CrossAxisAlignment.end : CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: context.textStyles.bodySmall?.copyWith(
            color: colors.textSecondary,
            fontSize: 10.5,
          ),
        ),
        const SizedBox(height: 3),
        Text(
          value,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: AppTypography.numericMedium.copyWith(
            fontSize: 12,
            color: colors.textPrimary,
          ),
        ),
      ],
    );
  }
}

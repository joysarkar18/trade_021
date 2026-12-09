import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:trade_021/core/instruments/instrument_definition.dart';
import 'package:trade_021/core/market_data/market_data_repository.dart';
import 'package:trade_021/core/market_data/stock_quote.dart';
import 'package:trade_021/core/money/money_formatter.dart';
import 'package:trade_021/core/themes/app_colors.dart';
import 'package:trade_021/core/themes/app_typography.dart';
import 'package:trade_021/core/trading/trading_repository.dart';
import 'package:trade_021/features/portfolio/domain/services/portfolio_calculator.dart';
import 'package:trade_021/shared/widgets/stock_logo.dart';

/// Per-holding row subscribing exclusively to `marketData.maybeQuoteFor(symbol)`.
///
/// Updates LTP, Current Value, and P&L in place without rebuilding sibling
/// rows, and flashes only the live price/P&L numbers on tick changes.
class HoldingRow extends StatefulWidget {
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
  State<HoldingRow> createState() => _HoldingRowState();
}

class _HoldingRowState extends State<HoldingRow> {
  int? _lastDisplayedPricePaise;
  Color? _flashTint;
  Timer? _flashTimer;

  @override
  void dispose() {
    _flashTimer?.cancel();
    super.dispose();
  }

  void _checkFlash(int nextPricePaise, AppThemeColors colors) {
    final prev = _lastDisplayedPricePaise;
    _lastDisplayedPricePaise = nextPricePaise;
    if (prev == null || prev == nextPricePaise) return;

    _flashTint = nextPricePaise > prev ? colors.positive : colors.negative;
    _flashTimer?.cancel();
    _flashTimer = Timer(const Duration(milliseconds: 220), () {
      if (mounted) {
        setState(() => _flashTint = null);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final quoteListenable = widget.marketData.maybeQuoteFor(widget.holding.symbol);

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
                      widget.holding.symbol,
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
                widget.instrument?.displayName ?? widget.holding.symbol,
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
        onTap: widget.onTap,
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
                  ltpPaise: widget.holding.averageCostPaise,
                  hasLiveQuote: false,
                )
              : ValueListenableBuilder<StockQuote>(
                  valueListenable: quoteListenable,
                  builder: (context, quote, _) {
                    _checkFlash(quote.lastPricePaise, colors);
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
    final inst = widget.instrument;
    if (inst != null) {
      return StockLogo(instrument: inst, size: 36);
    }
    final shortLabel = widget.holding.symbol.length >= 2
        ? widget.holding.symbol.substring(0, 2)
        : widget.holding.symbol;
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
      holding: widget.holding,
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
            AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              decoration: BoxDecoration(
                color: _flashTint?.withValues(alpha: 0.14) ??
                    AppColors.transparent,
                borderRadius: BorderRadius.circular(6),
              ),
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

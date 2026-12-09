import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:trade_021/core/instruments/instrument_definition.dart';
import 'package:trade_021/core/money/money_formatter.dart';
import 'package:trade_021/core/themes/app_colors.dart';
import 'package:trade_021/core/themes/app_typography.dart';
import 'package:trade_021/core/trading/trading_repository.dart';
import 'package:trade_021/shared/widgets/stock_logo.dart';

/// Compact two-line card displaying a single executed buy or sell order.
class OrderHistoryCard extends StatelessWidget {
  final ExecutedOrder order;
  final InstrumentDefinition? instrument;
  final VoidCallback onTap;

  const OrderHistoryCard({
    super.key,
    required this.order,
    required this.instrument,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final isBuy = order.side == OrderSide.buy;
    final sideColor = isBuy ? colors.positive : colors.negative;
    final sideLabel = isBuy ? 'BUY' : 'SELL';
    final qtyUnit = order.quantity == 1 ? 'share' : 'shares';
    final timestamp = DateFormat('d MMM, HH:mm').format(order.executedAt.toLocal());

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
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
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
                                order.symbol,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: AppTypography.titleMedium.copyWith(
                                  fontSize: 14,
                                  color: colors.textPrimary,
                                ),
                              ),
                            ),
                            const SizedBox(width: 6),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 6,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: sideColor.withValues(alpha: 0.14),
                                borderRadius: BorderRadius.circular(5),
                              ),
                              child: Text(
                                sideLabel,
                                style: AppTypography.labelSmall.copyWith(
                                  fontSize: 9.5,
                                  fontWeight: AppTypography.bold,
                                  color: sideColor,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 1),
                        Text(
                          instrument?.displayName ?? order.symbol,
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
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        MoneyFormatter.formatPaise(order.totalValuePaise),
                        style: AppTypography.numericMedium.copyWith(
                          fontSize: 13.5,
                          color: colors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'EXECUTED',
                        style: AppTypography.labelSmall.copyWith(
                          fontSize: 9.5,
                          fontWeight: AppTypography.semiBold,
                          color: colors.positive,
                        ),
                      ),
                    ],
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
                      '${order.quantity} $qtyUnit · Avg. ${MoneyFormatter.formatPaise(order.executionPricePaise)}',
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
                    timestamp,
                    style: AppTypography.numericSmall.copyWith(
                      fontSize: 11,
                      color: colors.textSecondary,
                    ),
                  ),
                ],
              ),
            ],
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
    final shortLabel =
        order.symbol.length >= 2 ? order.symbol.substring(0, 2) : order.symbol;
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
}

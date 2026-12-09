import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:trade_021/core/instruments/instrument_definition.dart';
import 'package:trade_021/core/money/money_formatter.dart';
import 'package:trade_021/core/themes/app_colors.dart';
import 'package:trade_021/core/themes/app_typography.dart';
import 'package:trade_021/core/trading/trading_repository.dart';
import 'package:trade_021/features/auth/presentation/widgets/gold_gradient_button.dart';
import 'package:trade_021/shared/widgets/stock_logo.dart';

enum OrderDetailAction {
  viewStock,
  tradeAgain,
}

/// Bottom sheet displaying full execution details and quick actions for an order.
class OrderDetailsSheet extends StatelessWidget {
  final ExecutedOrder order;
  final InstrumentDefinition? instrument;

  const OrderDetailsSheet({
    super.key,
    required this.order,
    required this.instrument,
  });

  static Future<OrderDetailAction?> show(
    BuildContext context, {
    required ExecutedOrder order,
    required InstrumentDefinition? instrument,
  }) {
    return showModalBottomSheet<OrderDetailAction>(
      context: context,
      useRootNavigator: true,
      isScrollControlled: true,
      backgroundColor: AppColors.transparent,
      builder: (_) => OrderDetailsSheet(
        order: order,
        instrument: instrument,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final isBuy = order.side == OrderSide.buy;
    final sideColor = isBuy ? colors.positive : colors.negative;
    final sideLabel = isBuy ? 'BUY' : 'SELL';
    final timestamp = DateFormat('d MMM yyyy, HH:mm:ss').format(
      order.executedAt.toLocal(),
    );

    return Container(
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        border: Border(top: BorderSide(color: colors.border, width: 1)),
      ),
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
      child: SingleChildScrollView(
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
            const SizedBox(height: 18),
            Row(
              children: [
                if (instrument != null) StockLogo(instrument: instrument!, size: 42),
                if (instrument != null) const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        order.symbol,
                        style: context.textStyles.headlineMedium?.copyWith(
                          fontSize: 18,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        instrument?.displayName ?? order.symbol,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: context.textStyles.bodySmall?.copyWith(
                          color: colors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: sideColor.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    '$sideLabel • EXECUTED',
                    style: AppTypography.labelSmall.copyWith(
                      fontSize: 11,
                      fontWeight: AppTypography.bold,
                      color: sideColor,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: colors.card,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: colors.border),
              ),
              child: Column(
                children: [
                  _DetailRow(label: 'Order ID', value: order.id),
                  const SizedBox(height: 10),
                  _DetailRow(
                    label: 'Quantity',
                    value: '${order.quantity} ${order.quantity == 1 ? 'share' : 'shares'}',
                  ),
                  const SizedBox(height: 10),
                  _DetailRow(
                    label: 'Execution Price',
                    value: MoneyFormatter.formatPaise(order.executionPricePaise),
                  ),
                  const SizedBox(height: 10),
                  _DetailRow(
                    label: 'Total Order Value',
                    value: MoneyFormatter.formatPaise(order.totalValuePaise),
                    emphasize: true,
                  ),
                  const SizedBox(height: 10),
                  _DetailRow(label: 'Executed At', value: timestamp),
                ],
              ),
            ),
            if (instrument != null) ...[
              const SizedBox(height: 18),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size.fromHeight(48),
                        side: BorderSide(color: colors.border),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      onPressed: () =>
                          Navigator.of(context).pop(OrderDetailAction.viewStock),
                      child: Text(
                        'View Chart',
                        style: context.textStyles.labelLarge?.copyWith(
                          fontSize: 14,
                          color: colors.textPrimary,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: GoldGradientButton(
                      label: isBuy ? 'Buy Again' : 'Sell Again',
                      height: 48,
                      onPressed: () =>
                          Navigator.of(context).pop(OrderDetailAction.tradeAgain),
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  final String label;
  final String value;
  final bool emphasize;

  const _DetailRow({
    required this.label,
    required this.value,
    this.emphasize = false,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Row(
      children: [
        Text(
          label,
          style: context.textStyles.bodySmall?.copyWith(
            color: colors.textSecondary,
            fontSize: 12,
          ),
        ),
        const Spacer(),
        Flexible(
          child: Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.end,
            style: AppTypography.numericMedium.copyWith(
              fontSize: emphasize ? 14 : 12.5,
              fontWeight: emphasize ? AppTypography.bold : AppTypography.semiBold,
              color: colors.textPrimary,
            ),
          ),
        ),
      ],
    );
  }
}

import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:trade_021/core/money/money_formatter.dart';
import 'package:trade_021/core/themes/app_colors.dart';
import 'package:trade_021/core/themes/app_typography.dart';
import 'package:trade_021/features/portfolio/domain/entities/portfolio_snapshot.dart';

/// Prominent aggregate Portfolio Value, Invested Value, Total P&L, and
/// Available Balance card subscribing solely to [summaryNotifier].
class PortfolioSummaryCard extends StatelessWidget {
  final ValueListenable<PortfolioSummary> summaryNotifier;

  const PortfolioSummaryCard({
    super.key,
    required this.summaryNotifier,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return ValueListenableBuilder<PortfolioSummary>(
      valueListenable: summaryNotifier,
      builder: (context, summary, _) {
        final isProfit = summary.totalPnlPaise >= 0;
        final pnlColor = summary.totalInvestedPaise == 0
            ? colors.textSecondary
            : (isProfit ? colors.positive : colors.negative);

        return Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: colors.stockCardBackground,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: colors.border, width: 1),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(
                    Icons.account_balance_wallet_outlined,
                    size: 16,
                    color: colors.accentText,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    'Portfolio Value',
                    style: context.textStyles.bodyMedium?.copyWith(
                      color: colors.textSecondary,
                      fontSize: 12.5,
                    ),
                  ),
                  const Spacer(),
                  if (summary.totalInvestedPaise > 0)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: pnlColor.withValues(alpha: 0.13),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        '${isProfit ? '▲' : '▼'} ${MoneyFormatter.formatBasisPoints(summary.totalPnlBasisPoints)}',
                        style: AppTypography.numericSmall.copyWith(
                          fontSize: 11,
                          fontWeight: AppTypography.semiBold,
                          color: pnlColor,
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                MoneyFormatter.formatPaise(summary.currentValuePaise),
                style: AppTypography.numericLarge.copyWith(
                  fontSize: 25,
                  color: colors.textPrimary,
                ),
              ),
              const SizedBox(height: 14),
              Divider(color: colors.divider, height: 1),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: _SummaryMetricCell(
                      label: 'Invested Value',
                      value: MoneyFormatter.formatPaise(
                        summary.totalInvestedPaise,
                      ),
                      valueColor: colors.textPrimary,
                    ),
                  ),
                  Expanded(
                    child: _SummaryMetricCell(
                      label: 'Total P&L',
                      value: summary.totalInvestedPaise == 0
                          ? '₹0.00'
                          : MoneyFormatter.formatSignedPaise(
                              summary.totalPnlPaise,
                            ),
                      subValue: summary.totalInvestedPaise == 0
                          ? '0.00%'
                          : MoneyFormatter.formatBasisPoints(
                              summary.totalPnlBasisPoints,
                            ),
                      valueColor: pnlColor,
                    ),
                  ),
                  Expanded(
                    child: _SummaryMetricCell(
                      label: 'Available Cash',
                      value: MoneyFormatter.formatPaise(
                        summary.availableBalancePaise,
                      ),
                      valueColor: colors.textPrimary,
                      alignEnd: true,
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}

class _SummaryMetricCell extends StatelessWidget {
  final String label;
  final String value;
  final String? subValue;
  final Color valueColor;
  final bool alignEnd;

  const _SummaryMetricCell({
    required this.label,
    required this.value,
    this.subValue,
    required this.valueColor,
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
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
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
            fontSize: 12.5,
            color: valueColor,
          ),
        ),
        if (subValue != null) ...[
          const SizedBox(height: 1),
          Text(
            subValue!,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTypography.numericSmall.copyWith(
              fontSize: 10.5,
              color: valueColor,
            ),
          ),
        ],
      ],
    );
  }
}

import 'package:material_ui/material_ui.dart';
import 'package:trade_021/core/instruments/instrument_definition.dart';
import 'package:trade_021/core/market_data/market_data_repository.dart';
import 'package:trade_021/core/market_data/market_data_service.dart';
import 'package:trade_021/core/market_data/market_worker_messages.dart';
import 'package:trade_021/core/market_data/stock_quote.dart';
import 'package:trade_021/core/money/money_formatter.dart';
import 'package:trade_021/core/themes/app_colors.dart';
import 'package:trade_021/core/themes/app_typography.dart';
import 'package:trade_021/features/auth/presentation/widgets/gold_gradient_button.dart';

/// UI-only quick buy ticket modal using integer-paise arithmetic and live LTP.
class QuickBuySheet extends StatefulWidget {
  final InstrumentDefinition instrument;
  final MarketDataRepository marketData;

  const QuickBuySheet({
    super.key,
    required this.instrument,
    required this.marketData,
  });

  @override
  State<QuickBuySheet> createState() => _QuickBuySheetState();
}

class _QuickBuySheetState extends State<QuickBuySheet> {
  final _qtyController = TextEditingController(text: '1');
  String? _validationError;

  @override
  void dispose() {
    _qtyController.dispose();
    super.dispose();
  }

  int? _parseQuantity() {
    final raw = _qtyController.text.trim();
    if (raw.isEmpty) return null;
    final parsed = int.tryParse(raw);
    if (parsed == null || parsed <= 0) return null;
    return parsed;
  }

  void _onQuantityChanged(String _) {
    final qty = _parseQuantity();
    setState(() {
      _validationError =
          qty == null ? 'Enter a positive whole number of shares' : null;
    });
  }

  void _submit(StockQuote quote) {
    final qty = _parseQuantity();
    if (qty == null) {
      setState(() {
        _validationError = 'Enter a positive whole number of shares';
      });
      return;
    }
    final orderValuePaise = quote.lastPricePaise * qty;
    Navigator.of(context).pop(
      'Buy order preview: $qty × ${widget.instrument.symbol} at ${MoneyFormatter.formatPaise(quote.lastPricePaise)} (${MoneyFormatter.formatPaise(orderValuePaise)})',
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;

    return Container(
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        border: Border(top: BorderSide(color: colors.border, width: 1)),
      ),
      padding: EdgeInsets.fromLTRB(24, 14, 24, 24 + bottomInset),
      child: ValueListenableBuilder<StockQuote>(
        valueListenable: widget.marketData.quoteFor(widget.instrument.symbol),
        builder: (context, quote, _) {
          final qty = _parseQuantity() ?? 0;
          final estimatedTotalPaise = quote.lastPricePaise * qty;
          final isPositive = quote.changePaise >= 0;

          return Column(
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
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          widget.instrument.symbol,
                          style: context.textStyles.headlineMedium,
                        ),
                        Text(
                          widget.instrument.displayName,
                          style: context.textStyles.bodyMedium,
                        ),
                      ],
                    ),
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        MoneyFormatter.formatPaise(quote.lastPricePaise),
                        style: AppTypography.numericLarge.copyWith(
                          color: colors.textPrimary,
                        ),
                      ),
                      Text(
                        MoneyFormatter.formatSignedPercent(quote.changePercent),
                        style: AppTypography.numericSmall.copyWith(
                          color: isPositive ? colors.positive : colors.negative,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 20),
              TextField(
                controller: _qtyController,
                keyboardType: TextInputType.number,
                onChanged: _onQuantityChanged,
                style: context.textStyles.bodyLarge,
                decoration: InputDecoration(
                  labelText: 'Quantity (Shares)',
                  errorText: _validationError,
                ),
              ),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Estimated Order Value', style: context.textStyles.bodyMedium),
                  Text(
                    MoneyFormatter.formatPaise(estimatedTotalPaise),
                    style: AppTypography.numericMedium.copyWith(
                      color: colors.textPrimary,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              GoldGradientButton(
                label: 'Confirm Buy ${widget.instrument.symbol}',
                onPressed: () => _submit(quote),
              ),
            ],
          );
        },
      ),
    );
  }
}

/// Lightweight profile & engine diagnostics sheet opened from the JS avatar.
class FeedStatusSheet extends StatefulWidget {
  final MarketDataService marketService;

  const FeedStatusSheet({
    super.key,
    required this.marketService,
  });

  @override
  State<FeedStatusSheet> createState() => _FeedStatusSheetState();
}

class _FeedStatusSheetState extends State<FeedStatusSheet> {
  late int _selectedRate = widget.marketService.currentTickRate;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Container(
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        border: Border(top: BorderSide(color: colors.border, width: 1)),
      ),
      padding: const EdgeInsets.fromLTRB(24, 14, 24, 28),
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
          Text('Market Feed Engine', style: context.textStyles.headlineMedium),
          const SizedBox(height: 6),
          ValueListenableBuilder<MarketFeedStatus>(
            valueListenable: widget.marketService.status,
            builder: (context, status, _) {
              return Text(
                'Isolate status: ${status.name.toUpperCase()}',
                style: context.textStyles.bodyMedium?.copyWith(
                  color: status == MarketFeedStatus.running
                      ? colors.positive
                      : colors.textSecondary,
                ),
              );
            },
          ),
          const SizedBox(height: 16),
          Text('Simulation Tick Rate (ticks/sec per stock)',
              style: context.textStyles.bodyMedium),
          const SizedBox(height: 10),
          Row(
            children: [1, 5, 10].map((rate) {
              final selected = _selectedRate == rate;
              return Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: OutlinedButton(
                    style: OutlinedButton.styleFrom(
                      backgroundColor:
                          selected ? colors.accent.withValues(alpha: 0.16) : null,
                      side: BorderSide(
                        color: selected ? colors.accent : colors.border,
                      ),
                    ),
                    onPressed: () {
                      setState(() => _selectedRate = rate);
                      widget.marketService.setTickRate(rate);
                    },
                    child: Text(
                      '${rate}x',
                      style: AppTypography.labelMedium.copyWith(
                        color: selected
                            ? colors.accentText
                            : colors.textPrimary,
                      ),
                    ),
                  ),
                ),
              );
            }).toList(growable: false),
          ),
        ],
      ),
    );
  }
}

import 'package:material_ui/material_ui.dart';
import 'package:trade_021/core/dependency_injection/injection_container.dart';
import 'package:trade_021/core/instruments/instrument_definition.dart';
import 'package:trade_021/core/market_data/market_data_repository.dart';
import 'package:trade_021/core/market_data/stock_quote.dart';
import 'package:trade_021/core/money/money_formatter.dart';
import 'package:trade_021/core/themes/app_colors.dart';
import 'package:trade_021/core/themes/app_typography.dart';
import 'package:trade_021/core/trading/order_confirmation_page.dart';
import 'package:trade_021/core/trading/trading_repository.dart';

/// Shared pre-filled Buy/Sell order ticket modal reading live quotes from
/// [MarketDataRepository] and executing atomic integer-paise trades.
class OrderTicketSheet extends StatefulWidget {
  final InstrumentDefinition instrument;
  final MarketDataRepository marketData;
  final TradingRepository tradingRepository;
  final OrderSide initialSide;

  const OrderTicketSheet({
    super.key,
    required this.instrument,
    required this.marketData,
    required this.tradingRepository,
    this.initialSide = OrderSide.buy,
  });

  static Future<ExecutedOrder?> show(
    BuildContext context, {
    required InstrumentDefinition instrument,
    MarketDataRepository? marketData,
    TradingRepository? tradingRepository,
    OrderSide initialSide = OrderSide.buy,
    bool showConfirmationPage = true,
  }) async {
    final resolvedMarket = marketData ?? sl<MarketDataRepository>();
    final resolvedTrading = tradingRepository ?? sl<TradingRepository>();

    final order = await showModalBottomSheet<ExecutedOrder>(
      context: context,
      useRootNavigator: true,
      isScrollControlled: true,
      backgroundColor: AppColors.transparent,
      builder: (_) => OrderTicketSheet(
        instrument: instrument,
        marketData: resolvedMarket,
        tradingRepository: resolvedTrading,
        initialSide: initialSide,
      ),
    );
    if (order == null || !context.mounted || !showConfirmationPage) {
      return order;
    }

    await Navigator.of(context, rootNavigator: true).push<void>(
      PageRouteBuilder<void>(
        transitionDuration: const Duration(milliseconds: 280),
        reverseTransitionDuration: const Duration(milliseconds: 220),
        pageBuilder: (_, _, _) => OrderConfirmationPage(
          order: order,
          instrument: instrument,
          remainingBalancePaise:
              resolvedTrading.state.value.walletBalancePaise,
        ),
        transitionsBuilder: (_, animation, _, child) {
          return FadeTransition(
            opacity: CurvedAnimation(
              parent: animation,
              curve: Curves.easeOut,
            ),
            child: child,
          );
        },
      ),
    );
    return order;
  }

  @override
  State<OrderTicketSheet> createState() => _OrderTicketSheetState();
}

class _OrderTicketSheetState extends State<OrderTicketSheet> {
  final _qtyController = TextEditingController(text: '1');
  late OrderSide _side = widget.initialSide;
  bool _isSubmitting = false;
  String? _submitError;

  @override
  void dispose() {
    _qtyController.dispose();
    super.dispose();
  }

  int? _parsePositiveInt() {
    final raw = _qtyController.text.trim();
    if (raw.isEmpty) return null;
    if (!RegExp(r'^\d+$').hasMatch(raw)) return null;
    final parsed = int.tryParse(raw);
    if (parsed == null || parsed <= 0) return null;
    return parsed;
  }

  String? _validate(StockQuote quote, TradingState tradingState) {
    final raw = _qtyController.text.trim();
    if (raw.isEmpty) return 'Enter share quantity';
    final qty = _parsePositiveInt();
    if (qty == null) return 'Quantity must be a positive whole number';

    if (_side == OrderSide.buy) {
      final requiredPaise = qty * quote.lastPricePaise;
      if (requiredPaise > tradingState.walletBalancePaise) {
        return 'Insufficient balance (need ${MoneyFormatter.formatPaise(requiredPaise)})';
      }
    } else {
      final held = tradingState.heldQuantity(widget.instrument.symbol);
      if (held == 0) {
        return 'No sellable shares held for ${widget.instrument.symbol}';
      }
      if (qty > held) {
        return 'Sell quantity exceeds held shares ($held)';
      }
    }
    return null;
  }

  Future<void> _onSubmit() async {
    if (_isSubmitting) return;
    final capturedQuote = widget.marketData.latest(widget.instrument.symbol);
    final tradingState = widget.tradingRepository.state.value;
    final validationError = _validate(capturedQuote, tradingState);
    if (validationError != null) {
      setState(() => _submitError = validationError);
      return;
    }

    final qty = _parsePositiveInt()!;
    setState(() {
      _isSubmitting = true;
      _submitError = null;
    });

    try {
      final order = await widget.tradingRepository.executeOrder(
        symbol: widget.instrument.symbol,
        side: _side,
        quantity: qty,
        executionPricePaise: capturedQuote.lastPricePaise,
      );
      if (!mounted) return;
      Navigator.of(context).pop(order);
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isSubmitting = false;
        _submitError = e.toString().replaceFirst('Bad state: ', '');
      });
    }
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
      padding: EdgeInsets.fromLTRB(20, 14, 20, 24 + bottomInset),
      child: ValueListenableBuilder<StockQuote>(
        valueListenable: widget.marketData.quoteFor(widget.instrument.symbol),
        builder: (context, quote, _) {
          return ValueListenableBuilder<TradingState>(
            valueListenable: widget.tradingRepository.state,
            builder: (context, tradingState, _) {
              final qty = _parsePositiveInt() ?? 0;
              final orderValuePaise = qty * quote.lastPricePaise;
              final heldQty = tradingState.heldQuantity(widget.instrument.symbol);
              final inlineError = _validate(quote, tradingState);
              final isPositive = quote.changePaise >= 0;
              final trendColor = isPositive ? colors.positive : colors.negative;
              final canSubmit = !_isSubmitting && inlineError == null;

              return SingleChildScrollView(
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
                    const SizedBox(height: 16),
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
                              const SizedBox(height: 2),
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
                            const SizedBox(height: 2),
                            Text(
                              '${MoneyFormatter.formatSignedPaise(quote.changePaise)} (${MoneyFormatter.formatSignedPercent(quote.changePercent)})',
                              style: AppTypography.numericSmall.copyWith(
                                color: trendColor,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Container(
                      padding: const EdgeInsets.all(4),
                      decoration: BoxDecoration(
                        color: colors.inputFill,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: colors.border),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: _SideSegmentButton(
                              label: 'BUY',
                              isSelected: _side == OrderSide.buy,
                              selectedColor: colors.positive,
                              onTap: () => setState(() {
                                _side = OrderSide.buy;
                                _submitError = null;
                              }),
                            ),
                          ),
                          Expanded(
                            child: _SideSegmentButton(
                              label: 'SELL',
                              isSelected: _side == OrderSide.sell,
                              selectedColor: colors.negative,
                              onTap: () => setState(() {
                                _side = OrderSide.sell;
                                _submitError = null;
                              }),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    TextField(
                      controller: _qtyController,
                      keyboardType: TextInputType.number,
                      onChanged: (_) => setState(() => _submitError = null),
                      style: context.textStyles.bodyLarge,
                      decoration: InputDecoration(
                        labelText: 'Quantity (Shares)',
                        errorText: _submitError ?? inlineError,
                      ),
                    ),
                    const SizedBox(height: 14),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          _side == OrderSide.buy
                              ? 'Available Balance'
                              : 'Held Shares',
                          style: context.textStyles.bodyMedium,
                        ),
                        Text(
                          _side == OrderSide.buy
                              ? MoneyFormatter.formatPaise(
                                  tradingState.walletBalancePaise,
                                )
                              : '$heldQty shares',
                          style: AppTypography.numericMedium.copyWith(
                            color: colors.textPrimary,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Estimated Order Value',
                          style: context.textStyles.bodyMedium,
                        ),
                        Text(
                          MoneyFormatter.formatPaise(orderValuePaise),
                          style: AppTypography.numericMedium.copyWith(
                            color: colors.textPrimary,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: ElevatedButton(
                        onPressed: canSubmit ? _onSubmit : null,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: _side == OrderSide.buy
                              ? colors.positive
                              : colors.negative,
                          foregroundColor: AppColors.white,
                          disabledBackgroundColor: colors.border,
                          disabledForegroundColor: colors.textDisabled,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                        child: Text(
                          _isSubmitting
                              ? 'Processing...'
                              : '${_side == OrderSide.buy ? 'Buy' : 'Sell'} ${widget.instrument.symbol}',
                          style: AppTypography.labelLarge.copyWith(
                            color: canSubmit
                                ? AppColors.white
                                : colors.textDisabled,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }
}

class _SideSegmentButton extends StatelessWidget {
  final String label;
  final bool isSelected;
  final Color selectedColor;
  final VoidCallback onTap;

  const _SideSegmentButton({
    required this.label,
    required this.isSelected,
    required this.selectedColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        padding: const EdgeInsets.symmetric(vertical: 10),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: isSelected
              ? selectedColor.withValues(alpha: 0.16)
              : AppColors.transparent,
          borderRadius: BorderRadius.circular(9),
          border: Border.all(
            color: isSelected ? selectedColor : AppColors.transparent,
            width: 1,
          ),
        ),
        child: Text(
          label,
          style: AppTypography.labelMedium.copyWith(
            color: isSelected ? selectedColor : colors.textSecondary,
          ),
        ),
      ),
    );
  }
}

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:trade_021/core/auth/session_cubit.dart';
import 'package:trade_021/core/instruments/instrument_definition.dart';
import 'package:trade_021/core/money/money_formatter.dart';
import 'package:trade_021/core/themes/app_colors.dart';
import 'package:trade_021/core/themes/app_typography.dart';
import 'package:trade_021/core/trading/trading_repository.dart';
import 'package:trade_021/features/auth/presentation/widgets/gold_gradient_button.dart';
import 'package:trade_021/routes/app_routes.dart';
import 'package:trade_021/shared/widgets/stock_logo.dart';

/// Full-screen animated trade confirmation displayed after a simulated
/// Buy or Sell order executes cleanly.
class OrderConfirmationPage extends StatefulWidget {
  final ExecutedOrder order;
  final InstrumentDefinition instrument;
  final int remainingBalancePaise;

  const OrderConfirmationPage({
    super.key,
    required this.order,
    required this.instrument,
    required this.remainingBalancePaise,
  });

  @override
  State<OrderConfirmationPage> createState() => _OrderConfirmationPageState();
}

class _OrderConfirmationPageState extends State<OrderConfirmationPage>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _ringScale;
  late final Animation<double> _ringOpacity;
  late final Animation<double> _badgeScale;
  late final Animation<double> _contentOpacity;
  late final Animation<Offset> _contentSlide;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 780),
    );

    _ringScale = Tween<double>(begin: 0.55, end: 1.35).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.0, 0.72, curve: Curves.easeOutCubic),
      ),
    );
    _ringOpacity = Tween<double>(begin: 0.55, end: 0.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.15, 0.78, curve: Curves.easeOut),
      ),
    );
    _badgeScale = Tween<double>(begin: 0.35, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.0, 0.58, curve: Curves.easeOutBack),
      ),
    );
    _contentOpacity = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.28, 0.85, curve: Curves.easeOut),
      ),
    );
    _contentSlide = Tween<Offset>(
      begin: const Offset(0, 0.08),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.28, 0.92, curve: Curves.easeOutCubic),
      ),
    );

    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _navigateToTab(String routeName) {
    final router = GoRouter.maybeOf(context);
    try {
      context.read<SessionCubit>().saveLastRoute(
            routeName == Names.portfolio ? Routes.portfolio : Routes.orders,
          );
    } catch (_) {
      // SessionCubit may not be mounted in isolated tests.
    }
    Navigator.of(context).pop();
    if (router != null) {
      router.goNamed(routeName);
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final isBuy = widget.order.side == OrderSide.buy;
    final accentTone = isBuy ? colors.positive : colors.negative;
    final sideLabel = isBuy ? 'Buy Order Confirmed' : 'Sell Order Confirmed';
    final timestamp = DateFormat('d MMM yyyy, HH:mm:ss').format(
      widget.order.executedAt.toLocal(),
    );

    return Scaffold(
      backgroundColor: colors.background,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
          child: Column(
            children: [
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  key: const ValueKey('order_confirmation_done_button'),
                  onPressed: () => Navigator.of(context).pop(),
                  child: Text(
                    'Done',
                    style: AppTypography.labelMedium.copyWith(
                      color: colors.accentText,
                    ),
                  ),
                ),
              ),
              Expanded(
                child: SingleChildScrollView(
                  child: Column(
                    children: [
                      const SizedBox(height: 12),
                      SizedBox(
                        width: 116,
                        height: 116,
                        child: AnimatedBuilder(
                          animation: _controller,
                          builder: (context, _) {
                            return Stack(
                              alignment: Alignment.center,
                              children: [
                                Transform.scale(
                                  scale: _ringScale.value,
                                  child: Container(
                                    width: 84,
                                    height: 84,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      border: Border.all(
                                        color: accentTone.withValues(
                                          alpha: _ringOpacity.value,
                                        ),
                                        width: 3,
                                      ),
                                    ),
                                  ),
                                ),
                                Transform.scale(
                                  scale: _badgeScale.value,
                                  child: Container(
                                    width: 78,
                                    height: 78,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      color: accentTone.withValues(alpha: 0.14),
                                      border: Border.all(
                                        color: accentTone,
                                        width: 2,
                                      ),
                                    ),
                                    child: Icon(
                                      Icons.check_rounded,
                                      size: 40,
                                      color: accentTone,
                                    ),
                                  ),
                                ),
                              ],
                            );
                          },
                        ),
                      ),
                      const SizedBox(height: 14),
                      FadeTransition(
                        opacity: _contentOpacity,
                        child: SlideTransition(
                          position: _contentSlide,
                          child: Column(
                            children: [
                              Text(
                                'Order Executed',
                                style: context.textStyles.headlineMedium
                                    ?.copyWith(fontSize: 23),
                              ),
                              const SizedBox(height: 6),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: accentTone.withValues(alpha: 0.13),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Text(
                                  sideLabel,
                                  style: AppTypography.labelSmall.copyWith(
                                    fontSize: 11.5,
                                    fontWeight: AppTypography.semiBold,
                                    color: accentTone,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 22),
                              Container(
                                padding: const EdgeInsets.all(16),
                                decoration: BoxDecoration(
                                  color: colors.stockCardBackground,
                                  borderRadius: BorderRadius.circular(18),
                                  border: Border.all(color: colors.border),
                                ),
                                child: Column(
                                  children: [
                                    Row(
                                      children: [
                                        StockLogo(
                                          instrument: widget.instrument,
                                          size: 40,
                                        ),
                                        const SizedBox(width: 12),
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                widget.order.symbol,
                                                style: context
                                                    .textStyles.titleMedium
                                                    ?.copyWith(fontSize: 16),
                                              ),
                                              const SizedBox(height: 2),
                                              Text(
                                                widget.instrument.displayName,
                                                maxLines: 1,
                                                overflow: TextOverflow.ellipsis,
                                                style: context
                                                    .textStyles.bodySmall
                                                    ?.copyWith(
                                                  color: colors.textSecondary,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                        Text(
                                          MoneyFormatter.formatPaise(
                                            widget.order.totalValuePaise,
                                          ),
                                          style: AppTypography.numericLarge
                                              .copyWith(
                                            fontSize: 17,
                                            color: colors.textPrimary,
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 14),
                                    Divider(color: colors.divider, height: 1),
                                    const SizedBox(height: 14),
                                    _ReceiptRow(
                                      label: 'Quantity',
                                      value:
                                          '${widget.order.quantity} ${widget.order.quantity == 1 ? 'share' : 'shares'}',
                                    ),
                                    const SizedBox(height: 10),
                                    _ReceiptRow(
                                      label: 'Execution Price',
                                      value: MoneyFormatter.formatPaise(
                                        widget.order.executionPricePaise,
                                      ),
                                    ),
                                    const SizedBox(height: 10),
                                    _ReceiptRow(
                                      label: 'Available Balance',
                                      value: MoneyFormatter.formatPaise(
                                        widget.remainingBalancePaise,
                                      ),
                                    ),
                                    const SizedBox(height: 10),
                                    _ReceiptRow(
                                      label: 'Order ID',
                                      value: widget.order.id,
                                    ),
                                    const SizedBox(height: 10),
                                    _ReceiptRow(
                                      label: 'Time',
                                      value: timestamp,
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              FadeTransition(
                opacity: _contentOpacity,
                child: Column(
                  children: [
                    GoldGradientButton(
                      key: const ValueKey('order_confirmation_portfolio_btn'),
                      label: 'View Portfolio',
                      onPressed: () => _navigateToTab(Names.portfolio),
                    ),
                    const SizedBox(height: 10),
                    SizedBox(
                      width: double.infinity,
                      height: 48,
                      child: OutlinedButton(
                        key: const ValueKey('order_confirmation_orders_btn'),
                        style: OutlinedButton.styleFrom(
                          side: BorderSide(color: colors.border),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                        onPressed: () => _navigateToTab(Names.orders),
                        child: Text(
                          'View Orders',
                          style: context.textStyles.labelLarge?.copyWith(
                            fontSize: 14,
                            color: colors.textPrimary,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ReceiptRow extends StatelessWidget {
  final String label;
  final String value;

  const _ReceiptRow({
    required this.label,
    required this.value,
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
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.end,
            style: AppTypography.numericMedium.copyWith(
              fontSize: 12.5,
              color: colors.textPrimary,
            ),
          ),
        ),
      ],
    );
  }
}

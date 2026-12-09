import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:trade_021/core/dependency_injection/injection_container.dart';
import 'package:trade_021/core/instruments/instrument_catalog.dart';
import 'package:trade_021/core/market_data/market_data_repository.dart';
import 'package:trade_021/core/money/money_formatter.dart';
import 'package:trade_021/core/storage/hive_database.dart';
import 'package:trade_021/core/themes/app_colors.dart';
import 'package:trade_021/core/themes/app_typography.dart';
import 'package:trade_021/core/trading/order_ticket_sheet.dart';
import 'package:trade_021/core/trading/trading_repository.dart';
import 'package:trade_021/features/orders/presentation/bloc/orders_bloc.dart';
import 'package:trade_021/features/orders/presentation/bloc/orders_event.dart';
import 'package:trade_021/features/orders/presentation/bloc/orders_state.dart';
import 'package:trade_021/features/orders/presentation/widgets/order_details_sheet.dart';
import 'package:trade_021/features/orders/presentation/widgets/order_history_card.dart';
import 'package:trade_021/features/orders/presentation/widgets/orders_empty_state.dart';
import 'package:trade_021/features/stock_detail/presentation/pages/stock_detail_page.dart';
import 'package:trade_021/routes/app_routes.dart';

/// Orders tab showing executed trade history, summary volume metrics,
/// All/Buy/Sell filters, and detailed order inspection.
class OrdersPage extends StatelessWidget {
  const OrdersPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider<OrdersBloc>(
      create: (_) => sl<OrdersBloc>()..add(const OrdersLoaded()),
      child: const OrdersView(),
    );
  }
}

class OrdersView extends StatelessWidget {
  const OrdersView({super.key});

  void _exploreStocks(BuildContext context) {
    final shell = StatefulNavigationShell.maybeOf(context);
    if (shell != null) {
      if (sl.isRegistered<HiveDatabase>()) {
        sl<HiveDatabase>().setLastRoute(Routes.home);
      }
      shell.goBranch(0);
      return;
    }
    GoRouter.maybeOf(context)?.goNamed(Names.home);
  }

  Future<void> _onOrderTap(BuildContext context, ExecutedOrder order) async {
    final catalog = sl<InstrumentCatalog>();
    final instrument = catalog.findBySymbol(order.symbol);

    final action = await OrderDetailsSheet.show(
      context,
      order: order,
      instrument: instrument,
    );
    if (!context.mounted || action == null || instrument == null) return;

    switch (action) {
      case OrderDetailAction.viewStock:
        final router = GoRouter.maybeOf(context);
        if (router != null) {
          router.pushNamed(
            Names.stockDetail,
            pathParameters: {'symbol': order.symbol},
          );
          return;
        }
        await Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) => StockDetailPage(symbol: order.symbol),
          ),
        );
      case OrderDetailAction.tradeAgain:
        final executed = await OrderTicketSheet.show(
          context,
          instrument: instrument,
          marketData: sl<MarketDataRepository>(),
          tradingRepository: sl<TradingRepository>(),
          initialSide: order.side,
        );
        if (!context.mounted || executed == null) return;
        final sideLabel = executed.side == OrderSide.buy ? 'Bought' : 'Sold';
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            SnackBar(
              content: Text(
                '$sideLabel ${executed.quantity} ${executed.symbol} @ ${MoneyFormatter.formatPaise(executed.executionPricePaise)}',
              ),
            ),
          );
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bloc = context.read<OrdersBloc>();
    final catalog = sl<InstrumentCatalog>();

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: isDark ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark,
      child: Scaffold(
        backgroundColor: colors.background,
        body: SafeArea(
          bottom: false,
          child: BlocBuilder<OrdersBloc, OrdersState>(
            builder: (context, state) {
              return CustomScrollView(
                slivers: [
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                    sliver: SliverToBoxAdapter(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Center(
                            child: Text(
                              'Orders',
                              style: context.textStyles.headlineMedium
                                  ?.copyWith(fontSize: 22),
                            ),
                          ),
                          if (state.hasAnyOrders) ...[
                            const SizedBox(height: 14),
                            _OrdersSummaryCard(state: state),
                            const SizedBox(height: 14),
                            _OrdersFilterBar(
                              selectedFilter: state.filter,
                              totalCount: state.totalOrdersCount,
                              buyCount: state.buyOrdersCount,
                              sellCount: state.sellOrdersCount,
                              onFilterSelected: (f) =>
                                  bloc.add(OrdersFilterChanged(f)),
                            ),
                            const SizedBox(height: 12),
                          ],
                        ],
                      ),
                    ),
                  ),
                  if (state.status == OrdersLoadStatus.initial)
                    const SliverFillRemaining(
                      hasScrollBody: false,
                      child: Center(
                        child: Padding(
                          padding: EdgeInsets.only(bottom: 100),
                          child: CircularProgressIndicator(),
                        ),
                      ),
                    )
                  else if (!state.hasAnyOrders)
                    SliverFillRemaining(
                      hasScrollBody: false,
                      child: Padding(
                        padding: const EdgeInsets.only(bottom: 90),
                        child: OrdersEmptyState(
                          onExploreTap: () => _exploreStocks(context),
                        ),
                      ),
                    )
                  else if (state.visibleOrders.isEmpty)
                    SliverFillRemaining(
                      hasScrollBody: false,
                      child: Center(
                        child: Padding(
                          padding: const EdgeInsets.only(bottom: 100),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                'No ${state.filter.label.toLowerCase()} orders yet',
                                style: context.textStyles.bodyMedium
                                    ?.copyWith(fontSize: 13),
                              ),
                              const SizedBox(height: 8),
                              TextButton(
                                onPressed: () => bloc.add(
                                  const OrdersFilterChanged(OrdersFilter.all),
                                ),
                                child: Text(
                                  'Show all orders',
                                  style: AppTypography.labelMedium
                                      .copyWith(color: colors.accentText),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    )
                  else
                    SliverPadding(
                      padding: const EdgeInsets.fromLTRB(16, 2, 16, 110),
                      sliver: SliverList.separated(
                        itemCount: state.visibleOrders.length,
                        separatorBuilder: (_, _) => const SizedBox(height: 8),
                        itemBuilder: (context, index) {
                          final order = state.visibleOrders[index];
                          return OrderHistoryCard(
                            key: ValueKey(order.id),
                            order: order,
                            instrument: catalog.findBySymbol(order.symbol),
                            onTap: () => _onOrderTap(context, order),
                          );
                        },
                      ),
                    ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

class _OrdersSummaryCard extends StatelessWidget {
  final OrdersState state;

  const _OrdersSummaryCard({required this.state});

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: colors.stockCardBackground,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: colors.accent.withValues(alpha: 0.35)),
      ),
      child: Row(
        children: [
          Expanded(
            child: _SummaryCol(
              label: 'Executed Volume',
              value: MoneyFormatter.formatPaise(state.totalVolumePaise),
              valueColor: colors.textPrimary,
            ),
          ),
          Expanded(
            child: _SummaryCol(
              label: 'Buy Orders',
              value: '${state.buyOrdersCount}',
              valueColor: colors.positive,
            ),
          ),
          Expanded(
            child: _SummaryCol(
              label: 'Sell Orders',
              value: '${state.sellOrdersCount}',
              valueColor: colors.negative,
              alignEnd: true,
            ),
          ),
        ],
      ),
    );
  }
}

class _SummaryCol extends StatelessWidget {
  final String label;
  final String value;
  final Color valueColor;
  final bool alignEnd;

  const _SummaryCol({
    required this.label,
    required this.value,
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
            fontSize: 13.5,
            color: valueColor,
          ),
        ),
      ],
    );
  }
}

class _OrdersFilterBar extends StatelessWidget {
  final OrdersFilter selectedFilter;
  final int totalCount;
  final int buyCount;
  final int sellCount;
  final ValueChanged<OrdersFilter> onFilterSelected;

  const _OrdersFilterBar({
    required this.selectedFilter,
    required this.totalCount,
    required this.buyCount,
    required this.sellCount,
    required this.onFilterSelected,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    int countFor(OrdersFilter f) => switch (f) {
          OrdersFilter.all => totalCount,
          OrdersFilter.buy => buyCount,
          OrdersFilter.sell => sellCount,
        };

    return Row(
      children: OrdersFilter.values.map((filter) {
        final selected = filter == selectedFilter;
        return Padding(
          padding: const EdgeInsets.only(right: 8),
          child: Material(
            color: AppColors.transparent,
            child: InkWell(
              onTap: () => onFilterSelected(filter),
              borderRadius: BorderRadius.circular(18),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 13,
                  vertical: 7,
                ),
                decoration: BoxDecoration(
                  color: selected
                      ? colors.accent.withValues(alpha: 0.16)
                      : colors.surface,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(
                    color: selected ? colors.accent : colors.border,
                  ),
                ),
                child: Text(
                  '${filter.label} (${countFor(filter)})',
                  style: AppTypography.labelSmall.copyWith(
                    fontSize: 12,
                    fontWeight:
                        selected ? AppTypography.bold : AppTypography.medium,
                    color: selected ? colors.accentText : colors.textSecondary,
                  ),
                ),
              ),
            ),
          ),
        );
      }).toList(growable: false),
    );
  }
}

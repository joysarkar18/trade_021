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
import 'package:trade_021/features/portfolio/presentation/bloc/portfolio_bloc.dart';
import 'package:trade_021/features/portfolio/presentation/bloc/portfolio_event.dart';
import 'package:trade_021/features/portfolio/presentation/bloc/portfolio_state.dart';
import 'package:trade_021/features/portfolio/presentation/widgets/holding_row.dart';
import 'package:trade_021/features/portfolio/presentation/widgets/holdings_sort_sheet.dart';
import 'package:trade_021/features/portfolio/presentation/widgets/portfolio_empty_state.dart';
import 'package:trade_021/features/portfolio/presentation/widgets/portfolio_summary_card.dart';
import 'package:trade_021/routes/app_routes.dart';

/// Portfolio tab presenting aggregate holdings summary, live sorted holding
/// cards backed by [MarketDataRepository], and quick Buy/Sell execution.
class PortfolioPage extends StatelessWidget {
  const PortfolioPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider<PortfolioBloc>(
      create: (_) => sl<PortfolioBloc>()..add(const PortfolioRestored()),
      child: const PortfolioView(),
    );
  }
}

class PortfolioView extends StatelessWidget {
  const PortfolioView({super.key});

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

  Future<void> _openOrderTicket(BuildContext context, String symbol) async {
    final catalog = sl<InstrumentCatalog>();
    final instrument = catalog.findBySymbol(symbol);
    if (instrument == null) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(content: Text('Instrument "$symbol" is unavailable.')),
        );
      return;
    }

    final order = await OrderTicketSheet.show(
      context,
      instrument: instrument,
      marketData: sl<MarketDataRepository>(),
      tradingRepository: sl<TradingRepository>(),
      initialSide: OrderSide.buy,
    );

    if (!context.mounted || order == null) return;
    context.read<PortfolioBloc>().add(const PortfolioRefreshRequested());

    final sideLabel = order.side == OrderSide.buy ? 'Bought' : 'Sold';
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            '$sideLabel ${order.quantity} ${order.symbol} @ ${MoneyFormatter.formatPaise(order.executionPricePaise)}',
          ),
        ),
      );
  }

  Future<void> _openSortSheet(
    BuildContext context,
    PortfolioBloc bloc,
    PortfolioState state,
  ) async {
    final chosen = await HoldingsSortSheet.show(
      context,
      currentSort: state.sort,
    );
    if (chosen != null) {
      bloc.add(PortfolioSortChanged(chosen));
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bloc = context.read<PortfolioBloc>();
    final tradingRepository = sl<TradingRepository>();
    final marketData = sl<MarketDataRepository>();
    final catalog = sl<InstrumentCatalog>();

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: isDark ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark,
      child: Scaffold(
        backgroundColor: colors.background,
        body: SafeArea(
          bottom: false,
          child: BlocBuilder<PortfolioBloc, PortfolioState>(
            builder: (context, state) {
              return RefreshIndicator(
                color: colors.accentText,
                onRefresh: () async {
                  bloc.add(const PortfolioRefreshRequested());
                },
                child: CustomScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  slivers: [
                    SliverPadding(
                      padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                      sliver: SliverToBoxAdapter(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Center(
                              child: Text(
                                'Portfolio',
                                style: context.textStyles.headlineMedium
                                    ?.copyWith(fontSize: 22),
                              ),
                            ),
                            const SizedBox(height: 14),
                            PortfolioSummaryCard(
                              summaryNotifier: bloc.summaryNotifier,
                            ),
                            const SizedBox(height: 18),
                            if (!state.isPortfolioEmpty)
                              _HoldingsHeaderBar(
                                count: state.totalHoldingsCount,
                                sortLabel: state.sort.label,
                                onSortTap: () =>
                                    _openSortSheet(context, bloc, state),
                              ),
                            if (!state.isPortfolioEmpty)
                              const SizedBox(height: 10),
                          ],
                        ),
                      ),
                    ),
                    if (state.status == PortfolioLoadStatus.initial)
                      const SliverFillRemaining(
                        hasScrollBody: false,
                        child: Center(
                          child: Padding(
                            padding: EdgeInsets.only(bottom: 100),
                            child: CircularProgressIndicator(),
                          ),
                        ),
                      )
                    else if (state.isPortfolioEmpty)
                      SliverFillRemaining(
                        hasScrollBody: false,
                        child: Padding(
                          padding: const EdgeInsets.only(bottom: 90),
                          child: PortfolioEmptyState(
                            onExploreTap: () => _exploreStocks(context),
                          ),
                        ),
                      )
                    else
                      SliverPadding(
                        padding: const EdgeInsets.fromLTRB(16, 2, 16, 110),
                        sliver: ValueListenableBuilder<TradingState>(
                          valueListenable: tradingRepository.state,
                          builder: (context, tradingState, _) {
                            return SliverList.separated(
                              itemCount: state.sortedSymbols.length,
                              separatorBuilder: (_, _) =>
                                  const SizedBox(height: 8),
                              itemBuilder: (context, index) {
                                final symbol = state.sortedSymbols[index];
                                final holding = tradingState.holdings[symbol];
                                if (holding == null) {
                                  return const SizedBox.shrink();
                                }
                                return HoldingRow(
                                  key: ValueKey(symbol),
                                  holding: holding,
                                  instrument: catalog.findBySymbol(symbol),
                                  marketData: marketData,
                                  onTap: () =>
                                      _openOrderTicket(context, symbol),
                                );
                              },
                            );
                          },
                        ),
                      ),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

class _HoldingsHeaderBar extends StatelessWidget {
  final int count;
  final String sortLabel;
  final VoidCallback onSortTap;

  const _HoldingsHeaderBar({
    required this.count,
    required this.sortLabel,
    required this.onSortTap,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Row(
      children: [
        Text(
          'Holdings ($count)',
          style: context.textStyles.headlineMedium?.copyWith(fontSize: 16),
        ),
        const Spacer(),
        Material(
          color: AppColors.transparent,
          child: InkWell(
            key: const ValueKey('portfolio_sort_button'),
            onTap: onSortTap,
            borderRadius: BorderRadius.circular(18),
            child: Container(
              constraints: const BoxConstraints(minHeight: 36),
              padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
              decoration: BoxDecoration(
                color: colors.surface,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: colors.border),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.swap_vert_rounded,
                    size: 15,
                    color: colors.accentText,
                  ),
                  const SizedBox(width: 5),
                  Text(
                    sortLabel,
                    style: AppTypography.labelSmall.copyWith(
                      fontSize: 11.5,
                      color: colors.textPrimary,
                    ),
                  ),
                  const SizedBox(width: 3),
                  Icon(
                    Icons.keyboard_arrow_down_rounded,
                    size: 15,
                    color: colors.textSecondary,
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

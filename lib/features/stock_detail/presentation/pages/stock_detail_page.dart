import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:trade_021/core/dependency_injection/injection_container.dart';
import 'package:trade_021/core/instruments/instrument_catalog.dart';
import 'package:trade_021/core/instruments/instrument_definition.dart';
import 'package:trade_021/core/market_data/market_data_repository.dart';
import 'package:trade_021/core/market_data/stock_quote.dart';
import 'package:trade_021/core/money/money_formatter.dart';
import 'package:trade_021/core/themes/app_colors.dart';
import 'package:trade_021/core/themes/app_typography.dart';
import 'package:trade_021/core/trading/order_ticket_sheet.dart';
import 'package:trade_021/core/trading/trading_repository.dart';
import 'package:trade_021/features/stock_detail/domain/entities/stock_candle.dart';
import 'package:trade_021/features/stock_detail/presentation/bloc/stock_detail_cubit.dart';
import 'package:trade_021/features/stock_detail/presentation/bloc/stock_detail_state.dart';
import 'package:trade_021/features/stock_detail/presentation/widgets/candlestick_chart.dart';
import 'package:trade_021/features/stock_detail/presentation/widgets/stock_detail_sections.dart';
import 'package:trade_021/features/watchlist/domain/entities/watchlist.dart';
import 'package:trade_021/features/watchlist/domain/repositories/watchlist_repository.dart';
import 'package:trade_021/features/watchlist/presentation/widgets/watchlist_save_sheet.dart';
import 'package:trade_021/routes/app_routes.dart';
import 'package:trade_021/shared/widgets/stock_logo.dart';

/// Chart-first instrument detail screen with pinch-to-zoom candlesticks,
/// timeframe switching, concise day stats, and sticky Buy/Sell controls.
class StockDetailPage extends StatelessWidget {
  final String symbol;

  const StockDetailPage({
    super.key,
    required this.symbol,
  });

  @override
  Widget build(BuildContext context) {
    final catalog = sl<InstrumentCatalog>();
    final normalized = symbol.trim().toUpperCase();
    if (!catalog.contains(normalized)) {
      return Scaffold(
        appBar: AppBar(title: Text(normalized)),
        body: Center(
          child: Text('Instrument "$normalized" not found.'),
        ),
      );
    }

    final instrument = catalog.getBySymbol(normalized);
    final marketData = sl<MarketDataRepository>();

    return BlocProvider<StockDetailCubit>(
      create: (_) => StockDetailCubit(
        instrument: instrument,
        marketData: marketData,
      ),
      child: _StockDetailView(instrument: instrument),
    );
  }
}

class _StockDetailView extends StatelessWidget {
  final InstrumentDefinition instrument;

  const _StockDetailView({required this.instrument});

  Future<void> _openOrderTicket(
    BuildContext context,
    OrderSide side,
  ) async {
    final marketData = sl<MarketDataRepository>();
    final tradingRepository = sl<TradingRepository>();

    final order = await OrderTicketSheet.show(
      context,
      instrument: instrument,
      marketData: marketData,
      tradingRepository: tradingRepository,
      initialSide: side,
    );

    if (!context.mounted || order == null) return;
    final sideLabel = order.side == OrderSide.buy ? 'Bought' : 'Sold';
    final router = GoRouter.maybeOf(context);
    final colors = context.colors;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            '$sideLabel ${order.quantity} ${order.symbol} @ ${MoneyFormatter.formatPaise(order.executionPricePaise)}',
          ),
          action: router == null
              ? null
              : SnackBarAction(
                  label: 'View Portfolio',
                  textColor: colors.accentText,
                  onPressed: () {
                    if (router.canPop()) {
                      router.pop();
                    }
                    router.goNamed(Names.portfolio);
                  },
                ),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final marketData = sl<MarketDataRepository>();
    final tradingRepository = sl<TradingRepository>();
    final watchlistRepository = sl<WatchlistRepository>();
    final chartHeight = math.min(
      380.0,
      math.max(290.0, MediaQuery.sizeOf(context).height * 0.43),
    );

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: isDark ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark,
      child: Scaffold(
        backgroundColor: colors.background,
        body: SafeArea(
          bottom: false,
          child: Column(
            children: [
              _DetailTopBar(
                instrument: instrument,
                watchlistRepository: watchlistRepository,
              ),
              Expanded(
                child: ValueListenableBuilder<StockQuote>(
                  valueListenable: marketData.quoteFor(instrument.symbol),
                  builder: (context, quote, _) {
                    return BlocBuilder<StockDetailCubit, StockDetailState>(
                      builder: (context, detailState) {
                        final cubit = context.read<StockDetailCubit>();
                        final isPositive = quote.changePaise >= 0;
                        final meta = CandleSeriesGenerator.buildMeta(
                          instrument: instrument,
                          quote: quote,
                          dayCandles: detailState.intradayCandles,
                        );

                        return SingleChildScrollView(
                          padding: const EdgeInsets.fromLTRB(12, 4, 12, 20),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 4,
                                ),
                                child: _LivePriceHeader(
                                  quote: quote,
                                  isPositive: isPositive,
                                ),
                              ),
                              const SizedBox(height: 12),
                              _ChartCard(
                                detailState: detailState,
                                quote: quote,
                                isPositive: isPositive,
                                chartHeight: chartHeight,
                                onScrubChanged: cubit.setVisibleScrubIndex,
                                onTimeframeSelected: cubit.selectTimeframe,
                                onToggleMode: cubit.toggleDisplayMode,
                                onZoomIn: cubit.zoomIn,
                                onZoomOut: cubit.zoomOut,
                                onResetZoom: cubit.resetZoom,
                                onPinchZoom: cubit.setViewportFromPinch,
                                onPanToStart: cubit.panViewportToStart,
                              ),
                              const SizedBox(height: 12),
                              PositionSummaryCard(
                                symbol: instrument.symbol,
                                quote: quote,
                                tradingRepository: tradingRepository,
                              ),
                              MarketStatsCard(
                                quote: quote,
                                meta: meta,
                              ),
                            ],
                          ),
                        );
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        ),
        bottomNavigationBar: _TradeActionFooter(
          onSellTap: () => _openOrderTicket(context, OrderSide.sell),
          onBuyTap: () => _openOrderTicket(context, OrderSide.buy),
        ),
      ),
    );
  }
}

class _DetailTopBar extends StatelessWidget {
  final InstrumentDefinition instrument;
  final WatchlistRepository watchlistRepository;

  const _DetailTopBar({
    required this.instrument,
    required this.watchlistRepository,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Padding(
      padding: const EdgeInsets.fromLTRB(8, 6, 10, 6),
      child: Row(
        children: [
          IconButton(
            tooltip: 'Back',
            onPressed: () {
              if (context.canPop()) {
                context.pop();
              } else {
                context.go('/home');
              }
            },
            icon: Icon(
              Icons.arrow_back_ios_new_rounded,
              size: 19,
              color: colors.textPrimary,
            ),
          ),
          StockLogo(instrument: instrument, size: 32),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  instrument.symbol,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.textStyles.titleMedium?.copyWith(
                    fontSize: 15,
                  ),
                ),
                Text(
                  instrument.displayName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.textStyles.bodySmall?.copyWith(
                    color: colors.textSecondary,
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          ),
          ValueListenableBuilder<WatchlistsSnapshot?>(
            valueListenable: watchlistRepository.snapshotListenable,
            builder: (context, snapshot, _) {
              final isBookmarked = snapshot?.watchlists.any(
                    (w) => w.symbols.contains(instrument.symbol),
                  ) ??
                  false;
              return IconButton(
                tooltip:
                    isBookmarked ? 'Saved in watchlist' : 'Add to watchlist',
                onPressed: () => WatchlistBookmarkHandler.handleTap(
                  context,
                  instrument: instrument,
                  repository: watchlistRepository,
                ),
                icon: Icon(
                  isBookmarked
                      ? Icons.bookmark_rounded
                      : Icons.bookmark_add_outlined,
                  size: 22,
                  color: isBookmarked ? colors.accentText : colors.textPrimary,
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}

class _LivePriceHeader extends StatelessWidget {
  final StockQuote quote;
  final bool isPositive;

  const _LivePriceHeader({
    required this.quote,
    required this.isPositive,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final deltaColor = isPositive ? colors.positive : colors.negative;
    final sign = isPositive ? '+' : '';

    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Text(
          MoneyFormatter.formatPaise(quote.lastPricePaise),
          style: AppTypography.numericLarge.copyWith(
            fontSize: 26,
            color: colors.textPrimary,
          ),
        ),
        const SizedBox(width: 10),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          decoration: BoxDecoration(
            color: deltaColor.withValues(alpha: 0.13),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Text(
            '${isPositive ? '▲' : '▼'} ${MoneyFormatter.formatSignedPaise(quote.changePaise)} ($sign${quote.changePercent.toStringAsFixed(2)}%)',
            style: AppTypography.numericMedium.copyWith(
              fontSize: 12,
              color: deltaColor,
            ),
          ),
        ),
      ],
    );
  }
}

class _ChartCard extends StatelessWidget {
  final StockDetailState detailState;
  final StockQuote quote;
  final bool isPositive;
  final double chartHeight;
  final ValueChanged<int?> onScrubChanged;
  final ValueChanged<ChartTimeframe> onTimeframeSelected;
  final VoidCallback onToggleMode;
  final VoidCallback onZoomIn;
  final VoidCallback onZoomOut;
  final VoidCallback onResetZoom;
  final ChartPinchCallback onPinchZoom;
  final ValueChanged<int> onPanToStart;

  const _ChartCard({
    required this.detailState,
    required this.quote,
    required this.isPositive,
    required this.chartHeight,
    required this.onScrubChanged,
    required this.onTimeframeSelected,
    required this.onToggleMode,
    required this.onZoomIn,
    required this.onZoomOut,
    required this.onResetZoom,
    required this.onPinchZoom,
    required this.onPanToStart,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final isCandleMode = detailState.displayMode == ChartDisplayMode.candles;

    return Container(
      padding: const EdgeInsets.fromLTRB(10, 12, 8, 12),
      decoration: BoxDecoration(
        color: colors.stockCardBackground,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: colors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CandleOhlcStrip(
            candle: detailState.activeCandle,
            timeframe: detailState.timeframe,
            isScrubbing: detailState.selectedCandleIndex != null,
          ),
          const SizedBox(height: 8),
          CandlestickChart(
            candles: detailState.visibleCandles,
            visibleStartIndex: detailState.visibleStartIndex,
            totalCandlesCount: detailState.candles.length,
            displayMode: detailState.displayMode,
            livePricePaise: quote.lastPricePaise,
            isDayPositive: isPositive,
            selectedIndex: detailState.visibleSelectedIndex,
            onScrubIndexChanged: onScrubChanged,
            onPinchZoom: onPinchZoom,
            onPanToStart: onPanToStart,
            onZoomIn: onZoomIn,
            onZoomOut: onZoomOut,
            onResetZoom: onResetZoom,
            height: chartHeight,
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: ChartTimeframe.values.map((tf) {
                    final selected = tf == detailState.timeframe;
                    return InkWell(
                      onTap: () => onTimeframeSelected(tf),
                      borderRadius: BorderRadius.circular(8),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: selected
                              ? colors.accent.withValues(alpha: 0.16)
                              : AppColors.transparent,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                            color: selected
                                ? colors.accent
                                : AppColors.transparent,
                          ),
                        ),
                        child: Text(
                          tf.label,
                          style: AppTypography.labelSmall.copyWith(
                            fontSize: 11.5,
                            fontWeight: selected
                                ? AppTypography.bold
                                : AppTypography.medium,
                            color: selected
                                ? colors.accentText
                                : colors.textSecondary,
                          ),
                        ),
                      ),
                    );
                  }).toList(growable: false),
                ),
              ),
              const SizedBox(width: 8),
              Tooltip(
                message: isCandleMode
                    ? 'Switch to line chart'
                    : 'Switch to candlestick chart',
                child: InkWell(
                  key: const ValueKey('chart_mode_toggle'),
                  onTap: onToggleMode,
                  borderRadius: BorderRadius.circular(9),
                  child: Container(
                    padding: const EdgeInsets.all(7),
                    decoration: BoxDecoration(
                      color: colors.surface,
                      borderRadius: BorderRadius.circular(9),
                      border: Border.all(color: colors.border),
                    ),
                    child: Icon(
                      isCandleMode
                          ? Icons.show_chart_rounded
                          : Icons.candlestick_chart_rounded,
                      size: 18,
                      color: colors.accentText,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _TradeActionFooter extends StatelessWidget {
  final VoidCallback onSellTap;
  final VoidCallback onBuyTap;

  const _TradeActionFooter({
    required this.onSellTap,
    required this.onBuyTap,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Container(
      decoration: BoxDecoration(
        color: colors.surface,
        border: Border(top: BorderSide(color: colors.border, width: 1)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
          child: Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  key: const ValueKey('stock_detail_sell_button'),
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size.fromHeight(48),
                    backgroundColor: colors.negative.withValues(alpha: 0.10),
                    side: BorderSide(color: colors.negative, width: 1.2),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  onPressed: onSellTap,
                  child: Text(
                    'SELL',
                    style: AppTypography.labelLarge.copyWith(
                      fontSize: 15,
                      fontWeight: AppTypography.bold,
                      color: colors.negative,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: ElevatedButton(
                  key: const ValueKey('stock_detail_buy_button'),
                  style: ElevatedButton.styleFrom(
                    minimumSize: const Size.fromHeight(48),
                    backgroundColor: colors.positive,
                    foregroundColor: AppColors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  onPressed: onBuyTap,
                  child: Text(
                    'BUY',
                    style: AppTypography.labelLarge.copyWith(
                      fontSize: 15,
                      fontWeight: AppTypography.bold,
                      color: AppColors.white,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:trade_021/core/instruments/instrument_definition.dart';
import 'package:trade_021/core/market_data/market_data_repository.dart';
import 'package:trade_021/core/market_data/stock_quote.dart';
import 'package:trade_021/features/stock_detail/domain/entities/stock_candle.dart';
import 'stock_detail_state.dart';

/// Manages chart timeframe, candle vs. line display mode, zoom/pan viewport,
/// interactive crosshair selection, and live rightmost-candle updates.
class StockDetailCubit extends Cubit<StockDetailState> {
  final InstrumentDefinition instrument;
  final MarketDataRepository marketData;

  final Map<ChartTimeframe, List<StockCandle>> _seriesCache = {};
  late final ValueListenable<StockQuote> _quoteListenable;

  StockDetailCubit({
    required this.instrument,
    required this.marketData,
  }) : super(const StockDetailState()) {
    _initialize();
  }

  int _defaultVisibleCountFor(ChartTimeframe timeframe, int totalLength) {
    final target = switch (timeframe) {
      ChartTimeframe.oneDay => 32,
      ChartTimeframe.oneWeek => 32,
      ChartTimeframe.oneMonth => 30,
      ChartTimeframe.threeMonths => 36,
      ChartTimeframe.oneYear => 42,
    };
    return target.clamp(1, math.max(1, totalLength));
  }

  void _initialize() {
    _quoteListenable = marketData.quoteFor(instrument.symbol);
    final initialQuote = _quoteListenable.value;
    final daySeries = _getOrGenerateSeries(
      ChartTimeframe.oneDay,
      initialQuote,
    );
    final defaultCount = _defaultVisibleCountFor(
      ChartTimeframe.oneDay,
      daySeries.length,
    );
    final start = math.max(0, daySeries.length - defaultCount);

    emit(
      StockDetailState(
        timeframe: ChartTimeframe.oneDay,
        displayMode: ChartDisplayMode.candles,
        candles: daySeries,
        intradayCandles: daySeries,
        visibleStartIndex: start,
        visibleCount: defaultCount,
        defaultVisibleCount: defaultCount,
      ),
    );
    _quoteListenable.addListener(_onLiveQuoteChanged);
  }

  List<StockCandle> _getOrGenerateSeries(
    ChartTimeframe timeframe,
    StockQuote quote,
  ) {
    return _seriesCache.putIfAbsent(
      timeframe,
      () => CandleSeriesGenerator.generate(
        instrument: instrument,
        quote: quote,
        timeframe: timeframe,
      ),
    );
  }

  void _onLiveQuoteChanged() {
    if (isClosed) return;
    final quote = marketData.latest(instrument.symbol);
    final updatedActive =
        _withLiveLastCandle(state.candles, quote.lastPricePaise);
    final updatedIntraday = state.timeframe == ChartTimeframe.oneDay
        ? updatedActive
        : _withLiveLastCandle(state.intradayCandles, quote.lastPricePaise);

    _seriesCache[state.timeframe] = updatedActive;
    _seriesCache[ChartTimeframe.oneDay] = updatedIntraday;

    emit(
      state.copyWith(
        candles: updatedActive,
        intradayCandles: updatedIntraday,
      ),
    );
  }

  List<StockCandle> _withLiveLastCandle(
    List<StockCandle> source,
    int livePricePaise,
  ) {
    if (source.isEmpty) return source;
    final updated = List<StockCandle>.of(source);
    final last = updated.last;
    updated[updated.length - 1] = last.copyWithLivePrice(
      livePricePaise,
      extraVolume: 42,
    );
    return List<StockCandle>.unmodifiable(updated);
  }

  void selectTimeframe(ChartTimeframe timeframe) {
    if (timeframe == state.timeframe) return;
    final quote = marketData.latest(instrument.symbol);
    final nextSeries = _withLiveLastCandle(
      _getOrGenerateSeries(timeframe, quote),
      quote.lastPricePaise,
    );
    _seriesCache[timeframe] = nextSeries;
    final defaultCount = _defaultVisibleCountFor(timeframe, nextSeries.length);
    final start = math.max(0, nextSeries.length - defaultCount);

    emit(
      state.copyWith(
        timeframe: timeframe,
        candles: nextSeries,
        visibleStartIndex: start,
        visibleCount: defaultCount,
        defaultVisibleCount: defaultCount,
        selectedCandleIndex: () => null,
      ),
    );
  }

  void toggleDisplayMode() {
    final nextMode = state.displayMode == ChartDisplayMode.candles
        ? ChartDisplayMode.line
        : ChartDisplayMode.candles;
    emit(state.copyWith(displayMode: nextMode));
  }

  void zoomIn() {
    if (!state.canZoomIn) return;
    final nextCount = math.max(
      StockDetailState.minVisibleCandles,
      (state.visibleCount * 0.72).round(),
    );
    if (nextCount == state.visibleCount) return;
    _applyZoomCount(
      nextCount: nextCount,
      anchorRatio: _defaultAnchorRatio(),
    );
  }

  void zoomOut() {
    if (!state.canZoomOut) return;
    final nextCount = math.min(
      state.candles.length,
      math.max(state.visibleCount + 4, (state.visibleCount * 1.38).round()),
    );
    if (nextCount == state.visibleCount) return;
    _applyZoomCount(
      nextCount: nextCount,
      anchorRatio: _defaultAnchorRatio(),
    );
  }

  void resetZoom() {
    if (state.candles.isEmpty) return;
    final count = state.defaultVisibleCount.clamp(1, state.candles.length);
    final start = math.max(0, state.candles.length - count);
    emit(
      state.copyWith(
        visibleStartIndex: start,
        visibleCount: count,
        selectedCandleIndex: () => null,
      ),
    );
  }

  /// Applies continuous pinch-zoom from [CandlestickChart] anchored to [focalRatio].
  void setViewportFromPinch({
    required int baseStartIndex,
    required int baseVisibleCount,
    required double scale,
    required double focalRatio,
  }) {
    if (state.candles.isEmpty || scale <= 0) return;
    final clampedRatio = focalRatio.clamp(0.0, 1.0);
    final maxCandles = state.candles.length;
    final minCandles = math.min(StockDetailState.minVisibleCandles, maxCandles);
    final nextCount = (baseVisibleCount / scale).round().clamp(minCandles, maxCandles);

    final focalCandle = baseStartIndex + (baseVisibleCount * clampedRatio);
    final rawStart = (focalCandle - (nextCount * clampedRatio)).round();
    final maxStart = math.max(0, maxCandles - nextCount);
    final nextStart = rawStart.clamp(0, maxStart);

    if (nextStart == state.visibleStartIndex && nextCount == state.visibleCount) {
      return;
    }

    emit(
      state.copyWith(
        visibleStartIndex: nextStart,
        visibleCount: nextCount,
        selectedCandleIndex: () => null,
      ),
    );
  }

  /// Shifts the visible candle window from horizontal pan gestures.
  void panViewportToStart(int startIndex) {
    if (state.candles.isEmpty) return;
    final maxStart = math.max(0, state.candles.length - state.visibleCount);
    final clamped = startIndex.clamp(0, maxStart);
    if (clamped == state.visibleStartIndex) return;
    emit(
      state.copyWith(
        visibleStartIndex: clamped,
        selectedCandleIndex: () => null,
      ),
    );
  }

  double _defaultAnchorRatio() {
    // Keep right edge anchored when user is viewing the live edge.
    final isAtRightEdge =
        state.visibleStartIndex + state.visibleCount >= state.candles.length;
    return isAtRightEdge ? 1.0 : 0.5;
  }

  void _applyZoomCount({
    required int nextCount,
    required double anchorRatio,
  }) {
    final maxCandles = state.candles.length;
    final minCandles = math.min(StockDetailState.minVisibleCandles, maxCandles);
    final int clampedCount = nextCount.clamp(minCandles, maxCandles).toInt();
    final anchorCandle =
        state.visibleStartIndex + (state.visibleCount * anchorRatio);
    final rawStart = (anchorCandle - (clampedCount * anchorRatio)).round();
    final maxStart = math.max(0, maxCandles - clampedCount);
    final int nextStart = rawStart.clamp(0, maxStart).toInt();

    emit(
      state.copyWith(
        visibleStartIndex: nextStart,
        visibleCount: clampedCount,
        selectedCandleIndex: () => null,
      ),
    );
  }

  /// Receives an index within [visibleCandles] and maps it to [candles].
  void setVisibleScrubIndex(int? localIndex) {
    if (localIndex == null || state.candles.isEmpty) {
      if (state.selectedCandleIndex != null) {
        emit(state.copyWith(selectedCandleIndex: () => null));
      }
      return;
    }
    final maxStart = math.max(0, state.candles.length - state.visibleCount);
    final safeStart = state.visibleStartIndex.clamp(0, maxStart);
    final globalIndex = (safeStart + localIndex).clamp(0, state.candles.length - 1);
    if (globalIndex == state.selectedCandleIndex) return;
    emit(state.copyWith(selectedCandleIndex: () => globalIndex));
  }

  @override
  Future<void> close() {
    _quoteListenable.removeListener(_onLiveQuoteChanged);
    return super.close();
  }
}

import 'dart:math' as math;

import 'package:equatable/equatable.dart';
import 'package:trade_021/features/stock_detail/domain/entities/stock_candle.dart';

final class StockDetailState extends Equatable {
  static const int minVisibleCandles = 10;

  final ChartTimeframe timeframe;
  final ChartDisplayMode displayMode;
  final List<StockCandle> candles;
  final List<StockCandle> intradayCandles;
  final int visibleStartIndex;
  final int visibleCount;
  final int defaultVisibleCount;
  final int? selectedCandleIndex;

  const StockDetailState({
    this.timeframe = ChartTimeframe.oneDay,
    this.displayMode = ChartDisplayMode.candles,
    this.candles = const [],
    this.intradayCandles = const [],
    this.visibleStartIndex = 0,
    this.visibleCount = 32,
    this.defaultVisibleCount = 32,
    this.selectedCandleIndex,
  });

  List<StockCandle> get visibleCandles {
    if (candles.isEmpty) return const [];
    final clampedCount = visibleCount.clamp(1, candles.length);
    final maxStart = math.max(0, candles.length - clampedCount);
    final safeStart = visibleStartIndex.clamp(0, maxStart);
    return candles.sublist(safeStart, safeStart + clampedCount);
  }

  int? get visibleSelectedIndex {
    final idx = selectedCandleIndex;
    if (idx == null || candles.isEmpty) return null;
    final clampedCount = visibleCount.clamp(1, candles.length);
    final maxStart = math.max(0, candles.length - clampedCount);
    final safeStart = visibleStartIndex.clamp(0, maxStart);
    final local = idx - safeStart;
    if (local < 0 || local >= clampedCount) return null;
    return local;
  }

  StockCandle? get activeCandle {
    if (candles.isEmpty) return null;
    final idx = selectedCandleIndex;
    if (idx != null && idx >= 0 && idx < candles.length) {
      return candles[idx];
    }
    return candles.last;
  }

  bool get canZoomIn =>
      candles.length > minVisibleCandles && visibleCount > minVisibleCandles;

  bool get canZoomOut => visibleCount < candles.length;

  double get zoomMultiplier {
    if (visibleCount <= 0 || defaultVisibleCount <= 0) return 1.0;
    return defaultVisibleCount / visibleCount;
  }

  bool get isDefaultViewport {
    if (candles.isEmpty) return true;
    final expectedCount = defaultVisibleCount.clamp(1, candles.length);
    final expectedStart = math.max(0, candles.length - expectedCount);
    return visibleCount == expectedCount && visibleStartIndex == expectedStart;
  }

  StockDetailState copyWith({
    ChartTimeframe? timeframe,
    ChartDisplayMode? displayMode,
    List<StockCandle>? candles,
    List<StockCandle>? intradayCandles,
    int? visibleStartIndex,
    int? visibleCount,
    int? defaultVisibleCount,
    int? Function()? selectedCandleIndex,
  }) {
    return StockDetailState(
      timeframe: timeframe ?? this.timeframe,
      displayMode: displayMode ?? this.displayMode,
      candles: candles ?? this.candles,
      intradayCandles: intradayCandles ?? this.intradayCandles,
      visibleStartIndex: visibleStartIndex ?? this.visibleStartIndex,
      visibleCount: visibleCount ?? this.visibleCount,
      defaultVisibleCount: defaultVisibleCount ?? this.defaultVisibleCount,
      selectedCandleIndex: selectedCandleIndex != null
          ? selectedCandleIndex()
          : this.selectedCandleIndex,
    );
  }

  @override
  List<Object?> get props => [
        timeframe,
        displayMode,
        candles,
        intradayCandles,
        visibleStartIndex,
        visibleCount,
        defaultVisibleCount,
        selectedCandleIndex,
      ];
}

import 'dart:math' as math;

import 'package:equatable/equatable.dart';
import 'package:trade_021/core/instruments/instrument_definition.dart';
import 'package:trade_021/core/market_data/stock_quote.dart';

enum ChartTimeframe {
  oneDay('1D'),
  oneWeek('1W'),
  oneMonth('1M'),
  threeMonths('3M'),
  oneYear('1Y');

  final String label;
  const ChartTimeframe(this.label);
}

enum ChartDisplayMode {
  candles,
  line,
}

/// Single OHLCV candlestick bar stored with integer paise prices.
class StockCandle extends Equatable {
  final DateTime timestamp;
  final int openPaise;
  final int highPaise;
  final int lowPaise;
  final int closePaise;
  final int volume;

  const StockCandle({
    required this.timestamp,
    required this.openPaise,
    required this.highPaise,
    required this.lowPaise,
    required this.closePaise,
    required this.volume,
  });

  bool get isBullish => closePaise >= openPaise;

  StockCandle copyWithLivePrice(int livePricePaise, {int? extraVolume}) {
    return StockCandle(
      timestamp: timestamp,
      openPaise: openPaise,
      highPaise: math.max(highPaise, livePricePaise),
      lowPaise: math.min(lowPaise, livePricePaise),
      closePaise: livePricePaise,
      volume: volume + (extraVolume ?? 0),
    );
  }

  @override
  List<Object> get props => [
        timestamp,
        openPaise,
        highPaise,
        lowPaise,
        closePaise,
        volume,
      ];
}

/// Snapshot of deterministic market depth & fundamentals for the detail screen.
class StockMarketMeta {
  final int dayOpenPaise;
  final int dayHighPaise;
  final int dayLowPaise;
  final int week52HighPaise;
  final int week52LowPaise;
  final int totalVolume;
  final int marketCapCrores;
  final double peRatio;
  final double dividendYield;

  const StockMarketMeta({
    required this.dayOpenPaise,
    required this.dayHighPaise,
    required this.dayLowPaise,
    required this.week52HighPaise,
    required this.week52LowPaise,
    required this.totalVolume,
    required this.marketCapCrores,
    required this.peRatio,
    required this.dividendYield,
  });
}

/// Generates deterministic, integer-paise OHLCV candle series per symbol and
/// timeframe so every stock displays realistic, smooth candles immediately.
class CandleSeriesGenerator {
  const CandleSeriesGenerator._();

  static List<StockCandle> generate({
    required InstrumentDefinition instrument,
    required StockQuote quote,
    required ChartTimeframe timeframe,
  }) {
    final barCount = switch (timeframe) {
      ChartTimeframe.oneDay => 64,
      ChartTimeframe.oneWeek => 60,
      ChartTimeframe.oneMonth => 60,
      ChartTimeframe.threeMonths => 72,
      ChartTimeframe.oneYear => 84,
    };

    final stepDuration = switch (timeframe) {
      ChartTimeframe.oneDay => const Duration(minutes: 10),
      ChartTimeframe.oneWeek => const Duration(hours: 4),
      ChartTimeframe.oneMonth => const Duration(days: 1),
      ChartTimeframe.threeMonths => const Duration(days: 2),
      ChartTimeframe.oneYear => const Duration(days: 7),
    };

    final volatilityBps = switch (timeframe) {
      ChartTimeframe.oneDay => 42,
      ChartTimeframe.oneWeek => 85,
      ChartTimeframe.oneMonth => 135,
      ChartTimeframe.threeMonths => 195,
      ChartTimeframe.oneYear => 280,
    };

    final anchorStartRatio = switch (timeframe) {
      ChartTimeframe.oneDay => 0.996,
      ChartTimeframe.oneWeek => 0.978,
      ChartTimeframe.oneMonth => 0.945,
      ChartTimeframe.threeMonths => 0.895,
      ChartTimeframe.oneYear => 0.815,
    };

    final seed = instrument.symbol.codeUnits.fold<int>(
      17 + timeframe.index * 97,
      (acc, code) => acc * 31 + code,
    );
    final rng = math.Random(seed);

    final targetEnd = quote.lastPricePaise;
    final baseStart = timeframe == ChartTimeframe.oneDay
        ? quote.previousClosePaise
        : (quote.previousClosePaise * anchorStartRatio).round();

    // Build closes that smoothly wander and converge onto targetEnd.
    final closes = <int>[];
    var current = baseStart.toDouble();
    for (var i = 0; i < barCount; i++) {
      final progress = (i + 1) / barCount;
      final guidedTarget =
          baseStart + (targetEnd - baseStart) * progress;
      final maxMove = math.max(100.0, current * volatilityBps / 10000.0);
      final randomShock = (rng.nextDouble() - 0.48) * maxMove * 1.4;
      final pull = (guidedTarget - current) * 0.42;
      current = math.max(100.0, current + pull + randomShock);
      closes.add(current.round());
    }
    closes[barCount - 1] = targetEnd;

    final now = DateTime.now();
    final candles = <StockCandle>[];
    var prevClose = baseStart;

    for (var i = 0; i < barCount; i++) {
      final open = prevClose;
      final close = closes[i];
      final rangeBase = math.max(100, (math.max(open, close) * volatilityBps) ~/ 14000);
      final upperWick = (rng.nextDouble() * rangeBase).round() + 50;
      final lowerWick = (rng.nextDouble() * rangeBase).round() + 50;

      final high = math.max(open, close) + upperWick;
      final low = math.max(100, math.min(open, close) - lowerWick);
      final bodyRatio = (close - open).abs() / math.max(1, open);
      final baseVol = 18000 + (seed % 7) * 6500;
      final volume = (baseVol * (0.6 + rng.nextDouble() + bodyRatio * 24)).round();

      final barTime = now.subtract(stepDuration * (barCount - 1 - i));
      candles.add(
        StockCandle(
          timestamp: barTime,
          openPaise: open,
          highPaise: high,
          lowPaise: low,
          closePaise: close,
          volume: volume,
        ),
      );
      prevClose = close;
    }

    return candles;
  }

  static StockMarketMeta buildMeta({
    required InstrumentDefinition instrument,
    required StockQuote quote,
    required List<StockCandle> dayCandles,
  }) {
    final open = dayCandles.isNotEmpty
        ? dayCandles.first.openPaise
        : quote.previousClosePaise;
    var dayHigh = quote.lastPricePaise;
    var dayLow = quote.lastPricePaise;
    var volume = 0;

    for (final c in dayCandles) {
      dayHigh = math.max(dayHigh, c.highPaise);
      dayLow = math.min(dayLow, c.lowPaise);
      volume += c.volume;
    }

    final hash = instrument.symbol.codeUnits.fold<int>(
      13,
      (acc, c) => acc * 17 + c,
    );
    final highFactor = 1.14 + (hash % 11) * 0.015;
    final lowFactor = 0.72 + (hash % 9) * 0.014;
    final week52High = math.max(dayHigh, (quote.previousClosePaise * highFactor).round());
    final week52Low = math.min(
      dayLow,
      math.max(100, (quote.previousClosePaise * lowFactor).round()),
    );

    final marketCap = 145000 + (hash % 18) * 92500;
    final pe = 18.4 + (hash % 23) * 1.15;
    final divYield = 0.45 + (hash % 8) * 0.35;

    return StockMarketMeta(
      dayOpenPaise: open,
      dayHighPaise: dayHigh,
      dayLowPaise: dayLow,
      week52HighPaise: week52High,
      week52LowPaise: week52Low,
      totalVolume: volume,
      marketCapCrores: marketCap,
      peRatio: double.parse(pe.toStringAsFixed(1)),
      dividendYield: double.parse(divYield.toStringAsFixed(2)),
    );
  }
}

import 'package:flutter/foundation.dart';
import 'package:trade_021/core/instruments/instrument_catalog.dart';
import 'stock_quote.dart';

/// Main-isolate authoritative store of latest quotes and per-symbol [ValueNotifier]s.
class MarketDataRepository {
  static const int _maxSparklinePoints = 16;

  final Map<String, ValueNotifier<StockQuote>> _quotes = {};
  final Map<String, ValueNotifier<MarketIndexQuote>> _indices = {};
  final List<String> _orderedSymbols = [];

  MarketDataRepository({required InstrumentCatalog catalog}) {
    final now = DateTime.now();
    for (final instrument in catalog.all) {
      final sparkline = _seedSparkline(
        previousClose: instrument.previousClosePaise,
        initialPrice: instrument.initialPricePaise,
      );
      registerInitialQuote(
        StockQuote(
          symbol: instrument.symbol,
          lastPricePaise: instrument.initialPricePaise,
          previousClosePaise: instrument.previousClosePaise,
          sequence: 0,
          updatedAt: now,
          direction: instrument.initialPricePaise >= instrument.previousClosePaise
              ? PriceDirection.up
              : PriceDirection.down,
          recentPricesPaise: sparkline,
        ),
      );
    }

    _indices['NIFTY50'] = ValueNotifier<MarketIndexQuote>(
      const MarketIndexQuote(
        id: 'NIFTY50',
        label: 'NIFTY 50',
        valueHundredths: 2485050,
        previousCloseHundredths: 2472510,
        sequence: 0,
      ),
    );
    _indices['SENSEX'] = ValueNotifier<MarketIndexQuote>(
      const MarketIndexQuote(
        id: 'SENSEX',
        label: 'SENSEX',
        valueHundredths: 8125080,
        previousCloseHundredths: 8086560,
        sequence: 0,
      ),
    );
  }

  List<String> get symbols => List<String>.unmodifiable(_orderedSymbols);

  void registerInitialQuote(StockQuote quote) {
    if (_quotes.containsKey(quote.symbol)) {
      throw StateError('Duplicate symbol in MarketDataRepository: ${quote.symbol}');
    }
    _quotes[quote.symbol] = ValueNotifier<StockQuote>(quote);
    _orderedSymbols.add(quote.symbol);
  }

  ValueListenable<StockQuote> quoteFor(String symbol) {
    final notifier = _quotes[symbol];
    if (notifier == null) {
      throw ArgumentError.value(symbol, 'symbol', 'Unknown instrument');
    }
    return notifier;
  }

  ValueListenable<StockQuote>? maybeQuoteFor(String symbol) => _quotes[symbol];

  StockQuote latest(String symbol) {
    final notifier = _quotes[symbol];
    if (notifier == null) {
      throw ArgumentError.value(symbol, 'symbol', 'Unknown instrument');
    }
    return notifier.value;
  }

  StockQuote? maybeLatest(String symbol) => _quotes[symbol]?.value;

  ValueListenable<MarketIndexQuote> indexFor(String id) {
    final notifier = _indices[id];
    if (notifier == null) {
      throw ArgumentError.value(id, 'id', 'Unknown market index');
    }
    return notifier;
  }

  List<MarketIndexQuote> initialIndexSeeds() =>
      _indices.values.map((n) => n.value).toList(growable: false);

  /// Applies only changed, strictly newer quotes from a worker batch.
  int applyBatch({
    required Iterable<StockQuote> stockUpdates,
    Iterable<MarketIndexQuote> indexUpdates = const [],
  }) {
    var appliedCount = 0;

    for (final quote in stockUpdates) {
      final notifier = _quotes[quote.symbol];
      if (notifier == null) continue;
      final current = notifier.value;
      if (quote.sequence <= current.sequence) continue;

      final history = List<int>.of(current.recentPricesPaise)
        ..add(quote.lastPricePaise);
      if (history.length > _maxSparklinePoints) {
        history.removeAt(0);
      }

      notifier.value = quote.copyWith(
        recentPricesPaise: List<int>.unmodifiable(history),
      );
      appliedCount++;
    }

    for (final index in indexUpdates) {
      final notifier = _indices[index.id];
      if (notifier == null) continue;
      if (index.sequence <= notifier.value.sequence) continue;
      notifier.value = index;
    }

    return appliedCount;
  }

  List<int> _seedSparkline({
    required int previousClose,
    required int initialPrice,
  }) {
    final points = <int>[];
    final diff = initialPrice - previousClose;
    const steps = 12;
    for (var i = 0; i < steps; i++) {
      final progress = i / (steps - 1);
      // Gentle realistic wave from previousClose to initialPrice.
      final wobble = ((i % 3) - 1) * (previousClose ~/ 450);
      final value =
          previousClose + (diff * progress).round() + (i == steps - 1 ? 0 : wobble);
      points.add(value);
    }
    return List<int>.unmodifiable(points);
  }

  void dispose() {
    for (final notifier in _quotes.values) {
      notifier.dispose();
    }
    for (final notifier in _indices.values) {
      notifier.dispose();
    }
    _quotes.clear();
    _indices.clear();
    _orderedSymbols.clear();
  }
}

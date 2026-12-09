/// Direction of the latest simulated price move compared to the prior quote.
enum PriceDirection { up, down, unchanged }

/// Immutable quote snapshot for a single stock symbol.
class StockQuote {
  final String symbol;
  final int lastPricePaise;
  final int previousClosePaise;
  final int sequence;
  final DateTime updatedAt;
  final PriceDirection direction;
  final List<int> recentPricesPaise;

  const StockQuote({
    required this.symbol,
    required this.lastPricePaise,
    required this.previousClosePaise,
    required this.sequence,
    required this.updatedAt,
    required this.direction,
    required this.recentPricesPaise,
  });

  int get changePaise => lastPricePaise - previousClosePaise;

  /// Display-only daily percentage change. Never use for money math.
  double get changePercent =>
      previousClosePaise == 0 ? 0.0 : (changePaise / previousClosePaise) * 100.0;

  StockQuote copyWith({
    int? lastPricePaise,
    int? sequence,
    DateTime? updatedAt,
    PriceDirection? direction,
    List<int>? recentPricesPaise,
  }) {
    return StockQuote(
      symbol: symbol,
      lastPricePaise: lastPricePaise ?? this.lastPricePaise,
      previousClosePaise: previousClosePaise,
      sequence: sequence ?? this.sequence,
      updatedAt: updatedAt ?? this.updatedAt,
      direction: direction ?? this.direction,
      recentPricesPaise: recentPricesPaise ?? this.recentPricesPaise,
    );
  }
}

/// Immutable snapshot for a non-tradable benchmark index (e.g., NIFTY 50, SENSEX).
class MarketIndexQuote {
  final String id;
  final String label;
  final int valueHundredths;
  final int previousCloseHundredths;
  final int sequence;

  const MarketIndexQuote({
    required this.id,
    required this.label,
    required this.valueHundredths,
    required this.previousCloseHundredths,
    required this.sequence,
  });

  int get changeHundredths => valueHundredths - previousCloseHundredths;

  double get changePercent => previousCloseHundredths == 0
      ? 0.0
      : (changeHundredths / previousCloseHundredths) * 100.0;
}

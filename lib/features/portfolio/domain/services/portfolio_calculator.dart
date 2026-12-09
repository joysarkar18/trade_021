import 'package:trade_021/core/market_data/market_data_repository.dart';
import 'package:trade_021/core/trading/trading_repository.dart';
import '../entities/portfolio_snapshot.dart';
import '../entities/portfolio_sort.dart';

/// Pure integer-paise calculator for per-holding metrics, portfolio totals,
/// and stable symbol-tie-broken sorting.
class PortfolioCalculator {
  const PortfolioCalculator._();

  /// Computes return in integer basis points (`392` = `+3.92%`).
  ///
  /// Returns `0` cleanly when [investedPaise] is zero or negative.
  static int computePnlBasisPoints({
    required int pnlPaise,
    required int investedPaise,
  }) {
    if (investedPaise <= 0) return 0;
    return ((pnlPaise * 10000) / investedPaise).round();
  }

  /// Derives display values for a single [HoldingPosition] using integer paise.
  static HoldingViewData computeHolding({
    required HoldingPosition holding,
    required int ltpPaise,
    bool hasLiveQuote = true,
  }) {
    final investedValuePaise = holding.costBasisPaise;
    final currentValuePaise = ltpPaise * holding.quantity;
    final pnlPaise = currentValuePaise - investedValuePaise;
    final pnlBasisPoints = computePnlBasisPoints(
      pnlPaise: pnlPaise,
      investedPaise: investedValuePaise,
    );

    return HoldingViewData(
      symbol: holding.symbol,
      quantity: holding.quantity,
      averageCostPaise: holding.averageCostPaise,
      ltpPaise: ltpPaise,
      investedValuePaise: investedValuePaise,
      currentValuePaise: currentValuePaise,
      pnlPaise: pnlPaise,
      pnlBasisPoints: pnlBasisPoints,
      hasLiveQuote: hasLiveQuote,
    );
  }

  /// Computes aggregate summary and sorted [HoldingViewData] list from [tradingState]
  /// and the centralized [marketData] repository.
  static PortfolioSummary computeSummary({
    required TradingState tradingState,
    required MarketDataRepository marketData,
    required PortfolioSort sort,
  }) {
    if (tradingState.holdings.isEmpty) {
      return PortfolioSummary.empty(
        availableBalancePaise: tradingState.walletBalancePaise,
      );
    }

    final derived = <HoldingViewData>[];
    var totalInvested = 0;
    var totalCurrent = 0;

    for (final holding in tradingState.holdings.values) {
      if (holding.quantity <= 0) continue;
      final quote = marketData.maybeLatest(holding.symbol);
      final hasLive = quote != null;
      final ltpPaise = quote?.lastPricePaise ?? holding.averageCostPaise;

      final view = computeHolding(
        holding: holding,
        ltpPaise: ltpPaise,
        hasLiveQuote: hasLive,
      );
      totalInvested += view.investedValuePaise;
      totalCurrent += view.currentValuePaise;
      derived.add(view);
    }

    final totalPnl = totalCurrent - totalInvested;
    final totalPnlBps = computePnlBasisPoints(
      pnlPaise: totalPnl,
      investedPaise: totalInvested,
    );

    return PortfolioSummary(
      totalInvestedPaise: totalInvested,
      currentValuePaise: totalCurrent,
      totalPnlPaise: totalPnl,
      totalPnlBasisPoints: totalPnlBps,
      availableBalancePaise: tradingState.walletBalancePaise,
      holdings: sortHoldings(derived, sort),
    );
  }

  /// Sorts holdings according to [sort] with canonical [symbol] as deterministic
  /// tie-breaker so rows never flicker on equal values.
  static List<HoldingViewData> sortHoldings(
    List<HoldingViewData> items,
    PortfolioSort sort,
  ) {
    final sorted = List<HoldingViewData>.of(items);
    sorted.sort((a, b) {
      final cmp = switch (sort) {
        PortfolioSort.pnlHighToLow => b.pnlPaise.compareTo(a.pnlPaise),
        PortfolioSort.pnlLowToHigh => a.pnlPaise.compareTo(b.pnlPaise),
        PortfolioSort.symbolAZ => a.symbol.compareTo(b.symbol),
        PortfolioSort.currentValueHighToLow =>
          b.currentValuePaise.compareTo(a.currentValuePaise),
        PortfolioSort.currentValueLowToHigh =>
          a.currentValuePaise.compareTo(b.currentValuePaise),
      };
      return cmp != 0 ? cmp : a.symbol.compareTo(b.symbol);
    });
    return List<HoldingViewData>.unmodifiable(sorted);
  }
}

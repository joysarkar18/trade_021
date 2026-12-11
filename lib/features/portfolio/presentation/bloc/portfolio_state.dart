import 'package:equatable/equatable.dart';
import 'package:trade_021/core/instruments/instrument_definition.dart';
import 'package:trade_021/core/trading/trading_repository.dart';
import 'package:trade_021/features/portfolio/domain/entities/portfolio_sort.dart';

enum PortfolioLoadStatus { initial, ready }

final class PortfolioState extends Equatable {
  final PortfolioLoadStatus status;
  final List<String> sortedSymbols;
  final Map<String, HoldingPosition> holdings;
  final Map<String, InstrumentDefinition> instruments;
  final int totalHoldingsCount;
  final PortfolioSort sort;
  final String searchQuery;

  const PortfolioState({
    this.status = PortfolioLoadStatus.initial,
    this.sortedSymbols = const [],
    this.holdings = const {},
    this.instruments = const {},
    this.totalHoldingsCount = 0,
    this.sort = PortfolioSort.pnlHighToLow,
    this.searchQuery = '',
  });

  bool get isPortfolioEmpty => totalHoldingsCount == 0;

  PortfolioState copyWith({
    PortfolioLoadStatus? status,
    List<String>? sortedSymbols,
    Map<String, HoldingPosition>? holdings,
    Map<String, InstrumentDefinition>? instruments,
    int? totalHoldingsCount,
    PortfolioSort? sort,
    String? searchQuery,
  }) {
    return PortfolioState(
      status: status ?? this.status,
      sortedSymbols: sortedSymbols ?? this.sortedSymbols,
      holdings: holdings ?? this.holdings,
      instruments: instruments ?? this.instruments,
      totalHoldingsCount: totalHoldingsCount ?? this.totalHoldingsCount,
      sort: sort ?? this.sort,
      searchQuery: searchQuery ?? this.searchQuery,
    );
  }

  @override
  List<Object> get props => [
        status,
        sortedSymbols,
        holdings,
        instruments,
        totalHoldingsCount,
        sort,
        searchQuery,
      ];
}

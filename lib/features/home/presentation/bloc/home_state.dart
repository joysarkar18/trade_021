import 'package:equatable/equatable.dart';
import 'package:trade_021/core/instruments/instrument_definition.dart';

enum HomeStockFilter {
  gainers('Gainers'),
  losers('Losers'),
  all('All Stocks');

  final String label;
  const HomeStockFilter(this.label);
}

final class HomeState extends Equatable {
  final String searchQuery;
  final HomeStockFilter filter;
  final List<String> visibleSymbols;
  final Map<String, InstrumentDefinition> instruments;
  final Set<String> bookmarkedSymbols;

  const HomeState({
    this.searchQuery = '',
    this.filter = HomeStockFilter.all,
    this.visibleSymbols = const [],
    this.instruments = const {},
    this.bookmarkedSymbols = const {},
  });

  HomeState copyWith({
    String? searchQuery,
    HomeStockFilter? filter,
    List<String>? visibleSymbols,
    Map<String, InstrumentDefinition>? instruments,
    Set<String>? bookmarkedSymbols,
  }) {
    return HomeState(
      searchQuery: searchQuery ?? this.searchQuery,
      filter: filter ?? this.filter,
      visibleSymbols: visibleSymbols ?? this.visibleSymbols,
      instruments: instruments ?? this.instruments,
      bookmarkedSymbols: bookmarkedSymbols ?? this.bookmarkedSymbols,
    );
  }

  @override
  List<Object> get props => [
        searchQuery,
        filter,
        visibleSymbols,
        instruments,
        bookmarkedSymbols,
      ];
}

import 'package:equatable/equatable.dart';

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

  const HomeState({
    this.searchQuery = '',
    this.filter = HomeStockFilter.gainers,
    this.visibleSymbols = const [],
  });

  HomeState copyWith({
    String? searchQuery,
    HomeStockFilter? filter,
    List<String>? visibleSymbols,
  }) {
    return HomeState(
      searchQuery: searchQuery ?? this.searchQuery,
      filter: filter ?? this.filter,
      visibleSymbols: visibleSymbols ?? this.visibleSymbols,
    );
  }

  @override
  List<Object> get props => [searchQuery, filter, visibleSymbols];
}

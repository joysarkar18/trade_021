import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:trade_021/core/instruments/instrument_catalog.dart';
import 'package:trade_021/core/market_data/market_data_repository.dart';
import 'package:trade_021/core/storage/hive_database.dart';
import 'package:trade_021/features/home/domain/usecases/get_home.dart';
import 'home_event.dart';
import 'home_state.dart';

/// Manages infrequent UI interaction state (search query & stock filter)
/// for [HomePage], persisting the selected filter in [HiveDatabase].
class HomeBloc extends Bloc<HomeEvent, HomeState> {
  final GetHome getHome;
  final InstrumentCatalog catalog;
  final MarketDataRepository marketData;
  final HiveDatabase? hiveDatabase;

  HomeBloc({
    required this.getHome,
    required this.catalog,
    required this.marketData,
    this.hiveDatabase,
  }) : super(
          _buildInitialState(
            catalog: catalog,
            marketData: marketData,
            hiveDatabase: hiveDatabase,
          ),
        ) {
    on<HomeInitialized>(_onInitialized);
    on<HomeSearchQueryChanged>(_onSearchQueryChanged);
    on<HomeFilterChanged>(_onFilterChanged);
    on<HomeStateResetRequested>(_onStateResetRequested);
  }

  static HomeState _buildInitialState({
    required InstrumentCatalog catalog,
    required MarketDataRepository marketData,
    required HiveDatabase? hiveDatabase,
  }) {
    final savedFilter = _parseFilter(hiveDatabase?.homeFilterName);
    return HomeState(
      filter: savedFilter,
      visibleSymbols: _computeSymbols(
        catalog: catalog,
        marketData: marketData,
        query: '',
        filter: savedFilter,
      ),
    );
  }

  static HomeStockFilter _parseFilter(String? name) {
    for (final value in HomeStockFilter.values) {
      if (value.name == name) return value;
    }
    return HomeStockFilter.all;
  }

  void _onInitialized(HomeInitialized event, Emitter<HomeState> emit) {
    emit(
      state.copyWith(
        visibleSymbols: _computeSymbols(
          catalog: catalog,
          marketData: marketData,
          query: state.searchQuery,
          filter: state.filter,
        ),
      ),
    );
  }

  void _onSearchQueryChanged(
    HomeSearchQueryChanged event,
    Emitter<HomeState> emit,
  ) {
    final nextSymbols = _computeSymbols(
      catalog: catalog,
      marketData: marketData,
      query: event.query,
      filter: state.filter,
    );
    emit(
      state.copyWith(
        searchQuery: event.query,
        visibleSymbols: nextSymbols,
      ),
    );
  }

  void _onFilterChanged(
    HomeFilterChanged event,
    Emitter<HomeState> emit,
  ) {
    hiveDatabase?.setHomeFilterName(event.filter.name);
    final nextSymbols = _computeSymbols(
      catalog: catalog,
      marketData: marketData,
      query: state.searchQuery,
      filter: event.filter,
    );
    emit(
      state.copyWith(
        filter: event.filter,
        visibleSymbols: nextSymbols,
      ),
    );
  }

  void _onStateResetRequested(
    HomeStateResetRequested event,
    Emitter<HomeState> emit,
  ) {
    const defaultFilter = HomeStockFilter.all;
    emit(
      HomeState(
        searchQuery: '',
        filter: defaultFilter,
        visibleSymbols: _computeSymbols(
          catalog: catalog,
          marketData: marketData,
          query: '',
          filter: defaultFilter,
        ),
      ),
    );
  }

  static List<String> _computeSymbols({
    required InstrumentCatalog catalog,
    required MarketDataRepository marketData,
    required String query,
    required HomeStockFilter filter,
  }) {
    final normalized = query.trim().toLowerCase();
    final filtered = catalog.all.where((instrument) {
      if (normalized.isEmpty) return true;
      return instrument.symbol.toLowerCase().contains(normalized) ||
          instrument.displayName.toLowerCase().contains(normalized) ||
          instrument.homePrimaryTitle.toLowerCase().contains(normalized);
    }).toList();

    switch (filter) {
      case HomeStockFilter.gainers:
        filtered.sort((a, b) {
          final qa = marketData.latest(a.symbol).changePercent;
          final qb = marketData.latest(b.symbol).changePercent;
          final cmp = qb.compareTo(qa);
          return cmp != 0 ? cmp : a.symbol.compareTo(b.symbol);
        });
      case HomeStockFilter.losers:
        filtered.sort((a, b) {
          final qa = marketData.latest(a.symbol).changePercent;
          final qb = marketData.latest(b.symbol).changePercent;
          final cmp = qa.compareTo(qb);
          return cmp != 0 ? cmp : a.symbol.compareTo(b.symbol);
        });
      case HomeStockFilter.all:
        break;
    }

    return filtered.map((e) => e.symbol).toList(growable: false);
  }
}

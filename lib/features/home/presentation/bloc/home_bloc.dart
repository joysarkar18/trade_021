import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:trade_021/core/instruments/instrument_catalog.dart';
import 'package:trade_021/core/instruments/instrument_definition.dart';
import 'package:trade_021/core/market_data/market_data_repository.dart';
import 'package:trade_021/core/storage/hive_database.dart';
import 'package:trade_021/features/home/domain/usecases/get_home.dart';
import 'package:trade_021/features/watchlist/domain/repositories/watchlist_repository.dart';
import 'home_event.dart';
import 'home_state.dart';

/// Manages UI interaction state (search query, stock filter, instruments, and
/// watchlist bookmarks) for [HomePage], leaving high-frequency quote updates
/// to per-symbol notifiers.
class HomeBloc extends Bloc<HomeEvent, HomeState> {
  final GetHome getHome;
  final InstrumentCatalog catalog;
  final MarketDataRepository marketData;
  final WatchlistRepository? watchlistRepository;
  final HiveDatabase? hiveDatabase;

  HomeBloc({
    required this.getHome,
    required this.catalog,
    required this.marketData,
    this.watchlistRepository,
    this.hiveDatabase,
  }) : super(
          _buildInitialState(
            catalog: catalog,
            marketData: marketData,
            watchlistRepository: watchlistRepository,
            hiveDatabase: hiveDatabase,
          ),
        ) {
    on<HomeInitialized>(_onInitialized);
    on<HomeSearchQueryChanged>(_onSearchQueryChanged);
    on<HomeFilterChanged>(_onFilterChanged);
    on<HomeStateResetRequested>(_onStateResetRequested);
    on<HomeWatchlistsSynced>(_onWatchlistsSynced);

    watchlistRepository?.snapshotListenable.addListener(_onWatchlistsChanged);
  }

  void _onWatchlistsChanged() {
    if (!isClosed) {
      add(const HomeWatchlistsSynced());
    }
  }

  static HomeState _buildInitialState({
    required InstrumentCatalog catalog,
    required MarketDataRepository marketData,
    required WatchlistRepository? watchlistRepository,
    required HiveDatabase? hiveDatabase,
  }) {
    final savedFilter = _parseFilter(hiveDatabase?.homeFilterName);
    final instrumentMap = <String, InstrumentDefinition>{
      for (final inst in catalog.all) inst.symbol: inst,
    };
    return HomeState(
      filter: savedFilter,
      visibleSymbols: _computeSymbols(
        catalog: catalog,
        marketData: marketData,
        query: '',
        filter: savedFilter,
      ),
      instruments: Map<String, InstrumentDefinition>.unmodifiable(instrumentMap),
      bookmarkedSymbols: _extractBookmarked(watchlistRepository),
    );
  }

  static Set<String> _extractBookmarked(WatchlistRepository? repo) {
    final snapshot = repo?.snapshotListenable.value;
    if (snapshot == null) return const <String>{};
    final result = <String>{};
    for (final watchlist in snapshot.watchlists) {
      result.addAll(watchlist.symbols);
    }
    return Set<String>.unmodifiable(result);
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
        bookmarkedSymbols: _extractBookmarked(watchlistRepository),
      ),
    );
  }

  void _onWatchlistsSynced(
    HomeWatchlistsSynced event,
    Emitter<HomeState> emit,
  ) {
    emit(
      state.copyWith(
        bookmarkedSymbols: _extractBookmarked(watchlistRepository),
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
      state.copyWith(
        searchQuery: '',
        filter: defaultFilter,
        visibleSymbols: _computeSymbols(
          catalog: catalog,
          marketData: marketData,
          query: '',
          filter: defaultFilter,
        ),
        bookmarkedSymbols: _extractBookmarked(watchlistRepository),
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

  @override
  Future<void> close() {
    watchlistRepository?.snapshotListenable.removeListener(_onWatchlistsChanged);
    return super.close();
  }
}

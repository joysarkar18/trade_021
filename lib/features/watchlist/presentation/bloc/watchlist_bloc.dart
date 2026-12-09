import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:trade_021/core/instruments/instrument_catalog.dart';
import 'package:trade_021/core/market_data/market_data_repository.dart';
import 'package:trade_021/features/watchlist/domain/entities/watchlist.dart';
import 'package:trade_021/features/watchlist/domain/repositories/watchlist_repository.dart';
import 'package:trade_021/features/watchlist/domain/usecases/watchlist_usecases.dart';
import 'watchlist_event.dart';
import 'watchlist_state.dart';

/// Coordinates Watchlist membership, selection, edit mode, search, and
/// throttled computed sorting while per-symbol prices stream directly from
/// [MarketDataRepository] inside individual row widgets.
class WatchlistBloc extends Bloc<WatchlistEvent, WatchlistState> {
  final LoadWatchlists loadWatchlists;
  final ResetWatchlists resetWatchlists;
  final CreateWatchlist createWatchlist;
  final RenameWatchlist renameWatchlist;
  final DeleteWatchlist deleteWatchlist;
  final SelectWatchlist selectWatchlist;
  final AddStockToWatchlist addStockToWatchlist;
  final RemoveStockFromWatchlist removeStockFromWatchlist;
  final RestoreStockToWatchlist restoreStockToWatchlist;
  final ReorderWatchlistStocks reorderWatchlistStocks;
  final SaveWatchlistSort saveWatchlistSort;
  final WatchlistRepository watchlistRepository;
  final InstrumentCatalog catalog;
  final MarketDataRepository marketData;

  Timer? _sortRefreshTimer;

  WatchlistBloc({
    required this.loadWatchlists,
    required this.resetWatchlists,
    required this.createWatchlist,
    required this.renameWatchlist,
    required this.deleteWatchlist,
    required this.selectWatchlist,
    required this.addStockToWatchlist,
    required this.removeStockFromWatchlist,
    required this.restoreStockToWatchlist,
    required this.reorderWatchlistStocks,
    required this.saveWatchlistSort,
    required this.watchlistRepository,
    required this.catalog,
    required this.marketData,
  }) : super(const WatchlistState()) {
    on<WatchlistLoaded>(_onLoaded);
    on<WatchlistResetRequested>(_onResetRequested);
    on<WatchlistSelected>(_onSelected);
    on<WatchlistCreated>(_onCreated);
    on<WatchlistRenamed>(_onRenamed);
    on<WatchlistDeleted>(_onDeleted);
    on<WatchlistStockAdded>(_onStockAdded);
    on<WatchlistStockRemoved>(_onStockRemoved);
    on<WatchlistUndoRemoved>(_onUndoRemoved);
    on<WatchlistStocksReordered>(_onStocksReordered);
    on<WatchlistSortChanged>(_onSortChanged);
    on<WatchlistSearchChanged>(_onSearchChanged);
    on<WatchlistEditModeToggled>(_onEditModeToggled);
    on<WatchlistSortTickRefreshed>(_onSortTickRefreshed);
    on<WatchlistExternalSnapshotSynced>(_onExternalSnapshotSynced);
    on<WatchlistMessageCleared>(_onMessageCleared);

    watchlistRepository.snapshotListenable.addListener(_onRepositoryChanged);
  }

  void _onRepositoryChanged() {
    if (isClosed) return;
    final snapshot = watchlistRepository.snapshotListenable.value;
    if (snapshot != null) {
      add(WatchlistExternalSnapshotSynced(snapshot));
    }
  }

  Future<void> _onLoaded(
    WatchlistLoaded event,
    Emitter<WatchlistState> emit,
  ) async {
    emit(
      state.copyWith(
        status: WatchlistLoadStatus.loading,
        errorMessage: () => null,
      ),
    );
    final result = await loadWatchlists();
    result.fold(
      (failure) => emit(
        state.copyWith(
          status: WatchlistLoadStatus.error,
          errorMessage: () => failure.message,
        ),
      ),
      (snapshot) => _emitSnapshot(emit, snapshot),
    );
  }

  Future<void> _onResetRequested(
    WatchlistResetRequested event,
    Emitter<WatchlistState> emit,
  ) async {
    emit(
      state.copyWith(
        status: WatchlistLoadStatus.loading,
        errorMessage: () => null,
      ),
    );
    final result = await resetWatchlists();
    result.fold(
      (failure) => emit(
        state.copyWith(
          status: WatchlistLoadStatus.error,
          errorMessage: () => failure.message,
        ),
      ),
      (snapshot) => _emitSnapshot(emit, snapshot),
    );
  }

  Future<void> _onSelected(
    WatchlistSelected event,
    Emitter<WatchlistState> emit,
  ) async {
    final result = await selectWatchlist(event.watchlistId);
    result.fold(
      (failure) => emit(state.copyWith(actionMessage: () => failure.message)),
      (snapshot) => _emitSnapshot(
        emit,
        snapshot,
        isEditMode: false,
        lastRemovedStock: null,
      ),
    );
  }

  Future<void> _onCreated(
    WatchlistCreated event,
    Emitter<WatchlistState> emit,
  ) async {
    final result = await createWatchlist(event.name);
    result.fold(
      (failure) => emit(state.copyWith(actionMessage: () => failure.message)),
      (snapshot) => _emitSnapshot(
        emit,
        snapshot,
        searchQuery: '',
        isEditMode: false,
        lastRemovedStock: null,
      ),
    );
  }

  Future<void> _onRenamed(
    WatchlistRenamed event,
    Emitter<WatchlistState> emit,
  ) async {
    final result = await renameWatchlist(
      id: event.watchlistId,
      newName: event.newName,
    );
    result.fold(
      (failure) => emit(state.copyWith(actionMessage: () => failure.message)),
      (snapshot) => _emitSnapshot(emit, snapshot),
    );
  }

  Future<void> _onDeleted(
    WatchlistDeleted event,
    Emitter<WatchlistState> emit,
  ) async {
    final result = await deleteWatchlist(event.watchlistId);
    result.fold(
      (failure) => emit(state.copyWith(actionMessage: () => failure.message)),
      (snapshot) => _emitSnapshot(
        emit,
        snapshot,
        isEditMode: false,
        lastRemovedStock: null,
      ),
    );
  }

  Future<void> _onStockAdded(
    WatchlistStockAdded event,
    Emitter<WatchlistState> emit,
  ) async {
    final result = await addStockToWatchlist(
      watchlistId: event.watchlistId,
      symbol: event.symbol,
    );
    result.fold(
      (failure) => emit(state.copyWith(actionMessage: () => failure.message)),
      (snapshot) => _emitSnapshot(emit, snapshot),
    );
  }

  Future<void> _onStockRemoved(
    WatchlistStockRemoved event,
    Emitter<WatchlistState> emit,
  ) async {
    final targetList = state.watchlists
        .where((w) => w.id == event.watchlistId)
        .firstOrNull;
    final originalIndex = targetList?.symbols.indexOf(event.symbol) ?? -1;

    final result = await removeStockFromWatchlist(
      watchlistId: event.watchlistId,
      symbol: event.symbol,
    );
    result.fold(
      (failure) => emit(state.copyWith(actionMessage: () => failure.message)),
      (snapshot) => _emitSnapshot(
        emit,
        snapshot,
        lastRemovedStock: originalIndex >= 0
            ? RemovedWatchlistStock(
                watchlistId: event.watchlistId,
                symbol: event.symbol,
                index: originalIndex,
              )
            : null,
      ),
    );
  }

  Future<void> _onUndoRemoved(
    WatchlistUndoRemoved event,
    Emitter<WatchlistState> emit,
  ) async {
    final pending = state.lastRemovedStock;
    if (pending == null) return;

    final result = await restoreStockToWatchlist(
      watchlistId: pending.watchlistId,
      symbol: pending.symbol,
      index: pending.index,
    );
    result.fold(
      (failure) => emit(state.copyWith(actionMessage: () => failure.message)),
      (snapshot) => _emitSnapshot(
        emit,
        snapshot,
        lastRemovedStock: null,
      ),
    );
  }

  Future<void> _onStocksReordered(
    WatchlistStocksReordered event,
    Emitter<WatchlistState> emit,
  ) async {
    final result = await reorderWatchlistStocks(
      watchlistId: event.watchlistId,
      oldIndex: event.oldIndex,
      newIndex: event.newIndex,
    );
    result.fold(
      (failure) => emit(state.copyWith(actionMessage: () => failure.message)),
      (snapshot) => _emitSnapshot(emit, snapshot),
    );
  }

  Future<void> _onSortChanged(
    WatchlistSortChanged event,
    Emitter<WatchlistState> emit,
  ) async {
    final result = await saveWatchlistSort(event.sortOption);
    result.fold(
      (failure) => emit(state.copyWith(actionMessage: () => failure.message)),
      (snapshot) => _emitSnapshot(emit, snapshot),
    );
  }

  void _onSearchChanged(
    WatchlistSearchChanged event,
    Emitter<WatchlistState> emit,
  ) {
    final nextSymbols = _computeDisplayedSymbols(
      selectedList: state.selectedWatchlist,
      searchQuery: event.query,
      sortOption: state.sortOption,
    );
    emit(
      state.copyWith(
        searchQuery: event.query,
        displayedSymbols: nextSymbols,
        actionMessage: () => null,
      ),
    );
  }

  void _onEditModeToggled(
    WatchlistEditModeToggled event,
    Emitter<WatchlistState> emit,
  ) {
    if (state.selectedWatchlist == null) return;
    emit(
      state.copyWith(
        isEditMode: !state.isEditMode,
        lastRemovedStock: () => null,
      ),
    );
  }

  void _onSortTickRefreshed(
    WatchlistSortTickRefreshed event,
    Emitter<WatchlistState> emit,
  ) {
    if (state.status != WatchlistLoadStatus.ready || state.isCustomOrder) {
      return;
    }
    final nextSymbols = _computeDisplayedSymbols(
      selectedList: state.selectedWatchlist,
      searchQuery: state.searchQuery,
      sortOption: state.sortOption,
    );
    if (!listEquals(nextSymbols, state.displayedSymbols)) {
      emit(state.copyWith(displayedSymbols: nextSymbols));
    }
  }

  void _onExternalSnapshotSynced(
    WatchlistExternalSnapshotSynced event,
    Emitter<WatchlistState> emit,
  ) {
    final snapshot = event.snapshot;
    final currentMatches =
        state.status == WatchlistLoadStatus.ready &&
        listEquals(state.watchlists, snapshot.watchlists) &&
        state.selectedWatchlistId == snapshot.selectedWatchlist?.id &&
        state.sortOption == snapshot.sortOption;
    if (currentMatches) return;
    _emitSnapshot(emit, snapshot);
  }

  void _onMessageCleared(
    WatchlistMessageCleared event,
    Emitter<WatchlistState> emit,
  ) {
    emit(
      state.copyWith(
        actionMessage: () => null,
        lastRemovedStock: () => null,
      ),
    );
  }

  void _emitSnapshot(
    Emitter<WatchlistState> emit,
    WatchlistsSnapshot snapshot, {
    String? searchQuery,
    bool? isEditMode,
    RemovedWatchlistStock? lastRemovedStock,
  }) {
    final effectiveQuery = searchQuery ?? state.searchQuery;
    final effectiveEditMode = snapshot.selectedWatchlist == null
        ? false
        : (isEditMode ?? state.isEditMode);

    _syncSortRefreshTimer(snapshot.sortOption);

    final nextSymbols = _computeDisplayedSymbols(
      selectedList: snapshot.selectedWatchlist,
      searchQuery: effectiveQuery,
      sortOption: snapshot.sortOption,
    );

    emit(
      state.copyWith(
        status: WatchlistLoadStatus.ready,
        watchlists: snapshot.watchlists,
        selectedWatchlistId: () => snapshot.selectedWatchlist?.id,
        sortOption: snapshot.sortOption,
        searchQuery: effectiveQuery,
        isEditMode: effectiveEditMode,
        displayedSymbols: nextSymbols,
        errorMessage: () => null,
        actionMessage: () => null,
        lastRemovedStock: () => lastRemovedStock,
      ),
    );
  }

  void _syncSortRefreshTimer(WatchlistSortOption option) {
    if (option == WatchlistSortOption.custom) {
      _sortRefreshTimer?.cancel();
      _sortRefreshTimer = null;
      return;
    }
    _sortRefreshTimer ??= Timer.periodic(
      const Duration(milliseconds: 350),
      (_) {
        if (!isClosed) {
          add(const WatchlistSortTickRefreshed());
        }
      },
    );
  }

  List<String> _computeDisplayedSymbols({
    required Watchlist? selectedList,
    required String searchQuery,
    required WatchlistSortOption sortOption,
  }) {
    if (selectedList == null) return const <String>[];

    final normalizedQuery = searchQuery.trim().toLowerCase();
    final filtered = selectedList.symbols.where((symbol) {
      if (normalizedQuery.isEmpty) return true;
      final def = catalog.findBySymbol(symbol);
      if (def == null) return false;
      return def.symbol.toLowerCase().contains(normalizedQuery) ||
          def.displayName.toLowerCase().contains(normalizedQuery) ||
          def.homePrimaryTitle.toLowerCase().contains(normalizedQuery);
    }).toList();

    if (sortOption == WatchlistSortOption.custom) {
      return List<String>.unmodifiable(filtered);
    }

    filtered.sort((a, b) {
      final qa = marketData.latest(a);
      final qb = marketData.latest(b);
      final cmp = switch (sortOption) {
        WatchlistSortOption.custom => 0,
        WatchlistSortOption.symbolAsc => a.compareTo(b),
        WatchlistSortOption.symbolDesc => b.compareTo(a),
        WatchlistSortOption.ltpAsc =>
          qa.lastPricePaise.compareTo(qb.lastPricePaise),
        WatchlistSortOption.ltpDesc =>
          qb.lastPricePaise.compareTo(qa.lastPricePaise),
        WatchlistSortOption.changePercentDesc =>
          qb.changePercent.compareTo(qa.changePercent),
        WatchlistSortOption.changePercentAsc =>
          qa.changePercent.compareTo(qb.changePercent),
        WatchlistSortOption.changePaiseDesc =>
          qb.changePaise.compareTo(qa.changePaise),
        WatchlistSortOption.changePaiseAsc =>
          qa.changePaise.compareTo(qb.changePaise),
      };
      return cmp != 0 ? cmp : a.compareTo(b);
    });

    return List<String>.unmodifiable(filtered);
  }

  @override
  Future<void> close() {
    watchlistRepository.snapshotListenable.removeListener(_onRepositoryChanged);
    _sortRefreshTimer?.cancel();
    return super.close();
  }
}

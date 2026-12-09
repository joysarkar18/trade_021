import 'package:equatable/equatable.dart';
import 'package:trade_021/features/watchlist/domain/entities/watchlist.dart';

enum WatchlistLoadStatus { loading, ready, error }

class RemovedWatchlistStock extends Equatable {
  final String watchlistId;
  final String symbol;
  final int index;

  const RemovedWatchlistStock({
    required this.watchlistId,
    required this.symbol,
    required this.index,
  });

  @override
  List<Object> get props => [watchlistId, symbol, index];
}

final class WatchlistState extends Equatable {
  final WatchlistLoadStatus status;
  final List<Watchlist> watchlists;
  final String? selectedWatchlistId;
  final WatchlistSortOption sortOption;
  final String searchQuery;
  final bool isEditMode;
  final List<String> displayedSymbols;
  final String? errorMessage;
  final String? actionMessage;
  final RemovedWatchlistStock? lastRemovedStock;

  const WatchlistState({
    this.status = WatchlistLoadStatus.loading,
    this.watchlists = const <Watchlist>[],
    this.selectedWatchlistId,
    this.sortOption = WatchlistSortOption.custom,
    this.searchQuery = '',
    this.isEditMode = false,
    this.displayedSymbols = const <String>[],
    this.errorMessage,
    this.actionMessage,
    this.lastRemovedStock,
  });

  Watchlist? get selectedWatchlist {
    if (watchlists.isEmpty) return null;
    if (selectedWatchlistId == null) return watchlists.first;
    for (final list in watchlists) {
      if (list.id == selectedWatchlistId) return list;
    }
    return watchlists.first;
  }

  bool get isCustomOrder => sortOption == WatchlistSortOption.custom;

  bool get canDragReorder =>
      isEditMode && isCustomOrder && searchQuery.trim().isEmpty;

  WatchlistState copyWith({
    WatchlistLoadStatus? status,
    List<Watchlist>? watchlists,
    String? Function()? selectedWatchlistId,
    WatchlistSortOption? sortOption,
    String? searchQuery,
    bool? isEditMode,
    List<String>? displayedSymbols,
    String? Function()? errorMessage,
    String? Function()? actionMessage,
    RemovedWatchlistStock? Function()? lastRemovedStock,
  }) {
    return WatchlistState(
      status: status ?? this.status,
      watchlists: List<Watchlist>.unmodifiable(watchlists ?? this.watchlists),
      selectedWatchlistId: selectedWatchlistId != null
          ? selectedWatchlistId()
          : this.selectedWatchlistId,
      sortOption: sortOption ?? this.sortOption,
      searchQuery: searchQuery ?? this.searchQuery,
      isEditMode: isEditMode ?? this.isEditMode,
      displayedSymbols: List<String>.unmodifiable(
        displayedSymbols ?? this.displayedSymbols,
      ),
      errorMessage: errorMessage != null ? errorMessage() : this.errorMessage,
      actionMessage:
          actionMessage != null ? actionMessage() : this.actionMessage,
      lastRemovedStock: lastRemovedStock != null
          ? lastRemovedStock()
          : this.lastRemovedStock,
    );
  }

  @override
  List<Object?> get props => [
        status,
        watchlists,
        selectedWatchlistId,
        sortOption,
        searchQuery,
        isEditMode,
        displayedSymbols,
        errorMessage,
        actionMessage,
        lastRemovedStock,
      ];
}

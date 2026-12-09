import 'package:equatable/equatable.dart';

/// Sort modes supported on the Watchlist screen.
enum WatchlistSortOption {
  custom('Custom order'),
  symbolAsc('Symbol A–Z'),
  symbolDesc('Symbol Z–A'),
  ltpAsc('LTP: Low to High'),
  ltpDesc('LTP: High to Low'),
  changePercentDesc('Change %: Highest first'),
  changePercentAsc('Change %: Lowest first'),
  changePaiseDesc('Change ₹: Highest first'),
  changePaiseAsc('Change ₹: Lowest first');

  final String label;
  const WatchlistSortOption(this.label);
}

/// Domain entity representing a user-created watchlist storing ordered symbols only.
class Watchlist extends Equatable {
  final String id;
  final String name;
  final List<String> symbols;
  final DateTime createdAt;
  final DateTime updatedAt;

  const Watchlist({
    required this.id,
    required this.name,
    required this.symbols,
    required this.createdAt,
    required this.updatedAt,
  });

  Watchlist copyWith({
    String? id,
    String? name,
    List<String>? symbols,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Watchlist(
      id: id ?? this.id,
      name: name ?? this.name,
      symbols: List<String>.unmodifiable(symbols ?? this.symbols),
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  List<Object> get props => [id, name, symbols, createdAt, updatedAt];
}

/// Persisted snapshot of all watchlists, selection, and last sort preference.
class WatchlistsSnapshot extends Equatable {
  final List<Watchlist> watchlists;
  final String? selectedWatchlistId;
  final WatchlistSortOption sortOption;

  const WatchlistsSnapshot({
    required this.watchlists,
    required this.selectedWatchlistId,
    this.sortOption = WatchlistSortOption.custom,
  });

  Watchlist? get selectedWatchlist {
    if (watchlists.isEmpty) return null;
    if (selectedWatchlistId == null) return watchlists.first;
    for (final list in watchlists) {
      if (list.id == selectedWatchlistId) return list;
    }
    return watchlists.first;
  }

  WatchlistsSnapshot copyWith({
    List<Watchlist>? watchlists,
    String? Function()? selectedWatchlistId,
    WatchlistSortOption? sortOption,
  }) {
    return WatchlistsSnapshot(
      watchlists: List<Watchlist>.unmodifiable(watchlists ?? this.watchlists),
      selectedWatchlistId: selectedWatchlistId != null
          ? selectedWatchlistId()
          : this.selectedWatchlistId,
      sortOption: sortOption ?? this.sortOption,
    );
  }

  @override
  List<Object?> get props => [watchlists, selectedWatchlistId, sortOption];
}

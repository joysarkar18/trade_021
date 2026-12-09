import 'package:equatable/equatable.dart';
import 'package:trade_021/features/watchlist/domain/entities/watchlist.dart';

sealed class WatchlistEvent extends Equatable {
  const WatchlistEvent();

  @override
  List<Object?> get props => [];
}

final class WatchlistLoaded extends WatchlistEvent {
  const WatchlistLoaded();
}

final class WatchlistResetRequested extends WatchlistEvent {
  const WatchlistResetRequested();
}

final class WatchlistSelected extends WatchlistEvent {
  final String watchlistId;

  const WatchlistSelected(this.watchlistId);

  @override
  List<Object?> get props => [watchlistId];
}

final class WatchlistCreated extends WatchlistEvent {
  final String name;

  const WatchlistCreated(this.name);

  @override
  List<Object?> get props => [name];
}

final class WatchlistRenamed extends WatchlistEvent {
  final String watchlistId;
  final String newName;

  const WatchlistRenamed({
    required this.watchlistId,
    required this.newName,
  });

  @override
  List<Object?> get props => [watchlistId, newName];
}

final class WatchlistDeleted extends WatchlistEvent {
  final String watchlistId;

  const WatchlistDeleted(this.watchlistId);

  @override
  List<Object?> get props => [watchlistId];
}

final class WatchlistStockAdded extends WatchlistEvent {
  final String watchlistId;
  final String symbol;

  const WatchlistStockAdded({
    required this.watchlistId,
    required this.symbol,
  });

  @override
  List<Object?> get props => [watchlistId, symbol];
}

final class WatchlistStockRemoved extends WatchlistEvent {
  final String watchlistId;
  final String symbol;

  const WatchlistStockRemoved({
    required this.watchlistId,
    required this.symbol,
  });

  @override
  List<Object?> get props => [watchlistId, symbol];
}

final class WatchlistUndoRemoved extends WatchlistEvent {
  const WatchlistUndoRemoved();
}

final class WatchlistStocksReordered extends WatchlistEvent {
  final String watchlistId;
  final int oldIndex;
  final int newIndex;

  const WatchlistStocksReordered({
    required this.watchlistId,
    required this.oldIndex,
    required this.newIndex,
  });

  @override
  List<Object?> get props => [watchlistId, oldIndex, newIndex];
}

final class WatchlistSortChanged extends WatchlistEvent {
  final WatchlistSortOption sortOption;

  const WatchlistSortChanged(this.sortOption);

  @override
  List<Object?> get props => [sortOption];
}

final class WatchlistSearchChanged extends WatchlistEvent {
  final String query;

  const WatchlistSearchChanged(this.query);

  @override
  List<Object?> get props => [query];
}

final class WatchlistEditModeToggled extends WatchlistEvent {
  const WatchlistEditModeToggled();
}

final class WatchlistSortTickRefreshed extends WatchlistEvent {
  const WatchlistSortTickRefreshed();
}

final class WatchlistExternalSnapshotSynced extends WatchlistEvent {
  final WatchlistsSnapshot snapshot;

  const WatchlistExternalSnapshotSynced(this.snapshot);

  @override
  List<Object?> get props => [snapshot];
}

final class WatchlistMessageCleared extends WatchlistEvent {
  const WatchlistMessageCleared();
}

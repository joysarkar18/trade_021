import 'package:dartz/dartz.dart';
import 'package:trade_021/core/error/failures.dart';
import 'package:trade_021/features/watchlist/domain/entities/watchlist.dart';
import 'package:trade_021/features/watchlist/domain/repositories/watchlist_repository.dart';

class LoadWatchlists {
  final WatchlistRepository repository;
  const LoadWatchlists(this.repository);

  Future<Either<Failure, WatchlistsSnapshot>> call() =>
      repository.loadSnapshot();
}

class ResetWatchlists {
  final WatchlistRepository repository;
  const ResetWatchlists(this.repository);

  Future<Either<Failure, WatchlistsSnapshot>> call() =>
      repository.resetToDefault();
}

class CreateWatchlist {
  final WatchlistRepository repository;
  const CreateWatchlist(this.repository);

  Future<Either<Failure, WatchlistsSnapshot>> call(String name) =>
      repository.createWatchlist(name);
}

class RenameWatchlist {
  final WatchlistRepository repository;
  const RenameWatchlist(this.repository);

  Future<Either<Failure, WatchlistsSnapshot>> call({
    required String id,
    required String newName,
  }) =>
      repository.renameWatchlist(id: id, newName: newName);
}

class DeleteWatchlist {
  final WatchlistRepository repository;
  const DeleteWatchlist(this.repository);

  Future<Either<Failure, WatchlistsSnapshot>> call(String id) =>
      repository.deleteWatchlist(id);
}

class SelectWatchlist {
  final WatchlistRepository repository;
  const SelectWatchlist(this.repository);

  Future<Either<Failure, WatchlistsSnapshot>> call(String id) =>
      repository.selectWatchlist(id);
}

class AddStockToWatchlist {
  final WatchlistRepository repository;
  const AddStockToWatchlist(this.repository);

  Future<Either<Failure, WatchlistsSnapshot>> call({
    required String watchlistId,
    required String symbol,
  }) =>
      repository.addStock(watchlistId: watchlistId, symbol: symbol);
}

class RemoveStockFromWatchlist {
  final WatchlistRepository repository;
  const RemoveStockFromWatchlist(this.repository);

  Future<Either<Failure, WatchlistsSnapshot>> call({
    required String watchlistId,
    required String symbol,
  }) =>
      repository.removeStock(watchlistId: watchlistId, symbol: symbol);
}

class RestoreStockToWatchlist {
  final WatchlistRepository repository;
  const RestoreStockToWatchlist(this.repository);

  Future<Either<Failure, WatchlistsSnapshot>> call({
    required String watchlistId,
    required String symbol,
    required int index,
  }) =>
      repository.restoreStockAt(
        watchlistId: watchlistId,
        symbol: symbol,
        index: index,
      );
}

class ReorderWatchlistStocks {
  final WatchlistRepository repository;
  const ReorderWatchlistStocks(this.repository);

  Future<Either<Failure, WatchlistsSnapshot>> call({
    required String watchlistId,
    required int oldIndex,
    required int newIndex,
  }) =>
      repository.reorderStocks(
        watchlistId: watchlistId,
        oldIndex: oldIndex,
        newIndex: newIndex,
      );
}

class SaveWatchlistSort {
  final WatchlistRepository repository;
  const SaveWatchlistSort(this.repository);

  Future<Either<Failure, WatchlistsSnapshot>> call(
    WatchlistSortOption option,
  ) =>
      repository.setSortOption(option);
}

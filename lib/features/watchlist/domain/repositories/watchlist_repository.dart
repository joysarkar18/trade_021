import 'package:dartz/dartz.dart';
import 'package:flutter/foundation.dart';
import 'package:trade_021/core/error/failures.dart';
import 'package:trade_021/features/watchlist/domain/entities/watchlist.dart';

abstract class WatchlistRepository {
  ValueListenable<WatchlistsSnapshot?> get snapshotListenable;
  Future<Either<Failure, WatchlistsSnapshot>> loadSnapshot();
  Future<Either<Failure, WatchlistsSnapshot>> resetToDefault();
  Future<Either<Failure, WatchlistsSnapshot>> createWatchlist(String name);
  Future<Either<Failure, WatchlistsSnapshot>> renameWatchlist({
    required String id,
    required String newName,
  });
  Future<Either<Failure, WatchlistsSnapshot>> deleteWatchlist(String id);
  Future<Either<Failure, WatchlistsSnapshot>> selectWatchlist(String id);
  Future<Either<Failure, WatchlistsSnapshot>> addStock({
    required String watchlistId,
    required String symbol,
  });
  Future<Either<Failure, WatchlistsSnapshot>> removeStock({
    required String watchlistId,
    required String symbol,
  });
  Future<Either<Failure, WatchlistsSnapshot>> restoreStockAt({
    required String watchlistId,
    required String symbol,
    required int index,
  });
  Future<Either<Failure, WatchlistsSnapshot>> reorderStocks({
    required String watchlistId,
    required int oldIndex,
    required int newIndex,
  });
  Future<Either<Failure, WatchlistsSnapshot>> setSortOption(
    WatchlistSortOption sortOption,
  );
  void dispose();
}

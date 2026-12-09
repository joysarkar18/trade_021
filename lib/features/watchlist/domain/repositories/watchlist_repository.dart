import 'package:dartz/dartz.dart';
import 'package:trade_021/core/error/failures.dart';
import 'package:trade_021/features/watchlist/domain/entities/watchlist.dart';

abstract class WatchlistRepository {
  Future<Either<Failure, Watchlist>> getWatchlist();
}

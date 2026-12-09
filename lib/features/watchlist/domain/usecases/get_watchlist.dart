import 'package:dartz/dartz.dart';
import 'package:trade_021/core/error/failures.dart';
import 'package:trade_021/core/usecase/usecase.dart';
import 'package:trade_021/features/watchlist/domain/entities/watchlist.dart';
import 'package:trade_021/features/watchlist/domain/repositories/watchlist_repository.dart';

class GetWatchlist extends UseCase<Watchlist, NoParams> {
  final WatchlistRepository repository;

  GetWatchlist(this.repository);

  @override
  Future<Either<Failure, Watchlist>> call([NoParams params = const NoParams()]) async {
    return await repository.getWatchlist();
  }
}

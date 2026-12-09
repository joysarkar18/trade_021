import 'package:dartz/dartz.dart';
import 'package:trade_021/core/error/exceptions.dart';
import 'package:trade_021/core/error/failures.dart';
import 'package:trade_021/features/watchlist/data/datasources/watchlist_datasource.dart';
import 'package:trade_021/features/watchlist/domain/entities/watchlist.dart';
import 'package:trade_021/features/watchlist/domain/repositories/watchlist_repository.dart';

class WatchlistRepositoryImpl implements WatchlistRepository {
  final WatchlistDatasource datasource;

  WatchlistRepositoryImpl(this.datasource);

  @override
  Future<Either<Failure, Watchlist>> getWatchlist() async {
    try {
      final result = await datasource.getWatchlist();
      return Right(result);
    } on ServerException catch (e) {
      return Left(ServerFailure(message: e.message, statusCode: e.statusCode));
    } on NetworkException catch (e) {
      return Left(NetworkFailure(message: e.message, statusCode: e.statusCode));
    } on AuthException catch (e) {
      return Left(AuthFailure(message: e.message, statusCode: e.statusCode));
    } on AppException catch (e) {
      return Left(ServerFailure(message: e.message, statusCode: e.statusCode));
    } catch (e) {
      return Left(ServerFailure(message: e.toString()));
    }
  }
}

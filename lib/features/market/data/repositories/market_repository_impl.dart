import 'package:dartz/dartz.dart';
import 'package:trade_021/core/error/exceptions.dart';
import 'package:trade_021/core/error/failures.dart';
import 'package:trade_021/features/market/data/datasources/market_datasource.dart';
import 'package:trade_021/features/market/domain/entities/market.dart';
import 'package:trade_021/features/market/domain/repositories/market_repository.dart';

class MarketRepositoryImpl implements MarketRepository {
  final MarketDatasource datasource;

  MarketRepositoryImpl(this.datasource);

  @override
  Future<Either<Failure, Market>> getMarket() async {
    try {
      final result = await datasource.getMarket();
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

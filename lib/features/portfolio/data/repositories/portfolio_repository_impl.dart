import 'package:dartz/dartz.dart';
import 'package:trade_021/core/error/exceptions.dart';
import 'package:trade_021/core/error/failures.dart';
import 'package:trade_021/features/portfolio/data/datasources/portfolio_datasource.dart';
import 'package:trade_021/features/portfolio/domain/entities/portfolio.dart';
import 'package:trade_021/features/portfolio/domain/repositories/portfolio_repository.dart';

class PortfolioRepositoryImpl implements PortfolioRepository {
  final PortfolioDatasource datasource;

  PortfolioRepositoryImpl(this.datasource);

  @override
  Future<Either<Failure, Portfolio>> getPortfolio() async {
    try {
      final result = await datasource.getPortfolio();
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

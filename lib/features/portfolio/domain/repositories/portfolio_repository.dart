import 'package:dartz/dartz.dart';
import 'package:trade_021/core/error/failures.dart';
import 'package:trade_021/features/portfolio/domain/entities/portfolio.dart';

abstract class PortfolioRepository {
  Future<Either<Failure, Portfolio>> getPortfolio();
}

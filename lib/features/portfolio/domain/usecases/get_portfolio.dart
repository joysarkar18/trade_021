import 'package:dartz/dartz.dart';
import 'package:trade_021/core/error/failures.dart';
import 'package:trade_021/core/usecase/usecase.dart';
import 'package:trade_021/features/portfolio/domain/entities/portfolio.dart';
import 'package:trade_021/features/portfolio/domain/repositories/portfolio_repository.dart';

class GetPortfolio extends UseCase<Portfolio, NoParams> {
  final PortfolioRepository repository;

  GetPortfolio(this.repository);

  @override
  Future<Either<Failure, Portfolio>> call([NoParams params = const NoParams()]) async {
    return await repository.getPortfolio();
  }
}

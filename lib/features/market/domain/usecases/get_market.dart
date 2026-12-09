import 'package:dartz/dartz.dart';
import 'package:trade_021/core/error/failures.dart';
import 'package:trade_021/core/usecase/usecase.dart';
import 'package:trade_021/features/market/domain/entities/market.dart';
import 'package:trade_021/features/market/domain/repositories/market_repository.dart';

class GetMarket extends UseCase<Market, NoParams> {
  final MarketRepository repository;

  GetMarket(this.repository);

  @override
  Future<Either<Failure, Market>> call([NoParams params = const NoParams()]) async {
    return await repository.getMarket();
  }
}

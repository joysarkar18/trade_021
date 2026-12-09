import 'package:dartz/dartz.dart';
import 'package:trade_021/core/error/failures.dart';
import 'package:trade_021/features/market/domain/entities/market.dart';

abstract class MarketRepository {
  Future<Either<Failure, Market>> getMarket();
}

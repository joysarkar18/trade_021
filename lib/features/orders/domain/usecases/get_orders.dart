import 'package:dartz/dartz.dart';
import 'package:trade_021/core/error/failures.dart';
import 'package:trade_021/core/usecase/usecase.dart';
import 'package:trade_021/features/orders/domain/entities/orders.dart';
import 'package:trade_021/features/orders/domain/repositories/orders_repository.dart';

class GetOrders extends UseCase<Orders, NoParams> {
  final OrdersRepository repository;

  GetOrders(this.repository);

  @override
  Future<Either<Failure, Orders>> call([NoParams params = const NoParams()]) async {
    return await repository.getOrders();
  }
}

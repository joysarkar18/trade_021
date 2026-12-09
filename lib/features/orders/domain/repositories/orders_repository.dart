import 'package:dartz/dartz.dart';
import 'package:trade_021/core/error/failures.dart';
import 'package:trade_021/features/orders/domain/entities/orders.dart';

abstract class OrdersRepository {
  Future<Either<Failure, Orders>> getOrders();
}

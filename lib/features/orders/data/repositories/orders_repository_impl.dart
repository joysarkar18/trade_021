import 'package:dartz/dartz.dart';
import 'package:trade_021/core/error/exceptions.dart';
import 'package:trade_021/core/error/failures.dart';
import 'package:trade_021/features/orders/data/datasources/orders_datasource.dart';
import 'package:trade_021/features/orders/domain/entities/orders.dart';
import 'package:trade_021/features/orders/domain/repositories/orders_repository.dart';

class OrdersRepositoryImpl implements OrdersRepository {
  final OrdersDatasource datasource;

  OrdersRepositoryImpl(this.datasource);

  @override
  Future<Either<Failure, Orders>> getOrders() async {
    try {
      final result = await datasource.getOrders();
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

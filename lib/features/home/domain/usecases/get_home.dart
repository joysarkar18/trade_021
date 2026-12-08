import 'package:dartz/dartz.dart';
import 'package:trade_021/core/error/failures.dart';
import 'package:trade_021/core/usecase/usecase.dart';
import 'package:trade_021/features/home/domain/entities/home.dart';
import 'package:trade_021/features/home/domain/repositories/home_repository.dart';

class GetHome extends UseCase<Home, NoParams> {
  final HomeRepository repository;

  GetHome(this.repository);

  @override
  Future<Either<Failure, Home>> call([NoParams params = const NoParams()]) async {
    return await repository.getHome();
  }
}

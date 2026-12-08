import 'package:trade_021/features/home/data/datasources/home_datasource.dart';
import 'package:trade_021/features/home/data/repositories/home_repository_impl.dart';
import 'package:trade_021/features/home/domain/repositories/home_repository.dart';
import 'package:trade_021/features/home/domain/usecases/get_home.dart';
import 'package:trade_021/features/home/presentation/bloc/home_bloc.dart';
import 'package:dio/dio.dart';
import 'package:get_it/get_it.dart';
import '../constants/api_endpoints.dart';
import '../network/api_client.dart';

final sl = GetIt.instance;

Future<void> init() async {
  // Register services
  sl.registerLazySingleton<Dio>(
    () => Dio(
      BaseOptions(
        baseUrl: ApiEndpoints.baseUrl,
        connectTimeout: const Duration(seconds: 30),
        receiveTimeout: const Duration(seconds: 30),
        sendTimeout: const Duration(seconds: 30),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
      ),
    ),
  );
  sl.registerLazySingleton<ApiClient>(() => ApiClient(dio: sl()));
  
  // Register blocs
  // Home
  sl.registerFactory(() => HomeBloc(getHome: sl()));

  
  // Register use cases
  // Home
  sl.registerLazySingleton(() => GetHome(sl()));

  
  // Register repositories
  // Home
  sl.registerLazySingleton<HomeRepository>(
    () => HomeRepositoryImpl(sl()),
  );

  
  // Register data sources
  // Home
  sl.registerLazySingleton<HomeDatasource>(
    () => HomeDatasourceImpl(client: sl()),
  );

}

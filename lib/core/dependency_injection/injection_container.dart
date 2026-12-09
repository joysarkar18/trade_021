import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:trade_021/core/auth/auth_session_service.dart';
import 'package:trade_021/core/instruments/instrument_catalog.dart';
import 'package:trade_021/core/market_data/market_data_repository.dart';
import 'package:trade_021/core/market_data/market_data_service.dart';
import 'package:trade_021/core/market_data/simulation_config.dart';
import 'package:trade_021/core/storage/hive_database.dart';
import 'package:trade_021/core/themes/theme_cubit.dart';
import 'package:trade_021/core/trading/trading_repository.dart';
import 'package:trade_021/routes/app_pages.dart';
import 'package:trade_021/features/orders/data/datasources/orders_datasource.dart';
import 'package:trade_021/features/orders/data/repositories/orders_repository_impl.dart';
import 'package:trade_021/features/orders/domain/repositories/orders_repository.dart';
import 'package:trade_021/features/orders/domain/usecases/get_orders.dart';
import 'package:trade_021/features/orders/presentation/bloc/orders_bloc.dart';
import 'package:trade_021/features/portfolio/data/datasources/portfolio_datasource.dart';
import 'package:trade_021/features/portfolio/data/repositories/portfolio_repository_impl.dart';
import 'package:trade_021/features/portfolio/domain/repositories/portfolio_repository.dart';
import 'package:trade_021/features/portfolio/domain/usecases/get_portfolio.dart';
import 'package:trade_021/features/portfolio/presentation/bloc/portfolio_bloc.dart';
import 'package:trade_021/features/market/data/datasources/market_datasource.dart';
import 'package:trade_021/features/market/data/repositories/market_repository_impl.dart';
import 'package:trade_021/features/market/domain/repositories/market_repository.dart';
import 'package:trade_021/features/market/domain/usecases/get_market.dart';
import 'package:trade_021/features/market/presentation/bloc/market_bloc.dart';
import 'package:trade_021/features/watchlist/data/datasources/watchlist_local_data_source.dart';
import 'package:trade_021/features/watchlist/data/repositories/watchlist_repository_impl.dart';
import 'package:trade_021/features/watchlist/domain/repositories/watchlist_repository.dart';
import 'package:trade_021/features/watchlist/domain/usecases/watchlist_usecases.dart';
import 'package:trade_021/features/watchlist/presentation/bloc/watchlist_bloc.dart';
import 'package:trade_021/features/auth/presentation/bloc/login_cubit.dart';
import 'package:trade_021/features/auth/presentation/bloc/sign_up_cubit.dart';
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

Future<void> init({
  String? hiveDirectoryPath,
  bool startMarketService = true,
}) async {
  if (sl.isRegistered<MarketDataService>()) return;

  // Core local persistence: SharedPreferences for auth session, Hive (NoSQL) for app state
  final prefs = await SharedPreferences.getInstance();
  final hiveDatabase = await HiveDatabase.init(directoryPath: hiveDirectoryPath);
  final authSession = AuthSessionService(prefs: prefs);
  final appRouter = createAppRouter(
    authSession: authSession,
    hiveDatabase: hiveDatabase,
  );

  // Core market engine (one authoritative catalog, repository & isolate service)
  final catalog = InstrumentCatalog();
  final marketRepository = MarketDataRepository(catalog: catalog);
  final marketService = MarketDataService(
    catalog: catalog,
    repository: marketRepository,
  );
  final tradingRepository = TradingRepository(
    hiveDatabase: hiveDatabase,
    catalog: catalog,
    legacyPrefs: prefs,
  );
  sl.registerSingleton<SharedPreferences>(prefs);
  sl.registerSingleton<HiveDatabase>(hiveDatabase);
  sl.registerSingleton<AuthSessionService>(authSession);
  sl.registerSingleton<GoRouter>(appRouter);
  sl.registerSingleton<InstrumentCatalog>(catalog);
  sl.registerSingleton<MarketDataRepository>(marketRepository);
  sl.registerSingleton<MarketDataService>(marketService);
  sl.registerSingleton<TradingRepository>(tradingRepository);
  sl.registerLazySingleton<ThemeCubit>(
    () => ThemeCubit(hiveDatabase: sl()),
  );
  if (startMarketService) {
    await marketService.start(
      config:
          SimulationConfig(perStockTicksPerSecond: hiveDatabase.marketTickRate),
    );
  }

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
  // Orders
  sl.registerFactory(
    () => OrdersBloc(
      tradingRepository: sl(),
      catalog: sl(),
    ),
  );

  // Portfolio
  sl.registerFactory(
    () => PortfolioBloc(
      tradingRepository: sl(),
      marketData: sl(),
      catalog: sl(),
    ),
  );

  // Market
  sl.registerFactory(() => MarketBloc(getMarket: sl()));

  // Watchlist
  sl.registerFactory(
    () => WatchlistBloc(
      loadWatchlists: sl(),
      resetWatchlists: sl(),
      createWatchlist: sl(),
      renameWatchlist: sl(),
      deleteWatchlist: sl(),
      selectWatchlist: sl(),
      addStockToWatchlist: sl(),
      removeStockFromWatchlist: sl(),
      restoreStockToWatchlist: sl(),
      reorderWatchlistStocks: sl(),
      saveWatchlistSort: sl(),
      watchlistRepository: sl(),
      catalog: sl(),
      marketData: sl(),
    ),
  );

  // Auth
  sl.registerFactory(() => LoginCubit(authSession: sl()));
  sl.registerFactory(() => SignUpCubit(authSession: sl()));

  // Home
  sl.registerFactory(
    () => HomeBloc(
      getHome: sl(),
      catalog: sl(),
      marketData: sl(),
      hiveDatabase: sl(),
    ),
  );

  
  // Register use cases
  // Orders
  sl.registerLazySingleton(() => GetOrders(sl()));

  // Portfolio
  sl.registerLazySingleton(() => GetPortfolio(sl()));

  // Market
  sl.registerLazySingleton(() => GetMarket(sl()));

  // Watchlist
  sl.registerLazySingleton(() => LoadWatchlists(sl()));
  sl.registerLazySingleton(() => ResetWatchlists(sl()));
  sl.registerLazySingleton(() => CreateWatchlist(sl()));
  sl.registerLazySingleton(() => RenameWatchlist(sl()));
  sl.registerLazySingleton(() => DeleteWatchlist(sl()));
  sl.registerLazySingleton(() => SelectWatchlist(sl()));
  sl.registerLazySingleton(() => AddStockToWatchlist(sl()));
  sl.registerLazySingleton(() => RemoveStockFromWatchlist(sl()));
  sl.registerLazySingleton(() => RestoreStockToWatchlist(sl()));
  sl.registerLazySingleton(() => ReorderWatchlistStocks(sl()));
  sl.registerLazySingleton(() => SaveWatchlistSort(sl()));

  // Home
  sl.registerLazySingleton(() => GetHome(sl()));

  
  // Register repositories
  // Orders
  sl.registerLazySingleton<OrdersRepository>(
    () => OrdersRepositoryImpl(sl()),
  );

  // Portfolio
  sl.registerLazySingleton<PortfolioRepository>(
    () => PortfolioRepositoryImpl(sl()),
  );

  // Market
  sl.registerLazySingleton<MarketRepository>(
    () => MarketRepositoryImpl(sl()),
  );

  // Watchlist
  sl.registerLazySingleton<WatchlistRepository>(
    () => WatchlistRepositoryImpl(
      localDataSource: sl(),
      catalog: sl(),
    ),
  );

  // Home
  sl.registerLazySingleton<HomeRepository>(
    () => HomeRepositoryImpl(sl()),
  );

  
  // Register data sources
  // Orders
  sl.registerLazySingleton<OrdersDatasource>(
    () => OrdersDatasourceImpl(client: sl()),
  );

  // Portfolio
  sl.registerLazySingleton<PortfolioDatasource>(
    () => PortfolioDatasourceImpl(client: sl()),
  );

  // Market
  sl.registerLazySingleton<MarketDatasource>(
    () => MarketDatasourceImpl(client: sl()),
  );

  // Watchlist
  sl.registerLazySingleton<WatchlistLocalDataSource>(
    () => WatchlistLocalDataSourceImpl(
      hiveDatabase: sl(),
      catalog: sl(),
      legacyPrefs: sl(),
    ),
  );

  // Home
  sl.registerLazySingleton<HomeDatasource>(
    () => HomeDatasourceImpl(client: sl()),
  );

  await sl<WatchlistRepository>().loadSnapshot();
}

import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:trade_021/app.dart';
import 'package:trade_021/core/auth/auth_session_service.dart';
import 'package:trade_021/core/dependency_injection/injection_container.dart' as di;
import 'package:trade_021/core/instruments/instrument_catalog.dart';
import 'package:trade_021/core/market_data/market_data_repository.dart';
import 'package:trade_021/core/market_data/market_data_service.dart';
import 'package:trade_021/core/storage/hive_database.dart';
import 'package:trade_021/core/trading/trading_repository.dart';
import 'package:trade_021/features/auth/presentation/pages/login_page.dart';
import 'package:trade_021/features/home/presentation/pages/home_page.dart';
import 'package:trade_021/features/orders/presentation/pages/orders_page.dart';
import 'package:trade_021/features/watchlist/domain/repositories/watchlist_repository.dart';
import 'package:trade_021/routes/app_routes.dart';

void main() {
  late Directory tempDir;

  setUp(() async {
    await di.sl.reset();
    tempDir = Directory.systemTemp.createTempSync('persistence_profile_hive_');
  });

  tearDown(() async {
    if (di.sl.isRegistered<MarketDataService>()) {
      await di.sl<MarketDataService>().dispose();
    }
    if (di.sl.isRegistered<MarketDataRepository>()) {
      di.sl<MarketDataRepository>().dispose();
    }
    await Hive.close().timeout(
      const Duration(milliseconds: 500),
      onTimeout: () => const <void>[],
    );
    await di.sl.reset();
    if (tempDir.existsSync()) {
      tempDir.deleteSync(recursive: true);
    }
  });

  test('AuthSessionService persists login and logout via SharedPreferences', () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final session = AuthSessionService(prefs: prefs);

    expect(session.isLoggedIn, isFalse);
    expect(session.userEmail, isNull);

    await session.login(email: 'trader@021trade.in');
    expect(session.isLoggedIn, isTrue);
    expect(session.userEmail, 'trader@021trade.in');

    // Simulate app restart with same SharedPreferences backing store.
    final restartedSession = AuthSessionService(prefs: prefs);
    expect(restartedSession.isLoggedIn, isTrue);
    expect(restartedSession.userEmail, 'trader@021trade.in');

    await restartedSession.logout();
    expect(restartedSession.isLoggedIn, isFalse);
    expect(restartedSession.userEmail, isNull);
  });

  test('TradingRepository persists in Hive and resets back to defaults', () async {
    SharedPreferences.setMockInitialValues({});
    final hive = await HiveDatabase.init(directoryPath: tempDir.path);
    final catalog = InstrumentCatalog();
    final repo = TradingRepository(hiveDatabase: hive, catalog: catalog);

    await repo.executeOrder(
      symbol: 'TCS',
      side: OrderSide.buy,
      quantity: 2,
      executionPricePaise: 345000,
    );
    expect(repo.state.value.holdings['TCS']?.quantity, 2);
    expect(repo.state.value.orders.length, 1);

    // Re-open Hive from disk and verify trade state persisted.
    final restartedHive = await HiveDatabase.init(directoryPath: tempDir.path);
    final restartedRepo = TradingRepository(
      hiveDatabase: restartedHive,
      catalog: catalog,
    );
    expect(restartedRepo.state.value.holdings['TCS']?.quantity, 2);
    expect(restartedRepo.state.value.orders.length, 1);

    await restartedRepo.resetToDefault();
    expect(
      restartedRepo.state.value.walletBalancePaise,
      TradingState.defaultInitialBalancePaise,
    );
    expect(restartedRepo.state.value.holdings, isEmpty);
    expect(restartedRepo.state.value.orders, isEmpty);
  });

  testWidgets(
    'App routes to LoginPage when logged out and restores last Hive route when logged in',
    (tester) async {
      SharedPreferences.setMockInitialValues({
        AuthSessionService.loggedInKey: true,
        AuthSessionService.userEmailKey: 'alice@021.in',
      });
      await tester.runAsync(() async {
        final preHive = await HiveDatabase.init(directoryPath: tempDir.path);
        await preHive.setLastRoute(Routes.orders);
        await Hive.close().timeout(
      const Duration(milliseconds: 500),
      onTimeout: () => const <void>[],
    );
        await di.init(
          hiveDirectoryPath: tempDir.path,
          startMarketService: false,
        );
      });

      await tester.pumpWidget(const MyApp());
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 350));

      expect(find.byType(OrdersPage), findsOneWidget);
      expect(find.byType(LoginPage), findsNothing);

      // First back press from non-Home tab navigates to Home instead of exiting.
      await tester.binding.handlePopRoute();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.byType(HomePage), findsOneWidget);

      // Second back press on Home allows root pop (SystemNavigator.pop).
      var systemPopCalled = false;
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(SystemChannels.platform, (call) async {
        if (call.method == 'SystemNavigator.pop') {
          systemPopCalled = true;
        }
        return null;
      });
      addTearDown(
        () => TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
            .setMockMethodCallHandler(SystemChannels.platform, null),
      );

      await tester.binding.handlePopRoute();
      await tester.pump();
      expect(systemPopCalled, isTrue);
    },
    timeout: const Timeout(Duration(seconds: 20)),
  );

  testWidgets(
    'Profile icon opens sheet with Reset Data and Log Out',
    (tester) async {
      SharedPreferences.setMockInitialValues({
        AuthSessionService.loggedInKey: true,
        AuthSessionService.userEmailKey: 'trader@021.in',
      });
      late WatchlistRepository watchlistRepo;
      await tester.runAsync(() async {
        await di.init(
          hiveDirectoryPath: tempDir.path,
          startMarketService: false,
        );
        watchlistRepo = di.sl<WatchlistRepository>();
        await watchlistRepo.createWatchlist('Custom Hive List');
      });

      await tester.pumpWidget(const MyApp());
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 350));

      expect(find.byType(HomePage), findsOneWidget);

      // Tap profile avatar -> verify Reset Data & Log Out options appear.
      await tester.tap(find.byKey(const ValueKey('home_profile_avatar')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 350));

      expect(find.text('Reset Data'), findsOneWidget);
      expect(find.text('Log Out'), findsOneWidget);

      // Trigger Reset Data and confirm bottom sheet.
      await tester.ensureVisible(
        find.byKey(const ValueKey('profile_reset_data_tile')),
      );
      await tester.tap(find.byKey(const ValueKey('profile_reset_data_tile')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 350));
      expect(find.text('Reset Local Data?'), findsOneWidget);

      await tester.tap(find.byKey(const ValueKey('confirm_reset_data_button')));
      for (var i = 0; i < 8; i++) {
        await tester.pump(const Duration(milliseconds: 80));
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 15)),
        );
      }
      await tester.pump();

      expect(find.text('Reset Local Data?'), findsNothing);
      expect(watchlistRepo.snapshotListenable.value?.watchlists.length, 1);
      expect(
        watchlistRepo.snapshotListenable.value?.watchlists.first.name,
        'My Watchlist',
      );

      // Open Profile sheet again and tap Log Out -> navigates to LoginPage & clears prefs.
      await tester.tap(find.byKey(const ValueKey('home_profile_avatar')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));

      await tester.ensureVisible(
        find.byKey(const ValueKey('profile_logout_tile')),
      );
      await tester.tap(find.byKey(const ValueKey('profile_logout_tile')));
      for (var i = 0; i < 8; i++) {
        await tester.pump(const Duration(milliseconds: 80));
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 15)),
        );
      }
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 350));

      expect(di.sl<AuthSessionService>().isLoggedIn, isFalse);
      expect(find.byType(LoginPage), findsOneWidget);
    },
    timeout: const Timeout(Duration(seconds: 20)),
  );
}

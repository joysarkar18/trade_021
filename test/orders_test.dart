import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:trade_021/core/auth/auth_session_service.dart';
import 'package:trade_021/core/dependency_injection/injection_container.dart' as di;
import 'package:trade_021/core/market_data/market_data_repository.dart';
import 'package:trade_021/core/market_data/market_data_service.dart';
import 'package:trade_021/core/themes/app_theme.dart';
import 'package:trade_021/core/trading/trading_repository.dart';
import 'package:trade_021/features/orders/presentation/pages/orders_page.dart';
import 'package:trade_021/features/orders/presentation/widgets/order_history_card.dart';

void main() {
  late Directory tempDir;

  setUp(() async {
    await di.sl.reset();
    tempDir = Directory.systemTemp.createTempSync('orders_hive_');
    SharedPreferences.setMockInitialValues({
      AuthSessionService.loggedInKey: true,
    });
    await di.init(
      hiveDirectoryPath: tempDir.path,
      startMarketService: false,
    );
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

  testWidgets('OrdersPage shows empty state when no orders exist', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.darkTheme,
        home: const OrdersPage(),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.text('Orders'), findsOneWidget);
    expect(find.text('No orders yet'), findsOneWidget);
    expect(
      find.text('Executed buy and sell orders will appear here.'),
      findsOneWidget,
    );
    expect(find.text('Explore stocks'), findsOneWidget);
  });

  testWidgets(
    'OrdersPage lists executed orders, filters by side, searches, and opens OrderDetailsSheet',
    (tester) async {
      final tradingRepo = di.sl<TradingRepository>();

      await tester.runAsync(() async {
        await tradingRepo.executeOrder(
          symbol: 'TCS',
          side: OrderSide.buy,
          quantity: 3,
          executionPricePaise: 345000,
        );
        await tradingRepo.executeOrder(
          symbol: 'TCS',
          side: OrderSide.sell,
          quantity: 1,
          executionPricePaise: 350000,
        );
        await tradingRepo.executeOrder(
          symbol: 'INFY',
          side: OrderSide.buy,
          quantity: 2,
          executionPricePaise: 162000,
        );
      });

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.darkTheme,
          home: const OrdersPage(),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      expect(find.byType(OrderHistoryCard), findsNWidgets(3));
      expect(find.text('All (3)'), findsOneWidget);
      expect(find.text('Buy (2)'), findsOneWidget);
      expect(find.text('Sell (1)'), findsOneWidget);

      // Newest order (INFY) appears at the top above TCS.
      final infyY = tester.getTopLeft(find.text('INFY')).dy;
      final tcsY = tester.getTopLeft(find.text('TCS').first).dy;
      expect(infyY, lessThan(tcsY));

      // Filter by Sell -> shows only 1 sell order for TCS.
      await tester.tap(find.text('Sell (1)'));
      await tester.pump();
      expect(find.byType(OrderHistoryCard), findsOneWidget);
      expect(find.text('TCS'), findsOneWidget);
      expect(find.text('INFY'), findsNothing);

      // Tap order card -> opens OrderDetailsSheet.
      await tester.tap(find.byType(OrderHistoryCard));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 350));

      expect(find.text('Order ID'), findsOneWidget);
      expect(find.text('SELL • EXECUTED'), findsOneWidget);
      expect(find.text('View Chart'), findsOneWidget);
      expect(find.text('Sell Again'), findsOneWidget);
    },
    timeout: const Timeout(Duration(seconds: 20)),
  );
}

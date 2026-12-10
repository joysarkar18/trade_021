import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:trade_021/app.dart';
import 'package:trade_021/core/auth/auth_session_service.dart';
import 'package:trade_021/core/dependency_injection/injection_container.dart' as di;
import 'package:trade_021/core/market_data/market_data_repository.dart';
import 'package:trade_021/core/market_data/market_data_service.dart';
import 'package:trade_021/core/themes/app_theme.dart';
import 'package:trade_021/core/trading/order_confirmation_page.dart';
import 'package:trade_021/core/trading/trading_repository.dart';
import 'package:trade_021/features/stock_detail/domain/entities/stock_candle.dart';
import 'package:trade_021/features/stock_detail/presentation/pages/stock_detail_page.dart';
import 'package:trade_021/features/stock_detail/presentation/widgets/candlestick_chart.dart';

void main() {
  late Directory tempDir;

  setUp(() async {
    await di.sl.reset();
    tempDir = Directory.systemTemp.createTempSync('stock_detail_hive_');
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

  testWidgets(
    'StockDetailPage shows spacious candlestick chart, supports pinch-zoom & timeframes, and executes Buy/Sell',
    (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.darkTheme,
          home: const StockDetailPage(symbol: 'TCS'),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      expect(find.text('TCS'), findsWidgets);
      expect(find.text('Tata Consultancy Services'), findsOneWidget);
      expect(find.byType(CandlestickChart), findsOneWidget);
      expect(find.text("Day's Range"), findsOneWidget);

      // No zoom button clutter and no verbose "Live NSE Quote" text.
      expect(find.byKey(const ValueKey('chart_zoom_in_button')), findsNothing);
      expect(find.byKey(const ValueKey('chart_zoom_out_button')), findsNothing);
      expect(find.textContaining('Live NSE Quote'), findsNothing);

      // Pinch-out gesture zooms in on the candlestick chart.
      final chartFinder = find.byType(CandlestickChart);
      final initialCount =
          tester.widget<CandlestickChart>(chartFinder).candles.length;
      final center = tester.getCenter(chartFinder);
      final g1 = await tester.startGesture(center - const Offset(20, 0));
      final g2 = await tester.startGesture(center + const Offset(20, 0));
      await tester.pump();
      await g1.moveBy(const Offset(-60, 0));
      await g2.moveBy(const Offset(60, 0));
      await tester.pump();
      await g1.up();
      await g2.up();
      await tester.pump();

      final zoomedCount =
          tester.widget<CandlestickChart>(chartFinder).candles.length;
      expect(zoomedCount, lessThan(initialCount));

      // Verify all timeframe buttons render and switch cleanly.
      for (final tf in ChartTimeframe.values) {
        expect(find.text(tf.label), findsOneWidget);
      }
      await tester.tap(find.text('1M'));
      await tester.pump();

      // Toggle Candle -> Line mode.
      await tester.tap(find.byKey(const ValueKey('chart_mode_toggle')));
      await tester.pump();

      // Tap BUY button -> execute 1 share -> PositionSummaryCard appears.
      await tester.tap(find.byKey(const ValueKey('stock_detail_buy_button')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 350));

      expect(find.widgetWithText(ElevatedButton, 'Buy TCS'), findsOneWidget);
      await tester.tap(find.widgetWithText(ElevatedButton, 'Buy TCS'));
      for (var i = 0; i < 6; i++) {
        await tester.pump(const Duration(milliseconds: 60));
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 15)),
        );
      }
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 850));

      // Animated OrderConfirmationPage is shown after order execution.
      expect(find.byType(OrderConfirmationPage), findsOneWidget);
      expect(find.text('Order Executed'), findsOneWidget);
      expect(find.text('Buy Order Confirmed'), findsOneWidget);
      expect(find.text('View Portfolio'), findsOneWidget);
      expect(find.text('View Orders'), findsOneWidget);

      await tester.tap(find.byKey(const ValueKey('order_confirmation_done_button')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      expect(di.sl<TradingRepository>().state.value.heldQuantity('TCS'), 1);
      expect(find.text('1 Shares'), findsOneWidget);

      // Tap SELL button -> sell ticket pre-selected to SELL.
      await tester.tap(find.byKey(const ValueKey('stock_detail_sell_button')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 350));
      expect(find.widgetWithText(ElevatedButton, 'Sell TCS'), findsOneWidget);
    },
    timeout: const Timeout(Duration(seconds: 20)),
  );

  testWidgets(
    'Tapping a stock row on HomePage navigates to StockDetailPage via GoRouter',
    (tester) async {
      await tester.pumpWidget(const MyApp());
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 350));

      await tester.tap(find.text('TCS').first);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));

      expect(find.byType(StockDetailPage), findsOneWidget);
      expect(find.byType(CandlestickChart), findsOneWidget);
    },
    timeout: const Timeout(Duration(seconds: 20)),
  );
}

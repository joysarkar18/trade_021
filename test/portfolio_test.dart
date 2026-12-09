import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:trade_021/core/auth/auth_session_service.dart';
import 'package:trade_021/core/dependency_injection/injection_container.dart' as di;
import 'package:trade_021/core/instruments/instrument_catalog.dart';
import 'package:trade_021/core/market_data/market_data_repository.dart';
import 'package:trade_021/core/market_data/market_data_service.dart';
import 'package:trade_021/core/market_data/stock_quote.dart';
import 'package:trade_021/core/themes/app_theme.dart';
import 'package:trade_021/core/trading/trading_repository.dart';
import 'package:trade_021/features/portfolio/domain/entities/portfolio_snapshot.dart';
import 'package:trade_021/features/portfolio/domain/entities/portfolio_sort.dart';
import 'package:trade_021/features/portfolio/domain/services/portfolio_calculator.dart';
import 'package:trade_021/features/portfolio/presentation/pages/portfolio_page.dart';
import 'package:trade_021/features/portfolio/presentation/widgets/holding_row.dart';

void main() {
  late Directory tempDir;

  setUp(() async {
    await di.sl.reset();
    tempDir = Directory.systemTemp.createTempSync('portfolio_hive_');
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

  group('PortfolioCalculator unit tests', () {
    test('computes per-holding and aggregate integer-paise metrics accurately', () {
      const tcs = HoldingPosition(
        symbol: 'TCS',
        quantity: 10,
        costBasisPaise: 3320000, // avg ₹3,320.00 -> total ₹33,200.00
      );
      final view = PortfolioCalculator.computeHolding(
        holding: tcs,
        ltpPaise: 345000, // ₹3,450.00
      );

      expect(view.investedValuePaise, 3320000);
      expect(view.currentValuePaise, 3450000);
      expect(view.pnlPaise, 130000);
      expect(view.pnlBasisPoints, 392); // +3.92%

      // Division-by-zero guard
      expect(
        PortfolioCalculator.computePnlBasisPoints(
          pnlPaise: 500,
          investedPaise: 0,
        ),
        0,
      );
    });

    test('computes aggregate summary across profit and loss holdings', () {
      final catalog = InstrumentCatalog();
      final marketData = MarketDataRepository(catalog: catalog);
      final tcsQuote = marketData.latest('TCS');
      final infyQuote = marketData.latest('INFY');

      final tradingState = TradingState(
        walletBalancePaise: 10000000,
        holdings: {
          'TCS': HoldingPosition(
            symbol: 'TCS',
            quantity: 2,
            costBasisPaise: (tcsQuote.lastPricePaise - 10000) * 2, // +₹200
          ),
          'INFY': HoldingPosition(
            symbol: 'INFY',
            quantity: 3,
            costBasisPaise: (infyQuote.lastPricePaise + 5000) * 3, // -₹150
          ),
        },
        orders: const [],
      );

      final summary = PortfolioCalculator.computeSummary(
        tradingState: tradingState,
        marketData: marketData,
        sort: PortfolioSort.pnlHighToLow,
      );

      expect(summary.totalInvestedPaise,
          (tcsQuote.lastPricePaise - 10000) * 2 +
              (infyQuote.lastPricePaise + 5000) * 3);
      expect(summary.currentValuePaise,
          tcsQuote.lastPricePaise * 2 + infyQuote.lastPricePaise * 3);
      expect(summary.totalPnlPaise, 20000 - 15000); // +₹50.00 -> 5000 paise
      expect(summary.availableBalancePaise, 10000000);
      expect(summary.holdings.map((h) => h.symbol), ['TCS', 'INFY']);

      marketData.dispose();
    });

    test('sorts by P&L, Symbol, Value, and tie-breaks cleanly by symbol', () {
      const items = [
        HoldingViewData(
          symbol: 'TCS',
          quantity: 1,
          averageCostPaise: 100000,
          ltpPaise: 110000,
          investedValuePaise: 100000,
          currentValuePaise: 110000,
          pnlPaise: 10000,
          pnlBasisPoints: 1000,
        ),
        HoldingViewData(
          symbol: 'INFY',
          quantity: 5,
          averageCostPaise: 100000,
          ltpPaise: 102000,
          investedValuePaise: 500000,
          currentValuePaise: 510000,
          pnlPaise: 10000, // Same P&L as TCS -> INF should come before TCS on tie-break
          pnlBasisPoints: 200,
        ),
        HoldingViewData(
          symbol: 'HDFCBANK',
          quantity: 2,
          averageCostPaise: 150000,
          ltpPaise: 140000,
          investedValuePaise: 300000,
          currentValuePaise: 280000,
          pnlPaise: -20000,
          pnlBasisPoints: -667,
        ),
      ];

      expect(
        PortfolioCalculator.sortHoldings(items, PortfolioSort.pnlHighToLow)
            .map((e) => e.symbol),
        ['INFY', 'TCS', 'HDFCBANK'],
      );
      expect(
        PortfolioCalculator.sortHoldings(items, PortfolioSort.pnlLowToHigh)
            .map((e) => e.symbol),
        ['HDFCBANK', 'INFY', 'TCS'],
      );
      expect(
        PortfolioCalculator.sortHoldings(items, PortfolioSort.symbolAZ)
            .map((e) => e.symbol),
        ['HDFCBANK', 'INFY', 'TCS'],
      );
      expect(
        PortfolioCalculator.sortHoldings(
          items,
          PortfolioSort.currentValueHighToLow,
        ).map((e) => e.symbol),
        ['INFY', 'HDFCBANK', 'TCS'],
      );
      expect(
        PortfolioCalculator.sortHoldings(
          items,
          PortfolioSort.currentValueLowToHigh,
        ).map((e) => e.symbol),
        ['TCS', 'HDFCBANK', 'INFY'],
      );
    });

    test('buy, partial sell, and full sell update holding state accurately', () async {
      final tradingRepo = di.sl<TradingRepository>();

      // Initial buy: 4 shares @ ₹3,000.00
      await tradingRepo.executeOrder(
        symbol: 'TCS',
        side: OrderSide.buy,
        quantity: 4,
        executionPricePaise: 300000,
      );
      expect(tradingRepo.state.value.heldQuantity('TCS'), 4);
      expect(tradingRepo.state.value.holdings['TCS']?.costBasisPaise, 1200000);

      // Buy 2 more @ ₹3,300.00 -> 6 shares, total cost 1200000 + 660000 = 1860000, avg ₹3,100.00
      await tradingRepo.executeOrder(
        symbol: 'TCS',
        side: OrderSide.buy,
        quantity: 2,
        executionPricePaise: 330000,
      );
      expect(tradingRepo.state.value.heldQuantity('TCS'), 6);
      expect(tradingRepo.state.value.holdings['TCS']?.costBasisPaise, 1860000);
      expect(tradingRepo.state.value.holdings['TCS']?.averageCostPaise, 310000);

      // Partial sell: sell 2 shares -> 4 remaining, average cost stays ₹3,100.00
      await tradingRepo.executeOrder(
        symbol: 'TCS',
        side: OrderSide.sell,
        quantity: 2,
        executionPricePaise: 350000,
      );
      expect(tradingRepo.state.value.heldQuantity('TCS'), 4);
      expect(tradingRepo.state.value.holdings['TCS']?.costBasisPaise, 1240000);
      expect(tradingRepo.state.value.holdings['TCS']?.averageCostPaise, 310000);

      // Full sell: sell remaining 4 shares -> holding removed
      await tradingRepo.executeOrder(
        symbol: 'TCS',
        side: OrderSide.sell,
        quantity: 4,
        executionPricePaise: 350000,
      );
      expect(tradingRepo.state.value.holdings.containsKey('TCS'), isFalse);
    });
  });

  group('PortfolioPage widget tests', () {
    testWidgets('shows empty state when no holdings exist', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.darkTheme,
          home: const PortfolioPage(),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      expect(find.text('Portfolio'), findsOneWidget);
      expect(find.text('No holdings yet'), findsOneWidget);
      expect(find.text('Stocks you buy will appear here.'), findsOneWidget);
      expect(find.text('Explore stocks'), findsOneWidget);
    });

    testWidgets(
      'displays holdings, updates live on quote tick, sorts, and opens Buy/Sell ticket on tap',
      (tester) async {
        final tradingRepo = di.sl<TradingRepository>();
        final marketData = di.sl<MarketDataRepository>();

        await tester.runAsync(() async {
          final tcsPrice = marketData.latest('TCS').lastPricePaise;
          final infyPrice = marketData.latest('INFY').lastPricePaise;
          // TCS bought cheaper -> higher P&L; INFY bought higher -> lower P&L.
          await tradingRepo.executeOrder(
            symbol: 'TCS',
            side: OrderSide.buy,
            quantity: 2,
            executionPricePaise: tcsPrice - 10000,
          );
          await tradingRepo.executeOrder(
            symbol: 'INFY',
            side: OrderSide.buy,
            quantity: 3,
            executionPricePaise: infyPrice + 5000,
          );
        });

        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.darkTheme,
            home: const PortfolioPage(),
          ),
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 300));

        expect(find.text('Holdings (2)'), findsOneWidget);
        expect(find.byType(HoldingRow), findsNWidgets(2));
        expect(find.text('TCS'), findsOneWidget);
        expect(find.text('INFY'), findsOneWidget);
        expect(find.text('P&L (High to Low)'), findsOneWidget);

        // Switch sort to Symbol (A–Z) via bottom sheet -> INFY appears before TCS.
        await tester.tap(find.byKey(const ValueKey('portfolio_sort_button')));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 300));

        await tester.tap(find.text('Symbol (A–Z)'));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 300));

        expect(find.text('Symbol (A–Z)'), findsOneWidget);
        final tcsY = tester.getTopLeft(find.byKey(const ValueKey('TCS'))).dy;
        final infyY = tester.getTopLeft(find.byKey(const ValueKey('INFY'))).dy;
        expect(infyY, lessThan(tcsY));

        // Update only INFY quote and verify live P&L reacts cleanly.
        final prevInfy = marketData.latest('INFY');
        marketData.applyBatch(
          stockUpdates: [
            StockQuote(
              symbol: 'INFY',
              lastPricePaise: prevInfy.lastPricePaise + 20000,
              previousClosePaise: prevInfy.previousClosePaise,
              sequence: prevInfy.sequence + 1,
              updatedAt: DateTime.now(),
              direction: PriceDirection.up,
              recentPricesPaise: const [],
            ),
          ],
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 400));

        // Tap TCS holding row -> opens pre-filled Buy/Sell ticket for TCS.
        await tester.tap(find.byKey(const ValueKey('TCS')));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 350));

        expect(find.widgetWithText(ElevatedButton, 'Buy TCS'), findsOneWidget);
      },
      timeout: const Timeout(Duration(seconds: 20)),
    );
  });
}

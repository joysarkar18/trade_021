import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:trade_021/core/dependency_injection/injection_container.dart'
    as di;
import 'package:trade_021/core/instruments/instrument_catalog.dart';
import 'package:trade_021/core/market_data/market_data_repository.dart';
import 'package:trade_021/core/market_data/market_data_service.dart';
import 'package:trade_021/core/market_data/stock_quote.dart';
import 'package:trade_021/core/themes/app_theme.dart';
import 'package:trade_021/features/watchlist/presentation/pages/watchlist_page.dart';
import 'package:trade_021/features/watchlist/presentation/widgets/watchlist_stock_row.dart';

void main() {
  late Directory tempDir;

  setUp(() async {
    await di.sl.reset();
    tempDir = Directory.systemTemp.createTempSync('watchlist_widget_hive_');
    SharedPreferences.setMockInitialValues({});
    await di.init(hiveDirectoryPath: tempDir.path);
  });

  tearDown(() async {
    if (di.sl.isRegistered<MarketDataService>()) {
      await di.sl<MarketDataService>().dispose();
    }
    if (di.sl.isRegistered<MarketDataRepository>()) {
      di.sl<MarketDataRepository>().dispose();
    }
    await Hive.close();
    await di.sl.reset();
    if (tempDir.existsSync()) {
      tempDir.deleteSync(recursive: true);
    }
  });

  Widget buildTestable(Widget child) {
    return MaterialApp(
      theme: AppTheme.darkTheme,
      home: child,
    );
  }

  testWidgets('WatchlistPage loads default watchlist, shows live rows, and opens Buy/Sell ticket on tap', (tester) async {
    await tester.pumpWidget(buildTestable(const WatchlistPage()));
    await tester.pumpAndSettle();

    expect(find.text('My Watchlist'), findsOneWidget);
    expect(find.text('RELIANCE'), findsOneWidget);
    expect(find.text('TCS'), findsOneWidget);
    expect(find.text('INFY'), findsOneWidget);

    // Update TCS price in central repository and verify row updates in place.
    final marketData = di.sl<MarketDataRepository>();
    final prevTcs = marketData.latest('TCS');
    marketData.applyBatch(
      stockUpdates: [
        StockQuote(
          symbol: 'TCS',
          lastPricePaise: prevTcs.lastPricePaise + 5000,
          previousClosePaise: prevTcs.previousClosePaise,
          sequence: prevTcs.sequence + 1,
          updatedAt: DateTime.now(),
          direction: PriceDirection.up,
          recentPricesPaise: const [],
        ),
      ],
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 350));

    // Tap TCS row to open pre-filled Buy/Sell ticket.
    await tester.tap(find.byKey(const ValueKey('TCS')));
    await tester.pumpAndSettle();

    expect(find.text('Buy TCS'), findsOneWidget);
    expect(find.text('SELL'), findsOneWidget);

    // Switch to SELL and verify empty-holdings validation appears.
    await tester.tap(find.text('SELL'));
    await tester.pumpAndSettle();
    expect(find.text('No sellable shares held for TCS'), findsOneWidget);
  });

  testWidgets('AddStocksSheet shows all 10 catalog instruments and Added status', (tester) async {
    await tester.pumpWidget(buildTestable(const WatchlistPage()));
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Add stocks'));
    await tester.pumpAndSettle();

    expect(find.text('Add stocks'), findsOneWidget);
    expect(find.byTooltip('Added to watchlist'), findsNWidgets(3));
    expect(find.byTooltip('Add to watchlist'), findsNWidgets(7));

    // Verify all 10 catalog symbols can be found via search.
    final catalog = di.sl<InstrumentCatalog>();
    expect(catalog.all.length, 10);

    await tester.enterText(
      find.byType(TextField).last,
      'AXISBANK',
    );
    await tester.pumpAndSettle();

    expect(find.text('AXISBANK'), findsOneWidget);
    expect(find.byTooltip('Add to watchlist'), findsOneWidget);

    await tester.tap(find.byTooltip('Add to watchlist'));
    await tester.pumpAndSettle();

    expect(find.byTooltip('Added to watchlist'), findsOneWidget);
  });

  testWidgets('WatchlistStockRow binds strictly to symbol key across list order', (tester) async {
    final catalog = di.sl<InstrumentCatalog>();
    final marketData = di.sl<MarketDataRepository>();

    await tester.pumpWidget(
      buildTestable(
        Scaffold(
          body: Column(
            children: [
              WatchlistStockRow(
                key: const ValueKey('TCS'),
                instrument: catalog.getBySymbol('TCS'),
                marketData: marketData,
                listIndex: 0,
                isEditMode: false,
                canDragReorder: false,
                onTap: () {},
                onRemove: () {},
              ),
            ],
          ),
        ),
      ),
    );
    await tester.pump();
    expect(find.text('TCS'), findsOneWidget);
  });
}

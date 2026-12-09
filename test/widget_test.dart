import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:trade_021/app.dart';
import 'package:trade_021/core/dependency_injection/injection_container.dart' as di;
import 'package:trade_021/core/market_data/market_data_repository.dart';
import 'package:trade_021/core/market_data/market_data_service.dart';

void main() {
  late Directory tempDir;

  setUp(() async {
    await di.sl.reset();
    tempDir = Directory.systemTemp.createTempSync('widget_smoke_hive_');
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

  testWidgets('App smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(const MyApp());
    expect(find.byType(MyApp), findsOneWidget);
  });
}

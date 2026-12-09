import 'dart:io';

import 'package:flutter/services.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:material_ui/material_ui.dart';
import 'package:trade_021/routes/app_routes.dart';

/// Centralized Hive NoSQL local database managing persisted application state,
/// watchlists, and trading state across app launches.
class HiveDatabase {
  static const String watchlistsBoxName = '021_trade_watchlists_box';
  static const String tradingBoxName = '021_trade_trading_box';
  static const String appStateBoxName = '021_trade_app_state_box';

  static const String lastRouteKey = 'last_route';
  static const String themeModeKey = 'theme_mode';
  static const String homeFilterKey = 'home_filter';
  static const String marketTickRateKey = 'market_tick_rate';

  static const Set<String> _validAuthenticatedRoutes = {
    Routes.home,
    Routes.watchlist,
    Routes.market,
    Routes.portfolio,
    Routes.orders,
  };

  final Box<dynamic> watchlistsBox;
  final Box<dynamic> tradingBox;
  final Box<dynamic> appStateBox;

  HiveDatabase._({
    required this.watchlistsBox,
    required this.tradingBox,
    required this.appStateBox,
  });

  /// Initializes Hive and opens all application boxes.
  ///
  /// When [directoryPath] is provided (for example in automated tests), Hive
  /// initializes inside that directory directly instead of `path_provider`.
  static Future<HiveDatabase> init({String? directoryPath}) async {
    if (directoryPath != null) {
      await Hive.close();
      Hive.init(directoryPath);
    } else {
      try {
        await Hive.initFlutter();
      } on MissingPluginException {
        await Hive.close();
        final tempDir = Directory.systemTemp.createTempSync('trade_021_hive_');
        Hive.init(tempDir.path);
      }
    }

    final watchlistsBox = await _openBoxSafe(watchlistsBoxName);
    final tradingBox = await _openBoxSafe(tradingBoxName);
    final appStateBox = await _openBoxSafe(appStateBoxName);

    return HiveDatabase._(
      watchlistsBox: watchlistsBox,
      tradingBox: tradingBox,
      appStateBox: appStateBox,
    );
  }

  static Future<Box<dynamic>> _openBoxSafe(String name) async {
    try {
      if (Hive.isBoxOpen(name)) {
        return Hive.box<dynamic>(name);
      }
      return await Hive.openBox<dynamic>(name);
    } catch (e) {
      debugPrint('Hive box "$name" recovery after open failure: $e');
      await Hive.deleteBoxFromDisk(name);
      return Hive.openBox<dynamic>(name);
    }
  }

  /// Last visited authenticated tab route stored in Hive.
  String get lastRoute {
    final raw = appStateBox.get(lastRouteKey);
    if (raw is String && _validAuthenticatedRoutes.contains(raw)) {
      return raw;
    }
    return Routes.home;
  }

  Future<void> setLastRoute(String route) async {
    if (!_validAuthenticatedRoutes.contains(route)) return;
    await appStateBox.put(lastRouteKey, route);
  }

  /// Persisted theme preference (`light`, `dark`, or `system`).
  ThemeMode get themeMode {
    final raw = appStateBox.get(themeModeKey);
    if (raw == ThemeMode.light.name) return ThemeMode.light;
    if (raw == ThemeMode.dark.name) return ThemeMode.dark;
    return ThemeMode.system;
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    await appStateBox.put(themeModeKey, mode.name);
  }

  /// Last selected Home stock filter (`all`, `gainers`, or `losers`).
  String? get homeFilterName {
    final raw = appStateBox.get(homeFilterKey);
    return raw is String ? raw : null;
  }

  Future<void> setHomeFilterName(String filterName) async {
    await appStateBox.put(homeFilterKey, filterName);
  }

  /// Last configured market feed tick rate (ticks/sec per instrument).
  int get marketTickRate {
    final raw = appStateBox.get(marketTickRateKey);
    if (raw is int && (raw == 1 || raw == 5 || raw == 10)) {
      return raw;
    }
    return 1;
  }

  Future<void> setMarketTickRate(int rate) async {
    if (rate != 1 && rate != 5 && rate != 10) return;
    await appStateBox.put(marketTickRateKey, rate);
  }

  /// Resets saved UI & feed preferences while preserving theme mode.
  Future<void> resetAppState() async {
    await Future.wait([
      appStateBox.delete(lastRouteKey),
      appStateBox.delete(homeFilterKey),
      appStateBox.delete(marketTickRateKey),
    ]);
  }

  /// Clears all Hive boxes (used by full data reset or test teardown).
  Future<void> clearAll() async {
    await Future.wait([
      watchlistsBox.clear(),
      tradingBox.clear(),
      appStateBox.clear(),
    ]);
  }
}

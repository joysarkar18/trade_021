import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:trade_021/core/error/exceptions.dart';
import 'package:trade_021/core/instruments/instrument_catalog.dart';
import 'package:trade_021/core/storage/hive_database.dart';
import 'package:trade_021/features/watchlist/data/models/watchlist_model.dart';
import 'package:trade_021/features/watchlist/domain/entities/watchlist.dart';

abstract class WatchlistLocalDataSource {
  Future<WatchlistsSnapshot> loadSnapshot();
  Future<void> saveSnapshot(WatchlistsSnapshot snapshot);
  Future<WatchlistsSnapshot> resetToDefault();
}

/// Hive-backed local NoSQL storage for watchlists with one-time migration
/// from legacy `SharedPreferences` (`021_trade.watchlists.v1`).
class WatchlistLocalDataSourceImpl implements WatchlistLocalDataSource {
  static const String storageKey = '021_trade.watchlists.v1';
  static const String hiveSnapshotKey = 'snapshot';

  final HiveDatabase hiveDatabase;
  final InstrumentCatalog catalog;
  final SharedPreferences? legacyPrefs;

  WatchlistLocalDataSourceImpl({
    required this.hiveDatabase,
    required this.catalog,
    this.legacyPrefs,
  });

  @override
  Future<WatchlistsSnapshot> loadSnapshot() async {
    try {
      final rawHive = hiveDatabase.watchlistsBox.get(hiveSnapshotKey);
      if (rawHive != null) {
        final parsed = WatchlistsSnapshotModel.fromJson(
          rawHive,
          catalog: catalog,
        );
        if (parsed != null) {
          return parsed;
        }
        debugPrint(
          'Watchlist Hive storage schema invalid; recovering to default watchlist.',
        );
        final fallback = _createDefaultSnapshot();
        await saveSnapshot(fallback);
        return fallback;
      }

      // One-time migration from legacy SharedPreferences storage if present.
      final rawLegacy = legacyPrefs?.getString(storageKey);
      if (rawLegacy != null && rawLegacy.trim().isNotEmpty) {
        final decoded = jsonDecode(rawLegacy);
        final parsed = WatchlistsSnapshotModel.fromJson(
          decoded,
          catalog: catalog,
        );
        if (parsed != null) {
          await saveSnapshot(parsed);
          return parsed;
        }
        debugPrint(
          'Watchlist legacy schema invalid; recovering to default watchlist.',
        );
      }

      final seeded = _createDefaultSnapshot();
      await saveSnapshot(seeded);
      return seeded;
    } on CacheException {
      rethrow;
    } catch (e) {
      debugPrint('Watchlist storage corrupt ($e); recovering to defaults.');
      final fallback = _createDefaultSnapshot();
      try {
        await saveSnapshot(fallback);
      } catch (_) {
        // Ignore secondary write failures during recovery.
      }
      return fallback;
    }
  }

  @override
  Future<void> saveSnapshot(WatchlistsSnapshot snapshot) async {
    try {
      final encodedMap = WatchlistsSnapshotModel.toJson(snapshot);
      await hiveDatabase.watchlistsBox.put(hiveSnapshotKey, encodedMap);
    } catch (e) {
      throw CacheException(
        message: 'Failed to save watchlists locally: $e',
      );
    }
  }

  @override
  Future<WatchlistsSnapshot> resetToDefault() async {
    final seeded = _createDefaultSnapshot();
    await saveSnapshot(seeded);
    return seeded;
  }

  WatchlistsSnapshot _createDefaultSnapshot() {
    final now = DateTime.now().toUtc();
    const demoCandidates = ['RELIANCE', 'TCS', 'INFY'];
    final defaultSymbols = demoCandidates
        .where(catalog.contains)
        .toList(growable: false);

    final defaultList = Watchlist(
      id: 'watchlist-default',
      name: 'My Watchlist',
      symbols: List<String>.unmodifiable(defaultSymbols),
      createdAt: now,
      updatedAt: now,
    );

    return WatchlistsSnapshot(
      watchlists: List<Watchlist>.unmodifiable([defaultList]),
      selectedWatchlistId: defaultList.id,
      sortOption: WatchlistSortOption.custom,
    );
  }
}

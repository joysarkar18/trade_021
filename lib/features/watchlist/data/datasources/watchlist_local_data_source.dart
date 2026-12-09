import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:trade_021/core/error/exceptions.dart';
import 'package:trade_021/core/instruments/instrument_catalog.dart';
import 'package:trade_021/features/watchlist/data/models/watchlist_model.dart';
import 'package:trade_021/features/watchlist/domain/entities/watchlist.dart';

abstract class WatchlistLocalDataSource {
  Future<WatchlistsSnapshot> loadSnapshot();
  Future<void> saveSnapshot(WatchlistsSnapshot snapshot);
  Future<WatchlistsSnapshot> resetToDefault();
}

/// `SharedPreferences`-backed local storage for watchlists under `021_trade.watchlists.v1`.
class WatchlistLocalDataSourceImpl implements WatchlistLocalDataSource {
  static const String storageKey = '021_trade.watchlists.v1';

  final SharedPreferences prefs;
  final InstrumentCatalog catalog;

  WatchlistLocalDataSourceImpl({
    required this.prefs,
    required this.catalog,
  });

  @override
  Future<WatchlistsSnapshot> loadSnapshot() async {
    try {
      final rawString = prefs.getString(storageKey);
      if (rawString == null || rawString.trim().isEmpty) {
        final seeded = _createDefaultSnapshot();
        await saveSnapshot(seeded);
        return seeded;
      }

      final decoded = jsonDecode(rawString);
      final parsed = WatchlistsSnapshotModel.fromJson(
        decoded,
        catalog: catalog,
      );
      if (parsed == null) {
        debugPrint(
          'Watchlist storage schema invalid; recovering to default watchlist.',
        );
        final fallback = _createDefaultSnapshot();
        await saveSnapshot(fallback);
        return fallback;
      }
      return parsed;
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
    final encoded = jsonEncode(WatchlistsSnapshotModel.toJson(snapshot));
    final ok = await prefs.setString(storageKey, encoded);
    if (!ok) {
      throw const CacheException(message: 'Failed to save watchlists locally.');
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

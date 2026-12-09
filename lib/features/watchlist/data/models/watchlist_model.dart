import 'package:flutter/foundation.dart';
import 'package:trade_021/core/instruments/instrument_catalog.dart';
import 'package:trade_021/features/watchlist/domain/entities/watchlist.dart';

/// Serialization helpers for persisting [Watchlist] and [WatchlistsSnapshot].
class WatchlistModel extends Watchlist {
  const WatchlistModel({
    required super.id,
    required super.name,
    required super.symbols,
    required super.createdAt,
    required super.updatedAt,
  });

  factory WatchlistModel.fromEntity(Watchlist entity) => WatchlistModel(
        id: entity.id,
        name: entity.name,
        symbols: List<String>.unmodifiable(entity.symbols),
        createdAt: entity.createdAt,
        updatedAt: entity.updatedAt,
      );

  Map<String, Object?> toJson() => <String, Object?>{
        'id': id,
        'name': name,
        'symbols': symbols,
        'createdAt': createdAt.toIso8601String(),
        'updatedAt': updatedAt.toIso8601String(),
      };

  static WatchlistModel? fromJson(
    Object? raw, {
    required InstrumentCatalog catalog,
  }) {
    if (raw is! Map) return null;
    final id = raw['id'];
    final name = raw['name'];
    if (id is! String || id.trim().isEmpty) return null;
    if (name is! String || name.trim().isEmpty) return null;

    final rawSymbols = raw['symbols'];
    final validatedSymbols = <String>[];
    final seen = <String>{};
    if (rawSymbols is List) {
      for (final item in rawSymbols) {
        if (item is! String) continue;
        final normalized = item.trim().toUpperCase();
        if (!catalog.contains(normalized)) {
          debugPrint(
            'Watchlist recovery: dropped unknown symbol "$item" from "$name".',
          );
          continue;
        }
        if (seen.add(normalized)) {
          validatedSymbols.add(normalized);
        }
      }
    }

    final now = DateTime.now().toUtc();
    final createdAt = _parseDate(raw['createdAt']) ?? now;
    final updatedAt = _parseDate(raw['updatedAt']) ?? createdAt;

    return WatchlistModel(
      id: id,
      name: name.trim(),
      symbols: List<String>.unmodifiable(validatedSymbols),
      createdAt: createdAt,
      updatedAt: updatedAt,
    );
  }

  static DateTime? _parseDate(Object? raw) {
    if (raw is String) return DateTime.tryParse(raw);
    return null;
  }
}

class WatchlistsSnapshotModel {
  static const int currentVersion = 1;

  const WatchlistsSnapshotModel._();

  static Map<String, Object?> toJson(WatchlistsSnapshot snapshot) {
    return <String, Object?>{
      'version': currentVersion,
      'selectedWatchlistId': snapshot.selectedWatchlistId,
      'sortOption': snapshot.sortOption.name,
      'watchlists': snapshot.watchlists
          .map((w) => WatchlistModel.fromEntity(w).toJson())
          .toList(growable: false),
    };
  }

  static WatchlistsSnapshot? fromJson(
    Object? raw, {
    required InstrumentCatalog catalog,
  }) {
    if (raw is! Map) return null;
    final version = raw['version'];
    if (version is! int || version != currentVersion) return null;

    final rawLists = raw['watchlists'];
    if (rawLists is! List) return null;

    final watchlists = <Watchlist>[];
    final seenIds = <String>{};
    for (final entry in rawLists) {
      final parsed = WatchlistModel.fromJson(entry, catalog: catalog);
      if (parsed != null && seenIds.add(parsed.id)) {
        watchlists.add(parsed);
      }
    }

    final selectedRaw = raw['selectedWatchlistId'];
    String? selectedId = selectedRaw is String ? selectedRaw : null;
    if (selectedId != null && !watchlists.any((w) => w.id == selectedId)) {
      selectedId = watchlists.isEmpty ? null : watchlists.first.id;
    } else if (selectedId == null && watchlists.isNotEmpty) {
      selectedId = watchlists.first.id;
    }

    final sortRaw = raw['sortOption'];
    final sortOption = WatchlistSortOption.values.firstWhere(
      (o) => o.name == sortRaw,
      orElse: () => WatchlistSortOption.custom,
    );

    return WatchlistsSnapshot(
      watchlists: List<Watchlist>.unmodifiable(watchlists),
      selectedWatchlistId: selectedId,
      sortOption: sortOption,
    );
  }
}

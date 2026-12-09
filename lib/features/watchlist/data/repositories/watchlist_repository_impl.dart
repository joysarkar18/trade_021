import 'package:dartz/dartz.dart';
import 'package:flutter/foundation.dart';
import 'package:trade_021/core/error/exceptions.dart';
import 'package:trade_021/core/error/failures.dart';
import 'package:trade_021/core/instruments/instrument_catalog.dart';
import 'package:trade_021/features/watchlist/data/datasources/watchlist_local_data_source.dart';
import 'package:trade_021/features/watchlist/domain/entities/watchlist.dart';
import 'package:trade_021/features/watchlist/domain/repositories/watchlist_repository.dart';

class WatchlistRepositoryImpl implements WatchlistRepository {
  static const int maxWatchlistNameLength = 30;

  final WatchlistLocalDataSource localDataSource;
  final InstrumentCatalog catalog;
  final ValueNotifier<WatchlistsSnapshot?> _snapshotNotifier =
      ValueNotifier<WatchlistsSnapshot?>(null);

  WatchlistsSnapshot? _cached;
  int _idSequence = 0;

  WatchlistRepositoryImpl({
    required this.localDataSource,
    required this.catalog,
  });

  @override
  ValueListenable<WatchlistsSnapshot?> get snapshotListenable =>
      _snapshotNotifier;

  @override
  Future<Either<Failure, WatchlistsSnapshot>> loadSnapshot() async {
    try {
      final loaded = await localDataSource.loadSnapshot();
      _cached = loaded;
      _snapshotNotifier.value = loaded;
      return Right(loaded);
    } on CacheException catch (e) {
      return Left(CacheFailure(message: e.message));
    } catch (e) {
      return Left(CacheFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, WatchlistsSnapshot>> resetToDefault() async {
    try {
      final reset = await localDataSource.resetToDefault();
      _cached = reset;
      _snapshotNotifier.value = reset;
      return Right(reset);
    } on CacheException catch (e) {
      return Left(CacheFailure(message: e.message));
    } catch (e) {
      return Left(CacheFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, WatchlistsSnapshot>> createWatchlist(
    String name,
  ) async {
    return _mutate((current) {
      final validated = _validateName(name, current.watchlists);
      final now = DateTime.now().toUtc();
      _idSequence += 1;
      final newList = Watchlist(
        id: 'wl-${now.microsecondsSinceEpoch}-$_idSequence',
        name: validated,
        symbols: const <String>[],
        createdAt: now,
        updatedAt: now,
      );
      return current.copyWith(
        watchlists: [...current.watchlists, newList],
        selectedWatchlistId: () => newList.id,
      );
    });
  }

  @override
  Future<Either<Failure, WatchlistsSnapshot>> renameWatchlist({
    required String id,
    required String newName,
  }) async {
    return _mutate((current) {
      final index = current.watchlists.indexWhere((w) => w.id == id);
      if (index == -1) {
        throw const ValidationException(message: 'Watchlist not found.');
      }
      final validated = _validateName(
        newName,
        current.watchlists,
        ignoreId: id,
      );
      final target = current.watchlists[index];
      final updatedList = target.copyWith(
        name: validated,
        updatedAt: DateTime.now().toUtc(),
      );
      final nextLists = List<Watchlist>.of(current.watchlists);
      nextLists[index] = updatedList;

      return current.copyWith(watchlists: nextLists);
    });
  }

  @override
  Future<Either<Failure, WatchlistsSnapshot>> deleteWatchlist(String id) async {
    return _mutate((current) {
      final index = current.watchlists.indexWhere((w) => w.id == id);
      if (index == -1) {
        throw const ValidationException(message: 'Watchlist not found.');
      }

      final nextLists = List<Watchlist>.of(current.watchlists)..removeAt(index);
      String? nextSelectedId = current.selectedWatchlistId;
      if (nextSelectedId == id ||
          !nextLists.any((w) => w.id == nextSelectedId)) {
        if (nextLists.isEmpty) {
          nextSelectedId = null;
        } else {
          final fallbackIndex = index.clamp(0, nextLists.length - 1);
          nextSelectedId = nextLists[fallbackIndex].id;
        }
      }

      return current.copyWith(
        watchlists: nextLists,
        selectedWatchlistId: () => nextSelectedId,
      );
    });
  }

  @override
  Future<Either<Failure, WatchlistsSnapshot>> selectWatchlist(String id) async {
    return _mutate((current) {
      if (!current.watchlists.any((w) => w.id == id)) {
        throw const ValidationException(message: 'Watchlist not found.');
      }
      if (current.selectedWatchlistId == id) return current;
      return current.copyWith(selectedWatchlistId: () => id);
    });
  }

  @override
  Future<Either<Failure, WatchlistsSnapshot>> addStock({
    required String watchlistId,
    required String symbol,
  }) async {
    return _mutate((current) {
      final normalized = symbol.trim().toUpperCase();
      if (!catalog.contains(normalized)) {
        throw ValidationException(message: 'Unsupported stock symbol: $symbol');
      }
      final index = current.watchlists.indexWhere((w) => w.id == watchlistId);
      if (index == -1) {
        throw const ValidationException(message: 'Watchlist not found.');
      }
      final target = current.watchlists[index];
      if (target.symbols.contains(normalized)) {
        return current;
      }

      final nextLists = List<Watchlist>.of(current.watchlists);
      nextLists[index] = target.copyWith(
        symbols: [...target.symbols, normalized],
        updatedAt: DateTime.now().toUtc(),
      );
      return current.copyWith(watchlists: nextLists);
    });
  }

  @override
  Future<Either<Failure, WatchlistsSnapshot>> removeStock({
    required String watchlistId,
    required String symbol,
  }) async {
    return _mutate((current) {
      final normalized = symbol.trim().toUpperCase();
      final index = current.watchlists.indexWhere((w) => w.id == watchlistId);
      if (index == -1) {
        throw const ValidationException(message: 'Watchlist not found.');
      }
      final target = current.watchlists[index];
      if (!target.symbols.contains(normalized)) {
        return current;
      }

      final nextSymbols = List<String>.of(target.symbols)..remove(normalized);
      final nextLists = List<Watchlist>.of(current.watchlists);
      nextLists[index] = target.copyWith(
        symbols: nextSymbols,
        updatedAt: DateTime.now().toUtc(),
      );
      return current.copyWith(watchlists: nextLists);
    });
  }

  @override
  Future<Either<Failure, WatchlistsSnapshot>> restoreStockAt({
    required String watchlistId,
    required String symbol,
    required int index,
  }) async {
    return _mutate((current) {
      final normalized = symbol.trim().toUpperCase();
      if (!catalog.contains(normalized)) {
        throw ValidationException(message: 'Unsupported stock symbol: $symbol');
      }
      final listIndex =
          current.watchlists.indexWhere((w) => w.id == watchlistId);
      if (listIndex == -1) {
        throw const ValidationException(message: 'Watchlist not found.');
      }
      final target = current.watchlists[listIndex];
      if (target.symbols.contains(normalized)) {
        return current;
      }

      final nextSymbols = List<String>.of(target.symbols);
      final clampedIndex = index.clamp(0, nextSymbols.length);
      nextSymbols.insert(clampedIndex, normalized);

      final nextLists = List<Watchlist>.of(current.watchlists);
      nextLists[listIndex] = target.copyWith(
        symbols: nextSymbols,
        updatedAt: DateTime.now().toUtc(),
      );
      return current.copyWith(watchlists: nextLists);
    });
  }

  @override
  Future<Either<Failure, WatchlistsSnapshot>> reorderStocks({
    required String watchlistId,
    required int oldIndex,
    required int newIndex,
  }) async {
    return _mutate((current) {
      final listIndex =
          current.watchlists.indexWhere((w) => w.id == watchlistId);
      if (listIndex == -1) {
        throw const ValidationException(message: 'Watchlist not found.');
      }
      final target = current.watchlists[listIndex];
      if (oldIndex < 0 ||
          oldIndex >= target.symbols.length ||
          newIndex < 0 ||
          newIndex >= target.symbols.length) {
        return current;
      }

      if (oldIndex == newIndex) return current;

      final nextSymbols = List<String>.of(target.symbols);
      final moved = nextSymbols.removeAt(oldIndex);
      nextSymbols.insert(newIndex, moved);

      final nextLists = List<Watchlist>.of(current.watchlists);
      nextLists[listIndex] = target.copyWith(
        symbols: nextSymbols,
        updatedAt: DateTime.now().toUtc(),
      );
      return current.copyWith(watchlists: nextLists);
    });
  }

  @override
  Future<Either<Failure, WatchlistsSnapshot>> setSortOption(
    WatchlistSortOption sortOption,
  ) async {
    return _mutate((current) {
      if (current.sortOption == sortOption) return current;
      return current.copyWith(sortOption: sortOption);
    });
  }

  Future<Either<Failure, WatchlistsSnapshot>> _mutate(
    WatchlistsSnapshot Function(WatchlistsSnapshot current) transform,
  ) async {
    try {
      final current = _cached ?? await localDataSource.loadSnapshot();
      final next = transform(current);
      if (next != current) {
        await localDataSource.saveSnapshot(next);
      }
      _cached = next;
      _snapshotNotifier.value = next;
      return Right(next);
    } on ValidationException catch (e) {
      return Left(ValidationFailure(message: e.message));
    } on CacheException catch (e) {
      return Left(CacheFailure(message: e.message));
    } catch (e) {
      return Left(CacheFailure(message: e.toString()));
    }
  }

  String _validateName(
    String rawName,
    List<Watchlist> existing, {
    String? ignoreId,
  }) {
    final trimmed = rawName.trim();
    if (trimmed.isEmpty) {
      throw const ValidationException(
        message: 'Watchlist name cannot be empty.',
      );
    }
    if (trimmed.length > maxWatchlistNameLength) {
      throw const ValidationException(
        message:
            'Watchlist name must be $maxWatchlistNameLength characters or fewer.',
      );
    }
    final lower = trimmed.toLowerCase();
    final duplicate = existing.any(
      (w) => w.id != ignoreId && w.name.trim().toLowerCase() == lower,
    );
    if (duplicate) {
      throw ValidationException(
        message: 'A watchlist named "$trimmed" already exists.',
      );
    }
    return trimmed;
  }

  @override
  void dispose() {
    _snapshotNotifier.dispose();
  }
}

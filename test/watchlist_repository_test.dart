import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:trade_021/core/instruments/instrument_catalog.dart';
import 'package:trade_021/core/storage/hive_database.dart';
import 'package:trade_021/features/watchlist/data/datasources/watchlist_local_data_source.dart';
import 'package:trade_021/features/watchlist/data/repositories/watchlist_repository_impl.dart';
import 'package:trade_021/features/watchlist/domain/entities/watchlist.dart';

void main() {
  late InstrumentCatalog catalog;
  late SharedPreferences prefs;
  late HiveDatabase hiveDatabase;
  late Directory tempDir;
  late WatchlistLocalDataSourceImpl localDataSource;
  late WatchlistRepositoryImpl repository;

  Future<WatchlistRepositoryImpl> createRepo({
    Map<String, Object> initialPrefs = const {},
  }) async {
    SharedPreferences.setMockInitialValues(initialPrefs);
    prefs = await SharedPreferences.getInstance();
    localDataSource = WatchlistLocalDataSourceImpl(
      hiveDatabase: hiveDatabase,
      catalog: catalog,
      legacyPrefs: prefs,
    );
    return WatchlistRepositoryImpl(
      localDataSource: localDataSource,
      catalog: catalog,
    );
  }

  setUp(() async {
    tempDir = Directory.systemTemp.createTempSync('watchlist_repo_hive_');
    hiveDatabase = await HiveDatabase.init(directoryPath: tempDir.path);
    catalog = InstrumentCatalog();
    repository = await createRepo();
  });

  tearDown(() async {
    await Hive.close();
    if (tempDir.existsSync()) {
      tempDir.deleteSync(recursive: true);
    }
  });

  test('initial launch seeds My Watchlist and persists in Hive across restart', () async {
    final initial = await repository.loadSnapshot();
    final snapshot = initial.getOrElse(() => throw StateError('Expected right'));

    expect(snapshot.watchlists.length, 1);
    expect(snapshot.watchlists.first.name, 'My Watchlist');
    expect(snapshot.watchlists.first.symbols, ['RELIANCE', 'TCS', 'INFY']);

    // Simulate app restart reading the same Hive store.
    final restartedHive = await HiveDatabase.init(directoryPath: tempDir.path);
    final restartedRepo = WatchlistRepositoryImpl(
      localDataSource: WatchlistLocalDataSourceImpl(
        hiveDatabase: restartedHive,
        catalog: catalog,
      ),
      catalog: catalog,
    );
    final reloaded = await restartedRepo.loadSnapshot();
    expect(reloaded.isRight(), isTrue);
    expect(
      reloaded.getOrElse(() => throw StateError('Expected right')).watchlists.first.name,
      'My Watchlist',
    );
  });

  test('createWatchlist validates blank, max length, and case-insensitive duplicates', () async {
    await repository.loadSnapshot();

    final blank = await repository.createWatchlist('   ');
    expect(blank.isLeft(), isTrue);

    final tooLong = await repository.createWatchlist('A' * 31);
    expect(tooLong.isLeft(), isTrue);

    final duplicate = await repository.createWatchlist('  my watchlist ');
    expect(duplicate.isLeft(), isTrue);

    final created = await repository.createWatchlist('  Banking  ');
    expect(created.isRight(), isTrue);
    final snap = created.getOrElse(() => throw StateError('Expected right'));
    expect(snap.watchlists.length, 2);
    expect(snap.selectedWatchlist?.name, 'Banking');
    expect(snap.selectedWatchlist?.symbols, isEmpty);
  });

  test('renameWatchlist keeps id and symbols unchanged', () async {
    final loaded = (await repository.loadSnapshot())
        .getOrElse(() => throw StateError('Expected right'));
    final defaultList = loaded.watchlists.first;

    final renamed = await repository.renameWatchlist(
      id: defaultList.id,
      newName: 'Core Leaders',
    );
    final snap = renamed.getOrElse(() => throw StateError('Expected right'));

    expect(snap.watchlists.first.id, defaultList.id);
    expect(snap.watchlists.first.name, 'Core Leaders');
    expect(snap.watchlists.first.symbols, defaultList.symbols);
  });

  test('deleteWatchlist deletes only target list and preserves others', () async {
    await repository.loadSnapshot();
    final created = (await repository.createWatchlist('IT Stocks'))
        .getOrElse(() => throw StateError('Expected right'));
    final itList = created.watchlists.last;

    final deleted = await repository.deleteWatchlist(itList.id);
    final snap = deleted.getOrElse(() => throw StateError('Expected right'));

    expect(snap.watchlists.length, 1);
    expect(snap.watchlists.first.name, 'My Watchlist');
    expect(snap.selectedWatchlistId, snap.watchlists.first.id);
  });

  test('addStock prevents duplicate in same list but allows same stock in second list', () async {
    final initial = (await repository.loadSnapshot())
        .getOrElse(() => throw StateError('Expected right'));
    final firstId = initial.watchlists.first.id;

    // Adding TCS again to My Watchlist should not duplicate it.
    final dupAdd = await repository.addStock(watchlistId: firstId, symbol: 'TCS');
    final afterDup = dupAdd.getOrElse(() => throw StateError('Expected right'));
    expect(
      afterDup.watchlists.first.symbols.where((s) => s == 'TCS').length,
      1,
    );

    // Adding TCS to a second watchlist is allowed.
    final created = (await repository.createWatchlist('Tech'))
        .getOrElse(() => throw StateError('Expected right'));
    final secondId = created.watchlists.last.id;
    final addedSecond = await repository.addStock(
      watchlistId: secondId,
      symbol: 'TCS',
    );
    final snap = addedSecond.getOrElse(() => throw StateError('Expected right'));
    expect(snap.watchlists.last.symbols, ['TCS']);
    expect(snap.watchlists.first.symbols, contains('TCS'));
  });

  test('removeStock removes only from selected list and persists', () async {
    final initial = (await repository.loadSnapshot())
        .getOrElse(() => throw StateError('Expected right'));
    final firstId = initial.watchlists.first.id;
    final created = (await repository.createWatchlist('Tech'))
        .getOrElse(() => throw StateError('Expected right'));
    final secondId = created.watchlists.last.id;
    await repository.addStock(watchlistId: secondId, symbol: 'TCS');

    final removed = await repository.removeStock(
      watchlistId: firstId,
      symbol: 'TCS',
    );
    final snap = removed.getOrElse(() => throw StateError('Expected right'));
    expect(snap.watchlists.first.symbols, isNot(contains('TCS')));
    expect(snap.watchlists.last.symbols, contains('TCS'));
  });

  test('reorderStocks persists exact custom order and sort preference does not mutate it', () async {
    final initial = (await repository.loadSnapshot())
        .getOrElse(() => throw StateError('Expected right'));
    final listId = initial.watchlists.first.id;

    final reordered = await repository.reorderStocks(
      watchlistId: listId,
      oldIndex: 0,
      newIndex: 2,
    );
    final afterReorder =
        reordered.getOrElse(() => throw StateError('Expected right'));
    expect(afterReorder.watchlists.first.symbols, ['TCS', 'INFY', 'RELIANCE']);

    final sorted = await repository.setSortOption(WatchlistSortOption.ltpDesc);
    final afterSort = sorted.getOrElse(() => throw StateError('Expected right'));
    expect(afterSort.sortOption, WatchlistSortOption.ltpDesc);
    expect(afterSort.watchlists.first.symbols, ['TCS', 'INFY', 'RELIANCE']);
  });

  test('unknown symbols in stored JSON are discarded safely during recovery', () async {
    repository = await createRepo(
      initialPrefs: <String, Object>{
        WatchlistLocalDataSourceImpl.storageKey: '''
        {
          "version": 1,
          "selectedWatchlistId": "wl-1",
          "watchlists": [
            {
              "id": "wl-1",
              "name": "Saved",
              "symbols": ["TCS", "INVALID_SYM", "INFY"],
              "createdAt": "2026-12-09T10:00:00.000Z",
              "updatedAt": "2026-12-09T10:00:00.000Z"
            }
          ]
        }
        ''',
      },
    );

    final snap = (await repository.loadSnapshot())
        .getOrElse(() => throw StateError('Expected right'));
    expect(snap.watchlists.first.symbols, ['TCS', 'INFY']);
  });

  test('corrupt JSON recovers gracefully to default watchlist', () async {
    repository = await createRepo(
      initialPrefs: <String, Object>{
        WatchlistLocalDataSourceImpl.storageKey: '{not-valid-json',
      },
    );

    final snap = (await repository.loadSnapshot())
        .getOrElse(() => throw StateError('Expected right'));
    expect(snap.watchlists.length, 1);
    expect(snap.watchlists.first.name, 'My Watchlist');
  });
}

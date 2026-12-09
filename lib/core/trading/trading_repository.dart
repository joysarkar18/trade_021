import 'dart:convert';

import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:trade_021/core/instruments/instrument_catalog.dart';
import 'package:trade_021/core/storage/hive_database.dart';

enum OrderSide { buy, sell }

class HoldingPosition extends Equatable {
  final String symbol;
  final int quantity;
  final int costBasisPaise;

  const HoldingPosition({
    required this.symbol,
    required this.quantity,
    required this.costBasisPaise,
  });

  int get averageCostPaise =>
      quantity <= 0 ? 0 : (costBasisPaise / quantity).round();

  Map<String, Object?> toJson() => <String, Object?>{
        'symbol': symbol,
        'quantity': quantity,
        'costBasisPaise': costBasisPaise,
      };

  static HoldingPosition? fromJson(Object? raw) {
    if (raw is! Map) return null;
    final symbol = raw['symbol'];
    final qty = raw['quantity'];
    final cost = raw['costBasisPaise'];
    if (symbol is! String || qty is! int || cost is! int || qty <= 0) {
      return null;
    }
    return HoldingPosition(
      symbol: symbol,
      quantity: qty,
      costBasisPaise: cost,
    );
  }

  @override
  List<Object> get props => [symbol, quantity, costBasisPaise];
}

class ExecutedOrder extends Equatable {
  final String id;
  final String symbol;
  final OrderSide side;
  final int quantity;
  final int executionPricePaise;
  final int totalValuePaise;
  final DateTime executedAt;

  const ExecutedOrder({
    required this.id,
    required this.symbol,
    required this.side,
    required this.quantity,
    required this.executionPricePaise,
    required this.totalValuePaise,
    required this.executedAt,
  });

  Map<String, Object?> toJson() => <String, Object?>{
        'id': id,
        'symbol': symbol,
        'side': side.name,
        'quantity': quantity,
        'executionPricePaise': executionPricePaise,
        'totalValuePaise': totalValuePaise,
        'executedAt': executedAt.toIso8601String(),
      };

  static ExecutedOrder? fromJson(Object? raw) {
    if (raw is! Map) return null;
    final id = raw['id'];
    final symbol = raw['symbol'];
    final sideName = raw['side'];
    final qty = raw['quantity'];
    final price = raw['executionPricePaise'];
    final total = raw['totalValuePaise'];
    final atRaw = raw['executedAt'];
    if (id is! String ||
        symbol is! String ||
        sideName is! String ||
        qty is! int ||
        price is! int ||
        total is! int ||
        atRaw is! String) {
      return null;
    }
    final side = sideName == OrderSide.sell.name ? OrderSide.sell : OrderSide.buy;
    final executedAt = DateTime.tryParse(atRaw);
    if (executedAt == null) return null;

    return ExecutedOrder(
      id: id,
      symbol: symbol,
      side: side,
      quantity: qty,
      executionPricePaise: price,
      totalValuePaise: total,
      executedAt: executedAt,
    );
  }

  @override
  List<Object> get props => [
        id,
        symbol,
        side,
        quantity,
        executionPricePaise,
        totalValuePaise,
        executedAt,
      ];
}

class TradingState extends Equatable {
  static const int defaultInitialBalancePaise = 50000000; // ₹5,00,000.00

  final int walletBalancePaise;
  final Map<String, HoldingPosition> holdings;
  final List<ExecutedOrder> orders;

  const TradingState({
    required this.walletBalancePaise,
    required this.holdings,
    required this.orders,
  });

  factory TradingState.initial() => const TradingState(
        walletBalancePaise: defaultInitialBalancePaise,
        holdings: <String, HoldingPosition>{},
        orders: <ExecutedOrder>[],
      );

  int heldQuantity(String symbol) => holdings[symbol]?.quantity ?? 0;

  @override
  List<Object> get props => [walletBalancePaise, holdings, orders];
}

/// Manages integer-paise wallet, holdings, and Hive-persisted trade execution
/// shared across Watchlist, Market, Portfolio, and Orders.
class TradingRepository {
  static const String storageKey = '021_trade.trading_state.v1';
  static const String hiveStateKey = 'trading_state';

  final HiveDatabase _hiveDatabase;
  final InstrumentCatalog _catalog;
  final ValueNotifier<TradingState> state;

  bool _isExecuting = false;

  TradingRepository({
    required HiveDatabase hiveDatabase,
    required InstrumentCatalog catalog,
    SharedPreferences? legacyPrefs,
  })  : _hiveDatabase = hiveDatabase,
        _catalog = catalog,
        state = ValueNotifier<TradingState>(
          _loadInitialState(hiveDatabase, catalog, legacyPrefs: legacyPrefs),
        );

  static TradingState _loadInitialState(
    HiveDatabase hiveDatabase,
    InstrumentCatalog catalog, {
    SharedPreferences? legacyPrefs,
  }) {
    final rawHive = hiveDatabase.tradingBox.get(hiveStateKey);
    if (rawHive != null) {
      return _decodeTradingMap(rawHive, catalog);
    }

    final rawJson = legacyPrefs?.getString(storageKey);
    if (rawJson != null && rawJson.isNotEmpty) {
      try {
        final decoded = jsonDecode(rawJson);
        final migrated = _decodeTradingMap(decoded, catalog);
        hiveDatabase.tradingBox.put(hiveStateKey, _encodeState(migrated));
        return migrated;
      } catch (_) {
        return TradingState.initial();
      }
    }

    return TradingState.initial();
  }

  static TradingState _decodeTradingMap(
    Object? decoded,
    InstrumentCatalog catalog,
  ) {
    if (decoded is! Map) return TradingState.initial();
    final balance = decoded['walletBalancePaise'];
    if (balance is! int || balance < 0) return TradingState.initial();

    final rawHoldings = decoded['holdings'];
    final holdings = <String, HoldingPosition>{};
    if (rawHoldings is List) {
      for (final item in rawHoldings) {
        final parsed = HoldingPosition.fromJson(item);
        if (parsed != null && catalog.contains(parsed.symbol)) {
          holdings[parsed.symbol] = parsed;
        }
      }
    }

    final rawOrders = decoded['orders'];
    final orders = <ExecutedOrder>[];
    if (rawOrders is List) {
      for (final item in rawOrders) {
        final parsed = ExecutedOrder.fromJson(item);
        if (parsed != null && catalog.contains(parsed.symbol)) {
          orders.add(parsed);
        }
      }
    }

    return TradingState(
      walletBalancePaise: balance,
      holdings: Map<String, HoldingPosition>.unmodifiable(holdings),
      orders: List<ExecutedOrder>.unmodifiable(orders),
    );
  }

  static Map<String, Object?> _encodeState(TradingState nextState) {
    return <String, Object?>{
      'version': 1,
      'walletBalancePaise': nextState.walletBalancePaise,
      'holdings': nextState.holdings.values
          .map((h) => h.toJson())
          .toList(growable: false),
      'orders':
          nextState.orders.map((o) => o.toJson()).toList(growable: false),
    };
  }

  /// Resets wallet balance, holdings, and orders in Hive back to defaults.
  Future<void> resetToDefault() async {
    final initial = TradingState.initial();
    await _hiveDatabase.tradingBox.put(hiveStateKey, _encodeState(initial));
    state.value = initial;
  }

  Future<ExecutedOrder> executeOrder({
    required String symbol,
    required OrderSide side,
    required int quantity,
    required int executionPricePaise,
  }) async {
    if (_isExecuting) {
      throw StateError('Another order is currently being processed.');
    }
    _isExecuting = true;

    try {
      final normalized = symbol.trim().toUpperCase();
      if (!_catalog.contains(normalized)) {
        throw ArgumentError('Unknown instrument: $symbol');
      }
      if (quantity <= 0) {
        throw ArgumentError('Quantity must be greater than zero.');
      }
      if (executionPricePaise <= 0) {
        throw ArgumentError('Execution price must be positive.');
      }

      final current = state.value;
      final orderValuePaise = quantity * executionPricePaise;
      final updatedHoldings = Map<String, HoldingPosition>.of(current.holdings);
      int nextBalance;

      if (side == OrderSide.buy) {
        if (orderValuePaise > current.walletBalancePaise) {
          throw StateError('Insufficient wallet balance for this order.');
        }
        nextBalance = current.walletBalancePaise - orderValuePaise;
        final existing = updatedHoldings[normalized];
        if (existing == null) {
          updatedHoldings[normalized] = HoldingPosition(
            symbol: normalized,
            quantity: quantity,
            costBasisPaise: orderValuePaise,
          );
        } else {
          updatedHoldings[normalized] = HoldingPosition(
            symbol: normalized,
            quantity: existing.quantity + quantity,
            costBasisPaise: existing.costBasisPaise + orderValuePaise,
          );
        }
      } else {
        final existing = updatedHoldings[normalized];
        if (existing == null || existing.quantity < quantity) {
          throw StateError('Insufficient held quantity to sell.');
        }
        nextBalance = current.walletBalancePaise + orderValuePaise;
        final remainingQty = existing.quantity - quantity;
        if (remainingQty == 0) {
          updatedHoldings.remove(normalized);
        } else {
          final reducedCostBasis =
              (existing.costBasisPaise * remainingQty) ~/ existing.quantity;
          updatedHoldings[normalized] = HoldingPosition(
            symbol: normalized,
            quantity: remainingQty,
            costBasisPaise: reducedCostBasis,
          );
        }
      }

      final order = ExecutedOrder(
        id: 'ORD-${DateTime.now().microsecondsSinceEpoch}',
        symbol: normalized,
        side: side,
        quantity: quantity,
        executionPricePaise: executionPricePaise,
        totalValuePaise: orderValuePaise,
        executedAt: DateTime.now(),
      );

      final nextState = TradingState(
        walletBalancePaise: nextBalance,
        holdings: Map<String, HoldingPosition>.unmodifiable(updatedHoldings),
        orders: List<ExecutedOrder>.unmodifiable([order, ...current.orders]),
      );

      await _hiveDatabase.tradingBox.put(
        hiveStateKey,
        _encodeState(nextState),
      );

      state.value = nextState;
      return order;
    } finally {
      _isExecuting = false;
    }
  }

  void dispose() {
    state.dispose();
  }
}

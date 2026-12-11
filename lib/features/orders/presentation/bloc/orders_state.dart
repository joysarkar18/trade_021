import 'package:equatable/equatable.dart';
import 'package:trade_021/core/instruments/instrument_definition.dart';
import 'package:trade_021/core/trading/trading_repository.dart';

enum OrdersFilter {
  all('All'),
  buy('Buy'),
  sell('Sell');

  final String label;
  const OrdersFilter(this.label);
}

enum OrdersLoadStatus { initial, ready }

final class OrdersState extends Equatable {
  final OrdersLoadStatus status;
  final List<ExecutedOrder> visibleOrders;
  final Map<String, InstrumentDefinition> instruments;
  final int totalOrdersCount;
  final int buyOrdersCount;
  final int sellOrdersCount;
  final int totalVolumePaise;
  final OrdersFilter filter;
  final String searchQuery;

  const OrdersState({
    this.status = OrdersLoadStatus.initial,
    this.visibleOrders = const [],
    this.instruments = const {},
    this.totalOrdersCount = 0,
    this.buyOrdersCount = 0,
    this.sellOrdersCount = 0,
    this.totalVolumePaise = 0,
    this.filter = OrdersFilter.all,
    this.searchQuery = '',
  });

  bool get hasAnyOrders => totalOrdersCount > 0;

  OrdersState copyWith({
    OrdersLoadStatus? status,
    List<ExecutedOrder>? visibleOrders,
    Map<String, InstrumentDefinition>? instruments,
    int? totalOrdersCount,
    int? buyOrdersCount,
    int? sellOrdersCount,
    int? totalVolumePaise,
    OrdersFilter? filter,
    String? searchQuery,
  }) {
    return OrdersState(
      status: status ?? this.status,
      visibleOrders: visibleOrders ?? this.visibleOrders,
      instruments: instruments ?? this.instruments,
      totalOrdersCount: totalOrdersCount ?? this.totalOrdersCount,
      buyOrdersCount: buyOrdersCount ?? this.buyOrdersCount,
      sellOrdersCount: sellOrdersCount ?? this.sellOrdersCount,
      totalVolumePaise: totalVolumePaise ?? this.totalVolumePaise,
      filter: filter ?? this.filter,
      searchQuery: searchQuery ?? this.searchQuery,
    );
  }

  @override
  List<Object> get props => [
    status,
    visibleOrders,
    instruments,
    totalOrdersCount,
    buyOrdersCount,
    sellOrdersCount,
    totalVolumePaise,
    filter,
    searchQuery,
  ];
}

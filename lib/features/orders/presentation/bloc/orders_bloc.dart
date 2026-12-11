import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:trade_021/core/instruments/instrument_catalog.dart';
import 'package:trade_021/core/instruments/instrument_definition.dart';
import 'package:trade_021/core/trading/trading_repository.dart';
import 'package:trade_021/features/orders/presentation/bloc/orders_event.dart';
import 'package:trade_021/features/orders/presentation/bloc/orders_state.dart';

/// Coordinates executed order history from [TradingRepository], providing side
/// filters (All/Buy/Sell), search, and aggregate volume in integer paise.
class OrdersBloc extends Bloc<OrdersEvent, OrdersState> {
  final TradingRepository tradingRepository;
  final InstrumentCatalog catalog;

  OrdersBloc({
    required this.tradingRepository,
    required this.catalog,
  }) : super(const OrdersState()) {
    on<OrdersLoaded>(_onLoaded);
    on<OrdersFilterChanged>(_onFilterChanged);
    on<OrdersSearchChanged>(_onSearchChanged);
    on<OrdersTradingStateUpdated>(_onTradingStateUpdated);

    tradingRepository.state.addListener(_onTradingChanged);
  }

  void _onTradingChanged() {
    if (!isClosed) {
      add(const OrdersTradingStateUpdated());
    }
  }

  void _onLoaded(OrdersLoaded event, Emitter<OrdersState> emit) {
    _emitDerived(emit, filter: state.filter, searchQuery: state.searchQuery);
  }

  void _onFilterChanged(
    OrdersFilterChanged event,
    Emitter<OrdersState> emit,
  ) {
    if (event.filter == state.filter) return;
    _emitDerived(emit, filter: event.filter, searchQuery: state.searchQuery);
  }

  void _onSearchChanged(
    OrdersSearchChanged event,
    Emitter<OrdersState> emit,
  ) {
    if (event.query == state.searchQuery) return;
    _emitDerived(emit, filter: state.filter, searchQuery: event.query);
  }

  void _onTradingStateUpdated(
    OrdersTradingStateUpdated event,
    Emitter<OrdersState> emit,
  ) {
    _emitDerived(emit, filter: state.filter, searchQuery: state.searchQuery);
  }

  void _emitDerived(
    Emitter<OrdersState> emit, {
    required OrdersFilter filter,
    required String searchQuery,
  }) {
    final allOrders = tradingRepository.state.value.orders;
    var buyCount = 0;
    var sellCount = 0;
    var volumePaise = 0;

    for (final order in allOrders) {
      volumePaise += order.totalValuePaise;
      if (order.side == OrderSide.buy) {
        buyCount += 1;
      } else {
        sellCount += 1;
      }
    }

    final normalizedQuery = searchQuery.trim().toLowerCase();
    final filtered = allOrders.where((order) {
      final matchesSide = switch (filter) {
        OrdersFilter.all => true,
        OrdersFilter.buy => order.side == OrderSide.buy,
        OrdersFilter.sell => order.side == OrderSide.sell,
      };
      if (!matchesSide) return false;
      if (normalizedQuery.isEmpty) return true;

      if (order.symbol.toLowerCase().contains(normalizedQuery) ||
          order.id.toLowerCase().contains(normalizedQuery)) {
        return true;
      }
      final def = catalog.findBySymbol(order.symbol);
      if (def == null) return false;
      return def.displayName.toLowerCase().contains(normalizedQuery) ||
          def.homePrimaryTitle.toLowerCase().contains(normalizedQuery);
    }).toList(growable: false);

    final instrumentMap = <String, InstrumentDefinition>{
      for (final order in filtered)
        if (catalog.findBySymbol(order.symbol) case final def?)
          order.symbol: def,
    };

    emit(
      state.copyWith(
        status: OrdersLoadStatus.ready,
        visibleOrders: List<ExecutedOrder>.unmodifiable(filtered),
        instruments: Map<String, InstrumentDefinition>.unmodifiable(instrumentMap),
        totalOrdersCount: allOrders.length,
        buyOrdersCount: buyCount,
        sellOrdersCount: sellCount,
        totalVolumePaise: volumePaise,
        filter: filter,
        searchQuery: searchQuery,
      ),
    );
  }

  @override
  Future<void> close() {
    tradingRepository.state.removeListener(_onTradingChanged);
    return super.close();
  }
}

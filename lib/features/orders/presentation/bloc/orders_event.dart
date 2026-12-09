import 'package:equatable/equatable.dart';
import 'package:trade_021/features/orders/presentation/bloc/orders_state.dart';

sealed class OrdersEvent extends Equatable {
  const OrdersEvent();

  @override
  List<Object> get props => [];
}

final class OrdersLoaded extends OrdersEvent {
  const OrdersLoaded();
}

final class OrdersFilterChanged extends OrdersEvent {
  final OrdersFilter filter;

  const OrdersFilterChanged(this.filter);

  @override
  List<Object> get props => [filter];
}

final class OrdersSearchChanged extends OrdersEvent {
  final String query;

  const OrdersSearchChanged(this.query);

  @override
  List<Object> get props => [query];
}

final class OrdersTradingStateUpdated extends OrdersEvent {
  const OrdersTradingStateUpdated();
}

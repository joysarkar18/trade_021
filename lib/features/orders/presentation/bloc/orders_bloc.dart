import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:trade_021/features/orders/domain/usecases/get_orders.dart';
import 'package:trade_021/features/orders/presentation/bloc/orders_event.dart';
import 'package:trade_021/features/orders/presentation/bloc/orders_state.dart';

class OrdersBloc extends Bloc<OrdersEvent, OrdersState> {
  final GetOrders getOrders;

  OrdersBloc({required this.getOrders}) : super(OrdersInitial()) {
    on<OrdersEvent>((event, emit) {
      // TODO: implement event handler
    });
  }
}

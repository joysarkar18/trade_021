import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:trade_021/features/orders/domain/entities/orders.dart';

part 'orders_model.freezed.dart';
part 'orders_model.g.dart';

@freezed
abstract class OrdersModel extends Orders with _$OrdersModel {
  const OrdersModel._();

  const factory OrdersModel({
    required String id,
    required String name,
  }) = _OrdersModel;

  factory OrdersModel.fromJson(Map<String, dynamic> json) =>
      _$OrdersModelFromJson(json);
}

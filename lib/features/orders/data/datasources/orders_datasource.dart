import 'package:trade_021/core/network/api_client.dart';
import 'package:trade_021/features/orders/data/models/orders_model.dart';

abstract class OrdersDatasource {
  Future<OrdersModel> getOrders();
}

class OrdersDatasourceImpl implements OrdersDatasource {
  final ApiClient client;

  OrdersDatasourceImpl({required this.client});

  @override
  Future<OrdersModel> getOrders() async {
    // Example API request:
    // final response = await client.get('/orders');
    // return OrdersModel.fromJson(response.data);

    // Placeholder data
    return OrdersModel(
      id: '1',
      name: 'Orders Name',
    );
  }
}

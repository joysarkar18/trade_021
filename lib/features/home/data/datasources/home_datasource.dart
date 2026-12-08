import 'package:trade_021/core/network/api_client.dart';
import 'package:trade_021/features/home/data/models/home_model.dart';

abstract class HomeDatasource {
  Future<HomeModel> getHome();
}

class HomeDatasourceImpl implements HomeDatasource {
  final ApiClient client;

  HomeDatasourceImpl({required this.client});

  @override
  Future<HomeModel> getHome() async {
    // Example API request:
    // final response = await client.get('/home');
    // return HomeModel.fromJson(response.data);

    // Placeholder data
    return HomeModel(
      id: '1',
      name: 'Home Name',
    );
  }
}

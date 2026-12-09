import 'package:trade_021/core/network/api_client.dart';
import 'package:trade_021/features/market/data/models/market_model.dart';

abstract class MarketDatasource {
  Future<MarketModel> getMarket();
}

class MarketDatasourceImpl implements MarketDatasource {
  final ApiClient client;

  MarketDatasourceImpl({required this.client});

  @override
  Future<MarketModel> getMarket() async {
    // Example API request:
    // final response = await client.get('/market');
    // return MarketModel.fromJson(response.data);

    // Placeholder data
    return MarketModel(
      id: '1',
      name: 'Market Name',
    );
  }
}

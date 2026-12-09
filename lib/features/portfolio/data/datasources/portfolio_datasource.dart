import 'package:trade_021/core/network/api_client.dart';
import 'package:trade_021/features/portfolio/data/models/portfolio_model.dart';

abstract class PortfolioDatasource {
  Future<PortfolioModel> getPortfolio();
}

class PortfolioDatasourceImpl implements PortfolioDatasource {
  final ApiClient client;

  PortfolioDatasourceImpl({required this.client});

  @override
  Future<PortfolioModel> getPortfolio() async {
    // Example API request:
    // final response = await client.get('/portfolio');
    // return PortfolioModel.fromJson(response.data);

    // Placeholder data
    return PortfolioModel(
      id: '1',
      name: 'Portfolio Name',
    );
  }
}

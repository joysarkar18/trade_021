import 'package:trade_021/core/network/api_client.dart';
import 'package:trade_021/features/watchlist/data/models/watchlist_model.dart';

abstract class WatchlistDatasource {
  Future<WatchlistModel> getWatchlist();
}

class WatchlistDatasourceImpl implements WatchlistDatasource {
  final ApiClient client;

  WatchlistDatasourceImpl({required this.client});

  @override
  Future<WatchlistModel> getWatchlist() async {
    // Example API request:
    // final response = await client.get('/watchlist');
    // return WatchlistModel.fromJson(response.data);

    // Placeholder data
    return WatchlistModel(
      id: '1',
      name: 'Watchlist Name',
    );
  }
}

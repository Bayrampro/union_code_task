import '../../core/network/api_client.dart';
import '../../domain/entities/stock_page.dart';
import '../../domain/value_objects/stock_query.dart';
import '../models/stock_model.dart';

class StocksRemoteDataSource {
  StocksRemoteDataSource(this._apiClient);

  final ApiClient _apiClient;

  Future<StockPage> getStocks(StockQuery query) async {
    final json = await _apiClient.getJson(
      '/ailat/api/stocks/list',
      queryParameters: query.toQueryParameters(),
    );

    final data = json['data'];
    final meta = json['meta'];

    final items = (data is List)
        ? data
            .whereType<Map<String, dynamic>>()
            .map(StockModel.fromJson)
            .toList()
        : <StockModel>[];

    final total = (meta is Map<String, dynamic> && meta['count'] is int)
        ? meta['count'] as int
        : items.length;

    return StockPage(
      items: items,
      totalCount: total,
      page: query.page,
      perPage: query.perPage,
    );
  }
}

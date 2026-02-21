import '../entities/stock_page.dart';
import '../repositories/stock_repository.dart';
import '../value_objects/stock_query.dart';

class GetStocks {
  const GetStocks(this.repository);

  final StockRepository repository;

  Future<StockPage> call(StockQuery query) => repository.getStocks(query);
}

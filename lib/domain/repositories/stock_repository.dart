import '../entities/stock_page.dart';
import '../value_objects/stock_query.dart';

abstract class StockRepository {
  Future<StockPage> getStocks(StockQuery query);
}

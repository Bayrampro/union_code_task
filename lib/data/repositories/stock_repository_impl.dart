import 'dart:collection';

import '../../domain/entities/stock_page.dart';
import '../../domain/repositories/stock_repository.dart';
import '../../domain/value_objects/stock_query.dart';
import '../datasources/stocks_remote_data_source.dart';

class StockRepositoryImpl implements StockRepository {
  StockRepositoryImpl(this._remoteDataSource);

  final StocksRemoteDataSource _remoteDataSource;
  final Map<String, _CacheEntry> _cache = HashMap();
  static const _cacheTtl = Duration(minutes: 2);

  @override
  Future<StockPage> getStocks(StockQuery query) async {
    final cacheKey = _buildCacheKey(query);
    final cached = _cache[cacheKey];
    if (cached != null && DateTime.now().difference(cached.timestamp) < _cacheTtl) {
      return cached.page;
    }

    final page = await _remoteDataSource.getStocks(query);
    _cache[cacheKey] = _CacheEntry(page: page, timestamp: DateTime.now());
    return page;
  }

  String _buildCacheKey(StockQuery query) {
    final params = query.toQueryParameters();
    final sortedKeys = params.keys.toList()..sort();
    final buffer = StringBuffer();
    for (final key in sortedKeys) {
      buffer.write('$key=${params[key]}&');
    }
    return buffer.toString();
  }
}

class _CacheEntry {
  _CacheEntry({required this.page, required this.timestamp});

  final StockPage page;
  final DateTime timestamp;
}

import 'package:equatable/equatable.dart';

import 'stock.dart';

class StockPage extends Equatable {
  const StockPage({
    required this.items,
    required this.totalCount,
    required this.page,
    required this.perPage,
  });

  final List<Stock> items;
  final int totalCount;
  final int page;
  final int perPage;

  @override
  List<Object?> get props => [items, totalCount, page, perPage];
}

import '../../domain/entities/stock.dart';

class StockModel extends Stock {
  const StockModel({
    required super.id,
    required super.companyName,
    required super.tradingSymbol,
    required super.logoUrl,
    required super.currency,
    required super.isCompliant,
    required super.price,
    required super.changePercent,
    super.analysisDate,
  });

  factory StockModel.fromJson(Map<String, dynamic> json) {
    final priceInfo = json['price'] as Map<String, dynamic>? ?? const {};
    final rawPrice = priceInfo['price'];
    final rawChange = priceInfo['changePercent'];

    return StockModel(
      id: json['id'] as int? ?? 0,
      companyName: json['companyName'] as String? ?? 'Unknown',
      tradingSymbol: json['tradingSymbol'] as String? ?? '--',
      logoUrl: json['logo'] as String? ?? '',
      currency: json['currency'] as String? ?? 'USD',
      isCompliant: json['isCompliant'] as bool? ??
          json['shariahCheck'] as bool? ??
          false,
      analysisDate: json['analysisDate'] != null
          ? DateTime.tryParse(json['analysisDate'] as String)
          : null,
      price: (rawPrice is num) ? rawPrice.toDouble() : 0,
      changePercent: (rawChange is num) ? rawChange.toDouble() : 0,
    );
  }
}

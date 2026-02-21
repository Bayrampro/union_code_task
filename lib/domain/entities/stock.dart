import 'package:equatable/equatable.dart';

class Stock extends Equatable {
  const Stock({
    required this.id,
    required this.companyName,
    required this.tradingSymbol,
    required this.logoUrl,
    required this.currency,
    required this.isCompliant,
    required this.price,
    required this.changePercent,
    this.analysisDate,
  });

  final int id;
  final String companyName;
  final String tradingSymbol;
  final String logoUrl;
  final String currency;
  final bool isCompliant;
  final double price;
  final double changePercent;
  final DateTime? analysisDate;

  @override
  List<Object?> get props => [
        id,
        companyName,
        tradingSymbol,
        logoUrl,
        currency,
        isCompliant,
        price,
        changePercent,
        analysisDate,
      ];
}

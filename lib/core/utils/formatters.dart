import 'package:intl/intl.dart';

class Formatters {
  static final NumberFormat _priceFormat = NumberFormat('#,##0.00');
  static final NumberFormat _percentFormat = NumberFormat('0.00');

  static String price(double value, String currency) {
    return '${_priceFormat.format(value)} $currency';
  }

  static String percent(double value) {
    final sign = value > 0 ? '+' : '';
    return '$sign${_percentFormat.format(value)}%';
  }
}

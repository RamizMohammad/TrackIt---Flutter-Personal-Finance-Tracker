import 'package:intl/intl.dart';

final _currency = NumberFormat.currency(locale: 'en_IN', symbol: '₹');
final _date = DateFormat.yMMMd();

String formatAmount(num value) => _currency.format(value);
String formatDate(DateTime dt) => _date.format(dt);

/// Short Indian currency like 1.5L, 2.3Cr
String formatShortAmount(num value) {
  final v = value.abs();
  String sign = value < 0 ? '-' : '';
  if (v >= 10000000) { // crore
    return '${sign}₹${(v/10000000).toStringAsFixed(1)}Cr';
  } else if (v >= 100000) { // lakh
    return '${sign}₹${(v/100000).toStringAsFixed(1)}L';
  } else if (v >= 1000) {
    return '${sign}₹${NumberFormat.compactCurrency(
      decimalDigits: 0, symbol: '', locale: 'en_IN').format(v)}';
  } else {
    return '${sign}₹${v.toStringAsFixed(0)}';
  }
}

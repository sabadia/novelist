import 'package:intl/intl.dart';

/// A USD amount sent by the server as a decimal string (up to six decimals),
/// shown with at least two decimals and no needless trailing zeros:
/// `0.420000` is `$0.42`, `12` is `$12.00`, `0.000125` is `$0.000125`.
String formatUsd(String amount) {
  final value = double.tryParse(amount);
  if (value == null) return amount;
  var text = value.toStringAsFixed(6);
  text = text.replaceFirst(RegExp(r'0+$'), '');
  final dot = text.indexOf('.');
  final decimals = dot < 0 ? 0 : text.length - dot - 1;
  if (decimals < 2) text = value.toStringAsFixed(2);
  return '\$${text.replaceAll(RegExp(r'\.$'), '')}';
}

/// A count with the grouping of the interface language (`12,345`, `১২,৩৪৫`).
String formatCount(int value, String localeName) =>
    NumberFormat.decimalPattern(localeName).format(value);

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

/// Whether [text] is an amount of money the server accepts for a spending
/// limit: 0.000001 to 9999.999999 (no more than six decimals, no leading zeros).
/// This is the pattern of the API's `budget_usd`; keep them in step.
final _usdPattern = RegExp(r'^(?:[1-9]\d{0,3}(?:\.\d{1,6})?|0\.\d{0,5}[1-9])$');

bool isValidUsdLimit(String text) => _usdPattern.hasMatch(text.trim());

/// Whether [text] is a cap the server accepts for a whole novel: 0.000001 to
/// 999999.999999. This is the pattern of the API's `usd_budget`.
final _novelCapPattern = RegExp(
  r'^(?:[1-9]\d{0,5}(?:\.\d{1,6})?|0\.\d{0,5}[1-9])$',
);

bool isValidNovelCap(String text) => _novelCapPattern.hasMatch(text.trim());

/// A size in bytes as people read it: `812 B`, `14.2 KB`, `3.5 MB`.
String formatBytes(int bytes) {
  if (bytes < 1024) return '$bytes B';
  if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(1)} KB';
  return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
}

/// A moment in the person's own time, in the language of the interface.
String formatDateTime(DateTime moment, String localeName) =>
    DateFormat.yMMMd(localeName).add_Hm().format(moment.toLocal());

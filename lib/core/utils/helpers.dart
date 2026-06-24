import 'package:intl/intl.dart';

/// Small collection of formatting and date utilities reused across screens.
class AppHelpers {
  static final NumberFormat _currencyFormat =
      NumberFormat.currency(symbol: '\$', decimalDigits: 2);
  static final DateFormat _dateFormat = DateFormat('MMM d, yyyy');
  static final DateFormat _monthFormat = DateFormat('MMM yyyy');

  static String formatCurrency(double amount) => _currencyFormat.format(amount);

  static String formatDate(DateTime date) => _dateFormat.format(date);

  static String formatMonth(DateTime date) => _monthFormat.format(date);

  static bool isSameMonth(DateTime a, DateTime b) {
    return a.year == b.year && a.month == b.month;
  }

  static bool isCurrentMonth(DateTime date) {
    final now = DateTime.now();
    return isSameMonth(date, now);
  }
}

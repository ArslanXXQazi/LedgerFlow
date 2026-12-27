import 'package:intl/intl.dart';

class Formatters {
  Formatters._();

  static final NumberFormat _currency = NumberFormat('#,##0', 'en_US');
  static final DateFormat _dateTime = DateFormat('d MMM yyyy, h:mm a');
  static final DateFormat _dateOnly = DateFormat('d MMM yyyy');
  static final DateFormat _shortDate = DateFormat('d MMM');

  /// Formats money consistently as `Rs. 12,500` (handles negative values).
  static String currency(num amount) {
    final rounded = amount.round();
    if (rounded < 0) {
      return '-Rs. ${_currency.format(rounded.abs())}';
    }
    return 'Rs. ${_currency.format(rounded)}';
  }

  /// Formats date and time as `27 Dec 2026, 3:15 PM`.
  static String dateTime(DateTime dt) => _dateTime.format(dt);

  /// Formats date as `27 Dec 2026`.
  static String date(DateTime dt) => _dateOnly.format(dt);

  /// Formats date as `27 Dec`.
  static String shortDate(DateTime dt) => _shortDate.format(dt);

  static bool isSameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  static bool isSameMonth(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month;
}

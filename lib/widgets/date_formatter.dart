import 'package:intl/intl.dart';

class DateFormatter {
  /// Converts `yyyy-MM-dd` → `May 15, 1990`
  static String toReadableDate(String? date) {
    if (date == null || date.trim().isEmpty) return '';

    try {
      final parsed = DateTime.parse(date);
      return DateFormat('MMM dd, yyyy').format(parsed);
    } catch (_) {
      return date; // fallback if parsing fails
    }
  }
}

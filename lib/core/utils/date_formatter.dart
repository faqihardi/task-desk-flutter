import 'package:intl/intl.dart';

class DateFormatter {
  static String full(DateTime d) =>
      DateFormat('dd MMM yyyy, HH:mm', 'id_ID').format(d.toLocal());
  static String day(DateTime d) =>
      DateFormat('dd MMM yyyy', 'id_ID').format(d.toLocal());

  /// "Hari ini 14:05", "Kemarin 09:10", atau "12 Des 2026".
  static String relative(DateTime d) {
    final local = d.toLocal();
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final date = DateTime(local.year, local.month, local.day);
    final time = DateFormat('HH:mm', 'id_ID').format(local);
    final diff = today.difference(date).inDays;
    if (diff == 0) return 'Hari ini $time';
    if (diff == 1) return 'Kemarin $time';
    return day(local);
  }
}

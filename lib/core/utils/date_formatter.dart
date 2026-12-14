import 'package:intl/intl.dart';

class DateFormatter {
  static String full(DateTime d) =>
      DateFormat('dd MMM yyyy, HH:mm', 'id_ID').format(d);
  static String day(DateTime d) => DateFormat('dd MMM yyyy', 'id_ID').format(d);
}

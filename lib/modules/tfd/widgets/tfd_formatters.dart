import 'package:intl/intl.dart';

class TfdFormatters {
  static String document(String? value) {
    if (value == null || value.trim().isEmpty) return '-';

    final text = value.trim();
    if (text.toLowerCase().startsWith('fake')) return '-';

    return text;
  }

  static String date(dynamic value) {
    if (value == null) return '-';

    final text = value.toString().trim();
    if (text.isEmpty) return '-';

    try {
      final date = DateTime.parse(text);
      return DateFormat('dd/MM/yyyy').format(date);
    } catch (_) {
      try {
        final date = DateTime.parse(text.replaceAll(' ', 'T'));
        return DateFormat('dd/MM/yyyy').format(date);
      } catch (_) {
        return text;
      }
    }
  }

  static String time(String? value) {
    if (value == null || value.trim().isEmpty) return '-';
    final text = value.trim();
    return text.length >= 5 ? text.substring(0, 5) : text;
  }

  static String dateTime(dynamic value) {
    if (value == null) return '-';

    final text = value.toString().trim();
    if (text.isEmpty) return '-';

    try {
      final date = DateTime.parse(text.replaceAll(' ', 'T'));
      return DateFormat('dd/MM/yyyy HH:mm').format(date);
    } catch (_) {
      return text;
    }
  }

  static String text(dynamic value, {String fallback = '-'}) {
    final text = value?.toString().trim() ?? '';
    return text.isEmpty ? fallback : text;
  }
}

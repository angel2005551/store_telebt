// lib/utils/formatters.dart

import 'package:intl/intl.dart';

class AppFormatters {
  static String formatAmount(double amount, String currency) {
    final formatted = NumberFormat('#,##0', 'en').format(amount);
    final unit = currency.toUpperCase() == 'YER' ? 'ر.ي' : currency;
    return '$formatted $unit';
  }

  static String formatDate(DateTime date) {
    return DateFormat('d MMMM yyyy', 'ar').format(date);
  }

  static String formatDateTime(DateTime date) {
    final d = DateFormat('d MMM yyyy', 'ar').format(date);
    final t = DateFormat('hh:mm a', 'ar').format(date);
    return '$d • $t';
  }

  static String formatTime(DateTime date) {
    return DateFormat('hh:mm a', 'ar').format(date);
  }

  static String formatItemsCount(int count) {
    if (count <= 0) return 'لا توجد أصناف';
    if (count == 1) return 'صنف واحد';
    if (count == 2) return 'صنفان';
    if (count <= 10) return '$count أصناف';
    return '$count صنف';
  }
}

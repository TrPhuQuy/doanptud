import 'package:intl/intl.dart';

class AppUtils {
  AppUtils._();

  /// Format currency in Vietnamese style
  static String formatCurrency(double amount, {String currency = 'VND'}) {
    final formatter = NumberFormat.currency(
      locale: currency == 'VND' ? 'vi_VN' : 'en_US',
      symbol: _currencySymbol(currency),
      decimalDigits: currency == 'VND' ? 0 : 2,
    );
    return formatter.format(amount);
  }

  static String _currencySymbol(String currency) {
    return switch (currency) {
      'VND' => '₫',
      'USD' => '\$',
      'EUR' => '€',
      'JPY' => '¥',
      _ => currency,
    };
  }

  /// Format date as "dd/MM/yyyy"
  static String formatDate(DateTime date) =>
      DateFormat('dd/MM/yyyy').format(date);

  /// Format date as "dd Tháng M, yyyy"
  static String formatDateFull(DateTime date) =>
      DateFormat('dd/MM/yyyy HH:mm').format(date);

  /// Format date as "HH:mm"
  static String formatTime(DateTime date) =>
      DateFormat('HH:mm').format(date);

  /// Relative date text (Hôm nay, Hôm qua, ...)
  static String formatRelativeDate(DateTime date) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final d = DateTime(date.year, date.month, date.day);
    final diff = today.difference(d).inDays;

    if (diff == 0) return 'Hôm nay';
    if (diff == 1) return 'Hôm qua';
    if (diff < 7) return '$diff ngày trước';
    return formatDate(date);
  }

  /// Month label e.g. "Tháng 5/2026"
  static String formatMonth(int month, int year) =>
      'Tháng $month/$year';

  /// Parse color hex string to Color
  static int parseColor(String hex) {
    final cleaned = hex.replaceAll('#', '');
    return int.parse('FF$cleaned', radix: 16);
  }

  /// Validate email
  static bool isValidEmail(String email) =>
      RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(email);

  /// Validate password (min 6 chars)
  static bool isValidPassword(String password) => password.length >= 6;

  /// Password strength: 0=weak, 1=medium, 2=strong
  static int passwordStrength(String password) {
    int strength = 0;
    if (password.length >= 8) strength++;
    if (RegExp(r'[A-Z]').hasMatch(password)) strength++;
    if (RegExp(r'[0-9]').hasMatch(password)) strength++;
    if (RegExp(r'[!@#\$%^&*]').hasMatch(password)) strength++;
    if (strength <= 1) return 0;
    if (strength <= 2) return 1;
    return 2;
  }

  /// Format large numbers with K/M suffix
  static String formatCompact(double amount) {
    if (amount >= 1000000000) return '${(amount / 1000000000).toStringAsFixed(1)}B';
    if (amount >= 1000000) return '${(amount / 1000000).toStringAsFixed(1)}M';
    if (amount >= 1000) return '${(amount / 1000).toStringAsFixed(1)}K';
    return amount.toStringAsFixed(0);
  }
}

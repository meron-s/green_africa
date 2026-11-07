import '../constants/app_strings.dart';

/// Simple formatting helpers used across the app.
class Formatters {
  Formatters._();

  /// Formats a value as a currency string.
  static String formatCurrency(double amount) {
    return '${AppStrings.currencySymbol}${amount.toStringAsFixed(2)}';
  }

  /// Formats a weight in kilograms.
  static String formatWeight(double kilograms) {
    return '${kilograms.toStringAsFixed(1)} kg';
  }
}

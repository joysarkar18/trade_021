import 'package:intl/intl.dart';

/// Utilities for formatting integer-paise monetary values using Indian grouping.
class MoneyFormatter {
  MoneyFormatter._();

  static final NumberFormat _inrFormat = NumberFormat.currency(
    locale: 'en_IN',
    symbol: '₹',
    decimalDigits: 2,
  );

  static final NumberFormat _plainNumberFormat = NumberFormat.decimalPatternDigits(
    locale: 'en_IN',
    decimalDigits: 2,
  );

  /// Formats [paise] (e.g. `345000`) as `₹3,450.00`.
  static String formatPaise(int paise) {
    final isNegative = paise < 0;
    final formatted = _inrFormat.format(paise.abs() / 100.0);
    return isNegative ? '-$formatted' : formatted;
  }

  /// Formats signed [paise] (e.g. `1840` -> `+₹18.40`, `-1220` -> `-₹12.20`).
  static String formatSignedPaise(int paise) {
    final sign = paise >= 0 ? '+' : '-';
    final formatted = _inrFormat.format(paise.abs() / 100.0);
    return '$sign$formatted';
  }

  /// Formats an index value in hundredths (e.g. `2485050` -> `24,850.50`).
  static String formatIndexValue(int basisPoints) {
    final isNegative = basisPoints < 0;
    final formatted = _plainNumberFormat.format(basisPoints.abs() / 100.0);
    return isNegative ? '-$formatted' : formatted;
  }

  /// Formats a signed change value in hundredths (e.g. `+125.40` or `-42.10`).
  static String formatSignedPoints(int changeHundredths) {
    final sign = changeHundredths >= 0 ? '+' : '-';
    final formatted =
        _plainNumberFormat.format(changeHundredths.abs() / 100.0);
    return '$sign$formatted';
  }

  /// Formats a signed percentage (e.g. `+1.08%` or `-0.36%`).
  static String formatSignedPercent(double percent) {
    final sign = percent >= 0 ? '+' : '-';
    return '$sign${percent.abs().toStringAsFixed(2)}%';
  }

  /// Formats signed integer basis points (e.g. `392` -> `+3.92%`, `-150` -> `-1.50%`).
  static String formatBasisPoints(int basisPoints) {
    final sign = basisPoints >= 0 ? '+' : '-';
    return '$sign${(basisPoints.abs() / 100.0).toStringAsFixed(2)}%';
  }
}

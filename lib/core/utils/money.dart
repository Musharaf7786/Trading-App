import 'package:flutter/foundation.dart';

/// An exact amount of Indian Rupees, stored as a whole number of paise.
///
/// Prices, order values, balances and P&L are all [Money]. Because the value
/// is an integer, adding, subtracting and multiplying by a quantity never
/// produces floating-point drift (e.g. 0.1 + 0.2 != 0.3). Doubles are used
/// only for *percentages*, which are display-only.
@immutable
class Money implements Comparable<Money> {
  /// Amount in paise (1 rupee = 100 paise).
  final int paise;

  const Money(this.paise);

  static const Money zero = Money(0);

  /// Builds an amount from whole rupees and paise, e.g. `Money.rupees(1540)`
  /// or `Money.rupees(1540, 50)` for ₹1,540.50.
  const Money.rupees(int rupees, [int extraPaise = 0]) : paise = rupees * 100 + extraPaise;

  Money operator +(Money other) => Money(paise + other.paise);

  Money operator -(Money other) => Money(paise - other.paise);

  Money operator -() => Money(-paise);

  bool operator <(Money other) => paise < other.paise;

  bool operator >(Money other) => paise > other.paise;

  bool operator <=(Money other) => paise <= other.paise;

  bool operator >=(Money other) => paise >= other.paise;

  /// Price × quantity. Exact, because both sides are integers.
  Money times(int quantity) => Money(paise * quantity);

  /// Divides by a positive integer, rounding half away from zero to the
  /// nearest paisa. Used for average cost (total cost ÷ quantity).
  Money divideBy(int divisor) => scale(1, divisor);

  /// Multiplies by `numerator / denominator` with a single rounding step,
  /// e.g. the cost basis left after selling part of a holding.
  Money scale(int numerator, int denominator) {
    if (denominator <= 0) {
      throw ArgumentError.value(denominator, 'denominator', 'must be > 0');
    }
    final int product = paise * numerator;
    final int magnitude = (2 * product.abs() + denominator) ~/ (2 * denominator);
    return Money(product < 0 ? -magnitude : magnitude);
  }

  bool get isZero => paise == 0;

  bool get isNegative => paise < 0;

  /// This amount as a percentage of [base]. Display-only.
  double percentOf(Money base) {
    if (base.paise == 0) return 0;
    return paise * 100 / base.paise;
  }

  /// `₹1,23,456.78`, with optional leading `+` for positive values.
  String format({bool showSign = false, bool withSymbol = true}) {
    final int absolute = paise.abs();
    final String rupeesPart = _indianGrouping(absolute ~/ 100);
    final String paisePart = (absolute % 100).toString().padLeft(2, '0');

    String sign = '';
    if (paise < 0) {
      sign = '-';
    } else if (showSign && paise > 0) {
      sign = '+';
    }

    return '$sign${withSymbol ? '₹' : ''}$rupeesPart.$paisePart';
  }

  /// Groups digits the Indian way: 12,34,56,789.
  static String _indianGrouping(int value) {
    final String digits = value.toString();
    if (digits.length <= 3) return digits;

    final String lastThree = digits.substring(digits.length - 3);
    String rest = digits.substring(0, digits.length - 3);

    final List<String> groups = [];
    while (rest.length > 2) {
      groups.insert(0, rest.substring(rest.length - 2));
      rest = rest.substring(0, rest.length - 2);
    }
    if (rest.isNotEmpty) groups.insert(0, rest);

    return '${groups.join(',')},$lastThree';
  }

  @override
  int compareTo(Money other) => paise.compareTo(other.paise);

  @override
  bool operator ==(Object other) => other is Money && other.paise == paise;

  @override
  int get hashCode => paise.hashCode;

  @override
  String toString() => format();
}

/// Formats a percentage such as `+1.25%` / `-0.40%`.
String formatPercent(double value, {bool showSign = true}) {
  // Avoid showing "-0.00%" for tiny negative values.
  final double rounded = double.parse(value.toStringAsFixed(2));
  final double safe = rounded == 0 ? 0.0 : rounded;
  final String sign = showSign && safe > 0 ? '+' : '';
  return '$sign${safe.toStringAsFixed(2)}%';
}

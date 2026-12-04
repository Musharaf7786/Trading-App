import 'package:flutter/foundation.dart';

import '../../../../core/utils/money.dart';

/// A holding valued at the live price — one row of the Holdings screen.
@immutable
class HoldingPosition {
  final String symbol;
  final String companyName;
  final int quantity;

  /// Total amount paid for the shares currently held.
  final Money invested;

  /// Live last traded price.
  final Money ltp;

  const HoldingPosition({
    required this.symbol,
    required this.companyName,
    required this.quantity,
    required this.invested,
    required this.ltp,
  });

  Money get averageCost => quantity == 0 ? Money.zero : invested.divideBy(quantity);

  Money get currentValue => ltp.times(quantity);

  Money get profitLoss => currentValue - invested;

  double get profitLossPercent => profitLoss.percentOf(invested);

  @override
  bool operator ==(Object other) =>
      other is HoldingPosition &&
      other.symbol == symbol &&
      other.quantity == quantity &&
      other.invested == invested &&
      other.ltp == ltp;

  @override
  int get hashCode => Object.hash(symbol, quantity, invested, ltp);
}

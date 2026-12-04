import 'package:flutter/foundation.dart';

import '../../../utils/money.dart';

/// A stored position: how many shares are held and what they cost in total.
///
/// The total cost is stored rather than the average price, so the invested
/// amount is always exact. Average cost is derived (rounded to the paisa).
@immutable
class Holding {
  final String symbol;
  final int quantity;
  final Money totalCost;

  const Holding({
    required this.symbol,
    required this.quantity,
    required this.totalCost,
  });

  Money get averageCost => quantity == 0 ? Money.zero : totalCost.divideBy(quantity);

  Holding copyWith({int? quantity, Money? totalCost}) {
    return Holding(
      symbol: symbol,
      quantity: quantity ?? this.quantity,
      totalCost: totalCost ?? this.totalCost,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is Holding &&
      other.symbol == symbol &&
      other.quantity == quantity &&
      other.totalCost == totalCost;

  @override
  int get hashCode => Object.hash(symbol, quantity, totalCost);
}

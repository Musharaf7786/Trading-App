import 'package:flutter/foundation.dart';

import '../../../utils/money.dart';

enum OrderSide {
  buy,
  sell;

  String get label => this == OrderSide.buy ? 'BUY' : 'SELL';
}

/// An executed (simulated) market order.
@immutable
class OrderRecord {
  final String id;
  final String symbol;
  final OrderSide side;
  final int quantity;

  /// LTP at the moment the order was submitted.
  final Money price;

  /// quantity × price.
  final Money value;

  /// Wallet balance right after this order.
  final Money balanceAfter;

  final DateTime placedAt;

  const OrderRecord({
    required this.id,
    required this.symbol,
    required this.side,
    required this.quantity,
    required this.price,
    required this.value,
    required this.balanceAfter,
    required this.placedAt,
  });
}

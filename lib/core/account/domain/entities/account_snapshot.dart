import 'package:flutter/foundation.dart';

import '../../../utils/money.dart';
import 'holding.dart';
import 'order_record.dart';

/// Everything the user owns, at one point in time: wallet balance, holdings
/// and order history. It is persisted as a single unit so the three can never
/// disagree after a restart (e.g. money deducted but holding not saved).
@immutable
class AccountSnapshot {
  /// Starting wallet balance for a new user: ₹10,00,000.00.
  static const Money initialBalance = Money.rupees(1000000);

  /// Keep the stored history bounded.
  static const int maxStoredOrders = 500;

  final Money balance;
  final List<Holding> holdings;

  /// Most recent first.
  final List<OrderRecord> orders;

  const AccountSnapshot({
    required this.balance,
    required this.holdings,
    required this.orders,
  });

  factory AccountSnapshot.initial() {
    return const AccountSnapshot(balance: initialBalance, holdings: [], orders: []);
  }

  Holding? holdingOf(String symbol) {
    for (final holding in holdings) {
      if (holding.symbol == symbol) return holding;
    }
    return null;
  }

  int quantityHeld(String symbol) => holdingOf(symbol)?.quantity ?? 0;

  AccountSnapshot copyWith({
    Money? balance,
    List<Holding>? holdings,
    List<OrderRecord>? orders,
  }) {
    return AccountSnapshot(
      balance: balance ?? this.balance,
      holdings: List.unmodifiable(holdings ?? this.holdings),
      orders: List.unmodifiable(orders ?? this.orders),
    );
  }
}

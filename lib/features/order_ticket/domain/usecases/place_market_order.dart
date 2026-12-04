import 'dart:math';

import '../../../../core/account/domain/account_repository.dart';
import '../../../../core/account/domain/entities/account_snapshot.dart';
import '../../../../core/account/domain/entities/holding.dart';
import '../../../../core/account/domain/entities/order_record.dart';
import '../../../../core/market/market_feed.dart';
import '../../../../core/utils/money.dart';
import '../order_validator.dart';

/// Executes a simulated market order at the LTP *at the moment of submission*.
///
/// One call = one atomic account update: wallet balance, holding and order
/// history are written together, or not at all.
class PlaceMarketOrder {
  final AccountRepository accountRepository;
  final QuoteSource quoteSource;
  final Random _random;

  PlaceMarketOrder({
    required this.accountRepository,
    required this.quoteSource,
    Random? random,
  }) : _random = random ?? Random();

  Future<OrderRecord> call({
    required String symbol,
    required OrderSide side,
    required int quantity,
  }) async {
    if (quantity <= 0 || quantity > OrderValidator.maxQuantity) {
      throw const OrderException('Enter a valid quantity.');
    }

    // Price is read here, not from what the form displayed a moment ago.
    final Money price = quoteSource.quoteOf(symbol).ltp;
    final AccountSnapshot account = accountRepository.current;

    final String? error = OrderValidator.checkAffordability(
      side: side,
      symbol: symbol,
      quantity: quantity,
      price: price,
      availableBalance: account.balance,
      quantityHeld: account.quantityHeld(symbol),
    );
    if (error != null) throw OrderException(error);

    final Money orderValue = price.times(quantity);

    final List<Holding> holdings = List<Holding>.from(account.holdings);
    final int index = holdings.indexWhere((holding) => holding.symbol == symbol);

    final Money newBalance;

    if (side == OrderSide.buy) {
      newBalance = account.balance - orderValue;

      if (index == -1) {
        holdings.add(Holding(symbol: symbol, quantity: quantity, totalCost: orderValue));
      } else {
        final Holding existing = holdings[index];
        // New average = (old cost + new cost) / (old qty + new qty).
        holdings[index] = existing.copyWith(
          quantity: existing.quantity + quantity,
          totalCost: existing.totalCost + orderValue,
        );
      }
    } else {
      newBalance = account.balance + orderValue;

      final Holding existing = holdings[index];
      final int remaining = existing.quantity - quantity;

      if (remaining == 0) {
        holdings.removeAt(index);
      } else {
        // Selling keeps the average cost; the cost basis shrinks in proportion.
        holdings[index] = existing.copyWith(
          quantity: remaining,
          totalCost: existing.totalCost.scale(remaining, existing.quantity),
        );
      }
    }

    final DateTime now = DateTime.now();
    final OrderRecord order = OrderRecord(
      id: _newOrderId(now),
      symbol: symbol,
      side: side,
      quantity: quantity,
      price: price,
      value: orderValue,
      balanceAfter: newBalance,
      placedAt: now,
    );

    final List<OrderRecord> orders = [order, ...account.orders];
    if (orders.length > AccountSnapshot.maxStoredOrders) {
      orders.removeRange(AccountSnapshot.maxStoredOrders, orders.length);
    }

    await accountRepository.save(
      account.copyWith(balance: newBalance, holdings: holdings, orders: orders),
    );

    return order;
  }

  String _newOrderId(DateTime now) {
    final String suffix = _random.nextInt(1 << 16).toRadixString(16).toUpperCase().padLeft(4, '0');
    return 'ORD${now.millisecondsSinceEpoch}$suffix';
  }
}

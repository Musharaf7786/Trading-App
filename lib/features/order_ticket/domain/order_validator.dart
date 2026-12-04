import '../../../core/account/domain/entities/order_record.dart';
import '../../../core/utils/money.dart';

/// Raised when an order cannot be placed. [message] is user-facing.
class OrderException implements Exception {
  final String message;

  const OrderException(this.message);

  @override
  String toString() => message;
}

/// Result of parsing the quantity text field.
class QuantityInput {
  final int? quantity;
  final String? error;

  const QuantityInput._(this.quantity, this.error);

  const QuantityInput.valid(int quantity) : this._(quantity, null);

  const QuantityInput.invalid(String error) : this._(null, error);

  bool get isValid => quantity != null;
}

/// Pure validation rules for a market order. Used both by the form (to show
/// inline errors while typing) and by [PlaceMarketOrder] (as the final check
/// at the moment of submission).
class OrderValidator {
  OrderValidator._();

  static const int maxQuantity = 100000;

  static final RegExp _wholeNumber = RegExp(r'^\d+$');

  static QuantityInput parseQuantity(String raw) {
    final String text = raw.trim();

    if (text.isEmpty) {
      return const QuantityInput.invalid('Enter a quantity.');
    }
    if (text.startsWith('-')) {
      return const QuantityInput.invalid('Quantity cannot be negative.');
    }
    if (text.contains('.') || text.contains(',')) {
      return const QuantityInput.invalid('Quantity must be a whole number of shares.');
    }
    if (!_wholeNumber.hasMatch(text)) {
      return const QuantityInput.invalid('Enter a valid number.');
    }
    // Length check first so int.parse can never overflow.
    if (text.length > 6) {
      return const QuantityInput.invalid('Maximum quantity per order is 1,00,000.');
    }

    final int quantity = int.parse(text);

    if (quantity == 0) {
      return const QuantityInput.invalid('Quantity must be at least 1.');
    }
    if (quantity > maxQuantity) {
      return const QuantityInput.invalid('Maximum quantity per order is 1,00,000.');
    }

    return QuantityInput.valid(quantity);
  }

  /// Balance check (Buy) / holdings check (Sell). Returns an error message,
  /// or null if the order can go through.
  static String? checkAffordability({
    required OrderSide side,
    required String symbol,
    required int quantity,
    required Money price,
    required Money availableBalance,
    required int quantityHeld,
  }) {
    switch (side) {
      case OrderSide.buy:
        final Money orderValue = price.times(quantity);
        if (orderValue > availableBalance) {
          return 'Insufficient balance. Order value ${orderValue.format()} '
              'exceeds available ${availableBalance.format()}.';
        }
        return null;

      case OrderSide.sell:
        if (quantityHeld == 0) {
          return 'You do not hold any $symbol shares to sell.';
        }
        if (quantity > quantityHeld) {
          return 'You can sell at most $quantityHeld $symbol '
              '${quantityHeld == 1 ? 'share' : 'shares'}.';
        }
        return null;
    }
  }
}

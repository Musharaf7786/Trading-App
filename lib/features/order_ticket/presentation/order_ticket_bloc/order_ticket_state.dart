import '../../../../core/account/domain/entities/order_record.dart';
import '../../../../core/market/stock_quote.dart';
import '../../../../core/utils/money.dart';
import '../../domain/order_validator.dart';

enum TicketStatus { editing, submitting, success }

class OrderTicketState {
  final String symbol;
  final OrderSide side;
  final String quantityText;

  /// Inline quantity errors are shown only after the user has interacted.
  final bool quantityTouched;

  /// Live quote for [symbol].
  final StockQuote quote;

  final Money availableBalance;
  final int quantityHeld;

  final TicketStatus status;

  /// Error returned by the final check at submission (e.g. price moved).
  final String? submitError;

  final OrderRecord? placedOrder;

  const OrderTicketState({
    required this.symbol,
    required this.side,
    required this.quantityText,
    required this.quantityTouched,
    required this.quote,
    required this.availableBalance,
    required this.quantityHeld,
    required this.status,
    this.submitError,
    this.placedOrder,
  });

  QuantityInput get quantityInput => OrderValidator.parseQuantity(quantityText);

  /// Projected order value = quantity × current LTP (null if qty is invalid).
  Money? get orderValue {
    final int? quantity = quantityInput.quantity;
    return quantity == null ? null : quote.ltp.times(quantity);
  }

  /// Balance after the order, if it went through at the current LTP.
  Money? get balanceAfter {
    final Money? value = orderValue;
    if (value == null) return null;
    return side == OrderSide.buy ? availableBalance - value : availableBalance + value;
  }

  String? get quantityError => quantityInput.error;

  String? get affordabilityError {
    final int? quantity = quantityInput.quantity;
    if (quantity == null) return null;

    return OrderValidator.checkAffordability(
      side: side,
      symbol: symbol,
      quantity: quantity,
      price: quote.ltp,
      availableBalance: availableBalance,
      quantityHeld: quantityHeld,
    );
  }

  String? get visibleQuantityError => quantityTouched ? quantityError : null;

  bool get canSubmit => status == TicketStatus.editing && quantityError == null && affordabilityError == null;

  OrderTicketState copyWith({
    String? symbol,
    OrderSide? side,
    String? quantityText,
    bool? quantityTouched,
    StockQuote? quote,
    Money? availableBalance,
    int? quantityHeld,
    TicketStatus? status,
    String? submitError,
    bool clearSubmitError = false,
    OrderRecord? placedOrder,
  }) {
    return OrderTicketState(
      symbol: symbol ?? this.symbol,
      side: side ?? this.side,
      quantityText: quantityText ?? this.quantityText,
      quantityTouched: quantityTouched ?? this.quantityTouched,
      quote: quote ?? this.quote,
      availableBalance: availableBalance ?? this.availableBalance,
      quantityHeld: quantityHeld ?? this.quantityHeld,
      status: status ?? this.status,
      submitError: clearSubmitError ? null : submitError ?? this.submitError,
      placedOrder: placedOrder ?? this.placedOrder,
    );
  }
}

import '../../../utils/money.dart';
import '../../domain/entities/account_snapshot.dart';
import '../../domain/entities/holding.dart';
import '../../domain/entities/order_record.dart';

/// Converts the account to/from JSON. Money is stored as integer paise so
/// nothing is lost to floating point when saving and loading.
class AccountJsonMapper {
  AccountJsonMapper._();

  static const int schemaVersion = 1;

  static Map<String, dynamic> toJson(AccountSnapshot snapshot) {
    return {
      'version': schemaVersion,
      'balancePaise': snapshot.balance.paise,
      'holdings': snapshot.holdings.map(_holdingToJson).toList(),
      'orders': snapshot.orders.map(_orderToJson).toList(),
    };
  }

  static AccountSnapshot fromJson(Map<String, dynamic> json) {
    final List<dynamic> holdings = json['holdings'] as List<dynamic>? ?? const [];
    final List<dynamic> orders = json['orders'] as List<dynamic>? ?? const [];

    return AccountSnapshot(
      balance: Money(json['balancePaise'] as int),
      holdings: List.unmodifiable(
        holdings.map((item) => _holdingFromJson(Map<String, dynamic>.from(item as Map))),
      ),
      orders: List.unmodifiable(
        orders.map((item) => _orderFromJson(Map<String, dynamic>.from(item as Map))),
      ),
    );
  }

  static Map<String, dynamic> _holdingToJson(Holding holding) {
    return {
      'symbol': holding.symbol,
      'quantity': holding.quantity,
      'totalCostPaise': holding.totalCost.paise,
    };
  }

  static Holding _holdingFromJson(Map<String, dynamic> json) {
    return Holding(
      symbol: json['symbol'] as String,
      quantity: json['quantity'] as int,
      totalCost: Money(json['totalCostPaise'] as int),
    );
  }

  static Map<String, dynamic> _orderToJson(OrderRecord order) {
    return {
      'id': order.id,
      'symbol': order.symbol,
      'side': order.side.name,
      'quantity': order.quantity,
      'pricePaise': order.price.paise,
      'valuePaise': order.value.paise,
      'balanceAfterPaise': order.balanceAfter.paise,
      'placedAt': order.placedAt.toIso8601String(),
    };
  }

  static OrderRecord _orderFromJson(Map<String, dynamic> json) {
    return OrderRecord(
      id: json['id'] as String,
      symbol: json['symbol'] as String,
      side: OrderSide.values.byName(json['side'] as String),
      quantity: json['quantity'] as int,
      price: Money(json['pricePaise'] as int),
      value: Money(json['valuePaise'] as int),
      balanceAfter: Money(json['balanceAfterPaise'] as int),
      placedAt: DateTime.parse(json['placedAt'] as String),
    );
  }
}

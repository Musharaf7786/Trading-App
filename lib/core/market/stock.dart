import 'package:flutter/foundation.dart';

import '../utils/money.dart';

/// A tradable instrument. Static data only — live prices live in [StockQuote].
@immutable
class Stock {
  final String symbol;
  final String companyName;

  /// Previous close used to seed the mock feed.
  final Money basePrice;

  const Stock({
    required this.symbol,
    required this.companyName,
    required this.basePrice,
  });

  @override
  bool operator ==(Object other) => other is Stock && other.symbol == symbol;

  @override
  int get hashCode => symbol.hashCode;
}

import 'package:flutter/foundation.dart';

import '../utils/money.dart';

/// One live price point for a symbol, as published by the market feed.
@immutable
class StockQuote {
  final String symbol;

  /// Last traded price.
  final Money ltp;

  /// Reference price for the day's change.
  final Money previousClose;

  final DateTime updatedAt;

  const StockQuote({
    required this.symbol,
    required this.ltp,
    required this.previousClose,
    required this.updatedAt,
  });

  Money get change => ltp - previousClose;

  double get changePercent => change.percentOf(previousClose);

  bool get isPositive => !change.isNegative;

  StockQuote withPrice(Money price, DateTime at) {
    return StockQuote(
      symbol: symbol,
      ltp: price,
      previousClose: previousClose,
      updatedAt: at,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is StockQuote &&
      other.symbol == symbol &&
      other.ltp == ltp &&
      other.previousClose == previousClose;

  @override
  int get hashCode => Object.hash(symbol, ltp, previousClose);
}

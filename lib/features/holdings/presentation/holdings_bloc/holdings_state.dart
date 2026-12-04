import 'package:flutter/foundation.dart';

import '../../../../core/account/domain/entities/holding.dart';
import '../../../../core/market/stock_quote.dart';
import '../../domain/entities/holding_position.dart';
import '../../domain/entities/holdings_sort_type.dart';
import '../../domain/entities/portfolio_summary.dart';

class HoldingsState {
  /// Raw stored holdings (quantity + cost).
  final List<Holding> holdings;

  /// Latest prices used to value them.
  final Map<String, StockQuote> quotes;

  /// Valued, sorted rows. Rows and [summary] come from the same calculation.
  final List<HoldingPosition> positions;
  final PortfolioSummary summary;
  final HoldingsSortType sortType;

  const HoldingsState({
    required this.holdings,
    required this.quotes,
    required this.positions,
    required this.summary,
    required this.sortType,
  });

  List<String> get symbolOrder => [for (final position in positions) position.symbol];

  bool hasSameOrderAs(HoldingsState other) => listEquals(symbolOrder, other.symbolOrder);

  HoldingPosition? positionOf(String symbol) {
    for (final position in positions) {
      if (position.symbol == symbol) return position;
    }
    return null;
  }

  int indexOf(String symbol) => positions.indexWhere((position) => position.symbol == symbol);
}

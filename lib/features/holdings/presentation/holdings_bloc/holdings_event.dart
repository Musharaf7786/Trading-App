import '../../../../core/account/domain/entities/account_snapshot.dart';
import '../../../../core/market/stock_quote.dart';
import '../../domain/entities/holdings_sort_type.dart';

abstract class HoldingsEvent {}

class HoldingsSortChanged extends HoldingsEvent {
  final HoldingsSortType sortType;

  HoldingsSortChanged(this.sortType);
}

/// Internal: holdings changed after an order.
class HoldingsAccountUpdated extends HoldingsEvent {
  final AccountSnapshot account;

  HoldingsAccountUpdated(this.account);
}

/// Internal: a conflated market snapshot arrived.
class HoldingsQuotesUpdated extends HoldingsEvent {
  final Map<String, StockQuote> quotes;

  HoldingsQuotesUpdated(this.quotes);
}

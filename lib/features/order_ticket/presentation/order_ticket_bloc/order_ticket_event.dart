import '../../../../core/account/domain/entities/account_snapshot.dart';
import '../../../../core/account/domain/entities/order_record.dart';
import '../../../../core/market/stock_quote.dart';

abstract class OrderTicketEvent {}

class TicketSymbolChanged extends OrderTicketEvent {
  final String symbol;

  TicketSymbolChanged(this.symbol);
}

class TicketSideChanged extends OrderTicketEvent {
  final OrderSide side;

  TicketSideChanged(this.side);
}

class TicketQuantityChanged extends OrderTicketEvent {
  final String text;

  TicketQuantityChanged(this.text);
}

class TicketSubmitted extends OrderTicketEvent {}

/// Internal: a new LTP arrived from the market feed.
class TicketQuoteUpdated extends OrderTicketEvent {
  final StockQuote quote;

  TicketQuoteUpdated(this.quote);
}

/// Internal: wallet / holdings changed (e.g. another order was placed).
class TicketAccountUpdated extends OrderTicketEvent {
  final AccountSnapshot account;

  TicketAccountUpdated(this.account);
}

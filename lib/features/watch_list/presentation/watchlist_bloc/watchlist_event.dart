import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/entities/stock_quote.dart';

abstract class WatchlistEvent {}

// Load watchlists
class LoadWatchlists extends WatchlistEvent {}

// Create watchlist
class CreateWatchlistEvent extends WatchlistEvent {
  final String name;

  CreateWatchlistEvent(this.name);
}

// Rename watchlist
class RenameWatchlistEvent extends WatchlistEvent {
  final String id;
  final String name;

  RenameWatchlistEvent(this.id, this.name);
}

// Delete watchlist
class DeleteWatchlistEvent extends WatchlistEvent {
  final String id;

  DeleteWatchlistEvent(this.id);
}

// Select watchlist
class SelectWatchlistEvent extends WatchlistEvent {
  final String id;

  SelectWatchlistEvent(this.id);
}

// Add stock
class AddStockEvent extends WatchlistEvent {
  final String watchlistId;
  final String symbol;

  AddStockEvent(this.watchlistId, this.symbol);
}

// Remove stock
class RemoveStockEvent extends WatchlistEvent {
  final String watchlistId;
  final String symbol;

  RemoveStockEvent(this.watchlistId, this.symbol);
}

// Reorder stocks
class ReorderStocksEvent extends WatchlistEvent {
  final String watchlistId;
  final int oldIndex;
  final int newIndex;

  ReorderStocksEvent({
    required this.watchlistId,
    required this.oldIndex,
    required this.newIndex,
  });
}

// Live price update

class LivePricesUpdated extends WatchlistEvent {
  final Map<String, StockQuote> quotes;

  LivePricesUpdated(this.quotes);
}
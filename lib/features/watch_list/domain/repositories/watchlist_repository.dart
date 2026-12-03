import '../entities/stock.dart';
import '../entities/stock_quote.dart';
import '../entities/watchlist.dart';

abstract class WatchlistRepository {

  Future<List<Watchlist>> getWatchlists();

  Future<void> createWatchlist(String name);

  Future<void> renameWatchlist(String id, String name);

  Future<void> deleteWatchlist(String id);

  Future<void> addStock(String watchlistId, String symbol);

  Future<void> removeStock(String watchlistId, String symbol);

  Future<void> reorderStocks(
      String watchlistId,
      int oldIndex,
      int newIndex,
      );

  List<Stock> getAvailableStocks();

  Stream<Map<String, StockQuote>> getLivePrices();
  Map<String, StockQuote> getCurrentPrices();

  void dispose();
}
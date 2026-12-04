import '../../../../core/market/stock.dart';
import '../entities/watchlist.dart';

/// Watchlist persistence. Prices are NOT part of this repository — rows read
/// them straight from the shared MarketFeed, keyed by symbol.
abstract class WatchlistRepository {
  Future<List<Watchlist>> getWatchlists();

  Future<void> createWatchlist(String name);

  Future<void> renameWatchlist(String id, String name);

  Future<void> deleteWatchlist(String id);

  Future<void> addStock(String watchlistId, String symbol);

  Future<void> removeStock(String watchlistId, String symbol);

  Future<void> reorderStocks(String watchlistId, int oldIndex, int newIndex);

  List<Stock> getAvailableStocks();
}

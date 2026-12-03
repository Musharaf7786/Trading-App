import '../../domain/entities/stock.dart';
import '../../domain/entities/stock_quote.dart';
import '../../domain/entities/watchlist.dart';

import '../../domain/repositories/watchlist_repository.dart';

import '../datasources/watchlist_local_datasource.dart';
import '../datasources/mock_market_data_source.dart';
import '../models/watchlist_model.dart';

class WatchlistRepositoryImpl implements WatchlistRepository {
  final WatchlistLocalDataSource localDataSource;
  final MockMarketDataSource marketDataSource;

  List<WatchlistModel> _watchlists = [];

  WatchlistRepositoryImpl({required this.localDataSource, required this.marketDataSource});

  Future<void> _save() async {
    await localDataSource.saveWatchlists(_watchlists);
  }

  @override
  Future<List<Watchlist>> getWatchlists() async {
    _watchlists = await localDataSource.getWatchlists();

    if (_watchlists.isEmpty) {
      _watchlists = [
        WatchlistModel(id: DateTime.now().microsecondsSinceEpoch.toString(), name: 'My Watchlist', stockSymbols: ['RELIANCE', 'TCS', 'INFY']),
      ];

      await _save();
    }

    return List.unmodifiable(_watchlists);
  }

  @override
  Future<void> createWatchlist(String name) async {
    final watchlist = WatchlistModel(id: DateTime.now().microsecondsSinceEpoch.toString(), name: name, stockSymbols: []);

    _watchlists.add(watchlist);

    await _save();
  }

  @override
  Future<void> renameWatchlist(String id, String name) async {
    final index = _watchlists.indexWhere((item) => item.id == id);

    if (index == -1) return;

    _watchlists[index] = WatchlistModel(id: id, name: name, stockSymbols: _watchlists[index].stockSymbols);

    await _save();
  }

  @override
  Future<void> deleteWatchlist(String id) async {
    _watchlists.removeWhere((item) => item.id == id);

    if (_watchlists.isEmpty) {
      _watchlists.add(WatchlistModel(id: DateTime.now().microsecondsSinceEpoch.toString(), name: 'My Watchlist', stockSymbols: []));
    }

    await _save();
  }

  @override
  Future<void> addStock(String watchlistId, String symbol) async {
    final index = _watchlists.indexWhere((item) => item.id == watchlistId);

    if (index == -1) return;

    final watchlist = _watchlists[index];

    if (watchlist.stockSymbols.contains(symbol)) return;

    final updatedSymbols = [...watchlist.stockSymbols, symbol];

    _watchlists[index] = WatchlistModel(id: watchlist.id, name: watchlist.name, stockSymbols: updatedSymbols);

    await _save();
  }

  @override
  Future<void> removeStock(String watchlistId, String symbol) async {
    final index = _watchlists.indexWhere((item) => item.id == watchlistId);

    if (index == -1) return;

    final watchlist = _watchlists[index];

    final updatedSymbols = List<String>.from(watchlist.stockSymbols)..remove(symbol);

    _watchlists[index] = WatchlistModel(id: watchlist.id, name: watchlist.name, stockSymbols: updatedSymbols);

    await _save();
  }

  @override
  Future<void> reorderStocks(String watchlistId, int oldIndex, int newIndex) async {
    final index = _watchlists.indexWhere((item) => item.id == watchlistId);

    if (index == -1) return;

    final watchlist = _watchlists[index];

    final symbols = List<String>.from(watchlist.stockSymbols);

    if (oldIndex < 0 || oldIndex >= symbols.length || newIndex < 0 || newIndex > symbols.length) {
      return;
    }

    if (newIndex > oldIndex) {
      newIndex -= 1;
    }

    final item = symbols.removeAt(oldIndex);

    symbols.insert(newIndex, item);

    _watchlists[index] = WatchlistModel(id: watchlist.id, name: watchlist.name, stockSymbols: symbols);

    await _save();
  }

  @override
  List<Stock> getAvailableStocks() {
    return marketDataSource.getAvailableStocks();
  }

  @override
  Stream<Map<String, StockQuote>> getLivePrices() {
    return marketDataSource.priceStream;
  }

  @override
  Map<String, StockQuote> getCurrentPrices() {
    return marketDataSource.currentPrices;
  }

  @override
  void dispose() {
    marketDataSource.dispose();
  }

}

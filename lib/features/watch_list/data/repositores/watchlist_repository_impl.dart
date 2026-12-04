import '../../../../core/market/stock.dart';
import '../../domain/entities/watchlist.dart';
import '../../domain/repositories/watchlist_repository.dart';
import '../datasources/watchlist_local_datasource.dart';
import '../models/watchlist_model.dart';

class WatchlistRepositoryImpl implements WatchlistRepository {
  final WatchlistLocalDataSource localDataSource;
  final List<Stock> availableStocks;

  List<WatchlistModel> _watchlists = [];

  WatchlistRepositoryImpl({required this.localDataSource, required this.availableStocks});

  Future<void> _save() async {
    await localDataSource.saveWatchlists(_watchlists);
  }

  WatchlistModel _toModel(Watchlist watchlist) {
    return WatchlistModel(id: watchlist.id, name: watchlist.name, stockSymbols: watchlist.stockSymbols);
  }

  String _newId() => DateTime.now().microsecondsSinceEpoch.toString();

  @override
  Future<List<Watchlist>> getWatchlists() async {
    _watchlists = await localDataSource.getWatchlists();

    // Drop any symbol that is not part of the tradable universe.
    final known = {for (final stock in availableStocks) stock.symbol};
    _watchlists = _watchlists
        .map((item) => WatchlistModel(
              id: item.id,
              name: item.name,
              stockSymbols: item.stockSymbols.where(known.contains).toList(),
            ))
        .toList();

    if (_watchlists.isEmpty) {
      _watchlists = [
        WatchlistModel(id: _newId(), name: 'My Watchlist', stockSymbols: const ['RELIANCE', 'TCS', 'INFY']),
      ];

      await _save();
    }

    return List.unmodifiable(_watchlists);
  }

  @override
  Future<void> createWatchlist(String name) async {
    _watchlists.add(WatchlistModel(id: _newId(), name: name, stockSymbols: const []));

    await _save();
  }

  @override
  Future<void> renameWatchlist(String id, String name) async {
    final index = _watchlists.indexWhere((item) => item.id == id);

    if (index == -1) return;

    _watchlists[index] = _toModel(_watchlists[index].copyWith(name: name));

    await _save();
  }

  @override
  Future<void> deleteWatchlist(String id) async {
    _watchlists.removeWhere((item) => item.id == id);

    if (_watchlists.isEmpty) {
      _watchlists.add(WatchlistModel(id: _newId(), name: 'My Watchlist', stockSymbols: const []));
    }

    await _save();
  }

  @override
  Future<void> addStock(String watchlistId, String symbol) async {
    final index = _watchlists.indexWhere((item) => item.id == watchlistId);

    if (index == -1) return;

    final watchlist = _watchlists[index];

    if (watchlist.stockSymbols.contains(symbol)) return;

    _watchlists[index] = _toModel(watchlist.copyWith(stockSymbols: [...watchlist.stockSymbols, symbol]));

    await _save();
  }

  @override
  Future<void> removeStock(String watchlistId, String symbol) async {
    final index = _watchlists.indexWhere((item) => item.id == watchlistId);

    if (index == -1) return;

    _watchlists[index] = _toModel(_watchlists[index].withoutSymbol(symbol));

    await _save();
  }

  @override
  Future<void> reorderStocks(String watchlistId, int oldIndex, int newIndex) async {
    final index = _watchlists.indexWhere((item) => item.id == watchlistId);

    if (index == -1) return;

    _watchlists[index] = _toModel(_watchlists[index].reordered(oldIndex, newIndex));

    await _save();
  }

  @override
  List<Stock> getAvailableStocks() => availableStocks;
}

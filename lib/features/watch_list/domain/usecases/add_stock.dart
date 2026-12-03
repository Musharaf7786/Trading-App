import '../repositories/watchlist_repository.dart';

class AddStock {
  final WatchlistRepository repository;

  AddStock(this.repository);

  Future<void> call(String watchlistId, String symbol) {
    return repository.addStock(watchlistId, symbol);
  }
}
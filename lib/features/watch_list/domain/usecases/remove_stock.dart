import '../repositories/watchlist_repository.dart';

class RemoveStock {
  final WatchlistRepository repository;

  RemoveStock(this.repository);

  Future<void> call(String watchlistId, String symbol) {
    return repository.removeStock(watchlistId, symbol);
  }
}
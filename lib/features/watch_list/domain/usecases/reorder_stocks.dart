import '../repositories/watchlist_repository.dart';

class ReorderStocks {
  final WatchlistRepository repository;

  ReorderStocks(this.repository);

  Future<void> call(
      String watchlistId,
      int oldIndex,
      int newIndex,
      ) {
    return repository.reorderStocks(
      watchlistId,
      oldIndex,
      newIndex,
    );
  }
}
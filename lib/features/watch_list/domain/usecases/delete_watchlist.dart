import '../repositories/watchlist_repository.dart';

class DeleteWatchlist {
  final WatchlistRepository repository;

  DeleteWatchlist(this.repository);

  Future<void> call(String id) {
    return repository.deleteWatchlist(id);
  }
}
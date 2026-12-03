import '../repositories/watchlist_repository.dart';

class RenameWatchlist {
  final WatchlistRepository repository;

  RenameWatchlist(this.repository);

  Future<void> call(String id, String name) {
    return repository.renameWatchlist(id, name);
  }
}
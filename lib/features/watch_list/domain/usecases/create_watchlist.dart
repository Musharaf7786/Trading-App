import '../repositories/watchlist_repository.dart';

class CreateWatchlist {
  final WatchlistRepository repository;

  CreateWatchlist(this.repository);

  Future<void> call(String name) {
    return repository.createWatchlist(name);
  }
}
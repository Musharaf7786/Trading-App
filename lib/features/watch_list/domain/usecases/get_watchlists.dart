import '../entities/watchlist.dart';
import '../repositories/watchlist_repository.dart';

class GetWatchlists {
  final WatchlistRepository repository;

  GetWatchlists(this.repository);

  Future<List<Watchlist>> call() {
    return repository.getWatchlists();
  }
}
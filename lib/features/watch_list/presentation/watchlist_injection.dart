import 'package:shared_preferences/shared_preferences.dart';

import '../data/datasources/watchlist_local_datasource.dart';
import '../data/datasources/mock_market_data_source.dart';
import '../data/repositores/watchlist_repository_impl.dart';

import '../domain/repositories/watchlist_repository.dart';

import '../domain/usecases/get_watchlists.dart';
import '../domain/usecases/create_watchlist.dart';
import '../domain/usecases/rename_watchlist.dart';
import '../domain/usecases/delete_watchlist.dart';
import '../domain/usecases/add_stock.dart';
import '../domain/usecases/remove_stock.dart';
import '../domain/usecases/reorder_stocks.dart';

import 'watchlist_bloc/watchlist_bloc.dart';

class WatchlistInjection {

  static Future<WatchlistBloc> initialize() async {

    final preferences = await SharedPreferences.getInstance();

    final localDataSource = WatchlistLocalDataSource(
      preferences,
    );

    final marketDataSource = MockMarketDataSource();

    final WatchlistRepository repository =
    WatchlistRepositoryImpl(
      localDataSource: localDataSource,
      marketDataSource: marketDataSource,
    );

    return WatchlistBloc(
      repository: repository,

      getWatchlists: GetWatchlists(repository),

      createWatchlist: CreateWatchlist(repository),

      renameWatchlist: RenameWatchlist(repository),

      deleteWatchlist: DeleteWatchlist(repository),

      addStock: AddStock(repository),

      removeStock: RemoveStock(repository),

      reorderStocks: ReorderStocks(repository),
    );
  }
}
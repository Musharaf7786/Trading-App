import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:trading_app/features/watch_list/presentation/watchlist_bloc/watchlist_event.dart';

import '../../domain/entities/stock_quote.dart';
import '../../domain/repositories/watchlist_repository.dart';

import '../../domain/usecases/get_watchlists.dart';
import '../../domain/usecases/create_watchlist.dart';
import '../../domain/usecases/rename_watchlist.dart';
import '../../domain/usecases/delete_watchlist.dart';
import '../../domain/usecases/add_stock.dart';
import '../../domain/usecases/remove_stock.dart';
import '../../domain/usecases/reorder_stocks.dart';

import 'watchlist_state.dart';

class WatchlistBloc extends Bloc<WatchlistEvent, WatchlistState> {

  final WatchlistRepository repository;

  final GetWatchlists getWatchlists;
  final CreateWatchlist createWatchlist;
  final RenameWatchlist renameWatchlist;
  final DeleteWatchlist deleteWatchlist;
  final AddStock addStock;
  final RemoveStock removeStock;
  final ReorderStocks reorderStocks;

  StreamSubscription<Map<String, StockQuote>>? _priceSubscription;

  WatchlistBloc({
    required this.repository,
    required this.getWatchlists,
    required this.createWatchlist,
    required this.renameWatchlist,
    required this.deleteWatchlist,
    required this.addStock,
    required this.removeStock,
    required this.reorderStocks,
  }) : super(const WatchlistState()) {

    on<LoadWatchlists>(_onLoadWatchlists);

    on<CreateWatchlistEvent>(_onCreateWatchlist);

    on<RenameWatchlistEvent>(_onRenameWatchlist);

    on<DeleteWatchlistEvent>(_onDeleteWatchlist);

    on<SelectWatchlistEvent>(_onSelectWatchlist);

    on<AddStockEvent>(_onAddStock);

    on<RemoveStockEvent>(_onRemoveStock);

    on<ReorderStocksEvent>(_onReorderStocks);

    on<LivePricesUpdated>(_onLivePricesUpdated);
  }

  Future<void> _onLoadWatchlists(
      LoadWatchlists event,
      Emitter<WatchlistState> emit,
      ) async {

    emit(state.copyWith(
      status: WatchlistStatus.loading,
    ));

    try {

      final watchlists = await getWatchlists();

      final availableStocks = repository.getAvailableStocks();

      final selectedId = watchlists.first.id;

      emit(state.copyWith(
        status: WatchlistStatus.success,
        watchlists: watchlists,
        availableStocks: availableStocks,
        selectedWatchlistId: selectedId,
        clearError: true,
      ));

      // Start one shared market-data subscription.
      await _priceSubscription?.cancel();

      _priceSubscription = repository.getLivePrices().listen(
            (prices) {
          if (!isClosed) {
            add(LivePricesUpdated(prices));
          }
        },
        onError: (error) {
          if (!isClosed) {
            add(
              // Errors are handled by the stream's subscription.
              LivePricesUpdated(state.quotes),
            );
          }
        },
      );

      // Display initial prices immediately.
      add(
        LivePricesUpdated(
          repository.getCurrentPrices(),
        ),
      );

    } catch (error) {

      emit(state.copyWith(
        status: WatchlistStatus.failure,
        errorMessage: error.toString(),
      ));
    }
  }

  Map<String, StockQuote> _getInitialQuotes() {

    // The mock market-data source starts with the configured prices.
    // The first stream update will refresh these values.
    return state.quotes;
  }

  Future<void> _onCreateWatchlist(
      CreateWatchlistEvent event,
      Emitter<WatchlistState> emit,
      ) async {

    final name = event.name.trim();

    if (name.isEmpty) return;

    try {

      await createWatchlist(name);

      final watchlists = await getWatchlists();

      final created = watchlists.last;

      emit(state.copyWith(
        watchlists: watchlists,
        selectedWatchlistId: created.id,
        clearError: true,
      ));

    } catch (error) {

      emit(state.copyWith(
        errorMessage: error.toString(),
      ));
    }
  }

  Future<void> _onRenameWatchlist(
      RenameWatchlistEvent event,
      Emitter<WatchlistState> emit,
      ) async {

    final name = event.name.trim();

    if (name.isEmpty) return;

    try {

      await renameWatchlist(event.id, name);

      final watchlists = await getWatchlists();

      emit(state.copyWith(
        watchlists: watchlists,
        clearError: true,
      ));

    } catch (error) {

      emit(state.copyWith(
        errorMessage: error.toString(),
      ));
    }
  }

  Future<void> _onDeleteWatchlist(
      DeleteWatchlistEvent event,
      Emitter<WatchlistState> emit,
      ) async {

    try {

      await deleteWatchlist(event.id);

      final watchlists = await getWatchlists();

      String selectedId = state.selectedWatchlistId ?? '';

      if (selectedId == event.id) {
        selectedId = watchlists.first.id;
      }

      emit(state.copyWith(
        watchlists: watchlists,
        selectedWatchlistId: selectedId,
        clearError: true,
      ));

    } catch (error) {

      emit(state.copyWith(
        errorMessage: error.toString(),
      ));
    }
  }

  void _onSelectWatchlist(
      SelectWatchlistEvent event,
      Emitter<WatchlistState> emit,
      ) {

    emit(state.copyWith(
      selectedWatchlistId: event.id,
    ));
  }

  Future<void> _onAddStock(
      AddStockEvent event,
      Emitter<WatchlistState> emit,
      ) async {

    try {

      await addStock(event.watchlistId, event.symbol);

      final watchlists = await getWatchlists();

      emit(state.copyWith(
        watchlists: watchlists,
        clearError: true,
      ));

    } catch (error) {

      emit(state.copyWith(
        errorMessage: error.toString(),
      ));
    }
  }

  Future<void> _onRemoveStock(
      RemoveStockEvent event,
      Emitter<WatchlistState> emit,
      ) async {

    try {

      await removeStock(event.watchlistId, event.symbol);

      final watchlists = await getWatchlists();

      emit(state.copyWith(
        watchlists: watchlists,
        clearError: true,
      ));

    } catch (error) {

      emit(state.copyWith(
        errorMessage: error.toString(),
      ));
    }
  }

  Future<void> _onReorderStocks(
      ReorderStocksEvent event,
      Emitter<WatchlistState> emit,
      ) async {

    try {

      await reorderStocks(
        event.watchlistId,
        event.oldIndex,
        event.newIndex,
      );

      final watchlists = await getWatchlists();

      emit(state.copyWith(
        watchlists: watchlists,
        clearError: true,
      ));

    } catch (error) {

      emit(state.copyWith(
        errorMessage: error.toString(),
      ));
    }
  }

  void _onLivePricesUpdated(
      LivePricesUpdated event,
      Emitter<WatchlistState> emit,
      ) {
    emit(state.copyWith(
      quotes: event.quotes,
    ));
  }

  @override
  Future<void> close() async {

    await _priceSubscription?.cancel();

    repository.dispose();

    return super.close();
  }
}
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/entities/watchlist.dart';
import '../../domain/repositories/watchlist_repository.dart';

import '../../domain/usecases/get_watchlists.dart';
import '../../domain/usecases/create_watchlist.dart';
import '../../domain/usecases/rename_watchlist.dart';
import '../../domain/usecases/delete_watchlist.dart';
import '../../domain/usecases/add_stock.dart';
import '../../domain/usecases/remove_stock.dart';
import '../../domain/usecases/reorder_stocks.dart';

import 'watchlist_event.dart';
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
  }

  Future<void> _onLoadWatchlists(LoadWatchlists event, Emitter<WatchlistState> emit) async {
    emit(state.copyWith(status: WatchlistStatus.loading));

    try {
      final watchlists = await getWatchlists();

      emit(state.copyWith(
        status: WatchlistStatus.success,
        watchlists: watchlists,
        availableStocks: repository.getAvailableStocks(),
        selectedWatchlistId: watchlists.first.id,
        clearError: true,
      ));
    } catch (error) {
      emit(state.copyWith(status: WatchlistStatus.failure, errorMessage: error.toString()));
    }
  }

  Future<void> _onCreateWatchlist(CreateWatchlistEvent event, Emitter<WatchlistState> emit) async {
    final name = event.name.trim();

    if (name.isEmpty) return;

    try {
      await createWatchlist(name);

      final watchlists = await getWatchlists();

      emit(state.copyWith(watchlists: watchlists, selectedWatchlistId: watchlists.last.id, clearError: true));
    } catch (error) {
      emit(state.copyWith(errorMessage: error.toString()));
    }
  }

  Future<void> _onRenameWatchlist(RenameWatchlistEvent event, Emitter<WatchlistState> emit) async {
    final name = event.name.trim();

    if (name.isEmpty) return;

    try {
      await renameWatchlist(event.id, name);

      emit(state.copyWith(watchlists: await getWatchlists(), clearError: true));
    } catch (error) {
      emit(state.copyWith(errorMessage: error.toString()));
    }
  }

  Future<void> _onDeleteWatchlist(DeleteWatchlistEvent event, Emitter<WatchlistState> emit) async {
    try {
      await deleteWatchlist(event.id);

      final watchlists = await getWatchlists();

      String selectedId = state.selectedWatchlistId ?? '';

      if (selectedId == event.id || !watchlists.any((item) => item.id == selectedId)) {
        selectedId = watchlists.first.id;
      }

      emit(state.copyWith(watchlists: watchlists, selectedWatchlistId: selectedId, clearError: true));
    } catch (error) {
      emit(state.copyWith(errorMessage: error.toString()));
    }
  }

  void _onSelectWatchlist(SelectWatchlistEvent event, Emitter<WatchlistState> emit) {
    emit(state.copyWith(selectedWatchlistId: event.id));
  }

  Future<void> _onAddStock(AddStockEvent event, Emitter<WatchlistState> emit) async {
    try {
      await addStock(event.watchlistId, event.symbol);

      emit(state.copyWith(watchlists: await getWatchlists(), clearError: true));
    } catch (error) {
      emit(state.copyWith(errorMessage: error.toString()));
    }
  }

  Future<void> _onRemoveStock(RemoveStockEvent event, Emitter<WatchlistState> emit) async {
    // Optimistic update: the row disappears in the same frame (required by
    // Dismissible), then the change is persisted.
    final previous = state.watchlists;
    emit(state.copyWith(watchlists: _replace(event.watchlistId, (item) => item.withoutSymbol(event.symbol))));

    try {
      await removeStock(event.watchlistId, event.symbol);
    } catch (error) {
      emit(state.copyWith(watchlists: previous, errorMessage: error.toString()));
    }
  }

  Future<void> _onReorderStocks(ReorderStocksEvent event, Emitter<WatchlistState> emit) async {
    // Optimistic update so the dragged row does not jump back while saving.
    final previous = state.watchlists;
    emit(state.copyWith(watchlists: _replace(event.watchlistId, (item) => item.reordered(event.oldIndex, event.newIndex))));

    try {
      await reorderStocks(event.watchlistId, event.oldIndex, event.newIndex);
    } catch (error) {
      emit(state.copyWith(watchlists: previous, errorMessage: error.toString()));
    }
  }

  List<Watchlist> _replace(String id, Watchlist Function(Watchlist) update) {
    return state.watchlists.map((item) => item.id == id ? update(item) : item).toList();
  }
}

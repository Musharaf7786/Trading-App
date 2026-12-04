import '../../../../core/market/stock.dart';
import '../../domain/entities/watchlist.dart';

enum WatchlistStatus {
  initial,
  loading,
  success,
  failure,
}

/// Watchlist structure only (names, symbols, order). Live prices are not
/// stored here: each row subscribes to its own symbol on the MarketFeed, so
/// a price tick never rebuilds the whole list.
class WatchlistState {
  final WatchlistStatus status;

  final List<Watchlist> watchlists;

  final List<Stock> availableStocks;

  final String? selectedWatchlistId;

  final String? errorMessage;

  const WatchlistState({
    this.status = WatchlistStatus.initial,
    this.watchlists = const [],
    this.availableStocks = const [],
    this.selectedWatchlistId,
    this.errorMessage,
  });

  Watchlist? get selectedWatchlist {
    for (final item in watchlists) {
      if (item.id == selectedWatchlistId) return item;
    }
    return null;
  }

  List<Stock> get selectedStocks {
    final selected = selectedWatchlist;

    if (selected == null) return [];

    final stockMap = {
      for (final stock in availableStocks) stock.symbol: stock,
    };

    return selected.stockSymbols.map((symbol) => stockMap[symbol]).whereType<Stock>().toList();
  }

  WatchlistState copyWith({
    WatchlistStatus? status,
    List<Watchlist>? watchlists,
    List<Stock>? availableStocks,
    String? selectedWatchlistId,
    String? errorMessage,
    bool clearError = false,
  }) {
    return WatchlistState(
      status: status ?? this.status,
      watchlists: watchlists ?? this.watchlists,
      availableStocks: availableStocks ?? this.availableStocks,
      selectedWatchlistId: selectedWatchlistId ?? this.selectedWatchlistId,
      errorMessage: clearError ? null : errorMessage ?? this.errorMessage,
    );
  }
}

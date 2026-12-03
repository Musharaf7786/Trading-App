import '../../domain/entities/stock.dart';
import '../../domain/entities/stock_quote.dart';
import '../../domain/entities/watchlist.dart';

enum WatchlistStatus {
  initial,
  loading,
  success,
  failure,
}

class WatchlistState {

  final WatchlistStatus status;

  final List<Watchlist> watchlists;

  final List<Stock> availableStocks;

  final Map<String, StockQuote> quotes;

  final String? selectedWatchlistId;

  final String? errorMessage;

  const WatchlistState({
    this.status = WatchlistStatus.initial,
    this.watchlists = const [],
    this.availableStocks = const [],
    this.quotes = const {},
    this.selectedWatchlistId,
    this.errorMessage,
  });

  Watchlist? get selectedWatchlist {

    try {
      return watchlists.firstWhere(
            (item) => item.id == selectedWatchlistId,
      );
    } catch (_) {
      return null;
    }
  }

  List<Stock> get selectedStocks {

    final selected = selectedWatchlist;

    if (selected == null) return [];

    final stockMap = {
      for (final stock in availableStocks)
        stock.symbol: stock,
    };

    return selected.stockSymbols
        .map((symbol) => stockMap[symbol])
        .whereType<Stock>()
        .toList();
  }

  WatchlistState copyWith({
    WatchlistStatus? status,
    List<Watchlist>? watchlists,
    List<Stock>? availableStocks,
    Map<String, StockQuote>? quotes,
    String? selectedWatchlistId,
    String? errorMessage,
    bool clearError = false,
  }) {

    return WatchlistState(
      status: status ?? this.status,
      watchlists: watchlists ?? this.watchlists,
      availableStocks: availableStocks ?? this.availableStocks,
      quotes: quotes ?? this.quotes,
      selectedWatchlistId:
      selectedWatchlistId ?? this.selectedWatchlistId,
      errorMessage:
      clearError ? null : errorMessage ?? this.errorMessage,
    );
  }
}
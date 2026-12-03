import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/theme/app_colors.dart';

import '../../domain/entities/stock.dart';

import '../watchlist_bloc/watchlist_bloc.dart';
import '../watchlist_bloc/watchlist_event.dart';
import '../watchlist_bloc/watchlist_state.dart';

import '../watchlist_injection.dart';

import 'widgets/watchlist_selector.dart';
import 'widgets/stock_list_item.dart';
import 'widgets/stock_picker.dart';
import 'widgets/watchlist_empty_view.dart';

class WatchlistScreen extends StatefulWidget {
  // The parent can connect this callback to the Buy/Sell ticket.
  final ValueChanged<Stock>? onStockTap;

  const WatchlistScreen({super.key, this.onStockTap});

  @override
  State<WatchlistScreen> createState() => _WatchlistScreenState();
}

class _WatchlistScreenState extends State<WatchlistScreen> {
  late final Future<WatchlistBloc> _blocFuture;

  WatchlistBloc? _bloc;

  @override
  void initState() {
    super.initState();

    _blocFuture = WatchlistInjection.initialize();

    _blocFuture.then((bloc) {
      _bloc = bloc;

      bloc.add(LoadWatchlists());

      if (mounted) {
        setState(() {});
      }
    });
  }

  @override
  void dispose() {
    _bloc?.close();

    super.dispose();
  }

  void _showStockPicker(BuildContext context, WatchlistState state) {
    final selectedWatchlist = state.selectedWatchlist;

    if (selectedWatchlist == null) return;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) {
        return StockPicker(
          stocks: state.availableStocks,
          selectedSymbols: selectedWatchlist.stockSymbols,

          onStockSelected: (stock) {
            context.read<WatchlistBloc>().add(AddStockEvent(selectedWatchlist.id, stock.symbol));

            Navigator.pop(sheetContext);
          },
        );
      },
    );
  }

  void _removeStock(BuildContext context, String watchlistId, String symbol) {
    context.read<WatchlistBloc>().add(RemoveStockEvent(watchlistId, symbol));
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<WatchlistBloc>(
      future: _blocFuture,

      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            backgroundColor: AppColors.background,
            body: Center(child: CircularProgressIndicator(color: AppColors.primary)),
          );
        }

        if (snapshot.hasError || !snapshot.hasData) {
          return const Scaffold(
            backgroundColor: AppColors.background,
            body: Center(
              child: Text('Unable to initialize watchlist.', style: TextStyle(color: AppColors.textPrimary)),
            ),
          );
        }

        return BlocProvider.value(value: snapshot.data!, child: _buildWatchlist(context));
      },
    );
  }

  Widget _buildWatchlist(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,

      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,

        title: const Text(
          'Watchlist',
          style: TextStyle(color: AppColors.textPrimary, fontSize: 21, fontWeight: FontWeight.bold),
        ),

        actions: [
          IconButton(
            onPressed: () {},
            icon: const Icon(Icons.search, color: AppColors.textPrimary),
          ),

          const SizedBox(width: 8),
        ],
      ),

      body: BlocBuilder<WatchlistBloc, WatchlistState>(
        builder: (context, state) {
          if (state.status == WatchlistStatus.loading || state.status == WatchlistStatus.initial) {
            return const Center(child: CircularProgressIndicator(color: AppColors.primary));
          }

          if (state.status == WatchlistStatus.failure) {
            return Center(
              child: Text(state.errorMessage ?? 'Something went wrong.', style: const TextStyle(color: AppColors.negative)),
            );
          }

          final selected = state.selectedWatchlist;

          if (selected == null) {
            return const SizedBox.shrink();
          }

          final stocks = state.selectedStocks;

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                child: WatchlistSelector(key: const ValueKey('watchlist_selector')),
              ),

              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'MY STOCKS',
                      style: TextStyle(color: AppColors.textSecondary, fontSize: 12, fontWeight: FontWeight.w600, letterSpacing: 1),
                    ),

                    TextButton.icon(
                      onPressed: () {
                        _showStockPicker(context, state);
                      },
                      icon: const Icon(Icons.add, size: 17),
                      label: const Text('Add Stocks'),
                      style: TextButton.styleFrom(foregroundColor: AppColors.primary),
                    ),
                  ],
                ),
              ),

              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 16),
                child: Row(
                  children: [
                    Expanded(
                      flex: 5,
                      child: Text(
                        'STOCK',
                        style: TextStyle(color: AppColors.textSecondary, fontSize: 11, fontWeight: FontWeight.w600),
                      ),
                    ),

                    Expanded(
                      flex: 4,
                      child: Text(
                        'LAST PRICE',
                        textAlign: TextAlign.end,
                        style: TextStyle(color: AppColors.textSecondary, fontSize: 11, fontWeight: FontWeight.w600),
                      ),
                    ),

                    SizedBox(width: 48),
                  ],
                ),
              ),

              const SizedBox(height: 8),

              Expanded(
                child: stocks.isEmpty
                    ? WatchlistEmptyView(
                        onAddStock: () {
                          _showStockPicker(context, state);
                        },
                      )
                    : ReorderableListView.builder(
                        itemCount: stocks.length,

                        onReorder: (oldIndex, newIndex) {
                          context.read<WatchlistBloc>().add(ReorderStocksEvent(watchlistId: selected.id, oldIndex: oldIndex, newIndex: newIndex));
                        },

                        itemBuilder: (context, index) {
                          final stock = stocks[index];

                          // Always retrieve quotes by stock symbol.
                          final quote = state.quotes[stock.symbol];

                          return Dismissible(
                            key: ValueKey(stock.symbol),

                            direction: DismissDirection.endToStart,

                            onDismissed: (_) {
                              _removeStock(context, selected.id, stock.symbol);
                            },

                            background: Container(
                              alignment: Alignment.centerRight,
                              padding: const EdgeInsets.only(right: 25),
                              color: AppColors.negative,
                              child: const Icon(Icons.delete_outline, color: Colors.white),
                            ),

                            child: Row(
                              key: ValueKey('row_${stock.symbol}'),
                              children: [
                                Expanded(
                                  child: StockListItem(
                                    stock: stock,
                                    quote: quote,

                                    onTap: () {
                                      widget.onStockTap?.call(stock);
                                    },

                                    onRemove: () {
                                      _removeStock(context, selected.id, stock.symbol);
                                    },
                                  ),
                                ),

                                ReorderableDragStartListener(
                                  index: index,
                                  child: const Padding(
                                    padding: EdgeInsets.only(right: 12),
                                    child: Icon(Icons.drag_handle, color: AppColors.textSecondary),
                                  ),
                                ),
                              ],
                            ),
                          );
                        },
                      ),
              ),
            ],
          );
        },
      ),
    );
  }
}

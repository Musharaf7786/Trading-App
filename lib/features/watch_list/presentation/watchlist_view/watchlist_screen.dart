import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/account/domain/entities/order_record.dart';
import '../../../../core/market/stock.dart';
import '../../../../core/theme/app_colors.dart';

import '../../../order_ticket/presentation/order_ticket_view/order_ticket_screen.dart';

import '../watchlist_bloc/watchlist_bloc.dart';
import '../watchlist_bloc/watchlist_event.dart';
import '../watchlist_bloc/watchlist_state.dart';

import '../watchlist_injection.dart';

import 'widgets/watchlist_selector.dart';
import 'widgets/stock_list_item.dart';
import 'widgets/stock_picker.dart';
import 'widgets/watchlist_empty_view.dart';

class WatchlistScreen extends StatelessWidget {
  /// Optional override. By default, tapping a row opens the Buy/Sell ticket.
  final ValueChanged<Stock>? onStockTap;

  const WatchlistScreen({super.key, this.onStockTap});

  @override
  Widget build(BuildContext context) {
    return BlocProvider<WatchlistBloc>(
      create: (_) => WatchlistInjection.create()..add(LoadWatchlists()),
      child: _WatchlistView(onStockTap: onStockTap),
    );
  }
}

class _WatchlistView extends StatelessWidget {
  final ValueChanged<Stock>? onStockTap;

  const _WatchlistView({this.onStockTap});

  void _openTicket(BuildContext context, Stock stock) {
    if (onStockTap != null) {
      onStockTap!(stock);
      return;
    }
    OrderTicketScreen.open(context, symbol: stock.symbol, side: OrderSide.buy);
  }

  void _showStockPicker(BuildContext context, WatchlistState state) {
    final selectedWatchlist = state.selectedWatchlist;

    if (selectedWatchlist == null) return;

    final bloc = context.read<WatchlistBloc>();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) {
        return StockPicker(
          stocks: state.availableStocks,
          selectedSymbols: selectedWatchlist.stockSymbols,
          onStockSelected: (stock) {
            bloc.add(AddStockEvent(selectedWatchlist.id, stock.symbol));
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
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        iconTheme: const IconThemeData(color: AppColors.textPrimary),
        title: const Text(
          'Watchlist',
          style: TextStyle(color: AppColors.textPrimary, fontSize: 21, fontWeight: FontWeight.bold),
        ),
        actions: [
          BlocBuilder<WatchlistBloc, WatchlistState>(
            buildWhen: (previous, current) => previous.status != current.status,
            builder: (context, state) {
              return IconButton(
                tooltip: 'Add stocks',
                onPressed: state.status == WatchlistStatus.success ? () => _showStockPicker(context, state) : null,
                icon: const Icon(Icons.search, color: AppColors.textPrimary),
              );
            },
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: BlocConsumer<WatchlistBloc, WatchlistState>(
        listenWhen: (previous, current) => current.errorMessage != null && previous.errorMessage != current.errorMessage,
        listener: (context, state) {
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(state.errorMessage!)));
        },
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
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                child: WatchlistSelector(key: ValueKey('watchlist_selector')),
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
                      onPressed: () => _showStockPicker(context, state),
                      icon: const Icon(Icons.add, size: 17),
                      label: const Text('Add Stocks'),
                      style: TextButton.styleFrom(foregroundColor: AppColors.primary),
                    ),
                  ],
                ),
              ),
              if (stocks.isNotEmpty)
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
                        flex: 5,
                        child: Text(
                          'LTP / CHANGE',
                          textAlign: TextAlign.end,
                          style: TextStyle(color: AppColors.textSecondary, fontSize: 11, fontWeight: FontWeight.w600),
                        ),
                      ),
                      SizedBox(width: 78),
                    ],
                  ),
                ),
              const SizedBox(height: 8),
              Expanded(
                child: stocks.isEmpty
                    ? WatchlistEmptyView(onAddStock: () => _showStockPicker(context, state))
                    : ReorderableListView.builder(
                        buildDefaultDragHandles: false,
                        itemCount: stocks.length,
                        onReorder: (oldIndex, newIndex) {
                          context.read<WatchlistBloc>().add(
                                ReorderStocksEvent(watchlistId: selected.id, oldIndex: oldIndex, newIndex: newIndex),
                              );
                        },
                        itemBuilder: (context, index) {
                          final stock = stocks[index];

                          // Keyed by watchlist + symbol: when rows move, each
                          // row keeps its own element and price subscription.
                          return Dismissible(
                            key: ValueKey('${selected.id}_${stock.symbol}'),
                            direction: DismissDirection.endToStart,
                            onDismissed: (_) => _removeStock(context, selected.id, stock.symbol),
                            background: Container(
                              alignment: Alignment.centerRight,
                              padding: const EdgeInsets.only(right: 25),
                              color: AppColors.negative,
                              child: const Icon(Icons.delete_outline, color: Colors.white),
                            ),
                            child: Material(
                              color: AppColors.background,
                              child: Row(
                                children: [
                                  Expanded(
                                    child: StockListItem(
                                      stock: stock,
                                      onTap: () => _openTicket(context, stock),
                                      onRemove: () => _removeStock(context, selected.id, stock.symbol),
                                    ),
                                  ),
                                  ReorderableDragStartListener(
                                    index: index,
                                    child: const Padding(
                                      padding: EdgeInsets.symmetric(horizontal: 12, vertical: 20),
                                      child: Icon(Icons.drag_handle, color: AppColors.textSecondary),
                                    ),
                                  ),
                                ],
                              ),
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

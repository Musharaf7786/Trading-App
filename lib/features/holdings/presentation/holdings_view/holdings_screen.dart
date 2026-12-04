import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/account/domain/entities/order_record.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../live_market/presentation/live_market_view/live_market_screen.dart';
import '../../../order_ticket/presentation/order_ticket_view/order_ticket_screen.dart';
import '../../domain/entities/holdings_sort_type.dart';
import '../../domain/entities/portfolio_summary.dart';
import '../holdings_bloc/holdings_bloc.dart';
import '../holdings_bloc/holdings_event.dart';
import '../holdings_bloc/holdings_state.dart';
import '../holdings_injection.dart';
import 'widgets/holding_list_item.dart';
import 'widgets/holdings_empty_view.dart';
import 'widgets/holdings_sort_selector.dart';
import 'widgets/portfolio_summary_card.dart';

class HoldingsScreen extends StatelessWidget {
  /// Optional overrides; by default a row opens the Buy/Sell ticket and the
  /// empty state opens Live Market.
  final ValueChanged<String>? onHoldingTap;
  final VoidCallback? onExploreStocks;

  const HoldingsScreen({super.key, this.onHoldingTap, this.onExploreStocks});

  @override
  Widget build(BuildContext context) {
    return BlocProvider<HoldingsBloc>(
      create: (_) => HoldingsInjection.create(),
      child: _HoldingsView(onHoldingTap: onHoldingTap, onExploreStocks: onExploreStocks),
    );
  }
}

class _HoldingsView extends StatelessWidget {
  final ValueChanged<String>? onHoldingTap;
  final VoidCallback? onExploreStocks;

  const _HoldingsView({this.onHoldingTap, this.onExploreStocks});

  void _openHolding(BuildContext context, String symbol) {
    if (onHoldingTap != null) {
      onHoldingTap!(symbol);
      return;
    }
    // Opened from a holding, Sell is the likely intent; the user can switch to Buy.
    OrderTicketScreen.open(context, symbol: symbol, side: OrderSide.sell);
  }

  void _explore(BuildContext context) {
    if (onExploreStocks != null) {
      onExploreStocks!();
      return;
    }
    Navigator.push(context, MaterialPageRoute<void>(builder: (_) => const LiveMarketScreen()));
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
          'My Holdings',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
      ),
      body: BlocBuilder<HoldingsBloc, HoldingsState>(
        // The list structure is rebuilt only when rows are added, removed or
        // re-ordered. Values inside rows update through their own selectors.
        buildWhen: (previous, current) => !previous.hasSameOrderAs(current),
        builder: (context, state) {
          if (state.positions.isEmpty) {
            return HoldingsEmptyView(onExplore: () => _explore(context));
          }

          final List<String> symbols = state.symbolOrder;

          return CustomScrollView(
            key: const PageStorageKey('holdings_scroll'),
            slivers: [
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: BlocSelector<HoldingsBloc, HoldingsState, PortfolioSummary>(
                    selector: (state) => state.summary,
                    builder: (context, summary) => PortfolioSummaryCard(summary: summary),
                  ),
                ),
              ),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Your Investments (${symbols.length})',
                        style: const TextStyle(color: Colors.white, fontSize: 17, fontWeight: FontWeight.bold),
                      ),
                      BlocSelector<HoldingsBloc, HoldingsState, HoldingsSortType>(
                        selector: (state) => state.sortType,
                        builder: (context, sortType) {
                          return HoldingsSortSelector(
                            selected: sortType,
                            onChanged: (value) => context.read<HoldingsBloc>().add(HoldingsSortChanged(value)),
                          );
                        },
                      ),
                    ],
                  ),
                ),
              ),
              SliverPadding(
                padding: const EdgeInsets.all(16),
                sliver: SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (context, index) {
                      final String symbol = symbols[index];

                      return RepaintBoundary(
                        key: ValueKey(symbol),
                        child: HoldingListItem(
                          symbol: symbol,
                          onTap: () => _openHolding(context, symbol),
                        ),
                      );
                    },
                    childCount: symbols.length,
                    // Lets Flutter move existing row elements when the sort
                    // order changes, instead of rebuilding them.
                    findChildIndexCallback: (key) {
                      if (key is ValueKey<String>) {
                        final int index = symbols.indexOf(key.value);
                        return index == -1 ? null : index;
                      }
                      return null;
                    },
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/account/domain/account_repository.dart';
import '../../../../core/account/domain/entities/account_snapshot.dart';
import '../../../../core/account/domain/entities/holding.dart';
import '../../../../core/market/market_feed.dart';
import '../../../../core/market/stock_quote.dart';
import '../../domain/entities/holdings_sort_type.dart';
import '../../domain/usecases/build_portfolio.dart';
import 'holdings_event.dart';
import 'holdings_state.dart';

/// Combines two live inputs — the account (what you hold) and the market
/// feed (what it is worth) — into sorted rows plus a matching summary.
///
/// The feed's whole-market snapshots are already conflated (≤ 10/sec), so
/// even at stress tick rates this bloc recalculates at most 10 times a second.
class HoldingsBloc extends Bloc<HoldingsEvent, HoldingsState> {
  final AccountRepository accountRepository;
  final MarketFeed feed;
  final BuildPortfolio buildPortfolio;

  StreamSubscription<AccountSnapshot>? _accountSubscription;
  StreamSubscription<Map<String, StockQuote>>? _quotesSubscription;

  HoldingsBloc({
    required this.accountRepository,
    required this.feed,
    this.buildPortfolio = const BuildPortfolio(),
  }) : super(_compute(
          buildPortfolio,
          holdings: accountRepository.current.holdings,
          quotes: feed.currentQuotes,
          sortType: HoldingsSortType.profitLoss,
        )) {
    on<HoldingsSortChanged>(_onSortChanged);
    on<HoldingsAccountUpdated>(_onAccountUpdated);
    on<HoldingsQuotesUpdated>(_onQuotesUpdated);

    _accountSubscription = accountRepository.changes.listen((account) => add(HoldingsAccountUpdated(account)));
    _quotesSubscription = feed.snapshots.listen((quotes) => add(HoldingsQuotesUpdated(quotes)));
  }

  static HoldingsState _compute(
    BuildPortfolio buildPortfolio, {
    required List<Holding> holdings,
    required Map<String, StockQuote> quotes,
    required HoldingsSortType sortType,
  }) {
    final view = buildPortfolio(holdings: holdings, quotes: quotes, sortType: sortType);

    return HoldingsState(
      holdings: holdings,
      quotes: quotes,
      positions: view.positions,
      summary: view.summary,
      sortType: sortType,
    );
  }

  void _onSortChanged(HoldingsSortChanged event, Emitter<HoldingsState> emit) {
    emit(_compute(buildPortfolio, holdings: state.holdings, quotes: state.quotes, sortType: event.sortType));
  }

  void _onAccountUpdated(HoldingsAccountUpdated event, Emitter<HoldingsState> emit) {
    emit(_compute(buildPortfolio, holdings: event.account.holdings, quotes: feed.currentQuotes, sortType: state.sortType));
  }

  void _onQuotesUpdated(HoldingsQuotesUpdated event, Emitter<HoldingsState> emit) {
    if (state.holdings.isEmpty) return;
    emit(_compute(buildPortfolio, holdings: state.holdings, quotes: event.quotes, sortType: state.sortType));
  }

  @override
  Future<void> close() async {
    await _accountSubscription?.cancel();
    await _quotesSubscription?.cancel();
    return super.close();
  }
}

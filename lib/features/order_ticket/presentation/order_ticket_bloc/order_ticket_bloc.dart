import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/account/domain/account_repository.dart';
import '../../../../core/account/domain/entities/account_snapshot.dart';
import '../../../../core/account/domain/entities/order_record.dart';
import '../../../../core/market/market_feed.dart';
import '../../../../core/market/stock_quote.dart';
import '../../domain/order_validator.dart';
import '../../domain/usecases/place_market_order.dart';
import 'order_ticket_event.dart';
import 'order_ticket_state.dart';

class OrderTicketBloc extends Bloc<OrderTicketEvent, OrderTicketState> {
  final MarketFeed feed;
  final AccountRepository accountRepository;
  final PlaceMarketOrder placeMarketOrder;

  StreamSubscription<StockQuote>? _quoteSubscription;
  StreamSubscription<AccountSnapshot>? _accountSubscription;

  OrderTicketBloc({
    required this.feed,
    required this.accountRepository,
    required this.placeMarketOrder,
    required String symbol,
    required OrderSide side,
    String initialQuantity = '1',
  }) : super(
          OrderTicketState(
            symbol: symbol,
            side: side,
            quantityText: initialQuantity,
            quantityTouched: false,
            quote: feed.quoteOf(symbol),
            availableBalance: accountRepository.current.balance,
            quantityHeld: accountRepository.current.quantityHeld(symbol),
            status: TicketStatus.editing,
          ),
        ) {
    on<TicketSymbolChanged>(_onSymbolChanged);
    on<TicketSideChanged>(_onSideChanged);
    on<TicketQuantityChanged>(_onQuantityChanged);
    on<TicketSubmitted>(_onSubmitted);
    on<TicketQuoteUpdated>(_onQuoteUpdated);
    on<TicketAccountUpdated>(_onAccountUpdated);

    _accountSubscription = accountRepository.changes.listen((account) => add(TicketAccountUpdated(account)));
    _watchSymbol(symbol);
  }

  void _watchSymbol(String symbol) {
    _quoteSubscription?.cancel();
    _quoteSubscription = feed.watch(symbol).listen((quote) => add(TicketQuoteUpdated(quote)));
  }

  void _onSymbolChanged(TicketSymbolChanged event, Emitter<OrderTicketState> emit) {
    if (event.symbol == state.symbol || !feed.contains(event.symbol)) return;

    _watchSymbol(event.symbol);

    emit(state.copyWith(
      symbol: event.symbol,
      quote: feed.quoteOf(event.symbol),
      quantityHeld: accountRepository.current.quantityHeld(event.symbol),
      clearSubmitError: true,
    ));
  }

  void _onSideChanged(TicketSideChanged event, Emitter<OrderTicketState> emit) {
    emit(state.copyWith(side: event.side, clearSubmitError: true));
  }

  void _onQuantityChanged(TicketQuantityChanged event, Emitter<OrderTicketState> emit) {
    emit(state.copyWith(quantityText: event.text, quantityTouched: true, clearSubmitError: true));
  }

  void _onQuoteUpdated(TicketQuoteUpdated event, Emitter<OrderTicketState> emit) {
    // Ignore a late tick from the previously selected symbol.
    if (event.quote.symbol != state.symbol) return;
    emit(state.copyWith(quote: event.quote));
  }

  void _onAccountUpdated(TicketAccountUpdated event, Emitter<OrderTicketState> emit) {
    emit(state.copyWith(
      availableBalance: event.account.balance,
      quantityHeld: event.account.quantityHeld(state.symbol),
    ));
  }

  Future<void> _onSubmitted(TicketSubmitted event, Emitter<OrderTicketState> emit) async {
    // Guards against double taps: the status flips before the first await.
    if (state.status != TicketStatus.editing) return;

    if (!state.canSubmit) {
      emit(state.copyWith(quantityTouched: true));
      return;
    }

    final int quantity = state.quantityInput.quantity!;
    emit(state.copyWith(status: TicketStatus.submitting, clearSubmitError: true));

    try {
      final OrderRecord order = await placeMarketOrder(symbol: state.symbol, side: state.side, quantity: quantity);
      emit(state.copyWith(status: TicketStatus.success, placedOrder: order));
    } on OrderException catch (error) {
      emit(state.copyWith(status: TicketStatus.editing, submitError: error.message));
    } catch (_) {
      emit(state.copyWith(status: TicketStatus.editing, submitError: 'Could not place the order. Please try again.'));
    }
  }

  @override
  Future<void> close() async {
    await _quoteSubscription?.cancel();
    await _accountSubscription?.cancel();
    return super.close();
  }
}

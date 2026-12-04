import '../../../core/account/domain/entities/order_record.dart';
import '../../../core/di/app_dependencies.dart';
import '../domain/usecases/place_market_order.dart';
import 'order_ticket_bloc/order_ticket_bloc.dart';

class OrderTicketInjection {
  static OrderTicketBloc create({required String symbol, required OrderSide side}) {
    final placeMarketOrder = PlaceMarketOrder(
      accountRepository: AppDependencies.accountRepository,
      quoteSource: AppDependencies.marketFeed,
    );

    return OrderTicketBloc(
      feed: AppDependencies.marketFeed,
      accountRepository: AppDependencies.accountRepository,
      placeMarketOrder: placeMarketOrder,
      symbol: symbol,
      side: side,
    );
  }
}

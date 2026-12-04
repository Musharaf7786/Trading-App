import '../../../core/di/app_dependencies.dart';
import 'holdings_bloc/holdings_bloc.dart';

class HoldingsInjection {
  static HoldingsBloc create() {
    return HoldingsBloc(
      accountRepository: AppDependencies.accountRepository,
      feed: AppDependencies.marketFeed,
    );
  }
}

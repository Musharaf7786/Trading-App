import 'package:shared_preferences/shared_preferences.dart';

import '../account/data/account_local_datasource.dart';
import '../account/data/account_repository_impl.dart';
import '../account/domain/account_repository.dart';
import '../market/market_feed.dart';

/// App-wide singletons, created once in `main()` before `runApp`.
///
/// Everything that must be shared — the market feed and the account — is
/// created here exactly once, so all screens see the same data.
class AppDependencies {
  AppDependencies._();

  static late final SharedPreferences preferences;
  static late final AccountRepository accountRepository;
  static final MarketFeed marketFeed = MarketFeed.instance;

  static bool _initialized = false;

  static Future<void> init() async {
    if (_initialized) return;

    preferences = await SharedPreferences.getInstance();

    accountRepository = AccountRepositoryImpl(AccountLocalDataSource(preferences));
    await accountRepository.load();

    marketFeed.start();

    _initialized = true;
  }
}

import 'dart:async';

import 'package:flutter/material.dart';

import '../../../../core/account/domain/entities/account_snapshot.dart';
import '../../../../core/common_custom_widgets/custom_dialog.dart';
import '../../../../core/di/app_dependencies.dart';
import '../../../../core/market/stock_catalog.dart';
import '../../../../core/market/stock_quote.dart';
import '../../../../core/market/widgets/live_quote.dart';
import '../../../../core/utils/money.dart';
import '../../../../services/google_services.dart';
import '../../../auth_selection/presentation/auth_selection_view/auth_selection_view.dart';
import '../../../holdings/domain/usecases/build_portfolio.dart';
import '../../../holdings/presentation/holdings_view/holdings_screen.dart';
import '../../../live_market/presentation/live_market_view/live_market_screen.dart';
import '../../../order_ticket/presentation/order_ticket_view/order_ticket_screen.dart';
import '../../../orders_history/presentation/order_history_screen.dart';
import '../../../watch_list/presentation/watchlist_view/watchlist_screen.dart';

class DashboardScreen extends StatelessWidget {
  // Optional overrides. When null, the dashboard navigates by itself.
  final VoidCallback? onWatchlistTap;
  final VoidCallback? onHoldingsTap;
  final VoidCallback? onLiveMarketTap;
  final VoidCallback? onBuySellTap;
  final VoidCallback? onLogoutTap;

  const DashboardScreen({super.key, this.onWatchlistTap, this.onHoldingsTap, this.onLiveMarketTap, this.onBuySellTap, this.onLogoutTap});

  static const Color background = Color(0xFF101820);
  static const Color cardBackground = Color(0xFF1B2733);
  static const Color primary = Color(0xFF00C087);
  static const Color positive = Color(0xFF00C087);
  static const Color negative = Color(0xFFFF5252);
  static const Color textPrimary = Color(0xFFFFFFFF);
  static const Color textSecondary = Color(0xFF9EABB8);

  void _push(BuildContext context, Widget screen) {
    Navigator.push(context, MaterialPageRoute<void>(builder: (_) => screen));
  }

  void _openWatchlist(BuildContext context) {
    if (onWatchlistTap != null) return onWatchlistTap!();
    _push(context, const WatchlistScreen());
  }

  void _openHoldings(BuildContext context) {
    if (onHoldingsTap != null) return onHoldingsTap!();
    _push(context, const HoldingsScreen());
  }

  void _openLiveMarket(BuildContext context) {
    if (onLiveMarketTap != null) return onLiveMarketTap!();
    _push(context, const LiveMarketScreen());
  }

  void _openBuySell(BuildContext context) {
    if (onBuySellTap != null) return onBuySellTap!();
    OrderTicketScreen.open(context);
  }

  void _logout(BuildContext context) {
    if (onLogoutTap != null) {
      onLogoutTap!();
      return;
    }

    CustomDialog.show(
      context: context,
      icon: Icons.logout_rounded,
      title: 'Logout',
      message: 'Are you sure you want to logout?',
      primaryButtonText: 'Logout',
      secondaryButtonText: 'Cancel',
      onPrimaryTap: () async {
        final navigator = Navigator.of(context);
        try {
          await GoogleSignInServices.signOut();
        } catch (error) {
          debugPrint('Logout error: $error');
        }
        navigator.pushAndRemoveUntil(
          MaterialPageRoute<void>(builder: (_) => const AuthSelectionView()),
          (route) => false,
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: background,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildHeader(context),

              const SizedBox(height: 25),

              GestureDetector(onTap: () => _openHoldings(context), child: const _LivePortfolioCard()),

              const SizedBox(height: 25),

              _buildSectionTitle('Market Overview'),

              const SizedBox(height: 12),

              GestureDetector(onTap: () => _openLiveMarket(context), child: const _MarketMovers()),

              const SizedBox(height: 25),

              _buildSectionTitle('Explore Features'),

              const SizedBox(height: 12),

              _buildFeatureGrid(context),

              const SizedBox(height: 25),

              _buildSectionTitle('Popular Stocks'),

              const SizedBox(height: 12),

              _buildPopularStocks(context),

              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  // HEADER

  Widget _buildHeader(BuildContext context) {
    return Row(
      children: [
        const Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Welcome back,', style: TextStyle(color: textSecondary, fontSize: 14)),
              SizedBox(height: 5),
              Text(
                'Trader 👋',
                style: TextStyle(color: textPrimary, fontSize: 23, fontWeight: FontWeight.bold),
              ),
            ],
          ),
        ),

        _headerButton(icon: Icons.receipt_long_rounded, tooltip: 'Order history', onTap: () => _push(context, const OrderHistoryScreen())),

        const SizedBox(width: 10),

        _headerButton(icon: Icons.meeting_room_rounded, tooltip: 'Logout', onTap: () => _logout(context)),
      ],
    );
  }

  Widget _headerButton({required IconData icon, required String tooltip, required VoidCallback onTap}) {
    return Tooltip(
      message: tooltip,
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          height: 42,
          width: 42,
          decoration: BoxDecoration(color: primary.withValues(alpha: 0.15), borderRadius: BorderRadius.circular(14)),
          child: Icon(icon, color: primary),
        ),
      ),
    );
  }

  // FEATURE GRID

  Widget _buildFeatureGrid(BuildContext context) {
    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisSpacing: 12,
      mainAxisSpacing: 12,
      childAspectRatio: 1.65,
      children: [
        _featureCard('Watchlist', 'Track your favourite stocks', Icons.star_outline_rounded, Colors.amber, () => _openWatchlist(context)),

        _featureCard('Holdings', 'View your investments', Icons.account_balance_wallet_outlined, primary, () => _openHoldings(context)),

        _featureCard('Live Market', 'Track real-time prices', Icons.show_chart_rounded, Colors.blueAccent, () => _openLiveMarket(context)),

        _featureCard('Buy / Sell', 'Place your orders', Icons.swap_horiz_rounded, Colors.orangeAccent, () => _openBuySell(context)),
      ],
    );
  }

  Widget _featureCard(String title, String subtitle, IconData icon, Color color, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(color: cardBackground, borderRadius: BorderRadius.circular(18)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: color, size: 25),

            const SizedBox(height: 10),

            Text(
              title,
              style: const TextStyle(color: textPrimary, fontSize: 14, fontWeight: FontWeight.bold),
            ),

            const SizedBox(height: 4),

            Text(
              subtitle,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(color: textSecondary, fontSize: 10),
            ),
          ],
        ),
      ),
    );
  }

  // POPULAR STOCKS (live from the shared feed)

  Widget _buildPopularStocks(BuildContext context) {
    const List<String> symbols = ['RELIANCE', 'TCS', 'INFY'];

    return Container(
      decoration: BoxDecoration(color: cardBackground, borderRadius: BorderRadius.circular(18)),
      child: Column(
        children: symbols.map((symbol) {
          return InkWell(
            borderRadius: BorderRadius.circular(18),
            onTap: () => OrderTicketScreen.open(context, symbol: symbol),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 12),
              child: Row(
                children: [
                  Container(
                    height: 38,
                    width: 38,
                    decoration: BoxDecoration(color: background, borderRadius: BorderRadius.circular(12)),
                    child: const Icon(Icons.show_chart_rounded, color: primary),
                  ),

                  const SizedBox(width: 12),

                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          symbol,
                          style: const TextStyle(color: textPrimary, fontWeight: FontWeight.w600),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          StockCatalog.companyName(symbol),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(color: textSecondary, fontSize: 11),
                        ),
                      ],
                    ),
                  ),

                  LiveQuoteColumn(symbol: symbol),
                ],
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  // SECTION TITLE

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(color: textPrimary, fontSize: 17, fontWeight: FontWeight.bold),
    );
  }
}

// PORTFOLIO CARD — live value of holdings + wallet balance

class _LivePortfolioCard extends StatefulWidget {
  const _LivePortfolioCard();

  @override
  State<_LivePortfolioCard> createState() => _LivePortfolioCardState();
}

class _LivePortfolioCardState extends State<_LivePortfolioCard> {
  static const BuildPortfolio _buildPortfolio = BuildPortfolio();

  late AccountSnapshot _account;
  late Map<String, StockQuote> _quotes;

  StreamSubscription<AccountSnapshot>? _accountSubscription;
  StreamSubscription<Map<String, StockQuote>>? _quotesSubscription;

  @override
  void initState() {
    super.initState();

    final accountRepository = AppDependencies.accountRepository;
    final feed = AppDependencies.marketFeed;

    _account = accountRepository.current;
    _quotes = feed.currentQuotes;

    _accountSubscription = accountRepository.changes.listen((account) => setState(() => _account = account));
    _quotesSubscription = feed.snapshots.listen((quotes) {
      // Only the holdings value depends on prices; skip work when empty.
      if (_account.holdings.isEmpty) return;
      setState(() => _quotes = quotes);
    });
  }

  @override
  void dispose() {
    _accountSubscription?.cancel();
    _quotesSubscription?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final summary = _buildPortfolio(holdings: _account.holdings, quotes: _quotes).summary;
    final Money pnl = summary.totalProfitLoss;
    final bool isUp = !pnl.isNegative;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(colors: [Color(0xFF087F60), Color(0xFF064B43)], begin: Alignment.topLeft, end: Alignment.bottomRight),
        borderRadius: BorderRadius.circular(22),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Total Portfolio Value', style: TextStyle(color: Colors.white70, fontSize: 14)),

          const SizedBox(height: 10),

          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              summary.currentValue.format(),
              style: const TextStyle(
                color: Colors.white,
                fontSize: 30,
                fontWeight: FontWeight.bold,
                fontFeatures: [FontFeature.tabularFigures()],
              ),
            ),
          ),

          const SizedBox(height: 20),

          Row(
            children: [
              Expanded(child: _portfolioInfo('Invested Amount', summary.totalInvested.format())),
              Expanded(child: _portfolioInfo('Total Returns', pnl.format(showSign: true), alignEnd: true)),
            ],
          ),

          const SizedBox(height: 18),

          Container(height: 1, color: Colors.white24),

          const SizedBox(height: 14),

          Row(
            children: [
              Icon(isUp ? Icons.trending_up_rounded : Icons.trending_down_rounded, color: Colors.white, size: 18),
              const SizedBox(width: 7),
              Text(
                formatPercent(summary.totalProfitLossPercent),
                style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
              ),
              const SizedBox(width: 5),
              const Text('Overall Returns', style: TextStyle(color: Colors.white70, fontSize: 12)),
              const Spacer(),
              const Icon(Icons.account_balance_wallet_outlined, color: Colors.white70, size: 15),
              const SizedBox(width: 5),
              Text(
                _account.balance.format(),
                style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w600),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _portfolioInfo(String title, String value, {bool alignEnd = false}) {
    return Column(
      crossAxisAlignment: alignEnd ? CrossAxisAlignment.end : CrossAxisAlignment.start,
      children: [
        Text(title, style: const TextStyle(color: Colors.white70, fontSize: 12)),
        const SizedBox(height: 5),
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            value,
            style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w600),
          ),
        ),
      ],
    );
  }
}

// MARKET OVERVIEW — top gainer and top loser, from the shared feed

class _MarketMovers extends StatelessWidget {
  const _MarketMovers();

  @override
  Widget build(BuildContext context) {
    final feed = AppDependencies.marketFeed;

    return StreamBuilder<Map<String, StockQuote>>(
      stream: feed.snapshots,
      initialData: feed.currentQuotes,
      builder: (context, snapshot) {
        final List<StockQuote> quotes = (snapshot.data ?? feed.currentQuotes).values.toList()
          ..sort((a, b) => b.changePercent.compareTo(a.changePercent));

        if (quotes.isEmpty) return const SizedBox.shrink();

        return Row(
          children: [
            Expanded(child: _marketCard('Top Gainer', quotes.first)),
            const SizedBox(width: 12),
            Expanded(child: _marketCard('Top Loser', quotes.last)),
          ],
        );
      },
    );
  }

  Widget _marketCard(String title, StockQuote quote) {
    final Color color = quote.isPositive ? DashboardScreen.positive : DashboardScreen.negative;

    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(color: DashboardScreen.cardBackground, borderRadius: BorderRadius.circular(18)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('$title · ${quote.symbol}', maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: DashboardScreen.textSecondary, fontSize: 13)),

          const SizedBox(height: 12),

          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              quote.ltp.format(),
              style: const TextStyle(color: DashboardScreen.textPrimary, fontSize: 19, fontWeight: FontWeight.bold),
            ),
          ),

          const SizedBox(height: 8),

          Text(
            '${quote.change.format(showSign: true, withSymbol: false)} (${formatPercent(quote.changePercent)})',
            style: TextStyle(color: color, fontSize: 11, fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }
}

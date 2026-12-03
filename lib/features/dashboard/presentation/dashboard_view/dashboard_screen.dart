import 'package:flutter/material.dart';

class DashboardScreen extends StatelessWidget {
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

  void _handleTap(BuildContext context, VoidCallback? callback) {
    if (callback != null) {
      callback();
    } else {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('This feature is coming soon!'), duration: Duration(seconds: 1)));
    }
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

              _buildPortfolioCard(),

              const SizedBox(height: 25),

              _buildSectionTitle('Market Overview'),

              const SizedBox(height: 12),

              _buildMarketOverview(),

              const SizedBox(height: 25),

              _buildSectionTitle('Explore Features'),

              const SizedBox(height: 12),

              _buildFeatureGrid(context),

              const SizedBox(height: 25),

              _buildSectionTitle('Popular Stocks'),

              const SizedBox(height: 12),

              _buildPopularStocks(),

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
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Welcome back,', style: TextStyle(color: textSecondary, fontSize: 14)),
              const SizedBox(height: 5),
              const Text(
                'Trader 👋',
                style: TextStyle(color: textPrimary, fontSize: 23, fontWeight: FontWeight.bold),
              ),
            ],
          ),
        ),

        GestureDetector(
          onTap: () => _handleTap(context, onLogoutTap),
          child: Container(
            height: 42,
            width: 42,
            decoration: BoxDecoration(color: primary.withOpacity(0.15), borderRadius: BorderRadius.circular(14)),
            child: const Icon(Icons.meeting_room_rounded, color: primary),
          ),
        ),
      ],
    );
  }

  // PORTFOLIO CARD

  Widget _buildPortfolioCard() {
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

          const Text(
            '₹0.00',
            style: TextStyle(color: Colors.white, fontSize: 30, fontWeight: FontWeight.bold),
          ),

          const SizedBox(height: 20),

          Row(children: [_portfolioInfo('Invested Amount', '₹0.00'), const Spacer(), _portfolioInfo('Total Returns', '₹0.00')]),

          const SizedBox(height: 18),

          Container(height: 1, color: Colors.white24),

          const SizedBox(height: 14),

          const Row(
            children: [
              Icon(Icons.trending_up_rounded, color: Colors.white, size: 18),
              SizedBox(width: 7),
              Text(
                '0.00%',
                style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
              ),
              SizedBox(width: 5),
              Text('Overall Returns', style: TextStyle(color: Colors.white70, fontSize: 12)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _portfolioInfo(String title, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: const TextStyle(color: Colors.white70, fontSize: 12)),
        const SizedBox(height: 5),
        Text(
          value,
          style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w600),
        ),
      ],
    );
  }

  // MARKET OVERVIEW

  Widget _buildMarketOverview() {
    return Row(
      children: [
        Expanded(child: _marketCard('NIFTY 50', '26,250.30', '+125.40', '+0.48%', true)),

        const SizedBox(width: 12),

        Expanded(child: _marketCard('SENSEX', '85,720.45', '-85.20', '-0.10%', false)),
      ],
    );
  }

  Widget _marketCard(String title, String value, String change, String percentage, bool isPositive) {
    final color = isPositive ? positive : negative;

    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(color: cardBackground, borderRadius: BorderRadius.circular(18)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: const TextStyle(color: textSecondary, fontSize: 13)),

          const SizedBox(height: 12),

          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              value,
              style: const TextStyle(color: textPrimary, fontSize: 19, fontWeight: FontWeight.bold),
            ),
          ),

          const SizedBox(height: 8),

          Text(
            '$change ($percentage)',
            style: TextStyle(color: color, fontSize: 11, fontWeight: FontWeight.w600),
          ),
        ],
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
        _featureCard(context, 'Watchlist', 'Track your favourite stocks', Icons.star_outline_rounded, Colors.amber, onWatchlistTap),

        _featureCard(context, 'Holdings', 'View your investments', Icons.account_balance_wallet_outlined, primary, onHoldingsTap),

        _featureCard(context, 'Live Market', 'Track real-time prices', Icons.show_chart_rounded, Colors.blueAccent, onLiveMarketTap),

        _featureCard(context, 'Buy / Sell', 'Place your orders', Icons.swap_horiz_rounded, Colors.orangeAccent, onBuySellTap),
      ],
    );
  }

  Widget _featureCard(BuildContext context, String title, String subtitle, IconData icon, Color color, VoidCallback? callback) {
    return GestureDetector(
      onTap: () => _handleTap(context, callback),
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

  // POPULAR STOCKS

  Widget _buildPopularStocks() {
    final stocks = [
      {'symbol': 'RELIANCE', 'price': '₹1,540.00', 'change': '+1.25%', 'positive': true},
      {'symbol': 'TCS', 'price': '₹3,250.00', 'change': '+0.85%', 'positive': true},
      {'symbol': 'INFY', 'price': '₹1,480.00', 'change': '-0.45%', 'positive': false},
    ];

    return Container(
      decoration: BoxDecoration(color: cardBackground, borderRadius: BorderRadius.circular(18)),
      child: Column(
        children: stocks.map((stock) {
          final isPositive = stock['positive'] as bool;

          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 14),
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
                  child: Text(
                    stock['symbol'] as String,
                    style: const TextStyle(color: textPrimary, fontWeight: FontWeight.w600),
                  ),
                ),

                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      stock['price'] as String,
                      style: const TextStyle(color: textPrimary, fontWeight: FontWeight.w600),
                    ),

                    const SizedBox(height: 4),

                    Text(stock['change'] as String, style: TextStyle(color: isPositive ? positive : negative, fontSize: 12)),
                  ],
                ),
              ],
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

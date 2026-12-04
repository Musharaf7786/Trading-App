import 'package:flutter/material.dart';

import '../../../../core/account/domain/entities/order_record.dart';
import '../../../../core/market/market_feed.dart';
import '../../../../core/market/stock_quote.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../order_ticket/presentation/order_ticket_view/order_ticket_screen.dart';
import 'widgets/feed_speed_sheet.dart';
import 'widgets/live_market_row.dart';

/// Market overview of all 10 stocks, updating live.
///
/// Nothing here holds price state: the list is built once and each row's
/// price cell listens to its own symbol on the shared [MarketFeed]. Because
/// the feed keeps running while this screen is closed, prices are current the
/// moment the user comes back.
class LiveMarketScreen extends StatelessWidget {
  final MarketFeed? feed;

  const LiveMarketScreen({super.key, this.feed});

  @override
  Widget build(BuildContext context) {
    final MarketFeed marketFeed = feed ?? MarketFeed.instance;
    final stocks = marketFeed.stocks;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        iconTheme: const IconThemeData(color: AppColors.textPrimary),
        title: const Text(
          'Live Market',
          style: TextStyle(color: AppColors.textPrimary, fontSize: 21, fontWeight: FontWeight.bold),
        ),
        actions: [
          IconButton(
            tooltip: 'Feed speed',
            onPressed: () => FeedSpeedSheet.show(context, marketFeed),
            icon: const Icon(Icons.speed_rounded, color: AppColors.textPrimary),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: Column(
        children: [
          _FeedStatusBar(feed: marketFeed),
          _MarketBreadth(feed: marketFeed),
          const Padding(
            padding: EdgeInsets.fromLTRB(16, 14, 16, 6),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    'STOCK',
                    style: TextStyle(color: AppColors.textSecondary, fontSize: 11, fontWeight: FontWeight.w600),
                  ),
                ),
                Text(
                  'LTP / CHANGE',
                  style: TextStyle(color: AppColors.textSecondary, fontSize: 11, fontWeight: FontWeight.w600),
                ),
              ],
            ),
          ),
          Expanded(
            child: ListView.builder(
              key: const PageStorageKey('live_market_list'),
              itemCount: stocks.length,
              itemBuilder: (context, index) {
                final stock = stocks[index];
                return LiveMarketRow(
                  key: ValueKey(stock.symbol),
                  stock: stock,
                  onTap: () => OrderTicketScreen.open(context, symbol: stock.symbol, side: OrderSide.buy),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

/// "● LIVE · 20 ticks/s" — lets you see the configured and actual tick rate.
class _FeedStatusBar extends StatelessWidget {
  final MarketFeed feed;

  const _FeedStatusBar({required this.feed});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 4, 16, 0),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(color: AppColors.cardBackground, borderRadius: BorderRadius.circular(12)),
      child: Row(
        children: [
          Container(
            width: 8,
            height: 8,
            decoration: const BoxDecoration(color: AppColors.positive, shape: BoxShape.circle),
          ),
          const SizedBox(width: 8),
          const Text(
            'LIVE',
            style: TextStyle(color: AppColors.positive, fontSize: 12, fontWeight: FontWeight.w700, letterSpacing: 1),
          ),
          const Spacer(),
          ValueListenableBuilder<double>(
            valueListenable: feed.tickRate,
            builder: (context, rate, _) => Text(
              '${rate.toStringAsFixed(rate == rate.roundToDouble() ? 0 : 1)}/s per stock',
              style: const TextStyle(color: AppColors.textSecondary, fontSize: 12),
            ),
          ),
          const SizedBox(width: 12),
          ValueListenableBuilder<int>(
            valueListenable: feed.measuredTicksPerSecond,
            builder: (context, measured, _) => Text(
              '$measured ticks/s',
              style: const TextStyle(
                color: AppColors.textPrimary,
                fontSize: 12,
                fontWeight: FontWeight.w600,
                fontFeatures: [FontFeature.tabularFigures()],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Advances vs declines, from the conflated whole-market snapshot stream.
class _MarketBreadth extends StatelessWidget {
  final MarketFeed feed;

  const _MarketBreadth({required this.feed});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<Map<String, StockQuote>>(
      stream: feed.snapshots,
      initialData: feed.currentQuotes,
      builder: (context, snapshot) {
        final quotes = snapshot.data ?? feed.currentQuotes;
        final int advances = quotes.values.where((q) => q.change.paise > 0).length;
        final int declines = quotes.values.where((q) => q.change.paise < 0).length;
        final int unchanged = quotes.length - advances - declines;
        final int total = quotes.isEmpty ? 1 : quotes.length;

        return Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Text('▲ $advances advancing', style: const TextStyle(color: AppColors.positive, fontSize: 12)),
                  const Spacer(),
                  if (unchanged > 0)
                    Text('$unchanged unchanged   ', style: const TextStyle(color: AppColors.textSecondary, fontSize: 12)),
                  Text('$declines declining ▼', style: const TextStyle(color: AppColors.negative, fontSize: 12)),
                ],
              ),
              const SizedBox(height: 6),
              ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: SizedBox(
                  height: 6,
                  child: Row(
                    children: [
                      if (advances > 0) Expanded(flex: advances, child: Container(color: AppColors.positive)),
                      if (unchanged > 0) Expanded(flex: unchanged, child: Container(color: AppColors.textSecondary)),
                      if (declines > 0) Expanded(flex: declines, child: Container(color: AppColors.negative)),
                      if (advances + declines + unchanged == 0) Expanded(flex: total, child: Container(color: AppColors.divider)),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

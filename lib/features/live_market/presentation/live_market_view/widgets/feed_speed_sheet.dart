import 'package:flutter/material.dart';

import '../../../../../core/market/market_feed.dart';
import '../../../../../core/theme/app_colors.dart';

/// Debug setting: choose how fast the mock feed ticks.
class FeedSpeedSheet extends StatelessWidget {
  final MarketFeed feed;

  const FeedSpeedSheet({super.key, required this.feed});

  static Future<void> show(BuildContext context, MarketFeed feed) {
    return showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (_) => FeedSpeedSheet(feed: feed),
    );
  }

  String _label(double rate) {
    final String perStock = rate == rate.roundToDouble() ? rate.toStringAsFixed(0) : rate.toStringAsFixed(1);
    final int total = (rate * feed.stocks.length).round();
    return '$perStock / sec per stock  ·  ~$total / sec overall';
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
      decoration: const BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: SafeArea(
        top: false,
        child: ValueListenableBuilder<double>(
          valueListenable: feed.tickRate,
          builder: (context, current, _) {
            return Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(color: AppColors.textSecondary, borderRadius: BorderRadius.circular(10)),
                  ),
                ),
                const SizedBox(height: 18),
                const Text(
                  'Feed speed (debug)',
                  style: TextStyle(color: AppColors.textPrimary, fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 6),
                const Text(
                  'Ticks per second for each stock. 5 and above is the stress level.',
                  style: TextStyle(color: AppColors.textSecondary, fontSize: 12),
                ),
                const SizedBox(height: 12),
                for (final rate in MarketFeedConfig.tickRatePresets)
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    onTap: () {
                      feed.setTickRate(rate);
                      Navigator.pop(context);
                    },
                    leading: Icon(
                      current == rate ? Icons.radio_button_checked : Icons.radio_button_off,
                      color: current == rate ? AppColors.primary : AppColors.textSecondary,
                    ),
                    title: Text(_label(rate), style: const TextStyle(color: AppColors.textPrimary, fontSize: 14)),
                    trailing: rate >= 5
                        ? const Text('STRESS', style: TextStyle(color: Colors.orangeAccent, fontSize: 11, fontWeight: FontWeight.w700))
                        : null,
                  ),
              ],
            );
          },
        ),
      ),
    );
  }
}

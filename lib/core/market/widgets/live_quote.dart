import 'package:flutter/material.dart';

import '../../theme/app_colors.dart';
import '../../utils/money.dart';
import '../market_feed.dart';
import '../stock_quote.dart';
import 'price_flash.dart';

/// Rebuilds [builder] whenever the price of [symbol] changes — and only then.
///
/// Because it subscribes to a single symbol, a tick on RELIANCE never
/// rebuilds a TCS row. When the widget is removed (e.g. a stock is removed
/// from a watchlist) its subscription is dropped automatically.
class LiveQuoteBuilder extends StatelessWidget {
  final String symbol;
  final Widget Function(BuildContext context, StockQuote quote) builder;
  final MarketFeed? feed;

  const LiveQuoteBuilder({
    super.key,
    required this.symbol,
    required this.builder,
    this.feed,
  });

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<StockQuote>(
      valueListenable: (feed ?? MarketFeed.instance).listenable(symbol),
      builder: (context, quote, _) => builder(context, quote),
    );
  }
}

/// Right-aligned "LTP / change (change %)" block with the up/down flash.
/// Shared by the Watchlist, Live Market and Dashboard rows.
class LiveQuoteColumn extends StatelessWidget {
  final String symbol;
  final double priceFontSize;

  const LiveQuoteColumn({
    super.key,
    required this.symbol,
    this.priceFontSize = 14,
  });

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: LiveQuoteBuilder(
        symbol: symbol,
        builder: (context, quote) {
          final Color changeColor = quote.isPositive ? AppColors.positive : AppColors.negative;

          return Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              PriceFlash(
                price: quote.ltp,
                child: Text(
                  quote.ltp.format(),
                  style: TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: priceFontSize,
                    fontWeight: FontWeight.w600,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ),
              const SizedBox(height: 4),
              Padding(
                padding: const EdgeInsets.only(right: 6),
                child: Text(
                  '${quote.change.format(showSign: true, withSymbol: false)} '
                  '(${formatPercent(quote.changePercent)})',
                  style: TextStyle(
                    color: changeColor,
                    fontSize: 11,
                    fontWeight: FontWeight.w500,
                    fontFeatures: const [FontFeature.tabularFigures()],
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

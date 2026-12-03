class StockQuote {
  final String symbol;
  final double lastPrice;
  final double previousClose;

  const StockQuote({
    required this.symbol,
    required this.lastPrice,
    required this.previousClose,
  });

  double get change => lastPrice - previousClose;

  double get changePercentage {
    if (previousClose == 0) return 0;

    return (change / previousClose) * 100;
  }

  bool get isPositive => change >= 0;
}
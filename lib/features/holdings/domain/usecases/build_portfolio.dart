import '../../../../core/account/domain/entities/holding.dart';
import '../../../../core/market/stock_catalog.dart';
import '../../../../core/market/stock_quote.dart';
import '../entities/holding_position.dart';
import '../entities/holdings_sort_type.dart';
import '../entities/portfolio_summary.dart';

class PortfolioView {
  final List<HoldingPosition> positions;
  final PortfolioSummary summary;

  const PortfolioView({required this.positions, required this.summary});
}

/// Values the stored holdings at the given prices, sorts them and totals them.
/// Pure function: same inputs → same output, easy to unit test.
class BuildPortfolio {
  const BuildPortfolio();

  PortfolioView call({
    required List<Holding> holdings,
    required Map<String, StockQuote> quotes,
    HoldingsSortType sortType = HoldingsSortType.profitLoss,
  }) {
    final List<HoldingPosition> positions = [
      for (final holding in holdings)
        if (holding.quantity > 0)
          HoldingPosition(
            symbol: holding.symbol,
            companyName: StockCatalog.companyName(holding.symbol),
            quantity: holding.quantity,
            invested: holding.totalCost,
            // Fall back to cost if a quote is somehow missing (never for the 10 stocks).
            ltp: quotes[holding.symbol]?.ltp ?? holding.averageCost,
          ),
    ];

    sort(positions, sortType);

    return PortfolioView(positions: List.unmodifiable(positions), summary: PortfolioSummary.fromPositions(positions));
  }

  /// Sorts in place. Ties are broken by symbol so rows never flicker between
  /// equal values.
  static void sort(List<HoldingPosition> positions, HoldingsSortType sortType) {
    int bySymbol(HoldingPosition a, HoldingPosition b) => a.symbol.compareTo(b.symbol);

    switch (sortType) {
      case HoldingsSortType.profitLoss:
        positions.sort((a, b) {
          final int result = b.profitLoss.compareTo(a.profitLoss);
          return result != 0 ? result : bySymbol(a, b);
        });
      case HoldingsSortType.symbol:
        positions.sort(bySymbol);
      case HoldingsSortType.currentValue:
        positions.sort((a, b) {
          final int result = b.currentValue.compareTo(a.currentValue);
          return result != 0 ? result : bySymbol(a, b);
        });
    }
  }
}

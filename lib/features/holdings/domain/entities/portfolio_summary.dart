import 'package:flutter/foundation.dart';

import '../../../../core/utils/money.dart';
import 'holding_position.dart';

/// Totals across all holdings. Always computed from the same list of
/// positions that the rows show, so the header equals the sum of the rows.
@immutable
class PortfolioSummary {
  final Money totalInvested;
  final Money currentValue;

  const PortfolioSummary({required this.totalInvested, required this.currentValue});

  static const PortfolioSummary empty = PortfolioSummary(totalInvested: Money.zero, currentValue: Money.zero);

  factory PortfolioSummary.fromPositions(List<HoldingPosition> positions) {
    Money invested = Money.zero;
    Money current = Money.zero;

    for (final position in positions) {
      invested += position.invested;
      current += position.currentValue;
    }

    return PortfolioSummary(totalInvested: invested, currentValue: current);
  }

  Money get totalProfitLoss => currentValue - totalInvested;

  double get totalProfitLossPercent => totalProfitLoss.percentOf(totalInvested);

  @override
  bool operator ==(Object other) =>
      other is PortfolioSummary && other.totalInvested == totalInvested && other.currentValue == currentValue;

  @override
  int get hashCode => Object.hash(totalInvested, currentValue);
}

import 'package:flutter/material.dart';

import '../../../../../core/theme/app_colors.dart';
import '../../../../../core/utils/money.dart';
import '../../../domain/entities/portfolio_summary.dart';

class PortfolioSummaryCard extends StatelessWidget {
  final PortfolioSummary summary;

  const PortfolioSummaryCard({
    super.key,
    required this.summary,
  });

  @override
  Widget build(BuildContext context) {
    final bool isProfit = !summary.totalProfitLoss.isNegative;
    final Color pnlColor = isProfit ? AppColors.positive : AppColors.negative;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Portfolio Overview', style: TextStyle(color: Colors.white70, fontSize: 15)),
          const SizedBox(height: 20),
          const Text('Total P&L', style: TextStyle(color: Colors.white60, fontSize: 13)),
          const SizedBox(height: 6),
          Text(
            summary.totalProfitLoss.format(showSign: true),
            style: TextStyle(
              color: pnlColor,
              fontSize: 28,
              fontWeight: FontWeight.bold,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
          const SizedBox(height: 5),
          Text(
            formatPercent(summary.totalProfitLossPercent),
            style: TextStyle(color: pnlColor, fontSize: 14),
          ),
          const SizedBox(height: 22),
          Row(
            children: [
              Expanded(child: _buildAmount('Total Invested', summary.totalInvested)),
              Expanded(child: _buildAmount('Current Value', summary.currentValue)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildAmount(String title, Money amount) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: const TextStyle(color: Colors.white60, fontSize: 12)),
        const SizedBox(height: 7),
        Text(
          amount.format(),
          style: const TextStyle(
            color: Colors.white,
            fontSize: 16,
            fontWeight: FontWeight.w600,
            fontFeatures: [FontFeature.tabularFigures()],
          ),
        ),
      ],
    );
  }
}

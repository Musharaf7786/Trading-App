import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../core/theme/app_colors.dart';
import '../../../../../core/utils/money.dart';
import '../../../domain/entities/holding_position.dart';
import '../../holdings_bloc/holdings_bloc.dart';
import '../../holdings_bloc/holdings_state.dart';

/// One holding row. It selects ONLY its own position from the bloc, so a
/// price change on another stock does not rebuild this row.
class HoldingListItem extends StatelessWidget {
  final String symbol;
  final VoidCallback onTap;

  const HoldingListItem({
    super.key,
    required this.symbol,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return BlocSelector<HoldingsBloc, HoldingsState, HoldingPosition?>(
      selector: (state) => state.positionOf(symbol),
      builder: (context, position) {
        if (position == null) {
          return const SizedBox.shrink();
        }

        final bool isProfit = !position.profitLoss.isNegative;
        final Color pnlColor = isProfit ? AppColors.positive : AppColors.negative;

        return Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: Material(
            color: AppColors.cardBackground,
            borderRadius: BorderRadius.circular(14),
            child: InkWell(
              onTap: onTap,
              borderRadius: BorderRadius.circular(14),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                position.symbol,
                                style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                position.companyName,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(color: Colors.white54, fontSize: 11),
                              ),
                            ],
                          ),
                        ),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(
                              position.profitLoss.format(showSign: true),
                              style: TextStyle(
                                color: pnlColor,
                                fontSize: 15,
                                fontWeight: FontWeight.bold,
                                fontFeatures: const [FontFeature.tabularFigures()],
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              formatPercent(position.profitLossPercent),
                              style: TextStyle(color: pnlColor, fontSize: 12, fontWeight: FontWeight.w600),
                            ),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    const Divider(color: AppColors.divider, height: 1),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(child: _detail('Qty', '${position.quantity}')),
                        Expanded(child: _detail('Avg Cost', position.averageCost.format())),
                        Expanded(child: _detail('LTP', position.ltp.format())),
                        Expanded(child: _detail('Cur. Value', position.currentValue.format(), alignEnd: true)),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _detail(String title, String value, {bool alignEnd = false}) {
    return Column(
      crossAxisAlignment: alignEnd ? CrossAxisAlignment.end : CrossAxisAlignment.start,
      children: [
        Text(title, style: const TextStyle(color: Colors.white54, fontSize: 11)),
        const SizedBox(height: 5),
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            value,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 12,
              fontWeight: FontWeight.w500,
              fontFeatures: [FontFeature.tabularFigures()],
            ),
          ),
        ),
      ],
    );
  }
}

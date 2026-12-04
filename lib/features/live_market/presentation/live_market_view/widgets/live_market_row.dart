import 'package:flutter/material.dart';

import '../../../../../core/market/stock.dart';
import '../../../../../core/market/widgets/live_quote.dart';
import '../../../../../core/theme/app_colors.dart';

/// A market row. The row itself is static (built once); only the
/// [LiveQuoteColumn] inside it rebuilds on ticks for this symbol.
class LiveMarketRow extends StatelessWidget {
  final Stock stock;
  final VoidCallback onTap;

  const LiveMarketRow({super.key, required this.stock, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: const BoxDecoration(
          border: Border(bottom: BorderSide(color: AppColors.divider, width: 0.5)),
        ),
        child: Row(
          children: [
            Container(
              height: 38,
              width: 38,
              alignment: Alignment.center,
              decoration: BoxDecoration(color: AppColors.cardBackground, borderRadius: BorderRadius.circular(12)),
              child: Text(
                stock.symbol.substring(0, 1),
                style: const TextStyle(color: AppColors.primary, fontWeight: FontWeight.bold, fontSize: 16),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    stock.symbol,
                    style: const TextStyle(color: AppColors.textPrimary, fontSize: 15, fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    stock.companyName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(color: AppColors.textSecondary, fontSize: 11),
                  ),
                ],
              ),
            ),
            LiveQuoteColumn(symbol: stock.symbol, priceFontSize: 15),
          ],
        ),
      ),
    );
  }
}

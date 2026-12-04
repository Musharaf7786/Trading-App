import 'package:flutter/material.dart';

import '../../../../../core/market/stock.dart';
import '../../../../../core/market/widgets/live_quote.dart';
import '../../../../../core/theme/app_colors.dart';

/// One watchlist row. The symbol/name part is static; the price part
/// ([LiveQuoteColumn]) subscribes to this row's symbol only, so the binding
/// moves with the row when it is reordered and is dropped when it is removed.
class StockListItem extends StatelessWidget {
  final Stock stock;

  final VoidCallback onTap;
  final VoidCallback onRemove;

  const StockListItem({
    super.key,
    required this.stock,
    required this.onTap,
    required this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.only(left: 16, top: 12, bottom: 12),
        decoration: const BoxDecoration(
          border: Border(
            bottom: BorderSide(color: AppColors.divider, width: 0.5),
          ),
        ),
        child: Row(
          children: [
            Expanded(
              flex: 5,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    stock.symbol,
                    style: const TextStyle(color: AppColors.textPrimary, fontSize: 15, fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    stock.companyName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(color: AppColors.textSecondary, fontSize: 11),
                  ),
                ],
              ),
            ),
            Expanded(
              flex: 5,
              child: Align(
                alignment: Alignment.centerRight,
                child: LiveQuoteColumn(symbol: stock.symbol),
              ),
            ),
            IconButton(
              tooltip: 'Remove',
              onPressed: onRemove,
              icon: const Icon(Icons.close, color: AppColors.textSecondary, size: 18),
            ),
          ],
        ),
      ),
    );
  }
}

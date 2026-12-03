import 'package:flutter/material.dart';

import '../../../../../core/theme/app_colors.dart';

import '../../../domain/entities/stock.dart';
import '../../../domain/entities/stock_quote.dart';

class StockListItem extends StatelessWidget {

  final Stock stock;
  final StockQuote? quote;

  final VoidCallback onTap;
  final VoidCallback onRemove;

  const StockListItem({
    super.key,
    required this.stock,
    required this.quote,
    required this.onTap,
    required this.onRemove,
  });

  @override
  Widget build(BuildContext context) {

    final bool isPositive = quote?.isPositive ?? true;

    final Color changeColor = isPositive
        ? AppColors.positive
        : AppColors.negative;

    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 16,
        ),
        decoration: const BoxDecoration(
          border: Border(
            bottom: BorderSide(
              color: AppColors.divider,
              width: 0.5,
            ),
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
                    style: const TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                    ),
                  ),

                  const SizedBox(height: 5),

                  Text(
                    stock.companyName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 11,
                    ),
                  ),
                ],
              ),
            ),

            Expanded(
              flex: 4,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [

                  Text(
                    quote == null
                        ? '--'
                        : '₹${quote!.lastPrice.toStringAsFixed(2)}',
                    style: const TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),

                  const SizedBox(height: 5),

                  Text(
                    quote == null
                        ? '--'
                        : '${isPositive ? '+' : ''}'
                        '${quote!.change.toStringAsFixed(2)} '
                        '(${quote!.changePercentage.toStringAsFixed(2)}%)',
                    style: TextStyle(
                      color: changeColor,
                      fontSize: 11,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(width: 8),

            IconButton(
              onPressed: onRemove,
              icon: const Icon(
                Icons.close,
                color: AppColors.textSecondary,
                size: 18,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
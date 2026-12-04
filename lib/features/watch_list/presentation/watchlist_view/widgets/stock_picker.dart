import 'package:flutter/material.dart';

import '../../../../../core/theme/app_colors.dart';

import '../../../../../core/market/stock.dart';

class StockPicker extends StatelessWidget {

  final List<Stock> stocks;

  final List<String> selectedSymbols;

  final Function(Stock) onStockSelected;

  const StockPicker({
    super.key,
    required this.stocks,
    required this.selectedSymbols,
    required this.onStockSelected,
  });

  @override
  Widget build(BuildContext context) {

    return Container(
      height: MediaQuery.of(context).size.height * 0.75,
      padding: const EdgeInsets.all(20),
      decoration: const BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(24),
        ),
      ),
      child: Column(
        children: [

          Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: AppColors.textSecondary,
              borderRadius: BorderRadius.circular(10),
            ),
          ),

          const SizedBox(height: 20),

          const Text(
            'Add Stocks',
            style: TextStyle(
              color: AppColors.textPrimary,
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 20),

          Expanded(
            child: ListView.builder(
              itemCount: stocks.length,
              itemBuilder: (context, index) {

                final stock = stocks[index];

                final bool alreadyAdded =
                selectedSymbols.contains(stock.symbol);

                return ListTile(

                  title: Text(
                    stock.symbol,
                    style: const TextStyle(
                      color: AppColors.textPrimary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),

                  subtitle: Text(
                    stock.companyName,
                    style: const TextStyle(
                      color: AppColors.textSecondary,
                    ),
                  ),

                  trailing: alreadyAdded
                      ? const Icon(
                    Icons.check_circle,
                    color: AppColors.primary,
                  )
                      : IconButton(
                    onPressed: () {
                      onStockSelected(stock);
                    },
                    icon: const Icon(
                      Icons.add_circle_outline,
                      color: AppColors.primary,
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
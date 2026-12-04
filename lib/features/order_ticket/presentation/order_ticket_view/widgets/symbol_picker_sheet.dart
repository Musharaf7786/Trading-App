import 'package:flutter/material.dart';

import '../../../../../core/market/market_feed.dart';
import '../../../../../core/market/widgets/live_quote.dart';
import '../../../../../core/theme/app_colors.dart';

/// Bottom sheet to choose which of the 10 stocks to trade.
class SymbolPickerSheet extends StatelessWidget {
  final String selectedSymbol;

  const SymbolPickerSheet({super.key, required this.selectedSymbol});

  static Future<String?> show(BuildContext context, {required String selectedSymbol}) {
    return showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => SymbolPickerSheet(selectedSymbol: selectedSymbol),
    );
  }

  @override
  Widget build(BuildContext context) {
    final stocks = MarketFeed.instance.stocks;

    return Container(
      height: MediaQuery.of(context).size.height * 0.7,
      padding: const EdgeInsets.fromLTRB(8, 12, 8, 8),
      decoration: const BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Column(
        children: [
          Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(color: AppColors.textSecondary, borderRadius: BorderRadius.circular(10)),
          ),
          const SizedBox(height: 16),
          const Text(
            'Select Stock',
            style: TextStyle(color: AppColors.textPrimary, fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: ListView.builder(
              itemCount: stocks.length,
              itemBuilder: (context, index) {
                final stock = stocks[index];
                final bool selected = stock.symbol == selectedSymbol;

                return ListTile(
                  onTap: () => Navigator.pop(context, stock.symbol),
                  leading: Icon(
                    selected ? Icons.check_circle : Icons.show_chart_rounded,
                    color: selected ? AppColors.primary : AppColors.textSecondary,
                  ),
                  title: Text(
                    stock.symbol,
                    style: const TextStyle(color: AppColors.textPrimary, fontWeight: FontWeight.w600),
                  ),
                  subtitle: Text(stock.companyName, style: const TextStyle(color: AppColors.textSecondary, fontSize: 12)),
                  trailing: LiveQuoteColumn(symbol: stock.symbol, priceFontSize: 13),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

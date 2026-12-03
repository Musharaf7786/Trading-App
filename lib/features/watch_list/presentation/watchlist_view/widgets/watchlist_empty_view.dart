import 'package:flutter/material.dart';

import '../../../../../core/theme/app_colors.dart';

class WatchlistEmptyView extends StatelessWidget {

  final VoidCallback onAddStock;

  const WatchlistEmptyView({
    super.key,
    required this.onAddStock,
  });

  @override
  Widget build(BuildContext context) {

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [

            const Icon(
              Icons.show_chart,
              size: 65,
              color: AppColors.textSecondary,
            ),

            const SizedBox(height: 20),

            const Text(
              'Your watchlist is empty',
              style: TextStyle(
                color: AppColors.textPrimary,
                fontSize: 18,
                fontWeight: FontWeight.w600,
              ),
            ),

            const SizedBox(height: 8),

            const Text(
              'Add stocks to track their live prices.',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: AppColors.textSecondary,
                fontSize: 13,
              ),
            ),

            const SizedBox(height: 24),

            ElevatedButton.icon(
              onPressed: onAddStock,
              icon: const Icon(Icons.add),
              label: const Text('Add Stocks'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
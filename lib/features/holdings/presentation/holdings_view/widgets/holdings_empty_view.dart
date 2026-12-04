import 'package:flutter/material.dart';

import '../../../../../core/theme/app_colors.dart';

class HoldingsEmptyView extends StatelessWidget {
  final VoidCallback onExplore;

  const HoldingsEmptyView({
    super.key,
    required this.onExplore,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(30),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.account_balance_wallet_outlined, size: 65, color: Colors.white38),
            const SizedBox(height: 20),
            const Text(
              'No Holdings Yet',
              style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            const Text(
              'Your purchased stocks will appear here. '
              'Start investing to build your portfolio.',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.white60, fontSize: 13, height: 1.5),
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: onExplore,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              child: const Text('Explore Stocks'),
            ),
          ],
        ),
      ),
    );
  }
}

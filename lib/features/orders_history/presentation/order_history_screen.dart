import 'package:flutter/material.dart';

import '../../../core/account/domain/account_repository.dart';
import '../../../core/account/domain/entities/account_snapshot.dart';
import '../../../core/account/domain/entities/order_record.dart';
import '../../../core/di/app_dependencies.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/date_format.dart';

/// Persisted list of executed orders, newest first.
class OrderHistoryScreen extends StatelessWidget {
  final AccountRepository? accountRepository;

  const OrderHistoryScreen({super.key, this.accountRepository});

  @override
  Widget build(BuildContext context) {
    final AccountRepository repository = accountRepository ?? AppDependencies.accountRepository;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        iconTheme: const IconThemeData(color: AppColors.textPrimary),
        title: const Text(
          'Order History',
          style: TextStyle(color: AppColors.textPrimary, fontSize: 20, fontWeight: FontWeight.bold),
        ),
      ),
      body: StreamBuilder<AccountSnapshot>(
        stream: repository.changes,
        initialData: repository.current,
        builder: (context, snapshot) {
          final List<OrderRecord> orders = (snapshot.data ?? repository.current).orders;

          if (orders.isEmpty) {
            return const Center(
              child: Text('No orders yet.', style: TextStyle(color: AppColors.textSecondary, fontSize: 14)),
            );
          }

          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: orders.length,
            separatorBuilder: (context, index) => const SizedBox(height: 10),
            itemBuilder: (context, index) => _OrderTile(order: orders[index]),
          );
        },
      ),
    );
  }
}

class _OrderTile extends StatelessWidget {
  final OrderRecord order;

  const _OrderTile({required this.order});

  @override
  Widget build(BuildContext context) {
    final bool isBuy = order.side == OrderSide.buy;
    final Color sideColor = isBuy ? AppColors.positive : AppColors.negative;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(color: AppColors.cardBackground, borderRadius: BorderRadius.circular(14)),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(color: sideColor.withValues(alpha: 0.15), borderRadius: BorderRadius.circular(6)),
            child: Text(
              order.side.label,
              style: TextStyle(color: sideColor, fontSize: 11, fontWeight: FontWeight.w700),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${order.symbol}  ×${order.quantity}',
                  style: const TextStyle(color: AppColors.textPrimary, fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 4),
                Text(
                  formatDateTime(order.placedAt),
                  style: const TextStyle(color: AppColors.textSecondary, fontSize: 11),
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                order.value.format(),
                style: const TextStyle(color: AppColors.textPrimary, fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 4),
              Text(
                '@ ${order.price.format()}',
                style: const TextStyle(color: AppColors.textSecondary, fontSize: 11),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

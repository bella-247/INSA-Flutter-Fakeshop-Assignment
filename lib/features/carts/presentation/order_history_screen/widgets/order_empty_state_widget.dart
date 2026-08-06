import 'package:flutter/material.dart';
import 'package:fakeshop/theme/app_theme.dart';

class OrderEmptyStateWidget extends StatelessWidget {
  final String selectedFilter;

  const OrderEmptyStateWidget({super.key, required this.selectedFilter});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(
            Icons.receipt_long_outlined,
            size: 64,
            color: AppTheme.textMuted,
          ),
          const SizedBox(height: 16),
          Text('No orders found', style: theme.textTheme.titleMedium),
          const SizedBox(height: 6),
          Text(
            'Your $selectedFilter orders will appear here.',
            style: theme.textTheme.bodyMedium,
          ),
        ],
      ),
    );
  }
}

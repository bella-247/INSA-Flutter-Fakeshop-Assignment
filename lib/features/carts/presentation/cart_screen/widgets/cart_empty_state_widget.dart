import 'package:flutter/material.dart';
import 'package:fakeshop/theme/app_theme.dart';

class CartEmptyStateWidget extends StatelessWidget {
  final VoidCallback onShopNow;

  const CartEmptyStateWidget({super.key, required this.onShopNow});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 80,
            height: 80,
            decoration: const BoxDecoration(
              color: AppTheme.surfaceVariantLight,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.shopping_bag_outlined,
              size: 40,
              color: AppTheme.textMuted,
            ),
          ),
          const SizedBox(height: 20),
          Text('Your Cart is Empty', style: theme.textTheme.headlineSmall),
          const SizedBox(height: 8),
          Text(
            'Add items from the store to see them here.',
            style: theme.textTheme.bodyMedium,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 24),
          ElevatedButton(
            onPressed: onShopNow,
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.primary,
              foregroundColor: Colors.white,
              minimumSize: const Size(180, 48),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
              elevation: 0,
            ),
            child: const Text('Shop Now'),
          ),
        ],
      ),
    );
  }
}

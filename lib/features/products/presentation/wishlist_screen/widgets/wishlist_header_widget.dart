import 'package:flutter/material.dart';
import 'package:fakeshop/theme/app_theme.dart';

class WishlistHeaderWidget extends StatelessWidget {
  final int itemCount;

  const WishlistHeaderWidget({super.key, required this.itemCount});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withAlpha(15),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: const Icon(
              Icons.favorite_border_rounded,
              size: 20,
              color: AppTheme.textPrimary,
            ),
          ),
          const SizedBox(width: 12),
          Text('Wishlist', style: theme.textTheme.headlineMedium),
          const Spacer(),
          if (itemCount > 0)
            Text(
              '$itemCount item${itemCount == 1 ? '' : 's'}',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: AppTheme.textMuted,
              ),
            ),
        ],
      ),
    );
  }
}

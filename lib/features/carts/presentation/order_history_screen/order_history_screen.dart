import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:fakeshop/features/carts/presentation/providers/orders_provider.dart';
import 'package:fakeshop/routes/app_routes.dart';
import 'package:fakeshop/theme/app_theme.dart';
import 'package:fakeshop/widgets/status_badge_widget.dart';
import './widgets/order_filter_chips_widget.dart';
import './widgets/order_empty_state_widget.dart';
import './widgets/order_card_widget.dart';

class OrderHistoryScreen extends ConsumerWidget {
  const OrderHistoryScreen({super.key});

  static const List<String> _filters = [
    'All',
    'Delivered',
    'Shipped',
    'Cancelled',
  ];

  BadgeStatus _statusBadge(String status) {
    switch (status) {
      case 'Delivered':
        return BadgeStatus.success;
      case 'Shipped':
        return BadgeStatus.info;
      case 'Cancelled':
        return BadgeStatus.error;
      default:
        return BadgeStatus.neutral;
    }
  }

  IconData _statusIcon(String status) {
    switch (status) {
      case 'Delivered':
        return Icons.check_circle_rounded;
      case 'Shipped':
        return Icons.local_shipping_rounded;
      case 'Cancelled':
        return Icons.cancel_rounded;
      default:
        return Icons.hourglass_empty_rounded;
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final filtered = ref.watch(filteredOrdersProvider);
    final selectedFilter = ref.watch(selectedOrderFilterProvider);

    return Scaffold(
      backgroundColor: AppTheme.backgroundLight,
      appBar: AppBar(
        backgroundColor: AppTheme.backgroundLight,
        elevation: 0,
        scrolledUnderElevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20),
          color: AppTheme.textPrimary,
          onPressed: () => context.pop(),
        ),
        title: Text(
          'Order History',
          style: theme.textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
        centerTitle: false,
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          OrderFilterChipsWidget(
            filters: _filters,
            selectedFilter: selectedFilter,
            onFilterSelected: (f) =>
                ref.read(selectedOrderFilterProvider.notifier).state = f,
          ),
          const SizedBox(height: 8),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            child: Text(
              '${filtered.length} order${filtered.length != 1 ? 's' : ''}',
              style: theme.textTheme.bodyMedium,
            ),
          ),
          Expanded(
            child: filtered.isEmpty
                ? OrderEmptyStateWidget(selectedFilter: selectedFilter)
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 120),
                    itemCount: filtered.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 12),
                    itemBuilder: (context, index) {
                      final order = filtered[index];
                      return OrderCardWidget(
                        order: order,
                        statusBadge: _statusBadge(order['status'] as String),
                        statusIcon: _statusIcon(order['status'] as String),
                        onReorder: () {
                          context.push(
                            AppRoutes.checkoutScreen,
                            extra: {
                              'items': order['items'],
                              'fromReorder': true,
                            },
                          );
                        },
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'package:fakeshop/routes/app_routes.dart';
import 'package:fakeshop/theme/app_theme.dart';
import 'package:fakeshop/widgets/status_badge_widget.dart';

class OrderHistoryScreen extends StatefulWidget {
  const OrderHistoryScreen({super.key});

  @override
  State<OrderHistoryScreen> createState() => _OrderHistoryScreenState();
}

class _OrderHistoryScreenState extends State<OrderHistoryScreen> {
  final List<Map<String, dynamic>> _orders = [
    {
      'orderId': 'ORD-2024-0081',
      'date': 'Jul 28, 2024',
      'total': 129.99,
      'status': 'Delivered',
      'itemCount': 3,
      'items': [
        {
          'title': 'Fjallraven - Foldsack No. 1 Backpack',
          'image': 'https://images.unsplash.com/photo-1577302464047-18c9e9f9435e',
          'price': 109.95,
          'qty': 1,
        },
        {
          'title': 'Mens Casual Premium Slim Fit T-Shirts',
          'image':
              'https://img.rocket.new/generatedImages/rocket_gen_img_100d67d93-1773162760177.png',
          'price': 22.3,
          'qty': 1,
        },
      ],
    },
    {
      'orderId': 'ORD-2024-0074',
      'date': 'Jul 14, 2024',
      'total': 55.99,
      'status': 'Shipped',
      'itemCount': 1,
      'items': [
        {
          'title': 'Mens Cotton Jacket',
          'image': 'https://fakestoreapi.com/img/71li-ujtlUL._AC_UX679_.jpg',
          'price': 55.99,
          'qty': 1,
        },
      ],
    },
    {
      'orderId': 'ORD-2024-0065',
      'date': 'Jun 30, 2024',
      'total': 198.50,
      'status': 'Delivered',
      'itemCount': 4,
      'items': [
        {
          'title': 'John Hardy Women\'s Legends Naga Gold Ring',
          'image':
              'https://fakestoreapi.com/img/71pWzhdJNwL._AC_UL640_FMwebp_QL65_.jpg',
          'price': 695.0,
          'qty': 1,
        },
      ],
    },
    {
      'orderId': 'ORD-2024-0058',
      'date': 'Jun 12, 2024',
      'total': 39.99,
      'status': 'Cancelled',
      'itemCount': 2,
      'items': [
        {
          'title': 'Solid Gold Petite Micropave',
          'image':
              'https://images.unsplash.com/photo-1634957975483-17a583180cbf',
          'price': 168.0,
          'qty': 1,
        },
      ],
    },
    {
      'orderId': 'ORD-2024-0041',
      'date': 'May 22, 2024',
      'total': 9.85,
      'status': 'Delivered',
      'itemCount': 1,
      'items': [
        {
          'title': 'WD 2TB Elements Portable External Hard Drive',
          'image':
              'https://img.rocket.new/generatedImages/rocket_gen_img_11bf5362c-1785656989437.png',
          'price': 64.0,
          'qty': 1,
        },
      ],
    },
  ];

  String _selectedFilter = 'All';
  final List<String> _filters = ['All', 'Delivered', 'Shipped', 'Cancelled'];

  List<Map<String, dynamic>> get _filteredOrders {
    if (_selectedFilter == 'All') return _orders;
    return _orders.where((o) => o['status'] == _selectedFilter).toList();
  }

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
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final filtered = _filteredOrders;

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
          // Filter chips
          SizedBox(
            height: 48,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: _filters.length,
              separatorBuilder: (_, __) => const SizedBox(width: 8),
              itemBuilder: (context, i) {
                final f = _filters[i];
                final isSelected = _selectedFilter == f;
                return GestureDetector(
                  onTap: () => setState(() => _selectedFilter = f),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? AppTheme.secondary
                          : AppTheme.surfaceLight,
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(
                        color: isSelected
                            ? AppTheme.secondary
                            : AppTheme.textMuted.withAlpha(80),
                      ),
                    ),
                    child: Text(
                      f,
                      style: TextStyle(
                        color: isSelected
                            ? Colors.white
                            : AppTheme.textSecondary,
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 8),
          // Order count
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            child: Text(
              '${filtered.length} order${filtered.length != 1 ? 's' : ''}',
              style: theme.textTheme.bodyMedium,
            ),
          ),
          // Orders list
          Expanded(
            child: filtered.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.receipt_long_outlined,
                          size: 64,
                          color: AppTheme.textMuted,
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'No orders found',
                          style: theme.textTheme.titleMedium,
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'Your $_selectedFilter orders will appear here.',
                          style: theme.textTheme.bodyMedium,
                        ),
                      ],
                    ),
                  )
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 120),
                    itemCount: filtered.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 12),
                    itemBuilder: (context, index) {
                      final order = filtered[index];
                      return _OrderCard(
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

class _OrderCard extends StatefulWidget {
  final Map<String, dynamic> order;
  final BadgeStatus statusBadge;
  final IconData statusIcon;
  final VoidCallback onReorder;

  const _OrderCard({
    required this.order,
    required this.statusBadge,
    required this.statusIcon,
    required this.onReorder,
  });

  @override
  State<_OrderCard> createState() => _OrderCardState();
}

class _OrderCardState extends State<_OrderCard> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final order = widget.order;
    final items = order['items'] as List<dynamic>;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 250),
      decoration: BoxDecoration(
        color: AppTheme.surfaceLight,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(10),
            blurRadius: 12,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header row
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        order['orderId'] as String,
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.3,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    StatusBadgeWidget(
                      label: order['status'] as String,
                      status: widget.statusBadge,
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Icon(
                      Icons.calendar_today_outlined,
                      size: 13,
                      color: AppTheme.textMuted,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      order['date'] as String,
                      style: theme.textTheme.bodySmall,
                    ),
                    const SizedBox(width: 16),
                    Icon(
                      Icons.shopping_bag_outlined,
                      size: 13,
                      color: AppTheme.textMuted,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      '${order['itemCount']} item${(order['itemCount'] as int) > 1 ? 's' : ''}',
                      style: theme.textTheme.bodySmall,
                    ),
                    const Spacer(),
                    Text(
                      '\$${(order['total'] as double).toStringAsFixed(2)}',
                      style: theme.textTheme.titleSmall?.copyWith(
                        color: AppTheme.primary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                // Action row
                Row(
                  children: [
                    Expanded(
                      child: GestureDetector(
                        onTap: () => setState(() => _expanded = !_expanded),
                        child: Row(
                          children: [
                            Text(
                              _expanded ? 'Hide items' : 'View items',
                              style: theme.textTheme.labelMedium?.copyWith(
                                color: AppTheme.primary,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(width: 4),
                            AnimatedRotation(
                              turns: _expanded ? 0.5 : 0,
                              duration: const Duration(milliseconds: 200),
                              child: Icon(
                                Icons.keyboard_arrow_down_rounded,
                                size: 18,
                                color: AppTheme.primary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    if (order['status'] == 'Delivered')
                      GestureDetector(
                        onTap: widget.onReorder,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: AppTheme.secondary,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: const Text(
                            'Reorder',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
          // Expanded items
          if (_expanded) ...[
            Divider(height: 1, color: AppTheme.textMuted.withAlpha(40)),
            ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              padding: const EdgeInsets.all(12),
              itemCount: items.length,
              separatorBuilder: (_, __) => const SizedBox(height: 8),
              itemBuilder: (context, i) {
                final item = items[i] as Map<String, dynamic>;
                return Row(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(10),
                      child: Image.network(
                        item['image'] as String,
                        width: 52,
                        height: 52,
                        fit: BoxFit.contain,
                        errorBuilder: (_, __, ___) => Container(
                          width: 52,
                          height: 52,
                          color: AppTheme.surfaceVariantLight,
                          child: const Icon(
                            Icons.image_not_supported_outlined,
                            size: 20,
                            color: AppTheme.textMuted,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            item['title'] as String,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: AppTheme.textPrimary,
                              fontWeight: FontWeight.w500,
                            ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'Qty: ${item['qty']}  •  \$${(item['price'] as double).toStringAsFixed(2)}',
                            style: theme.textTheme.bodySmall,
                          ),
                        ],
                      ),
                    ),
                  ],
                );
              },
            ),
          ],
        ],
      ),
    );
  }
}

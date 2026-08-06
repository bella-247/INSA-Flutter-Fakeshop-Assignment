import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:fakeshop/features/carts/presentation/providers/cart_provider.dart';
import 'package:fakeshop/routes/app_routes.dart';
import 'package:fakeshop/theme/app_theme.dart';
import './widgets/cart_item_card_widget.dart';
import './widgets/cart_summary_bar_widget.dart';
import './widgets/cart_empty_state_widget.dart';

class CartScreen extends ConsumerWidget {
  const CartScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final cartItems = ref.watch(cartProvider);
    final totalItems = ref.watch(cartItemCountProvider);
    final subtotal = ref.watch(cartTotalPriceProvider);

    return Scaffold(
      backgroundColor: AppTheme.backgroundLight,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
              child: Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20),
                    color: AppTheme.textPrimary,
                    onPressed: () => context.pop(),
                  ),
                  Container(
                    width: 40,
                    height: 40,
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
                      Icons.shopping_bag_outlined,
                      size: 20,
                      color: AppTheme.textPrimary,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Text('My Cart', style: theme.textTheme.headlineMedium),
                  const Spacer(),
                  if (cartItems.isNotEmpty)
                    TextButton(
                      onPressed: () {
                        ref.read(cartProvider.notifier).clearCart();
                      },
                      child: const Text(
                        'Clear All',
                        style: TextStyle(color: AppTheme.error, fontSize: 13),
                      ),
                    ),
                ],
              ),
            ),
            Expanded(
              child: cartItems.isEmpty
                  ? CartEmptyStateWidget(
                      onShopNow: () =>
                          context.go(AppRoutes.productsListingScreen),
                    )
                  : ListView.separated(
                      padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
                      itemCount: cartItems.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 10),
                      itemBuilder: (context, index) {
                        final item = cartItems[index];
                        return CartItemCardWidget(
                          item: item.toJson(),
                          onIncrement: () => ref
                              .read(cartProvider.notifier)
                              .updateQuantity(item.product.id, item.quantity + 1),
                          onDecrement: () => ref
                              .read(cartProvider.notifier)
                              .updateQuantity(item.product.id, item.quantity - 1),
                          onRemove: () => ref
                              .read(cartProvider.notifier)
                              .removeFromCart(item.product.id),
                        );
                      },
                    ),
            ),
            if (cartItems.isNotEmpty)
              CartSummaryBarWidget(
                totalItems: totalItems,
                subtotal: subtotal,
                onCheckout: () => context.push(
                  AppRoutes.checkoutScreen,
                  extra: {'items': cartItems.map((e) => e.toJson()).toList()},
                ),
              ),
          ],
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:fakeshop/features/carts/presentation/providers/cart_provider.dart';
import 'package:fakeshop/features/products/data/models/product_model.dart';
import 'package:fakeshop/features/products/presentation/providers/wishlist_provider.dart';
import 'package:fakeshop/routes/app_routes.dart';
import 'package:fakeshop/theme/app_theme.dart';
import './widgets/wishlist_card_widget.dart';
import './widgets/wishlist_empty_widget.dart';
import './widgets/wishlist_header_widget.dart';

class WishlistScreen extends ConsumerWidget {
  const WishlistScreen({super.key});

  void _addToCart(BuildContext context, WidgetRef ref, ProductModel product) {
    ref.read(cartProvider.notifier).addToCart(product);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('${product.title} added to cart'),
        backgroundColor: AppTheme.primary,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final wishlistItems = ref.watch(wishlistProvider);

    return Scaffold(
      backgroundColor: AppTheme.backgroundLight,
      body: SafeArea(
        child: Column(
          children: [
            WishlistHeaderWidget(itemCount: wishlistItems.length),
            Expanded(
              child: wishlistItems.isEmpty
                  ? const WishlistEmptyWidget()
                  : GridView.builder(
                      padding: const EdgeInsets.fromLTRB(16, 4, 16, 100),
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2,
                        childAspectRatio: 0.72,
                        crossAxisSpacing: 12,
                        mainAxisSpacing: 12,
                      ),
                      itemCount: wishlistItems.length,
                      itemBuilder: (context, index) {
                        final item = wishlistItems[index];
                        return WishlistCardWidget(
                          item: item,
                          onRemove: () => ref
                              .read(wishlistProvider.notifier)
                              .removeFromWishlist(item.id),
                          onAddToCart: () => _addToCart(context, ref, item),
                          onTap: () => context.push(
                            '${AppRoutes.productsListingScreen}/detail',
                            extra: item,
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

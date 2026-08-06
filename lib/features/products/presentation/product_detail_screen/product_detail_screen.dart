import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:fakeshop/features/carts/presentation/providers/cart_provider.dart';
import 'package:fakeshop/features/products/data/models/product_model.dart';
import 'package:fakeshop/features/products/presentation/providers/wishlist_provider.dart';
import 'package:fakeshop/routes/app_routes.dart';
import 'package:fakeshop/theme/app_theme.dart';
import './widgets/action_row_widget.dart';
import './widgets/bottom_summary_bar_widget.dart';
import './widgets/color_selector_widget.dart';
import './widgets/detail_app_bar_widget.dart';
import './widgets/product_hero_image_widget.dart';
import './widgets/size_selector_widget.dart';

class ProductDetailScreen extends ConsumerStatefulWidget {
  final dynamic productData;
  const ProductDetailScreen({super.key, this.productData});

  ProductModel? get product {
    if (productData is ProductModel) return productData as ProductModel;
    if (productData is Map<String, dynamic>) {
      return ProductModel.fromJson(productData as Map<String, dynamic>);
    }
    return null;
  }

  @override
  ConsumerState<ProductDetailScreen> createState() =>
      _ProductDetailScreenState();
}

class _ProductDetailScreenState extends ConsumerState<ProductDetailScreen> {
  int _selectedColorIndex = 0;
  int _selectedSizeIndex = 2; // default EU 44
  int _quantity = 1;

  // Derive color options from product category
  List<Color> get _colorOptions {
    final category = widget.product?.category ?? '';
    if (category.contains("women's")) {
      return [
        AppTheme.primary,
        const Color(0xFFE74C3C),
        const Color(0xFF3498DB),
      ];
    } else if (category == 'electronics') {
      return [
        const Color(0xFF1A1A1A),
        const Color(0xFF6B6B6B),
        const Color(0xFFBDC3C7),
      ];
    } else if (category == 'jewelery') {
      return [
        const Color(0xFFF1C40F),
        const Color(0xFFBDC3C7),
        const Color(0xFFE74C3C),
      ];
    }
    return [AppTheme.primary, const Color(0xFFE74C3C), const Color(0xFF3498DB)];
  }

  static const _euSizes = [42, 43, 44, 45, 46];

  void _addToCart() {
    final product = widget.product;
    if (product == null) return;
    ref
        .read(cartProvider.notifier)
        .addToCart(product, quantity: _quantity);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('$_quantity x ${product.title} added to cart'),
        backgroundColor: AppTheme.primary,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  double get _totalPrice {
    final price = widget.product?.price ?? 0.0;
    return price * _quantity;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final product = widget.product;
    final title = product?.title ?? 'Product Details';
    final imageUrl = product?.image ?? '';
    final semanticLabel = title;
    final rating = product?.rating?.rate ?? 0.0;
    final description = product?.description ?? '';
    final category = product?.category ?? '';
    final productId = product?.id.toString() ?? '0';
    final cartCount = ref.watch(cartItemCountProvider);

    return Scaffold(
      backgroundColor: AppTheme.backgroundLight,
      body: SafeArea(
        child: Column(
          children: [
            // Custom pill AppBar
            DetailAppBarWidget(
              categoryLabel: _formatCategory(category),
              cartCount: cartCount,
              onMenuTap: () {},
              onBackTap: () => context.pop(),
              onProfileTap: () => context.push(AppRoutes.profileScreen),
            ),

            // Scrollable content
            Expanded(
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Product title
                    Padding(
                      padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
                      child: Text(
                        title,
                        style: theme.textTheme.headlineLarge?.copyWith(
                          fontWeight: FontWeight.w800,
                          height: 1.2,
                          letterSpacing: -0.3,
                        ),
                      ),
                    ),

                    const SizedBox(height: 20),

                    // Color selector + hero image in a Row/Stack layout
                    SizedBox(
                      height: 280,
                      child: Stack(
                        children: [
                          // Color selector — left column
                          Positioned(
                            left: 20,
                            top: 0,
                            bottom: 0,
                            child: ColorSelectorWidget(
                              colors: _colorOptions,
                              selectedIndex: _selectedColorIndex,
                              onSelected: (i) =>
                                  setState(() => _selectedColorIndex = i),
                            ),
                          ),

                          // Hero product image — right side, large
                          Positioned(
                            left: 60,
                            right: 0,
                            top: 0,
                            bottom: 0,
                            child: ProductHeroImageWidget(
                              imageUrl: imageUrl,
                              semanticLabel: semanticLabel,
                              rating: rating,
                              productId: productId,
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 24),

                    // Size selector
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      child: SizeSelectorWidget(
                        sizes: _euSizes,
                        selectedIndex: _selectedSizeIndex,
                        onSelected: (i) =>
                            setState(() => _selectedSizeIndex = i),
                      ),
                    ),

                    const SizedBox(height: 20),

                    // Description
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Description',
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            description,
                            style: theme.textTheme.bodyMedium?.copyWith(
                              height: 1.6,
                              color: AppTheme.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 20),

                    // Action row: quantity + add to cart + wishlist
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      child: ActionRowWidget(
                        quantity: _quantity,
                        isWishlisted: product != null
                            ? ref.watch(isWishlistedProvider(product.id))
                            : false,
                        onDecrement: _quantity > 1
                            ? () => setState(() => _quantity--)
                            : null,
                        onIncrement: () => setState(() => _quantity++),
                        onAddToCart: _addToCart,
                        onWishlist: () {
                          if (product != null) {
                            ref
                                .read(wishlistProvider.notifier)
                                .toggleWishlist(product);
                          }
                        },
                      ),
                    ),

                    const SizedBox(height: 100), // bottom padding for fixed bar
                  ],
                ),
              ),
            ),
          ],
        ),
      ),

      // Fixed bottom summary bar
      bottomSheet: BottomSummaryBarWidget(
        quantity: _quantity,
        totalPrice: _totalPrice,
      ),
    );
  }

  String _formatCategory(String cat) {
    if (cat.isEmpty) return 'Products';
    return cat
        .split(' ')
        .map((w) => w.isEmpty ? w : w[0].toUpperCase() + w.substring(1))
        .join(' ');
  }
}

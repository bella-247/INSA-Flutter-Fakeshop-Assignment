import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:fakeshop/theme/app_theme.dart';
import './widgets/action_row_widget.dart';
import './widgets/bottom_summary_bar_widget.dart';
import './widgets/color_selector_widget.dart';
import './widgets/detail_app_bar_widget.dart';
import './widgets/product_hero_image_widget.dart';
import './widgets/size_selector_widget.dart';

// TODO: Replace with Riverpod/Bloc for production state management

class ProductDetailScreen extends StatefulWidget {
  final Map<String, dynamic>? productData;
  const ProductDetailScreen({super.key, this.productData});

  @override
  State<ProductDetailScreen> createState() => _ProductDetailScreenState();
}

class _ProductDetailScreenState extends State<ProductDetailScreen> {
  int _selectedColorIndex = 0;
  int _selectedSizeIndex = 2; // default EU 44
  int _quantity = 1;
  bool _isWishlisted = false;
  List<Map<String, dynamic>> _cartItems = [];

  // Derive color options from product category
  List<Color> get _colorOptions {
    final category = widget.productData?['category'] as String? ?? '';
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

  @override
  void initState() {
    super.initState();
    _loadCart();
  }

  Future<void> _loadCart() async {
    final prefs = await SharedPreferences.getInstance();
    final cartJson = prefs.getString('cart_items');
    if (cartJson != null) {
      final List<dynamic> decoded = json.decode(cartJson);
      setState(() {
        _cartItems = decoded.map((e) => Map<String, dynamic>.from(e)).toList();
      });
    }
  }

  Future<void> _saveCart() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('cart_items', json.encode(_cartItems));
  }

  void _addToCart() {
    if (widget.productData == null) return;
    // TODO: Replace with Riverpod/Bloc CartNotifier
    final product = widget.productData!;
    final existing = _cartItems.indexWhere((c) => c['id'] == product['id']);
    if (existing >= 0) {
      setState(() {
        _cartItems[existing]['quantity'] =
            (_cartItems[existing]['quantity'] as int) + _quantity;
      });
    } else {
      setState(() {
        _cartItems.add({...product, 'quantity': _quantity});
      });
    }
    _saveCart();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('$_quantity x ${product['title']} added to cart'),
        backgroundColor: AppTheme.primary,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  int get _cartCount =>
      _cartItems.fold(0, (sum, item) => sum + (item['quantity'] as int));

  double get _totalPrice {
    final price = (widget.productData?['price'] as num?)?.toDouble() ?? 0.0;
    return price * _quantity;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final product = widget.productData ?? {};
    final title = product['title'] as String? ?? 'Product Details';
    final imageUrl = product['image'] as String? ?? '';
    final semanticLabel = product['semanticLabel'] as String? ?? title;
    final rating = (product['rating'] as Map?)?['rate'] as num? ?? 0.0;
    final description = product['description'] as String? ?? '';
    final category = product['category'] as String? ?? '';
    final productId = product['id']?.toString() ?? '0';

    return Scaffold(
      backgroundColor: AppTheme.backgroundLight,
      body: SafeArea(
        child: Column(
          children: [
            // Custom pill AppBar
            DetailAppBarWidget(
              categoryLabel: _formatCategory(category),
              cartCount: _cartCount,
              onMenuTap: () {},
              onBackTap: () => context.pop(),
              onProfileTap: () {},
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
                        isWishlisted: _isWishlisted,
                        onDecrement: _quantity > 1
                            ? () => setState(() => _quantity--)
                            : null,
                        onIncrement: () => setState(() => _quantity++),
                        onAddToCart: _addToCart,
                        onWishlist: () =>
                            setState(() => _isWishlisted = !_isWishlisted),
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

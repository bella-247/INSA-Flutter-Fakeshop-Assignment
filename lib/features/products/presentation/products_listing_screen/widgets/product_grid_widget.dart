import 'package:flutter/material.dart';

import 'package:fakeshop/features/products/data/models/product_model.dart';
import 'package:fakeshop/widgets/empty_state_widget.dart';
import 'package:fakeshop/widgets/loading_skeleton_widget.dart';
import './product_card_widget.dart';

class ProductGridWidget extends StatelessWidget {
  final List<ProductModel> products;
  final bool isLoading;
  final bool isTablet;
  final ValueChanged<ProductModel> onProductTap;
  final ValueChanged<ProductModel> onAddToCart;

  const ProductGridWidget({
    super.key,
    required this.products,
    required this.isLoading,
    required this.isTablet,
    required this.onProductTap,
    required this.onAddToCart,
  });

  int get _crossAxisCount {
    if (isTablet) return 3;
    return 2;
  }

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return GridView.builder(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 100),
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: _crossAxisCount,
          crossAxisSpacing: 14,
          mainAxisSpacing: 14,
          childAspectRatio: 0.68,
        ),
        itemCount: 8,
        itemBuilder: (_, _) => const ProductCardSkeleton(),
      );
    }

    if (products.isEmpty) {
      return const EmptyStateWidget(
        icon: Icons.search_off_rounded,
        title: 'No Products Found',
        message: 'Try adjusting your search or selecting a different category.',
      );
    }

    return GridView.builder(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 100),
      physics: const BouncingScrollPhysics(),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: _crossAxisCount,
        crossAxisSpacing: 14,
        mainAxisSpacing: 14,
        childAspectRatio: 0.68,
      ),
      itemCount: products.length,
      itemBuilder: (context, index) {
        final product = products[index];
        return _AnimatedProductCard(
          index: index,
          product: product,
          onTap: () => onProductTap(product),
          onAddToCart: () => onAddToCart(product),
        );
      },
    );
  }
}

class _AnimatedProductCard extends StatefulWidget {
  final int index;
  final ProductModel product;
  final VoidCallback onTap;
  final VoidCallback onAddToCart;

  const _AnimatedProductCard({
    required this.index,
    required this.product,
    required this.onTap,
    required this.onAddToCart,
  });

  @override
  State<_AnimatedProductCard> createState() => _AnimatedProductCardState();
}

class _AnimatedProductCardState extends State<_AnimatedProductCard>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _fadeAnim;
  late Animation<Offset> _slideAnim;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 350),
    );
    _fadeAnim = Tween<double>(
      begin: 0,
      end: 1,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic));
    _slideAnim = Tween<Offset>(
      begin: const Offset(0, 0.06),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic));

    // Staggered entrance
    final delay = (widget.index * 50).clamp(0, 400);
    Future.delayed(Duration(milliseconds: delay), () {
      if (mounted) _controller.forward();
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _fadeAnim,
      child: SlideTransition(
        position: _slideAnim,
        child: ProductCardWidget(
          product: widget.product,
          onTap: widget.onTap,
          onAddToCart: widget.onAddToCart,
        ),
      ),
    );
  }
}

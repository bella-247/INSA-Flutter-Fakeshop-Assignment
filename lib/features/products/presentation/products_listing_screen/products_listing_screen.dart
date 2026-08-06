import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:fakeshop/features/auth/presentation/providers/auth_provider.dart';
import 'package:fakeshop/features/carts/presentation/providers/cart_provider.dart';
import 'package:fakeshop/features/products/data/models/product_model.dart';
import 'package:fakeshop/features/products/presentation/providers/products_provider.dart';
import 'package:fakeshop/routes/app_routes.dart';
import 'package:fakeshop/theme/app_theme.dart';
import 'package:fakeshop/widgets/empty_state_widget.dart';
import './widgets/app_drawer_widget.dart';
import './widgets/category_tabs_widget.dart';
import './widgets/product_grid_widget.dart';
import './widgets/product_search_bar_widget.dart';
import './widgets/products_app_bar_widget.dart';

class ProductsListingScreen extends ConsumerStatefulWidget {
  final bool initialSearch;
  const ProductsListingScreen({super.key, this.initialSearch = false});

  @override
  ConsumerState<ProductsListingScreen> createState() =>
      _ProductsListingScreenState();
}

class _ProductsListingScreenState extends ConsumerState<ProductsListingScreen> {
  bool _showSearch = false;
  final TextEditingController _searchController = TextEditingController();
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  @override
  void initState() {
    super.initState();
    _showSearch = widget.initialSearch;
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _onSearchChanged(String query) {
    ref.read(searchQueryProvider.notifier).state = query;
  }

  void _onCategorySelected(String category) {
    ref.read(selectedCategoryProvider.notifier).state = category;
  }

  void _addToCart(ProductModel product) {
    ref.read(cartProvider.notifier).addToCart(product);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('${product.title} added to cart'),
        backgroundColor: AppTheme.primary,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isTablet = MediaQuery.of(context).size.width >= 600;
    final username = ref.watch(usernameProvider);
    final cartCount = ref.watch(cartItemCountProvider);
    final productsAsync = ref.watch(productsProvider);
    final categories = ref.watch(categoriesProvider);
    final selectedCategory = ref.watch(selectedCategoryProvider);
    final filteredProducts = ref.watch(filteredProductsProvider);
    final categoryCounts = ref.watch(categoryCountsProvider);

    return Scaffold(
      key: _scaffoldKey,
      backgroundColor: AppTheme.backgroundLight,
      drawer: const AppDrawerWidget(),
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ProductsAppBarWidget(
              currentCategory:
                  selectedCategory == 'All' ? 'Sports' : selectedCategory,
              cartCount: cartCount,
              username: username,
              onMenuTap: () => _scaffoldKey.currentState?.openDrawer(),
              onBackTap: () {},
              onProfileTap: () => context.push(AppRoutes.profileScreen),
              onCartTap: () => context.push(AppRoutes.cartScreen),
            ),
            AnimatedSize(
              duration: const Duration(milliseconds: 250),
              curve: Curves.easeOutCubic,
              child: _showSearch
                  ? Padding(
                      padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                      child: ProductSearchBarWidget(
                        controller: _searchController,
                        onChanged: _onSearchChanged,
                        onClose: () {
                          setState(() {
                            _showSearch = false;
                            _searchController.clear();
                          });
                          ref.read(searchQueryProvider.notifier).state = '';
                        },
                      ),
                    )
                  : const SizedBox.shrink(),
            ),
            CategoryTabsWidget(
              categories: categories,
              selectedCategory: selectedCategory,
              productCounts: categoryCounts,
              onCategorySelected: _onCategorySelected,
            ),
            const SizedBox(height: 12),
            Expanded(
              child: productsAsync.when(
                data: (_) => RefreshIndicator(
                  color: AppTheme.primary,
                  onRefresh: () async {
                    await ref.read(productsProvider.notifier).fetchProducts();
                    await ref
                        .read(categoriesProvider.notifier)
                        .fetchCategories();
                  },
                  child: ProductGridWidget(
                    products: filteredProducts,
                    isLoading: false,
                    isTablet: isTablet,
                    onProductTap: (product) {
                      context.push(
                        '${AppRoutes.productsListingScreen}/detail',
                        extra: product,
                      );
                    },
                    onAddToCart: _addToCart,
                  ),
                ),
                loading: () => ProductGridWidget(
                  products: const [],
                  isLoading: true,
                  isTablet: isTablet,
                  onProductTap: (_) {},
                  onAddToCart: (_) {},
                ),
                error: (err, stack) => EmptyStateWidget(
                  icon: Icons.wifi_off_rounded,
                  title: 'Could Not Load Products',
                  message: "Couldn't reach the store. Pull down to try again.",
                  ctaLabel: 'Try Again',
                  onCta: () =>
                      ref.read(productsProvider.notifier).fetchProducts(),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

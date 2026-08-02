import 'dart:convert';
import 'dart:io' if (dart.library.io) 'dart:io';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:fakeshop/routes/app_routes.dart';
import 'package:fakeshop/theme/app_theme.dart';
import 'package:fakeshop/widgets/empty_state_widget.dart';
import './widgets/category_tabs_widget.dart';
import './widgets/product_grid_widget.dart';
import './widgets/product_search_bar_widget.dart';
import './widgets/products_app_bar_widget.dart';

// TODO: Replace with Riverpod/Bloc for production state management

class ProductsListingScreen extends StatefulWidget {
  final bool initialSearch;
  const ProductsListingScreen({super.key, this.initialSearch = false});

  @override
  State<ProductsListingScreen> createState() => _ProductsListingScreenState();
}

class _ProductsListingScreenState extends State<ProductsListingScreen> {
  List<Map<String, dynamic>> _allProducts = [];
  List<Map<String, dynamic>> _filteredProducts = [];
  List<String> _categories = ['All'];
  String _selectedCategory = 'All';
  String _searchQuery = '';
  bool _isLoading = true;
  bool _hasError = false;
  bool _showSearch = false;
  final TextEditingController _searchController = TextEditingController();
  String _username = '';

  // Cart stored locally
  List<Map<String, dynamic>> _cartItems = [];

  // Drawer key for left-side menu
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  @override
  void initState() {
    super.initState();
    _showSearch = widget.initialSearch;
    _loadUserData();
    _loadCartFromStorage();
    _fetchProducts();
    _fetchCategories();
  }

  Future<void> _loadUserData() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _username = prefs.getString('username') ?? 'Guest';
    });
  }

  Future<void> _loadCartFromStorage() async {
    final prefs = await SharedPreferences.getInstance();
    final cartJson = prefs.getString('cart_items');
    if (cartJson != null) {
      final List<dynamic> decoded = json.decode(cartJson);
      setState(() {
        _cartItems = decoded.map((e) => Map<String, dynamic>.from(e)).toList();
      });
    }
  }

  Future<void> _saveCartToStorage() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('cart_items', json.encode(_cartItems));
  }

  Future<void> _fetchProducts() async {
    setState(() {
      _isLoading = true;
      _hasError = false;
    });
    try {
      final data = await _apiGet('https://fakestoreapi.com/products');
      if (data != null) {
        setState(() {
          _allProducts = (data as List)
              .map((e) => Map<String, dynamic>.from(e))
              .toList();
          _filteredProducts = List.from(_allProducts);
          _isLoading = false;
        });
      } else {
        _loadMockProducts();
      }
    } catch (e) {
      _loadMockProducts();
    }
  }

  Future<void> _fetchCategories() async {
    try {
      final data = await _apiGet(
        'https://fakestoreapi.com/products/categories',
      );
      if (data != null) {
        final cats = ['All', ...(data as List).map((e) => e.toString())];
        setState(() {
          _categories = cats;
        });
      }
    } catch (_) {
      setState(() {
        _categories = [
          'All',
          'electronics',
          'jewelery',
          "men's clothing",
          "women's clothing",
        ];
      });
    }
  }

  void _loadMockProducts() {
    final mockProducts = _mockProductMaps
        .map((m) => Map<String, dynamic>.from(m))
        .toList();
    setState(() {
      _allProducts = mockProducts;
      _filteredProducts = List.from(mockProducts);
      _isLoading = false;
      _hasError = false;
      _categories = [
        'All',
        'electronics',
        'jewelery',
        "men's clothing",
        "women's clothing",
      ];
    });
  }

  void _filterProducts() {
    setState(() {
      _filteredProducts = _allProducts.where((p) {
        final matchesCategory =
            _selectedCategory == 'All' || p['category'] == _selectedCategory;
        final matchesSearch =
            _searchQuery.isEmpty ||
            (p['title'] as String).toLowerCase().contains(
              _searchQuery.toLowerCase(),
            );
        return matchesCategory && matchesSearch;
      }).toList();
    });
  }

  void _onCategorySelected(String category) {
    setState(() => _selectedCategory = category);
    _filterProducts();
  }

  void _onSearchChanged(String query) {
    setState(() => _searchQuery = query);
    _filterProducts();
  }

  void _addToCart(Map<String, dynamic> product) {
    final existing = _cartItems.indexWhere((c) => c['id'] == product['id']);
    if (existing >= 0) {
      setState(() {
        _cartItems[existing]['quantity'] =
            (_cartItems[existing]['quantity'] as int) + 1;
      });
    } else {
      setState(() {
        _cartItems.add({...product, 'quantity': 1});
      });
    }
    _saveCartToStorage();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('${product['title']} added to cart'),
        backgroundColor: AppTheme.primary,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  int get _cartCount =>
      _cartItems.fold(0, (sum, item) => sum + (item['quantity'] as int));

  void _logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('auth_token');
    await prefs.remove('username');
    if (mounted) context.go(AppRoutes.loginScreen);
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isTablet = MediaQuery.of(context).size.width >= 600;

    return Scaffold(
      key: _scaffoldKey,
      backgroundColor: AppTheme.backgroundLight,
      // Left-side drawer
      drawer: _buildLeftDrawer(context),
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Custom pill AppBar
            ProductsAppBarWidget(
              currentCategory: _selectedCategory == 'All'
                  ? 'Sports'
                  : _selectedCategory,
              cartCount: _cartCount,
              username: _username,
              onMenuTap: () => _scaffoldKey.currentState?.openDrawer(),
              onBackTap: () {},
              onProfileTap: () => context.push(AppRoutes.profileScreen),
              onCartTap: () {},
            ),

            // Search bar (animated show/hide)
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
                            _searchQuery = '';
                          });
                          _filterProducts();
                        },
                      ),
                    )
                  : const SizedBox.shrink(),
            ),

            // Category tabs
            CategoryTabsWidget(
              categories: _categories,
              selectedCategory: _selectedCategory,
              productCounts: _getCategoryCounts(),
              onCategorySelected: _onCategorySelected,
            ),

            const SizedBox(height: 12),

            // Product grid
            Expanded(
              child: _hasError
                  ? EmptyStateWidget(
                      icon: Icons.wifi_off_rounded,
                      title: 'Could Not Load Products',
                      message:
                          "Couldn't reach the store. Pull down to try again.",
                      ctaLabel: 'Try Again',
                      onCta: _fetchProducts,
                    )
                  : RefreshIndicator(
                      color: AppTheme.primary,
                      onRefresh: () async {
                        await _fetchProducts();
                        await _fetchCategories();
                      },
                      child: ProductGridWidget(
                        products: _filteredProducts,
                        isLoading: _isLoading,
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
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLeftDrawer(BuildContext context) {
    final theme = Theme.of(context);
    return Drawer(
      backgroundColor: Colors.white,
      child: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Drawer header
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(24),
              color: AppTheme.secondary,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 56,
                    height: 56,
                    decoration: BoxDecoration(
                      color: AppTheme.primaryContainer,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.person_rounded,
                      color: AppTheme.primary,
                      size: 28,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    '@$_username',
                    style: theme.textTheme.titleLarge?.copyWith(
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'FakeShop Member',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: Colors.white54,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            _DrawerItem(
              icon: Icons.home_rounded,
              label: 'Home',
              onTap: () => Navigator.pop(context),
            ),
            _DrawerItem(
              icon: Icons.search_rounded,
              label: 'Search',
              onTap: () {
                Navigator.pop(context);
                context.go('/search-screen', extra: {'products': _allProducts});
              },
            ),
            _DrawerItem(
              icon: Icons.favorite_rounded,
              label: 'Wishlist',
              onTap: () {
                Navigator.pop(context);
                context.go('/wishlist-screen');
              },
            ),
            _DrawerItem(
              icon: Icons.shopping_bag_rounded,
              label: 'Cart',
              onTap: () {
                Navigator.pop(context);
                context.go('/cart-screen');
              },
            ),
            _DrawerItem(
              icon: Icons.receipt_long_rounded,
              label: 'Order History',
              onTap: () {
                Navigator.pop(context);
                context.push(AppRoutes.orderHistoryScreen);
              },
            ),
            _DrawerItem(
              icon: Icons.person_outline_rounded,
              label: 'Profile',
              onTap: () {
                Navigator.pop(context);
                context.push(AppRoutes.profileScreen);
              },
            ),
            const Divider(indent: 16, endIndent: 16),
            _DrawerItem(
              icon: Icons.logout_rounded,
              label: 'Sign Out',
              color: AppTheme.error,
              onTap: () {
                Navigator.pop(context);
                _logout();
              },
            ),
          ],
        ),
      ),
    );
  }

  Map<String, int> _getCategoryCounts() {
    final counts = <String, int>{'All': _allProducts.length};
    for (final p in _allProducts) {
      final cat = p['category'] as String? ?? '';
      counts[cat] = (counts[cat] ?? 0) + 1;
    }
    return counts;
  }
}

class _DrawerItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final Color? color;
  const _DrawerItem({
    required this.icon,
    required this.label,
    required this.onTap,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final c = color ?? AppTheme.textPrimary;
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
        child: Row(
          children: [
            Icon(icon, color: c, size: 22),
            const SizedBox(width: 16),
            Text(label, style: theme.textTheme.titleMedium?.copyWith(color: c)),
          ],
        ),
      ),
    );
  }
}

// ─── Mock Data ───────────────────────────────────────────────────────────────
final List<Map<String, dynamic>> _mockProductMaps = [
  {
    'id': 1,
    'title': 'Fjallraven - Foldsack No. 1 Backpack',
    'price': 109.95,
    'description':
        'Your perfect pack for everyday use and walks in the forest.',
    'category': "men's clothing",
    'image':
        'https://img.rocket.new/generatedImages/rocket_gen_img_14ce4fc18-1783640188350.png',
    'rating': {'rate': 3.9, 'count': 120},
    'semanticLabel': 'Dark green foldsack backpack with multiple compartments',
  },
  {
    'id': 2,
    'title': 'Mens Casual Premium Slim Fit T-Shirts',
    'price': 22.3,
    'description': 'Slim-fitting style, contrast raglan long sleeve.',
    'category': "men's clothing",
    'image':
        'https://img.rocket.new/generatedImages/rocket_gen_img_136745af3-1772293160467.png',
    'rating': {'rate': 4.1, 'count': 259},
    'semanticLabel': 'Light grey slim fit t-shirt on white background',
  },
  {
    'id': 3,
    'title': 'Mens Cotton Jacket',
    'price': 55.99,
    'description': 'Great outerwear jackets for Spring/Autumn/Winter.',
    'category': "men's clothing",
    'image':
        'https://img.rocket.new/generatedImages/rocket_gen_img_19894b392-1784742169369.png',
    'rating': {'rate': 4.7, 'count': 500},
    'semanticLabel': 'Dark navy cotton jacket with zipper front',
  },
  {
    'id': 4,
    'title': 'Mens Casual Slim Fit',
    'price': 15.99,
    'description':
        'The color could be slightly different between on the screen.',
    'category': "men's clothing",
    'image':
        'https://img.rocket.new/generatedImages/rocket_gen_img_15075f563-1772112163660.png',
    'rating': {'rate': 2.1, 'count': 430},
    'semanticLabel': 'Light blue casual slim fit shirt on hanger',
  },
  {
    'id': 5,
    'title': "John Hardy Women's Legends Naga Gold & Silver Dragon",
    'price': 695.0,
    'description': 'From our Legends Collection, the Naga was inspired.',
    'category': 'jewelery',
    'image': 'https://images.unsplash.com/photo-1608377504299-79bbcab9f9f3',
    'rating': {'rate': 4.6, 'count': 400},
    'semanticLabel': 'Gold and silver dragon bracelet on black surface',
  },
  {
    'id': 6,
    'title': 'Solid Gold Petite Micropave',
    'price': 168.0,
    'description':
        'Satisfaction Guaranteed. Return or exchange any order within 30 days.',
    'category': 'jewelery',
    'image':
        'https://img.rocket.new/generatedImages/rocket_gen_img_137262297-1772669524902.png',
    'rating': {'rate': 3.9, 'count': 70},
    'semanticLabel': 'Small gold ring with micropave diamond setting',
  },
  {
    'id': 7,
    'title': 'White Gold Plated Princess',
    'price': 9.99,
    'description':
        'Classic Created Wedding Engagement Solitaire Diamond Promise Ring.',
    'category': 'jewelery',
    'image':
        'https://img.rocket.new/generatedImages/rocket_gen_img_1f84da66d-1778212081503.png',
    'rating': {'rate': 3.0, 'count': 400},
    'semanticLabel': 'White gold plated princess cut diamond ring',
  },
  {
    'id': 8,
    'title': 'Pierced Owl Rose Gold Plated Stainless Steel',
    'price': 10.99,
    'description': 'Rose Gold Plated Double Flared Tunnel Plug Earrings.',
    'category': 'jewelery',
    'image':
        'https://img.rocket.new/generatedImages/rocket_gen_img_151401661-1772171084930.png',
    'rating': {'rate': 1.9, 'count': 100},
    'semanticLabel': 'Rose gold stainless steel tunnel earrings pair',
  },
  {
    'id': 9,
    'title': 'WD 2TB Elements Portable External Hard Drive - USB 3.0',
    'price': 64.0,
    'description': 'USB 3.0 and USB 2.0 Compatibility Fast data transfers.',
    'category': 'electronics',
    'image': 'https://images.unsplash.com/photo-1616740480090-96de689034fe',
    'rating': {'rate': 3.3, 'count': 203},
    'semanticLabel':
        'Black WD portable external hard drive on white background',
  },
  {
    'id': 10,
    'title': 'SanDisk SSD PLUS 1TB Internal SSD - SATA III 6 Gb/s',
    'price': 109.0,
    'description': 'Easy upgrade for faster boot up, shutdown, loading.',
    'category': 'electronics',
    'image': 'https://images.unsplash.com/photo-1633226551055-b845fea2fd5a',
    'rating': {'rate': 2.9, 'count': 470},
    'semanticLabel': 'SanDisk SSD Plus 1TB internal solid state drive',
  },
  {
    'id': 11,
    'title': 'Silicon Power 256GB SSD 3D NAND',
    'price': 109.0,
    'description': 'Upgrade your system with the Silicon Power 256GB SSD.',
    'category': 'electronics',
    'image':
        'https://img.rocket.new/generatedImages/rocket_gen_img_1db670192-1772398841696.png',
    'rating': {'rate': 4.8, 'count': 319},
    'semanticLabel': 'Silicon Power 256GB 3D NAND SSD drive silver',
  },
  {
    'id': 12,
    'title': 'WD 4TB Gaming Drive Works with Playstation 4',
    'price': 114.0,
    'description': 'Expand your PS4 gaming experience, Play anywhere.',
    'category': 'electronics',
    'image':
        'https://img.rocket.new/generatedImages/rocket_gen_img_12f8c6f0d-1785655771292.png',
    'rating': {'rate': 4.8, 'count': 400},
    'semanticLabel':
        'WD 4TB gaming external drive in black with PlayStation branding',
  },
  {
    'id': 13,
    'title': 'Acer SB220Q bi 21.5 inches Full HD (1920 x 1080) IPS Ultra-Thin',
    'price': 599.0,
    'description': '21. 5 inches Full HD (1920 x 1080) widescreen IPS display.',
    'category': 'electronics',
    'image':
        'https://img.rocket.new/generatedImages/rocket_gen_img_1490125d1-1772836060302.png',
    'rating': {'rate': 2.9, 'count': 250},
    'semanticLabel': 'Acer ultra-thin 21.5 inch IPS monitor with narrow bezels',
  },
  {
    'id': 14,
    'title': 'Samsung 49-Inch CHG90 144Hz Curved Gaming Monitor',
    'price': 999.99,
    'description': '49 INCH SUPER ULTRAWIDE: Massive 32:9 ratio screen.',
    'category': 'electronics',
    'image':
        'https://img.rocket.new/generatedImages/rocket_gen_img_1a51a428a-1772154969928.png',
    'rating': {'rate': 2.2, 'count': 140},
    'semanticLabel':
        'Samsung 49-inch curved ultra-wide gaming monitor in black',
  },
  {
    'id': 15,
    'title': "BIYLACLESEN Women's 3-in-1 Snowboard Jacket",
    'price': 56.99,
    'description':
        'Note: The Jackets is US standard size, There are some difference.',
    'category': "women's clothing",
    'image': 'https://images.unsplash.com/photo-1647675944520-d640e0866f0d',
    'rating': {'rate': 2.6, 'count': 235},
    'semanticLabel': "Purple and black women's 3-in-1 snowboard jacket",
  },
  {
    'id': 16,
    'title':
        "Lock and Love Women's Removable Hooded Faux Leather Moto Biker Jacket",
    'price': 29.95,
    'description': '100% POLYURETHANE(shell) 100% POLYESTER(lining).',
    'category': "women's clothing",
    'image': 'https://img.rocket.new/generatedImages/rocket_gen_img_1fa6baff6-1773528679618.png',
    'rating': {'rate': 2.9, 'count': 340},
    'semanticLabel':
        "Black faux leather women's moto biker jacket with removable hood",
  },
];

// API helper
Future<dynamic> _apiGet(String url) async {
  try {
    final uri = Uri.parse(url);
    final client = HttpClient();
    client.connectionTimeout = const Duration(seconds: 8);
    final request = await client.getUrl(uri);
    final response = await request.close();
    if (response.statusCode == 200) {
      final body = await response.transform(const Utf8Decoder()).join();
      return json.decode(body);
    }
    return null;
  } catch (_) {
    return null;
  }
}

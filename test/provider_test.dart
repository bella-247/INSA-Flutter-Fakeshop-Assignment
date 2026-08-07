import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:fakeshop/features/auth/presentation/providers/auth_provider.dart';
import 'package:fakeshop/features/carts/presentation/providers/cart_provider.dart';
import 'package:fakeshop/features/carts/presentation/providers/orders_provider.dart';
import 'package:fakeshop/features/products/data/models/product_model.dart';
import 'package:fakeshop/features/products/presentation/providers/products_provider.dart';
import 'package:fakeshop/features/products/presentation/providers/wishlist_provider.dart';
import 'package:fakeshop/theme/app_theme.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('CartNotifier & Cart Providers', () {
    final sampleProduct1 = ProductModel(
      id: 1,
      title: 'Backpack',
      price: 50.0,
      description: 'A great backpack',
      category: "men's clothing",
      image: 'https://example.com/image1.png',
      rating: const RatingModel(rate: 4.5, count: 120),
    );

    final sampleProduct2 = ProductModel(
      id: 2,
      title: 'T-Shirt',
      price: 25.0,
      description: 'A cool t-shirt',
      category: "men's clothing",
      image: 'https://example.com/image2.png',
      rating: const RatingModel(rate: 4.0, count: 80),
    );

    test('Initial cart state is empty', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      final cart = container.read(cartProvider);
      expect(cart, isEmpty);
      expect(container.read(cartItemCountProvider), 0);
      expect(container.read(cartTotalPriceProvider), 0.0);
    });

    test('Add item to cart increases total count and price', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      final notifier = container.read(cartProvider.notifier);
      notifier.addToCart(sampleProduct1, quantity: 2);

      final cart = container.read(cartProvider);
      expect(cart.length, 1);
      expect(cart.first.quantity, 2);
      expect(container.read(cartItemCountProvider), 2);
      expect(container.read(cartTotalPriceProvider), 100.0);
    });

    test('Add duplicate item increments existing quantity', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      final notifier = container.read(cartProvider.notifier);
      notifier.addToCart(sampleProduct1, quantity: 1);
      notifier.addToCart(sampleProduct1, quantity: 2);

      final cart = container.read(cartProvider);
      expect(cart.length, 1);
      expect(cart.first.quantity, 3);
      expect(container.read(cartItemCountProvider), 3);
      expect(container.read(cartTotalPriceProvider), 150.0);
    });

    test('Update quantity modifies quantity and removes if quantity <= 0', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      final notifier = container.read(cartProvider.notifier);
      notifier.addToCart(sampleProduct1, quantity: 2);
      notifier.addToCart(sampleProduct2, quantity: 1);

      expect(container.read(cartItemCountProvider), 3);

      notifier.updateQuantity(sampleProduct1.id, 5);
      expect(container.read(cartProvider).first.quantity, 5);

      notifier.updateQuantity(sampleProduct2.id, 0);
      expect(container.read(cartProvider).length, 1);
    });

    test('Remove item and Clear cart works properly', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      final notifier = container.read(cartProvider.notifier);
      notifier.addToCart(sampleProduct1, quantity: 1);
      notifier.addToCart(sampleProduct2, quantity: 1);

      notifier.removeFromCart(sampleProduct1.id);
      expect(container.read(cartProvider).length, 1);
      expect(container.read(cartProvider).first.product.id, sampleProduct2.id);

      notifier.clearCart();
      expect(container.read(cartProvider), isEmpty);
    });
  });

  group('AuthNotifier & Auth Provider', () {
    test('Initial auth state is unauthenticated', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      final auth = container.read(authProvider);
      expect(auth.isAuthenticated, isFalse);
      expect(auth.username, isNull);
    });

    test('Login with demo credentials sets state offline', () async {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      final success = await container.read(authProvider.notifier).login(
            'mor_2314',
            '83r5^_',
          );

      expect(success, isTrue);
      final auth = container.read(authProvider);
      expect(auth.isAuthenticated, isTrue);
      expect(auth.username, 'mor_2314');
    });

    test('Login with johnd demo credentials sets state', () async {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      final success = await container.read(authProvider.notifier).login(
            'johnd',
            r'm38rmF$',
          );

      expect(success, isTrue);
      final auth = container.read(authProvider);
      expect(auth.isAuthenticated, isTrue);
      expect(auth.username, 'johnd');
    });

    test('Logout clears auth state', () async {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      await container.read(authProvider.notifier).login('mor_2314', '83r5^_');
      expect(container.read(authProvider).isAuthenticated, isTrue);

      await container.read(authProvider.notifier).logout();
      expect(container.read(authProvider).isAuthenticated, isFalse);
      expect(container.read(authProvider).username, isNull);
    });
  });

  group('OrdersNotifier & Filtering', () {
    test('Initial orders list has default mock orders', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      final orders = container.read(ordersProvider);
      expect(orders, isNotEmpty);
    });

    test('Filter orders by status', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      container.read(selectedOrderFilterProvider.notifier).state = 'Delivered';
      final deliveredOrders = container.read(filteredOrdersProvider);
      for (final order in deliveredOrders) {
        expect(order['status'], 'Delivered');
      }
    });

    test('Add order prepends new order to list', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      final initialCount = container.read(ordersProvider).length;
      container.read(ordersProvider.notifier).addOrder({
        'orderId': 'ORD-TEST-999',
        'date': 'Today',
        'total': 99.99,
        'status': 'Shipped',
        'itemCount': 1,
        'items': [],
      });

      final updated = container.read(ordersProvider);
      expect(updated.length, initialCount + 1);
      expect(updated.first['orderId'], 'ORD-TEST-999');
    });
  });

  group('WishlistNotifier & Providers', () {
    final sampleProduct = ProductModel(
      id: 101,
      title: 'Wishlist Item',
      price: 29.99,
      description: 'Test Description',
      category: 'electronics',
      image: 'https://example.com/test.png',
    );

    test('Initial wishlist is empty', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      expect(container.read(wishlistProvider), isEmpty);
      expect(container.read(wishlistCountProvider), 0);
      expect(container.read(isWishlistedProvider(101)), isFalse);
    });

    test('Add to wishlist and toggle wishlist', () async {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      await container.read(wishlistProvider.notifier).addToWishlist(sampleProduct);
      expect(container.read(wishlistProvider).length, 1);
      expect(container.read(wishlistCountProvider), 1);
      expect(container.read(isWishlistedProvider(101)), isTrue);

      // Toggle removes existing item
      await container.read(wishlistProvider.notifier).toggleWishlist(sampleProduct);
      expect(container.read(wishlistProvider), isEmpty);
      expect(container.read(isWishlistedProvider(101)), isFalse);

      // Toggle adds absent item
      await container.read(wishlistProvider.notifier).toggleWishlist(sampleProduct);
      expect(container.read(wishlistProvider).length, 1);
      expect(container.read(isWishlistedProvider(101)), isTrue);
    });

    test('Remove from wishlist and clear wishlist', () async {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      await container.read(wishlistProvider.notifier).addToWishlist(sampleProduct);
      expect(container.read(wishlistProvider).length, 1);

      await container.read(wishlistProvider.notifier).removeFromWishlist(101);
      expect(container.read(wishlistProvider), isEmpty);

      await container.read(wishlistProvider.notifier).addToWishlist(sampleProduct);
      expect(container.read(wishlistProvider).length, 1);

      await container.read(wishlistProvider.notifier).clearWishlist();
      expect(container.read(wishlistProvider), isEmpty);
    });
  });

  group('ThemeModeNotifier & Provider', () {
    test('Default theme is light and toggles to dark', () async {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      expect(container.read(themeModeProvider), ThemeMode.light);

      await container.read(themeModeProvider.notifier).toggleTheme();
      expect(container.read(themeModeProvider), ThemeMode.dark);

      await container.read(themeModeProvider.notifier).toggleTheme();
      expect(container.read(themeModeProvider), ThemeMode.light);

      await container.read(themeModeProvider.notifier).setThemeMode(ThemeMode.dark);
      expect(container.read(themeModeProvider), ThemeMode.dark);
    });
  });

  group('Products Filtering & Search Providers', () {
    test('Search query and Category filters apply correctly', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      final notifier = container.read(productsProvider.notifier);
      notifier.loadProducts();

      container.read(productSearchQueryProvider.notifier).state = 'Backpack';
      final filtered = container.read(filteredProductsProvider);
      for (final product in filtered) {
        expect(product.title.toLowerCase().contains('backpack'), isTrue);
      }
    });
  });
}

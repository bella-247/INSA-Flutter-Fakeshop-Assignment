import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'package:fakeshop/features/auth/presentation/login_screen/login_screen.dart';
import 'package:fakeshop/features/carts/presentation/cart_screen/cart_screen.dart';
import 'package:fakeshop/features/carts/presentation/checkout_screen/checkout_screen.dart';
import 'package:fakeshop/features/carts/presentation/order_history_screen/order_history_screen.dart';
import 'package:fakeshop/features/products/data/models/product_model.dart';
import 'package:fakeshop/features/products/presentation/product_detail_screen/product_detail_screen.dart';
import 'package:fakeshop/features/products/presentation/products_listing_screen/products_listing_screen.dart';
import 'package:fakeshop/features/products/presentation/search_screen/search_screen.dart';
import 'package:fakeshop/features/products/presentation/wishlist_screen/wishlist_screen.dart';
import 'package:fakeshop/features/users/presentation/profile_screen/profile_screen.dart';
import 'package:fakeshop/widgets/app_scaffold.dart';

class AppRoutes {
  static const String initial = '/';
  static const String loginScreen = '/login-screen';
  static const String productsListingScreen = '/products-listing-screen';
  static const String productDetailScreen = '/product-detail-screen';
  static const String searchScreen = '/search-screen';
  static const String wishlistScreen = '/wishlist-screen';
  static const String cartScreen = '/cart-screen';
  static const String orderHistoryScreen = '/order-history-screen';
  static const String checkoutScreen = '/checkout-screen';
  static const String profileScreen = '/profile-screen';
}

final GoRouter appRouter = GoRouter(
  initialLocation: AppRoutes.initial,
  routes: [
    GoRoute(
      path: AppRoutes.initial,
      pageBuilder: (context, state) => CustomTransitionPage(
        key: state.pageKey,
        child: const LoginScreen(),
        transitionsBuilder: (context, animation, _, child) => FadeTransition(
          opacity: CurvedAnimation(
            parent: animation,
            curve: Curves.easeOutCubic,
          ),
          child: child,
        ),
        transitionDuration: const Duration(milliseconds: 280),
      ),
    ),
    GoRoute(
      path: AppRoutes.loginScreen,
      pageBuilder: (context, state) => CustomTransitionPage(
        key: state.pageKey,
        child: const LoginScreen(),
        transitionsBuilder: (context, animation, _, child) => FadeTransition(
          opacity: CurvedAnimation(
            parent: animation,
            curve: Curves.easeOutCubic,
          ),
          child: child,
        ),
        transitionDuration: const Duration(milliseconds: 280),
      ),
    ),
    GoRoute(
      path: AppRoutes.orderHistoryScreen,
      pageBuilder: (context, state) => CustomTransitionPage(
        key: state.pageKey,
        child: const OrderHistoryScreen(),
        transitionsBuilder: (context, animation, _, child) {
          final slide =
              Tween<Offset>(
                begin: const Offset(0.04, 0),
                end: Offset.zero,
              ).animate(
                CurvedAnimation(parent: animation, curve: Curves.easeOutCubic),
              );
          return SlideTransition(
            position: slide,
            child: FadeTransition(opacity: animation, child: child),
          );
        },
        transitionDuration: const Duration(milliseconds: 280),
      ),
    ),
    GoRoute(
      path: AppRoutes.profileScreen,
      pageBuilder: (context, state) => CustomTransitionPage(
        key: state.pageKey,
        child: const ProfileScreen(),
        transitionsBuilder: (context, animation, _, child) {
          final slide =
              Tween<Offset>(
                begin: const Offset(0.04, 0),
                end: Offset.zero,
              ).animate(
                CurvedAnimation(parent: animation, curve: Curves.easeOutCubic),
              );
          return SlideTransition(
            position: slide,
            child: FadeTransition(opacity: animation, child: child),
          );
        },
        transitionDuration: const Duration(milliseconds: 280),
      ),
    ),
    GoRoute(
      path: AppRoutes.checkoutScreen,
      pageBuilder: (context, state) {
        final extra = state.extra as Map<String, dynamic>?;
        final items = extra?['items'] as List<Map<String, dynamic>>?;
        return CustomTransitionPage(
          key: state.pageKey,
          child: CheckoutScreen(cartItems: items),
          transitionsBuilder: (context, animation, _, child) {
            final slide =
                Tween<Offset>(
                  begin: const Offset(0, 0.04),
                  end: Offset.zero,
                ).animate(
                  CurvedAnimation(
                    parent: animation,
                    curve: Curves.easeOutCubic,
                  ),
                );
            return SlideTransition(
              position: slide,
              child: FadeTransition(opacity: animation, child: child),
            );
          },
          transitionDuration: const Duration(milliseconds: 280),
        );
      },
    ),
    StatefulShellRoute.indexedStack(
      builder: (context, state, navigationShell) =>
          AppScaffold(navigationShell: navigationShell),
      branches: [
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: AppRoutes.productsListingScreen,
              pageBuilder: (context, state) => CustomTransitionPage(
                key: state.pageKey,
                child: const ProductsListingScreen(),
                transitionsBuilder: (context, animation, _, child) =>
                    FadeTransition(
                      opacity: CurvedAnimation(
                        parent: animation,
                        curve: Curves.easeOutCubic,
                      ),
                      child: child,
                    ),
                transitionDuration: const Duration(milliseconds: 280),
              ),
              routes: [
                GoRoute(
                  path: 'detail',
                  pageBuilder: (context, state) {
                    return CustomTransitionPage(
                      key: state.pageKey,
                      child: ProductDetailScreen(productData: state.extra),
                      transitionsBuilder: (context, animation, _, child) {
                        final slide =
                            Tween<Offset>(
                              begin: const Offset(0.04, 0),
                              end: Offset.zero,
                            ).animate(
                              CurvedAnimation(
                                parent: animation,
                                curve: Curves.easeOutCubic,
                              ),
                            );
                        return SlideTransition(
                          position: slide,
                          child: FadeTransition(
                            opacity: animation,
                            child: child,
                          ),
                        );
                      },
                      transitionDuration: const Duration(milliseconds: 280),
                    );
                  },
                ),
              ],
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: AppRoutes.searchScreen,
              pageBuilder: (context, state) {
                List<ProductModel> products = [];
                if (state.extra is Map<String, dynamic>) {
                  final raw = (state.extra as Map<String, dynamic>)['products'];
                  if (raw is List<ProductModel>) {
                    products = raw;
                  } else if (raw is List) {
                    products = raw
                        .map((e) => e is ProductModel
                            ? e
                            : ProductModel.fromJson(e as Map<String, dynamic>))
                        .toList();
                  }
                } else if (state.extra is List<ProductModel>) {
                  products = state.extra as List<ProductModel>;
                }
                return CustomTransitionPage(
                  key: state.pageKey,
                  child: SearchScreen(allProducts: products),
                  transitionsBuilder: (context, animation, _, child) =>
                      FadeTransition(
                        opacity: CurvedAnimation(
                          parent: animation,
                          curve: Curves.easeOutCubic,
                        ),
                        child: child,
                      ),
                  transitionDuration: const Duration(milliseconds: 280),
                );
              },
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: AppRoutes.wishlistScreen,
              pageBuilder: (context, state) => CustomTransitionPage(
                key: state.pageKey,
                child: const WishlistScreen(),
                transitionsBuilder: (context, animation, _, child) =>
                    FadeTransition(
                      opacity: CurvedAnimation(
                        parent: animation,
                        curve: Curves.easeOutCubic,
                      ),
                      child: child,
                    ),
                transitionDuration: const Duration(milliseconds: 280),
              ),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: AppRoutes.cartScreen,
              pageBuilder: (context, state) => CustomTransitionPage(
                key: state.pageKey,
                child: const CartScreen(),
                transitionsBuilder: (context, animation, _, child) =>
                    FadeTransition(
                      opacity: CurvedAnimation(
                        parent: animation,
                        curve: Curves.easeOutCubic,
                      ),
                      child: child,
                    ),
                transitionDuration: const Duration(milliseconds: 280),
              ),
            ),
          ],
        ),
      ],
    ),
    GoRoute(
      path: AppRoutes.productDetailScreen,
      pageBuilder: (context, state) {
        return CustomTransitionPage(
          key: state.pageKey,
          child: ProductDetailScreen(productData: state.extra),
          transitionsBuilder: (context, animation, _, child) {
            final slide =
                Tween<Offset>(
                  begin: const Offset(0.04, 0),
                  end: Offset.zero,
                ).animate(
                  CurvedAnimation(
                    parent: animation,
                    curve: Curves.easeOutCubic,
                  ),
                );
            return SlideTransition(
              position: slide,
              child: FadeTransition(opacity: animation, child: child),
            );
          },
          transitionDuration: const Duration(milliseconds: 280),
        );
      },
    ),
  ],
);

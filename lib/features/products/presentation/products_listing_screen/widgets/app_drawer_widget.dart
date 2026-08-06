import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:fakeshop/features/auth/presentation/providers/auth_provider.dart';
import 'package:fakeshop/features/products/presentation/providers/products_provider.dart';
import 'package:fakeshop/routes/app_routes.dart';
import 'package:fakeshop/theme/app_theme.dart';

class AppDrawerWidget extends ConsumerWidget {
  const AppDrawerWidget({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final username = ref.watch(usernameProvider);
    final productsAsync = ref.watch(productsProvider);
    final allProducts = productsAsync.asData?.value ?? [];

    return Drawer(
      backgroundColor: Colors.white,
      child: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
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
                    decoration: const BoxDecoration(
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
                    '@$username',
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
                context.go('/search-screen', extra: {'products': allProducts});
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
                context.push(AppRoutes.cartScreen);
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
              onTap: () async {
                Navigator.pop(context);
                await ref.read(authProvider.notifier).logout();
                if (context.mounted) {
                  context.go(AppRoutes.loginScreen);
                }
              },
            ),
          ],
        ),
      ),
    );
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

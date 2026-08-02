import 'package:flutter/material.dart';
import 'package:fakeshop/theme/app_theme.dart';

// Custom pill AppBar — anatomy locked from reference image:
// [hamburger circle | back+label pill | profile circle]
class ProductsAppBarWidget extends StatelessWidget {
  final String currentCategory;
  final int cartCount;
  final String username;
  final VoidCallback onMenuTap;
  final VoidCallback onBackTap;
  final VoidCallback onProfileTap;
  final VoidCallback onCartTap;

  const ProductsAppBarWidget({
    super.key,
    required this.currentCategory,
    required this.cartCount,
    required this.username,
    required this.onMenuTap,
    required this.onBackTap,
    required this.onProfileTap,
    required this.onCartTap,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
      child: Row(
        children: [
          // Hamburger circle
          _CircleIconButton(icon: Icons.menu_rounded, onTap: onMenuTap),
          const SizedBox(width: 10),

          // Back + category pill — expands to fill space
          Expanded(
            child: InkWell(
              onTap: onBackTap,
              borderRadius: BorderRadius.circular(32),
              child: Container(
                height: 44,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(32),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withAlpha(15),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(
                      Icons.arrow_back_rounded,
                      size: 18,
                      color: AppTheme.textSecondary,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      currentCategory,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: AppTheme.textPrimary,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(width: 10),

          // Profile circle with cart badge
          Stack(
            clipBehavior: Clip.none,
            children: [
              _CircleIconButton(
                icon: Icons.person_outline_rounded,
                onTap: onProfileTap,
              ),
              if (cartCount > 0)
                Positioned(
                  top: -4,
                  right: -4,
                  child: Container(
                    padding: const EdgeInsets.all(4),
                    decoration: const BoxDecoration(
                      color: AppTheme.primary,
                      shape: BoxShape.circle,
                    ),
                    constraints: const BoxConstraints(
                      minWidth: 18,
                      minHeight: 18,
                    ),
                    child: Text(
                      cartCount > 99 ? '99+' : '$cartCount',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 9,
                        fontWeight: FontWeight.w700,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _CircleIconButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;

  const _CircleIconButton({required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(22),
      child: Container(
        width: 44,
        height: 44,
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
        child: Icon(icon, size: 20, color: AppTheme.textPrimary),
      ),
    );
  }
}

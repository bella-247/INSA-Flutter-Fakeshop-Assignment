import 'package:flutter/material.dart';
import 'package:fakeshop/theme/app_theme.dart';

// BottomSummaryBar — anatomy locked from reference image:
// fixed bottom sheet — Row [item count text | price bold large]
// background: light grey surface, rounded top corners
class BottomSummaryBarWidget extends StatelessWidget {
  final int quantity;
  final double totalPrice;

  const BottomSummaryBarWidget({
    super.key,
    required this.quantity,
    required this.totalPrice,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFFF0F0F0),
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(15),
            blurRadius: 12,
            offset: const Offset(0, -3),
          ),
        ],
      ),
      padding: EdgeInsets.fromLTRB(
        24,
        16,
        24,
        MediaQuery.of(context).padding.bottom + 16,
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // Item count
          Text(
            '$quantity item${quantity == 1 ? '' : 's'}',
            style: theme.textTheme.titleMedium?.copyWith(
              color: AppTheme.textSecondary,
              fontWeight: FontWeight.w500,
            ),
          ),

          // Total price — bold large
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 200),
            child: Text(
              '\$ ${totalPrice.toStringAsFixed(2)}',
              key: ValueKey(totalPrice),
              style: theme.textTheme.headlineMedium?.copyWith(
                fontWeight: FontWeight.w800,
                color: AppTheme.textPrimary,
                letterSpacing: -0.5,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:fakeshop/theme/app_theme.dart';

class CheckoutOrderSummaryWidget extends StatelessWidget {
  final List<Map<String, dynamic>> items;
  final double subtotal;
  final double shipping;
  final double total;

  const CheckoutOrderSummaryWidget({
    super.key,
    required this.items,
    required this.subtotal,
    required this.shipping,
    required this.total,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      decoration: BoxDecoration(
        color: AppTheme.surfaceLight,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(10),
            blurRadius: 12,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            padding: const EdgeInsets.all(14),
            itemCount: items.length,
            separatorBuilder: (_, _) => const SizedBox(height: 10),
            itemBuilder: (context, i) {
              final item = items[i];
              final qty = (item['qty'] as int?) ?? 1;
              final price = (item['price'] as num).toDouble();
              return Row(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: Image.network(
                      item['image'] as String? ?? '',
                      width: 54,
                      height: 54,
                      fit: BoxFit.contain,
                      errorBuilder: (_, _, _) => Container(
                        width: 54,
                        height: 54,
                        color: AppTheme.surfaceVariantLight,
                        child: const Icon(
                          Icons.image_not_supported_outlined,
                          size: 20,
                          color: AppTheme.textMuted,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          item['title'] as String? ?? '',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: AppTheme.textPrimary,
                            fontWeight: FontWeight.w500,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 2),
                        Text('Qty: $qty', style: theme.textTheme.bodySmall),
                      ],
                    ),
                  ),
                  Text(
                    '\$${(price * qty).toStringAsFixed(2)}',
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              );
            },
          ),
          Divider(height: 1, color: AppTheme.textMuted.withAlpha(40)),
          Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              children: [
                _PriceLine(
                  label: 'Subtotal',
                  value: '\$${subtotal.toStringAsFixed(2)}',
                ),
                const SizedBox(height: 6),
                _PriceLine(
                  label: 'Shipping',
                  value: shipping == 0
                      ? 'Free'
                      : '\$${shipping.toStringAsFixed(2)}',
                  valueColor: shipping == 0 ? AppTheme.primary : null,
                ),
                const SizedBox(height: 8),
                Divider(height: 1, color: AppTheme.textMuted.withAlpha(40)),
                const SizedBox(height: 8),
                _PriceLine(
                  label: 'Total',
                  value: '\$${total.toStringAsFixed(2)}',
                  isBold: true,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _PriceLine extends StatelessWidget {
  final String label;
  final String value;
  final bool isBold;
  final Color? valueColor;

  const _PriceLine({
    required this.label,
    required this.value,
    this.isBold = false,
    this.valueColor,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: isBold
              ? theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                )
              : theme.textTheme.bodyMedium,
        ),
        Text(
          value,
          style: isBold
              ? theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: AppTheme.primary,
                )
              : theme.textTheme.bodyMedium?.copyWith(
                  color: valueColor ?? AppTheme.textPrimary,
                  fontWeight: FontWeight.w500,
                ),
        ),
      ],
    );
  }
}

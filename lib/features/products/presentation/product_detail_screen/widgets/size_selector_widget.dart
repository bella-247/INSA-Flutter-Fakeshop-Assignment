import 'package:flutter/material.dart';
import 'package:fakeshop/theme/app_theme.dart';

// SizeSelector — anatomy locked from reference image:
// Row with minus circle + number labels + plus circle (handled by ActionRow)
// selected size = bold weight + upward arrow indicator below
class SizeSelectorWidget extends StatelessWidget {
  final List<int> sizes;
  final int selectedIndex;
  final ValueChanged<int> onSelected;

  const SizeSelectorWidget({
    super.key,
    required this.sizes,
    required this.selectedIndex,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'EU Size',
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 12),
        Row(
          children: List.generate(sizes.length, (i) {
            final isSelected = i == selectedIndex;
            return GestureDetector(
              onTap: () => onSelected(i),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                curve: Curves.easeOutCubic,
                width: 48,
                height: 48,
                margin: const EdgeInsets.only(right: 8),
                decoration: BoxDecoration(
                  color: isSelected
                      ? AppTheme.primary.withAlpha(26)
                      : Colors.transparent,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: isSelected ? AppTheme.primary : Colors.transparent,
                    width: 1.5,
                  ),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    AnimatedDefaultTextStyle(
                      duration: const Duration(milliseconds: 200),
                      style: TextStyle(
                        fontSize: isSelected ? 16 : 14,
                        fontWeight: isSelected
                            ? FontWeight.w800
                            : FontWeight.w400,
                        color: isSelected
                            ? AppTheme.primary
                            : AppTheme.textSecondary,
                        fontFamily: 'Outfit',
                      ),
                      child: Text('${sizes[i]}'),
                    ),
                    // Upward arrow indicator below selected
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      height: isSelected ? 6 : 0,
                      child: isSelected
                          ? const Icon(
                              Icons.arrow_drop_up_rounded,
                              color: AppTheme.primary,
                              size: 12,
                            )
                          : const SizedBox.shrink(),
                    ),
                  ],
                ),
              ),
            );
          }),
        ),
      ],
    );
  }
}

import 'package:flutter/material.dart';
import 'package:fakeshop/theme/app_theme.dart';

// ColorSelector — anatomy locked from reference image:
// vertical column of small colored squares (~28px),
// selected = outlined square border, unselected = no border
class ColorSelectorWidget extends StatelessWidget {
  final List<Color> colors;
  final int selectedIndex;
  final ValueChanged<int> onSelected;

  const ColorSelectorWidget({
    super.key,
    required this.colors,
    required this.selectedIndex,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(colors.length, (i) {
        final isSelected = i == selectedIndex;
        return GestureDetector(
          onTap: () => onSelected(i),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            width: 30,
            height: 30,
            margin: const EdgeInsets.only(bottom: 10),
            decoration: BoxDecoration(
              color: isSelected ? Colors.white : Colors.transparent,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                color: isSelected ? AppTheme.textSecondary : Colors.transparent,
                width: 2,
              ),
            ),
            child: Center(
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                width: isSelected ? 20 : 26,
                height: isSelected ? 20 : 26,
                decoration: BoxDecoration(
                  color: colors[i],
                  borderRadius: BorderRadius.circular(isSelected ? 5 : 7),
                ),
              ),
            ),
          ),
        );
      }),
    );
  }
}

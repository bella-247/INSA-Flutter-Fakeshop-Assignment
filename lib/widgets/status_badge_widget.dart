import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

enum BadgeStatus { success, warning, error, info, neutral }

class StatusBadgeWidget extends StatelessWidget {
  final String label;
  final BadgeStatus status;
  final double? fontSize;

  const StatusBadgeWidget({
    super.key,
    required this.label,
    this.status = BadgeStatus.neutral,
    this.fontSize,
  });

  Color _bgColor() {
    switch (status) {
      case BadgeStatus.success:
        return AppTheme.primaryContainer;
      case BadgeStatus.warning:
        return const Color(0xFFFEF3C7);
      case BadgeStatus.error:
        return const Color(0xFFFEE2E2);
      case BadgeStatus.info:
        return const Color(0xFFDBEAFE);
      case BadgeStatus.neutral:
        return const Color(0xFFF0F0F0);
    }
  }

  Color _textColor() {
    switch (status) {
      case BadgeStatus.success:
        return AppTheme.primaryDark;
      case BadgeStatus.warning:
        return AppTheme.warning;
      case BadgeStatus.error:
        return AppTheme.error;
      case BadgeStatus.info:
        return const Color(0xFF1D4ED8);
      case BadgeStatus.neutral:
        return AppTheme.textSecondary;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: _bgColor(),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: _textColor(),
          fontSize: fontSize ?? 11,
          fontWeight: FontWeight.w600,
          letterSpacing: 0.2,
        ),
      ),
    );
  }
}

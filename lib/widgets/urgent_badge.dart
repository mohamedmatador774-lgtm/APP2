import 'package:flutter/material.dart';
import '../core/constants.dart';

class UrgentBadge extends StatelessWidget {
  final String label;
  final IconData? icon;
  final bool isCritical;

  const UrgentBadge({
    super.key,
    this.label = 'حالة حرجة',
    this.icon = Icons.warning_amber_rounded,
    this.isCritical = true,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    final bgColor = isCritical
        ? (isDark ? AppColors.darkPrimaryContainer : AppColors.primaryContainer)
        : (isDark ? AppColors.darkSurfaceContainer : AppColors.surfaceVariant);

    final textColor = isCritical
        ? AppColors.primary
        : (isDark ? AppColors.darkTextSecondary : AppColors.textSecondary);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 14, color: textColor),
            const SizedBox(width: 4),
          ],
          Text(
            label,
            style: theme.textTheme.labelMedium?.copyWith(
              color: textColor,
              fontWeight: FontWeight.w700,
              fontSize: 11,
            ),
          ),
        ],
      ),
    );
  }
}

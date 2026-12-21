import 'package:flutter/material.dart';
import '../core/constants.dart';

class BloodTypeChip extends StatelessWidget {
  final String bloodType;
  final bool isSelected;
  final VoidCallback? onTap;
  final double fontSize;

  const BloodTypeChip({
    super.key,
    required this.bloodType,
    this.isSelected = false,
    this.onTap,
    this.fontSize = 14,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    final bgColor = isSelected
        ? (isDark ? AppColors.darkPrimaryContainer : AppColors.primaryContainer)
        : (isDark ? AppColors.darkSurface : AppColors.surface);

    final borderColor = isSelected
        ? AppColors.primary
        : (isDark ? AppColors.darkBorder : AppColors.border);

    final textColor = isSelected
        ? AppColors.primary
        : (isDark ? AppColors.darkTextPrimary : AppColors.textPrimary);

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(24),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(
            color: borderColor,
            width: isSelected ? 1.5 : 1.0,
          ),
        ),
        child: Text(
          bloodType,
          style: theme.textTheme.labelLarge?.copyWith(
            color: textColor,
            fontSize: fontSize,
            fontWeight: isSelected ? FontWeight.w700 : FontWeight.w600,
          ),
        ),
      ),
    );
  }
}

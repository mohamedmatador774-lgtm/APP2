import 'package:flutter/material.dart';
import '../core/constants.dart';
import '../models/donor_model.dart';
import 'blood_type_chip.dart';
import 'outlined_app_button.dart';

class DonorCard extends StatelessWidget {
  final DonorModel donor;
  final VoidCallback? onContactPressed;
  final VoidCallback? onTap;

  const DonorCard({
    super.key,
    required this.donor,
    this.onContactPressed,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Card(
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(
          color: isDark ? AppColors.darkBorder : AppColors.border,
          width: 1,
        ),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            children: [
              Row(
                children: [
                  // Avatar with availability dot indicator
                  Stack(
                    children: [
                      CircleAvatar(
                        radius: 24,
                        backgroundColor: AppColors.primaryContainer,
                        child: Text(
                          donor.name.isNotEmpty ? donor.name.substring(0, 1) : 'م',
                          style: theme.textTheme.titleMedium?.copyWith(
                            color: AppColors.primary,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      Positioned(
                        bottom: 0,
                        right: 0,
                        child: Container(
                          width: 12,
                          height: 12,
                          decoration: BoxDecoration(
                            color: donor.isAvailable ? AppColors.success : AppColors.textDisabled,
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: isDark ? AppColors.darkSurface : AppColors.surface,
                              width: 2,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(width: 12),
                  // Donor Info
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                donor.name,
                                style: theme.textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.w700,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            BloodTypeChip(
                              bloodType: donor.bloodType,
                              isSelected: true,
                              fontSize: 12,
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${donor.city}، ${donor.neighborhood} • يبعد ${donor.distanceKm} كم',
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: isDark ? AppColors.darkTextSecondary : AppColors.textSecondary,
                            fontSize: 13,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Row(
                          children: [
                            Icon(
                              Icons.speed_rounded,
                              size: 14,
                              color: isDark ? AppColors.darkTextSecondary : AppColors.textSecondary,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              'معدل الاستجابة: ${donor.responseRatePercentage}%',
                              style: theme.textTheme.labelMedium?.copyWith(
                                color: AppColors.success,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              // Contact button
              OutlinedAppButton(
                text: 'تواصل مع المتبرع',
                icon: Icons.phone_rounded,
                height: 40,
                onPressed: onContactPressed,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

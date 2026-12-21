import 'package:flutter/material.dart';
import '../core/constants.dart';
import '../models/blood_request_model.dart';

class HospitalRequestCard extends StatelessWidget {
  final BloodRequestModel request;
  final VoidCallback? onDonatePressed;
  final VoidCallback? onTap;
  final VoidCallback? onSharePressed;
  final VoidCallback? onDirectionsPressed;

  const HospitalRequestCard({
    super.key,
    required this.request,
    this.onDonatePressed,
    this.onTap,
    this.onSharePressed,
    this.onDirectionsPressed,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final isCritical = request.urgencyLevel.contains('حرجة');
    final isUrgent = isCritical || request.urgencyLevel.contains('عاجل');

    final stripeColor = isUrgent ? AppColors.primary : AppColors.success;
    final badgeLabel = isCritical
        ? 'حالة حرجة'
        : (isUrgent ? 'عاجل' : request.urgencyLevel);
    final badgeIcon = isCritical
        ? Icons.local_fire_department_outlined
        : (isUrgent ? Icons.warning_amber_rounded : Icons.info_outline_rounded);

    final primaryButtonLabel = isCritical ? 'تواصل الآن' : 'تبرع لهذه الحالة';
    final primaryButtonIcon =
        isCritical ? Icons.phone_outlined : Icons.volunteer_activism_outlined;
    final secondaryIcon =
        isCritical ? Icons.share_outlined : Icons.directions_outlined;
    final secondaryTooltip = isCritical ? 'مشاركة البلاغ' : 'الاتجاهات';
    final onSecondary = isCritical ? onSharePressed : onDirectionsPressed;

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurface : AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isDark ? AppColors.darkBorder : AppColors.border,
          width: 1,
        ),
        boxShadow: isDark
            ? null
            : [
                BoxShadow(
                  color: Colors.black.withAlpha(10),
                  blurRadius: 10,
                  offset: const Offset(0, 3),
                ),
              ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(15),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: onTap,
            child: IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.all(14),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildHeader(
                            theme,
                            isDark,
                            badgeLabel: badgeLabel,
                            badgeIcon: badgeIcon,
                            isUrgent: isUrgent,
                          ),
                          const SizedBox(height: 12),
                          _buildBloodInfoBox(theme, isDark),
                          const SizedBox(height: 12),
                          _buildActionRow(
                            theme,
                            isDark,
                            primaryLabel: primaryButtonLabel,
                            primaryIcon: primaryButtonIcon,
                            secondaryIcon: secondaryIcon,
                            secondaryTooltip: secondaryTooltip,
                            onSecondaryPressed: onSecondary,
                          ),
                        ],
                      ),
                    ),
                  ),
                  // Vertical accent stripe on the left edge (RTL end)
                  Container(
                    width: 4.5,
                    color: stripeColor,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(
    ThemeData theme,
    bool isDark, {
    required String badgeLabel,
    required IconData badgeIcon,
    required bool isUrgent,
  }) {
    final secondaryTextColor =
        isDark ? AppColors.darkTextSecondary : AppColors.textSecondary;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                request.hospitalName,
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                  fontSize: 15.5,
                  height: 1.3,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 4),
              Row(
                children: [
                  Icon(
                    Icons.location_on_outlined,
                    size: 14,
                    color: secondaryTextColor,
                  ),
                  const SizedBox(width: 4),
                  Expanded(
                    child: Text(
                      request.locationAddress,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: secondaryTextColor,
                        fontSize: 12,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(width: 8),
        Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(
                color: isUrgent
                    ? (isDark
                        ? AppColors.darkPrimaryContainer
                        : AppColors.primaryContainer)
                    : (isDark
                        ? AppColors.darkSurfaceContainer
                        : AppColors.surfaceVariant),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: isUrgent
                      ? AppColors.primary.withAlpha(50)
                      : Colors.transparent,
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    badgeIcon,
                    size: 14,
                    color: isUrgent ? AppColors.primary : secondaryTextColor,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    badgeLabel,
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: isUrgent ? AppColors.primary : secondaryTextColor,
                      fontWeight: FontWeight.w700,
                      fontSize: 11,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 5),
            Text(
              '• ${request.distanceKm} كم',
              style: theme.textTheme.labelSmall?.copyWith(
                color: secondaryTextColor,
                fontSize: 11,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildBloodInfoBox(ThemeData theme, bool isDark) {
    final secondaryTextColor =
        isDark ? AppColors.darkTextSecondary : AppColors.textSecondary;

    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurfaceContainer : AppColors.background,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isDark ? AppColors.darkBorder : AppColors.divider,
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: AppColors.primary,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Directionality(
              textDirection: TextDirection.ltr,
              child: Text(
                request.bloodType,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                  fontFamily: 'Cairo',
                ),
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text.rich(
                  TextSpan(
                    text: 'المطلوب: ',
                    style: theme.textTheme.labelLarge?.copyWith(
                      fontWeight: FontWeight.w700,
                      fontSize: 13.5,
                    ),
                    children: [
                      TextSpan(
                        text: '${request.unitsNeeded} أكياس دم',
                        style: const TextStyle(
                          color: AppColors.primary,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 2),
                Text(
                  request.patientRoom,
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: secondaryTextColor,
                    fontSize: 11,
                    fontWeight: FontWeight.w500,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.access_time_rounded,
                size: 13,
                color: secondaryTextColor,
              ),
              const SizedBox(width: 4),
              Text(
                request.createdAtLabel,
                style: theme.textTheme.labelSmall?.copyWith(
                  color: secondaryTextColor,
                  fontSize: 11,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildActionRow(
    ThemeData theme,
    bool isDark, {
    required String primaryLabel,
    required IconData primaryIcon,
    required IconData secondaryIcon,
    required String secondaryTooltip,
    VoidCallback? onSecondaryPressed,
  }) {
    return Row(
      children: [
        Expanded(
          child: SizedBox(
            height: 44,
            child: ElevatedButton.icon(
              onPressed: onDonatePressed ?? onTap,
              icon: Icon(primaryIcon, size: 18),
              label: Text(
                primaryLabel,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                elevation: 0,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(22),
                ),
                textStyle: const TextStyle(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w700,
                  fontFamily: 'Cairo',
                ),
              ),
            ),
          ),
        ),
        const SizedBox(width: 10),
        Tooltip(
          message: secondaryTooltip,
          child: InkWell(
            onTap: onSecondaryPressed ?? onTap,
            borderRadius: BorderRadius.circular(22),
            child: Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: isDark ? AppColors.darkSurfaceContainer : AppColors.surface,
                shape: BoxShape.circle,
                border: Border.all(
                  color: isDark ? AppColors.darkBorder : AppColors.border,
                ),
              ),
              child: Icon(
                secondaryIcon,
                size: 20,
                color: isDark ? AppColors.darkTextPrimary : AppColors.textPrimary,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

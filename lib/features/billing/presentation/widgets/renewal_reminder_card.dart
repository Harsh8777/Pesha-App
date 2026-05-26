import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';

/// Upcoming renewal alert card with countdown, plan name, and amount.
class RenewalReminderCard extends StatelessWidget {
  const RenewalReminderCard({
    super.key,
    required this.daysUntilRenewal,
    required this.planName,
    required this.amount,
    required this.currency,
    this.onManage,
  });

  /// Number of days until next renewal.
  final int daysUntilRenewal;

  /// Name of the plan being renewed.
  final String planName;

  /// Renewal amount.
  final double amount;

  /// Currency code.
  final String currency;

  /// Callback when "Manage" is tapped.
  final VoidCallback? onManage;

  @override
  Widget build(BuildContext context) {
    if (daysUntilRenewal > 30) return const SizedBox.shrink();

    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isUrgent = daysUntilRenewal <= 7;

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
      padding: AppSpacing.cardPadding,
      decoration: BoxDecoration(
        gradient: isUrgent
            ? LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  AppColors.softGold.withOpacity(0.15),
                  AppColors.softGold.withOpacity(0.05),
                ],
              )
            : null,
        color: isUrgent
            ? null
            : (isDark
                ? AppColors.darkSurfaceElevated
                : AppColors.premiumOffWhite),
        borderRadius: AppSpacing.borderRadiusMd,
        border: Border.all(
          color: isUrgent
              ? AppColors.softGold.withOpacity(0.4)
              : (isDark ? AppColors.darkBorder : AppColors.lightBorder),
          width: isUrgent ? 1.5 : 1,
        ),
        boxShadow: isUrgent ? AppSpacing.shadowGold : AppSpacing.shadowSm,
      ),
      child: Row(
        children: [
          // Countdown circle
          Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: isUrgent
                  ? AppColors.softGold.withOpacity(0.15)
                  : (isDark
                      ? AppColors.darkSurface
                      : AppColors.warmBeige),
              border: Border.all(
                color: isUrgent
                    ? AppColors.softGold
                    : (isDark ? AppColors.darkBorder : AppColors.lightBorder),
                width: 2,
              ),
            ),
            child: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    '$daysUntilRenewal',
                    style: Theme.of(context).textTheme.labelLarge?.copyWith(
                          fontWeight: FontWeight.w700,
                          color: isUrgent ? AppColors.softGold : null,
                          fontSize: 16,
                          height: 1,
                        ),
                  ),
                  Text(
                    'days',
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                          color: isDark
                              ? AppColors.textTertiaryDark
                              : AppColors.textTertiaryLight,
                          fontSize: 9,
                        ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          // Content
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Upcoming Renewal',
                  style: Theme.of(context).textTheme.labelLarge?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                ),
                const SizedBox(height: AppSpacing.xxs),
                Text(
                  '$planName plan - $currency ${amount.toStringAsFixed(0)}',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: isDark
                            ? AppColors.textSecondaryDark
                            : AppColors.textSecondaryLight,
                      ),
                ),
              ],
            ),
          ),
          // Manage button
          if (onManage != null)
            GestureDetector(
              onTap: onManage,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.md,
                  vertical: AppSpacing.sm,
                ),
                decoration: BoxDecoration(
                  color: isUrgent
                      ? AppColors.softGold
                      : (isDark
                          ? AppColors.darkSurface
                          : AppColors.warmBeige),
                  borderRadius: AppSpacing.borderRadiusSm,
                ),
                child: Text(
                  'Manage',
                  style: Theme.of(context).textTheme.labelMedium?.copyWith(
                        color: isUrgent
                            ? Colors.white
                            : AppColors.softGold,
                        fontWeight: FontWeight.w600,
                      ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

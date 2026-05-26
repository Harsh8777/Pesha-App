import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../data/repositories/billing_repository.dart';

/// Subscription plan card with name, price, features list, popular badge,
/// CTA button, and current plan indicator.
class PlanCard extends StatelessWidget {
  const PlanCard({
    super.key,
    required this.plan,
    this.isCurrentPlan = false,
    this.showMonthly = true,
    this.onSelect,
  });

  /// The plan to display.
  final PlanModel plan;

  /// Whether this is the user's current plan.
  final bool isCurrentPlan;

  /// Whether to show monthly (true) or annual (false) pricing.
  final bool showMonthly;

  /// Callback when the plan CTA is tapped.
  final VoidCallback? onSelect;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      decoration: BoxDecoration(
        color: isDark
            ? AppColors.darkSurfaceElevated
            : AppColors.premiumOffWhite,
        borderRadius: AppSpacing.borderRadiusMd,
        border: Border.all(
          color: plan.isPopular
              ? AppColors.softGold
              : (isCurrentPlan
                  ? AppColors.success.withOpacity(0.5)
                  : (isDark ? AppColors.darkBorder : AppColors.lightBorder)),
          width: plan.isPopular || isCurrentPlan ? 1.5 : 1,
        ),
        boxShadow: plan.isPopular ? AppSpacing.shadowGold : AppSpacing.shadowSm,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header with popular badge
          if (plan.isPopular || isCurrentPlan)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(
                vertical: AppSpacing.sm,
              ),
              decoration: BoxDecoration(
                color: plan.isPopular
                    ? AppColors.softGold
                    : AppColors.success,
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(AppSpacing.radiusMd - 1),
                  topRight: Radius.circular(AppSpacing.radiusMd - 1),
                ),
              ),
              child: Center(
                child: Text(
                  isCurrentPlan ? 'CURRENT PLAN' : 'MOST POPULAR',
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 1,
                      ),
                ),
              ),
            ),
          // Content
          Padding(
            padding: AppSpacing.cardPadding,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Plan name
                Text(
                  plan.name,
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                ),
                const SizedBox(height: AppSpacing.xs),
                // Description
                Text(
                  plan.description,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: isDark
                            ? AppColors.textSecondaryDark
                            : AppColors.textSecondaryLight,
                      ),
                ),
                const SizedBox(height: AppSpacing.lg),
                // Price
                Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      showMonthly
                          ? plan.formattedMonthlyPrice
                          : plan.formattedAnnualPrice,
                      style:
                          Theme.of(context).textTheme.headlineMedium?.copyWith(
                                fontWeight: FontWeight.w700,
                                color: plan.isPopular
                                    ? AppColors.softGold
                                    : null,
                              ),
                    ),
                    const SizedBox(width: AppSpacing.xs),
                    Padding(
                      padding: const EdgeInsets.only(bottom: 4),
                      child: Text(
                        showMonthly ? '/month' : '/year',
                        style:
                            Theme.of(context).textTheme.bodySmall?.copyWith(
                                  color: isDark
                                      ? AppColors.textTertiaryDark
                                      : AppColors.textTertiaryLight,
                                ),
                      ),
                    ),
                  ],
                ),
                if (!showMonthly) ...[
                  const SizedBox(height: AppSpacing.xxs),
                  Text(
                    'Save ${_getAnnualSavings()}%',
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                          color: AppColors.success,
                          fontWeight: FontWeight.w600,
                        ),
                  ),
                ],
                const SizedBox(height: AppSpacing.lg),
                // Features list
                ...plan.features.map((feature) => Padding(
                      padding:
                          const EdgeInsets.only(bottom: AppSpacing.sm),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Icon(
                            Icons.check_circle,
                            size: 16,
                            color: plan.isPopular
                                ? AppColors.softGold
                                : AppColors.success,
                          ),
                          const SizedBox(width: AppSpacing.sm),
                          Expanded(
                            child: Text(
                              feature,
                              style: Theme.of(context)
                                  .textTheme
                                  .bodySmall
                                  ?.copyWith(
                                    color: isDark
                                        ? AppColors.textPrimaryDark
                                        : AppColors.textPrimaryLight,
                                  ),
                            ),
                          ),
                        ],
                      ),
                    )),
                const SizedBox(height: AppSpacing.lg),
                // CTA button
                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: isCurrentPlan
                      ? OutlinedButton(
                          onPressed: null,
                          style: OutlinedButton.styleFrom(
                            side: BorderSide(
                              color: isDark
                                  ? AppColors.darkBorder
                                  : AppColors.lightBorder,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: AppSpacing.borderRadiusSm,
                            ),
                          ),
                          child: Text(
                            'Current Plan',
                            style: Theme.of(context)
                                .textTheme
                                .labelLarge
                                ?.copyWith(
                                  color: isDark
                                      ? AppColors.textTertiaryDark
                                      : AppColors.textTertiaryLight,
                                ),
                          ),
                        )
                      : ElevatedButton(
                          onPressed: onSelect,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: plan.isPopular
                                ? AppColors.softGold
                                : (isDark
                                    ? AppColors.darkSurface
                                    : AppColors.matteBlack),
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: AppSpacing.borderRadiusSm,
                            ),
                            elevation: 0,
                          ),
                          child: Text(
                            'Upgrade',
                            style: Theme.of(context)
                                .textTheme
                                .labelLarge
                                ?.copyWith(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w600,
                                ),
                          ),
                        ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  int _getAnnualSavings() {
    final monthlyTotal = plan.monthlyPrice * 12;
    final savings = ((monthlyTotal - plan.annualPrice) / monthlyTotal * 100);
    return savings.round();
  }
}

import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../domain/models/service_application_model.dart';

/// Comparison pricing table for 2-3 service tiers (Basic, Standard, Premium).
///
/// Displays feature checkmarks, pricing, and a highlighted recommended tier.
class PricingTable extends StatelessWidget {
  const PricingTable({
    super.key,
    required this.serviceName,
    required this.basePrice,
    this.selectedTier = ServiceTier.standard,
    this.onTierSelected,
  });

  /// Service name for context.
  final String serviceName;

  /// Base price to calculate tier pricing.
  final double basePrice;

  /// Currently selected tier.
  final ServiceTier selectedTier;

  /// Callback when a tier is selected.
  final void Function(ServiceTier)? onTierSelected;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Choose Your Plan',
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
        ),
        const SizedBox(height: AppSpacing.lg),
        Row(
          children: [
            Expanded(
              child: _TierCard(
                tier: ServiceTier.basic,
                title: 'Basic',
                price: basePrice * 0.7,
                features: const [
                  'Standard Processing',
                  'Email Support',
                  'Basic Documents',
                ],
                excludedFeatures: const [
                  'Priority Processing',
                  'Dedicated Manager',
                  'Post-Service Support',
                ],
                isSelected: selectedTier == ServiceTier.basic,
                isRecommended: false,
                onTap: () => onTierSelected?.call(ServiceTier.basic),
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: _TierCard(
                tier: ServiceTier.standard,
                title: 'Standard',
                price: basePrice,
                features: const [
                  'Standard Processing',
                  'Email + Chat Support',
                  'All Documents',
                  'Priority Processing',
                  'Dedicated Manager',
                ],
                excludedFeatures: const [
                  'Post-Service Support',
                ],
                isSelected: selectedTier == ServiceTier.standard,
                isRecommended: true,
                onTap: () => onTierSelected?.call(ServiceTier.standard),
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: _TierCard(
                tier: ServiceTier.premium,
                title: 'Premium',
                price: basePrice * 1.5,
                features: const [
                  'Express Processing',
                  'Priority Support 24/7',
                  'All Documents',
                  'Priority Processing',
                  'Dedicated Manager',
                  '1 Year Post-Service Support',
                ],
                excludedFeatures: const [],
                isSelected: selectedTier == ServiceTier.premium,
                isRecommended: false,
                onTap: () => onTierSelected?.call(ServiceTier.premium),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _TierCard extends StatelessWidget {
  const _TierCard({
    required this.tier,
    required this.title,
    required this.price,
    required this.features,
    required this.excludedFeatures,
    required this.isSelected,
    required this.isRecommended,
    required this.onTap,
  });

  final ServiceTier tier;
  final String title;
  final double price;
  final List<String> features;
  final List<String> excludedFeatures;
  final bool isSelected;
  final bool isRecommended;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.all(AppSpacing.md),
        decoration: BoxDecoration(
          color: isSelected
              ? AppColors.softGold.withOpacity(0.05)
              : (isDark
                  ? AppColors.darkSurfaceElevated
                  : AppColors.premiumOffWhite),
          borderRadius: AppSpacing.borderRadiusMd,
          border: Border.all(
            color: isSelected
                ? AppColors.softGold
                : (isDark ? AppColors.darkBorder : AppColors.lightBorder),
            width: isSelected ? 2 : 1,
          ),
          boxShadow: isSelected ? AppSpacing.shadowGold : null,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (isRecommended) ...[
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.sm,
                  vertical: AppSpacing.xxs,
                ),
                decoration: BoxDecoration(
                  color: AppColors.softGold,
                  borderRadius: AppSpacing.borderRadiusXs,
                ),
                child: Text(
                  'RECOMMENDED',
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        color: AppColors.matteBlack,
                        fontWeight: FontWeight.w700,
                        fontSize: 8,
                        letterSpacing: 0.5,
                      ),
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
            ],
            Text(
              title,
              style: Theme.of(context).textTheme.labelLarge?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
            ),
            const SizedBox(height: AppSpacing.xs),
            RichText(
              text: TextSpan(
                children: [
                  TextSpan(
                    text: 'INR ${price.toStringAsFixed(0)}',
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                          color: AppColors.softGold,
                        ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            const Divider(height: 1),
            const SizedBox(height: AppSpacing.md),
            ...features.map((feature) => Padding(
                  padding: const EdgeInsets.only(bottom: AppSpacing.xs),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(
                        Icons.check_circle,
                        size: 14,
                        color: AppColors.success,
                      ),
                      const SizedBox(width: AppSpacing.xs),
                      Expanded(
                        child: Text(
                          feature,
                          style: Theme.of(context)
                              .textTheme
                              .labelSmall
                              ?.copyWith(height: 1.3),
                        ),
                      ),
                    ],
                  ),
                )),
            ...excludedFeatures.map((feature) => Padding(
                  padding: const EdgeInsets.only(bottom: AppSpacing.xs),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(
                        Icons.remove_circle_outline,
                        size: 14,
                        color: AppColors.mediumGray.withOpacity(0.5),
                      ),
                      const SizedBox(width: AppSpacing.xs),
                      Expanded(
                        child: Text(
                          feature,
                          style:
                              Theme.of(context).textTheme.labelSmall?.copyWith(
                                    color: AppColors.mediumGray,
                                    height: 1.3,
                                  ),
                        ),
                      ),
                    ],
                  ),
                )),
          ],
        ),
      ),
    );
  }
}

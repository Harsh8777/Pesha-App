import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../shared/models/service_model.dart';

/// Category filter pill buttons for the service marketplace.
///
/// Displays category options: Registration, Tax, Compliance, IP, Licenses
/// with active state highlighting.
class ServiceCategoryChip extends StatelessWidget {
  const ServiceCategoryChip({
    super.key,
    required this.label,
    required this.isActive,
    required this.onTap,
    this.icon,
  });

  /// Chip label text.
  final String label;

  /// Whether this chip is currently active/selected.
  final bool isActive;

  /// Callback when the chip is tapped.
  final VoidCallback onTap;

  /// Optional leading icon.
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.sm,
        ),
        decoration: BoxDecoration(
          color: isActive
              ? AppColors.softGold.withOpacity(0.15)
              : (isDark
                  ? AppColors.darkSurfaceElevated
                  : AppColors.premiumOffWhite),
          borderRadius: AppSpacing.borderRadiusXl,
          border: Border.all(
            color: isActive
                ? AppColors.softGold
                : (isDark ? AppColors.darkBorder : AppColors.lightBorder),
            width: isActive ? 1.5 : 1,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null) ...[
              Icon(
                icon,
                size: 16,
                color: isActive
                    ? AppColors.softGold
                    : (isDark
                        ? AppColors.textSecondaryDark
                        : AppColors.textSecondaryLight),
              ),
              const SizedBox(width: AppSpacing.xs),
            ],
            Text(
              label,
              style: Theme.of(context).textTheme.labelMedium?.copyWith(
                    color: isActive
                        ? AppColors.softGold
                        : (isDark
                            ? AppColors.textSecondaryDark
                            : AppColors.textSecondaryLight),
                    fontWeight: isActive ? FontWeight.w600 : FontWeight.w500,
                  ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Category chip bar widget that displays all available categories.
class ServiceCategoryChipBar extends StatelessWidget {
  const ServiceCategoryChipBar({
    super.key,
    required this.selectedCategory,
    required this.onCategorySelected,
  });

  /// Currently selected category (null for "All").
  final ServiceCategory? selectedCategory;

  /// Callback when a category is selected.
  final void Function(ServiceCategory?) onCategorySelected;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 40,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
        children: [
          ServiceCategoryChip(
            label: 'All',
            isActive: selectedCategory == null,
            onTap: () => onCategorySelected(null),
            icon: Icons.apps_outlined,
          ),
          const SizedBox(width: AppSpacing.sm),
          ServiceCategoryChip(
            label: 'Registration',
            isActive:
                selectedCategory == ServiceCategory.companyRegistration,
            onTap: () =>
                onCategorySelected(ServiceCategory.companyRegistration),
            icon: Icons.business_outlined,
          ),
          const SizedBox(width: AppSpacing.sm),
          ServiceCategoryChip(
            label: 'Tax',
            isActive: selectedCategory == ServiceCategory.taxCompliance,
            onTap: () =>
                onCategorySelected(ServiceCategory.taxCompliance),
            icon: Icons.receipt_long_outlined,
          ),
          const SizedBox(width: AppSpacing.sm),
          ServiceCategoryChip(
            label: 'IP & Legal',
            isActive: selectedCategory == ServiceCategory.legalServices,
            onTap: () =>
                onCategorySelected(ServiceCategory.legalServices),
            icon: Icons.gavel_outlined,
          ),
          const SizedBox(width: AppSpacing.sm),
          ServiceCategoryChip(
            label: 'Licenses',
            isActive: selectedCategory == ServiceCategory.licenses,
            onTap: () => onCategorySelected(ServiceCategory.licenses),
            icon: Icons.verified_outlined,
          ),
          const SizedBox(width: AppSpacing.sm),
          ServiceCategoryChip(
            label: 'Accounting',
            isActive: selectedCategory == ServiceCategory.accounting,
            onTap: () => onCategorySelected(ServiceCategory.accounting),
            icon: Icons.calculate_outlined,
          ),
        ],
      ),
    );
  }
}

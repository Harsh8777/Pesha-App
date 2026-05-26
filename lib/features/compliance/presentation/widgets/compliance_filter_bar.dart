import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../domain/providers/compliance_providers.dart';

/// Filter bar with type and status filter chips for compliance items.
///
/// Displays horizontally scrollable filter chips for compliance type
/// (GST, ROC, IT, TDS, PF/ESI) and status (all, pending, overdue, completed).
class ComplianceFilterBar extends ConsumerWidget {
  const ComplianceFilterBar({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final activeType = ref.watch(complianceTypeFilterProvider);
    final activeStatus = ref.watch(complianceStatusFilterProvider);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Type filters
        SizedBox(
          height: 40,
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
            children: [
              _FilterChip(
                label: 'All Types',
                isActive: activeType == ComplianceTypeFilter.all,
                onTap: () => ref
                    .read(complianceTypeFilterProvider.notifier)
                    .state = ComplianceTypeFilter.all,
                isDark: isDark,
              ),
              const SizedBox(width: AppSpacing.sm),
              _FilterChip(
                label: 'GST',
                isActive: activeType == ComplianceTypeFilter.gst,
                onTap: () => ref
                    .read(complianceTypeFilterProvider.notifier)
                    .state = ComplianceTypeFilter.gst,
                isDark: isDark,
              ),
              const SizedBox(width: AppSpacing.sm),
              _FilterChip(
                label: 'ROC',
                isActive: activeType == ComplianceTypeFilter.roc,
                onTap: () => ref
                    .read(complianceTypeFilterProvider.notifier)
                    .state = ComplianceTypeFilter.roc,
                isDark: isDark,
              ),
              const SizedBox(width: AppSpacing.sm),
              _FilterChip(
                label: 'Income Tax',
                isActive: activeType == ComplianceTypeFilter.incomeTax,
                onTap: () => ref
                    .read(complianceTypeFilterProvider.notifier)
                    .state = ComplianceTypeFilter.incomeTax,
                isDark: isDark,
              ),
              const SizedBox(width: AppSpacing.sm),
              _FilterChip(
                label: 'TDS',
                isActive: activeType == ComplianceTypeFilter.tds,
                onTap: () => ref
                    .read(complianceTypeFilterProvider.notifier)
                    .state = ComplianceTypeFilter.tds,
                isDark: isDark,
              ),
              const SizedBox(width: AppSpacing.sm),
              _FilterChip(
                label: 'PF/ESI',
                isActive: activeType == ComplianceTypeFilter.pfEsi,
                onTap: () => ref
                    .read(complianceTypeFilterProvider.notifier)
                    .state = ComplianceTypeFilter.pfEsi,
                isDark: isDark,
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        // Status filters
        SizedBox(
          height: 40,
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
            children: [
              _FilterChip(
                label: 'All',
                isActive: activeStatus == ComplianceStatusFilter.all,
                onTap: () => ref
                    .read(complianceStatusFilterProvider.notifier)
                    .state = ComplianceStatusFilter.all,
                isDark: isDark,
                variant: _ChipVariant.status,
              ),
              const SizedBox(width: AppSpacing.sm),
              _FilterChip(
                label: 'Pending',
                isActive: activeStatus == ComplianceStatusFilter.pending,
                onTap: () => ref
                    .read(complianceStatusFilterProvider.notifier)
                    .state = ComplianceStatusFilter.pending,
                isDark: isDark,
                variant: _ChipVariant.status,
                dotColor: AppColors.warning,
              ),
              const SizedBox(width: AppSpacing.sm),
              _FilterChip(
                label: 'Overdue',
                isActive: activeStatus == ComplianceStatusFilter.overdue,
                onTap: () => ref
                    .read(complianceStatusFilterProvider.notifier)
                    .state = ComplianceStatusFilter.overdue,
                isDark: isDark,
                variant: _ChipVariant.status,
                dotColor: AppColors.error,
              ),
              const SizedBox(width: AppSpacing.sm),
              _FilterChip(
                label: 'Completed',
                isActive: activeStatus == ComplianceStatusFilter.completed,
                onTap: () => ref
                    .read(complianceStatusFilterProvider.notifier)
                    .state = ComplianceStatusFilter.completed,
                isDark: isDark,
                variant: _ChipVariant.status,
                dotColor: AppColors.success,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

enum _ChipVariant { type, status }

class _FilterChip extends StatelessWidget {
  const _FilterChip({
    required this.label,
    required this.isActive,
    required this.onTap,
    required this.isDark,
    this.variant = _ChipVariant.type,
    this.dotColor,
  });

  final String label;
  final bool isActive;
  final VoidCallback onTap;
  final bool isDark;
  final _ChipVariant variant;
  final Color? dotColor;

  @override
  Widget build(BuildContext context) {
    final activeColor = variant == _ChipVariant.type
        ? AppColors.softGold
        : (dotColor ?? AppColors.softGold);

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
              ? activeColor.withOpacity(0.15)
              : (isDark ? AppColors.darkSurfaceElevated : AppColors.premiumOffWhite),
          borderRadius: AppSpacing.borderRadiusXl,
          border: Border.all(
            color: isActive
                ? activeColor
                : (isDark ? AppColors.darkBorder : AppColors.lightBorder),
            width: isActive ? 1.5 : 1,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (dotColor != null && isActive) ...[
              Container(
                width: 6,
                height: 6,
                decoration: BoxDecoration(
                  color: dotColor,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: AppSpacing.xs),
            ],
            Text(
              label,
              style: Theme.of(context).textTheme.labelMedium?.copyWith(
                    color: isActive
                        ? activeColor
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

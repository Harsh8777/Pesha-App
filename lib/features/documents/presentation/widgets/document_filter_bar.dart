import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../domain/providers/document_providers.dart';

/// Filter bar for document vault with category tabs, sort options, and expiry filter.
class DocumentFilterBar extends ConsumerWidget {
  const DocumentFilterBar({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final activeCategory = ref.watch(documentCategoryFilterProvider);
    final activeSortMode = ref.watch(documentSortModeProvider);
    final expiryFilterActive = ref.watch(documentExpiryFilterProvider);

    return Column(
      children: [
        // Category tabs
        SizedBox(
          height: 36,
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
            children: DocumentCategoryFilter.values.map((category) {
              final isActive = activeCategory == category;
              return Padding(
                padding: const EdgeInsets.only(right: AppSpacing.sm),
                child: _FilterChip(
                  label: _getCategoryLabel(category),
                  isActive: isActive,
                  isDark: isDark,
                  onTap: () => ref
                      .read(documentCategoryFilterProvider.notifier)
                      .state = category,
                ),
              );
            }).toList(),
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        // Sort and expiry filter row
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
          child: Row(
            children: [
              // Sort dropdown
              _SortButton(
                sortMode: activeSortMode,
                isDark: isDark,
                onSortChanged: (mode) => ref
                    .read(documentSortModeProvider.notifier)
                    .state = mode,
              ),
              const SizedBox(width: AppSpacing.sm),
              // Expiry filter toggle
              _FilterChip(
                label: 'Expiring Soon',
                isActive: expiryFilterActive,
                isDark: isDark,
                icon: Icons.schedule,
                onTap: () => ref
                    .read(documentExpiryFilterProvider.notifier)
                    .state = !expiryFilterActive,
              ),
            ],
          ),
        ),
      ],
    );
  }

  String _getCategoryLabel(DocumentCategoryFilter category) {
    switch (category) {
      case DocumentCategoryFilter.all:
        return 'All';
      case DocumentCategoryFilter.legal:
        return 'Legal';
      case DocumentCategoryFilter.tax:
        return 'Tax';
      case DocumentCategoryFilter.identity:
        return 'Identity';
      case DocumentCategoryFilter.certificates:
        return 'Certificates';
      case DocumentCategoryFilter.other:
        return 'Other';
    }
  }
}

class _FilterChip extends StatelessWidget {
  const _FilterChip({
    required this.label,
    required this.isActive,
    required this.isDark,
    required this.onTap,
    this.icon,
  });

  final String label;
  final bool isActive;
  final bool isDark;
  final VoidCallback onTap;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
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
                size: 14,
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

class _SortButton extends StatelessWidget {
  const _SortButton({
    required this.sortMode,
    required this.isDark,
    required this.onSortChanged,
  });

  final DocumentSortMode sortMode;
  final bool isDark;
  final void Function(DocumentSortMode) onSortChanged;

  @override
  Widget build(BuildContext context) {
    return PopupMenuButton<DocumentSortMode>(
      onSelected: onSortChanged,
      offset: const Offset(0, 36),
      shape: RoundedRectangleBorder(
        borderRadius: AppSpacing.borderRadiusSm,
      ),
      color: isDark ? AppColors.darkSurfaceHighest : AppColors.premiumOffWhite,
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.sm,
        ),
        decoration: BoxDecoration(
          color: isDark
              ? AppColors.darkSurfaceElevated
              : AppColors.premiumOffWhite,
          borderRadius: AppSpacing.borderRadiusXl,
          border: Border.all(
            color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.sort,
              size: 14,
              color: isDark
                  ? AppColors.textSecondaryDark
                  : AppColors.textSecondaryLight,
            ),
            const SizedBox(width: AppSpacing.xs),
            Text(
              _getSortLabel(sortMode),
              style: Theme.of(context).textTheme.labelMedium?.copyWith(
                    color: isDark
                        ? AppColors.textSecondaryDark
                        : AppColors.textSecondaryLight,
                  ),
            ),
            const SizedBox(width: AppSpacing.xs),
            Icon(
              Icons.expand_more,
              size: 14,
              color: isDark
                  ? AppColors.textSecondaryDark
                  : AppColors.textSecondaryLight,
            ),
          ],
        ),
      ),
      itemBuilder: (context) => DocumentSortMode.values.map((mode) {
        return PopupMenuItem<DocumentSortMode>(
          value: mode,
          child: Text(
            _getSortLabel(mode),
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  fontWeight:
                      mode == sortMode ? FontWeight.w600 : FontWeight.w400,
                  color: mode == sortMode ? AppColors.softGold : null,
                ),
          ),
        );
      }).toList(),
    );
  }

  String _getSortLabel(DocumentSortMode mode) {
    switch (mode) {
      case DocumentSortMode.dateNewest:
        return 'Newest';
      case DocumentSortMode.dateOldest:
        return 'Oldest';
      case DocumentSortMode.nameAZ:
        return 'A-Z';
      case DocumentSortMode.nameZA:
        return 'Z-A';
      case DocumentSortMode.type:
        return 'Type';
    }
  }
}

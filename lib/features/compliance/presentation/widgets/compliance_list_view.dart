import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../shared/models/compliance_model.dart';
import '../../domain/providers/compliance_providers.dart';
import 'compliance_item_card.dart';

/// Filterable list of compliance items grouped by month.
///
/// Shows section headers for each month with compliance items
/// listed underneath. Supports filtering through the filter bar.
class ComplianceListView extends ConsumerWidget {
  const ComplianceListView({
    super.key,
    this.onItemTap,
  });

  /// Callback when a compliance item card is tapped.
  final void Function(ComplianceModel)? onItemTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final groupedAsync = ref.watch(complianceByMonthProvider);

    return groupedAsync.when(
      data: (grouped) {
        if (grouped.isEmpty) {
          return _EmptyFilterState();
        }
        return ListView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
          itemCount: grouped.length,
          itemBuilder: (context, index) {
            final key = grouped.keys.elementAt(index);
            final items = grouped[key]!;
            return _MonthSection(
              monthKey: key,
              items: items,
              onItemTap: onItemTap,
            );
          },
        );
      },
      loading: () => const Center(
        child: Padding(
          padding: EdgeInsets.all(AppSpacing.xxxl),
          child: CircularProgressIndicator(
            color: AppColors.softGold,
          ),
        ),
      ),
      error: (error, _) => Center(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.xxxl),
          child: Text(
            'Failed to load compliance items',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: AppColors.error,
                ),
          ),
        ),
      ),
    );
  }
}

class _MonthSection extends StatelessWidget {
  const _MonthSection({
    required this.monthKey,
    required this.items,
    this.onItemTap,
  });

  final String monthKey;
  final List<ComplianceModel> items;
  final void Function(ComplianceModel)? onItemTap;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Month header
        Padding(
          padding: const EdgeInsets.only(
            top: AppSpacing.lg,
            bottom: AppSpacing.sm,
          ),
          child: Row(
            children: [
              Text(
                _formatMonthKey(monthKey),
                style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.sm,
                  vertical: AppSpacing.xxs,
                ),
                decoration: BoxDecoration(
                  color: isDark
                      ? AppColors.darkSurfaceHighest
                      : AppColors.lightGray,
                  borderRadius: AppSpacing.borderRadiusXl,
                ),
                child: Text(
                  '${items.length}',
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        color: isDark
                            ? AppColors.textSecondaryDark
                            : AppColors.textSecondaryLight,
                      ),
                ),
              ),
            ],
          ),
        ),
        // Items
        ...items.map((item) => Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.sm),
              child: ComplianceItemCard(
                item: item,
                onTap: () => onItemTap?.call(item),
              ),
            )),
      ],
    );
  }

  String _formatMonthKey(String key) {
    final parts = key.split('-');
    final year = parts[0];
    final month = int.parse(parts[1]);
    final months = [
      'January', 'February', 'March', 'April', 'May', 'June',
      'July', 'August', 'September', 'October', 'November', 'December'
    ];
    return '${months[month - 1]} $year';
  }
}

class _EmptyFilterState extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.huge),
        child: Column(
          children: [
            Icon(
              Icons.filter_list_off_outlined,
              size: 48,
              color: isDark
                  ? AppColors.textTertiaryDark
                  : AppColors.textTertiaryLight,
            ),
            const SizedBox(height: AppSpacing.lg),
            Text(
              'No items match filters',
              style: Theme.of(context).textTheme.titleSmall?.copyWith(
                    color: isDark
                        ? AppColors.textSecondaryDark
                        : AppColors.textSecondaryLight,
                  ),
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              'Try adjusting the type or status filters',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: isDark
                        ? AppColors.textTertiaryDark
                        : AppColors.textTertiaryLight,
                  ),
            ),
          ],
        ),
      ),
    );
  }
}

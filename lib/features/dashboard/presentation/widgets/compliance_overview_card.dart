import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../shared/widgets/pesha_card.dart';
import '../../../../shared/widgets/section_header.dart';
import '../../../../shared/widgets/skeleton_loader.dart';
import '../../../../shared/widgets/status_badge.dart';
import '../../domain/models/dashboard_models.dart';
import '../../domain/providers/dashboard_providers.dart';

/// Compliance overview card showing upcoming GST, ROC, IT filings.
class ComplianceOverviewCard extends ConsumerWidget {
  const ComplianceOverviewCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final filingsAsync = ref.watch(upcomingFilingsProvider);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionHeader(
          title: 'Compliance Overview',
          actionLabel: 'View All',
          onAction: () {},
          padding: EdgeInsets.zero,
        ),
        const SizedBox(height: AppSpacing.md),
        filingsAsync.when(
          data: (filings) => PeshaCard(
            variant: PeshaCardVariant.standard,
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Column(
              children: filings.asMap().entries.map((entry) {
                final index = entry.key;
                final filing = entry.value;
                return Column(
                  children: [
                    _FilingItem(filing: filing),
                    if (index < filings.length - 1)
                      Divider(
                        height: AppSpacing.lg,
                        color: Theme.of(context).brightness == Brightness.dark
                            ? AppColors.darkBorder
                            : AppColors.lightBorder,
                      ),
                  ],
                );
              }).toList(),
            ),
          ),
          loading: () => const PeshaCard(
            variant: PeshaCardVariant.standard,
            child: Column(
              children: [
                SkeletonListItem(),
                SkeletonListItem(),
                SkeletonListItem(),
              ],
            ),
          ),
          error: (_, __) => const SizedBox.shrink(),
        ),
      ],
    );
  }
}

class _FilingItem extends StatelessWidget {
  const _FilingItem({required this.filing});

  final ComplianceFiling filing;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Row(
      children: [
        Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            color: filing.type.color.withOpacity(0.12),
            borderRadius: AppSpacing.borderRadiusSm,
          ),
          child: Icon(
            filing.type.icon,
            size: 18,
            color: filing.type.color,
          ),
        ),
        const SizedBox(width: AppSpacing.md),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                filing.title,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: AppSpacing.xxs),
              Text(
                filing.period ?? _formatDueDate(filing),
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: isDark
                          ? AppColors.textSecondaryDark
                          : AppColors.textSecondaryLight,
                    ),
              ),
            ],
          ),
        ),
        const SizedBox(width: AppSpacing.sm),
        StatusBadge(
          label: _getDueDateLabel(filing),
          status: _getStatusType(filing),
          size: StatusBadgeSize.small,
        ),
      ],
    );
  }

  String _formatDueDate(ComplianceFiling filing) {
    final months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
    ];
    return '${months[filing.dueDate.month - 1]} ${filing.dueDate.day}, ${filing.dueDate.year}';
  }

  String _getDueDateLabel(ComplianceFiling filing) {
    if (filing.isOverdue) return '${-filing.daysRemaining}d overdue';
    if (filing.daysRemaining == 0) return 'Due today';
    return '${filing.daysRemaining}d left';
  }

  StatusType _getStatusType(ComplianceFiling filing) {
    if (filing.status == FilingStatus.overdue) return StatusType.error;
    if (filing.status == FilingStatus.due) return StatusType.warning;
    if (filing.status == FilingStatus.filed ||
        filing.status == FilingStatus.acknowledged) return StatusType.success;
    return StatusType.info;
  }
}

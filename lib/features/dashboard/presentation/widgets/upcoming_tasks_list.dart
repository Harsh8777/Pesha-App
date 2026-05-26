import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../shared/widgets/animated_list_item.dart';
import '../../../../shared/widgets/pesha_card.dart';
import '../../../../shared/widgets/section_header.dart';
import '../../../../shared/widgets/skeleton_loader.dart';
import '../../domain/models/dashboard_models.dart';
import '../../domain/providers/dashboard_providers.dart';

/// Upcoming tasks list with priority indicators, due dates, and category icons.
class UpcomingTasksList extends ConsumerWidget {
  const UpcomingTasksList({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tasksAsync = ref.watch(upcomingTasksProvider);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionHeader(
          title: 'Upcoming Tasks',
          actionLabel: 'See All',
          onAction: () {},
          padding: EdgeInsets.zero,
        ),
        const SizedBox(height: AppSpacing.md),
        tasksAsync.when(
          data: (tasks) => PeshaCard(
            variant: PeshaCardVariant.standard,
            padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
            child: Column(
              children: tasks.asMap().entries.map((entry) {
                final index = entry.key;
                final task = entry.value;
                return AnimatedListItem(
                  index: index,
                  child: _TaskItem(
                    task: task,
                    isLast: index == tasks.length - 1,
                  ),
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

class _TaskItem extends StatelessWidget {
  const _TaskItem({
    required this.task,
    this.isLast = false,
  });

  final DashboardTask task;
  final bool isLast;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.lg,
        vertical: AppSpacing.md,
      ),
      decoration: BoxDecoration(
        border: isLast
            ? null
            : Border(
                bottom: BorderSide(
                  color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
                  width: 0.5,
                ),
              ),
      ),
      child: Row(
        children: [
          // Priority indicator
          Container(
            width: 4,
            height: 40,
            decoration: BoxDecoration(
              color: task.priority.color,
              borderRadius: AppSpacing.borderRadiusXs,
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          // Category icon
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: task.urgencyColor.withOpacity(0.12),
              borderRadius: AppSpacing.borderRadiusSm,
            ),
            child: Icon(
              task.category.icon,
              size: 18,
              color: task.urgencyColor,
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          // Task details
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  task.title,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: AppSpacing.xxs),
                Row(
                  children: [
                    Icon(
                      Icons.schedule,
                      size: 12,
                      color: task.urgencyColor,
                    ),
                    const SizedBox(width: AppSpacing.xs),
                    Text(
                      _getDueDateText(),
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: task.urgencyColor,
                            fontWeight: FontWeight.w500,
                          ),
                    ),
                    const SizedBox(width: AppSpacing.md),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: task.priority.color.withOpacity(0.12),
                        borderRadius: AppSpacing.borderRadiusXs,
                      ),
                      child: Text(
                        task.priority.label,
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w600,
                          color: task.priority.color,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          // Chevron
          Icon(
            Icons.chevron_right,
            size: 20,
            color: isDark
                ? AppColors.textSecondaryDark
                : AppColors.textSecondaryLight,
          ),
        ],
      ),
    );
  }

  String _getDueDateText() {
    if (task.isOverdue) return '${-task.daysRemaining}d overdue';
    if (task.isDueToday) return 'Due today';
    if (task.daysRemaining == 1) return 'Due tomorrow';
    return 'Due in ${task.daysRemaining} days';
  }
}

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../shared/models/compliance_model.dart';
import '../../domain/providers/compliance_providers.dart';

/// Prominent alert banner for critical upcoming deadlines.
///
/// Displays a red gradient background with countdown information
/// for the most urgent compliance deadline. Dismissible with
/// an action button to handle the filing directly.
class SmartAlertBanner extends ConsumerWidget {
  const SmartAlertBanner({super.key, this.onAction});

  /// Callback when user taps the action button.
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final criticalAsync = ref.watch(criticalDeadlineProvider);

    return criticalAsync.when(
      data: (item) {
        if (item == null) return const SizedBox.shrink();
        return _AlertContent(item: item, onAction: onAction);
      },
      loading: () => const SizedBox.shrink(),
      error: (_, __) => const SizedBox.shrink(),
    );
  }
}

class _AlertContent extends StatelessWidget {
  const _AlertContent({
    required this.item,
    this.onAction,
  });

  final ComplianceModel item;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final isOverdue = item.isExpired;
    final daysLeft = item.daysUntilExpiry ?? 0;

    return Container(
      margin: const EdgeInsets.symmetric(
        horizontal: AppSpacing.lg,
        vertical: AppSpacing.sm,
      ),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: isOverdue
              ? [
                  const Color(0xFFC5392F),
                  const Color(0xFFB02A21),
                  const Color(0xFF8B1A12),
                ]
              : [
                  const Color(0xFFD4A017),
                  const Color(0xFFC49012),
                  const Color(0xFFAA7D0F),
                ],
        ),
        borderRadius: AppSpacing.borderRadiusMd,
        boxShadow: [
          BoxShadow(
            color: (isOverdue ? AppColors.error : AppColors.warning)
                .withOpacity(0.3),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onAction,
          borderRadius: AppSpacing.borderRadiusMd,
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Row(
              children: [
                // Alert icon
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.2),
                    borderRadius: AppSpacing.borderRadiusSm,
                  ),
                  child: Icon(
                    isOverdue
                        ? Icons.warning_amber_rounded
                        : Icons.schedule_rounded,
                    color: Colors.white,
                    size: 24,
                  ),
                ),
                const SizedBox(width: AppSpacing.md),
                // Content
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        isOverdue ? 'OVERDUE FILING' : 'UPCOMING DEADLINE',
                        style: Theme.of(context)
                            .textTheme
                            .labelSmall
                            ?.copyWith(
                              color: Colors.white.withOpacity(0.8),
                              fontWeight: FontWeight.w700,
                              letterSpacing: 1.0,
                            ),
                      ),
                      const SizedBox(height: AppSpacing.xxs),
                      Text(
                        item.title,
                        style:
                            Theme.of(context).textTheme.titleSmall?.copyWith(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w600,
                                ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      Text(
                        isOverdue
                            ? '${daysLeft.abs()} days overdue - penalties may apply'
                            : '$daysLeft days remaining to file',
                        style:
                            Theme.of(context).textTheme.bodySmall?.copyWith(
                                  color: Colors.white.withOpacity(0.9),
                                ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                // Countdown badge
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.md,
                    vertical: AppSpacing.sm,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: AppSpacing.borderRadiusSm,
                  ),
                  child: Column(
                    children: [
                      Text(
                        isOverdue ? '+${daysLeft.abs()}' : '$daysLeft',
                        style: Theme.of(context)
                            .textTheme
                            .headlineSmall
                            ?.copyWith(
                              color: isOverdue
                                  ? AppColors.error
                                  : AppColors.warning,
                              fontWeight: FontWeight.w700,
                            ),
                      ),
                      Text(
                        'days',
                        style:
                            Theme.of(context).textTheme.labelSmall?.copyWith(
                                  color: AppColors.mediumGray,
                                ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

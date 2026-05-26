import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../shared/models/compliance_model.dart';
import '../../../../shared/widgets/pesha_card.dart';
import '../../../../shared/widgets/status_badge.dart';

/// Individual compliance item card with type icon, title, due date,
/// status badge, and action button.
///
/// Color-coded left border indicates priority/status at a glance.
class ComplianceItemCard extends StatelessWidget {
  const ComplianceItemCard({
    super.key,
    required this.item,
    this.onTap,
    this.onAction,
  });

  /// The compliance item to display.
  final ComplianceModel item;

  /// Callback when the card is tapped.
  final VoidCallback? onTap;

  /// Callback for the primary action button.
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final statusColor = _getStatusColor();
    final statusType = _getStatusType();
    final statusLabel = _getStatusLabel();

    return PeshaCard(
      onTap: onTap,
      padding: EdgeInsets.zero,
      child: IntrinsicHeight(
        child: Row(
          children: [
            // Color-coded left indicator
            Container(
              width: 4,
              decoration: BoxDecoration(
                color: statusColor,
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(AppSpacing.radiusMd),
                  bottomLeft: Radius.circular(AppSpacing.radiusMd),
                ),
              ),
            ),
            // Main content
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.lg),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        // Type icon
                        Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            color: statusColor.withOpacity(0.1),
                            borderRadius: AppSpacing.borderRadiusSm,
                          ),
                          child: Icon(
                            _getCategoryIcon(),
                            size: 20,
                            color: statusColor,
                          ),
                        ),
                        const SizedBox(width: AppSpacing.md),
                        // Title and authority
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                item.title,
                                style: Theme.of(context)
                                    .textTheme
                                    .titleSmall
                                    ?.copyWith(
                                      fontWeight: FontWeight.w600,
                                    ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                              if (item.authority != null) ...[
                                const SizedBox(height: AppSpacing.xxs),
                                Text(
                                  item.authority!,
                                  style: Theme.of(context)
                                      .textTheme
                                      .bodySmall
                                      ?.copyWith(
                                        color: isDark
                                            ? AppColors.textTertiaryDark
                                            : AppColors.textTertiaryLight,
                                      ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ],
                            ],
                          ),
                        ),
                        // Status badge
                        StatusBadge(
                          label: statusLabel,
                          status: statusType,
                          size: StatusBadgeSize.small,
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.md),
                    // Due date and action row
                    Row(
                      children: [
                        Icon(
                          Icons.calendar_today_outlined,
                          size: 14,
                          color: isDark
                              ? AppColors.textTertiaryDark
                              : AppColors.textTertiaryLight,
                        ),
                        const SizedBox(width: AppSpacing.xs),
                        Text(
                          _formatDueDate(),
                          style:
                              Theme.of(context).textTheme.bodySmall?.copyWith(
                                    color: _getDueDateColor(),
                                    fontWeight: FontWeight.w500,
                                  ),
                        ),
                        if (item.daysUntilExpiry != null) ...[
                          const SizedBox(width: AppSpacing.sm),
                          _DaysIndicator(days: item.daysUntilExpiry!),
                        ],
                        const Spacer(),
                        if (item.status != ComplianceStatus.compliant)
                          _ActionButton(
                            onTap: onAction,
                            label: _getActionLabel(),
                          ),
                      ],
                    ),
                    // Progress indicator for items with checklists
                    if (item.checklistItems.isNotEmpty) ...[
                      const SizedBox(height: AppSpacing.md),
                      Row(
                        children: [
                          Expanded(
                            child: ClipRRect(
                              borderRadius: AppSpacing.borderRadiusXl,
                              child: LinearProgressIndicator(
                                value: item.checklistProgress,
                                backgroundColor: isDark
                                    ? AppColors.darkBorder
                                    : AppColors.lightGray,
                                valueColor: AlwaysStoppedAnimation<Color>(
                                  statusColor,
                                ),
                                minHeight: 4,
                              ),
                            ),
                          ),
                          const SizedBox(width: AppSpacing.sm),
                          Text(
                            '${(item.checklistProgress * 100).toInt()}%',
                            style: Theme.of(context)
                                .textTheme
                                .labelSmall
                                ?.copyWith(
                                  color: isDark
                                      ? AppColors.textTertiaryDark
                                      : AppColors.textTertiaryLight,
                                ),
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Color _getStatusColor() {
    switch (item.status) {
      case ComplianceStatus.expired:
      case ComplianceStatus.nonCompliant:
        return AppColors.error;
      case ComplianceStatus.pending:
      case ComplianceStatus.inProgress:
        if (item.isExpiringSoon) return AppColors.warning;
        return AppColors.info;
      case ComplianceStatus.compliant:
        return AppColors.success;
      case ComplianceStatus.notApplicable:
        return AppColors.mediumGray;
    }
  }

  StatusType _getStatusType() {
    switch (item.status) {
      case ComplianceStatus.expired:
      case ComplianceStatus.nonCompliant:
        return StatusType.error;
      case ComplianceStatus.pending:
        return StatusType.warning;
      case ComplianceStatus.inProgress:
        return StatusType.info;
      case ComplianceStatus.compliant:
        return StatusType.success;
      case ComplianceStatus.notApplicable:
        return StatusType.neutral;
    }
  }

  String _getStatusLabel() {
    switch (item.status) {
      case ComplianceStatus.expired:
        return 'Overdue';
      case ComplianceStatus.nonCompliant:
        return 'Non-Compliant';
      case ComplianceStatus.pending:
        return 'Pending';
      case ComplianceStatus.inProgress:
        return 'In Progress';
      case ComplianceStatus.compliant:
        return 'Completed';
      case ComplianceStatus.notApplicable:
        return 'N/A';
    }
  }

  IconData _getCategoryIcon() {
    switch (item.category) {
      case ComplianceCategory.tax:
        return Icons.receipt_long_outlined;
      case ComplianceCategory.registration:
        return Icons.business_outlined;
      case ComplianceCategory.license:
        return Icons.verified_outlined;
      case ComplianceCategory.permit:
        return Icons.assignment_outlined;
      case ComplianceCategory.insurance:
        return Icons.shield_outlined;
      case ComplianceCategory.certification:
        return Icons.workspace_premium_outlined;
      case ComplianceCategory.healthSafety:
        return Icons.health_and_safety_outlined;
      case ComplianceCategory.environmental:
        return Icons.eco_outlined;
      case ComplianceCategory.other:
        return Icons.description_outlined;
    }
  }

  String _formatDueDate() {
    final date = item.expiryDate;
    if (date == null) return 'No due date';
    final months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
    ];
    return '${date.day} ${months[date.month - 1]} ${date.year}';
  }

  Color _getDueDateColor() {
    if (item.isExpired) return AppColors.error;
    if (item.isExpiringSoon) return AppColors.warning;
    return AppColors.mediumGray;
  }

  String _getActionLabel() {
    switch (item.status) {
      case ComplianceStatus.expired:
      case ComplianceStatus.nonCompliant:
        return 'File Now';
      case ComplianceStatus.pending:
        return 'Start';
      case ComplianceStatus.inProgress:
        return 'Continue';
      default:
        return 'View';
    }
  }
}

class _DaysIndicator extends StatelessWidget {
  const _DaysIndicator({required this.days});

  final int days;

  @override
  Widget build(BuildContext context) {
    final color = days < 0
        ? AppColors.error
        : days <= 7
            ? AppColors.warning
            : AppColors.mediumGray;

    final text = days < 0
        ? '${days.abs()}d overdue'
        : days == 0
            ? 'Due today'
            : '${days}d left';

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: AppSpacing.xxs,
      ),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: AppSpacing.borderRadiusXs,
      ),
      child: Text(
        text,
        style: Theme.of(context).textTheme.labelSmall?.copyWith(
              color: color,
              fontWeight: FontWeight.w600,
            ),
      ),
    );
  }
}

class _ActionButton extends StatelessWidget {
  const _ActionButton({
    required this.onTap,
    required this.label,
  });

  final VoidCallback? onTap;
  final String label;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.xs,
        ),
        decoration: BoxDecoration(
          color: AppColors.softGold.withOpacity(0.1),
          borderRadius: AppSpacing.borderRadiusSm,
          border: Border.all(
            color: AppColors.softGold.withOpacity(0.3),
          ),
        ),
        child: Text(
          label,
          style: Theme.of(context).textTheme.labelSmall?.copyWith(
                color: AppColors.darkGold,
                fontWeight: FontWeight.w600,
              ),
        ),
      ),
    );
  }
}

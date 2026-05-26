import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../shared/models/compliance_model.dart';
import '../../../../shared/widgets/pesha_button.dart';
import '../../../../shared/widgets/pesha_card.dart';
import '../../../../shared/widgets/status_badge.dart';
import '../../data/repositories/compliance_repository.dart';
import '../../domain/providers/compliance_providers.dart';

/// Detailed view of a compliance item with history timeline,
/// attached documents, notes, and available actions.
class ComplianceDetailScreen extends ConsumerWidget {
  const ComplianceDetailScreen({
    super.key,
    required this.complianceId,
  });

  /// The compliance item ID to display.
  final String complianceId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final repo = ref.watch(complianceRepositoryProvider);

    return Scaffold(
      backgroundColor: isDark ? AppColors.darkSurface : AppColors.warmBeige,
      body: FutureBuilder<ComplianceModel?>(
        future: repo.getComplianceById(complianceId),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(color: AppColors.softGold),
            );
          }
          final item = snapshot.data;
          if (item == null) {
            return _NotFoundState(context: context);
          }
          return _DetailContent(item: item, isDark: isDark);
        },
      ),
    );
  }
}

class _NotFoundState extends StatelessWidget {
  const _NotFoundState({required this.context});

  final BuildContext context;

  @override
  Widget build(BuildContext _) {
    return SafeArea(
      child: Column(
        children: [
          _BackHeader(title: 'Not Found'),
          const Expanded(
            child: Center(
              child: Text('Compliance item not found'),
            ),
          ),
        ],
      ),
    );
  }
}

class _DetailContent extends StatelessWidget {
  const _DetailContent({
    required this.item,
    required this.isDark,
  });

  final ComplianceModel item;
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: CustomScrollView(
        slivers: [
          // Back header
          SliverToBoxAdapter(
            child: _BackHeader(title: 'Compliance Detail'),
          ),
          // Status and title section
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: PeshaCard(
                variant: PeshaCardVariant.elevated,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            item.title,
                            style: Theme.of(context)
                                .textTheme
                                .titleLarge
                                ?.copyWith(fontWeight: FontWeight.w700),
                          ),
                        ),
                        StatusBadge(
                          label: _getStatusLabel(item.status),
                          status: _getStatusType(item.status),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.md),
                    Text(
                      item.description,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: isDark
                                ? AppColors.textSecondaryDark
                                : AppColors.textSecondaryLight,
                          ),
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    // Info grid
                    _InfoRow(label: 'Authority', value: item.authority ?? 'N/A'),
                    const SizedBox(height: AppSpacing.sm),
                    _InfoRow(
                      label: 'Reference',
                      value: item.referenceNumber ?? 'N/A',
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    _InfoRow(
                      label: 'Due Date',
                      value: _formatDate(item.expiryDate),
                    ),
                    if (item.renewalDate != null) ...[
                      const SizedBox(height: AppSpacing.sm),
                      _InfoRow(
                        label: 'Next Renewal',
                        value: _formatDate(item.renewalDate),
                      ),
                    ],
                    const SizedBox(height: AppSpacing.sm),
                    _InfoRow(label: 'Priority', value: item.priority.label),
                    const SizedBox(height: AppSpacing.sm),
                    _InfoRow(label: 'Category', value: item.category.label),
                  ],
                ),
              ),
            ),
          ),
          // Checklist section
          if (item.checklistItems.isNotEmpty)
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
                child: PeshaCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text(
                            'Checklist',
                            style: Theme.of(context)
                                .textTheme
                                .titleSmall
                                ?.copyWith(fontWeight: FontWeight.w600),
                          ),
                          const Spacer(),
                          Text(
                            '${(item.checklistProgress * 100).toInt()}% complete',
                            style: Theme.of(context)
                                .textTheme
                                .labelSmall
                                ?.copyWith(color: AppColors.softGold),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.md),
                      ClipRRect(
                        borderRadius: AppSpacing.borderRadiusXl,
                        child: LinearProgressIndicator(
                          value: item.checklistProgress,
                          backgroundColor:
                              isDark ? AppColors.darkBorder : AppColors.lightGray,
                          valueColor: const AlwaysStoppedAnimation<Color>(
                            AppColors.softGold,
                          ),
                          minHeight: 6,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.lg),
                      ...item.checklistItems.map((checkItem) => Padding(
                            padding: const EdgeInsets.only(
                              bottom: AppSpacing.sm,
                            ),
                            child: Row(
                              children: [
                                Container(
                                  width: 24,
                                  height: 24,
                                  decoration: BoxDecoration(
                                    color: checkItem.isCompleted
                                        ? AppColors.success
                                        : Colors.transparent,
                                    borderRadius: AppSpacing.borderRadiusXs,
                                    border: Border.all(
                                      color: checkItem.isCompleted
                                          ? AppColors.success
                                          : AppColors.lightBorder,
                                      width: 1.5,
                                    ),
                                  ),
                                  child: checkItem.isCompleted
                                      ? const Icon(
                                          Icons.check,
                                          size: 16,
                                          color: Colors.white,
                                        )
                                      : null,
                                ),
                                const SizedBox(width: AppSpacing.md),
                                Expanded(
                                  child: Text(
                                    checkItem.title,
                                    style: Theme.of(context)
                                        .textTheme
                                        .bodyMedium
                                        ?.copyWith(
                                          decoration: checkItem.isCompleted
                                              ? TextDecoration.lineThrough
                                              : null,
                                          color: checkItem.isCompleted
                                              ? AppColors.mediumGray
                                              : null,
                                        ),
                                  ),
                                ),
                              ],
                            ),
                          )),
                    ],
                  ),
                ),
              ),
            ),
          // History timeline
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: PeshaCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'History',
                      style: Theme.of(context)
                          .textTheme
                          .titleSmall
                          ?.copyWith(fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    _TimelineItem(
                      title: 'Created',
                      date: _formatDate(item.createdAt),
                      isFirst: true,
                      isLast: item.updatedAt == null && item.issueDate == null,
                      isDark: isDark,
                    ),
                    if (item.issueDate != null)
                      _TimelineItem(
                        title: 'Issued',
                        date: _formatDate(item.issueDate),
                        isFirst: false,
                        isLast: item.updatedAt == null,
                        isDark: isDark,
                      ),
                    if (item.updatedAt != null)
                      _TimelineItem(
                        title: 'Last Updated',
                        date: _formatDate(item.updatedAt),
                        isFirst: false,
                        isLast: true,
                        isDark: isDark,
                      ),
                  ],
                ),
              ),
            ),
          ),
          // Notes section
          if (item.notes != null && item.notes!.isNotEmpty)
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
                child: PeshaCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Icon(
                            Icons.notes_outlined,
                            size: 18,
                            color: AppColors.softGold,
                          ),
                          const SizedBox(width: AppSpacing.sm),
                          Text(
                            'Notes',
                            style: Theme.of(context)
                                .textTheme
                                .titleSmall
                                ?.copyWith(fontWeight: FontWeight.w600),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.md),
                      Text(
                        item.notes!,
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              color: isDark
                                  ? AppColors.textSecondaryDark
                                  : AppColors.textSecondaryLight,
                            ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          // Documents section
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: PeshaCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(
                          Icons.attach_file_outlined,
                          size: 18,
                          color: AppColors.softGold,
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        Text(
                          'Documents',
                          style: Theme.of(context)
                              .textTheme
                              .titleSmall
                              ?.copyWith(fontWeight: FontWeight.w600),
                        ),
                        const Spacer(),
                        TextButton.icon(
                          onPressed: () {},
                          icon: const Icon(Icons.add, size: 16),
                          label: const Text('Upload'),
                          style: TextButton.styleFrom(
                            foregroundColor: AppColors.softGold,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.md),
                    if (item.documentIds.isEmpty)
                      Container(
                        padding: const EdgeInsets.all(AppSpacing.lg),
                        decoration: BoxDecoration(
                          border: Border.all(
                            color: isDark
                                ? AppColors.darkBorder
                                : AppColors.lightBorder,
                            style: BorderStyle.solid,
                          ),
                          borderRadius: AppSpacing.borderRadiusSm,
                        ),
                        child: Center(
                          child: Column(
                            children: [
                              Icon(
                                Icons.cloud_upload_outlined,
                                size: 32,
                                color: isDark
                                    ? AppColors.textTertiaryDark
                                    : AppColors.textTertiaryLight,
                              ),
                              const SizedBox(height: AppSpacing.sm),
                              Text(
                                'No documents attached',
                                style: Theme.of(context)
                                    .textTheme
                                    .bodySmall
                                    ?.copyWith(
                                      color: isDark
                                          ? AppColors.textTertiaryDark
                                          : AppColors.textTertiaryLight,
                                    ),
                              ),
                            ],
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
          // Action buttons
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
              child: Column(
                children: [
                  if (item.status != ComplianceStatus.compliant)
                    PeshaButton(
                      label: item.isExpired ? 'File Now' : 'Start Filing',
                      variant: PeshaButtonVariant.gold,
                      isFullWidth: true,
                      icon: Icons.send_outlined,
                      onPressed: () {},
                    ),
                  const SizedBox(height: AppSpacing.sm),
                  PeshaButton(
                    label: 'Contact Advisor',
                    variant: PeshaButtonVariant.outline,
                    isFullWidth: true,
                    icon: Icons.support_agent_outlined,
                    onPressed: () {},
                  ),
                ],
              ),
            ),
          ),
          const SliverToBoxAdapter(
            child: SizedBox(height: AppSpacing.massive),
          ),
        ],
      ),
    );
  }

  String _getStatusLabel(ComplianceStatus status) {
    switch (status) {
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

  StatusType _getStatusType(ComplianceStatus status) {
    switch (status) {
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

  String _formatDate(DateTime? date) {
    if (date == null) return 'N/A';
    final months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
    ];
    return '${date.day} ${months[date.month - 1]} ${date.year}';
  }
}

class _BackHeader extends StatelessWidget {
  const _BackHeader({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Row(
        children: [
          GestureDetector(
            onTap: () => context.pop(),
            child: Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: Theme.of(context).brightness == Brightness.dark
                    ? AppColors.darkSurfaceElevated
                    : AppColors.premiumOffWhite,
                borderRadius: AppSpacing.borderRadiusSm,
                border: Border.all(
                  color: Theme.of(context).brightness == Brightness.dark
                      ? AppColors.darkBorder
                      : AppColors.lightBorder,
                ),
              ),
              child: const Icon(Icons.arrow_back_ios_new, size: 16),
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          Text(
            title,
            style: Theme.of(context)
                .textTheme
                .titleMedium
                ?.copyWith(fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 100,
          child: Text(
            label,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: isDark
                      ? AppColors.textTertiaryDark
                      : AppColors.textTertiaryLight,
                ),
          ),
        ),
        Expanded(
          child: Text(
            value,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w500,
                ),
          ),
        ),
      ],
    );
  }
}

class _TimelineItem extends StatelessWidget {
  const _TimelineItem({
    required this.title,
    required this.date,
    required this.isFirst,
    required this.isLast,
    required this.isDark,
  });

  final String title;
  final String date;
  final bool isFirst;
  final bool isLast;
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    return IntrinsicHeight(
      child: Row(
        children: [
          SizedBox(
            width: 24,
            child: Column(
              children: [
                if (!isFirst)
                  Expanded(
                    child: Container(
                      width: 2,
                      color: AppColors.lightBorder,
                    ),
                  ),
                Container(
                  width: 10,
                  height: 10,
                  decoration: BoxDecoration(
                    color: isLast ? AppColors.softGold : AppColors.lightBorder,
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: isLast ? AppColors.softGold : AppColors.lightBorder,
                      width: 2,
                    ),
                  ),
                ),
                if (!isLast)
                  Expanded(
                    child: Container(
                      width: 2,
                      color: AppColors.lightBorder,
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          fontWeight: FontWeight.w500,
                        ),
                  ),
                  Text(
                    date,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: isDark
                              ? AppColors.textTertiaryDark
                              : AppColors.textTertiaryLight,
                        ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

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

/// Invoice summary card showing recent invoices with amounts and status.
class InvoiceSummaryCard extends ConsumerWidget {
  const InvoiceSummaryCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final invoicesAsync = ref.watch(recentInvoicesProvider);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionHeader(
          title: 'Recent Invoices',
          actionLabel: 'View All',
          onAction: () {},
          padding: EdgeInsets.zero,
        ),
        const SizedBox(height: AppSpacing.md),
        invoicesAsync.when(
          data: (invoices) => PeshaCard(
            variant: PeshaCardVariant.standard,
            padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
            child: Column(
              children: invoices.asMap().entries.map((entry) {
                final index = entry.key;
                final invoice = entry.value;
                return _InvoiceItem(
                  invoice: invoice,
                  isLast: index == invoices.length - 1,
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

class _InvoiceItem extends StatelessWidget {
  const _InvoiceItem({
    required this.invoice,
    this.isLast = false,
  });

  final InvoiceSummary invoice;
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
          // Invoice icon
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: invoice.status.color.withOpacity(0.12),
              borderRadius: AppSpacing.borderRadiusSm,
            ),
            child: Icon(
              Icons.receipt_outlined,
              size: 18,
              color: invoice.status.color,
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          // Invoice details
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  invoice.invoiceNumber,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                ),
                if (invoice.serviceName != null) ...[
                  const SizedBox(height: AppSpacing.xxs),
                  Text(
                    invoice.serviceName!,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: isDark
                              ? AppColors.textSecondaryDark
                              : AppColors.textSecondaryLight,
                        ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ],
            ),
          ),
          // Amount and status
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                invoice.formattedAmount,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
              ),
              const SizedBox(height: AppSpacing.xxs),
              StatusBadge(
                label: invoice.status.label,
                status: _getStatusType(invoice.status),
                size: StatusBadgeSize.small,
              ),
            ],
          ),
        ],
      ),
    );
  }

  StatusType _getStatusType(InvoiceStatus status) {
    switch (status) {
      case InvoiceStatus.paid:
        return StatusType.success;
      case InvoiceStatus.pending:
        return StatusType.warning;
      case InvoiceStatus.overdue:
        return StatusType.error;
      case InvoiceStatus.cancelled:
        return StatusType.neutral;
    }
  }
}

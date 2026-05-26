import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../shared/models/subscription_model.dart';
import '../../../../shared/widgets/pesha_card.dart';
import '../../../../shared/widgets/status_badge.dart';
import '../../data/repositories/billing_repository.dart';
import '../../domain/providers/billing_providers.dart';

/// Detailed invoice view with line items table, subtotal,
/// GST breakdown (CGST+SGST or IGST), total, payment method,
/// and download PDF button.
class InvoiceDetailScreen extends ConsumerWidget {
  const InvoiceDetailScreen({
    super.key,
    required this.invoiceId,
  });

  final String invoiceId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final invoicesAsync = ref.watch(invoicesProvider);
    final detailAsync = ref.watch(invoiceDetailProvider(invoiceId));

    return Scaffold(
      backgroundColor: isDark ? AppColors.darkSurface : AppColors.warmBeige,
      body: SafeArea(
        child: Column(
          children: [
            // App bar
            _buildAppBar(context, isDark),
            // Content
            Expanded(
              child: invoicesAsync.when(
                data: (invoices) {
                  final invoice = invoices.where((i) => i.id == invoiceId);
                  if (invoice.isEmpty) {
                    return const Center(child: Text('Invoice not found'));
                  }
                  return detailAsync.when(
                    data: (detail) => _buildContent(
                      context,
                      invoice.first,
                      detail,
                      isDark,
                    ),
                    loading: () => const Center(
                      child: CircularProgressIndicator(
                        color: AppColors.softGold,
                      ),
                    ),
                    error: (_, __) => const Center(
                      child: Text('Failed to load invoice details'),
                    ),
                  );
                },
                loading: () => const Center(
                  child: CircularProgressIndicator(
                    color: AppColors.softGold,
                  ),
                ),
                error: (_, __) => const Center(
                  child: Text('Failed to load invoice'),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAppBar(BuildContext context, bool isDark) {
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
                color: isDark
                    ? AppColors.darkSurfaceElevated
                    : AppColors.premiumOffWhite,
                borderRadius: AppSpacing.borderRadiusSm,
                border: Border.all(
                  color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
                ),
              ),
              child: const Icon(Icons.arrow_back_ios_new, size: 18),
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          Text(
            'Invoice Details',
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
          ),
        ],
      ),
    );
  }

  Widget _buildContent(
    BuildContext context,
    InvoiceModel invoice,
    InvoiceDetail detail,
    bool isDark,
  ) {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Invoice header card
          PeshaCard(
            variant: PeshaCardVariant.standard,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          invoice.invoiceNumber ?? 'Invoice',
                          style: Theme.of(context)
                              .textTheme
                              .headlineSmall
                              ?.copyWith(fontWeight: FontWeight.w700),
                        ),
                        const SizedBox(height: AppSpacing.xxs),
                        Text(
                          invoice.description ?? '',
                          style:
                              Theme.of(context).textTheme.bodySmall?.copyWith(
                                    color: isDark
                                        ? AppColors.textSecondaryDark
                                        : AppColors.textSecondaryLight,
                                  ),
                        ),
                      ],
                    ),
                    StatusBadge(
                      label: invoice.status.label,
                      status: _getStatusType(invoice.status),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.lg),
                _MetaRow(
                  label: 'Issue Date',
                  value: _formatDate(invoice.issuedAt),
                  isDark: isDark,
                ),
                if (invoice.dueDate != null)
                  _MetaRow(
                    label: 'Due Date',
                    value: _formatDate(invoice.dueDate!),
                    isDark: isDark,
                  ),
                if (invoice.paidAt != null)
                  _MetaRow(
                    label: 'Paid On',
                    value: _formatDate(invoice.paidAt!),
                    isDark: isDark,
                  ),
                _MetaRow(
                  label: 'GSTIN',
                  value: detail.gstin,
                  isDark: isDark,
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          // Billing address
          PeshaCard(
            variant: PeshaCardVariant.outlined,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Billing Address',
                  style: Theme.of(context).textTheme.labelLarge?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                ),
                const SizedBox(height: AppSpacing.sm),
                Text(
                  detail.billingAddress,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: isDark
                            ? AppColors.textSecondaryDark
                            : AppColors.textSecondaryLight,
                        height: 1.6,
                      ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          // Line items table
          PeshaCard(
            variant: PeshaCardVariant.standard,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Line Items',
                  style: Theme.of(context).textTheme.labelLarge?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                ),
                const SizedBox(height: AppSpacing.md),
                // Table header
                Row(
                  children: [
                    Expanded(
                      flex: 3,
                      child: Text(
                        'Description',
                        style:
                            Theme.of(context).textTheme.labelSmall?.copyWith(
                                  color: isDark
                                      ? AppColors.textTertiaryDark
                                      : AppColors.textTertiaryLight,
                                ),
                      ),
                    ),
                    Expanded(
                      child: Text(
                        'Qty',
                        style:
                            Theme.of(context).textTheme.labelSmall?.copyWith(
                                  color: isDark
                                      ? AppColors.textTertiaryDark
                                      : AppColors.textTertiaryLight,
                                ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                    Expanded(
                      flex: 2,
                      child: Text(
                        'Amount',
                        style:
                            Theme.of(context).textTheme.labelSmall?.copyWith(
                                  color: isDark
                                      ? AppColors.textTertiaryDark
                                      : AppColors.textTertiaryLight,
                                ),
                        textAlign: TextAlign.right,
                      ),
                    ),
                  ],
                ),
                const Divider(height: AppSpacing.lg),
                // Line items
                ...detail.lineItems.map((item) => Padding(
                      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                      child: Row(
                        children: [
                          Expanded(
                            flex: 3,
                            child: Text(
                              item.description,
                              style:
                                  Theme.of(context).textTheme.bodySmall,
                            ),
                          ),
                          Expanded(
                            child: Text(
                              '${item.quantity}',
                              style:
                                  Theme.of(context).textTheme.bodySmall,
                              textAlign: TextAlign.center,
                            ),
                          ),
                          Expanded(
                            flex: 2,
                            child: Text(
                              'INR ${item.amount.toStringAsFixed(2)}',
                              style: Theme.of(context)
                                  .textTheme
                                  .bodySmall
                                  ?.copyWith(fontWeight: FontWeight.w500),
                              textAlign: TextAlign.right,
                            ),
                          ),
                        ],
                      ),
                    )),
                const Divider(height: AppSpacing.lg),
                // Subtotal
                _TotalRow(
                  label: 'Subtotal',
                  amount:
                      'INR ${detail.subtotal.toStringAsFixed(2)}',
                  context: context,
                ),
                // GST breakdown
                if (detail.isIntraState) ...[
                  _TotalRow(
                    label: 'CGST (9%)',
                    amount:
                        'INR ${detail.cgst.toStringAsFixed(2)}',
                    context: context,
                  ),
                  _TotalRow(
                    label: 'SGST (9%)',
                    amount:
                        'INR ${detail.sgst.toStringAsFixed(2)}',
                    context: context,
                  ),
                ] else
                  _TotalRow(
                    label: 'IGST (18%)',
                    amount:
                        'INR ${detail.igst.toStringAsFixed(2)}',
                    context: context,
                  ),
                const Divider(height: AppSpacing.lg),
                // Total
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Total',
                      style:
                          Theme.of(context).textTheme.labelLarge?.copyWith(
                                fontWeight: FontWeight.w700,
                              ),
                    ),
                    Text(
                      'INR ${detail.total.toStringAsFixed(2)}',
                      style:
                          Theme.of(context).textTheme.labelLarge?.copyWith(
                                fontWeight: FontWeight.w700,
                                color: AppColors.softGold,
                              ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          // Payment method
          PeshaCard(
            variant: PeshaCardVariant.outlined,
            child: Row(
              children: [
                Icon(
                  Icons.payment,
                  size: 20,
                  color: isDark
                      ? AppColors.textSecondaryDark
                      : AppColors.textSecondaryLight,
                ),
                const SizedBox(width: AppSpacing.md),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Payment Method',
                      style:
                          Theme.of(context).textTheme.labelSmall?.copyWith(
                                color: isDark
                                    ? AppColors.textTertiaryDark
                                    : AppColors.textTertiaryLight,
                              ),
                    ),
                    Text(
                      detail.paymentMethod,
                      style:
                          Theme.of(context).textTheme.bodyMedium?.copyWith(
                                fontWeight: FontWeight.w500,
                              ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.xxl),
          // Download PDF button
          SizedBox(
            width: double.infinity,
            height: 52,
            child: ElevatedButton.icon(
              onPressed: () {},
              icon: const Icon(Icons.download, size: 20),
              label: const Text('Download PDF'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.softGold,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: AppSpacing.borderRadiusSm,
                ),
                elevation: 0,
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.gigantic),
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
      default:
        return StatusType.neutral;
    }
  }

  String _formatDate(DateTime date) {
    final months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
    ];
    return '${date.day} ${months[date.month - 1]} ${date.year}';
  }
}

class _MetaRow extends StatelessWidget {
  const _MetaRow({
    required this.label,
    required this.value,
    required this.isDark,
  });

  final String label;
  final String value;
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: Row(
        children: [
          SizedBox(
            width: 90,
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
      ),
    );
  }
}

class _TotalRow extends StatelessWidget {
  const _TotalRow({
    required this.label,
    required this.amount,
    required this.context,
  });

  final String label;
  final String amount;
  final BuildContext context;

  @override
  Widget build(BuildContext _) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.xs),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: AppColors.mediumGray,
                ),
          ),
          Text(
            amount,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  fontWeight: FontWeight.w500,
                ),
          ),
        ],
      ),
    );
  }
}

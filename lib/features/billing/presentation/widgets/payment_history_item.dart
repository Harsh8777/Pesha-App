import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../data/repositories/billing_repository.dart';

/// Payment history row displaying date, description, amount,
/// payment method icon, and status.
class PaymentHistoryItem extends StatelessWidget {
  const PaymentHistoryItem({
    super.key,
    required this.payment,
    this.onTap,
  });

  /// The payment record to display.
  final PaymentRecord payment;

  /// Callback when the item is tapped.
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: AppSpacing.cardPaddingCompact,
        decoration: BoxDecoration(
          color: isDark
              ? AppColors.darkSurfaceElevated
              : AppColors.premiumOffWhite,
          borderRadius: AppSpacing.borderRadiusSm,
          border: Border.all(
            color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
          ),
        ),
        child: Row(
          children: [
            // Payment method icon
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: _getMethodColor().withOpacity(0.1),
                borderRadius: AppSpacing.borderRadiusSm,
              ),
              child: Icon(
                _getMethodIcon(),
                size: 20,
                color: _getMethodColor(),
              ),
            ),
            const SizedBox(width: AppSpacing.md),
            // Description and date
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    payment.description,
                    style: Theme.of(context).textTheme.labelMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: AppSpacing.xxs),
                  Row(
                    children: [
                      Text(
                        _formatDate(payment.date),
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: isDark
                                  ? AppColors.textTertiaryDark
                                  : AppColors.textTertiaryLight,
                            ),
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      Text(
                        _getMethodLabel(),
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: isDark
                                  ? AppColors.textTertiaryDark
                                  : AppColors.textTertiaryLight,
                            ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            // Amount and status
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  payment.formattedAmount,
                  style: Theme.of(context).textTheme.labelLarge?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                ),
                const SizedBox(height: AppSpacing.xxs),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 6,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: _getStatusColor().withOpacity(0.1),
                    borderRadius: AppSpacing.borderRadiusXs,
                  ),
                  child: Text(
                    _getStatusLabel(),
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                          color: _getStatusColor(),
                          fontSize: 10,
                        ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  IconData _getMethodIcon() {
    switch (payment.method) {
      case PaymentMethod.creditCard:
        return Icons.credit_card;
      case PaymentMethod.debitCard:
        return Icons.credit_card;
      case PaymentMethod.upi:
        return Icons.phone_android;
      case PaymentMethod.netBanking:
        return Icons.account_balance;
      case PaymentMethod.wallet:
        return Icons.account_balance_wallet;
    }
  }

  Color _getMethodColor() {
    switch (payment.method) {
      case PaymentMethod.creditCard:
        return const Color(0xFF6366F1);
      case PaymentMethod.debitCard:
        return const Color(0xFF8B5CF6);
      case PaymentMethod.upi:
        return const Color(0xFF10B981);
      case PaymentMethod.netBanking:
        return const Color(0xFF3B82F6);
      case PaymentMethod.wallet:
        return AppColors.softGold;
    }
  }

  String _getMethodLabel() {
    switch (payment.method) {
      case PaymentMethod.creditCard:
        return 'Credit Card';
      case PaymentMethod.debitCard:
        return 'Debit Card';
      case PaymentMethod.upi:
        return 'UPI';
      case PaymentMethod.netBanking:
        return 'Net Banking';
      case PaymentMethod.wallet:
        return 'Wallet';
    }
  }

  Color _getStatusColor() {
    switch (payment.status) {
      case PaymentRecordStatus.success:
        return AppColors.success;
      case PaymentRecordStatus.failed:
        return AppColors.error;
      case PaymentRecordStatus.pending:
        return AppColors.warning;
      case PaymentRecordStatus.refunded:
        return AppColors.info;
    }
  }

  String _getStatusLabel() {
    switch (payment.status) {
      case PaymentRecordStatus.success:
        return 'Paid';
      case PaymentRecordStatus.failed:
        return 'Failed';
      case PaymentRecordStatus.pending:
        return 'Pending';
      case PaymentRecordStatus.refunded:
        return 'Refunded';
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

import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../shared/models/document_model.dart';

/// Warning card displayed when documents are expiring within 30 days.
///
/// Shows a summary of expiring documents with an action button
/// to view the full list.
class ExpiryReminderCard extends StatelessWidget {
  const ExpiryReminderCard({
    super.key,
    required this.expiringDocuments,
    this.onViewAll,
  });

  /// List of documents expiring soon.
  final List<DocumentModel> expiringDocuments;

  /// Callback when "View All" is tapped.
  final VoidCallback? onViewAll;

  @override
  Widget build(BuildContext context) {
    if (expiringDocuments.isEmpty) return const SizedBox.shrink();

    final isDark = Theme.of(context).brightness == Brightness.dark;
    final soonestExpiry = _getSoonestExpiry();

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
      padding: AppSpacing.cardPadding,
      decoration: BoxDecoration(
        color: AppColors.warningBackground,
        borderRadius: AppSpacing.borderRadiusMd,
        border: Border.all(
          color: AppColors.warning.withOpacity(0.3),
          width: 1,
        ),
      ),
      child: Row(
        children: [
          // Warning icon
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: AppColors.warning.withOpacity(0.15),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.warning_amber_rounded,
              color: AppColors.warning,
              size: 22,
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          // Text content
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${expiringDocuments.length} document${expiringDocuments.length > 1 ? 's' : ''} expiring soon',
                  style: Theme.of(context).textTheme.labelLarge?.copyWith(
                        color: const Color(0xFF8B6914),
                        fontWeight: FontWeight.w600,
                      ),
                ),
                const SizedBox(height: AppSpacing.xxs),
                Text(
                  soonestExpiry != null
                      ? 'Earliest: ${soonestExpiry.name} in ${_daysUntilExpiry(soonestExpiry)} days'
                      : 'Review and renew before expiry',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: const Color(0xFF8B6914).withOpacity(0.8),
                      ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          // Action button
          if (onViewAll != null)
            GestureDetector(
              onTap: onViewAll,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.md,
                  vertical: AppSpacing.sm,
                ),
                decoration: BoxDecoration(
                  color: AppColors.warning.withOpacity(0.15),
                  borderRadius: AppSpacing.borderRadiusSm,
                ),
                child: Text(
                  'View',
                  style: Theme.of(context).textTheme.labelMedium?.copyWith(
                        color: const Color(0xFF8B6914),
                        fontWeight: FontWeight.w600,
                      ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  DocumentModel? _getSoonestExpiry() {
    if (expiringDocuments.isEmpty) return null;
    final sorted = expiringDocuments.toList()
      ..sort((a, b) {
        if (a.expiryDate == null) return 1;
        if (b.expiryDate == null) return -1;
        return a.expiryDate!.compareTo(b.expiryDate!);
      });
    return sorted.first;
  }

  int _daysUntilExpiry(DocumentModel doc) {
    if (doc.expiryDate == null) return 0;
    return doc.expiryDate!.difference(DateTime.now()).inDays;
  }
}

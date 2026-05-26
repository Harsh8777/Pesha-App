import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import 'pesha_card.dart';

/// WhatsApp reminder integration placeholder widget.
///
/// Displays a "Coming Soon" indicator with a description of the
/// planned WhatsApp integration for compliance reminders.
class WhatsappIntegrationPlaceholder extends StatelessWidget {
  const WhatsappIntegrationPlaceholder({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return PeshaCard(
      variant: PeshaCardVariant.outlined,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: const Color(0xFF25D366).withOpacity(0.12),
                  borderRadius: AppSpacing.borderRadiusSm,
                ),
                child: const Icon(
                  Icons.chat_outlined,
                  size: 22,
                  color: Color(0xFF25D366),
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'WhatsApp Reminders',
                      style: Theme.of(context)
                          .textTheme
                          .bodyMedium
                          ?.copyWith(fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(height: AppSpacing.xxs),
                    Text(
                      'Get compliance reminders directly on WhatsApp',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: isDark
                                ? AppColors.textSecondaryDark
                                : AppColors.textSecondaryLight,
                          ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.sm,
                  vertical: AppSpacing.xs,
                ),
                decoration: BoxDecoration(
                  color: AppColors.softGold.withOpacity(0.12),
                  borderRadius: AppSpacing.borderRadiusXs,
                ),
                child: Text(
                  'Coming Soon',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: AppColors.softGold,
                        fontWeight: FontWeight.w600,
                        fontSize: 10,
                      ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.lg),
          // Feature list
          _FeatureItem(
            icon: Icons.notifications_active_outlined,
            text: 'Automated filing deadline reminders',
          ),
          const SizedBox(height: AppSpacing.sm),
          _FeatureItem(
            icon: Icons.update_outlined,
            text: 'Real-time status updates for your filings',
          ),
          const SizedBox(height: AppSpacing.sm),
          _FeatureItem(
            icon: Icons.receipt_long_outlined,
            text: 'Payment confirmations and invoice alerts',
          ),
          const SizedBox(height: AppSpacing.sm),
          _FeatureItem(
            icon: Icons.support_agent_outlined,
            text: 'Quick support via WhatsApp chat',
          ),
          const SizedBox(height: AppSpacing.lg),
          // CTA
          SizedBox(
            width: double.infinity,
            child: OutlinedButton(
              onPressed: null,
              style: OutlinedButton.styleFrom(
                side: BorderSide(
                  color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
                ),
              ),
              child: const Text('Notify me when available'),
            ),
          ),
        ],
      ),
    );
  }
}

class _FeatureItem extends StatelessWidget {
  const _FeatureItem({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Row(
      children: [
        Icon(
          icon,
          size: 16,
          color: isDark
              ? AppColors.textTertiaryDark
              : AppColors.textTertiaryLight,
        ),
        const SizedBox(width: AppSpacing.md),
        Expanded(
          child: Text(
            text,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: isDark
                      ? AppColors.textSecondaryDark
                      : AppColors.textSecondaryLight,
                ),
          ),
        ),
      ],
    );
  }
}

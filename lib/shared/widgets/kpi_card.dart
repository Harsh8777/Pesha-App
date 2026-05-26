import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_typography.dart';
import 'pesha_card.dart';

/// KPI metric card displaying a key value with icon and trend.
///
/// Used on dashboards to show important business metrics
/// with visual indicators for positive/negative trends.
class KpiCard extends StatelessWidget {
  const KpiCard({
    super.key,
    required this.title,
    required this.value,
    this.icon,
    this.iconColor,
    this.trend,
    this.trendLabel,
    this.onTap,
    this.variant = PeshaCardVariant.standard,
  });

  /// Metric title/label.
  final String title;

  /// Metric value (formatted string).
  final String value;

  /// Icon representing the metric.
  final IconData? icon;

  /// Custom color for the icon.
  final Color? iconColor;

  /// Trend direction (positive, negative, neutral).
  final KpiTrend? trend;

  /// Trend description text (e.g., "+12% from last month").
  final String? trendLabel;

  /// Tap callback for navigation.
  final VoidCallback? onTap;

  /// Card visual variant.
  final PeshaCardVariant variant;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return PeshaCard(
      variant: variant,
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          // Header row with icon and title
          Row(
            children: [
              if (icon != null) ...[
                Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: (iconColor ?? AppColors.softGold).withOpacity(0.12),
                    borderRadius: AppSpacing.borderRadiusSm,
                  ),
                  child: Icon(
                    icon,
                    size: 18,
                    color: iconColor ?? AppColors.softGold,
                  ),
                ),
                const SizedBox(width: AppSpacing.md),
              ],
              Expanded(
                child: Text(
                  title,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: isDark
                            ? AppColors.textSecondaryDark
                            : AppColors.textSecondaryLight,
                      ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),

          // Value
          Text(
            value,
            style: AppTypography.kpiValue.copyWith(
              color: isDark
                  ? AppColors.textPrimaryDark
                  : AppColors.textPrimaryLight,
            ),
          ),

          // Trend indicator
          if (trend != null && trendLabel != null) ...[
            const SizedBox(height: AppSpacing.sm),
            Row(
              children: [
                Icon(
                  _getTrendIcon(),
                  size: 14,
                  color: _getTrendColor(),
                ),
                const SizedBox(width: AppSpacing.xs),
                Expanded(
                  child: Text(
                    trendLabel!,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: _getTrendColor(),
                          fontWeight: FontWeight.w500,
                        ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  IconData _getTrendIcon() {
    switch (trend) {
      case KpiTrend.up:
        return Icons.trending_up;
      case KpiTrend.down:
        return Icons.trending_down;
      case KpiTrend.neutral:
      case null:
        return Icons.trending_flat;
    }
  }

  Color _getTrendColor() {
    switch (trend) {
      case KpiTrend.up:
        return AppColors.success;
      case KpiTrend.down:
        return AppColors.error;
      case KpiTrend.neutral:
      case null:
        return AppColors.mediumGray;
    }
  }
}

/// KPI trend direction.
enum KpiTrend {
  /// Positive/upward trend.
  up,

  /// Negative/downward trend.
  down,

  /// Flat/neutral trend.
  neutral,
}

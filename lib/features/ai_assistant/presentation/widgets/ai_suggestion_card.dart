import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../domain/providers/ai_providers.dart';

/// Clickable AI suggestion card for quick compliance queries.
///
/// Displays a suggestion with icon, title, and short description.
/// Tapping triggers the corresponding AI query.
class AiSuggestionCard extends StatelessWidget {
  const AiSuggestionCard({
    super.key,
    required this.suggestion,
    required this.onTap,
  });

  final AiSuggestion suggestion;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return InkWell(
      onTap: onTap,
      borderRadius: AppSpacing.borderRadiusMd,
      child: Container(
        width: 160,
        padding: const EdgeInsets.all(AppSpacing.md),
        decoration: BoxDecoration(
          color: isDark
              ? AppColors.darkSurfaceElevated
              : AppColors.premiumOffWhite,
          borderRadius: AppSpacing.borderRadiusMd,
          border: Border.all(
            color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                color: AppColors.softGold.withOpacity(0.12),
                borderRadius: AppSpacing.borderRadiusSm,
              ),
              child: Icon(
                _getIcon(suggestion.icon),
                size: 16,
                color: AppColors.softGold,
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            Text(
              suggestion.title,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              suggestion.description,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: isDark
                        ? AppColors.textTertiaryDark
                        : AppColors.textTertiaryLight,
                    fontSize: 10,
                  ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }

  IconData _getIcon(String iconName) {
    switch (iconName) {
      case 'receipt':
        return Icons.receipt_long_outlined;
      case 'calendar':
        return Icons.calendar_today_outlined;
      case 'recommend':
        return Icons.recommend_outlined;
      case 'health':
        return Icons.health_and_safety_outlined;
      default:
        return Icons.smart_toy_outlined;
    }
  }
}

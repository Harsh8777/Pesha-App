import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import 'pesha_button.dart';

/// Empty state widget with illustration placeholder, title, and action.
///
/// Used when a list or section has no data to display.
/// Provides a friendly message and optional action button.
class EmptyState extends StatelessWidget {
  const EmptyState({
    super.key,
    required this.title,
    this.message,
    this.icon,
    this.actionLabel,
    this.onAction,
  });

  /// Title text describing the empty state.
  final String title;

  /// Optional descriptive message.
  final String? message;

  /// Icon to display (defaults to a folder icon).
  final IconData? icon;

  /// Label for the action button.
  final String? actionLabel;

  /// Callback for the action button.
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xxxl),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            // Icon/Illustration placeholder
            Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                color: isDark
                    ? AppColors.darkSurfaceHighest
                    : AppColors.warmBeige,
                shape: BoxShape.circle,
              ),
              child: Icon(
                icon ?? Icons.folder_open_outlined,
                size: 36,
                color: isDark
                    ? AppColors.textTertiaryDark
                    : AppColors.textTertiaryLight,
              ),
            ),
            const SizedBox(height: AppSpacing.xxl),

            // Title
            Text(
              title,
              style: Theme.of(context).textTheme.headlineSmall,
              textAlign: TextAlign.center,
            ),
            if (message != null) ...[
              const SizedBox(height: AppSpacing.sm),
              Text(
                message!,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: isDark
                          ? AppColors.textSecondaryDark
                          : AppColors.textSecondaryLight,
                    ),
                textAlign: TextAlign.center,
              ),
            ],

            // Action button
            if (actionLabel != null && onAction != null) ...[
              const SizedBox(height: AppSpacing.xxl),
              PeshaButton(
                label: actionLabel!,
                onPressed: onAction,
                variant: PeshaButtonVariant.gold,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

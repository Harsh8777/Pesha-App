import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';

/// Custom premium app bar for the Pesha application.
///
/// Features a clean, minimal design with support for
/// title, subtitle, actions, and a premium bottom border.
class PeshaAppBar extends StatelessWidget implements PreferredSizeWidget {
  const PeshaAppBar({
    super.key,
    required this.title,
    this.subtitle,
    this.actions,
    this.leading,
    this.showBackButton = false,
    this.onBackPressed,
    this.bottom,
    this.centerTitle = false,
    this.elevation = 0,
  });

  /// Primary title text.
  final String title;

  /// Optional subtitle text.
  final String? subtitle;

  /// Action widgets on the right side.
  final List<Widget>? actions;

  /// Leading widget (overrides back button).
  final Widget? leading;

  /// Whether to show a back navigation button.
  final bool showBackButton;

  /// Custom back button callback.
  final VoidCallback? onBackPressed;

  /// Widget shown below the app bar (e.g., tabs).
  final PreferredSizeWidget? bottom;

  /// Whether to center the title.
  final bool centerTitle;

  /// App bar elevation.
  final double elevation;

  @override
  Size get preferredSize => Size.fromHeight(
        kToolbarHeight + (bottom?.preferredSize.height ?? 0),
      );

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return AppBar(
      automaticallyImplyLeading: false,
      leading: leading ??
          (showBackButton
              ? IconButton(
                  onPressed: onBackPressed ?? () => Navigator.of(context).pop(),
                  icon: const Icon(Icons.arrow_back_ios_new, size: 20),
                  tooltip: 'Back',
                )
              : null),
      title: Column(
        crossAxisAlignment:
            centerTitle ? CrossAxisAlignment.center : CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            title,
            style: Theme.of(context).textTheme.headlineMedium,
          ),
          if (subtitle != null) ...[
            const SizedBox(height: AppSpacing.xxs),
            Text(
              subtitle!,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: isDark
                        ? AppColors.textSecondaryDark
                        : AppColors.textSecondaryLight,
                  ),
            ),
          ],
        ],
      ),
      centerTitle: centerTitle,
      actions: actions != null
          ? [
              ...actions!,
              const SizedBox(width: AppSpacing.sm),
            ]
          : null,
      elevation: elevation,
      scrolledUnderElevation: 0,
      bottom: bottom,
    );
  }
}

import 'package:flutter/material.dart';

import 'package:pesha_app/core/theme/app_colors.dart';
import 'package:pesha_app/core/theme/app_spacing.dart';
import 'package:pesha_app/core/theme/app_typography.dart';

/// Branded header widget for authentication screens.
///
/// Displays the Pesha logo mark, a title, and optional subtitle.
/// Used at the top of login, register, OTP, and forgot password screens
/// to maintain a consistent premium branding.
class AuthHeader extends StatelessWidget {
  const AuthHeader({
    super.key,
    required this.title,
    this.subtitle,
    this.showLogo = true,
  });

  /// Main heading text.
  final String title;

  /// Optional subtitle/description.
  final String? subtitle;

  /// Whether to show the Pesha logo mark above the title.
  final bool showLogo;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (showLogo) ...[
          _LogoMark(isDark: isDark),
          const SizedBox(height: AppSpacing.xxl),
        ],
        Text(
          title,
          style: AppTypography.displaySmall.copyWith(
            color: isDark
                ? AppColors.textPrimaryDark
                : AppColors.textPrimaryLight,
          ),
        ),
        if (subtitle != null) ...[
          const SizedBox(height: AppSpacing.sm),
          Text(
            subtitle!,
            style: AppTypography.bodyLarge.copyWith(
              color: isDark
                  ? AppColors.textSecondaryDark
                  : AppColors.textSecondaryLight,
            ),
          ),
        ],
      ],
    );
  }
}

/// Pesha logo mark widget.
///
/// Renders a stylized "P" in a gold-accented container.
class _LogoMark extends StatelessWidget {
  const _LogoMark({required this.isDark});

  final bool isDark;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 48,
      height: 48,
      decoration: BoxDecoration(
        color: AppColors.softGold.withOpacity(0.1),
        borderRadius: AppSpacing.borderRadiusMd,
        border: Border.all(
          color: AppColors.softGold.withOpacity(0.3),
          width: 1,
        ),
      ),
      child: Center(
        child: Text(
          'P',
          style: AppTypography.headingLarge.copyWith(
            color: AppColors.softGold,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';

import 'package:pesha_app/core/theme/app_colors.dart';
import 'package:pesha_app/core/theme/app_spacing.dart';
import 'package:pesha_app/core/theme/app_typography.dart';

/// Premium social login button for OAuth providers.
///
/// Styled consistently with the Pesha design system - clean, minimal,
/// with subtle borders and proper brand colors for each provider.
class SocialLoginButton extends StatelessWidget {
  const SocialLoginButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.iconWidget,
    this.isLoading = false,
    this.provider = SocialProvider.google,
  });

  /// Button label text.
  final String label;

  /// Tap callback.
  final VoidCallback? onPressed;

  /// Icon to display (uses Material icon).
  final IconData? icon;

  /// Custom icon widget (takes priority over [icon]).
  final Widget? iconWidget;

  /// Whether the button is in a loading state.
  final bool isLoading;

  /// The social provider for styling.
  final SocialProvider provider;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return SizedBox(
      width: double.infinity,
      height: 52,
      child: OutlinedButton(
        onPressed: isLoading ? null : onPressed,
        style: OutlinedButton.styleFrom(
          backgroundColor: isDark
              ? AppColors.darkSurfaceElevated
              : Colors.white,
          foregroundColor: isDark
              ? AppColors.textPrimaryDark
              : AppColors.textPrimaryLight,
          side: BorderSide(
            color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
            width: 1,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: AppSpacing.borderRadiusSm,
          ),
          elevation: 0,
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.lg,
          ),
        ),
        child: isLoading
            ? SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  valueColor: AlwaysStoppedAnimation<Color>(
                    isDark
                        ? AppColors.textSecondaryDark
                        : AppColors.textSecondaryLight,
                  ),
                ),
              )
            : Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (iconWidget != null)
                    iconWidget!
                  else if (icon != null)
                    Icon(
                      icon,
                      size: 20,
                      color: _getIconColor(),
                    ),
                  const SizedBox(width: AppSpacing.md),
                  Text(
                    label,
                    style: AppTypography.labelLarge.copyWith(
                      color: isDark
                          ? AppColors.textPrimaryDark
                          : AppColors.textPrimaryLight,
                    ),
                  ),
                ],
              ),
      ),
    );
  }

  Color _getIconColor() {
    switch (provider) {
      case SocialProvider.google:
        return const Color(0xFF4285F4);
      case SocialProvider.apple:
        return Colors.black;
      case SocialProvider.microsoft:
        return const Color(0xFF00A4EF);
    }
  }
}

/// Supported social login providers.
enum SocialProvider {
  google,
  apple,
  microsoft,
}

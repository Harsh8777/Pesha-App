import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_typography.dart';

/// Premium button widget with multiple variants.
///
/// Supports primary, secondary, outline, text, and gold button styles
/// with loading states and icon support.
class PeshaButton extends StatelessWidget {
  const PeshaButton({
    super.key,
    required this.label,
    this.onPressed,
    this.variant = PeshaButtonVariant.primary,
    this.size = PeshaButtonSize.medium,
    this.isLoading = false,
    this.isFullWidth = false,
    this.icon,
    this.trailingIcon,
  });

  /// Button label text.
  final String label;

  /// Tap callback. When null, button appears disabled.
  final VoidCallback? onPressed;

  /// Visual variant of the button.
  final PeshaButtonVariant variant;

  /// Size variant of the button.
  final PeshaButtonSize size;

  /// Whether to show a loading spinner.
  final bool isLoading;

  /// Whether button should expand to full width.
  final bool isFullWidth;

  /// Leading icon.
  final IconData? icon;

  /// Trailing icon.
  final IconData? trailingIcon;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final buttonStyle = _buildStyle(isDark);
    final padding = _getPadding();
    final textStyle = _getTextStyle();

    Widget buttonChild = Row(
      mainAxisSize: isFullWidth ? MainAxisSize.max : MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (isLoading) ...[
          SizedBox(
            width: _getIconSize(),
            height: _getIconSize(),
            child: CircularProgressIndicator(
              strokeWidth: 2,
              valueColor: AlwaysStoppedAnimation<Color>(
                buttonStyle.foregroundColor ?? AppColors.matteBlack,
              ),
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
        ] else if (icon != null) ...[
          Icon(icon, size: _getIconSize()),
          const SizedBox(width: AppSpacing.sm),
        ],
        Text(label, style: textStyle),
        if (trailingIcon != null && !isLoading) ...[
          const SizedBox(width: AppSpacing.sm),
          Icon(trailingIcon, size: _getIconSize()),
        ],
      ],
    );

    switch (variant) {
      case PeshaButtonVariant.primary:
      case PeshaButtonVariant.gold:
        return SizedBox(
          width: isFullWidth ? double.infinity : null,
          child: ElevatedButton(
            onPressed: isLoading ? null : onPressed,
            style: ElevatedButton.styleFrom(
              backgroundColor: buttonStyle.backgroundColor,
              foregroundColor: buttonStyle.foregroundColor,
              padding: padding,
              shape: RoundedRectangleBorder(
                borderRadius: AppSpacing.borderRadiusSm,
              ),
              elevation: 0,
            ),
            child: buttonChild,
          ),
        );

      case PeshaButtonVariant.secondary:
        return SizedBox(
          width: isFullWidth ? double.infinity : null,
          child: ElevatedButton(
            onPressed: isLoading ? null : onPressed,
            style: ElevatedButton.styleFrom(
              backgroundColor: buttonStyle.backgroundColor,
              foregroundColor: buttonStyle.foregroundColor,
              padding: padding,
              shape: RoundedRectangleBorder(
                borderRadius: AppSpacing.borderRadiusSm,
              ),
              elevation: 0,
            ),
            child: buttonChild,
          ),
        );

      case PeshaButtonVariant.outline:
        return SizedBox(
          width: isFullWidth ? double.infinity : null,
          child: OutlinedButton(
            onPressed: isLoading ? null : onPressed,
            style: OutlinedButton.styleFrom(
              foregroundColor: buttonStyle.foregroundColor,
              padding: padding,
              shape: RoundedRectangleBorder(
                borderRadius: AppSpacing.borderRadiusSm,
              ),
              side: BorderSide(
                color: buttonStyle.borderColor ?? AppColors.lightBorder,
              ),
            ),
            child: buttonChild,
          ),
        );

      case PeshaButtonVariant.text:
        return SizedBox(
          width: isFullWidth ? double.infinity : null,
          child: TextButton(
            onPressed: isLoading ? null : onPressed,
            style: TextButton.styleFrom(
              foregroundColor: buttonStyle.foregroundColor,
              padding: padding,
            ),
            child: buttonChild,
          ),
        );

      case PeshaButtonVariant.destructive:
        return SizedBox(
          width: isFullWidth ? double.infinity : null,
          child: ElevatedButton(
            onPressed: isLoading ? null : onPressed,
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.error,
              foregroundColor: Colors.white,
              padding: padding,
              shape: RoundedRectangleBorder(
                borderRadius: AppSpacing.borderRadiusSm,
              ),
              elevation: 0,
            ),
            child: buttonChild,
          ),
        );
    }
  }

  _ButtonStyle _buildStyle(bool isDark) {
    switch (variant) {
      case PeshaButtonVariant.primary:
        return _ButtonStyle(
          backgroundColor: AppColors.matteBlack,
          foregroundColor: AppColors.premiumOffWhite,
        );
      case PeshaButtonVariant.secondary:
        return _ButtonStyle(
          backgroundColor:
              isDark ? AppColors.darkSurfaceHighest : AppColors.lightGray,
          foregroundColor:
              isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight,
        );
      case PeshaButtonVariant.outline:
        return _ButtonStyle(
          foregroundColor:
              isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight,
          borderColor: isDark ? AppColors.darkBorder : AppColors.lightBorder,
        );
      case PeshaButtonVariant.text:
        return _ButtonStyle(
          foregroundColor: AppColors.softGold,
        );
      case PeshaButtonVariant.gold:
        return _ButtonStyle(
          backgroundColor: AppColors.softGold,
          foregroundColor: AppColors.matteBlack,
        );
      case PeshaButtonVariant.destructive:
        return _ButtonStyle(
          backgroundColor: AppColors.error,
          foregroundColor: Colors.white,
        );
    }
  }

  EdgeInsetsGeometry _getPadding() {
    switch (size) {
      case PeshaButtonSize.small:
        return const EdgeInsets.symmetric(
          horizontal: AppSpacing.lg,
          vertical: AppSpacing.sm,
        );
      case PeshaButtonSize.medium:
        return const EdgeInsets.symmetric(
          horizontal: AppSpacing.xxl,
          vertical: AppSpacing.md,
        );
      case PeshaButtonSize.large:
        return const EdgeInsets.symmetric(
          horizontal: AppSpacing.xxxl,
          vertical: AppSpacing.lg,
        );
    }
  }

  TextStyle _getTextStyle() {
    switch (size) {
      case PeshaButtonSize.small:
        return AppTypography.labelMedium;
      case PeshaButtonSize.medium:
        return AppTypography.labelLarge;
      case PeshaButtonSize.large:
        return AppTypography.labelLarge.copyWith(fontSize: 16);
    }
  }

  double _getIconSize() {
    switch (size) {
      case PeshaButtonSize.small:
        return 16;
      case PeshaButtonSize.medium:
        return 18;
      case PeshaButtonSize.large:
        return 20;
    }
  }
}

/// Button visual variants.
enum PeshaButtonVariant {
  /// Dark primary button (matte black background).
  primary,

  /// Secondary button with subtle background.
  secondary,

  /// Outlined button with border only.
  outline,

  /// Text-only button.
  text,

  /// Gold accent button for premium CTAs.
  gold,

  /// Red destructive action button.
  destructive,
}

/// Button size variants.
enum PeshaButtonSize {
  /// Small compact button.
  small,

  /// Standard medium button.
  medium,

  /// Large prominent button.
  large,
}

/// Internal style configuration.
class _ButtonStyle {
  const _ButtonStyle({
    this.backgroundColor,
    this.foregroundColor,
    this.borderColor,
  });

  final Color? backgroundColor;
  final Color? foregroundColor;
  final Color? borderColor;
}

import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';

/// Premium card widget with soft shadows and optional glassmorphism.
///
/// Provides a consistent card appearance across the application
/// with support for different variants and interaction states.
class PeshaCard extends StatelessWidget {
  const PeshaCard({
    super.key,
    required this.child,
    this.padding,
    this.margin,
    this.onTap,
    this.variant = PeshaCardVariant.standard,
    this.borderRadius,
    this.width,
    this.height,
  });

  /// Card content.
  final Widget child;

  /// Custom padding (defaults to standard card padding).
  final EdgeInsetsGeometry? padding;

  /// Custom margin.
  final EdgeInsetsGeometry? margin;

  /// Tap callback for interactive cards.
  final VoidCallback? onTap;

  /// Visual variant of the card.
  final PeshaCardVariant variant;

  /// Custom border radius.
  final BorderRadius? borderRadius;

  /// Fixed width (optional).
  final double? width;

  /// Fixed height (optional).
  final double? height;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final effectiveBorderRadius = borderRadius ?? AppSpacing.borderRadiusMd;

    return Container(
      width: width,
      height: height,
      margin: margin,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: effectiveBorderRadius,
          child: Ink(
            decoration: _buildDecoration(isDark, effectiveBorderRadius),
            child: Padding(
              padding: padding ?? AppSpacing.cardPadding,
              child: child,
            ),
          ),
        ),
      ),
    );
  }

  BoxDecoration _buildDecoration(bool isDark, BorderRadius radius) {
    switch (variant) {
      case PeshaCardVariant.standard:
        return BoxDecoration(
          color: isDark
              ? AppColors.darkSurfaceElevated
              : AppColors.premiumOffWhite,
          borderRadius: radius,
          border: Border.all(
            color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
            width: 1,
          ),
          boxShadow: AppSpacing.shadowSm,
        );

      case PeshaCardVariant.elevated:
        return BoxDecoration(
          color: isDark
              ? AppColors.darkSurfaceElevated
              : AppColors.premiumOffWhite,
          borderRadius: radius,
          border: Border.all(
            color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
            width: 1,
          ),
          boxShadow: AppSpacing.shadowMd,
        );

      case PeshaCardVariant.outlined:
        return BoxDecoration(
          color: Colors.transparent,
          borderRadius: radius,
          border: Border.all(
            color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
            width: 1,
          ),
        );

      case PeshaCardVariant.gold:
        return BoxDecoration(
          color: isDark
              ? AppColors.darkSurfaceElevated
              : AppColors.premiumOffWhite,
          borderRadius: radius,
          border: Border.all(
            color: AppColors.softGold.withOpacity(0.5),
            width: 1.5,
          ),
          boxShadow: AppSpacing.shadowGold,
        );

      case PeshaCardVariant.glass:
        return BoxDecoration(
          color: isDark
              ? AppColors.darkSurfaceElevated.withOpacity(0.7)
              : AppColors.premiumOffWhite.withOpacity(0.8),
          borderRadius: radius,
          border: Border.all(
            color: isDark
                ? Colors.white.withOpacity(0.1)
                : Colors.white.withOpacity(0.5),
            width: 1,
          ),
          boxShadow: AppSpacing.shadowSm,
        );
    }
  }
}

/// Visual variants for PeshaCard.
enum PeshaCardVariant {
  /// Standard card with subtle shadow and border.
  standard,

  /// Elevated card with more prominent shadow.
  elevated,

  /// Outlined card with no fill, only border.
  outlined,

  /// Gold-accented card for premium/highlighted content.
  gold,

  /// Glassmorphism card with semi-transparent background.
  glass,
}

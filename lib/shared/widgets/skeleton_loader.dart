import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';

/// Shimmer loading placeholder widget.
///
/// Provides various skeleton shapes for loading states,
/// creating a premium shimmer effect while content loads.
class SkeletonLoader extends StatelessWidget {
  const SkeletonLoader({
    super.key,
    this.width,
    this.height,
    this.borderRadius,
    this.shape = SkeletonShape.rectangle,
  });

  /// Creates a text line skeleton.
  const SkeletonLoader.text({
    super.key,
    this.width = 200,
    this.height = 14,
  })  : borderRadius = null,
        shape = SkeletonShape.rectangle;

  /// Creates a circular avatar skeleton.
  const SkeletonLoader.circle({
    super.key,
    double size = 40,
  })  : width = size,
        height = size,
        borderRadius = null,
        shape = SkeletonShape.circle;

  /// Creates a card-shaped skeleton.
  const SkeletonLoader.card({
    super.key,
    this.width = double.infinity,
    this.height = 120,
  })  : borderRadius = null,
        shape = SkeletonShape.card;

  /// Width of the skeleton element.
  final double? width;

  /// Height of the skeleton element.
  final double? height;

  /// Custom border radius.
  final BorderRadius? borderRadius;

  /// Shape of the skeleton element.
  final SkeletonShape shape;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final baseColor =
        isDark ? AppColors.darkSurfaceHighest : const Color(0xFFE8E4DC);
    final highlightColor =
        isDark ? AppColors.darkBorder : const Color(0xFFF5F0E8);

    return Shimmer.fromColors(
      baseColor: baseColor,
      highlightColor: highlightColor,
      child: Container(
        width: width,
        height: height,
        decoration: BoxDecoration(
          color: baseColor,
          borderRadius: _getBorderRadius(),
          shape:
              shape == SkeletonShape.circle ? BoxShape.circle : BoxShape.rectangle,
        ),
      ),
    );
  }

  BorderRadius? _getBorderRadius() {
    if (shape == SkeletonShape.circle) return null;
    if (borderRadius != null) return borderRadius;
    switch (shape) {
      case SkeletonShape.rectangle:
        return AppSpacing.borderRadiusXs;
      case SkeletonShape.card:
        return AppSpacing.borderRadiusMd;
      case SkeletonShape.circle:
        return null;
    }
  }
}

/// Skeleton loading shape variants.
enum SkeletonShape {
  /// Rectangle with small border radius.
  rectangle,

  /// Card with larger border radius.
  card,

  /// Perfect circle.
  circle,
}

/// A skeleton loader that mimics a list item layout.
class SkeletonListItem extends StatelessWidget {
  const SkeletonListItem({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: AppSpacing.listItemPadding,
      child: Row(
        children: [
          const SkeletonLoader.circle(size: 44),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SkeletonLoader(
                  width: double.infinity,
                  height: 14,
                  borderRadius: AppSpacing.borderRadiusXs,
                ),
                const SizedBox(height: AppSpacing.sm),
                SkeletonLoader(
                  width: 160,
                  height: 12,
                  borderRadius: AppSpacing.borderRadiusXs,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// A skeleton loader that mimics a KPI card layout.
class SkeletonKpiCard extends StatelessWidget {
  const SkeletonKpiCard({super.key});

  @override
  Widget build(BuildContext context) {
    return const SkeletonLoader.card(height: 100);
  }
}

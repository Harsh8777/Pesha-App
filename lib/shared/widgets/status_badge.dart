import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';

/// Colored status indicator badge.
///
/// Displays a compact status label with appropriate color coding
/// for compliance states, task statuses, and other categorized items.
class StatusBadge extends StatelessWidget {
  const StatusBadge({
    super.key,
    required this.label,
    this.status = StatusType.neutral,
    this.size = StatusBadgeSize.medium,
    this.showDot = true,
  });

  /// Status label text.
  final String label;

  /// Status type determining color.
  final StatusType status;

  /// Badge size variant.
  final StatusBadgeSize size;

  /// Whether to show the colored dot indicator.
  final bool showDot;

  @override
  Widget build(BuildContext context) {
    final colors = _getStatusColors();
    final padding = _getPadding();
    final textStyle = _getTextStyle(context);

    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: colors.background,
        borderRadius: AppSpacing.borderRadiusXl,
        border: Border.all(
          color: colors.border,
          width: 0.5,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (showDot) ...[
            Container(
              width: size == StatusBadgeSize.small ? 5 : 6,
              height: size == StatusBadgeSize.small ? 5 : 6,
              decoration: BoxDecoration(
                color: colors.dot,
                shape: BoxShape.circle,
              ),
            ),
            SizedBox(width: size == StatusBadgeSize.small ? 4 : 6),
          ],
          Text(
            label,
            style: textStyle?.copyWith(color: colors.text),
          ),
        ],
      ),
    );
  }

  _StatusColors _getStatusColors() {
    switch (status) {
      case StatusType.success:
        return _StatusColors(
          background: AppColors.successBackground,
          text: AppColors.success,
          dot: AppColors.success,
          border: AppColors.success.withOpacity(0.2),
        );
      case StatusType.warning:
        return _StatusColors(
          background: AppColors.warningBackground,
          text: AppColors.warning,
          dot: AppColors.warning,
          border: AppColors.warning.withOpacity(0.2),
        );
      case StatusType.error:
        return _StatusColors(
          background: AppColors.errorBackground,
          text: AppColors.error,
          dot: AppColors.error,
          border: AppColors.error.withOpacity(0.2),
        );
      case StatusType.info:
        return _StatusColors(
          background: AppColors.infoBackground,
          text: AppColors.info,
          dot: AppColors.info,
          border: AppColors.info.withOpacity(0.2),
        );
      case StatusType.neutral:
        return _StatusColors(
          background: const Color(0xFFF5F5F5),
          text: AppColors.mediumGray,
          dot: AppColors.mediumGray,
          border: AppColors.lightBorder,
        );
      case StatusType.gold:
        return _StatusColors(
          background: AppColors.paleGold.withOpacity(0.3),
          text: AppColors.darkGold,
          dot: AppColors.softGold,
          border: AppColors.softGold.withOpacity(0.3),
        );
    }
  }

  EdgeInsetsGeometry _getPadding() {
    switch (size) {
      case StatusBadgeSize.small:
        return const EdgeInsets.symmetric(horizontal: 8, vertical: 2);
      case StatusBadgeSize.medium:
        return const EdgeInsets.symmetric(horizontal: 10, vertical: 4);
      case StatusBadgeSize.large:
        return const EdgeInsets.symmetric(horizontal: 12, vertical: 6);
    }
  }

  TextStyle? _getTextStyle(BuildContext context) {
    switch (size) {
      case StatusBadgeSize.small:
        return Theme.of(context).textTheme.labelSmall;
      case StatusBadgeSize.medium:
        return Theme.of(context).textTheme.labelMedium;
      case StatusBadgeSize.large:
        return Theme.of(context).textTheme.labelLarge;
    }
  }
}

/// Status type determining badge color scheme.
enum StatusType {
  /// Green - compliant, active, complete.
  success,

  /// Amber - pending, attention needed.
  warning,

  /// Red - expired, overdue, error.
  error,

  /// Blue - informational.
  info,

  /// Gray - inactive, draft.
  neutral,

  /// Gold - premium, featured.
  gold,
}

/// Badge size variants.
enum StatusBadgeSize {
  /// Small compact badge.
  small,

  /// Standard medium badge.
  medium,

  /// Large prominent badge.
  large,
}

/// Internal color configuration for status badges.
class _StatusColors {
  const _StatusColors({
    required this.background,
    required this.text,
    required this.dot,
    required this.border,
  });

  final Color background;
  final Color text;
  final Color dot;
  final Color border;
}

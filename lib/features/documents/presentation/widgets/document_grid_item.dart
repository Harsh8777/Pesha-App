import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../shared/models/document_model.dart';
import '../../../../shared/widgets/status_badge.dart';

/// Document thumbnail card for the grid/list view.
///
/// Displays a file type icon, document name, upload date,
/// and an expiry warning indicator when applicable.
class DocumentGridItem extends StatelessWidget {
  const DocumentGridItem({
    super.key,
    required this.document,
    required this.onTap,
    this.isGridView = true,
  });

  /// The document to display.
  final DocumentModel document;

  /// Callback when the item is tapped.
  final VoidCallback onTap;

  /// Whether to render in grid style (true) or list style (false).
  final bool isGridView;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    if (!isGridView) {
      return _buildListItem(context, isDark);
    }

    return _buildGridItem(context, isDark);
  }

  Widget _buildGridItem(BuildContext context, bool isDark) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: isDark
              ? AppColors.darkSurfaceElevated
              : AppColors.premiumOffWhite,
          borderRadius: AppSpacing.borderRadiusMd,
          border: Border.all(
            color: _hasExpiryWarning
                ? AppColors.warning.withOpacity(0.4)
                : (isDark ? AppColors.darkBorder : AppColors.lightBorder),
            width: _hasExpiryWarning ? 1.5 : 1,
          ),
          boxShadow: AppSpacing.shadowSm,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // File type icon area
            Expanded(
              flex: 3,
              child: Container(
                width: double.infinity,
                decoration: BoxDecoration(
                  color: _getFileTypeColor.withOpacity(0.08),
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(AppSpacing.radiusMd),
                    topRight: Radius.circular(AppSpacing.radiusMd),
                  ),
                ),
                child: Stack(
                  children: [
                    Center(
                      child: Icon(
                        _getFileTypeIcon,
                        size: 40,
                        color: _getFileTypeColor,
                      ),
                    ),
                    // Expiry warning badge
                    if (_hasExpiryWarning)
                      Positioned(
                        top: AppSpacing.sm,
                        right: AppSpacing.sm,
                        child: Container(
                          padding: const EdgeInsets.all(4),
                          decoration: BoxDecoration(
                            color: AppColors.warning,
                            shape: BoxShape.circle,
                            boxShadow: [
                              BoxShadow(
                                color: AppColors.warning.withOpacity(0.3),
                                blurRadius: 4,
                              ),
                            ],
                          ),
                          child: const Icon(
                            Icons.schedule,
                            size: 12,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    // Status indicator
                    Positioned(
                      top: AppSpacing.sm,
                      left: AppSpacing.sm,
                      child: StatusBadge(
                        label: document.extension,
                        status: StatusType.neutral,
                        size: StatusBadgeSize.small,
                        showDot: false,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            // Document info
            Expanded(
              flex: 2,
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.md),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      document.name,
                      style: Theme.of(context).textTheme.labelLarge?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const Spacer(),
                    Row(
                      children: [
                        Icon(
                          Icons.access_time,
                          size: 12,
                          color: isDark
                              ? AppColors.textTertiaryDark
                              : AppColors.textTertiaryLight,
                        ),
                        const SizedBox(width: AppSpacing.xs),
                        Expanded(
                          child: Text(
                            _formatDate(document.createdAt),
                            style:
                                Theme.of(context).textTheme.bodySmall?.copyWith(
                                      color: isDark
                                          ? AppColors.textTertiaryDark
                                          : AppColors.textTertiaryLight,
                                    ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildListItem(BuildContext context, bool isDark) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: AppSpacing.cardPaddingCompact,
        decoration: BoxDecoration(
          color: isDark
              ? AppColors.darkSurfaceElevated
              : AppColors.premiumOffWhite,
          borderRadius: AppSpacing.borderRadiusMd,
          border: Border.all(
            color: _hasExpiryWarning
                ? AppColors.warning.withOpacity(0.4)
                : (isDark ? AppColors.darkBorder : AppColors.lightBorder),
            width: _hasExpiryWarning ? 1.5 : 1,
          ),
          boxShadow: AppSpacing.shadowSm,
        ),
        child: Row(
          children: [
            // File type icon
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: _getFileTypeColor.withOpacity(0.1),
                borderRadius: AppSpacing.borderRadiusSm,
              ),
              child: Icon(
                _getFileTypeIcon,
                color: _getFileTypeColor,
                size: 24,
              ),
            ),
            const SizedBox(width: AppSpacing.md),
            // Document info
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    document.name,
                    style: Theme.of(context).textTheme.labelLarge?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: AppSpacing.xxs),
                  Row(
                    children: [
                      Text(
                        document.formattedFileSize,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: isDark
                                  ? AppColors.textTertiaryDark
                                  : AppColors.textTertiaryLight,
                            ),
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      Text(
                        _formatDate(document.createdAt),
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: isDark
                                  ? AppColors.textTertiaryDark
                                  : AppColors.textTertiaryLight,
                            ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            // Status / expiry
            if (_hasExpiryWarning)
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: AppColors.warningBackground,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.schedule,
                  size: 16,
                  color: AppColors.warning,
                ),
              )
            else
              Icon(
                Icons.chevron_right,
                color: isDark
                    ? AppColors.textTertiaryDark
                    : AppColors.textTertiaryLight,
              ),
          ],
        ),
      ),
    );
  }

  bool get _hasExpiryWarning {
    if (document.expiryDate == null) return false;
    final daysUntil = document.expiryDate!.difference(DateTime.now()).inDays;
    return daysUntil >= 0 && daysUntil <= 30;
  }

  IconData get _getFileTypeIcon {
    if (document.fileType.contains('pdf')) return Icons.picture_as_pdf;
    if (document.fileType.contains('image')) return Icons.image;
    if (document.fileType.contains('word') ||
        document.fileType.contains('doc')) {
      return Icons.description;
    }
    if (document.fileType.contains('sheet') ||
        document.fileType.contains('excel') ||
        document.fileType.contains('csv')) {
      return Icons.table_chart;
    }
    return Icons.insert_drive_file;
  }

  Color get _getFileTypeColor {
    if (document.fileType.contains('pdf')) return const Color(0xFFE53935);
    if (document.fileType.contains('image')) return const Color(0xFF43A047);
    if (document.fileType.contains('word') ||
        document.fileType.contains('doc')) {
      return const Color(0xFF1E88E5);
    }
    if (document.fileType.contains('sheet') ||
        document.fileType.contains('excel') ||
        document.fileType.contains('csv')) {
      return const Color(0xFF2E7D32);
    }
    return AppColors.mediumGray;
  }

  String _formatDate(DateTime date) {
    final months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
    ];
    return '${date.day} ${months[date.month - 1]} ${date.year}';
  }
}

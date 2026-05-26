import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../domain/models/service_application_model.dart';

/// Interactive checklist of required documents with upload indicators.
///
/// Shows each required document with its upload status, allowing
/// users to tap to upload documents.
class RequirementChecklist extends StatelessWidget {
  const RequirementChecklist({
    super.key,
    required this.documents,
    this.onUpload,
    this.isInteractive = true,
  });

  /// List of document requirements with their status.
  final List<DocumentUpload> documents;

  /// Callback when upload is tapped for a document.
  final void Function(String documentId)? onUpload;

  /// Whether the checklist items are interactive.
  final bool isInteractive;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              'Required Documents',
              style: Theme.of(context).textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
            ),
            const Spacer(),
            Text(
              '${_uploadedCount}/${documents.length}',
              style: Theme.of(context).textTheme.labelMedium?.copyWith(
                    color: AppColors.softGold,
                    fontWeight: FontWeight.w600,
                  ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.sm),
        // Progress bar
        ClipRRect(
          borderRadius: AppSpacing.borderRadiusXl,
          child: LinearProgressIndicator(
            value: documents.isEmpty ? 0 : _uploadedCount / documents.length,
            backgroundColor: isDark ? AppColors.darkBorder : AppColors.lightGray,
            valueColor: const AlwaysStoppedAnimation<Color>(AppColors.softGold),
            minHeight: 4,
          ),
        ),
        const SizedBox(height: AppSpacing.lg),
        // Document items
        ...documents.map((doc) => _DocumentItem(
              document: doc,
              onUpload: isInteractive ? () => onUpload?.call(doc.id) : null,
              isDark: isDark,
            )),
      ],
    );
  }

  int get _uploadedCount => documents
      .where((doc) =>
          doc.status == UploadStatus.uploaded ||
          doc.status == UploadStatus.verified)
      .length;
}

class _DocumentItem extends StatelessWidget {
  const _DocumentItem({
    required this.document,
    required this.isDark,
    this.onUpload,
  });

  final DocumentUpload document;
  final bool isDark;
  final VoidCallback? onUpload;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: AppSpacing.sm),
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: isDark
            ? AppColors.darkSurfaceElevated
            : AppColors.premiumOffWhite,
        borderRadius: AppSpacing.borderRadiusSm,
        border: Border.all(
          color: _getBorderColor(),
        ),
      ),
      child: Row(
        children: [
          // Status indicator
          _StatusIcon(status: document.status),
          const SizedBox(width: AppSpacing.md),
          // Document info
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        document.name,
                        style:
                            Theme.of(context).textTheme.bodyMedium?.copyWith(
                                  fontWeight: FontWeight.w500,
                                ),
                      ),
                    ),
                    if (document.isRequired)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.xs,
                          vertical: 1,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.error.withOpacity(0.1),
                          borderRadius: AppSpacing.borderRadiusXs,
                        ),
                        child: Text(
                          'Required',
                          style:
                              Theme.of(context).textTheme.labelSmall?.copyWith(
                                    color: AppColors.error,
                                    fontSize: 9,
                                  ),
                        ),
                      ),
                  ],
                ),
                if (document.fileName != null) ...[
                  const SizedBox(height: AppSpacing.xxs),
                  Text(
                    document.fileName!,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: isDark
                              ? AppColors.textTertiaryDark
                              : AppColors.textTertiaryLight,
                        ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          // Upload button or status
          _ActionButton(
            status: document.status,
            onTap: onUpload,
          ),
        ],
      ),
    );
  }

  Color _getBorderColor() {
    switch (document.status) {
      case UploadStatus.uploaded:
      case UploadStatus.verified:
        return AppColors.success.withOpacity(0.3);
      case UploadStatus.rejected:
        return AppColors.error.withOpacity(0.3);
      case UploadStatus.uploading:
        return AppColors.softGold.withOpacity(0.3);
      case UploadStatus.pending:
        return isDark ? AppColors.darkBorder : AppColors.lightBorder;
    }
  }
}

class _StatusIcon extends StatelessWidget {
  const _StatusIcon({required this.status});

  final UploadStatus status;

  @override
  Widget build(BuildContext context) {
    switch (status) {
      case UploadStatus.uploaded:
      case UploadStatus.verified:
        return Container(
          width: 32,
          height: 32,
          decoration: BoxDecoration(
            color: AppColors.success.withOpacity(0.1),
            shape: BoxShape.circle,
          ),
          child: const Icon(
            Icons.check_circle,
            size: 18,
            color: AppColors.success,
          ),
        );
      case UploadStatus.rejected:
        return Container(
          width: 32,
          height: 32,
          decoration: BoxDecoration(
            color: AppColors.error.withOpacity(0.1),
            shape: BoxShape.circle,
          ),
          child: const Icon(
            Icons.error_outline,
            size: 18,
            color: AppColors.error,
          ),
        );
      case UploadStatus.uploading:
        return Container(
          width: 32,
          height: 32,
          decoration: BoxDecoration(
            color: AppColors.softGold.withOpacity(0.1),
            shape: BoxShape.circle,
          ),
          child: const Padding(
            padding: EdgeInsets.all(8),
            child: CircularProgressIndicator(
              strokeWidth: 2,
              valueColor: AlwaysStoppedAnimation<Color>(AppColors.softGold),
            ),
          ),
        );
      case UploadStatus.pending:
        return Container(
          width: 32,
          height: 32,
          decoration: BoxDecoration(
            color: AppColors.lightGray.withOpacity(0.5),
            shape: BoxShape.circle,
          ),
          child: const Icon(
            Icons.description_outlined,
            size: 18,
            color: AppColors.mediumGray,
          ),
        );
    }
  }
}

class _ActionButton extends StatelessWidget {
  const _ActionButton({
    required this.status,
    this.onTap,
  });

  final UploadStatus status;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    switch (status) {
      case UploadStatus.uploaded:
      case UploadStatus.verified:
        return const Icon(
          Icons.check,
          size: 20,
          color: AppColors.success,
        );
      case UploadStatus.rejected:
        return GestureDetector(
          onTap: onTap,
          child: Container(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.sm,
              vertical: AppSpacing.xs,
            ),
            decoration: BoxDecoration(
              color: AppColors.error.withOpacity(0.1),
              borderRadius: AppSpacing.borderRadiusXs,
            ),
            child: Text(
              'Re-upload',
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: AppColors.error,
                    fontWeight: FontWeight.w600,
                  ),
            ),
          ),
        );
      case UploadStatus.uploading:
        return const SizedBox(width: 20);
      case UploadStatus.pending:
        return GestureDetector(
          onTap: onTap,
          child: Container(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.sm,
              vertical: AppSpacing.xs,
            ),
            decoration: BoxDecoration(
              color: AppColors.softGold.withOpacity(0.1),
              borderRadius: AppSpacing.borderRadiusXs,
              border: Border.all(
                color: AppColors.softGold.withOpacity(0.3),
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.cloud_upload_outlined,
                  size: 14,
                  color: AppColors.darkGold,
                ),
                const SizedBox(width: AppSpacing.xxs),
                Text(
                  'Upload',
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        color: AppColors.darkGold,
                        fontWeight: FontWeight.w600,
                      ),
                ),
              ],
            ),
          ),
        );
    }
  }
}

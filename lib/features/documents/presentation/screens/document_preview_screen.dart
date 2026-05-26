import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../shared/models/document_model.dart';
import '../../../../shared/widgets/pesha_card.dart';
import '../../../../shared/widgets/status_badge.dart';
import '../../data/repositories/document_repository.dart';
import '../../domain/providers/document_providers.dart';

/// Document preview screen with metadata panel and actions.
///
/// Displays document details including name, type, size, upload date,
/// expiry date, and tags. Provides download, share, and delete actions.
class DocumentPreviewScreen extends ConsumerWidget {
  const DocumentPreviewScreen({
    super.key,
    required this.documentId,
  });

  final String documentId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final repo = ref.watch(documentRepositoryProvider);

    return Scaffold(
      backgroundColor: isDark ? AppColors.darkSurface : AppColors.warmBeige,
      body: FutureBuilder<DocumentModel?>(
        future: repo.getDocumentById(documentId),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(color: AppColors.softGold),
            );
          }

          final document = snapshot.data;
          if (document == null) {
            return _buildNotFound(context, isDark);
          }

          return _buildContent(context, document, isDark);
        },
      ),
    );
  }

  Widget _buildNotFound(BuildContext context, bool isDark) {
    return SafeArea(
      child: Column(
        children: [
          _buildAppBar(context, isDark, null),
          const Expanded(
            child: Center(
              child: Text('Document not found'),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildContent(
      BuildContext context, DocumentModel document, bool isDark) {
    return SafeArea(
      child: Column(
        children: [
          _buildAppBar(context, isDark, document),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Document preview area
                  _buildPreviewArea(context, document, isDark),
                  const SizedBox(height: AppSpacing.xxl),
                  // Document name and status
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          document.name,
                          style: Theme.of(context)
                              .textTheme
                              .headlineSmall
                              ?.copyWith(fontWeight: FontWeight.w700),
                        ),
                      ),
                      StatusBadge(
                        label: document.status.label,
                        status: _getStatusType(document.status),
                      ),
                    ],
                  ),
                  if (document.description != null) ...[
                    const SizedBox(height: AppSpacing.sm),
                    Text(
                      document.description!,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: isDark
                                ? AppColors.textSecondaryDark
                                : AppColors.textSecondaryLight,
                          ),
                    ),
                  ],
                  const SizedBox(height: AppSpacing.xxl),
                  // Metadata panel
                  _buildMetadataPanel(context, document, isDark),
                  const SizedBox(height: AppSpacing.lg),
                  // Tags
                  if (document.tags.isNotEmpty)
                    _buildTagsSection(context, document, isDark),
                  const SizedBox(height: AppSpacing.xxl),
                  // Actions
                  _buildActions(context, document, isDark),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAppBar(
      BuildContext context, bool isDark, DocumentModel? document) {
    return Padding(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Row(
        children: [
          GestureDetector(
            onTap: () => context.pop(),
            child: Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: isDark
                    ? AppColors.darkSurfaceElevated
                    : AppColors.premiumOffWhite,
                borderRadius: AppSpacing.borderRadiusSm,
                border: Border.all(
                  color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
                ),
              ),
              child: const Icon(Icons.arrow_back_ios_new, size: 18),
            ),
          ),
          const Spacer(),
          if (document != null) ...[
            _ActionIconButton(
              icon: Icons.share_outlined,
              isDark: isDark,
              onTap: () {},
            ),
            const SizedBox(width: AppSpacing.sm),
            _ActionIconButton(
              icon: Icons.more_vert,
              isDark: isDark,
              onTap: () {},
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildPreviewArea(
      BuildContext context, DocumentModel document, bool isDark) {
    return Container(
      height: 200,
      width: double.infinity,
      decoration: BoxDecoration(
        color: _getFileColor(document).withOpacity(0.08),
        borderRadius: AppSpacing.borderRadiusMd,
        border: Border.all(
          color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
        ),
      ),
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              _getFileIcon(document),
              size: 64,
              color: _getFileColor(document),
            ),
            const SizedBox(height: AppSpacing.md),
            Text(
              document.extension,
              style: Theme.of(context).textTheme.labelLarge?.copyWith(
                    color: _getFileColor(document),
                    fontWeight: FontWeight.w700,
                  ),
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              document.formattedFileSize,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: isDark
                        ? AppColors.textTertiaryDark
                        : AppColors.textTertiaryLight,
                  ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMetadataPanel(
      BuildContext context, DocumentModel document, bool isDark) {
    return PeshaCard(
      variant: PeshaCardVariant.standard,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Document Details',
            style: Theme.of(context).textTheme.labelLarge?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
          ),
          const SizedBox(height: AppSpacing.md),
          _MetadataRow(
            label: 'File Name',
            value: document.fileName,
            isDark: isDark,
          ),
          _MetadataRow(
            label: 'Category',
            value: document.category.label,
            isDark: isDark,
          ),
          _MetadataRow(
            label: 'File Type',
            value: document.extension,
            isDark: isDark,
          ),
          _MetadataRow(
            label: 'Size',
            value: document.formattedFileSize,
            isDark: isDark,
          ),
          _MetadataRow(
            label: 'Uploaded',
            value: _formatDate(document.createdAt),
            isDark: isDark,
          ),
          if (document.expiryDate != null)
            _MetadataRow(
              label: 'Expires',
              value: _formatDate(document.expiryDate!),
              isDark: isDark,
              isWarning: _isExpiringSoon(document),
            ),
          if (document.version > 1)
            _MetadataRow(
              label: 'Version',
              value: 'v${document.version}',
              isDark: isDark,
            ),
        ],
      ),
    );
  }

  Widget _buildTagsSection(
      BuildContext context, DocumentModel document, bool isDark) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Tags',
          style: Theme.of(context).textTheme.labelLarge?.copyWith(
                fontWeight: FontWeight.w600,
              ),
        ),
        const SizedBox(height: AppSpacing.sm),
        Wrap(
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.sm,
          children: document.tags.map((tag) {
            return Container(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.md,
                vertical: AppSpacing.xs,
              ),
              decoration: BoxDecoration(
                color: AppColors.softGold.withOpacity(0.1),
                borderRadius: AppSpacing.borderRadiusXl,
                border: Border.all(
                  color: AppColors.softGold.withOpacity(0.3),
                ),
              ),
              child: Text(
                tag,
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      color: AppColors.darkGold,
                    ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildActions(
      BuildContext context, DocumentModel document, bool isDark) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SizedBox(
          height: 48,
          child: ElevatedButton.icon(
            onPressed: () {},
            icon: const Icon(Icons.download, size: 20),
            label: const Text('Download'),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.softGold,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: AppSpacing.borderRadiusSm,
              ),
              elevation: 0,
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        Row(
          children: [
            Expanded(
              child: SizedBox(
                height: 48,
                child: OutlinedButton.icon(
                  onPressed: () {},
                  icon: const Icon(Icons.share_outlined, size: 20),
                  label: const Text('Share'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: isDark
                        ? AppColors.textPrimaryDark
                        : AppColors.textPrimaryLight,
                    side: BorderSide(
                      color:
                          isDark ? AppColors.darkBorder : AppColors.lightBorder,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: AppSpacing.borderRadiusSm,
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: SizedBox(
                height: 48,
                child: OutlinedButton.icon(
                  onPressed: () {},
                  icon: const Icon(Icons.delete_outline, size: 20),
                  label: const Text('Delete'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.error,
                    side: const BorderSide(
                      color: AppColors.error,
                      width: 0.5,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: AppSpacing.borderRadiusSm,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  StatusType _getStatusType(DocumentStatus status) {
    switch (status) {
      case DocumentStatus.verified:
        return StatusType.success;
      case DocumentStatus.processing:
        return StatusType.info;
      case DocumentStatus.uploaded:
        return StatusType.neutral;
      case DocumentStatus.rejected:
        return StatusType.error;
      case DocumentStatus.expired:
        return StatusType.error;
      case DocumentStatus.archived:
        return StatusType.neutral;
    }
  }

  bool _isExpiringSoon(DocumentModel document) {
    if (document.expiryDate == null) return false;
    final daysUntil = document.expiryDate!.difference(DateTime.now()).inDays;
    return daysUntil >= 0 && daysUntil <= 30;
  }

  IconData _getFileIcon(DocumentModel document) {
    if (document.fileType.contains('pdf')) return Icons.picture_as_pdf;
    if (document.fileType.contains('image')) return Icons.image;
    if (document.fileType.contains('word')) return Icons.description;
    return Icons.insert_drive_file;
  }

  Color _getFileColor(DocumentModel document) {
    if (document.fileType.contains('pdf')) return const Color(0xFFE53935);
    if (document.fileType.contains('image')) return const Color(0xFF43A047);
    if (document.fileType.contains('word')) return const Color(0xFF1E88E5);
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

class _ActionIconButton extends StatelessWidget {
  const _ActionIconButton({
    required this.icon,
    required this.isDark,
    required this.onTap,
  });

  final IconData icon;
  final bool isDark;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: isDark
              ? AppColors.darkSurfaceElevated
              : AppColors.premiumOffWhite,
          borderRadius: AppSpacing.borderRadiusSm,
          border: Border.all(
            color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
          ),
        ),
        child: Icon(icon, size: 20),
      ),
    );
  }
}

class _MetadataRow extends StatelessWidget {
  const _MetadataRow({
    required this.label,
    required this.value,
    required this.isDark,
    this.isWarning = false,
  });

  final String label;
  final String value;
  final bool isDark;
  final bool isWarning;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.md),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 100,
            child: Text(
              label,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: isDark
                        ? AppColors.textTertiaryDark
                        : AppColors.textTertiaryLight,
                  ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w500,
                    color: isWarning ? AppColors.warning : null,
                  ),
            ),
          ),
        ],
      ),
    );
  }
}

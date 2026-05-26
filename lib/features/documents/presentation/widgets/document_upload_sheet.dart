import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../shared/models/document_model.dart';
import '../../domain/providers/document_providers.dart';

/// Bottom sheet for uploading documents.
///
/// Provides a drag-and-drop styled area, file picker button,
/// category dropdown, tags input, and upload progress indicator.
class DocumentUploadSheet extends ConsumerStatefulWidget {
  const DocumentUploadSheet({super.key});

  @override
  ConsumerState<DocumentUploadSheet> createState() =>
      _DocumentUploadSheetState();
}

class _DocumentUploadSheetState extends ConsumerState<DocumentUploadSheet> {
  DocumentCategory _selectedCategory = DocumentCategory.other;
  final _tagsController = TextEditingController();
  final _nameController = TextEditingController();
  String? _selectedFileName;
  bool _isUploading = false;
  double _uploadProgress = 0.0;

  @override
  void dispose() {
    _tagsController.dispose();
    _nameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.lg,
        AppSpacing.sm,
        AppSpacing.lg,
        AppSpacing.xxl,
      ),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurfaceHighest : AppColors.premiumOffWhite,
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(AppSpacing.radiusXl),
          topRight: Radius.circular(AppSpacing.radiusXl),
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Handle bar
          Center(
            child: Container(
              width: 40,
              height: 4,
              margin: const EdgeInsets.only(bottom: AppSpacing.lg),
              decoration: BoxDecoration(
                color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
                borderRadius: AppSpacing.borderRadiusFull,
              ),
            ),
          ),
          // Title
          Text(
            'Upload Document',
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
          ),
          const SizedBox(height: AppSpacing.lg),
          // Drop zone area
          _buildDropZone(context, isDark),
          const SizedBox(height: AppSpacing.lg),
          // Document name field
          _buildTextField(
            context,
            controller: _nameController,
            label: 'Document Name',
            hint: 'Enter a name for this document',
            isDark: isDark,
          ),
          const SizedBox(height: AppSpacing.md),
          // Category dropdown
          _buildCategoryDropdown(context, isDark),
          const SizedBox(height: AppSpacing.md),
          // Tags input
          _buildTextField(
            context,
            controller: _tagsController,
            label: 'Tags',
            hint: 'Separate with commas (e.g. tax, annual, gst)',
            isDark: isDark,
          ),
          const SizedBox(height: AppSpacing.xl),
          // Upload progress
          if (_isUploading) ...[
            ClipRRect(
              borderRadius: AppSpacing.borderRadiusSm,
              child: LinearProgressIndicator(
                value: _uploadProgress,
                backgroundColor: isDark
                    ? AppColors.darkBorder
                    : AppColors.lightBorder,
                valueColor: const AlwaysStoppedAnimation<Color>(
                  AppColors.softGold,
                ),
                minHeight: 6,
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              '${(_uploadProgress * 100).toInt()}% uploaded',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: AppColors.softGold,
                  ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppSpacing.lg),
          ],
          // Upload button
          SizedBox(
            height: 52,
            child: ElevatedButton(
              onPressed: _isUploading ? null : _handleUpload,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.softGold,
                foregroundColor: Colors.white,
                disabledBackgroundColor: AppColors.softGold.withOpacity(0.5),
                shape: RoundedRectangleBorder(
                  borderRadius: AppSpacing.borderRadiusSm,
                ),
                elevation: 0,
              ),
              child: Text(
                _isUploading ? 'Uploading...' : 'Upload Document',
                style: Theme.of(context).textTheme.labelLarge?.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                    ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDropZone(BuildContext context, bool isDark) {
    return GestureDetector(
      onTap: _pickFile,
      child: Container(
        height: 120,
        decoration: BoxDecoration(
          color: isDark
              ? AppColors.darkSurface.withOpacity(0.5)
              : AppColors.warmBeige.withOpacity(0.5),
          borderRadius: AppSpacing.borderRadiusMd,
          border: Border.all(
            color: _selectedFileName != null
                ? AppColors.softGold
                : (isDark ? AppColors.darkBorder : AppColors.lightBorder),
            width: 1.5,
            strokeAlign: BorderSide.strokeAlignInside,
          ),
        ),
        child: _selectedFileName != null
            ? Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(
                      Icons.check_circle,
                      color: AppColors.success,
                      size: 32,
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Text(
                      _selectedFileName!,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            fontWeight: FontWeight.w500,
                          ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      'Tap to change file',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: AppColors.softGold,
                          ),
                    ),
                  ],
                ),
              )
            : Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.cloud_upload_outlined,
                      size: 36,
                      color: isDark
                          ? AppColors.textTertiaryDark
                          : AppColors.textTertiaryLight,
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Text(
                      'Tap to select a file',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: isDark
                                ? AppColors.textSecondaryDark
                                : AppColors.textSecondaryLight,
                          ),
                    ),
                    const SizedBox(height: AppSpacing.xxs),
                    Text(
                      'PDF, DOC, JPG, PNG up to 10MB',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: isDark
                                ? AppColors.textTertiaryDark
                                : AppColors.textTertiaryLight,
                          ),
                    ),
                  ],
                ),
              ),
      ),
    );
  }

  Widget _buildTextField(
    BuildContext context, {
    required TextEditingController controller,
    required String label,
    required String hint,
    required bool isDark,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: Theme.of(context).textTheme.labelMedium?.copyWith(
                color: isDark
                    ? AppColors.textSecondaryDark
                    : AppColors.textSecondaryLight,
              ),
        ),
        const SizedBox(height: AppSpacing.xs),
        TextField(
          controller: controller,
          decoration: InputDecoration(
            hintText: hint,
            filled: true,
            fillColor: isDark ? AppColors.darkSurface : AppColors.warmBeige,
            border: OutlineInputBorder(
              borderRadius: AppSpacing.borderRadiusSm,
              borderSide: BorderSide(
                color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
              ),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: AppSpacing.borderRadiusSm,
              borderSide: BorderSide(
                color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
              ),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: AppSpacing.borderRadiusSm,
              borderSide: const BorderSide(
                color: AppColors.softGold,
              ),
            ),
            contentPadding: AppSpacing.inputPadding,
          ),
        ),
      ],
    );
  }

  Widget _buildCategoryDropdown(BuildContext context, bool isDark) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Category',
          style: Theme.of(context).textTheme.labelMedium?.copyWith(
                color: isDark
                    ? AppColors.textSecondaryDark
                    : AppColors.textSecondaryLight,
              ),
        ),
        const SizedBox(height: AppSpacing.xs),
        DropdownButtonFormField<DocumentCategory>(
          value: _selectedCategory,
          onChanged: (value) {
            if (value != null) {
              setState(() => _selectedCategory = value);
            }
          },
          decoration: InputDecoration(
            filled: true,
            fillColor: isDark ? AppColors.darkSurface : AppColors.warmBeige,
            border: OutlineInputBorder(
              borderRadius: AppSpacing.borderRadiusSm,
              borderSide: BorderSide(
                color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
              ),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: AppSpacing.borderRadiusSm,
              borderSide: BorderSide(
                color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
              ),
            ),
            contentPadding: AppSpacing.inputPadding,
          ),
          items: DocumentCategory.values.map((category) {
            return DropdownMenuItem<DocumentCategory>(
              value: category,
              child: Text(category.label),
            );
          }).toList(),
        ),
      ],
    );
  }

  void _pickFile() {
    // Simulates file picking - in real app, use file_picker package
    setState(() {
      _selectedFileName = 'document_upload.pdf';
      if (_nameController.text.isEmpty) {
        _nameController.text = 'Document Upload';
      }
    });
  }

  Future<void> _handleUpload() async {
    if (_selectedFileName == null) {
      _pickFile();
      return;
    }

    setState(() {
      _isUploading = true;
      _uploadProgress = 0.0;
    });

    // Simulate upload progress
    for (int i = 1; i <= 10; i++) {
      await Future.delayed(const Duration(milliseconds: 150));
      if (mounted) {
        setState(() => _uploadProgress = i / 10);
      }
    }

    if (mounted) {
      setState(() => _isUploading = false);
      Navigator.of(context).pop();
    }
  }
}

/// Helper for borderRadius full
extension on AppSpacing {
  static const BorderRadius borderRadiusFull = BorderRadius.all(
    Radius.circular(AppSpacing.radiusFull),
  );
}

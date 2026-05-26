import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../shared/models/document_model.dart';
import '../../domain/providers/document_providers.dart';
import '../widgets/document_filter_bar.dart';
import '../widgets/document_grid_item.dart';
import '../widgets/document_upload_sheet.dart';
import '../widgets/expiry_reminder_card.dart';

/// Main document vault screen with grid/list toggle, search, and category filters.
///
/// Provides a secure premium cloud storage feel with grid and list view
/// modes, category-based filtering, search, and a floating action button
/// for document uploads.
class DocumentVaultScreen extends ConsumerWidget {
  const DocumentVaultScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final viewMode = ref.watch(documentViewModeProvider);
    final filteredDocs = ref.watch(filteredDocumentsProvider);
    final expiringDocs = ref.watch(expiringDocumentsProvider);
    final searchQuery = ref.watch(documentSearchQueryProvider);

    return Scaffold(
      backgroundColor: isDark ? AppColors.darkSurface : AppColors.warmBeige,
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showUploadSheet(context),
        backgroundColor: AppColors.softGold,
        elevation: 4,
        child: const Icon(Icons.add, color: Colors.white),
      ),
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            // Header
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.lg,
                  AppSpacing.lg,
                  AppSpacing.lg,
                  AppSpacing.sm,
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Document Vault',
                            style: Theme.of(context)
                                .textTheme
                                .headlineMedium
                                ?.copyWith(fontWeight: FontWeight.w700),
                          ),
                          const SizedBox(height: AppSpacing.xxs),
                          Text(
                            'Securely store and manage documents',
                            style: Theme.of(context)
                                .textTheme
                                .bodyMedium
                                ?.copyWith(
                                  color: isDark
                                      ? AppColors.textSecondaryDark
                                      : AppColors.textSecondaryLight,
                                ),
                          ),
                        ],
                      ),
                    ),
                    // View mode toggle
                    _ViewModeToggle(
                      viewMode: viewMode,
                      onChanged: (mode) => ref
                          .read(documentViewModeProvider.notifier)
                          .state = mode,
                      isDark: isDark,
                    ),
                  ],
                ),
              ),
            ),
            // Search bar
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.lg,
                  vertical: AppSpacing.sm,
                ),
                child: _SearchBar(
                  value: searchQuery,
                  isDark: isDark,
                  onChanged: (value) => ref
                      .read(documentSearchQueryProvider.notifier)
                      .state = value,
                ),
              ),
            ),
            // Expiry reminder card
            SliverToBoxAdapter(
              child: expiringDocs.when(
                data: (docs) => docs.isNotEmpty
                    ? Padding(
                        padding: const EdgeInsets.only(
                          top: AppSpacing.sm,
                          bottom: AppSpacing.md,
                        ),
                        child: ExpiryReminderCard(
                          expiringDocuments: docs,
                          onViewAll: () => ref
                              .read(documentExpiryFilterProvider.notifier)
                              .state = true,
                        ),
                      )
                    : const SizedBox.shrink(),
                loading: () => const SizedBox.shrink(),
                error: (_, __) => const SizedBox.shrink(),
              ),
            ),
            // Filter bar
            const SliverToBoxAdapter(
              child: DocumentFilterBar(),
            ),
            const SliverToBoxAdapter(
              child: SizedBox(height: AppSpacing.lg),
            ),
            // Documents grid/list
            filteredDocs.when(
              data: (documents) {
                if (documents.isEmpty) {
                  return SliverToBoxAdapter(
                    child: _EmptyState(isDark: isDark),
                  );
                }
                if (viewMode == DocumentViewMode.grid) {
                  return _buildGridView(context, documents);
                }
                return _buildListView(context, documents);
              },
              loading: () => const SliverToBoxAdapter(
                child: Center(
                  child: Padding(
                    padding: EdgeInsets.all(AppSpacing.huge),
                    child: CircularProgressIndicator(
                      color: AppColors.softGold,
                    ),
                  ),
                ),
              ),
              error: (_, __) => SliverToBoxAdapter(
                child: Center(
                  child: Padding(
                    padding: const EdgeInsets.all(AppSpacing.huge),
                    child: Text(
                      'Failed to load documents',
                      style: Theme.of(context).textTheme.bodyLarge,
                    ),
                  ),
                ),
              ),
            ),
            // Bottom spacing
            const SliverToBoxAdapter(
              child: SizedBox(height: AppSpacing.gigantic),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildGridView(BuildContext context, List<DocumentModel> documents) {
    return SliverPadding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
      sliver: SliverGrid(
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          mainAxisSpacing: AppSpacing.md,
          crossAxisSpacing: AppSpacing.md,
          childAspectRatio: 0.85,
        ),
        delegate: SliverChildBuilderDelegate(
          (context, index) {
            final doc = documents[index];
            return DocumentGridItem(
              document: doc,
              isGridView: true,
              onTap: () => context.push('/documents/${doc.id}'),
            );
          },
          childCount: documents.length,
        ),
      ),
    );
  }

  Widget _buildListView(BuildContext context, List<DocumentModel> documents) {
    return SliverPadding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
      sliver: SliverList(
        delegate: SliverChildBuilderDelegate(
          (context, index) {
            final doc = documents[index];
            return Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.sm),
              child: DocumentGridItem(
                document: doc,
                isGridView: false,
                onTap: () => context.push('/documents/${doc.id}'),
              ),
            );
          },
          childCount: documents.length,
        ),
      ),
    );
  }

  void _showUploadSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom,
        ),
        child: const DocumentUploadSheet(),
      ),
    );
  }
}

class _ViewModeToggle extends StatelessWidget {
  const _ViewModeToggle({
    required this.viewMode,
    required this.onChanged,
    required this.isDark,
  });

  final DocumentViewMode viewMode;
  final void Function(DocumentViewMode) onChanged;
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.xxs),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurfaceElevated : AppColors.lightGray,
        borderRadius: AppSpacing.borderRadiusSm,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _ToggleBtn(
            icon: Icons.grid_view_rounded,
            isActive: viewMode == DocumentViewMode.grid,
            onTap: () => onChanged(DocumentViewMode.grid),
            isDark: isDark,
          ),
          const SizedBox(width: AppSpacing.xxs),
          _ToggleBtn(
            icon: Icons.view_list_rounded,
            isActive: viewMode == DocumentViewMode.list,
            onTap: () => onChanged(DocumentViewMode.list),
            isDark: isDark,
          ),
        ],
      ),
    );
  }
}

class _ToggleBtn extends StatelessWidget {
  const _ToggleBtn({
    required this.icon,
    required this.isActive,
    required this.onTap,
    required this.isDark,
  });

  final IconData icon;
  final bool isActive;
  final VoidCallback onTap;
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.all(AppSpacing.sm),
        decoration: BoxDecoration(
          color: isActive
              ? (isDark ? AppColors.darkSurface : AppColors.premiumOffWhite)
              : Colors.transparent,
          borderRadius: AppSpacing.borderRadiusXs,
          boxShadow: isActive ? AppSpacing.shadowSm : null,
        ),
        child: Icon(
          icon,
          size: 20,
          color: isActive
              ? AppColors.softGold
              : (isDark
                  ? AppColors.textTertiaryDark
                  : AppColors.textTertiaryLight),
        ),
      ),
    );
  }
}

class _SearchBar extends StatelessWidget {
  const _SearchBar({
    required this.value,
    required this.isDark,
    required this.onChanged,
  });

  final String value;
  final bool isDark;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    return TextField(
      onChanged: onChanged,
      decoration: InputDecoration(
        hintText: 'Search documents...',
        prefixIcon: Icon(
          Icons.search,
          color: isDark
              ? AppColors.textTertiaryDark
              : AppColors.textTertiaryLight,
        ),
        suffixIcon: value.isNotEmpty
            ? IconButton(
                icon: const Icon(Icons.clear, size: 20),
                onPressed: () => onChanged(''),
              )
            : null,
        filled: true,
        fillColor:
            isDark ? AppColors.darkSurfaceElevated : AppColors.premiumOffWhite,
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
          borderSide: const BorderSide(color: AppColors.softGold),
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.lg,
          vertical: AppSpacing.md,
        ),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({required this.isDark});

  final bool isDark;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(AppSpacing.huge),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.folder_open_outlined,
            size: 64,
            color: isDark
                ? AppColors.textTertiaryDark
                : AppColors.textTertiaryLight,
          ),
          const SizedBox(height: AppSpacing.lg),
          Text(
            'No documents found',
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  color: isDark
                      ? AppColors.textSecondaryDark
                      : AppColors.textSecondaryLight,
                ),
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            'Upload your first document or adjust your filters',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: isDark
                      ? AppColors.textTertiaryDark
                      : AppColors.textTertiaryLight,
                ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

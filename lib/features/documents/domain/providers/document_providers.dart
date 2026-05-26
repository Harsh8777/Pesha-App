import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../shared/models/document_model.dart';
import '../../data/repositories/document_repository.dart';

/// Provider for the document repository instance.
final documentRepositoryProvider = Provider<DocumentRepository>((ref) {
  return DocumentRepository();
});

/// Provider for all documents.
final documentsProvider = FutureProvider<List<DocumentModel>>((ref) {
  final repo = ref.watch(documentRepositoryProvider);
  return repo.getDocuments();
});

/// Provider for document search query.
final documentSearchQueryProvider = StateProvider<String>((ref) => '');

/// Provider for the active document category filter.
final documentCategoryFilterProvider =
    StateProvider<DocumentCategoryFilter>((ref) => DocumentCategoryFilter.all);

/// Provider for the active document sort mode.
final documentSortModeProvider =
    StateProvider<DocumentSortMode>((ref) => DocumentSortMode.dateNewest);

/// Provider for the view mode (grid or list).
final documentViewModeProvider =
    StateProvider<DocumentViewMode>((ref) => DocumentViewMode.grid);

/// Provider for showing only expiring documents.
final documentExpiryFilterProvider = StateProvider<bool>((ref) => false);

/// Provider for documents expiring within 30 days.
final expiringDocumentsProvider = FutureProvider<List<DocumentModel>>((ref) {
  final repo = ref.watch(documentRepositoryProvider);
  return repo.getExpiringDocuments(30);
});

/// Provider for filtered and sorted documents.
final filteredDocumentsProvider =
    Provider<AsyncValue<List<DocumentModel>>>((ref) {
  final documentsAsync = ref.watch(documentsProvider);
  final searchQuery = ref.watch(documentSearchQueryProvider);
  final categoryFilter = ref.watch(documentCategoryFilterProvider);
  final sortMode = ref.watch(documentSortModeProvider);
  final expiryOnly = ref.watch(documentExpiryFilterProvider);

  return documentsAsync.when(
    data: (documents) {
      var filtered = documents.toList();

      // Apply search filter
      if (searchQuery.isNotEmpty) {
        final lowerQuery = searchQuery.toLowerCase();
        filtered = filtered.where((doc) {
          return doc.name.toLowerCase().contains(lowerQuery) ||
              doc.fileName.toLowerCase().contains(lowerQuery) ||
              doc.tags.any((tag) => tag.toLowerCase().contains(lowerQuery)) ||
              (doc.description?.toLowerCase().contains(lowerQuery) ?? false);
        }).toList();
      }

      // Apply category filter
      switch (categoryFilter) {
        case DocumentCategoryFilter.legal:
          filtered = filtered
              .where((doc) =>
                  doc.category == DocumentCategory.contract ||
                  doc.category == DocumentCategory.correspondence)
              .toList();
          break;
        case DocumentCategoryFilter.tax:
          filtered = filtered
              .where((doc) => doc.category == DocumentCategory.taxDocument)
              .toList();
          break;
        case DocumentCategoryFilter.identity:
          filtered = filtered
              .where((doc) => doc.category == DocumentCategory.identification)
              .toList();
          break;
        case DocumentCategoryFilter.certificates:
          filtered = filtered
              .where((doc) =>
                  doc.category == DocumentCategory.certificate ||
                  doc.category == DocumentCategory.license ||
                  doc.category == DocumentCategory.permit)
              .toList();
          break;
        case DocumentCategoryFilter.other:
          filtered = filtered
              .where((doc) =>
                  doc.category == DocumentCategory.financial ||
                  doc.category == DocumentCategory.report ||
                  doc.category == DocumentCategory.other)
              .toList();
          break;
        case DocumentCategoryFilter.all:
          break;
      }

      // Apply expiry filter
      if (expiryOnly) {
        final now = DateTime.now();
        filtered = filtered.where((doc) {
          if (doc.expiryDate == null) return false;
          final daysUntil = doc.expiryDate!.difference(now).inDays;
          return daysUntil >= 0 && daysUntil <= 30;
        }).toList();
      }

      // Apply sort
      switch (sortMode) {
        case DocumentSortMode.dateNewest:
          filtered.sort((a, b) => b.createdAt.compareTo(a.createdAt));
          break;
        case DocumentSortMode.dateOldest:
          filtered.sort((a, b) => a.createdAt.compareTo(b.createdAt));
          break;
        case DocumentSortMode.nameAZ:
          filtered.sort((a, b) => a.name.compareTo(b.name));
          break;
        case DocumentSortMode.nameZA:
          filtered.sort((a, b) => b.name.compareTo(a.name));
          break;
        case DocumentSortMode.type:
          filtered.sort((a, b) => a.fileType.compareTo(b.fileType));
          break;
      }

      return AsyncValue.data(filtered);
    },
    loading: () => const AsyncValue.loading(),
    error: (error, stack) => AsyncValue.error(error, stack),
  );
});

/// Provider for upload progress state.
final uploadProgressProvider = StateProvider<double?>((ref) => null);

/// Provider for upload in-progress flag.
final isUploadingProvider = StateProvider<bool>((ref) => false);

/// Document category filter options for the vault.
enum DocumentCategoryFilter {
  all,
  legal,
  tax,
  identity,
  certificates,
  other,
}

/// Document sort modes.
enum DocumentSortMode {
  dateNewest,
  dateOldest,
  nameAZ,
  nameZA,
  type,
}

/// Document view mode.
enum DocumentViewMode {
  grid,
  list,
}

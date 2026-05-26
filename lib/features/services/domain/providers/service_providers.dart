import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../shared/models/service_model.dart';
import '../../data/repositories/service_repository.dart';
import '../models/service_application_model.dart';

/// Provider for the service repository instance.
final serviceRepositoryProvider = Provider<ServiceRepository>((ref) {
  return ServiceRepository();
});

/// Provider for all services.
final servicesProvider = FutureProvider<List<ServiceModel>>((ref) {
  final repo = ref.watch(serviceRepositoryProvider);
  return repo.getServices();
});

/// Provider for popular services.
final popularServicesProvider = FutureProvider<List<ServiceModel>>((ref) {
  final repo = ref.watch(serviceRepositoryProvider);
  return repo.getPopularServices();
});

/// Provider for the search query.
final serviceSearchQueryProvider = StateProvider<String>((ref) => '');

/// Provider for the selected service category filter.
final serviceCategoryFilterProvider =
    StateProvider<ServiceCategory?>((ref) => null);

/// Provider for filtered services based on search and category.
final filteredServicesProvider = Provider<AsyncValue<List<ServiceModel>>>((ref) {
  final servicesAsync = ref.watch(servicesProvider);
  final searchQuery = ref.watch(serviceSearchQueryProvider);
  final categoryFilter = ref.watch(serviceCategoryFilterProvider);

  return servicesAsync.when(
    data: (services) {
      var filtered = services.toList();

      // Apply category filter
      if (categoryFilter != null) {
        filtered =
            filtered.where((s) => s.category == categoryFilter).toList();
      }

      // Apply search filter
      if (searchQuery.isNotEmpty) {
        final lowerQuery = searchQuery.toLowerCase();
        filtered = filtered
            .where((s) =>
                s.name.toLowerCase().contains(lowerQuery) ||
                s.description.toLowerCase().contains(lowerQuery))
            .toList();
      }

      return AsyncValue.data(filtered);
    },
    loading: () => const AsyncValue.loading(),
    error: (error, stack) => AsyncValue.error(error, stack),
  );
});

/// Provider for the selected service (detail view).
final selectedServiceProvider =
    FutureProvider.family<ServiceModel?, String>((ref, id) {
  final repo = ref.watch(serviceRepositoryProvider);
  return repo.getServiceById(id);
});

/// Provider for service application state.
final serviceApplicationProvider =
    StateNotifierProvider<ServiceApplicationNotifier, ServiceApplicationModel?>(
        (ref) {
  return ServiceApplicationNotifier();
});

/// Notifier for managing service application state.
class ServiceApplicationNotifier
    extends StateNotifier<ServiceApplicationModel?> {
  ServiceApplicationNotifier() : super(null);

  /// Initialize a new application for a service.
  void startApplication(String serviceId, String serviceName,
      List<String> requirements) {
    state = ServiceApplicationModel(
      serviceId: serviceId,
      serviceName: serviceName,
      documents: requirements
          .asMap()
          .entries
          .map((entry) => DocumentUpload(
                id: 'doc_${entry.key}',
                name: entry.value,
                description: 'Upload ${entry.value}',
              ))
          .toList(),
    );
  }

  /// Update business details.
  void updateDetails({
    String? businessName,
    String? contactPerson,
    String? email,
    String? phone,
    String? additionalNotes,
  }) {
    if (state == null) return;
    state = state!.copyWith(
      businessName: businessName ?? state!.businessName,
      contactPerson: contactPerson ?? state!.contactPerson,
      email: email ?? state!.email,
      phone: phone ?? state!.phone,
      additionalNotes: additionalNotes ?? state!.additionalNotes,
    );
  }

  /// Update selected tier.
  void selectTier(ServiceTier tier) {
    if (state == null) return;
    state = state!.copyWith(selectedTier: tier);
  }

  /// Move to next step.
  void nextStep() {
    if (state == null) return;
    final currentIndex = state!.currentStep.index;
    if (currentIndex < ApplicationStep.values.length - 1) {
      state = state!.copyWith(
        currentStep: ApplicationStep.values[currentIndex + 1],
      );
    }
  }

  /// Move to previous step.
  void previousStep() {
    if (state == null) return;
    final currentIndex = state!.currentStep.index;
    if (currentIndex > 0) {
      state = state!.copyWith(
        currentStep: ApplicationStep.values[currentIndex - 1],
      );
    }
  }

  /// Simulate document upload.
  void uploadDocument(String documentId) {
    if (state == null) return;
    final docs = state!.documents.map((doc) {
      if (doc.id == documentId) {
        return doc.copyWith(
          status: UploadStatus.uploaded,
          fileName: '${doc.name.replaceAll(' ', '_').toLowerCase()}.pdf',
          fileSize: 1024 * 512,
          uploadedAt: DateTime.now(),
        );
      }
      return doc;
    }).toList();
    state = state!.copyWith(documents: docs);
  }

  /// Submit the application.
  Future<void> submitApplication() async {
    if (state == null) return;
    state = state!.copyWith(isSubmitting: true);
    await Future.delayed(const Duration(seconds: 2));
    state = state!.copyWith(
      isSubmitting: false,
      isSubmitted: true,
      currentStep: ApplicationStep.submit,
    );
  }

  /// Reset the application.
  void reset() {
    state = null;
  }
}

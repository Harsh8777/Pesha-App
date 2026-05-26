import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../shared/models/compliance_model.dart';
import '../../data/repositories/compliance_repository.dart';

/// Provider for the compliance repository instance.
final complianceRepositoryProvider = Provider<ComplianceRepository>((ref) {
  return ComplianceRepository();
});

/// Provider for all compliance items.
final complianceItemsProvider = FutureProvider<List<ComplianceModel>>((ref) {
  final repo = ref.watch(complianceRepositoryProvider);
  return repo.getComplianceItems();
});

/// Provider for the critical deadline alert.
final criticalDeadlineProvider = FutureProvider<ComplianceModel?>((ref) {
  final repo = ref.watch(complianceRepositoryProvider);
  return repo.getCriticalDeadline();
});

/// Provider for the current view mode (calendar or list).
final complianceViewModeProvider =
    StateProvider<ComplianceViewMode>((ref) => ComplianceViewMode.calendar);

/// Provider for the selected date in calendar view.
final selectedDateProvider = StateProvider<DateTime>((ref) => DateTime.now());

/// Provider for the focused month in calendar view.
final focusedMonthProvider = StateProvider<DateTime>((ref) => DateTime.now());

/// Provider for active compliance type filter.
final complianceTypeFilterProvider =
    StateProvider<ComplianceTypeFilter>((ref) => ComplianceTypeFilter.all);

/// Provider for active compliance status filter.
final complianceStatusFilterProvider =
    StateProvider<ComplianceStatusFilter>((ref) => ComplianceStatusFilter.all);

/// Provider for filtered compliance items based on active filters.
final filteredComplianceItemsProvider = Provider<AsyncValue<List<ComplianceModel>>>((ref) {
  final itemsAsync = ref.watch(complianceItemsProvider);
  final typeFilter = ref.watch(complianceTypeFilterProvider);
  final statusFilter = ref.watch(complianceStatusFilterProvider);

  return itemsAsync.when(
    data: (items) {
      var filtered = items.toList();

      // Apply type filter
      switch (typeFilter) {
        case ComplianceTypeFilter.gst:
          filtered = filtered
              .where((item) =>
                  item.title.toLowerCase().contains('gst') ||
                  item.title.toLowerCase().contains('gstr'))
              .toList();
          break;
        case ComplianceTypeFilter.roc:
          filtered = filtered
              .where((item) =>
                  item.title.toLowerCase().contains('roc') ||
                  item.title.toLowerCase().contains('dir') ||
                  item.category == ComplianceCategory.registration)
              .toList();
          break;
        case ComplianceTypeFilter.incomeTax:
          filtered = filtered
              .where((item) =>
                  item.title.toLowerCase().contains('advance tax') ||
                  item.title.toLowerCase().contains('income tax'))
              .toList();
          break;
        case ComplianceTypeFilter.tds:
          filtered = filtered
              .where((item) => item.title.toLowerCase().contains('tds'))
              .toList();
          break;
        case ComplianceTypeFilter.pfEsi:
          filtered = filtered
              .where((item) =>
                  item.title.toLowerCase().contains('pf') ||
                  item.title.toLowerCase().contains('esi') ||
                  item.title.toLowerCase().contains('provident'))
              .toList();
          break;
        case ComplianceTypeFilter.all:
          break;
      }

      // Apply status filter
      switch (statusFilter) {
        case ComplianceStatusFilter.pending:
          filtered = filtered
              .where((item) =>
                  item.status == ComplianceStatus.pending ||
                  item.status == ComplianceStatus.inProgress)
              .toList();
          break;
        case ComplianceStatusFilter.overdue:
          filtered = filtered
              .where((item) =>
                  item.status == ComplianceStatus.expired ||
                  item.status == ComplianceStatus.nonCompliant)
              .toList();
          break;
        case ComplianceStatusFilter.completed:
          filtered = filtered
              .where((item) => item.status == ComplianceStatus.compliant)
              .toList();
          break;
        case ComplianceStatusFilter.all:
          break;
      }

      return AsyncValue.data(filtered);
    },
    loading: () => const AsyncValue.loading(),
    error: (error, stack) => AsyncValue.error(error, stack),
  );
});

/// Provider for compliance items grouped by month.
final complianceByMonthProvider =
    Provider<AsyncValue<Map<String, List<ComplianceModel>>>>((ref) {
  final filteredAsync = ref.watch(filteredComplianceItemsProvider);

  return filteredAsync.when(
    data: (items) {
      final grouped = <String, List<ComplianceModel>>{};
      for (final item in items) {
        final date = item.expiryDate ?? item.createdAt;
        final key = '${date.year}-${date.month.toString().padLeft(2, '0')}';
        grouped.putIfAbsent(key, () => []).add(item);
      }
      // Sort keys descending (most recent first)
      final sortedKeys = grouped.keys.toList()..sort((a, b) => b.compareTo(a));
      final sortedMap = <String, List<ComplianceModel>>{};
      for (final key in sortedKeys) {
        sortedMap[key] = grouped[key]!;
      }
      return AsyncValue.data(sortedMap);
    },
    loading: () => const AsyncValue.loading(),
    error: (error, stack) => AsyncValue.error(error, stack),
  );
});

/// Provider for compliance events on a specific date (for calendar dots).
final complianceEventsProvider =
    Provider.family<List<ComplianceModel>, DateTime>((ref, date) {
  final itemsAsync = ref.watch(complianceItemsProvider);
  return itemsAsync.when(
    data: (items) {
      return items.where((item) {
        final itemDate = item.expiryDate ?? item.renewalDate;
        if (itemDate == null) return false;
        return itemDate.year == date.year &&
            itemDate.month == date.month &&
            itemDate.day == date.day;
      }).toList();
    },
    loading: () => [],
    error: (_, __) => [],
  );
});

/// View mode enum for compliance screen.
enum ComplianceViewMode {
  calendar,
  list,
}

/// Type filter enum for compliance items.
enum ComplianceTypeFilter {
  all,
  gst,
  roc,
  incomeTax,
  tds,
  pfEsi,
}

/// Status filter enum for compliance items.
enum ComplianceStatusFilter {
  all,
  pending,
  overdue,
  completed,
}

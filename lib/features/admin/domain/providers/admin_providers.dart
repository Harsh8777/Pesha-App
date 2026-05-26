import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/repositories/admin_repository.dart';

/// Provider for the admin repository instance.
final adminRepositoryProvider = Provider<AdminRepository>((ref) {
  return AdminRepository();
});

/// Provider for admin dashboard stats.
final adminStatsProvider = FutureProvider<AdminStats>((ref) async {
  final repository = ref.watch(adminRepositoryProvider);
  return repository.getStats();
});

/// Provider for the user search query.
final userSearchQueryProvider = StateProvider<String>((ref) => '');

/// Provider for the user plan filter.
final userPlanFilterProvider = StateProvider<String>((ref) => '');

/// Provider for the user status filter.
final userStatusFilterProvider = StateProvider<String>((ref) => '');

/// Provider for admin users list with filters.
final adminUsersProvider = FutureProvider<List<AdminUser>>((ref) async {
  final repository = ref.watch(adminRepositoryProvider);
  final search = ref.watch(userSearchQueryProvider);
  final planFilter = ref.watch(userPlanFilterProvider);
  final statusFilter = ref.watch(userStatusFilterProvider);

  return repository.getUsers(
    search: search,
    planFilter: planFilter,
    statusFilter: statusFilter,
  );
});

/// Provider for filings type filter.
final filingTypeFilterProvider = StateProvider<String>((ref) => '');

/// Provider for filings status filter.
final filingStatusFilterProvider = StateProvider<String>((ref) => '');

/// Provider for admin filings list with filters.
final adminFilingsProvider = FutureProvider<List<AdminFiling>>((ref) async {
  final repository = ref.watch(adminRepositoryProvider);
  final typeFilter = ref.watch(filingTypeFilterProvider);
  final statusFilter = ref.watch(filingStatusFilterProvider);

  return repository.getFilings(
    typeFilter: typeFilter,
    statusFilter: statusFilter,
  );
});

/// Provider for staff members list.
final adminStaffProvider = FutureProvider<List<StaffMember>>((ref) async {
  final repository = ref.watch(adminRepositoryProvider);
  return repository.getStaff();
});

/// Provider for revenue data (12 months).
final revenueDataProvider = FutureProvider<List<MonthlyRevenue>>((ref) async {
  final repository = ref.watch(adminRepositoryProvider);
  return repository.getRevenueData();
});

/// Provider for lead funnel data.
final funnelDataProvider = FutureProvider<List<FunnelStage>>((ref) async {
  final repository = ref.watch(adminRepositoryProvider);
  return repository.getFunnelData();
});

/// Provider for customer segments.
final customerSegmentsProvider =
    FutureProvider<List<CustomerSegment>>((ref) async {
  final repository = ref.watch(adminRepositoryProvider);
  return repository.getCustomerSegments();
});

/// Provider for service analytics.
final serviceAnalyticsProvider =
    FutureProvider<List<ServiceAnalytics>>((ref) async {
  final repository = ref.watch(adminRepositoryProvider);
  return repository.getServiceAnalytics();
});

/// Provider for notification history.
final adminNotificationsProvider =
    FutureProvider<List<AdminNotification>>((ref) async {
  final repository = ref.watch(adminRepositoryProvider);
  return repository.getNotifications();
});

/// Provider for selected users (for bulk actions).
final selectedUsersProvider = StateProvider<Set<String>>((ref) => {});

/// Provider for selected filings (for bulk actions).
final selectedFilingsProvider = StateProvider<Set<String>>((ref) => {});

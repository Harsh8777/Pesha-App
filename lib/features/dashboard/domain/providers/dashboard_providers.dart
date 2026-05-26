import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../shared/models/user_model.dart';
import '../../data/repositories/dashboard_repository.dart';
import '../models/dashboard_models.dart';

/// Provider for the dashboard repository instance.
final dashboardRepositoryProvider = Provider<DashboardRepository>((ref) {
  return DashboardRepository();
});

/// Provider for the current user data.
final dashboardUserProvider = FutureProvider<UserModel>((ref) {
  final repo = ref.watch(dashboardRepositoryProvider);
  return repo.getCurrentUser();
});

/// Provider for the business health score.
final businessHealthScoreProvider = FutureProvider<BusinessHealthScore>((ref) {
  final repo = ref.watch(dashboardRepositoryProvider);
  return repo.getBusinessHealthScore();
});

/// Provider for upcoming compliance filings.
final upcomingFilingsProvider = FutureProvider<List<ComplianceFiling>>((ref) {
  final repo = ref.watch(dashboardRepositoryProvider);
  return repo.getUpcomingFilings();
});

/// Provider for upcoming tasks.
final upcomingTasksProvider = FutureProvider<List<DashboardTask>>((ref) {
  final repo = ref.watch(dashboardRepositoryProvider);
  return repo.getUpcomingTasks();
});

/// Provider for recent activities.
final recentActivitiesProvider = FutureProvider<List<DashboardActivity>>((ref) {
  final repo = ref.watch(dashboardRepositoryProvider);
  return repo.getRecentActivities();
});

/// Provider for the relationship manager.
final relationshipManagerProvider = FutureProvider<RelationshipManager>((ref) {
  final repo = ref.watch(dashboardRepositoryProvider);
  return repo.getRelationshipManager();
});

/// Provider for recent invoices.
final recentInvoicesProvider = FutureProvider<List<InvoiceSummary>>((ref) {
  final repo = ref.watch(dashboardRepositoryProvider);
  return repo.getRecentInvoices();
});

/// Provider for active services.
final activeServicesProvider = FutureProvider<List<ActiveService>>((ref) {
  final repo = ref.watch(dashboardRepositoryProvider);
  return repo.getActiveServices();
});

/// Provider for notifications.
final dashboardNotificationsProvider =
    FutureProvider<List<DashboardNotification>>((ref) {
  final repo = ref.watch(dashboardRepositoryProvider);
  return repo.getNotifications();
});

/// Provider for KPI data.
final kpiDataProvider = FutureProvider<Map<String, dynamic>>((ref) {
  final repo = ref.watch(dashboardRepositoryProvider);
  return repo.getKpiData();
});

/// Provider for notification panel visibility state.
final notificationPanelVisibleProvider = StateProvider<bool>((ref) => false);

/// Provider for unread notification count.
final unreadNotificationCountProvider = Provider<int>((ref) {
  final notificationsAsync = ref.watch(dashboardNotificationsProvider);
  return notificationsAsync.when(
    data: (notifications) =>
        notifications.where((n) => !n.isRead).length,
    loading: () => 0,
    error: (_, __) => 0,
  );
});

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_spacing.dart';
import '../../../../core/utils/responsive_utils.dart';
import '../../domain/providers/dashboard_providers.dart';
import '../widgets/business_health_card.dart';
import '../widgets/compliance_overview_card.dart';
import '../widgets/invoice_summary_card.dart';
import '../widgets/kpi_grid.dart';
import '../widgets/notification_panel.dart';
import '../widgets/quick_actions_fab.dart';
import '../widgets/recent_activity_timeline.dart';
import '../widgets/relationship_manager_card.dart';
import '../widgets/service_status_card.dart';
import '../widgets/upcoming_tasks_list.dart';
import '../widgets/welcome_header.dart';

/// Main dashboard screen with responsive grid layout.
///
/// Adapts layout based on screen size:
/// - Mobile: single column scrollable list
/// - Tablet: 2-column grid layout
/// - Desktop: 3-column grid with optimal content distribution
class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isNotificationVisible = ref.watch(notificationPanelVisibleProvider);

    return Scaffold(
      body: Stack(
        children: [
          // Main content
          SafeArea(
            child: ResponsiveBuilder(
              mobile: _MobileDashboard(),
              tablet: _TabletDashboard(),
              desktop: _DesktopDashboard(),
            ),
          ),
          // Notification panel overlay
          if (isNotificationVisible) const NotificationPanel(),
        ],
      ),
      floatingActionButton: const QuickActionsFab(),
    );
  }
}

/// Mobile layout - single column scrollable.
class _MobileDashboard extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return CustomScrollView(
      slivers: [
        SliverToBoxAdapter(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const WelcomeHeader(),
              const SizedBox(height: AppSpacing.lg),
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.lg,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: const [
                    KpiGrid(),
                    SizedBox(height: AppSpacing.xxl),
                    BusinessHealthCard(),
                    SizedBox(height: AppSpacing.xxl),
                    ComplianceOverviewCard(),
                    SizedBox(height: AppSpacing.xxl),
                    UpcomingTasksList(),
                    SizedBox(height: AppSpacing.xxl),
                    RecentActivityTimeline(),
                    SizedBox(height: AppSpacing.xxl),
                    RelationshipManagerCard(),
                    SizedBox(height: AppSpacing.xxl),
                    InvoiceSummaryCard(),
                    SizedBox(height: AppSpacing.xxl),
                    ServiceStatusCard(),
                    SizedBox(height: AppSpacing.gigantic),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Tablet layout - 2-column grid.
class _TabletDashboard extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return CustomScrollView(
      slivers: [
        SliverToBoxAdapter(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const WelcomeHeader(),
              const SizedBox(height: AppSpacing.lg),
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.xxl,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const KpiGrid(),
                    const SizedBox(height: AppSpacing.xxl),
                    // Two column row
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: const [
                        Expanded(child: BusinessHealthCard()),
                        SizedBox(width: AppSpacing.lg),
                        Expanded(child: RelationshipManagerCard()),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.xxl),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: const [
                        Expanded(child: ComplianceOverviewCard()),
                        SizedBox(width: AppSpacing.lg),
                        Expanded(child: UpcomingTasksList()),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.xxl),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: const [
                        Expanded(child: RecentActivityTimeline()),
                        SizedBox(width: AppSpacing.lg),
                        Expanded(
                          child: Column(
                            children: [
                              InvoiceSummaryCard(),
                              SizedBox(height: AppSpacing.xxl),
                              ServiceStatusCard(),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.gigantic),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Desktop layout - 3-column grid.
class _DesktopDashboard extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final maxWidth = ResponsiveUtils.maxContentWidth(context);

    return CustomScrollView(
      slivers: [
        SliverToBoxAdapter(
          child: Center(
            child: ConstrainedBox(
              constraints: BoxConstraints(maxWidth: maxWidth),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const WelcomeHeader(),
                  const SizedBox(height: AppSpacing.lg),
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.xxxl,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const KpiGrid(),
                        const SizedBox(height: AppSpacing.xxl),
                        // Three column row
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: const [
                            Expanded(
                              flex: 2,
                              child: Column(
                                children: [
                                  BusinessHealthCard(),
                                  SizedBox(height: AppSpacing.xxl),
                                  ComplianceOverviewCard(),
                                ],
                              ),
                            ),
                            SizedBox(width: AppSpacing.lg),
                            Expanded(
                              flex: 2,
                              child: Column(
                                children: [
                                  UpcomingTasksList(),
                                  SizedBox(height: AppSpacing.xxl),
                                  InvoiceSummaryCard(),
                                ],
                              ),
                            ),
                            SizedBox(width: AppSpacing.lg),
                            Expanded(
                              flex: 2,
                              child: Column(
                                children: [
                                  RelationshipManagerCard(),
                                  SizedBox(height: AppSpacing.xxl),
                                  RecentActivityTimeline(),
                                  SizedBox(height: AppSpacing.xxl),
                                  ServiceStatusCard(),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: AppSpacing.gigantic),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

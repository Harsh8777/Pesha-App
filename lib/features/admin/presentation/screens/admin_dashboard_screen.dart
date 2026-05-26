import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/route_names.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/utils/responsive_utils.dart';
import '../../../../shared/widgets/pesha_card.dart';
import '../../../../shared/widgets/section_header.dart';
import '../widgets/admin_stats_row.dart';
import '../widgets/customer_insights_card.dart';
import '../widgets/lead_funnel_chart.dart';
import '../widgets/revenue_chart.dart';
import '../widgets/service_analytics_card.dart';

/// Admin dashboard overview screen with key metrics, charts, and quick actions.
///
/// Responsive layout:
/// - Mobile: single column stacked
/// - Tablet: 2-column grid
/// - Desktop: full grid with sidebar
class AdminDashboardScreen extends ConsumerWidget {
  const AdminDashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      body: SafeArea(
        child: ResponsiveBuilder(
          mobile: _MobileLayout(),
          tablet: _TabletLayout(),
          desktop: _DesktopLayout(),
        ),
      ),
    );
  }
}

class _MobileLayout extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return CustomScrollView(
      slivers: [
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _AdminHeader(),
                const SizedBox(height: AppSpacing.xxl),
                const AdminStatsRow(),
                const SizedBox(height: AppSpacing.xxl),
                const RevenueChart(),
                const SizedBox(height: AppSpacing.xxl),
                const LeadFunnelChart(),
                const SizedBox(height: AppSpacing.xxl),
                const CustomerInsightsCard(),
                const SizedBox(height: AppSpacing.xxl),
                const ServiceAnalyticsCard(),
                const SizedBox(height: AppSpacing.xxl),
                _QuickActions(),
                const SizedBox(height: AppSpacing.xxl),
                _RecentActivitySection(),
                const SizedBox(height: AppSpacing.gigantic),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _TabletLayout extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return CustomScrollView(
      slivers: [
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.xxl),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _AdminHeader(),
                const SizedBox(height: AppSpacing.xxl),
                const AdminStatsRow(),
                const SizedBox(height: AppSpacing.xxl),
                const RevenueChart(),
                const SizedBox(height: AppSpacing.xxl),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: const [
                    Expanded(child: LeadFunnelChart()),
                    SizedBox(width: AppSpacing.lg),
                    Expanded(child: CustomerInsightsCard()),
                  ],
                ),
                const SizedBox(height: AppSpacing.xxl),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Expanded(child: ServiceAnalyticsCard()),
                    const SizedBox(width: AppSpacing.lg),
                    Expanded(child: _QuickActions()),
                  ],
                ),
                const SizedBox(height: AppSpacing.xxl),
                _RecentActivitySection(),
                const SizedBox(height: AppSpacing.gigantic),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _DesktopLayout extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final maxWidth = ResponsiveUtils.maxContentWidth(context);

    return CustomScrollView(
      slivers: [
        SliverToBoxAdapter(
          child: Center(
            child: ConstrainedBox(
              constraints: BoxConstraints(maxWidth: maxWidth),
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.xxxl),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _AdminHeader(),
                    const SizedBox(height: AppSpacing.xxl),
                    const AdminStatsRow(),
                    const SizedBox(height: AppSpacing.xxl),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: const [
                        Expanded(flex: 3, child: RevenueChart()),
                        SizedBox(width: AppSpacing.lg),
                        Expanded(flex: 2, child: LeadFunnelChart()),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.xxl),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Expanded(flex: 2, child: CustomerInsightsCard()),
                        const SizedBox(width: AppSpacing.lg),
                        const Expanded(flex: 2, child: ServiceAnalyticsCard()),
                        const SizedBox(width: AppSpacing.lg),
                        Expanded(flex: 2, child: _QuickActions()),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.xxl),
                    _RecentActivitySection(),
                    const SizedBox(height: AppSpacing.gigantic),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _AdminHeader extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Admin Dashboard',
              style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              'Business intelligence overview',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: isDark
                        ? AppColors.textSecondaryDark
                        : AppColors.textSecondaryLight,
                  ),
            ),
          ],
        ),
        Container(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.md,
            vertical: AppSpacing.sm,
          ),
          decoration: BoxDecoration(
            color: AppColors.softGold.withOpacity(0.12),
            borderRadius: AppSpacing.borderRadiusSm,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.admin_panel_settings,
                size: 16,
                color: AppColors.softGold,
              ),
              const SizedBox(width: AppSpacing.xs),
              Text(
                'Admin',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: AppColors.softGold,
                      fontWeight: FontWeight.w600,
                    ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _QuickActions extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final actions = [
      _QuickActionItem(
        icon: Icons.people_outline,
        label: 'Users',
        onTap: () => context.go('${RouteNames.adminPath}/${RouteNames.adminUsersPath}'),
      ),
      _QuickActionItem(
        icon: Icons.description_outlined,
        label: 'Filings',
        onTap: () => context.go('${RouteNames.adminPath}/filings'),
      ),
      _QuickActionItem(
        icon: Icons.badge_outlined,
        label: 'Staff',
        onTap: () => context.go('${RouteNames.adminPath}/staff'),
      ),
      _QuickActionItem(
        icon: Icons.analytics_outlined,
        label: 'Analytics',
        onTap: () => context.go('${RouteNames.adminPath}/analytics'),
      ),
      _QuickActionItem(
        icon: Icons.notifications_outlined,
        label: 'Notifications',
        onTap: () => context.go('${RouteNames.adminPath}/notifications'),
      ),
      _QuickActionItem(
        icon: Icons.smart_toy_outlined,
        label: 'AI Assistant',
        onTap: () => context.go(RouteNames.aiAssistantPath),
      ),
    ];

    return PeshaCard(
      variant: PeshaCardVariant.elevated,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Quick Actions',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
          ),
          const SizedBox(height: AppSpacing.lg),
          Wrap(
            spacing: AppSpacing.md,
            runSpacing: AppSpacing.md,
            children: actions.map((action) {
              return InkWell(
                onTap: action.onTap,
                borderRadius: AppSpacing.borderRadiusSm,
                child: Container(
                  width: 80,
                  padding: const EdgeInsets.all(AppSpacing.md),
                  decoration: BoxDecoration(
                    color: isDark
                        ? AppColors.darkSurfaceHighest
                        : AppColors.warmBeige.withOpacity(0.5),
                    borderRadius: AppSpacing.borderRadiusSm,
                  ),
                  child: Column(
                    children: [
                      Icon(
                        action.icon,
                        size: 24,
                        color: AppColors.softGold,
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      Text(
                        action.label,
                        style:
                            Theme.of(context).textTheme.bodySmall?.copyWith(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w500,
                                ),
                        textAlign: TextAlign.center,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }
}

class _QuickActionItem {
  const _QuickActionItem({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
}

class _RecentActivitySection extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final activities = [
      _ActivityItem(
        icon: Icons.person_add_outlined,
        title: 'New user registered',
        subtitle: 'Neha Agarwal - Fusion Textiles',
        time: '2 min ago',
        color: AppColors.info,
      ),
      _ActivityItem(
        icon: Icons.task_alt,
        title: 'Filing completed',
        subtitle: 'GST Return - TechCorp India',
        time: '15 min ago',
        color: AppColors.success,
      ),
      _ActivityItem(
        icon: Icons.payment_outlined,
        title: 'Payment received',
        subtitle: 'INR 45,000 - Nova Fintech',
        time: '1 hr ago',
        color: AppColors.softGold,
      ),
      _ActivityItem(
        icon: Icons.warning_amber_outlined,
        title: 'Compliance alert',
        subtitle: 'ROC filing overdue - Apex Industries',
        time: '2 hr ago',
        color: AppColors.warning,
      ),
      _ActivityItem(
        icon: Icons.support_agent_outlined,
        title: 'Support ticket opened',
        subtitle: 'Document upload issue - GreenLeaf Exports',
        time: '3 hr ago',
        color: AppColors.error,
      ),
    ];

    return PeshaCard(
      variant: PeshaCardVariant.standard,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SectionHeader(
            title: 'Recent Activity',
            subtitle: 'Latest updates across the platform',
            padding: EdgeInsets.zero,
          ),
          const SizedBox(height: AppSpacing.lg),
          ...activities.map((activity) {
            return Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.md),
              child: Row(
                children: [
                  Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      color: activity.color.withOpacity(0.12),
                      borderRadius: AppSpacing.borderRadiusSm,
                    ),
                    child: Icon(
                      activity.icon,
                      size: 18,
                      color: activity.color,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          activity.title,
                          style: Theme.of(context)
                              .textTheme
                              .bodyMedium
                              ?.copyWith(fontWeight: FontWeight.w500),
                        ),
                        Text(
                          activity.subtitle,
                          style:
                              Theme.of(context).textTheme.bodySmall?.copyWith(
                                    color: isDark
                                        ? AppColors.textSecondaryDark
                                        : AppColors.textSecondaryLight,
                                  ),
                        ),
                      ],
                    ),
                  ),
                  Text(
                    activity.time,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: isDark
                              ? AppColors.textTertiaryDark
                              : AppColors.textTertiaryLight,
                          fontSize: 11,
                        ),
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }
}

class _ActivityItem {
  const _ActivityItem({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.time,
    required this.color,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final String time;
  final Color color;
}

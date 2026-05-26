import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/utils/responsive_utils.dart';
import '../../../../shared/widgets/kpi_card.dart';
import '../../domain/providers/admin_providers.dart';

/// Top-level KPI stats row for the admin dashboard.
///
/// Displays 4 key metrics: Total Users, Monthly Revenue,
/// Active Services, and Pending Tickets. Responsive layout
/// adjusts from stacked on mobile to horizontal row on desktop.
class AdminStatsRow extends ConsumerWidget {
  const AdminStatsRow({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final statsAsync = ref.watch(adminStatsProvider);

    return statsAsync.when(
      data: (stats) => _buildStatsRow(context, stats),
      loading: () => _buildLoadingRow(context),
      error: (_, __) => _buildErrorRow(context),
    );
  }

  Widget _buildStatsRow(BuildContext context, dynamic stats) {
    final cards = [
      KpiCard(
        title: 'Total Users',
        value: '${stats.totalUsers}',
        icon: Icons.people_outline,
        iconColor: AppColors.info,
        trend: stats.userGrowth > 0 ? KpiTrend.up : KpiTrend.down,
        trendLabel: '${stats.userGrowth > 0 ? '+' : ''}${stats.userGrowth}% this month',
      ),
      KpiCard(
        title: 'Monthly Revenue',
        value: '\u20B9${_formatRevenue(stats.monthlyRevenue)}',
        icon: Icons.currency_rupee,
        iconColor: AppColors.softGold,
        trend: stats.revenueGrowth > 0 ? KpiTrend.up : KpiTrend.down,
        trendLabel: '${stats.revenueGrowth > 0 ? '+' : ''}${stats.revenueGrowth}% vs last month',
      ),
      KpiCard(
        title: 'Active Services',
        value: '${stats.activeServices}',
        icon: Icons.miscellaneous_services_outlined,
        iconColor: AppColors.success,
        trend: stats.serviceGrowth > 0 ? KpiTrend.up : KpiTrend.down,
        trendLabel: '${stats.serviceGrowth > 0 ? '+' : ''}${stats.serviceGrowth}% growth',
      ),
      KpiCard(
        title: 'Pending Tickets',
        value: '${stats.pendingTickets}',
        icon: Icons.support_agent_outlined,
        iconColor: AppColors.warning,
        trend: stats.ticketChange < 0 ? KpiTrend.up : KpiTrend.down,
        trendLabel: '${stats.ticketChange}% from last week',
      ),
    ];

    final isMobile = ResponsiveUtils.isMobile(context);
    final isTablet = ResponsiveUtils.isTablet(context);

    if (isMobile) {
      return Column(
        children: [
          Row(
            children: [
              Expanded(child: cards[0]),
              const SizedBox(width: AppSpacing.md),
              Expanded(child: cards[1]),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          Row(
            children: [
              Expanded(child: cards[2]),
              const SizedBox(width: AppSpacing.md),
              Expanded(child: cards[3]),
            ],
          ),
        ],
      );
    }

    if (isTablet) {
      return Row(
        children: [
          Expanded(child: cards[0]),
          const SizedBox(width: AppSpacing.md),
          Expanded(child: cards[1]),
          const SizedBox(width: AppSpacing.md),
          Expanded(child: cards[2]),
          const SizedBox(width: AppSpacing.md),
          Expanded(child: cards[3]),
        ],
      );
    }

    // Desktop
    return Row(
      children: [
        Expanded(child: cards[0]),
        const SizedBox(width: AppSpacing.lg),
        Expanded(child: cards[1]),
        const SizedBox(width: AppSpacing.lg),
        Expanded(child: cards[2]),
        const SizedBox(width: AppSpacing.lg),
        Expanded(child: cards[3]),
      ],
    );
  }

  Widget _buildLoadingRow(BuildContext context) {
    final isMobile = ResponsiveUtils.isMobile(context);

    final loadingCard = KpiCard(
      title: 'Loading...',
      value: '--',
      icon: Icons.hourglass_empty,
    );

    if (isMobile) {
      return Column(
        children: [
          Row(
            children: [
              Expanded(child: loadingCard),
              const SizedBox(width: AppSpacing.md),
              Expanded(child: loadingCard),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          Row(
            children: [
              Expanded(child: loadingCard),
              const SizedBox(width: AppSpacing.md),
              Expanded(child: loadingCard),
            ],
          ),
        ],
      );
    }

    return Row(
      children: List.generate(
        4,
        (_) => Expanded(child: loadingCard),
      ).expand((w) sync* {
        yield w;
        yield const SizedBox(width: AppSpacing.md);
      }).toList()
        ..removeLast(),
    );
  }

  Widget _buildErrorRow(BuildContext context) {
    return const Center(
      child: Text('Failed to load stats'),
    );
  }

  String _formatRevenue(double amount) {
    if (amount >= 100000) {
      return '${(amount / 100000).toStringAsFixed(1)}L';
    } else if (amount >= 1000) {
      return '${(amount / 1000).toStringAsFixed(1)}K';
    }
    return amount.toStringAsFixed(0);
  }
}

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/utils/responsive_utils.dart';
import '../../../../shared/widgets/animated_list_item.dart';
import '../../../../shared/widgets/kpi_card.dart';
import '../../../../shared/widgets/skeleton_loader.dart';
import '../../domain/providers/dashboard_providers.dart';

/// Grid of KPI cards displaying key dashboard metrics.
class KpiGrid extends ConsumerWidget {
  const KpiGrid({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final kpiAsync = ref.watch(kpiDataProvider);

    return kpiAsync.when(
      data: (data) => _KpiGridContent(data: data),
      loading: () => _buildLoadingGrid(context),
      error: (_, __) => const SizedBox.shrink(),
    );
  }

  Widget _buildLoadingGrid(BuildContext context) {
    final crossAxisCount = ResponsiveUtils.responsive(
      context,
      mobile: 2,
      tablet: 4,
      desktop: 4,
    );

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: crossAxisCount,
        crossAxisSpacing: AppSpacing.md,
        mainAxisSpacing: AppSpacing.md,
        childAspectRatio: 1.4,
      ),
      itemCount: 4,
      itemBuilder: (context, index) => const SkeletonKpiCard(),
    );
  }
}

class _KpiGridContent extends StatelessWidget {
  const _KpiGridContent({required this.data});

  final Map<String, dynamic> data;

  @override
  Widget build(BuildContext context) {
    final crossAxisCount = ResponsiveUtils.responsive(
      context,
      mobile: 2,
      tablet: 4,
      desktop: 4,
    );

    final kpiItems = [
      _KpiItem(
        title: 'Pending Filings',
        value: '${data['pendingFilings']}',
        icon: Icons.pending_actions,
        iconColor: AppColors.warning,
        trend: _getTrend(data['pendingFilingsTrend'] as int),
        trendLabel: _getTrendLabel(data['pendingFilingsTrend'] as int),
      ),
      _KpiItem(
        title: 'Docs Needed',
        value: '${data['documentsNeeded']}',
        icon: Icons.description_outlined,
        iconColor: AppColors.info,
        trend: _getTrend(data['documentsNeededTrend'] as int),
        trendLabel: _getTrendLabel(data['documentsNeededTrend'] as int),
      ),
      _KpiItem(
        title: 'Active Services',
        value: '${data['activeServices']}',
        icon: Icons.business_center_outlined,
        iconColor: AppColors.softGold,
        trend: _getTrend(data['activeServicesTrend'] as int),
        trendLabel: _getTrendLabel(data['activeServicesTrend'] as int),
      ),
      _KpiItem(
        title: 'Overdue Items',
        value: '${data['overdueItems']}',
        icon: Icons.warning_amber_outlined,
        iconColor: AppColors.error,
        trend: _getTrend(data['overdueItemsTrend'] as int),
        trendLabel: _getTrendLabel(data['overdueItemsTrend'] as int),
      ),
    ];

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: crossAxisCount,
        crossAxisSpacing: AppSpacing.md,
        mainAxisSpacing: AppSpacing.md,
        childAspectRatio: ResponsiveUtils.isMobile(context) ? 1.3 : 1.5,
      ),
      itemCount: kpiItems.length,
      itemBuilder: (context, index) {
        final item = kpiItems[index];
        return AnimatedListItem(
          index: index,
          child: KpiCard(
            title: item.title,
            value: item.value,
            icon: item.icon,
            iconColor: item.iconColor,
            trend: item.trend,
            trendLabel: item.trendLabel,
          ),
        );
      },
    );
  }

  KpiTrend _getTrend(int value) {
    if (value > 0) return KpiTrend.up;
    if (value < 0) return KpiTrend.down;
    return KpiTrend.neutral;
  }

  String _getTrendLabel(int value) {
    if (value == 0) return 'No change';
    final direction = value > 0 ? '+' : '';
    return '$direction$value from last month';
  }
}

class _KpiItem {
  const _KpiItem({
    required this.title,
    required this.value,
    required this.icon,
    required this.iconColor,
    required this.trend,
    required this.trendLabel,
  });

  final String title;
  final String value;
  final IconData icon;
  final Color iconColor;
  final KpiTrend trend;
  final String trendLabel;
}
